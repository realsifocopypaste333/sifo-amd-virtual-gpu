# SIFO AMD Virtual GPU

Research and engineering workspace for exploring GPU memory management on AMD integrated graphics under Linux, with an initial focus on Radeon Renoir (Vega) and Steam/Proton.

> **Status: experimental research.** This project does not turn an SSD or HDD into physical VRAM. It investigates how to use GPU-visible system RAM (GTT), RADV memory heaps, and storage-backed asset streaming safely and measurably.

## Project goals

- Measure AMDGPU and Vulkan memory heaps accurately.
- Evaluate RADV's APU unified-heap option and its effect on Vulkan applications.
- Investigate GTT/system-RAM use for GPU resources.
- Prototype storage-backed texture/asset streaming where applications explicitly support it.
- Test behavior with Steam Proton, DXVK, and VKD3D-Proton without claiming unsupported driver features.
- Keep all experiments reversible, documented, and benchmark-driven.

## Hardware and software baseline

The initial test system was reported by the owner as:

| Component | Observed value |
|---|---|
| Laptop platform | Lenovo machine type 20T7S0SY00 |
| OS | SparkyLinux 9 (Tiamat) |
| Kernel | 7.4.0-rc1-drmfixes |
| GPU | AMD Radeon Graphics, Renoir (integrated GPU) |
| Kernel driver | `amdgpu` |
| Vulkan driver | Mesa RADV 26.3.3-1 |
| Vulkan API | 1.4.363 |
| Physical memory modules | 2 × 4 GiB DDR4-3200 reported by SMBIOS |
| Visible VRAM reported by AMDGPU | 2 GiB |
| AMDGPU GTT total reported | approximately 2.76 GiB |

Values are observations from one machine and one software configuration, not universal Renoir specifications. Re-run the audit scripts before comparing results after driver or kernel updates.

## Confirmed experiments

### RADV APU unified heap

A temporary per-user Mesa DRI configuration enabled:

`radv_enable_unified_heap_on_apu=true`

On the test system, `vulkaninfo` then reported one device-local heap of approximately **4.76 GiB**, with an estimated heap budget of approximately **4.24 GiB**, instead of two heaps of approximately 3.18 GiB and 1.59 GiB.

This changes how RADV exposes/accounts for the APU memory pool to Vulkan. It does **not** add physical memory, guarantee that a game can use the entire reported budget, or make the SSD part of the GPU memory heap.

The test was temporary; the project should not assume the option is enabled globally.

### Vulkan extension availability

The test system reported:

- `VK_EXT_memory_priority` on Radeon GPU0 and llvmpipe GPU1.
- `VK_EXT_pageable_device_local_memory` only on llvmpipe GPU1, not on Radeon GPU0.

Do not infer Radeon support from an extension listed for another Vulkan physical device. Always inspect extensions and features per physical device.

## Memory model

| Layer | What it is | GPU use |
|---|---|---|
| VRAM / UMA carve-out | Firmware-reserved system memory visible as the APU's local graphics memory | Direct GPU memory domain |
| GTT | System RAM mapped for GPU access through AMDGPU/GPUVM | GPU-accessible, subject to driver and allocation constraints |
| System RAM | General-purpose host memory | Can supply data/resources through supported Vulkan/driver paths |
| ZRAM / Zswap | Compressed memory and swap mechanisms | Host memory management; not VRAM |
| NVMe SSD / HDD | Block storage | Asset source/cache or swap backing; not directly load/store-addressable VRAM |

### What the project will and will not claim

**In scope**
- Vulkan heap and budget inspection.
- RADV/AMDGPU GTT behavior.
- Unified heap experiments on supported Mesa builds.
- Texture and asset streaming from storage into RAM/GPU resources.
- Application-specific integration with Vulkan, DXVK, or VKD3D-Proton where technically supported.

**Out of scope as a claimed capability**
- Presenting SSD/HDD capacity as physical VRAM.
- Claiming generic Steam/Proton games can transparently page VRAM to SSD.
- Claiming that increasing swap increases a game's Vulkan device-local heap.
- Treating llvmpipe capabilities as Radeon capabilities.

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── architecture.md
│   ├── hardware-profile.md
│   └── roadmap.md
├── experiments/
│   └── radv-unified-heap/
│       └── README.md
└── scripts/
    └── vulkan-memory-audit.sh
```

## Safety and reproducibility

- Start with read-only diagnostics.
- Keep experimental Mesa configuration temporary until its effect is measured.
- Do not change BIOS UMA allocation, kernel parameters, or swap layout without recording the original values and providing a rollback.
- Record the exact kernel, Mesa, RADV, Vulkan loader, Proton, and game versions for every benchmark.
- Do not run GPU memory stress tests while important data is being written to external storage.
- An increase in reported heap size is not proof of improved FPS or lower stutter.

## Quick start

Clone the repository:

```bash
git clone https://github.com/realsifocopypaste333/sifo-amd-virtual-gpu.git
cd sifo-amd-virtual-gpu
```

Run the read-only Vulkan memory audit:

```bash
bash scripts/vulkan-memory-audit.sh
```

## Current project phase

**Phase 0 — Baseline and capability discovery.**

The next engineering steps are to add per-device Vulkan heap/extension reporting, validate the unified-heap option on the target RADV build, and create a reproducible Proton benchmark before attempting any persistent configuration.

## Disclaimer

SIFO AMD Virtual GPU is an experimental community research project. It is not an AMD, Mesa, Valve, or Lenovo product. AMDGPU, Mesa, Vulkan, Steam, Proton, DXVK, and VKD3D-Proton remain the respective projects' own software and trademarks.
