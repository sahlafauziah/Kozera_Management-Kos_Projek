# KOZERA – Kos Management Application

## 1. Nama Aplikasi dan Tema

**Nama aplikasi:** KOZERA – Kos Management Application  
**Tema:** Manajemen kos, khususnya pengelolaan jadwal piket, tugas piket, dan informasi kos.

**Alasan memilih tema:**

Tema manajemen kos dipilih karena kegiatan di lingkungan kos membutuhkan pengaturan yang jelas, terutama dalam pembagian jadwal piket dan penyampaian informasi kepada penghuni. Jika jadwal dan pengumuman hanya disampaikan secara lisan atau melalui percakapan, informasi dapat terlewat dan tugas kebersihan bisa terlupakan. Oleh karena itu, KOZERA dibuat untuk membantu mengatur jadwal, tugas, dan informasi kos dalam satu aplikasi.

## 2. Tabel Pemetaan Model

| Jenis data | Model | Keterangan |
|---|---|---|
| Data utama | `JadwalPiket` | Menyimpan jadwal piket penghuni berdasarkan tanggal. Data ditampilkan dalam kalender menggunakan `table_calendar`. Admin dapat menambah, mengubah, dan menghapus jadwal. |
| Data aksi | `TugasPiket` | Menyimpan daftar tugas kebersihan beserta status pengerjaannya. Pengguna dapat mencentang tugas yang sudah selesai. Perubahan data menggunakan `copyWith()`. |
| Data informasi | `InfoKos` | Menyimpan pengumuman atau informasi kos, termasuk kategori dan respons penghuni. Model ini digunakan pada fitur Info Kos yang dibuat sendiri. |

**Model pendukung:** `TransaksiKas` untuk data pemasukan dan pengeluaran kas, serta `AppUser` untuk data pengguna aplikasi.

## 3. Penjelasan Singkat Fitur Buatan Sendiri

Fitur buatan sendiri pada aplikasi KOZERA adalah **Info Kos**, yaitu papan informasi digital yang digunakan untuk menyampaikan pengumuman kepada penghuni. Informasi dikelompokkan ke dalam kategori Pengumuman, Pembayaran, Peraturan, dan Fasilitas. Pengguna dapat memfilter informasi berdasarkan kategori, membuka halaman detail, serta memberikan respons interaktif seperti Ya/Tidak, Sudah/Belum, konfirmasi hadir, atau konfirmasi baca. Admin juga dapat membuat informasi baru melalui formulir yang tersedia dan aplikasi akan menampilkan notifikasi setelah informasi dibuat.

## 4. Screenshot Setiap Tab

Tambahkan screenshot dari aplikasi yang sedang berjalan pada setiap tab berikut.

### 4.1 Tab Beranda

_Tambahkan screenshot halaman Beranda di sini._

![Screenshot Tab Beranda](screenshots/beranda.png)

### 4.2 Tab Jadwal – Sub-tab Piket

_Tambahkan screenshot halaman Jadwal pada sub-tab Piket di sini._

![Screenshot Jadwal Piket](screenshots/jadwal_piket.png)

### 4.3 Tab Jadwal – Sub-tab Checklist

_Tambahkan screenshot halaman Jadwal pada sub-tab Checklist di sini._

![Screenshot Checklist Piket](screenshots/checklist_piket.png)

### 4.4 Tab Info Kos

_Tambahkan screenshot halaman Info Kos di sini._

![Screenshot Info Kos](screenshots/info_kos.png)

### 4.5 Tab Profil

_Tambahkan screenshot halaman Profil di sini._

![Screenshot Profil](screenshots/profil.png)

## 5. Screenshot Beranda Sebelum dan Sesudah Item Dicentang

Bagian ini menunjukkan perubahan tampilan Beranda setelah salah satu tugas piket ditandai selesai pada sub-tab Checklist.

### 5.1 Beranda Sebelum Item Dicentang

_Tambahkan screenshot Beranda sebelum item checklist dicentang._

![Beranda Sebelum Item Dicentang](screenshots/beranda_sebelum_dicentang.png)

### 5.2 Beranda Sesudah Item Dicentang

_Tambahkan screenshot Beranda setelah item checklist dicentang._

![Beranda Sesudah Item Dicentang](screenshots/beranda_sesudah_dicentang.png)

## 6. Hasil `flutter test`

Pengujian dilakukan dengan menjalankan perintah berikut dari direktori utama proyek:

```bash
flutter test
```

**Hasil pengujian:**

Tempelkan keluaran asli dari terminal setelah menjalankan `flutter test` di bawah ini. Jangan mengisi hasil pengujian dengan perkiraan.

```text
[Tempel hasil flutter test di sini]
```
