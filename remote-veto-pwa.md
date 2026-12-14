# VetoPick — Remote Live Room (1-Link) & Flutter Web PWA Plan

## Overview
Menambahkan mode **Veto Remote (1-Link)** dan dukungan **Flutter Web PWA** ke dalam 1 codebase VetoPick yang sudah ada, sehingga teman/pasangan di lokasi berbeda (Android, iPhone/iOS, maupun Laptop) cukup **klik 1 link di WhatsApp tanpa install aplikasi dan tanpa login** untuk melakukan **Simultaneous Secret Veto** secara real-time, dengan biaya **Rp 0** (Firebase Spark Free + Firebase Hosting, tanpa perlu daftar Play Store / App Store dulu).

Mode lokal yang sudah ada (*Pass-the-Phone Veto*, *Solo Context Filter & Bracket*, *Custom Decks*, dan *Smart Cooldown*) tetap dipertahankan **100% offline-first**.

## Project Type
- **MOBILE + WEB PWA** (1 Codebase Flutter — Android, iOS Browser/PWA, & Desktop Browser)
- **Primary Agent**: `@mobile-developer` (Flutter UI, responsive mobile-frame wrapper, Firebase integration)
- **Supporting Agents**: `@security-auditor` (Firestore Security Rules & Anonymous Auth), `@test-engineer` (unit tests `RemoteVetoResolver` & widget tests)

---

## Architecture & Key Decisions (ADR Summary)

```mermaid
flowchart TD
    H["Host (Android APK / Web PWA)"] -->|"Pilih Deck + Set Kuota Veto K"| C["Create Room di Firestore<br/>rooms/{ROOM_CODE} (TTL 24j)"]
    C --> L["Bagikan 1 Link ke WA:<br/>https://app.web.app/#/r/K7M9PQ"]
    L --> G1["Teman 1 (iPhone Safari)<br/>Anonymous Auth diam-diam"]
    L --> G2["Teman 2 (Android Chrome)<br/>Anonymous Auth diam-diam"]
    G1 & G2 -->|"Secret Veto maks K opsi<br/>(Kapan saja, tanpa antre)"| V["Simpan ke subkoleksi<br/>rooms/{CODE}/votes/{uid}"]
    V --> R["Host tap 'Ungkap Hasil'<br/>(atau otomatis saat target terpenuhi)"]
    R --> W["RemoteVetoResolver:<br/>• 1 survivor 0-veto → DEAL!<br/>• >1 survivor → Tie-break / Bracket<br/>• 0 survivor → Opsi paling sedikit diveto"]
```

### 1. Mekanisme Simultaneous Secret Veto (Anti-Deadlock)
- **Kuota Veto (`maxVetoesPerUser`)**: Default otomatis `max(1, (N / 3).floor())` (mis. 6–8 opsi → tiap orang bisa coret maksimal 2 opsi *hard-no*), bisa diatur Host saat buat room.
- **Tanpa Antre Kaku**: Teman bisa membuka link beda menit/jam dan langsung mencoret opsinya sendiri secara rahasia.
- **Kontrol Host Fleksibel**: Host melihat counter live (*"3 orang sudah submit: Andi, Budi, Citra"*) tanpa melihat siapa mencoret apa, dan bisa menekan **Ungkap Hasil Sekarang** kapan saja (tidak macet walau 1 teman di grup tidak ikut buka link).
- **Algoritma Resolusi (`RemoteVetoResolver`)**:
  1. Hitung jumlah veto tiap opsi.
  2. Jika ada **tepat 1 opsi** dengan `0` veto → langsung **DEAL! Pemenang mutlak**.
  3. Jika ada **≥ 2 opsi** dengan `0` veto → tampilkan daftar *Finalis Aman* + tombol 1-tap **Acak Finalis** atau **Adu Cepat Bracket** oleh Host.
  4. Jika **semua opsi kena minimal 1 veto** → ambil opsi dengan **jumlah veto paling sedikit** (*Paling Sedikit Ditolak*) lalu selesaikan lewat tie-break agar tidak pernah buntu.

### 2. Keamanan & Guardrail Biaya Rp 0 (Firebase Spark Free)
- **Zero-Login UX**: Memakai **Firebase Anonymous Authentication** diam-diam di balik layar saat buka link — tamu cukup ketik nama panggilan 1 kata, tanpa daftar email/password/Google.
- **Firestore Security Rules (`firestore.rules`)**:
  - `allow list: if false` pada koleksi `rooms` (room hanya bisa diakses oleh yang tahu kode 6 karakter di link).
  - Tamu hanya boleh menulis dokumen `rooms/{code}/votes/{request.auth.uid}` selama `status == 'open'` dan jumlah `vetoedOptionIds.size() <= maxVetoesPerUser`.
  - Hanya `hostUid` yang boleh mengubah `status` menjadi `'revealed'` dan menetapkan `winnerOptionId`.
