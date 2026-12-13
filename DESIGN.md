---
version: alpha
name: VetoPick Editorial Tactile
description: Hybrid Editorial Swiss + Tactile Party design system for VetoPick (Flutter Mobile — Android & iOS). Warm paper canvas, crisp ink borders, tactile hard-offset buttons, and zero AI-slop gradients.
colors:
  paper-canvas: "#F6F3EB"
  paper-surface: "#FFFDF8"
  paper-muted: "#EAE5D9"
  ink-primary: "#151412"
  ink-secondary: "#57534E"
  ink-border: "#151412"
  dark-canvas: "#131210"
  dark-surface: "#1E1C19"
  dark-muted: "#2A2723"
  dark-ink: "#F4F1EA"
  dark-ink-secondary: "#A8A29E"
  dark-border: "#3D3832"
  signal-coral: "#E5482E"
  signal-coral-pressed: "#C53720"
  winner-forest: "#1A7354"
  winner-lime: "#C8F135"
  tag-cobalt: "#2358D8"
  tag-amber: "#D97706"
  error-red: "#DC2626"
typography:
  display-hero:
    fontFamily: Bricolage Grotesque
    fontSize: 36px
    fontWeight: 800
    lineHeight: 1.08
    letterSpacing: -0.03em
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 28px
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Bricolage Grotesque
    fontSize: 22px
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: -0.015em
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: 700
    lineHeight: 1.3
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: 500
    lineHeight: 1.45
    letterSpacing: 0em
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.45
    letterSpacing: 0em
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: 0em
  mono-badge:
    fontFamily: IBM Plex Mono
    fontSize: 12px
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: 0.06em
  mono-counter:
    fontFamily: IBM Plex Mono
    fontSize: 14px
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: 0.04em
rounded:
  none: 0px
  xs: 6px
  sm: 10px
  md: 16px
  lg: 22px
  xl: 28px
  full: 999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  2xl: 48px
components:
  button-tactile-primary:
    backgroundColor: "{colors.signal-coral}"
    textColor: "{colors.paper-surface}"
    typography: "{typography.title-md}"
    rounded: "{rounded.md}"
    height: 56px
    padding: 16px
  button-tactile-secondary:
    backgroundColor: "{colors.paper-surface}"
    textColor: "{colors.ink-primary}"
    typography: "{typography.title-md}"
    rounded: "{rounded.md}"
    height: 56px
    padding: 16px
  card-editorial:
    backgroundColor: "{colors.paper-surface}"
    rounded: "{rounded.md}"
    padding: 16px
  card-veto-deck:
    backgroundColor: "{colors.paper-surface}"
    rounded: "{rounded.xl}"
    padding: 24px
  chip-context:
    backgroundColor: "{colors.paper-muted}"
    textColor: "{colors.ink-primary}"
    typography: "{typography.mono-badge}"
    rounded: "{rounded.full}"
    height: 44px
    padding: 12px
---

# VetoPick — Editorial Tactile Design System

## Overview
**VetoPick** adalah aplikasi *decision killer* untuk Android & iOS yang memadukan ketenangan **Editorial Swiss** (terinspirasi *Flighty*, *Things 3*, *Sanity*) dengan keseruan fisik **Tactile Party Deck** (terinspirasi *Partiful* & permainan kartu cetak).

- **Kepribadian Brand**: Tegas, jujur, hangat, gesit, dan taktil — terasa seperti kartu permainan fisik berkualitas cetak di tangan, bukan template SaaS generik.
- **Target Pengguna**: Pasangan, teman nongkrong, rekan kantor, maupun pengguna solo usia 17–40 tahun yang lelah dengan jawaban *"terserah"* dan *decision fatigue*.
- **Filosofi Anti-Slop**: Tanpa gradasi ungu/neon, tanpa *glassmorphism*, tanpa bottom navigation bar yang tidak perlu, tanpa bayangan kabur generik.

## Colors

