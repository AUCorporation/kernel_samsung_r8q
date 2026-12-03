#!/usr/bin/env bash
set -euo pipefail

VMLINUX="${1:-out/vmlinux}"
SYSMAP="${2:-out/System.map}"

if [ ! -f "$SYSMAP" ]; then
  echo "UYARI: System.map bulunamadı, sembol kontrolü atlanıyor."
  exit 0
fi

echo "=== Vanadium Yapılandırma Kontrolü ==="
if grep -qi "vanadium" out/.config; then
  echo "OK: Vanadium yapılandırma bayrakları aktif."
else
  echo "BİLGİ: out/.config içinde açık vanadium bayrağı tespit edilmedi."
fi

echo "=== KernelSU Sembol Kontrolü ==="
if grep -q "^CONFIG_KSU=y" out/.config; then
  grep -m 5 -E "ksu_handle_|kernelsu" "$SYSMAP" || {
    echo "HATA: CONFIG_KSU=y aktif ancak KSU sembolleri vmlinux içinde bulunamadı!"
    exit 1
  }
  echo "OK: KernelSU sembolleri doğrulandı."
fi

echo "=== SuSFS Sembol Kontrolü ==="
if grep -q "^CONFIG_KSU_SUSFS=y" out/.config; then
  grep -m 5 -E "susfs_" "$SYSMAP" || {
    echo "HATA: CONFIG_KSU_SUSFS=y aktif ancak SuSFS sembolleri vmlinux içinde bulunamadı!"
    exit 1
  }
  echo "OK: SuSFS sembolleri doğrulandı."
fi

echo "=== NoMount Sembol Kontrolü ==="
if grep -qiE "^CONFIG_.*NOMOUNT=y" out/.config; then
  grep -m 5 -iE "nomount" "$SYSMAP" || {
    echo "HATA: NoMount yapılandırması aktif ancak sembolleri vmlinux içinde bulunamadı!"
    exit 1
  }
  echo "OK: NoMount sembolleri doğrulandı."
fi