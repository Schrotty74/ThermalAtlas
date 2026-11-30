#!/bin/zsh
set -eu

source "${0:A:h}/.lasttest-duration.zsh"
read_test_duration "$@"
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/thermalatlas-gpu.XXXXXX")
runner=""
cleanup() {
    if [[ -n "$runner" ]]; then
        kill -TERM "$runner" 2>/dev/null || true
        wait "$runner" 2>/dev/null || true
    fi
    /usr/bin/find "$work_dir" -depth -delete
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if [[ "${THERMALATLAS_MATRIX_LOAD:-}" == 1 ]]; then
    /usr/bin/xcrun clang -fobjc-arc -O2 -framework Foundation -framework Metal -framework QuartzCore         "${0:A:h}/.gpu-tensor-load.m" -o "$work_dir/gpu-load"
    "$work_dir/gpu-load" "$test_duration" &
    runner=$!
    result=0
    wait "$runner" || result=$?
    runner=""
    exit "$result"
fi

cat > "$work_dir/main.swift" <<'SWIFT'
import Darwin
import Foundation
import Metal
import QuartzCore

guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
    fatalError("Keine Metal-GPU verfügbar.")
}

let source = """
#include <metal_stdlib>
using namespace metal;
kernel void load(device float *output [[buffer(0)]], uint i [[thread_position_in_grid]]) {
    float x = output[i];
    for (uint j = 0; j < 2048; ++j) {
        x = fma(x, 0.99998f, float((i + j) & 255) * 0.00001f);
    }
    output[i] = x;
}
"""

let library = try device.makeLibrary(source: source, options: nil)
guard let kernel = library.makeFunction(name: "load") else { fatalError("Metal-Kernel fehlt.") }
let pipeline = try device.makeComputePipelineState(function: kernel)
let groupSize = min(128, pipeline.maxTotalThreadsPerThreadgroup)
let threadCount = 1 << 20
let groupCount = (threadCount + groupSize - 1) / groupSize
let buffers = (0..<4).compactMap { _ in
    device.makeBuffer(length: groupCount * groupSize * MemoryLayout<Float>.stride, options: .storageModeShared)
}
guard buffers.count == 4 else { fatalError("GPU-Speicher konnte nicht reserviert werden.") }

func enqueue(_ output: MTLBuffer) -> MTLCommandBuffer {
    guard let command = queue.makeCommandBuffer(), let encoder = command.makeComputeCommandEncoder() else {
        fatalError("GPU-Auftrag konnte nicht erstellt werden.")
    }
    encoder.setComputePipelineState(pipeline)
    encoder.setBuffer(output, offset: 0, index: 0)
    encoder.dispatchThreadgroups(MTLSize(width: groupCount, height: 1, depth: 1),
                                 threadsPerThreadgroup: MTLSize(width: groupSize, height: 1, depth: 1))
    encoder.endEncoding()
    command.commit()
    return command
}

var intervals: [(start: Double, end: Double)] = []
func waitForWork(_ command: MTLCommandBuffer) throws {
    command.waitUntilCompleted()
    if let error = command.error { throw error }
    guard command.status == .completed, command.gpuEndTime > command.gpuStartTime else {
        fatalError("GPU-Auftrag lieferte keine gültige Ausführungszeit.")
    }
    intervals.append((command.gpuStartTime, command.gpuEndTime))
}

try waitForWork(enqueue(buffers[0]))
intervals.removeAll()
if let gate = ProcessInfo.processInfo.environment["THERMALATLAS_LOAD_GATE"] {
    let directory = URL(fileURLWithPath: gate, isDirectory: true)
    try Data().write(to: directory.appendingPathComponent("gpu.ready"), options: .atomic)
    let startFile = directory.appendingPathComponent("start").path
    let timeout = ProcessInfo.processInfo.systemUptime + 90
    while !FileManager.default.fileExists(atPath: startFile) {
        guard ProcessInfo.processInfo.systemUptime < timeout else { exit(3) }
        Thread.sleep(forTimeInterval: 0.02)
    }
}

let duration = Double(CommandLine.arguments[1])!
print("GPU-Last läuft jetzt für \(Int(duration)) Sekunden.")
fflush(stdout)

let start = CACurrentMediaTime()
let deadline = start + duration
var pending = buffers.map(enqueue)
var slot = 0
while CACurrentMediaTime() < deadline {
    try waitForWork(pending[slot])
    if CACurrentMediaTime() >= deadline { break }
    pending[slot] = enqueue(buffers[slot])
    slot = (slot + 1) % pending.count
}
for command in pending where command.status != .completed {
    try waitForWork(command)
}
for command in pending where command.status == .completed {
    let interval = (start: command.gpuStartTime, end: command.gpuEndTime)
    if !intervals.contains(where: { $0.start == interval.start && $0.end == interval.end }) {
        intervals.append(interval)
    }
}

var covered = 0.0
var latest = start
for interval in intervals.sorted(by: { $0.start < $1.start }) {
    let end = min(deadline, interval.end)
    let beginning = max(latest, interval.start)
    if end > beginning {
        covered += end - beginning
        latest = end
    }
}
print(String(format: "Lasttest beendet. Eigene GPU-Aufträge liefen in %.1f %% des %d-Sekunden-Fensters.", covered / duration * 100, Int(duration)))
SWIFT

/usr/bin/xcrun swiftc -O "$work_dir/main.swift" -o "$work_dir/gpu-load"
"$work_dir/gpu-load" "$test_duration" &
runner=$!
result=0
wait "$runner" || result=$?
runner=""
exit "$result"