### Light Mode (Default — *Warm Paper*)
- **Canvas (`paper-canvas` `#F6F3EB`)**: Dasar kertas hangat yang nyaman dipandang di luar ruangan dan mengurangi silau putih murni.
- **Surface (`paper-surface` `#FFFDF8`)**: Permukaan kartu, modal, dan tiket hasil.
- **Muted Surface (`paper-muted` `#EAE5D9`)**: Latar chip non-aktif, track progres, dan slot sekunder.
- **Primary Ink (`ink-primary` `#151412`)**: Teks utama, ikon, dan stroke border tegas (kontras > 14:1 terhadap `paper-canvas`).
- **Secondary Ink (`ink-secondary` `#57534E`)**: Subjudul dan keterangan tambahan (kontras > 6.5:1 — lolos WCAG AA).
- **Signal Coral (`signal-coral` `#E5482E`)**: Satu-satunya warna aksi dominan untuk CTA utama, tombol **VETO / CORET**, dan stempel eliminasi.
- **Winner Forest (`winner-forest` `#1A7354`)**: Aksen aman & pemenang untuk Light Mode (kontras tinggi, terasa segar & tuntas).
- **Tag Accents (`tag-cobalt` `#2358D8`, `tag-amber` `#D97706`)**: Hanya untuk badge kecil kategori/energi/budget — tidak pernah mendominasi layar.

### Dark Mode (Otomatis Mengikuti Sistem — *Deep Ink*)
- **Canvas (`dark-canvas` `#131210`)**: Arang hangat gelap (hemat baterai OLED, tidak dingin/klinis).
- **Surface (`dark-surface` `#1E1C19`)**: Kartu dengan border halus `dark-border` (`#3D3832`) agar lapisan tetap jelas tanpa blur shadow.
- **Primary Text (`dark-ink` `#F4F1EA`)** & **Secondary (`dark-ink-secondary` `#A8A29E`)**.
- **Winner Highlight (`winner-lime` `#C8F135`)**: Digunakan secara terukur di Dark Mode sebagai badge/stempel pemenang di atas permukaan gelap (`ink-primary` sebagai teks di atas lime agar kontras tinggi).

## Typography
Semua font menggunakan **Google Fonts berlisensi Open Font License (OFL)** — 100% aman untuk rilis komersial Play Store & App Store (dibundel lokal atau via `google_fonts` dengan fallback aman saat offline):

1. **Display & Headlines (`Bricolage Grotesque`)**: Punya karakter humanis dan tegas saat berukuran besar (`22px–36px`, `letterSpacing: -0.02em` s.d. `-0.03em`) — langsung membedakan VetoPick dari app generik berbasis Inter/Roboto.
2. **Body & Controls (`Plus Jakarta Sans`)**: Super bersih, lega, dan sangat terbaca untuk bahasa Indonesia & Inggris di ukuran `13px–18px`.
3. **Metadata & Counters (`IBM Plex Mono`)**: Untuk penanda ronde (`RND 02/05`), label pemain (`P1 TURN`), tag budget (`RP`), durasi (`30M`), dan stempel kartu (`VETOED`) — menciptakan estetika tiket cetak Swiss.

## Layout
- **Arsitektur Navigasi (Tanpa Bottom Nav)**:
  - **Home Hub** sebagai pusat tunggal: header minimalis (logo tipografi + ikon *Riwayat* & *Tema/Info*), **2 Hero Action Cards di Thumb Zone bawah/tengah** (*Veto Bareng 2–4 Orang* & *Pilih Sendiri 15 Detik*), dan daftar horizontal/vertikal **Deck Pilihan** + tombol **+ Buat Deck**.
  - Semua sesi (*Pass-the-Phone Veto*, *Solo Filter → Bracket*, *Winner Card*, *Deck Editor*) berjalan sebagai **full-screen focused stack** atau **modal sheet** yang otomatis fokus 1 tugas per layar.
- **Grid & Margins**: Margin horizontal tetap `20px` (atau `24px` pada layar lebar ≥ 412dp), jarak antar blok `16px–24px`, semua layar wajib dibungkus `SafeArea`.
- **Thumb Zone Ergonomics**: Aksi paling sering ditekan (Mulai Veto, Tombol Veto/Simpan, Pilih A/B di Bracket, Bagikan Hasil) selalu berada di **sepertiga bawah layar**.

## Elevation & Depth
VetoPick **menolak soft drop shadow kabur generik**. Kedalaman dibuat lewat dua teknik saja:
1. **Layar Editorial (Home, Filter, Deck Editor, History)**: Flat crisp surface + border `1.5px solid` (`ink-border` di Light, `dark-border` di Dark) + perbedaan tonal latar (`paper-canvas` vs `paper-surface`).
2. **Momen Taktil (Primary CTA, Kartu Veto Aktif, Kartu Pemenang)**: **Hard-Offset Physical Shadow** tanpa blur (`Offset(0, 4)` atau `Offset(3, 4)`, solid `ink-primary` di Light / `signal-coral` atau `#000000` di Dark). Saat tombol ditekan, posisi tombol **melesak secara fisik** sebesar `(2px, 3px)` menutup bayangannya — terasa seperti tombol fisik sungguhan.

