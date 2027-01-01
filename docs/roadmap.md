# Roadmap

## Phase 0 — Baseline and reproducibility

- [x] Identify Radeon Renoir and RADV physical device.
- [x] Capture AMDGPU VRAM/GTT counters.
- [x] Capture Vulkan memory heaps and memory types.
- [x] Verify extension availability per physical device.
- [x] Temporarily test RADV APU unified-heap option.
- [ ] Store a versioned baseline report from the read-only audit script.
- [ ] Record exact Steam, Proton, DXVK, and VKD3D-Proton versions.

## Phase 1 — Vulkan inspection tools

- [ ] Add a small Vulkan C/C++ probe that enumerates physical devices, memory heaps, memory types, budgets, and extension feature structs.
- [ ] Identify RADV GPU by PCI vendor/device ID rather than assuming GPU0 is always the target.
- [ ] Export machine-readable JSON for before/after comparisons.
- [ ] Validate reported heap budget against live AMDGPU sysfs counters.

## Phase 2 — Unified heap evaluation

- [ ] Keep the RADV unified-heap option isolated and reversible.
- [ ] Compare default and unified heap reporting.
- [ ] Test allocation success and out-of-memory behavior with controlled Vulkan workloads.
- [ ] Benchmark frame time, stutter, system RAM pressure, and swap I/O.
- [ ] Test at least one DXVK title and one VKD3D-Proton title when available.
- [ ] Do not enable the option globally until there is repeatable evidence of a benefit.

## Phase 3 — Storage-backed asset streaming prototype

- [ ] Design an explicit asset cache with size limits and eviction policy.
- [ ] Prototype asynchronous NVMe reads to host RAM.
- [ ] Prototype decompression and Vulkan resource upload.
- [ ] Measure I/O latency, upload latency, cache hit rate, and frame-time impact.
- [ ] Document that this is asset streaming, not SSD-backed VRAM.
- [ ] Keep the prototype independent of arbitrary third-party game processes.

## Phase 4 — Proton compatibility research

- [ ] Inspect how DXVK and VKD3D-Proton select memory types and use memory priority.
- [ ] Build a repeatable per-game benchmark procedure.
- [ ] Record launch options and environment variables per title.
- [ ] Test whether unified heap changes game compatibility or only reported capacity.
- [ ] Avoid injecting untested allocator patches into all Steam games.

## Phase 5 — Stability and release criteria

- [ ] Test on more than one Renoir system or kernel/Mesa combination.
- [ ] Test long-duration workloads and clean recovery from allocation pressure.
- [ ] Document known limitations and rollback procedures.
- [ ] Publish only verified features; keep unsupported SSD-to-VRAM claims out of release notes.

## Release policy

A feature is not considered complete because a larger heap is reported. It must have repeatable measurements, correctness checks, stability tests, and documented limitations.
