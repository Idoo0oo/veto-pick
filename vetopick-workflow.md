# VetoPick — Panduan Lengkap Workflow Penggunaan Aplikasi

Dokumen ini menjabarkan alur lengkap penggunaan aplikasi mobile **VetoPick** (*Anti-Terserah & Energy-Based Decision Picker*, Android & iOS, 100% *offline-first*) berdasarkan implementasi aktual pada kode sumber proyek.

---

## Peta Alur Aplikasi

```mermaid
flowchart TD
    A["Buka Aplikasi VetoPick"] --> B{"Sudah Onboarding?"}
    B -- "Belum" --> C["Onboarding (2 Slide)<br/>Lanjut / Lewati"]
    C --> D["Home Hub (Pilih Deck)"]
    B -- "Sudah" --> D

    D --> E["Mode 1: Veto Bareng (2-4 Orang)"]
    D --> F["Mode 2: Pilih Sendiri (15 Detik)"]
    D --> G["Buat / Edit Deck"]
    D --> H["Riwayat & Smart Cooldown"]

    E --> E1["Setup Pemain & Cooldown"]
    E1 --> E2["Layar Privasi: Serahkan HP ke Pemain X"]
    E2 --> E3["Arena Veto: Geser Kiri (Coret) / Lihat Lain"]
    E3 -- "Masih > 1 Opsi" --> E2
    E3 -- "Sisa 1 Opsi" --> W["Winner Screen (DEAL!)"]

    F --> F1["Filter Energi x Budget x Waktu"]
    F1 -- "0 Cocok" --> F0["Empty State -> Longgarkan Filter"]
    F0 --> F1
    F1 -- "1 Cocok" --> W
    F1 -- ">= 2 Cocok" --> F2["Rapid Bracket Duel (A vs B)"]
    F2 -- "Lanjut Ronde" --> F2
    F2 -- "Sisa 1 Pemenang" --> W

    W --> W1["Simpan Riwayat + Aktifkan Cooldown 3 Hari"]
    W --> W2["Salin & Bagikan ke Chat / Veto Ulang / Beranda"]
```

---

