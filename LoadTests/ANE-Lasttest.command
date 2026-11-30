#!/bin/zsh
set -eu

source "${0:A:h}/.lasttest-duration.zsh"
read_test_duration "$@"
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/thermalatlas-ane.XXXXXX")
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

printf 'Apple-Testmodell wird geladen und vorbereitet …\n'
/usr/bin/curl --fail --silent --show-error --location \
  https://ml-assets.apple.com/coreml/models/Image/ImageClassification/MobileNetV2/MobileNetV2.mlmodel \
  --output "$work_dir/MobileNetV2.mlmodel"
/usr/bin/xcrun coremlcompiler compile "$work_dir/MobileNetV2.mlmodel" "$work_dir" >/dev/null

cat > "$work_dir/load.swift" <<'SWIFT'
import CoreML
import CoreVideo
import Foundation

let configuration = MLModelConfiguration()
configuration.computeUnits = .cpuAndNeuralEngine
let model = try MLModel(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]), configuration: configuration)
var image: CVPixelBuffer?
guard CVPixelBufferCreate(nil, 224, 224, kCVPixelFormatType_32BGRA, nil, &image) == kCVReturnSuccess,
      let image, let input = model.modelDescription.inputDescriptionsByName.keys.first else {
    exit(1)
}
CVPixelBufferLockBaseAddress(image, [])
if let bytes = CVPixelBufferGetBaseAddress(image) {
    memset(bytes, 140, CVPixelBufferGetDataSize(image))
}
CVPixelBufferUnlockBaseAddress(image, [])
let features = try MLDictionaryFeatureProvider(dictionary: [input: MLFeatureValue(pixelBuffer: image)])
_ = try model.prediction(from: features)
if let gate = ProcessInfo.processInfo.environment["THERMALATLAS_LOAD_GATE"] {
    let directory = URL(fileURLWithPath: gate, isDirectory: true)
    try Data().write(to: directory.appendingPathComponent("ane.ready"), options: .atomic)
    let startFile = directory.appendingPathComponent("start").path
    let timeout = ProcessInfo.processInfo.systemUptime + 90
    while !FileManager.default.fileExists(atPath: startFile) {
        guard ProcessInfo.processInfo.systemUptime < timeout else { exit(3) }
        Thread.sleep(forTimeInterval: 0.02)
    }
}

let duration = Double(CommandLine.arguments[2])!
print("ANE-Last läuft jetzt für \(Int(duration)) Sekunden.")
fflush(stdout)
let end = ProcessInfo.processInfo.systemUptime + duration
var predictions = 0
while ProcessInfo.processInfo.systemUptime < end {
    _ = try autoreleasepool { try model.prediction(from: features) }
    predictions += 1
}
print("Lasttest beendet. \(predictions) Inferenzen abgeschlossen.")
SWIFT

/usr/bin/xcrun swiftc -O "$work_dir/load.swift" -o "$work_dir/ane-load"
"$work_dir/ane-load" "$work_dir/MobileNetV2.mlmodelc" "$test_duration" &
runner=$!
result=0
wait "$runner" || result=$?
runner=""
exit "$result"