## Shapes
- **Kontainer & Kartu Editorial**: `rounded.md` (`16px`).
- **Kartu Veto & Poster Pemenang**: `rounded.xl` (`28px`) dengan efek potongan tiket (*perforated divider line* putus-putus) pada layar *Pass-the-Phone* dan *Winner Ticket*.
- **Chip Filter & Badge**: `rounded.full` (`999px`) dengan border `1.5px`.
- **Stempel "VETOED"**: Sudut tajam `rounded.xs` (`6px`), border ganda `2px`, diputar `-10°` seperti cap tinta fisik.

## Components
1. **TactilePressButton**: Tombol fisik tinggi `56px` dengan *hard-offset shadow* yang bergeser saat `onTapDown` + `HapticFeedback.lightImpact()`.
2. **VetoSwipeCard**:
   - Berada di tengah layar dengan padding aman minimal `24px` kiri-kanan (mencegah bentrok dengan *edge-back gesture* Android & iOS).
   - Mendukung drag kiri untuk **Veto / Coret** dengan rotasi ringan (maks `±10°`) dan opacity stempel **"VETOED"** yang muncul progresif.
   - **Wajib didampingi tombol eksplisit di bawah kartu** (`[✕ Coret Opsi Ini]` & `[Lewati / Lihat Berikutnya]`) minimal `56px` untuk aksesibilitas dan pengguna baru.
3. **PassPhoneTicket**: Layar penuh privasi di antara giliran pemain — menampilkan nomor/nama pemain besar (`GILIRAN PEMAIN 2`), teks pengingat *"Jangan intip layar sebelum HP diserahkan"*, dan tombol hold/tap besar `[HP Sudah di Tanganku]`.
4. **BracketDuelPair**: Dua kartu besar vertikal/bertumpuk (`Opsi A` vs `Opsi B`) dengan pemisah lingkaran `VS` di tengah — 1 tap langsung mengeliminasi yang kalah dengan animasi keluar cepat.
5. **WinnerPosterCard**: Kartu tiket pemenang siap-screenshot & siap-share (menampilkan judul pemenang, nama deck, jumlah opsi yang tersingkir dalam monospace, stempel `DEAL!`, tombol 1-tap share teks ke WhatsApp, dan tombol "Veto Ulang").

## Motion & Haptics
- **Fisika Spring**: Gunakan kurva `Curves.easeOutBack` / `SpringSimulation` ringan (`180ms–260ms`) untuk snap-back kartu dan kemunculan stempel — hindari animasi lambat > 400ms yang menghambat ritme 15 detik.
- **Peta Haptics**:
  - Pilih filter chip / tap sekunder: `HapticFeedback.selectionClick()`
  - Tekan tombol taktil: `HapticFeedback.lightImpact()`
  - Kartu berhasil di-Veto (lewat threshold): `HapticFeedback.mediumImpact()`
  - Reveal Pemenang di `WinnerScreen`: `HapticFeedback.heavyImpact()`
- **Respect Reduce Motion**: Periksa `MediaQuery.disableAnimationsOf(context)` — jika aktif, ganti rotasi/lempar kartu dengan fade singkat.

## Do's and Don'ts
- **DO**: Gunakan maksimal 1 warna aksen dominan (`signal-coral`) per layar agar mata langsung tahu aksi utamanya.
- **DO**: Pastikan setiap elemen interaktif berukuran minimal `48dp × 48dp` dengan jarak antar tombol minimal `12px`.
- **DO**: Tampilkan state kosong (*empty state*) yang ramah saat filter solo terlalu ketat (sediakan tombol 1-tap *"Longgarkan Filter"*).
- **DO**: Gunakan bahasa Indonesia yang luwes, santai, dan singkat (contoh: *"Coret yang paling nggak mau"*, *"Serahkan HP ke Pemain 2"*, *"Deal! Ini pemenangnya"*).
- **DON'T**: Jangan gunakan warna ungu/violet/indigo-cyan gradasi atau efek *glassmorphism* buram.
- **DON'T**: Jangan tambahkan Bottom Navigation Bar, hamburger drawer, atau form panjang sebelum pengguna bisa langsung mencoba Veto.
- **DON'T**: Jangan bergantung pada gesture swipe saja tanpa tombol eksplisit yang terlihat jelas.
- **DON'T**: Jangan biarkan area swipe menyentuh tepi 20px terluar layar (zona *system back gesture*).
