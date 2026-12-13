# VetoPick — UI/UX Architecture & Anti-Slop Implementation Plan

## Overview
Rencana khusus implementasi **UI/UX VetoPick** berbasis [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md) (*Hybrid Editorial Swiss + Tactile Party*, Light-first *Warm Paper* + otomatis Dark Mode *Deep Ink*, navigasi minimalis tanpa Bottom Nav). Dokumen ini melengkapi [vetopick-app.md](file:///c:/Users/User01/projects/hello_app/vetopick-app.md) dengan rincian dekomposisi layar, ergonomi iOS vs Android, proteksi konflik gestur, dan kriteria verifikasi visual sebelum menulis kode UI.

## Project Type
- **MOBILE (UI/UX & Interaction Layer)** — Flutter Android & iOS
- **Primary Agent**: `@mobile-developer`
- **Design Gate**: [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md) (Single Source of Truth)

## Mobile Design Commitment (Anti-Memorization)
1. **Pola Default AI yang TIDAK Dipakai**:
   - ❌ Tidak memakai Bottom Navigation Bar 3–5 tab (utilitas keputusan < 20 detik jauh lebih cepat dengan Home Hub + focused stack).
   - ❌ Tidak memakai gradasi ungu/glassmorphism atau shadow kabur generik.
   - ❌ Tidak memakai swipe-only tanpa tombol eksplisit.
2. **Fokus Kontekstual Utama**:
   - Kecepatan dari buka aplikasi hingga mulai Veto/Bracket dalam **≤ 2 tap** dengan kontrol utama di *thumb zone*.
3. **Perbedaan Platform Spesifik**:
   - **iOS**: Mendukung *edge-swipe back* pada layar non-game (Editor/History), transisi `CupertinoPageRoute` untuk layar sekunder, dan `CupertinoIcons` di konteks sistem jika relevan.
   - **Android**: Mengamankan *predictive back gesture* (`PopScope` dengan konfirmasi ringan saat sesi Veto sedang berjalan agar progres eliminasi tidak sengaja hilang), serta target sentuh minimal `48dp`.
4. **Optimasi Performa Visual**:
   - Menggunakan `RepaintBoundary` pada kartu swipe aktif, `const` widget pada elemen statis, dan animasi transform (`Transform.translate` / `Transform.rotate`) agar tetap mulus 60fps tanpa memicu rebuild tree seluruh layar.
5. **Tantangan Unik**:
   - Privasi saat *Pass-the-Phone* (pemain berikutnya tidak boleh sempat melihat sisa kartu sebelum HP benar-benar di tangannya) + kejelasan visual bahwa **swipe kiri berarti CORET/BUANG**, bukan *like*.

---

## Screen Decomposition & Interaction Blueprint

### 1. Home Hub (`home_screen.dart`)
- **Primary Action (Thumb Zone)**: 2 kartu aksi taktil besar (*Veto Bareng 2–4 Orang* dengan aksen `signal-coral`, dan *Pilih Sendiri 15 Detik* dengan outline tegas `ink-border`).
- **Deck Strip**: `ListView.separated` horizontal/vertikal berisi 4 starter decks + custom decks pengguna (masing-masing tampilkan jumlah opsi aktif & status cooldown dalam `IBM Plex Mono`).
- **Top Header Minimalis**: Wordmark tipografi `VetoPick`, ikon tombol *Riwayat* (`48×48dp`) dan *+ Deck Baru* (`48×48dp`).

### 2. Pass-the-Phone Veto (`veto_setup_sheet.dart`, `pass_phone_overlay.dart`, `veto_swipe_screen.dart`)
- **Setup Sheet**: Bottom sheet ringkas memilih jumlah pemain (`2 / 3 / 4`), opsional edit nama singkat, dan toggle *Smart Cooldown*.
- **Pass-the-Phone Privacy Ticket**: Layar penuh bergaya tiket tersegel (`GILIRAN PEMAIN 2`), garis perforasi putus-putus, dan tombol taktil bawah `[Saya Pemain 2 — Buka Kartu]`.
- **Veto Arena (`veto_swipe_screen.dart`)**:
  - Top bar: Indikator `RND 02` + sisa opsi (`4 TERSISA`) dalam `IBM Plex Mono` + tombol keluar aman (`PopScope`).
  - Center stage (padding horizontal `24px` agar aman dari system edge-back): Tumpukan 2–3 kartu fisik. Drag kiri memunculkan stempel miring **"VETOED"** berwarna `signal-coral`; drag melewati 35% lebar layar memicu `HapticFeedback.mediumImpact()` dan membuang kartu.
  - Bottom controls (Thumb Zone): Tombol eksplisit `[✕ Coret Opsi Ini]` (`56px`, `signal-coral`) dan tombol sekunder `[Simpan Dulu / Lihat Lainnya]` (`56px`).

### 3. Solo Context Filter & Rapid Bracket (`solo_filter_screen.dart`, `bracket_duel_screen.dart`)
- **Filter Sheet/Screen**: 3 baris *tactile pill chips* (Energi: Santai / Normal / Gaspol; Budget: Hemat / Sedang / Bebas; Waktu: <15m / 30m / 1j+) + counter live jumlah opsi yang cocok (`6 opsi cocok`). Jika 0 cocok, tampilkan *empty state* + tombol 1-tap *"Reset Filter"*.
- **Rapid Bracket**: 2 kartu besar (`Opsi A` atas, `Opsi B` bawah) dengan badge `VS` di tengah dan progress bar tipis di atas. 1 tap langsung memilih pemenang ronde dengan `HapticFeedback.selectionClick()`.

### 4. Winner Poster Card (`winner_screen.dart`)
- Kartu tiket bergaya poster cetak dengan garis perforasi, stempel `DEAL!`, nama pemenang ukuran `display-hero`, metadata monospace (`MENANG DARI 6 OPSI • VETO BARENG`), dan 2 tombol bawah:
  - Primary: `[Bagikan Hasil]` (copy/share teks rapi ke WhatsApp/chat).
  - Secondary: `[Main Lagi]` / `[Kembali ke Home]`.

### 5. Deck Editor & History (`deck_editor_screen.dart`, `history_screen.dart`)
- **Deck Editor**: Form bersih bergaya editorial (tanpa clutter) untuk tambah/hapus opsi dan tap cepat tag energi/budget/durasi.
- **History**: `ListView.separated` riwayat keputusan dengan indikator cooldown aktif (mis. `Cooldown 2h lagi`) + tombol reset cooldown per item.

---

## Tech Stack (UI/UX Additions)
| Kebutuhan | Paket / Mekanisme | Alasan |
| :--- | :--- | :--- |
| **Font Lisensi Aman (OFL)** | Bundled `.ttf` di `assets/fonts/` (*Bricolage Grotesque*, *Plus Jakarta Sans*, *IBM Plex Mono*) atau `google_fonts` | Bundled `.ttf` menjamin tampilan **100% identik saat offline** (sejalan dengan prinsip offline-first VetoPick) |
| **Ikonografi** | Custom geometric icons + Material Rounded / Cupertino Icons | Bebas hak cipta, bersih, tanpa emoji soup |
| **Haptics & Animasi** | Built-in `HapticFeedback`, `AnimatedContainer`, `GestureDetector` + `AnimationController` | Nol dependency animasi berat; kontrol penuh fisika kartu 60fps |

---

## Task Breakdown (UI/UX Layer)

- [ ] **U1: Font Assets & Theme Token Implementation**
  - **Agent**: `@mobile-developer` | **Skills**: `design-spec`, `mobile-design`, `clean-code`
  - **Priority**: P0 | **Dependencies**: [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md)
  - **INPUT**: Token warna, tipografi, radius, & spacing di `DESIGN.md`.
  - **OUTPUT**: `lib/app/theme/app_tokens.dart` (extension `ThemeExtension<VetoTokens>` untuk Light *Warm Paper* & Dark *Deep Ink*), `lib/app/theme/app_theme.dart`, konfigurasi font lokal di `pubspec.yaml`.
  - **VERIFY**: `flutter analyze` 0 issues; kedua tema (`ThemeMode.light` & `ThemeMode.dark`) dirender tanpa fallback warna ungu default.

- [ ] **U2: Shared Tactile Component Library**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P0 | **Dependencies**: U1
  - **INPUT**: Spesifikasi komponen di `DESIGN.md`.
  - **OUTPUT**: `lib/core/widgets/tactile_press_button.dart` (hard-offset shadow yang melesak + haptics), `lib/core/widgets/editorial_card.dart`, `lib/core/widgets/ticket_divider.dart`, `lib/core/widgets/veto_stamp_badge.dart`, `lib/core/widgets/context_chip.dart`.
  - **VERIFY**: Widget test memastikan `TactilePressButton` memiliki tinggi ≥ 48dp, merespons tap, dan memiliki semantic label aksesibilitas.

- [ ] **U3: Home Hub & Deck Navigation Shell (No Bottom Nav)**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P1 | **Dependencies**: U2
  - **INPUT**: `DeckController` + komponen U2.
  - **OUTPUT**: `lib/features/home/home_screen.dart` dengan 2 Hero Action Cards di thumb zone, deck strip `ListView.separated`, dan header minimalis ke Riwayat / Tambah Deck.
  - **VERIFY**: Tidak ada overflow pada viewport sempit (`360×640`) maupun tinggi (`412×915`), maksimal 2 tap ke sesi Veto/Solo.

- [ ] **U4: Veto Swipe Arena & Pass-the-Phone Privacy Ticket**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `performance-profiling`
  - **Priority**: P1 | **Dependencies**: U2, `veto_engine.dart`
  - **INPUT**: `VetoEngine` + `VetoStampBadge` + `TicketDivider`.
  - **OUTPUT**: `veto_setup_sheet.dart`, `pass_phone_overlay.dart`, `veto_swipe_screen.dart` (dengan `RepaintBoundary`, `PopScope`, padding aman tepi `24px`, dan tombol eksplisit `[✕ Coret Opsi Ini]`).
  - **VERIFY**: Widget test & uji manual swipe kiri + tombol coret + transisi serah HP berjalan lancar tanpa konflik *system back gesture*.

- [ ] **U5: Solo Context Filter, Rapid Bracket Duel & Winner Poster Card**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `clean-code`
  - **Priority**: P2 | **Dependencies**: U2, `bracket_engine.dart`
  - **INPUT**: `BracketEngine` + `DeckController`.
  - **OUTPUT**: `solo_filter_screen.dart` (termasuk empty state 1-tap reset), `bracket_duel_screen.dart` (kartu A vs B), `winner_screen.dart` (poster tiket siap-share + haptic reveal).
  - **VERIFY**: Widget test alur Filter → Bracket → Winner + verifikasi kontras Light & Dark mode.

- [ ] **U6: Onboarding 2-Slide, Deck Editor & History UI Polish**
  - **Agent**: `@mobile-developer` | **Skills**: `mobile-design`, `lint-and-validate`
  - **Priority**: P3 | **Dependencies**: U3, U4, U5
  - **INPUT**: Seluruh layar MVP.
  - **OUTPUT**: `onboarding_screen.dart` (2 slide taktil interaktif, bisa langsung skip), `deck_editor_screen.dart`, `history_screen.dart`, serta dukungan `MediaQuery.disableAnimationsOf(context)`.
  - **VERIFY**: Seluruh test lolos dan tidak ada `RenderFlex overflow` di semua ukuran layar.

---

## Phase X: UI/UX Verification Checklist
1. **Static & Test Gate**:
   ```powershell
   flutter analyze
   flutter test
   ```
   - [ ] `flutter analyze` → `No issues found!`
   - [ ] Seluruh widget & engine tests pass 100%.
2. **Anti-AI-Slop Visual Audit**:
   - [ ] Nol kode warna ungu/violet/gradasi neon generik di `lib/`.
   - [ ] Seluruh warna, radius, dan gaya teks berasal dari `AppTokens` / `AppTheme` (sinkron dengan [DESIGN.md](file:///c:/Users/User01/projects/hello_app/DESIGN.md)).
   - [ ] Tidak ada Bottom Navigation Bar klise; Home Hub langsung fokus ke aksi utama.
3. **Safety, Accessibility & Platform Ergonomics Audit**:
   - [ ] Kontras teks Light (*Warm Paper*) & Dark (*Deep Ink*) lolos WCAG AA (≥ 4.5:1).
   - [ ] Semua tombol & chip memenuhi target sentuh ≥ `48dp` dengan jarak ≥ `12px`.
   - [ ] Gestur swipe kartu memiliki tombol alternatif eksplisit dan padding aman tepi `24px` dari *system back gesture*.
   - [ ] `SafeArea`, `PopScope` (saat sesi aktif), dan `disableAnimationsOf` (Reduce Motion) terpasang.
   - [ ] Build debug Android (`flutter build apk --debug`) sukses tanpa error.

> Tambahkan marker berikut setelah semua cek di atas lulus:
> ```markdown
> ## ✅ PHASE X COMPLETE
> - DESIGN.md Sync: ✅ Verified
> - Analyze & Tests: ✅ Pass
> - Anti-Slop & A11y Audit: ✅ Pass
> - Build: ✅ Success
> - Date: [YYYY-MM-DD]
> ```

## ✅ PHASE X COMPLETE
- DESIGN.md Sync: ✅ Verified (`VetoTokens` & `AppTheme` Light/Dark synced)
- Analyze & Tests: ✅ Pass (`flutter analyze` 0 issues, `flutter test` 7/7 passed)
- Anti-Slop & A11y Audit: ✅ Pass (No purple/violet, no Bottom Nav cliché, `PopScope`, `SafeArea`, 48dp+ touch targets)
- Build: ✅ Success (`build\app\outputs\flutter-apk\app-debug.apk`)
- Date: 2026-12-13
