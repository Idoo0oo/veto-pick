# VetoPick — Rencana Pengujian End-to-End (Emulator Android ↔ PWA di HP Asli)

## Overview
Panduan dan rencana pengujian *end-to-end* untuk menguji seluruh fitur **VetoPick** di branch `feature/remote-veto-pwa` dengan skenario nyata dua perangkat berbeda:
- **Perangkat 1 (Host — App Android)**: Emulator Android yang sudah aktif di PC (`emulator-5554`).
- **Perangkat 2 (Tamu — Web PWA)**: Browser di **HP asli Anda** (Android Chrome atau iPhone Safari) tanpa install aplikasi.
- **Perangkat 3 (Opsional — Simulasi Grup 3 Orang)**: Tab **Incognito** di browser PC (agar mendapat UID *Anonymous Auth* berbeda).

## Project Type
- **MOBILE + WEB PWA (QA & E2E Verification Plan)**
- **Primary Agent**: `@test-engineer` + `@mobile-developer`
- **Target Branch**: `feature/remote-veto-pwa`

---

## Arsitektur Skenario Test (Emulator ↔ HP Asli)

```mermaid
flowchart LR
    PC["Emulator Android (emulator-5554)<br/>flutter run -d emulator-5554"] -->|"1. Buat Room Remote"| FB["Firebase Spark Free<br/>Firestore + Anonymous Auth"]
    FB -->|"2. Dapat kode 6 huruf<br/>https://vetopick-app.web.app/#/r/KODE"| WA["Ketik / Kirim Link ke HP"]
    WA --> HP["HP Asli Anda (Chrome / Safari)<br/>PWA Standalone — Tanpa Install"]
    HP -->|"3. Secret Veto Rahasia"| FB
    FB -->|"4. Live Update Real-Time"| PC
    PC -->|"5. Host Tap Ungkap Hasil"| FB
    FB -->|"6. Poster DEAL! Sinkron"| HP
```