## 1. Pertama Kali Buka: Onboarding
**File terkait**: [onboarding_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/onboarding/onboarding_screen.dart), [main.dart](file:///c:/Users/User01/projects/hello_app/lib/main.dart)

1. Pada pembukaan pertama, tampil **2 slide pengenalan**:
   - **Slide 1 (`01 / ANTI-TERSERAH`)**: Cara kerja *Veto* — lebih mudah mencoret opsi yang tidak diinginkan daripada memilih dari nol.
   - **Slide 2 (`02 / SOLO & OFFLINE-FIRST`)**: Cara kerja filter kondisi + *Smart Cooldown 3 Hari*.
2. Pengguna dapat tap **Lanjut → Mulai Pakai VetoPick** atau langsung tap **Lewati** di pojok kanan atas.
3. Status onboarding disimpan lokal di perangkat, sehingga saat aplikasi dibuka kembali pengguna langsung masuk ke **Home Hub**.

---

## 2. Layar Utama: Home Hub (Tanpa Bottom Navigation Bar)
**File terkait**: [home_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/home/home_screen.dart), [starter_decks.dart](file:///c:/Users/User01/projects/hello_app/lib/core/data/starter_decks.dart)

Layar utama dirancang sebagai satu pusat cepat (*≤ 2 tap untuk mulai*) dengan 3 bagian utama:

1. **Header Kanan Atas**:
   - **Ubah Tema** (`Sistem` → `Terang / Warm Paper` → `Gelap / Deep Ink`).
   - **Riwayat & Cooldown** (ikon jam) untuk melihat keputusan sebelumnya dan mengelola cooldown.
   - **Buat Deck Baru** (ikon `+`) untuk menambah daftar pilihan sendiri.
2. **Daftar Deck Pilihan**:
   - Tersedia **4 Starter Deck** siap pakai:
     1. *Makan Apa Hari Ini?* (8 opsi kuliner)
     2. *Nongkrong & Quality Time* (6 opsi hangout/date)
     3. *Tontonan Malam Ini* (6 opsi hiburan)
     4. *Lagi Gabut / Low Energy* (6 opsi aktivitas singkat)
   - Tap sebuah deck untuk menjadikannya **deck aktif** (ditandai border coral & bayangan tegas).
   - Tap ikon pengaturan (`tune`) di sisi kanan deck untuk menambah/menghapus opsi di dalamnya.
3. **Panel Aksi Utama (*Thumb Zone* Bawah)**:
   - Menampilkan ringkasan deck aktif + jumlah opsinya.
   - Dua tombol aksi utama: **Veto Bareng (2–4 Orang)** dan **Pilih Sendiri (15 Detik)**.

---

## 3. Workflow Mode 1: Veto Bareng (*Pass-the-Phone*, 2–4 Orang)
**File terkait**: [veto_setup_sheet.dart](file:///c:/Users/User01/projects/hello_app/lib/features/veto_session/veto_setup_sheet.dart), [pass_phone_overlay.dart](file:///c:/Users/User01/projects/hello_app/lib/features/veto_session/pass_phone_overlay.dart), [veto_swipe_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/veto_session/veto_swipe_screen.dart), [veto_engine.dart](file:///c:/Users/User01/projects/hello_app/lib/features/veto_session/veto_engine.dart)

Digunakan saat berdua atau berkelompok (2–4 orang) dengan 1 HP agar tidak terjebak jawaban *"terserah"*.

### Langkah-langkah:
1. **Setup Sesi**:
   - Tap **Veto Bareng (2–4 Orang)** dari Home Hub.
   - Pilih jumlah pemain (`2`, `3`, atau `4 ORANG`).
   - *(Opsional)* Ubah nama panggilan tiap pemain (default: `Pemain 1`, `Pemain 2`, dst.).
   - *(Opsional)* Atur toggle **Aktifkan Smart Cooldown** jika ada opsi di deck yang sedang dalam masa istirahat.
   - Tap **Mulai Veto Sekarang** (membutuhkan minimal 2 opsi pada deck).
2. **Layar Privasi (*Pass-the-Phone Ticket*)**:
   - Sebelum giliran dimulai, kartu disembunyikan oleh layar privasi bertuliskan **`SERAHKAN HP KE [Nama Pemain]`**, nomor ronde, dan jumlah opsi tersisa.
   - Setelah HP diserahkan ke pemain yang bersangkutan, ia menekan **Saya [Nama] — Buka Kartu**.
3. **Aksi di Arena Kartu**:
   - Pemain melihat 1 kartu opsi aktif beserta catatan dan tag (`Budget`, `Durasi`, `Energi`).
   - **Mencoret opsi (Veto)**: **geser kartu ke kiri** hingga muncul stempel **`VETOED`** atau tap tombol **`Coret Ini`** → opsi tersebut langsung disingkirkan dari sesi.
   - **Melewati sementara**: **geser kartu ke kanan** atau tap tombol **`Lihat Lain`** → kartu dipindahkan ke antrean paling belakang sehingga pemain bisa melihat opsi lain dulu sebelum memutuskan mana yang dicoret.
4. **Rotasi Giliran & Pemenang**:
   - Setiap kali 1 opsi dicoret, giliran berpindah ke pemain berikutnya dan layar privasi *Serahkan HP* tampil kembali.
   - Proses berlanjut sampai tersisa **tepat 1 opsi** — itulah opsi pemenang yang tidak diveto oleh siapa pun.
5. **Proteksi Keluar Tidak Sengaja**:
   - Menekan tombol Back saat sesi masih berlangsung akan memunculkan dialog konfirmasi agar progres eliminasi tidak terhapus tidak sengaja.

---

## 4. Workflow Mode 2: Pilih Sendiri (15 Detik — Solo Filter & Rapid Bracket)
**File terkait**: [solo_filter_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/solo_picker/solo_filter_screen.dart), [bracket_duel_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/solo_picker/bracket_duel_screen.dart), [bracket_engine.dart](file:///c:/Users/User01/projects/hello_app/lib/features/solo_picker/bracket_engine.dart)

Digunakan untuk mengambil keputusan sendiri dengan cepat sesuai kondisi saat ini.

### Langkah-langkah:
1. **Filter Konteks (Opsional)**:
   - Tap **Pilih Sendiri (15 Detik)** dari Home Hub.
   - Pilih chip filter sesuai kondisi saat ini (boleh kosong, sebagian, atau ketiganya):
     - **Energi**: `Santai` / `Normal` / `Gaspol`
     - **Budget**: `Hemat (RP)` / `Sedang (RP+)` / `Bebas (RP++)`
     - **Waktu**: `< 15 mnt` / `30 mnt` / `1 jam+`
   - Counter secara otomatis menghitung jumlah opsi yang cocok dan jumlah tap duel yang diperlukan (`N - 1` tap).
   - **Jika 0 opsi cocok**: tampil *empty state* dengan tombol 1-tap **Longgarkan Semua Filter**.
   - **Jika tepat 1 opsi cocok**: tombol menjadi **Langsung Pilih Ini** dan langsung menuju layar pemenang tanpa duel.
2. **Rapid Bracket Duel (A vs B)**:
   - Tap **Mulai Duel Cepat** saat ada ≥ 2 opsi cocok.
   - Layar menampilkan **2 kartu besar (`OPSI A` vs `OPSI B`)** dengan progress bar dan penanda `DUEL X/Y • RONDE Z`.
   - Cukup **tap kartu yang lebih diinginkan**; opsi yang menang melaju ke ronde berikutnya dalam format turnamen hingga tersisa **1 pemenang final**.

---

## 5. Layar Pemenang & Mekanisme Smart Cooldown
**File terkait**: [winner_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/result/winner_screen.dart), [deck_controller.dart](file:///c:/Users/User01/projects/hello_app/lib/core/controllers/deck_controller.dart), [decision_option.dart](file:///c:/Users/User01/projects/hello_app/lib/core/models/decision_option.dart)

Saat pemenang ditemukan (dari Mode 1 maupun Mode 2):
1. **Winner Poster Card**: Menampilkan kartu tiket bergaya cetak dengan stempel **`DEAL!`**, nama pemenang, catatan, jumlah opsi yang tersingkir (mis. `7/8 DICORET`), serta tag budget/waktu/energi.
2. **Penyimpanan Lokal & Smart Cooldown Otomatis**:
   - Keputusan otomatis dicatat ke **Riwayat** (disimpan offline di `shared_preferences`, hingga 60 catatan terbaru).
   - Opsi pemenang otomatis masuk **Smart Cooldown selama 3 hari** agar tidak terus-terusan terpilih beruntun.
   - **Fallback aman**: Jika opsi yang tidak cooldown pada sebuah deck tersisa kurang dari 2, sistem otomatis menampilkan seluruh opsi deck agar sesi tetap bisa dimainkan tanpa macet.
3. **Aksi Setelah Menang**:
   - **Salin & Bagikan ke Chat**: menyalin ringkasan teks siap kirim ke WhatsApp/grup ke clipboard.
   - **Veto Ulang**: memulai ulang sesi pada deck yang sama.
   - **Beranda**: kembali ke Home Hub.

---

## 6. Kelola Custom Deck & Riwayat
### A. Buat / Edit Deck
**File terkait**: [deck_editor_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/decks/deck_editor_screen.dart)
1. Buka lewat tombol **`+`** di Home Hub (deck baru) atau ikon **`tune`** pada deck yang sudah ada (edit).
2. Isi **Nama Deck**, **Deskripsi singkat (opsional)**, dan pilih **Ikon Deck**.
3. Tambahkan minimal **2 opsi** pada panel **TAMBAH OPSI BARU** (judul opsi, catatan opsional, serta tag Energi, Budget, dan Waktu).
4. Opsi bisa dihapus satu per satu lewat tombol `×`.
5. Tap **Simpan Deck** / **Simpan Perubahan**.
   - *Catatan*: Deck custom dapat dihapus permanen lewat ikon tong sampah di kanan atas; deck bawaan (*starter*) dapat diedit opsinya namun dilindungi dari penghapusan permanen.

### B. Riwayat & Reset Cooldown
**File terkait**: [history_screen.dart](file:///c:/Users/User01/projects/hello_app/lib/features/decks/history_screen.dart)
1. Buka lewat ikon **jam** di kanan atas Home Hub.
2. Menampilkan daftar keputusan terbaru beserta mode (`VETO BARENG` / `PILIH SENDIRI`), waktu, nama deck, dan jumlah opsi yang dicoret.
3. Untuk opsi yang masih dalam masa istirahat, muncul penanda **`COOLDOWN XH LAGI`** beserta tombol **Buka Sekarang** untuk mencabut cooldown opsi tersebut secara manual.
4. Tersedia tombol **Reset Cooldown** di pojok kanan atas untuk menghapus seluruh status cooldown sekaligus.
