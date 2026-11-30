# ThermalAtlas Load Tests

These optional scripts create short, controlled CPU, GPU or Neural Engine workloads so you can observe the System Context readings and cooling response. They do not change fan, power or other system settings. ThermalAtlas itself needs no administrator access or helper process.

## Download the scripts

Download the [source ZIP for ThermalAtlas 1.3.0](https://github.com/Schrotty74/ThermalAtlas/archive/refs/tags/v1.3.0.zip) and extract it. Keep the complete `LoadTests` folder together, including the hidden helper files. Open the script from the extracted folder.

## Requirements

- Apple silicon Mac with ThermalAtlas running
- macOS and Xcode Command Line Tools suitable for the selected test
- Internet access for the ANE test run, which downloads Apple's MobileNetV2 Core ML model
- Newer Xcode Command Line Tools for **Compute Load**

## Run a test

Open the desired `.command` file in Finder and follow any Terminal prompt. You can also run a script from Terminal with an optional duration:

```zsh
./CPU-Lasttest.command 60
./GPU-Lasttest.command 90s
./ANE-Lasttest.command 2m
./Kombilast-Test.command 120
./Rechenlast-Test.command 60
```

Durations accept seconds or minutes from 1 to 600 seconds. The default is 60 seconds. The combined test prepares all three workloads first, then starts them together. The compute-heavy test uses matrix and tensor workloads to increase CPU/GPU activity.

The ANE test downloads Apple's public MobileNetV2 model into a temporary folder, compiles it with `coremlcompiler`, runs predictions using CPU and Neural Engine compute units, then removes its temporary files. The initial download and compilation may take a little time. The scripts stop their worker processes and remove temporary files when they finish or are interrupted.

## Interpreting the readings

GPU load is the percentage reported by IOAccelerator as Device Utilization; another GPU monitor may report a different value. CPU, GPU and ANE power in watts use AppleT6050CLPC counters; ANE memory-request activity comes from the separate PMP0 / DCS Floor / ANE-DCS-BW IOReport channel. Both are available on macOS 27 and were tested on M5 Max. Unsupported counters, missing readings and invalid sampling intervals appear as unavailable.

ANE memory is the percentage of the sampling interval spent in memory-request state F2. It is not ANE compute utilization and is not the amount of RAM in use. The power values are reported for CPU, GPU and ANE domains; they are not whole-system power measurements.

These scripts create load intentionally. Save work before running them and stop a test with Control-C if needed.