- **Auto-Expire 24 Jam (100% Spark Free — Tanpa Kartu Kredit)**: Fitur *Firestore TTL Policy* bawaan memerlukan paket Blaze, jadi agar tetap **100% Spark Free (Rp 0)**, setiap room menyimpan `expiresAt` (`createdAt + 24 jam`) yang divalidasi langsung oleh `firestore.rules` (`request.time < resource.data.expiresAt`) dan client (room yang lewat 24 jam otomatis tampil sebagai kedaluwarsa & tidak bisa menerima vote lagi; 1 GiB storage Spark Free muat ratusan ribu room teks kecil).

### 3. Responsive Web PWA & WhatsApp Link Preview
- **Mobile-Frame Web Wrapper**: Di browser desktop/tablet, seluruh layar VetoPick dibatasi lebar maksimal `480px` di tengah canvas *Warm Paper* / *Deep Ink* agar estetika tiket editorial [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md) tetap presisi dan bebas pecah.
- **Deep Link Langsung ke Tamu**: URL `#/r/<CODE>` langsung membuka `RemoteJoinScreen` tanpa memaksa tamu melewati `OnboardingScreen` atau `HomeScreen`.
- **PWA Manifest & Open Graph**: `web/manifest.json` (`standalone`, warna `#F6F3EB`) + meta `og:title` / `og:description` di `web/index.html` supaya link yang ditempel di WhatsApp tampil menarik dan meyakinkan.

---

## Pre-Flight Setup & Branch Strategy (Wajib Sebelum Eksekusi)

### 1. Git Branch Baru (Jangan Kerja di `main`)
Branch `main` dipertahankan sebagai baseline **VetoPick Offline MVP** yang bersih dan stabil. Seluruh pekerjaan fitur remote & PWA dikerjakan di branch terpisah:
```powershell
git checkout -b feature/remote-veto-pwa
```

