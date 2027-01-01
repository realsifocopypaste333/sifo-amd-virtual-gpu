# Architecture

## Purpose

SIFO AMD Virtual GPU explores practical ways to make better use of memory already accessible to an AMD APU GPU, and to stream larger game assets from storage. It is not a kernel driver and does not create physical VRAM from a disk.

## Memory tiers

### 1. Local graphics memory / UMA carve-out

An AMD APU reserves or exposes a region of system memory as local graphics memory. Firmware setup controls some UMA allocation decisions where the platform exposes those settings. Changing the carve-out changes the memory available to the operating system, so it must be tested conservatively.

### 2. GTT and host-visible memory

AMDGPU manages GPU virtual address spaces and system-memory mappings. Vulkan exposes memory heaps and memory types chosen by the driver. Depending on the APU and RADV implementation, memory may be visible to both CPU and GPU.

GTT is not an unlimited pool. The reported GTT total, Vulkan heap size, and Vulkan heap budget are different measurements and must not be added together blindly.

### 3. RADV unified heap option

Mesa RADV provides the APU option `radv_enable_unified_heap_on_apu` on the tested build. The option can expose one unified device-local heap to Vulkan rather than separate heaps.

Observed on the initial machine:

- Standard RADV view: heap 0 approximately 1.59 GiB (not flagged device-local), heap 1 approximately 3.18 GiB (device-local).
- Temporary unified-heap test: one device-local heap approximately 4.76 GiB; reported budget approximately 4.24 GiB.

The option changes Vulkan's memory-heap presentation/accounting for the APU. It does not create additional physical memory or make every allocation resident at once. A game can still fail allocation or cause system-memory pressure.

### 4. Storage-backed assets

An NVMe SSD or HDD is a block device, not a Vulkan memory heap. A viable design is explicit streaming:

1. Keep compressed or source assets on storage.
2. Read selected chunks asynchronously.
3. Decode/decompress into host RAM.
4. Upload or map resources through supported Vulkan/driver mechanisms.
5. Retire unused GPU resources and reuse cache slots.

This design requires application or engine integration. It does not transparently change the memory behavior of arbitrary Proton games.

## Proton integration

Typical translation paths:

- Direct3D 9/10/11: Proton commonly uses DXVK to translate to Vulkan.
- Direct3D 12: Proton commonly uses VKD3D-Proton to translate to Vulkan.

A per-game launch option or environment variable can affect diagnostics, but cannot add missing driver capabilities. SIFO should measure actual per-device Vulkan features and test specific games.

## Memory priority and pageable memory

The initial Radeon physical device reported `VK_EXT_memory_priority`. It did not report `VK_EXT_pageable_device_local_memory`. The latter appeared only for the llvmpipe CPU Vulkan device in the same system report.

Never infer a feature for Radeon from an extension reported by another physical device. Enumerate extensions and feature structs for the exact physical device used by the game.

## Safety and measurement rules

- No global driver or kernel changes during the first measurement phase.
- Use temporary per-user RADV configuration for isolated tests.
- Record before/after Vulkan heaps, heap budgets, system RAM use, swap activity, frame time, and game stability.
- A higher reported heap is not a performance result. FPS and frame-time tests are required.
- Test external drives only after ensuring writes are complete and filesystems are safely unmounted.
