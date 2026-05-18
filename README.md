# Esemka Car Rental - Mobile App

Aplikasi rental mobil berbasis Android/iOS yang dibangun menggunakan **Flutter** dan **Provider State Management**. Aplikasi ini terintegrasi dengan backend Swagger API serta mendukung alur *role-based* untuk **User** dan **Admin**.

---

## Fitur Utama

### Fitur User
* **Katalog Mobil:** Lihat daftar mobil beserta rincian spesifikasi teknis kendaraan.
* **Sewa Mobil (Booking):** Alur pemesanan sewa mobil langsung dari aplikasi dengan format data presisi.
* **Form Pembayaran Digital:** Mengirim konfirmasi bukti transfer bank manual dalam bentuk data teks (`bankName`, `accountNumber`, `accountName`, `transactionId`) tanpa perlu upload foto fisik.

### Fitur Admin
* **Dashboard Statistik:** Pantau jumlah total booking, pembayaran masuk, dan transaksi yang butuh verifikasi.
* **Manajemen Transaksi Simetris:** Tab filter kelola pembayaran yang rapi membagi layar menjadi 4 kategori (`Semua`, `Pending`, `Success`, `Failed`).
* **Verifikasi Instan:** Tombol aksi cepat untuk menyetujui (`success`) atau menolak (`failed`) pembayaran user sesuai validasi ketat backend.

---

## Struktur Folder Proyek (`lib/`)

Proyek ini menggunakan arsitektur **Layered Sederhana** untuk memisahkan logika bisnis dari tampilan:

```text
lib/
├── config/     # Konfigurasi global (Base URL API & tema warna aplikasi)
├── models/     # Model data / Blueprint pemetaan JSON dari Swagger API
├── providers/  # Logika bisnis & State Management aplikasi (Provider)
├── screens/    # Layar tampilan UI (Dikelompokkan per modul: admin, auth, booking, car, home, payment)
├── services/   # Komunikasi HTTP Request langsung ke endpoint API backend
├── widgets/    # Komponen visual kecil yang bisa digunakan berulang kali
└── main.dart   # File utama / Root entry point aplikasi Flutter
