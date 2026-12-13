# VetoPick — Anti-Terserah & Energy-Based Decision Picker

## Overview
**VetoPick** adalah aplikasi mobile Flutter (**Android & iOS**, **offline-first**) untuk memutus *decision fatigue* dan jebakan jawaban *"terserah"* dalam kurang dari 20 detik. Alih-alih roda putar acak biasa, VetoPick menggunakan mekanisme **eliminasi veto bergilir (*Pass-the-Phone Veto*)** untuk 2–4 orang dan **filter kondisi cepat (*Energy × Budget × Time*) + rapid bracket** untuk keputusan solo, lengkap dengan *Smart Cooldown* agar hasil yang baru dipilih tidak terus berulang.

## Project Type
- **MOBILE** (Flutter — Android & iOS, Mobile-first)
- **Primary Agent**: `@mobile-developer` (full-stack mobile: UI, state, local persistence, build)
- **Supporting Agents**: `@test-engineer` (unit & widget tests), `@security-auditor` / `@performance-optimizer` (pre-release audit)

## Success Criteria (MVP Siap Rilis Store)
- [ ] **Pass-the-Phone Veto (2–4 Pemain)**: Alur serah-terima HP dengan layar transisi privasi, swipe kiri untuk veto (dengan haptic feedback), hingga tersisa tepat 1 pemenang yang disetujui semua pemain.
- [ ] **Solo Context Filter & Rapid Bracket**: Filter opsi berdasarkan *Energi* (`Low/Mid/High`), *Budget* (`Hemat/Sedang/Bebas`), dan *Waktu* (`<15m/30m/1j+`), lalu adu cepat A vs B hingga 1 pemenang dalam < 15 detik.
- [ ] **Starter Decks + Custom Deck CRUD**: Tersedia minimal 4 starter deck siap pakai (*Makan Apa*, *Nongkrong/Date*, *Nonton Apa*, *Lagi Gabut/Low Energy*) + pengguna dapat membuat, mengedit, dan menghapus deck/opsi sendiri secara lokal.
- [ ] **Smart Cooldown & Riwayat**: Riwayat keputusan tersimpan lokal; opsi yang baru menang dapat diberi cooldown (mis. 3 hari) agar tidak muncul beruntun.
- [ ] **Play Store & App Store Readiness**: Tidak ada crash, `flutter analyze` 0 issues, seluruh unit & widget test lolos, `flutter build apk --debug` sukses, target sentuh ≥ 48dp, support Dark/Light mode tanpa palet warna ungu generik.

