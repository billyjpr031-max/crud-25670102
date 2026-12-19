# Batik Nusantara

Pengembangan UTS 25670102 dengan CRUD Flutter dan database SQLite (sqflite). Tiga parameter tambahan adalah teknik pembuatan, jenis kain, dan harga per meter. Harga, teknik, dan jenis kain pada data awal merupakan contoh katalog untuk praktikum; bukan harga pasar atau hasil identifikasi kain dari foto.

Fitur asli tetap ada: login, beranda, jelajahi batik, detail, favorit, kuis, tentang aplikasi, dan simulasi pemesanan melalui Hubungi Admin. Menu Kelola Data Batik hanya tersedia bagi admin untuk menambah, membaca, mengedit, dan menghapus data motif.

## Menjalankan
1. Ekstrak ZIP, buka folder yang berisi pubspec.yaml di VS Code.
2. Siapkan emulator atau HP Android.
3. Jalankan `flutter pub get` dan `flutter run`.
4. Jika Flutter meminta file Android/Gradle yang belum ada, jalankan `flutter create --platforms=android --project-name uts_25670102 .` lalu ulangi `flutter pub get` dan `flutter run`. Hapus file bawaan test/widget_test.dart jika otomatis dibuat, karena bukan bagian aplikasi ini.
5. Login sebagai pengguna: contoh username `pengguna`, password `123`. Login sebagai admin: username `admin`, password `admin123`.
6. Gunakan menu Keluar untuk berganti akses. Pengguna tidak mempunyai menu maupun izin untuk mengubah data batik.

Login ini adalah simulasi lokal untuk praktikum, bukan autentikasi untuk aplikasi produksi.

Target project adalah Android, bukan Chrome. Database batik_nusantara_final.db dibuat otomatis pada pemakaian pertama. Nama database baru mencegah konflik dengan versi draf sebelumnya.

## Pengujian dan screenshot
- Login pengguna: Beranda tidak mempunyai tombol Kelola Data Batik.
- Login admin: Beranda Admin mempunyai tombol Kelola Data Batik.
- Create: isi nama, asal, teknik, jenis kain, harga per meter, deskripsi, filosofi, foto (opsional).
- Read: simpan dan lihat data pada Kelola Data Batik serta Jelajahi Batik.
- Update: edit harga atau jenis kain, simpan, kemudian buka detail data.
- Delete: tekan ikon hapus, periksa dialog konfirmasi dan hasil daftar sesudah dihapus.
- Tutup dan buka aplikasi untuk memeriksa penyimpanan lokal.

Screenshot harus diambil dari aplikasi Flutter yang dijalankan pada emulator atau HP Android.
