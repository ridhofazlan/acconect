# ACConnect

Marketplace jasa servis AC berbasis PHP Native, PDO, MySQL/MariaDB, Bootstrap 5, Leaflet, dan OpenStreetMap. MVP ini mencakup akun pelanggan/teknisi/admin, persetujuan teknisi, pencarian teknisi berdasarkan koordinat dan wilayah, booking, status pekerjaan, pembayaran tunai atau bukti QRIS, ulasan, komisi, setoran komisi manual, pengaduan, dan laporan CSV.

## Menjalankan di XAMPP

1. Salin folder project ke `C:\xampp\htdocs\acconnect`.
2. Jalankan Apache dan MySQL dari XAMPP Control Panel.
3. Buka `http://localhost/phpmyadmin`, pilih **Import**, lalu import `database.sql`. File akan membuat database `acconnect_db` beserta tabel, kategori, dan akun demo.
4. Periksa `config/database.php`. Konfigurasi awal memakai host `127.0.0.1`, user `root`, dan password kosong (default XAMPP). Sesuaikan bila instalasi Anda berbeda.
5. Buka `http://localhost/acconnect`.

Pastikan ekstensi PHP PDO MySQL, Fileinfo, dan OpenSSL aktif. Dokumen identitas dan bukti QRIS disimpan di folder upload yang ditolak oleh Apache dan hanya disajikan melalui route terautentikasi.

`database.sql` mereset tabel ACConnect yang namanya tercantum di script. Import ke database demo kosong; jangan gunakan untuk database yang sudah berisi data yang ingin dipertahankan.

Untuk database ACConnect yang sudah digunakan, pilih database tersebut di phpMyAdmin lalu import database_migrations/001_booking_services.sql, database_migrations/002_platform_fee_and_payouts.sql, lalu database_migrations/003_weekly_commissions_and_audit.sql masing-masing satu kali. Migrasi menambah kolom dan tabel pembayaran/setoran tanpa menghapus tabel lama. Buat salinan database sebelum migrasi.

## Akun demonstrasi

Semua akun demo menggunakan kata sandi awal **`password`**:

| Role | Email |
|---|---|
| Admin | `admin@acconnect.test` |
| Pelanggan | `customer@acconnect.test` |
| Teknisi disetujui | `technician@acconnect.test` |

Ubah kata sandi admin setelah login melalui menu **Profil**. Akun dan data dalam SQL hanya untuk demonstrasi; hapus/ganti sebelum dipakai publik.

## Alur yang tersedia

- Pelanggan mendaftar, login, mencari teknisi terverifikasi/tersedia, memilih satu atau beberapa layanan yang ditawarkan teknisi dalam satu pesanan, melihat total estimasi, memilih jadwal, mengonfirmasi pekerjaan selesai, membayar tunai atau mengirim bukti QRIS, lalu memberi ulasan.
- Teknisi mendaftar dengan status `pending` dan wajib mengunggah foto identitas. Admin dapat melihat dokumen melalui route admin khusus; file identitas tidak dapat diakses langsung dari URL. Admin menyetujui, meminta revisi, atau menolak. Hanya teknisi `approved` yang dapat menerima pesanan.
- Teknisi mengelola profil usaha, lokasi GPS, layanan/harga, foto profil/usaha, dan tujuan pencairan berupa rekening bank atau QRIS.
- Teknisi memperbarui status pesanan dari diterima, menuju lokasi, dikerjakan, hingga pekerjaan selesai.
- Pilihan metode tersimpan sejak booking, sehingga teknisi dapat memulai pekerjaan. Pembayaran QRIS/transfer, bukti, dan verifikasi manual Admin berlangsung setelah kedua pihak menyatakan pekerjaan selesai; Admin kemudian mentransfer 90% ke teknisi.
- Harga pelanggan adalah harga jasa yang disepakati. Backend menghitung komisi ACConnect 10% dari harga jasa dan bagian teknisi 90%; contoh harga Rp150.000 menghasilkan komisi Rp15.000 dan bagian teknisi Rp135.000. Untuk Cash, pelanggan menyerahkan harga jasa ke teknisi dan teknisi menyetor komisi per minggu. Untuk QRIS/transfer ACConnect, Admin memverifikasi dana setelah pekerjaan selesai lalu mentransfer bagian 90% kepada teknisi dengan bukti transfer.
- Admin melihat ringkasan, verifikasi, data pelanggan, pesanan, transaksi, komisi/setoran, dan laporan tanggal yang dapat diekspor CSV.

## Peta dan keterbatasan integrasi

Peta menggunakan Leaflet dan tile OpenStreetMap yang dimuat dari CDN. GPS browser meminta izin pengguna dan hanya dipakai untuk koordinat pencarian. Jika izin ditolak, pencarian masih dapat memakai teks wilayah yang cocok dengan alamat/area layanan; geocoding alamat ke koordinat belum diintegrasikan. Koordinat teknisi demo di SQL adalah data contoh dan bukan lokasi yang diverifikasi.

Pembayaran QRIS pada MVP hanya menyimpan unggahan bukti gambar dan memerlukan konfirmasi manual. Tidak ada payment gateway, verifikasi QRIS otomatis, transfer split, email/SMS, atau API geocoding. Admin dapat menambah, mengubah, dan menonaktifkan jenis layanan dari menu Layanan; teknisi memilih layanan yang tersedia lalu mengatur harga masing-masing. Admin mengatur QRIS dan rekening ACConnect dari menu Pembayaran ACConnect. Untuk deployment publik, aktifkan HTTPS, ganti kredensial database, tambahkan kebijakan privasi, batas percobaan login, reset password, dan review keamanan.

## Keamanan yang diterapkan

- Password memakai `password_hash` dan `password_verify`.
- Query database memakai PDO prepared statements.
- Formulir perubahan data memakai token CSRF.
- Session ID diperbarui setelah login.
- Halaman dan aksi dibatasi berdasarkan role serta kepemilikan booking.
- File bukti dibatasi JPG/PNG/WEBP dengan batas ukuran 4 MB dan nama acak.
- Komisi 10% dan bagian teknisi 90% dihitung server-side dari harga akhir. Unique transaksi pada komisi dan pencairan mencegah pencatatan ganda; setoran Cash mingguan, verifikasi manual, audit, dan pencairan 90% dicatat terpisah. Bukti pembayaran disajikan lewat route role-protected; folder upload pembayaran ditolak akses langsung.


## Pemeriksaan alur pembayaran

Skrip simulasi database dapat dijalankan pada database uji kosong setelah mengimpor database.sql: C:\xampp\php\php.exe tests\payment_workflow.php. Skrip memakai transaksi database dan me-rollback seluruh data uji.

## GitHub

Repository project: `https://github.com/ridhofazlan/acconect.git`.

To get the project on a teammate's computer:

```powershell
git clone https://github.com/ridhofazlan/acconect.git
cd acconect
Copy-Item config/database.example.php config/database.php
```

Then edit `config/database.php` with that computer's MySQL settings. Import `database.sql` only into a fresh local database; for an existing ACConnect database, apply the listed migrations once instead. Uploaded profile photos, documents, payment proofs, and QRIS images are intentionally excluded from Git. A new clone must create its local uploads as users upload files and configure its own ACConnect QRIS/bank details.

After the project owner pushes changes to the shared branch, teammates can update their local checkout with:

```powershell
git pull
```

Never force-push or commit local database credentials or user-uploaded files.