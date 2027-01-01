# RADV Unified Heap Experiment

## Goal

Test Mesa RADV's `radv_enable_unified_heap_on_apu` DRI option on an AMD APU and compare Vulkan heap reporting.

## Initial test result

On the initial Renoir system (SparkyLinux 9, Mesa 26.3.3-1):

- Default view: two heaps, approximately 1.59 GiB and 3.18 GiB.
- Temporary option enabled: one device-local heap, approximately 4.76 GiB.
- Unified heap budget reported: approximately 4.24 GiB.
- The temporary configuration directory was removed after the test.

## Reproduction

This test uses a temporary HOME directory so the option does not modify the user's normal Mesa configuration:

```bash
set -eu

test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT

cat > "$test_home/.drirc" <<'EOF'
<driconf>
  <device driver="radv">
    <application name="Default">
      <option name="radv_enable_unified_heap_on_apu" value="true"/>
    </application>
  </device>
</driconf>
EOF

HOME="$test_home" vulkaninfo 2>/dev/null | awk '
/^GPU0:/ {gpu=1}
/^GPU1:/ {gpu=0}
gpu && /deviceName|memoryHeaps: count|memoryHeaps\[|size   =|budget =|usage  =|flags:/ {
    print
}
'
```

The GPU index can vary between machines. Confirm the device name and PCI identity before interpreting a result. The sample above uses GPU0 because that was the Radeon device in the captured baseline.

## Interpretation

The option changes the Vulkan heap model RADV exposes for an APU. It does not:

- add physical RAM or VRAM;
- reserve the entire reported heap for the GPU;
- make every byte available to every game;
- expose an SSD/HDD as a Vulkan memory heap;
- enable `VK_EXT_pageable_device_local_memory` on Radeon when the driver does not advertise it.

## Required validation

For any performance claim, compare the same game, scene, resolution, graphics settings, Proton version, and driver stack. Record average FPS, 1% lows, frame-time distribution, system RAM, GPU memory counters, and swap I/O.

Do not make this setting persistent until compatibility and stability have been measured.