## Tech Stack & Rationale
| Layer | Pilihan | Alasan |
| :--- | :--- | :--- |
| **Framework** | Flutter (Dart `^3.14.3`) | Satu codebase untuk Android & iOS dengan animasi swipe 60fps & haptic native |
| **UI System** | Material 3 (`material_ui: ^1.1.0`) + `cupertino_icons` | Sudah terpasang; dikustomisasi dengan palet **Warm Terracotta / Coral-Orange** + **Deep Ink Charcoal / Warm Sand** (anti-slop, non-purple) |
| **State Management** | Built-in `ChangeNotifier` + `ListenableBuilder` | Sesuai [AGENTS.md](file:///c:/Users/User01/projects/hello_app/AGENTS.md) (tanpa lock-in package berat di MVP; mudah dimigrasi ke Riverpod jika nanti butuh cloud sync) |
| **Local Storage** | `shared_preferences` (JSON terstruktur untuk Deck, Options, History, Cooldown) | 100% offline-first, ringan, bebas setup native rumit, sangat cukup untuk ratusan deck/opsi |
| **Share & Haptics** | Flutter `HapticFeedback` (built-in) + `share_plus` *(opsional)* | Feedback taktil instan saat veto & 1-tap share hasil pemenang ke WhatsApp/chat |

> **Catatan Konfirmasi Package**: Sebelum menjalankan `flutter pub add shared_preferences` (dan `share_plus` jika dipilih), konfirmasi ulang saat memulai tahap implementasi.

## File Structure
```text
lib/
├── main.dart                          # Entry point, theme setup, dependency bootstrap
├── app/
│   ├── theme/
│   │   └── app_theme.dart             # ColorScheme (Terracotta/Charcoal), typography, spacing tokens
│   └── router/
│       └── app_routes.dart            # Named/typed mobile navigation routes
├── core/
│   ├── models/
│   │   ├── decision_option.dart       # Opsi dengan tag energy, budget, duration, lastPickedAt
│   │   ├── decision_deck.dart         # Koleksi opsi (starter & custom)
│   │   └── decision_record.dart       # Riwayat hasil keputusan (mode, pemenang, timestamp)
│   ├── data/
│   │   ├── starter_decks.dart         # 4 starter decks siap pakai (Bahasa Indonesia natural)
│   │   └── local_storage_service.dart # Load/save JSON deck & history secara lokal
│   └── controllers/
│       └── deck_controller.dart       # ChangeNotifier untuk CRUD deck, cooldown, & history
└── features/
    ├── home/
    │   └── home_screen.dart           # Quick-start mode (Veto Berdua / Solo Cepat) + daftar deck
    ├── veto_session/
    │   ├── veto_setup_sheet.dart      # Pilih jumlah pemain (2-4), nama singkat, aturan cooldown
    │   ├── pass_phone_overlay.dart    # Layar privasi "Serahkan HP ke Pemain X"
    │   ├── veto_swipe_screen.dart     # Interaksi kartu swipe-to-veto + tombol aksesibel + haptics
    │   └── veto_engine.dart           # Pure Dart state machine ronde eliminasi (mudah di-unit test)
    ├── solo_picker/
    │   ├── solo_filter_screen.dart    # Chip filter Energi × Budget × Waktu
    │   ├── bracket_duel_screen.dart   # Rapid 2-choice tournament (A vs B)
    │   └── bracket_engine.dart        # Pure Dart logic bracket & filtering
    ├── result/
    │   └── winner_screen.dart         # Reveal pemenang + confetti/haptics + simpan riwayat + share teks
    ├── decks/
    │   ├── deck_editor_screen.dart    # Tambah/edit deck & tag opsi (energi/budget/waktu)
    │   └── history_screen.dart        # Riwayat keputusan + toggle cooldown reset
    └── onboarding/
        └── onboarding_screen.dart     # 2-slide singkat cara kerja VetoPick (muncul sekali saja)
test/
├── veto_engine_test.dart              # Unit test aturan eliminasi, giliran pemain, & pemenang
├── bracket_engine_test.dart           # Unit test filter energi/budget/waktu & duel bracket
└── widget_smoke_test.dart             # Widget test alur Home → Veto/Solo → Winner
```

---

## Task Breakdown

### P0 — Foundation & Design System
- [ ] **T1: Design Spec & App Theme (`app_theme.dart`)**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `design-spec`, `clean-code`
  - **Priority**: P0 | **Dependencies**: None
  - **INPUT**: `lib/main.dart`, kebutuhan UX Mobile Android & iOS (Light & Dark mode, non-purple).
  - **OUTPUT**: `lib/app/theme/app_theme.dart` + update `lib/main.dart` dengan palet Warm Terracotta/Coral + Deep Charcoal, tipografi kontras tinggi, dan ukuran target sentuh ≥ 48dp.
  - **VERIFY**: `flutter analyze` lolos (0 issues); tidak ada warna ungu/violet generik.

- [ ] **T2: Core Models, Starter Decks & Local Persistence**
  - **Agent**: `@mobile-developer` | **Skills**: `architecture`, `clean-code`
  - **Priority**: P0 | **Dependencies**: T1
  - **INPUT**: Skema `DecisionDeck`, `DecisionOption`, `DecisionRecord`, dan 4 starter decks lokal.
  - **OUTPUT**: `lib/core/models/*`, `lib/core/data/starter_decks.dart`, `lib/core/data/local_storage_service.dart`, `lib/core/controllers/deck_controller.dart`.
  - **VERIFY**: Unit test serialisasi JSON (`toJson`/`fromJson`) & filter *Smart Cooldown* lulus lewat `flutter test`.

### P1 — Core Decision Engines (Pure Dart + Tested)
- [ ] **T3: Veto Engine & Bracket Engine (Pure Logic)**
  - **Agent**: `@mobile-developer` + `@test-engineer` | **Skills**: `tdd-workflow`, `testing-patterns`, `clean-code`
  - **Priority**: P1 | **Dependencies**: T2
  - **INPUT**: Aturan ronde *Pass-the-Phone Veto* (2–4 pemain, giliran bergilir, minimal 2 opsi) & *Solo Filter + Rapid Bracket*.
  - **OUTPUT**: `lib/features/veto_session/veto_engine.dart`, `lib/features/solo_picker/bracket_engine.dart`, `test/veto_engine_test.dart`, `test/bracket_engine_test.dart`.
  - **VERIFY**: `flutter test` menjalankan seluruh edge-case (opsi sedikit, semua opsi kena cooldown fallback, seri/sisa 1 pemenang) dan 100% pass.

### P2 — Mobile UI & Tactile Interactions
- [ ] **T4: Home Screen & Custom Deck Management**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P2 | **Dependencies**: T2
  - **INPUT**: `DeckController` dan `AppTheme`.
  - **OUTPUT**: `lib/features/home/home_screen.dart` (CTA besar di thumb zone untuk "Veto Bareng" & "Pilih Sendiri" + grid/list deck dengan `ListView.builder`), `lib/features/decks/deck_editor_screen.dart`, `lib/features/decks/history_screen.dart`.
  - **VERIFY**: Pengguna bisa tambah/edit/hapus deck & opsi, reload aplikasi tetap menyimpan data, empty state & validasi form berfungsi.

- [ ] **T5: Pass-the-Phone Veto Flow (Swipe + Haptics + Privacy Guard)**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `performance-profiling`
  - **Priority**: P2 | **Dependencies**: T3, T4
  - **INPUT**: `VetoEngine` dan deck terpilih.
  - **OUTPUT**: `veto_setup_sheet.dart`, `pass_phone_overlay.dart`, `veto_swipe_screen.dart` (gesture swipe-to-veto + tombol fallback eksplisit untuk aksesibilitas + `HapticFeedback`).
  - **VERIFY**: Alur 2–4 pemain berjalan mulus tanpa jank dari setup → layar serah HP → veto bergilir → tepat 1 pemenang.

- [ ] **T6: Solo Context Filter, Rapid Bracket & Winner Screen**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P2 | **Dependencies**: T3, T4
  - **INPUT**: `BracketEngine` dan `DeckController`.
  - **OUTPUT**: `solo_filter_screen.dart` (filter Energi/Budget/Waktu), `bracket_duel_screen.dart` (tap cepat A vs B), `winner_screen.dart` (reveal pemenang, catat riwayat & cooldown, tombol share hasil ke chat, tombol "Veto Ulang").
  - **VERIFY**: Alur filter → duel → winner menyimpan riwayat ke storage lokal dan menandai cooldown opsi pemenang.

### P3 — Polish, Store Readiness & Quality Gate
- [ ] **T7: Onboarding Ringkas, App Icon/Branding & Error/Empty States**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `i18n-localization`, `lint-and-validate`
  - **Priority**: P3 | **Dependencies**: T5, T6
  - **INPUT**: Seluruh layar MVP.
  - **OUTPUT**: `onboarding_screen.dart` (2 slide skip-able), metadata nama aplikasi (`VetoPick`) di Android/iOS, audit *SafeArea*, *Accessibility Semantics*, serta *empty/fallback state* saat filter terlalu ketat.
  - **VERIFY**: Widget test (`test/widget_smoke_test.dart`) & inspeksi manual semua layar tanpa overflow pada ukuran layar kecil (360dp).

- [ ] **T8: Security, Performance & Release Preparation**
  - **Agent**: `@test-engineer` + `@performance-optimizer` + `@security-auditor` | **Skills**: `verify-changes`, `performance-profiling`, `vulnerability-scanner`
  - **Priority**: P3 | **Dependencies**: T7
  - **INPUT**: Proyek MVP lengkap.
  - **OUTPUT**: Laporan audit final, verifikasi tidak ada data sensitif/log `print()`, dan build APK debug berhasil.
  - **VERIFY**: Seluruh checklist di **Phase X** lulus 100%.

---

## Phase X: Verification Checklist (Definition of Done)
Jalankan seluruh verifikasi berikut sebelum menyatakan implementasi selesai:

1. **Static Analysis & Lint**:
   ```powershell
   flutter analyze
   ```
   - [ ] `No issues found!` (0 errors, 0 warnings)
2. **Automated Tests (Unit & Widget)**:
   ```powershell
   flutter test
   ```
   - [ ] Semua test di `test/veto_engine_test.dart`, `test/bracket_engine_test.dart`, dan `test/widget_smoke_test.dart` lulus 100%.
3. **Android Debug Build Verification**:
   ```powershell
   flutter build apk --debug
   ```
   - [ ] Build APK selesai tanpa error Gradle/Dart.
4. **Mobile UX & Rule Compliance Audit**:
   - [ ] Tidak ada palet ungu/violet generik; desain khas & nyaman satu tangan (*thumb zone*).
   - [ ] Semua tombol/kartu interaktif memenuhi target sentuh ≥ 44pt (iOS) / 48dp (Android) + ada tombol eksplisit selain gesture swipe.
   - [ ] Tidak ada `print()` di kode produksi; semua `ListView` memakai builder.
   - [ ] Alur *Pass-the-Phone* dan *Solo Filter* teruji di emulator/device tanpa overflow atau lag.
   - [ ] Socratic Gate telah dihormati dan keputusan arsitektur/package telah dikonfirmasi.

> Tambahkan marker berikut setelah semua cek di atas lulus:
> ```markdown
> ## ✅ PHASE X COMPLETE
> - Analyze: ✅ Pass (0 issues)
> - Tests: ✅ Pass
> - Android Debug Build: ✅ Success
> - Mobile UX Audit: ✅ Verified
> - Date: [YYYY-MM-DD]
> ```

## ✅ PHASE X COMPLETE
- Analyze: ✅ Pass (`flutter analyze` — No issues found!)
- Tests: ✅ Pass (`flutter test` — 7/7 passed)
- Android Debug Build: ✅ Success (`build\app\outputs\flutter-apk\app-debug.apk`)
- Mobile UX Audit: ✅ Verified (`DESIGN.md` tokens, no purple/violet, 48dp+ targets, explicit buttons alongside swipe)
- Date: 2026-12-13
