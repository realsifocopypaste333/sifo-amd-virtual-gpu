# Initial Hardware Profile

This document records the first user-provided audit. It describes one test laptop and must be refreshed after changes to firmware, kernel, Mesa, RAM, or storage.

## Platform

| Item | Observed value |
|---|---|
| Lenovo machine type / product | 20T7S0SY00 |
| BIOS | R1AET42W (1.18), reported date 2022-03-03 |
| Distribution | SparkyLinux 9 (Tiamat) |
| Kernel | 7.4.0-rc1-drmfixes |
| GPU | AMD/ATI Renoir, Radeon Vega integrated graphics |
| PCI GPU ID | 1002:1636 |
| Kernel graphics driver | amdgpu |
| Vulkan driver | RADV |
| Mesa | 26.3.3-1 |
| Vulkan instance version | 1.4.363 |

## Physical memory

SMBIOS reported two 4 GiB DDR4-3200 memory devices (one listed in channel A and one in channel B). Linux reported approximately 5.5 GiB usable memory in the captured session. The difference between installed and OS-usable memory may include firmware/hardware reservations and must not be treated as missing DIMM capacity without further investigation.

## AMDGPU memory counters

Captured values:

| Counter | Value |
|---|---:|
| `mem_info_vram_total` | 2,048 MiB |
| `mem_info_vram_used` | approximately 434 MiB |
| `mem_info_vis_vram_total` | 2,048 MiB |
| `mem_info_gtt_total` | approximately 2,828 MiB |
| `mem_info_gtt_used` | approximately 93 MiB |

These are driver counters. They are not interchangeable with Vulkan heap budgets.

## RADV Vulkan heaps

With the default RADV APU heap layout:

| Heap | Size | Budget | Device-local flag |
|---|---:|---:|---|
| 0 | approximately 1.59 GiB | approximately 1.42 GiB | No |
| 1 | approximately 3.18 GiB | approximately 2.83 GiB | Yes |

With temporary `radv_enable_unified_heap_on_apu=true`:

| Heap | Size | Budget | Device-local flag |
|---|---:|---:|---|
| 0 | approximately 4.76 GiB | approximately 4.24 GiB | Yes |

The unified heap result was observed using a temporary DRI configuration and `vulkaninfo`. It is not proof that all of the heap is physically reserved, available simultaneously, or usable by every game.

## Vulkan extensions

Per-device inspection showed:

| Extension | Radeon RADV | llvmpipe |
|---|---|---|
| `VK_EXT_memory_priority` | Present | Present |
| `VK_EXT_pageable_device_local_memory` | Not present | Present |

The project must keep these per-device results separate.

## Swap and compression

At the time of the memory audit:

- `/swapfile_ollama`: 4 GiB, 0 used.
- `/dev/nvme0n1p6`: approximately 13.7 GiB, 0 used.
- `/dev/zram0`: approximately 2.8 GiB, approximately 1.7 MiB used.
- zswap: enabled, `max_pool_percent=20`.

Swap capacity does not contribute to the Radeon Vulkan memory heap.
