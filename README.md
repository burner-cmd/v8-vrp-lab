# v8-vrp-lab

V8 ASAN build + fuzzing infrastructure used for authorized Chrome VRP
(Google Bug Hunters) security research.

Two workflows:

- `build-v8-asan.yml` - builds `d8` and the V8 libFuzzer targets with ASAN,
  then uploads them as a long-retention artifact. Run it once; later sessions
  download the artifact instead of rebuilding.
- `fuzz-v8.yml` - downloads a build artifact from a previous build run,
  restores the fuzzing corpus from cache, runs libFuzzer shards, and uploads
  any crashes.

No V8 source is vendored here - the build workflow fetches it with
depot_tools at the pinned release branch.

Findings are reported through Google Bug Hunters (Chrome VRP) and are not
published in this repository.