### 2. Setup Akun & Firebase Console (Manual oleh Anda — ~3 Menit, Rp 0)
1. Buka [Firebase Console](https://console.firebase.google.com/) dan klik **Create a project** (mis. nama: `vetopick-app`) — **tetap di Spark Plan (Gratis)**, jangan upgrade ke Blaze.
2. Aktifkan **Authentication** → tab **Sign-in method** → aktifkan **Anonymous** → *Save*.
3. Aktifkan **Cloud Firestore** → klik **Create database** → pilih lokasi terdekat (mis. `asia-southeast2` Jakarta / `asia-southeast1` Singapore) → pilih **Start in production mode** *(nanti kita deploy `firestore.rules` resmi dari repo)*.
4. Aktifkan **Hosting** → klik **Get started** (cukup aktifkan, deploy dilakukan dari CLI nanti).

### 3. Install CLI di Windows PowerShell (Sekali Saja)
Saat ini `firebase` dan `flutterfire` belum terpasang di mesin Anda. Jalankan di PowerShell:
```powershell
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
```
*(Pastikan `%LOCALAPPDATA%\Pub\Cache\bin` ada di `PATH` Windows agar perintah `flutterfire` dikenali, lalu hubungkan proyek dengan `flutterfire configure --platforms=android,web`.)*

> **Catatan Fleksibel**: Jika Anda belum sempat setup Firebase Console sekarang, kita tetap bisa mengerjakan `R0 → R1 → R2 → R4 → R5 → R6 → R7` lebih dulu menggunakan `InMemoryRemoteRoomRepository` lokal di branch `feature/remote-veto-pwa`, lalu menyambungkan Firebase (`R3`) belakangan!

---

## Success Criteria
- [ ] Host dapat membuat **Room Remote** dari deck mana pun di Home Hub dan menyalin **1 link pendek siap kirim ke WhatsApp** dalam ≤ 2 tap.
- [ ] Teman di **iPhone (Safari)** atau **Android (Chrome)** yang membuka link langsung masuk ke layar tamu (tanpa onboarding, tanpa install app, tanpa login), bisa ketik nama panggilan, mencoret maks `K` opsi secara rahasia, dan submit.
- [ ] Layar Host & semua tamu otomatis ter-update secara **real-time** (jumlah peserta yang sudah submit + layar hasil *Winner Poster Card* saat Host mengungkap hasil).
- [ ] Aplikasi ter-build bersih sebagai **Flutter Web PWA** (`flutter build web --release`) dengan *mobile-frame* rapi, bisa di-*Add to Home Screen*, dan siap deploy ke Firebase Hosting (Rp 0).
- [ ] Mode offline (*Pass-the-Phone*, *Solo Picker*, *Custom Decks*, *Smart Cooldown*) tetap 100% berfungsi tanpa internet dan tidak error bila Firebase belum dikonfigurasi.
- [ ] `flutter analyze` 0 issues, seluruh unit & widget tests (termasuk `RemoteVetoResolver` & mock `RemoteRoomService`) lolos 100%, dan `flutter build apk --debug` tetap sukses.

---

## Tech Stack & Rationale
| Kebutuhan | Pilihan | Alasan |
| :--- | :--- | :--- |
| **Realtime DB** | `cloud_firestore` (Firebase Spark Free) | Stream real-time bawaan Flutter, mudah di-mock untuk test, gratis 50K read + 20K write/hari |
| **Guest Identity** | `firebase_auth` (Anonymous Auth) | Nol friksi login bagi tamu, sekaligus melindungi Firestore Security Rules per UID |
| **Firebase Core** | `firebase_core` | Inisialisasi multi-platform (Android + Web) melalui `firebase_options.dart` (`flutterfire configure`) |
| **Web Hosting & PWA** | Firebase Hosting (Spark Free) + `web/manifest.json` | HTTPS otomatis, URL pendek (`*.web.app`), cache PWA bawaan, 100% gratis |
| **State & Routing** | Built-in `ChangeNotifier` + `Navigator` (`onGenerateRoute` / `Uri.base`) | Konsisten dengan [AGENTS.md](file:///c:/Users/User01/projects/hello_app/AGENTS.md) — nol overhead package router/state tambahan |

> **Konfirmasi Sebelum Implementasi**: Menambahkan `firebase_core`, `cloud_firestore`, dan `firebase_auth` serta menjalankan `flutterfire configure` (membutuhkan akun Google/Firebase gratis milik Anda untuk 1 proyek Spark Free) akan dikonfirmasi saat memulai `/create`.

---

## File Structure
```text
firestore.rules                                        # [NEW] Security rules room privat & anti-spam
firebase.json                                          # [NEW] Konfigurasi Firebase Hosting + Firestore
web/
├── index.html                                         # [MODIFY] Meta Open Graph WA preview & judul VetoPick
└── manifest.json                                      # [MODIFY] PWA standalone manifest (Warm Paper #F6F3EB)
lib/
├── main.dart                                          # [MODIFY] Bootstrap Firebase opsional + routing #/r/<CODE> + Web mobile frame
├── firebase_options.dart                              # [NEW] Generated via flutterfire configure (dengan fallback aman)
├── core/
│   └── widgets/
│       └── responsive_app_frame.dart                  # [NEW] Batasi lebar maks 480px di Web Desktop tanpa ganggu Mobile
└── features/
    ├── home/
    │   └── home_screen.dart                           # [MODIFY] Tambah aksi "Veto Remote (1 Link WA)" di panel bawah
    └── remote_veto/
        ├── remote_room_models.dart                    # [NEW] RemoteRoom, RemoteVote, RoomStatus, RemoteResolution
        ├── remote_veto_resolver.dart                  # [NEW] Pure Dart algoritma resolusi Secret Veto + tie-break
        ├── remote_room_repository.dart                # [NEW] Abstraksi repository + Firestore & InMemory implementation
        ├── remote_create_sheet.dart                   # [NEW] Setup kuota veto K & target peserta → buat room
        ├── remote_lobby_screen.dart                   # [NEW] Layar Host: link share WA, live participant counter, Ungkap Hasil
        ├── remote_join_screen.dart                    # [NEW] Layar Tamu via #/r/<CODE>: nama panggilan → pilih opsi veto rahasia
        └── remote_result_screen.dart                  # [NEW] Reveal real-time pemenang / finalis survivor + stempel DEAL!
test/
├── remote_veto_resolver_test.dart                     # [NEW] Unit test semua skenario 0-veto, tie-break, & semua diveto
└── remote_veto_flow_test.dart                         # [NEW] Widget test alur Host buat room → Tamu join & veto → Reveal hasil
```

---

## Task Breakdown

### Pre-Flight — Git Branch & Environment Gate
- [ ] **R0: Buat Branch `feature/remote-veto-pwa` & Cek Prasyarat Firebase**
  - **Agent**: `@mobile-developer` | **Skills**: `powershell-windows`, `clean-code`
  - **Priority**: P0 (Blocker sebelum ubah kode) | **Dependencies**: None
  - **INPUT**: Workspace saat ini di branch `main`.
  - **OUTPUT**: Branch aktif berpindah ke `feature/remote-veto-pwa` (branch `main` tidak disentuh), status ketersediaan `firebase` & `flutterfire` CLI tercatat.
  - **VERIFY**: `git branch --show-current` mengembalikan `feature/remote-veto-pwa`.

### P0 — Domain Logic & Repository Contract (100% Testable Offline)
- [ ] **R1: Remote Room Models & `RemoteVetoResolver` (Pure Dart)**
  - **Agent**: `@mobile-developer` + `@test-engineer` | **Skills**: `architecture`, `tdd-workflow`, `clean-code`
  - **Priority**: P0 | **Dependencies**: None
  - **INPUT**: Aturan *Simultaneous Secret Veto* (kuota `K`, kasus 1 survivor, multi-survivor, dan 0-survivor minimum veto).
  - **OUTPUT**: `lib/features/remote_veto/remote_room_models.dart`, `lib/features/remote_veto/remote_veto_resolver.dart`, `test/remote_veto_resolver_test.dart`.
  - **VERIFY**: `flutter test test/remote_veto_resolver_test.dart` lulus 100% untuk semua skenario edge-case.

- [ ] **R2: Repository Abstraction + `InMemoryRemoteRoomRepository`**
  - **Agent**: `@mobile-developer` | **Skills**: `architecture`, `clean-code`
  - **Priority**: P0 | **Dependencies**: R1
  - **INPUT**: Kontrak create room, watch room stream, submit secret vote, reveal/finalize winner, dan validasi `expiresAt`.
  - **OUTPUT**: `lib/features/remote_veto/remote_room_repository.dart` (abstraksi + implementasi `InMemory` berbasis `StreamController` untuk testing & mode preview lokal).
  - **VERIFY**: `flutter analyze` 0 issues; stream update terverifikasi di unit test.

### P1 — Firebase Spark Setup & Security Rules
- [ ] **R3: Firebase Packages, `FirestoreRemoteRoomRepository` & Security Rules**
  - **Agent**: `@mobile-developer` + `@security-auditor` | **Skills**: `vulnerability-scanner`, `clean-code`
  - **Priority**: P1 | **Dependencies**: R2
  - **INPUT**: Paket `firebase_core`, `cloud_firestore`, `firebase_auth`, serta kebutuhan privasi room per kode link.
  - **OUTPUT**: `FirestoreRemoteRoomRepository` (dengan Anonymous Auth diam-diam), `firestore.rules`, `firebase.json`, dan panduan singkat 3 langkah `flutterfire configure` + `firebase deploy`.
  - **VERIFY**: Graceful fallback berjalan saat Firebase belum dikonfigurasi/offline; `firestore.rules` memblokir `list` koleksi `rooms` dan membatasi vote per `request.auth.uid`.

### P2 — Mobile & Web PWA UI Flows (Sesuai `DESIGN.md`)
- [ ] **R4: Web PWA Manifest, Open Graph Preview & `ResponsiveAppFrame`**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `design-spec`
  - **Priority**: P2 | **Dependencies**: R1
  - **INPUT**: `web/index.html`, `web/manifest.json`, [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md).
  - **OUTPUT**: PWA manifest *Warm Paper*, meta tag preview WhatsApp, `lib/core/widgets/responsive_app_frame.dart`, dan deep-link parser `#/r/<CODE>` di `lib/main.dart`.
  - **VERIFY**: Membuka `#/r/TEST01` di browser langsung mengarah ke layar tamu tanpa melewati onboarding.

- [ ] **R5: Host Flow — `RemoteCreateSheet` & `RemoteLobbyScreen`**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P2 | **Dependencies**: R2, R4
  - **INPUT**: `HomeScreen` + `RemoteRoomRepository` + `TactilePressButton` / `TicketDivider`.
  - **OUTPUT**: Update `home_screen.dart` (tambah tombol taktil **Veto Remote — 1 Link WA**), `remote_create_sheet.dart`, `remote_lobby_screen.dart` (tampilkan kode room besar dalam `IBM Plex Mono`, tombol 1-tap **Salin Link WA**, daftar peserta yang sudah submit secara live, dan tombol **Ungkap Hasil**).
  - **VERIFY**: Host dapat membuat room, menyalin pesan link WA yang rapi, melihat status peserta live, dan mengungkap hasil.

- [ ] **R6: Guest Flow — `RemoteJoinScreen` (Secret Veto) & `RemoteResultScreen`**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P2 | **Dependencies**: R2, R4
  - **INPUT**: `RemoteRoom` stream & `VetoStampBadge`.
  - **OUTPUT**: `remote_join_screen.dart` (input nama singkat → daftar kartu opsi dengan tap-to-veto hingga kuota `K` berstempel `VETOED` → submit rahasia → layar tunggu live), dan `remote_result_screen.dart` (poster tiket `DEAL!` yang sinkron di semua layar + opsi tie-break jika survivor > 1).
  - **VERIFY**: Tamu tidak bisa mencoret melebihi kuota `K`, bisa batal coret sebelum submit, dan otomatis melihat hasil saat Host mengungkap.

### P3 — Testing, Build & Verification
- [ ] **R7: End-to-End Widget Tests (`remote_veto_flow_test.dart`)**
  - **Agent**: `@test-engineer` | **Skills**: `testing-patterns`, `verify-changes`
  - **Priority**: P3 | **Dependencies**: R5, R6
  - **INPUT**: `InMemoryRemoteRoomRepository` + seluruh layar `remote_veto`.
  - **OUTPUT**: `test/remote_veto_flow_test.dart` menguji siklus lengkap: buat room → tamu join & veto rahasia → Host ungkap hasil → pemenang muncul + state error (room tidak ditemukan / expired).
  - **VERIFY**: `flutter test` seluruh suite lama + baru lulus 100%.

- [ ] **R8: Phase X Full Verification (Web PWA + Android APK)**
  - **Agent**: `@mobile-developer` + `@test-engineer` | **Skills**: `verify-changes`, `lint-and-validate`
  - **Priority**: P3 | **Dependencies**: R7
  - **INPUT**: Proyek lengkap.
  - **OUTPUT**: Verifikasi lintas target (Android APK + Web PWA release bundle) tanpa regresi.
  - **VERIFY**: Semua item Phase X di bawah lulus 100%.

---

## Phase X: Verification Checklist (Definition of Done)
1. **Static Analysis & Lint**:
   ```powershell
   flutter analyze
   ```
   - [ ] `No issues found!` (0 errors, 0 warnings)
2. **Automated Tests**:
   ```powershell
   flutter test
   ```
   - [ ] Semua unit & widget test (offline + remote veto) lulus 100%.
3. **Cross-Platform Build Verification**:
   ```powershell
   flutter build web --release
   flutter build apk --debug
   ```
   - [ ] Build Web PWA sukses menghasilkan `build/web/` siap deploy ke Firebase Hosting.
   - [ ] Build Android Debug APK tetap sukses tanpa error Gradle.
4. **Security & UX Audit**:
   - [ ] `firestore.rules` memblokir `list` seluruh room dan membatasi vote hanya ke `request.auth.uid`.
   - [ ] Link `#/r/<CODE>` langsung membuka layar tamu tanpa onboarding/login di browser HP (Android Chrome & iOS Safari) maupun desktop (`maxWidth: 480px`).
   - [ ] Mode offline (*Pass-the-Phone* & *Solo*) tetap bekerja normal saat perangkat offline.
   - [ ] Semua komponen baru mematuhi [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md) (no purple/violet, target sentuh ≥ 48dp, `SafeArea`).

> Tambahkan marker berikut setelah semua cek di atas lulus:
> ```markdown
> ## ✅ PHASE X COMPLETE
> - Analyze: ✅ Pass (0 issues)
> - Tests: ✅ Pass
> - Web PWA Build: ✅ Success (`build/web`)
> - Android Debug Build: ✅ Success
> - Security & UX Audit: ✅ Verified
> - Date: [YYYY-MM-DD]
> ```

## ✅ PHASE X COMPLETE
- Branch: `feature/remote-veto-pwa` (`main` untouched)
- Analyze: ✅ Pass (`flutter analyze` — No issues found!)
- Tests: ✅ Pass (`flutter test` — 19/19 passed)
- Web PWA Build: ✅ Success (`build/web` — Wasm dry run succeeded)
- Android Debug Build: ✅ Success (`build/app/outputs/flutter-apk/app-debug.apk`)
- Security & UX Audit: ✅ Verified (`firestore.rules` private-by-link + Anonymous Auth + Spark-free 24h `expiresAt` + `ResponsiveAppFrame` 480px + `ApkShareService` preserved)
- Date: 2026-12-13
