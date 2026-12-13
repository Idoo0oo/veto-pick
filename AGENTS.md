# Project Rules — `hello_app` (Flutter Mobile)

## Project Profile
- **Framework**: Flutter (Dart SDK `^3.14.3`, mendukung Dart *dot shorthand syntax* seperti `.fromSeed(...)` dan `.center`).
- **Target Platform Utama**: Android & iOS (Mobile-first). Prioritaskan pola navigasi, gestur, `SafeArea`, dan pedoman UX mobile (Material 3 / Cupertino) daripada pola web/desktop.
- **Dependensi Aktif**: `flutter`, `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`, `flutter_lints: ^6.0.0`.
- **Arsitektur & State Management**: Belum dikunci — gunakan struktur Flutter standar yang bersih dan modular untuk saat ini. Sebelum menambahkan package state management eksternal (mis. Riverpod, BLoC/Cubit, Provider) atau merombak arsitektur besar, konfirmasi dulu ke pengguna.

## Flutter Engineering Standards
1. **Default Specialist**: Gunakan perspektif `@mobile-developer` dan skill `mobile-design` untuk desain layar, komponen UI, navigasi, dan interaksi mobile Android/iOS.
2. **Widget & Performance**:
   - Gunakan `const` constructor sedapat mungkin untuk mencegah *rebuild* yang tidak perlu.
   - Pisahkan widget kompleks menjadi class `StatelessWidget`/`StatefulWidget` kecil daripada helper method panjang.
   - Hindari logika bisnis berat di dalam `build()`.
   - Gunakan `ListView.builder` / `SliverList` untuk daftar panjang (jangan `Column` dalam `SingleChildScrollView`).
3. **Mobile UX & Platform Feel**:
   - Jaga ukuran target sentuh minimal 44pt (iOS) / 48dp (Android) dengan jarak antar elemen yang nyaman.
   - Selalu sediakan *loading state*, *empty state*, dan *error state* dengan opsi *retry* untuk operasi asinkron.
4. **Lints & Code Quality**:
   - Patuhi `analysis_options.yaml` (`package:flutter_lints/flutter.yaml`).
   - Hindari `print()` di kode produksi; gunakan `debugPrint()` atau logger jika diperlukan.
5. **Verifikasi Wajib**:
   - Jalankan `flutter analyze` setelah perubahan kode Dart dan pastikan nol error/warning baru.
   - Jalankan `flutter test` bila mengubah logika atau widget yang memiliki test.
6. **Lingkungan Eksekusi**:
   - OS pengembangan adalah **Windows (PowerShell 5.1)** — gunakan sintaks PowerShell yang valid saat menjalankan perintah CLI.
   - Jangan masukkan `.agents/` atau `AGENTS.md` ke `.gitignore` agar Antigravity selalu dapat mengindeks aturan dan skill proyek.
