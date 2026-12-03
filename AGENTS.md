---
name: r8q-non-gki-kernel-builder
description: Samsung Galaxy S20 FE (r8q / sm8250) LineageOS 24 Non-GKI 4.19 çekirdeği için Vanadium yamaları, manuel KernelSU, SuSFS ve NoMount entegrasyonu ile resmi osm0sis/AnyKernel3 üzerinden flashlanabilir ZIP yayınlama iş akışı.
---

# r8q (sm8250) Non-GKI 4.19 Çekirdek Geliştirme ve Derleme Kuralları

## 1. Rol Dağılımı (Multi-Agent Team)
- **Lider Ajan (Claude Opus / Sonnet):** Çekirdek C/header kaynak kodlarını düzenler, Vanadium yamalarını aktarır, VFS kancalarını (hooks) manuel yerleştirir, SuSFS ve NoMount çakışmalarını çözer ve derleme hatalarını analiz eder.
- **Denetleyici Ajan (Gemini Hidrojen / Neon):** `defconfig` değişikliklerini denetler, `.rej` dosyası kalmadığını doğrular, standart commit mesajlarını oluşturur ve `gh run watch` ile GitHub Actions sürecini izler.

## 2. Zorunlu Teknik Kurallar
1. **Yerel Derleme Yasağı:** Telefon üzerindeki Alpine Linux ortamında kesinlikle `make` ile çekirdek derleme. Tüm derleme işlemleri GitHub Actions üzerinden yürütülmelidir.
2. **Referans Depo İncelemesi:** Yama uygulamadan önce şu dört depoyu `gh` veya `git` ile incele:
   - `https://github.com/LineageOS/android_kernel_samsung_sm8250` (Ana çekirdek kaynağı)
   - `https://github.com/doubledashdot/kernel_samsung_sm8250` (Vanadium yamaları ve sm8250 KernelSU/SuSFS uyarlamaları)
   - `https://github.com/bemerguy/bandido-los-sm8250` (AnyKernel3 cihaz yapılandırması, defconfig ve derleme bayrakları referansı)
   - `https://github.com/osm0sis/AnyKernel3` (Temiz AnyKernel3 tabanı)
3. **Orijinal AnyKernel3 + Bandido Uyarlaması:** Bandido deposundan eski AnyKernel3 klasörünü kopyalamak yerine, doğrudan resmi `osm0sis/AnyKernel3` deposunu klonla ve `anykernel.sh` dosyasını `bemerguy/bandido-los-sm8250` deposundaki `r8q` ayarlarına (`device.name1=r8q`, `device.name2=r8qxx`, `device.name3=r8qxxx`, `block=/dev/block/bootdevice/by-name/boot;`, `is_slot_device=0;`) göre uyarla.
4. **Vanadium Yamaları:** `doubledashdot/kernel_samsung_sm8250` geçmişindeki Vanadium commitlerini (`git log --grep="vanadium"` veya ilgili hardening commitleri) tespit et, `cherry-pick` veya temiz yama olarak uygula ve `defconfig` bayraklarını eşitle.
5. **Non-GKI 4.19 Manuel Hook Kuralı:** `CONFIG_KPROBES` kullanma. KernelSU kancalarını `fs/exec.c`, `fs/open.c`, `fs/read_write.c`, `fs/stat.c` ve `drivers/input/input.c` dosyalarına manuel olarak yerleştir.
6. **Kör Yama Yasağı:** `git apply` veya `patch -p1` çalıştırıldığında `.rej` dosyası oluşursa işlemi zorlama. İlgili fonksiyonun tamamını oku; Vanadium, SuSFS (`CONFIG_KSU_SUSFS`) ve NoMount çağrılarının birlikte çalışacağı şekilde kodu elle birleştir.
7. **Samsung r8q Defconfig Yapısı:** Yapılandırma bayraklarını (`CONFIG_KSU=y`, `CONFIG_KSU_SUSFS=y` vb.) hem `arch/arm64/configs/vendor/samsung/r8q.config` (veya aktif `r8q` defconfig dosyasına) hem de birleştirilmiş yapılandırmaya eksiksiz işle.

## 3. Atomik Commit ve CI/CD Döngüsü
Her katman ayrı bir commit olarak işlenmelidir. Bir katman GitHub Actions üzerinde yeşil onay (`completed / success`) almadan sonraki katmana geçilmez:
- **Adım 1:** Stok `LineageOS/android_kernel_samsung_sm8250` + resmi `osm0sis/AnyKernel3` (Bandido `r8q` ayarlarıyla yapılandırılmış) + `.github/workflows/build_r8q.yml`
- **Adım 2:** `doubledashdot/kernel_samsung_sm8250` kaynaklı Vanadium yamalarının entegrasyonu
- **Adım 3:** Manuel KernelSU entegrasyonu
- **Adım 4:** SuSFS (`kernel-4.19` dalı) entegrasyonu
- **Adım 5:** NoMount entegrasyonu ve VFS çakışma çözümü
- **Adım 6:** Sembol doğrulaması ve Release yayını

Her `git push` sonrası şu komutlarla süreci takip et:
`gh run watch --exit-status || gh run view --log-failed`

Derleme başarısız olursa `gh run view --log-failed` çıktısındaki derleyici hatasını analiz et, yalnızca ilgili dosyayı düzelt ve yeni bir düzeltme commiti gönder.