> **Kenapa HP Asli Lebih Baik Membuka URL Firebase Hosting (`https://vetopick-app.web.app`) daripada `localhost` / IP LAN?**
> 1. **HTTPS Wajib untuk PWA & Clipboard**: Fitur *Add to Home Screen (PWA Standalone)* dan tombol *Salin Link/Hasil* (`Clipboard`) di Safari iOS & Chrome Android hanya berjalan penuh di HTTPS.
> 2. **Tanpa Masalah Firewall Windows**: Tidak perlu buka port firewall PC atau pastikan HP & PC berada di 1 Wi-Fi yang sama.
> 3. **Firestore Rules Teruji Nyata**: Sekaligus memvalidasi [firestore.rules](file:///c:/Users/User01/projects/hello_app/firestore.rules) di server produksi *Spark Free*.

---

## Success Criteria
- [ ] `firestore.rules` dan `build/web/` berhasil ter-deploy ke `https://vetopick-app.web.app`.
- [ ] App VetoPick berjalan mulus di `emulator-5554` tanpa crash atau overflow.
- [ ] Link `#/r/<KODE>` dibuka di **HP asli** langsung mendarat di layar **Veto Rahasia** (melewati Onboarding & Home, tanpa login).
- [ ] Nama peserta dari HP asli muncul **real-time (< 2 detik)** di Lobby Emulator tanpa refresh.
- [ ] Saat Host menekan **Ungkap Hasil** di Emulator, poster **`DEAL!`** langsung tampil sinkron di **HP asli** dan **Emulator**.
- [ ] Mode offline (*Pass-the-Phone 1 HP*, *Pilih Sendiri*, *Custom Deck*, *Smart Cooldown*) tetap 100% berfungsi saat Emulator masuk **Airplane Mode**.

---

## Tech Stack & Tools Pengujian
- **Automated Suite**: `flutter analyze`, `flutter test` (19 tests)
- **Android Host**: `emulator-5554` (AVD tersedia: `Medium_Phone_API_37.0`, `Pixel_5`)
- **Web PWA Guest**: `https://vetopick-app.web.app` (Firebase Hosting Spark Free)

## File Structure (Terkait Pengujian)
```text
firestore.rules                        # Aturan keamanan Firestore yang wajib di-deploy
firebase.json                          # Target hosting build/web & rules
build/web/                             # Bundle PWA release hasil flutter build web --release
build/app/outputs/flutter-apk/         # APK debug hasil flutter build apk --debug
test/                                  # 6 file automated test (19 cases)
```

---

## Task Breakdown (Urutan Eksekusi Testing)

### T1 — Deploy Firestore Rules & Web PWA (Wajib Pertama!)
- **Agent**: `@mobile-developer` | **Priority**: P0 (Blocker) | **Dependencies**: `build/web` sudah jadi
- **INPUT**: `firestore.rules`, `firebase.json`, `.firebaserc`, `build/web/`.
- **OUTPUT**: Rules aktif di Firestore & PWA live di `https://vetopick-app.web.app`.
- **Perintah PowerShell**:
  ```powershell
  firebase deploy --only firestore:rules,hosting
  ```
- **VERIFY**: Terminal menampilkan `Deploy complete!` dan membuka `https://vetopick-app.web.app` di browser HP menampilkan layar VetoPick bertema *Warm Paper* (`#F6F3EB`).
- *(Catatan penting: Karena Firestore awal dibuat dalam **Production Mode**, jika langkah ini dilewati maka buat/baca room akan terkena error `permission-denied`!)*

### T2 — Jalankan App Android di Emulator (`emulator-5554`)
- **Agent**: `@mobile-developer` | **Priority**: P0 | **Dependencies**: `emulator-5554` aktif
- **INPUT**: Source code branch `feature/remote-veto-pwa`.
- **OUTPUT**: VetoPick terpasang & berjalan live di `emulator-5554`.
- **Perintah PowerShell**:
  ```powershell
  flutter run -d emulator-5554
  ```
  *(Alternatif cepat tanpa hot-reload: `& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" -s emulator-5554 install -r build\app\outputs\flutter-apk\app-debug.apk`)*
- **VERIFY**: Aplikasi terbuka dengan nama `VetoPick`, font *Bricolage Grotesque* + *Plus Jakarta Sans* + *IBM Plex Mono* tampil rapi tanpa error di console.

### T3 — E2E Skenario 1: Remote Veto Real-Time (Emulator Host ↔ HP Asli Guest)
- **Agent**: `@test-engineer` | **Priority**: P1 | **Dependencies**: T1, T2
- **INPUT**: Emulator di Home Hub + HP asli terhubung internet.
- **OUTPUT**: 1 siklus penuh *Simultaneous Secret Veto* lintas device berhasil sampai **`DEAL!`**.
- **Langkah Uji**:
  1. **Di Emulator (Host)**: Pilih deck *Makan Apa Hari Ini?* → tap **Veto Remote (1 Link WA)** → isi nama Host (mis. `Dimas`), pilih `MAKS 2 CORET` → tap **Buat Room & Dapatkan Link**.
  2. Catat **Kode 6 Huruf** (mis. `K7M9PQ`).
  3. **Di HP Asli (Guest)**: Buka `https://vetopick-app.web.app/#/r/K7M9PQ` di Chrome (Android) atau Safari (iPhone).
     - ✅ Pastikan **langsung masuk** layar `VETO RAHASIA • K7M9PQ` (tanpa Onboarding, tanpa login!).
  4. **Di HP Asli**: Isi nama panggilan (mis. `Raka`), tap 2 opsi hingga muncul stempel **`VETOED`**, lalu coba tap opsi ke-3 → ✅ pastikan muncul SnackBar *"Maksimal 2 coretan"*.
  5. **Di HP Asli**: Tap **Kunci 2 Coretan Rahasia** → ✅ layar HP berubah ke **`TERKUNCI`** (*Menunggu Dimas mengungkap hasil*).
  6. **Cek Emulator**: ✅ Nama **`Raka`** + status `SUDAH CORET` langsung muncul otomatis tanpa refresh, dan tombol bawah berubah jadi `Ungkap Hasil Sekarang (1)`.
  7. **Di Emulator (Host ikut coret)**: Tap **Ikut Coret** → coret 2 opsi berbeda → tap **Kunci Coretan Rahasia** → kembali ke Lobby (`2 ORANG` sudah submit).
  8. **Di Emulator**: Tap **Ungkap Hasil Sekarang (2)**.
- **VERIFY**:
  - Jika tersisa 1 opsi dengan 0 coretan → poster **`DEAL!`** langsung muncul otomatis di **Emulator DAN HP asli**.
  - Jika tersisa > 1 opsi dengan 0 coretan → di Emulator muncul tombol **Acak 1 Pemenang Sekarang** (atau tap manual 1 finalis), sedangkan di HP asli muncul *"Menunggu Dimas menentukan tie-break..."*; begitu Emulator tap acak/pilih → **HP asli langsung sinkron berubah ke poster `DEAL!`**!

### T4 — E2E Skenario 2: Simulasi 3 Orang + Uji Tie-Break & Minimum-Veto Fallback
- **Agent**: `@test-engineer` | **Priority**: P2 | **Dependencies**: T3
- **INPUT**: Room baru di Emulator dengan deck kecil (3 opsi, `MAKS 1 CORET`).
- **OUTPUT**: Terbukti anti-deadlock walau semua opsi terkena veto.
- **Langkah Uji**:
  1. Host di Emulator coret Opsi 1.
  2. HP asli (Guest 1) coret Opsi 2.
  3. Browser PC **jendela Incognito** (Guest 2) buka link yang sama dan coret Opsi 3.
  4. Host tap **Ungkap Hasil** → ✅ sistem menampilkan mode **SERI — PALING SEDIKIT DICORET (1×)** dan Host bisa selesaikan lewat 1 tap tie-break tanpa macet!
- **VERIFY**: Tidak ada crash atau layar kosong saat semua opsi diveto.

### T5 — E2E Skenario 3: PWA Installability & Edge Cases di HP Asli
- **Agent**: `@test-engineer` | **Priority**: P2 | **Dependencies**: T1
- **Langkah Uji**:
  1. **Add to Home Screen**: Di Chrome Android (menu `⋮` → *Add to Home screen*) atau Safari iOS (Share → *Add to Home Screen*), pasang ikon VetoPick lalu buka → ✅ tampil layar penuh (*standalone*) tanpa address bar browser.
  2. **Gabung Kode Manual**: Di HP asli (dari Beranda PWA) atau Emulator, tap **`GABUNG KODE`**, masukkan kode 6 huruf → ✅ langsung masuk room.
  3. **Kode Salah**: Buka `https://vetopick-app.web.app/#/r/ZZZZZZ` → ✅ tampil kartu *"Room tidak ditemukan"* + tombol kembali ke Beranda.
  4. **Mobile Frame Desktop**: Buka `https://vetopick-app.web.app` di browser laptop/PC → ✅ tampilan terbingkai rapi di tengah selebar `480px` (tidak melar aneh).
- **VERIFY**: Seluruh edge-case tampil rapi di Light (*Warm Paper*) & Dark (*Deep Ink*) mode.

### T6 — E2E Skenario 4: Mode Offline & Regresi di Emulator
- **Agent**: `@test-engineer` | **Priority**: P2 | **Dependencies**: T2
- **Langkah Uji**:
  1. Aktifkan **Airplane Mode** pada `emulator-5554`.
  2. Jalankan **Veto Bareng (2–4 Orang)** (*Pass-the-Phone*: geser kiri coret, geser kanan lihat lain, layar serah HP, sampai `DEAL!`).
  3. Jalankan **Pilih Sendiri (15 Detik)** (*Filter Energi × Budget × Waktu → Duel A vs B → DEAL!*).
  4. Buat 1 **Custom Deck** baru, lalu tutup & buka ulang app → ✅ deck & riwayat + *Smart Cooldown* tetap tersimpan lokal.
  5. Tap **Veto Remote** saat offline → ✅ gagal dengan pesan error ramah (tidak crash).
  6. Matikan Airplane Mode, uji tombol **Bagikan APK** (`ShareApkSheet`) & toggle **Tema (Sistem / Terang / Gelap)**.
- **VERIFY**: Zero crash, zero overflow, seluruh fitur offline & share APK tetap utuh.

---

## Troubleshooting Cepat (Jika Menemui Error Saat Testing)
| Gejala | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| `permission-denied` saat buat/baca room | `firestore.rules` belum di-deploy ke Firebase | Jalankan `firebase deploy --only firestore:rules` |
| `auth/operation-not-allowed` / `admin-restricted-operation` | *Anonymous Sign-In* belum diaktifkan | Firebase Console → Authentication → Sign-in method → Enable **Anonymous** |
| Link di HP masih versi lama / tidak update | Cache Service Worker PWA | Tutup tab, *hard refresh* (Chrome) atau hapus cache situs untuk `vetopick-app.web.app` |
| Emulator gagal konek Firebase | Jaringan emulator bermasalah | Cek Wi-Fi emulator atau jalankan *Cold Boot* AVD |

---

## Phase X: Manual E2E Sign-Off Checklist
- [ ] `firebase deploy --only firestore:rules,hosting` sukses (`https://vetopick-app.web.app` live).
- [ ] `flutter run -d emulator-5554` berjalan lancar tanpa error/overflow.
- [ ] Skenario **Emulator Host ↔ HP Asli PWA Guest** sinkron real-time hingga **`DEAL!`**.
- [ ] Skenario **Tie-Break / Semua Opsi Diveto** selesai tanpa deadlock.
- [ ] **PWA Add to Home Screen** di HP asli tampil *standalone* & *responsive frame* di PC rapi.
- [ ] **Mode Offline** (*Pass-the-Phone*, *Solo Bracket*, *Custom Deck*, *Smart Cooldown*) lulus 100% di Airplane Mode.
- [ ] Jika semua lulus, siap merge `feature/remote-veto-pwa` → `main`!
