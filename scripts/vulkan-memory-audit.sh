#!/usr/bin/env bash
# SIFO AMD Virtual GPU - read-only Vulkan / AMDGPU memory audit.
# No packages are installed and no system configuration is changed.

set -u
export LC_ALL=C

if [[ -t 1 ]]; then
  RESET=$'\033[0m'
  BOLD=$'\033[1m'
  CYAN=$'\033[36m'
  GREEN=$'\033[32m'
  YELLOW=$'\033[33m'
  RED=$'\033[31m'
else
  RESET='' BOLD='' CYAN='' GREEN='' YELLOW='' RED=''
fi

title() {
  printf '\n%b%s%b\n' "$CYAN$BOLD" "$1" "$RESET"
}

have() {
  command -v "$1" >/dev/null 2>&1
}

bytes_to_mib() {
  awk -v b="$1" 'BEGIN { printf "%.1f MiB", b / 1048576 }'
}

printf '%b\n' "${CYAN}${BOLD}SIFO AMD VIRTUAL GPU — READ-ONLY AUDIT${RESET}"
printf 'Host: %s\nKernel: %s\nDate: %s\n' \
  "$(hostname)" "$(uname -r)" "$(date -Is 2>/dev/null || date)"

if [[ -r /etc/os-release ]]; then
  . /etc/os-release
  printf 'OS: %s\n' "${PRETTY_NAME:-unknown}"
fi

title "1. Vulkan loader and physical devices"
if have vulkaninfo; then
  vulkaninfo --summary 2>&1 | sed -n '1,140p'
else
  printf '%b\n' "${YELLOW}vulkaninfo not found; install vulkan-tools to enable this section.${RESET}"
fi

title "2. Per-device memory extensions"
if have vulkaninfo; then
  vulkaninfo 2>/dev/null | awk '
    /^GPU[0-9]+:/ { gpu=$0; print "\n" gpu }
    /deviceName[[:space:]]*=/ { print "  " $0 }
    /VK_EXT_memory_budget|VK_EXT_memory_priority|VK_EXT_pageable_device_local_memory|VK_KHR_buffer_device_address/ {
      print "  " $0
    }
  '
else
  echo "Skipped: vulkaninfo unavailable."
fi

title "3. Radeon Vulkan heap sizes and budgets"
if have vulkaninfo; then
  vulkaninfo 2>/dev/null | awk '
    /^GPU[0-9]+:/ {
      gpu=$0
      candidate=1
      target=0
      in_heaps=0
    }
    candidate && /deviceName[[:space:]]*=.*AMD Radeon/ {
      target=1
      print gpu " " $0
    }
    target && /memoryHeaps: count/ {
      in_heaps=1
      print
    }
    target && in_heaps && /(memoryHeaps\[|size[[:space:]]*=|budget[[:space:]]*=|usage[[:space:]]*=|MEMORY_HEAP_DEVICE_LOCAL_BIT)/ {
      print
    }
    target && in_heaps && /memoryTypes: count/ {
      in_heaps=0
    }
    /^GPU[0-9]+:/ && $0 != gpu {
      candidate=1
      target=0
      in_heaps=0
    }
  '
else
  echo "Skipped: vulkaninfo unavailable."
fi

title "4. AMDGPU sysfs memory counters"
found=0
for f in /sys/class/drm/card*/device/mem_info_*; do
  [[ -r "$f" ]] || continue
  found=1
  value="$(cat "$f" 2>/dev/null || true)"
  printf '%-30s %12s bytes (%s)\n' \
    "${f##*/}" "$value" "$(bytes_to_mib "$value")"
done
[[ "$found" == 0 ]] && echo "No AMDGPU memory counters found."

title "5. AMD PCI display and USB controllers"
if have lspci; then
  lspci -nnk | grep -i -A4 -E 'VGA compatible controller|Display controller|USB controller' || true
else
  echo "lspci not installed."
fi

title "6. System RAM and swap"
if have free; then free -h; fi
if have swapon; then
  echo
  swapon --show
fi

title "7. zswap state"
for f in /sys/module/zswap/parameters/enabled \
         /sys/module/zswap/parameters/max_pool_percent; do
  if [[ -r "$f" ]]; then
    printf '%s: %s\n' "${f##*/}" "$(cat "$f")"
  fi
done

title "8. RADV DRI configuration locations"
for f in "$HOME/.drirc" /etc/drirc; do
  if [[ -r "$f" ]]; then
    echo "--- $f ---"
    grep -nE 'radv_enable_unified_heap_on_apu|<device|<option' "$f" || true
  fi
done

if [[ -d /etc/drirc.d ]]; then
  grep -RniE 'radv_enable_unified_heap_on_apu' /etc/drirc.d 2>/dev/null || true
fi

title "Audit complete"
printf '%b\n' "${GREEN}Read-only: no configuration was changed.${RESET}"
printf '%s\n' "Note: Vulkan heap sizes/budgets are driver-reported values, not physical SSD-backed VRAM."
