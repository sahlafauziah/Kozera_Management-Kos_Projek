# KOZERA - Kos Management Application

**Tema:** manajemen kos (jadwal piket, tugas piket, dan informasi kos).

> Alasan memilih tema: tulis 2-3 kalimat alasanmu di sini (misalnya karena
> kamu/teman tinggal di kos dan butuh cara rapi untuk mengatur piket dan
> pengumuman).

## Pemetaan Model

| Jenis data | Model | Keterangan |
|---|---|---|
| Data utama | `JadwalPiket` | Jadwal piket penghuni per tanggal (kalender `table_calendar`, admin bisa tambah/ubah/hapus) |
| Data aksi | `TugasPiket` | Tugas piket yang dicentang di sub-tab Checklist pada menu Jadwal (`copyWith()`) |
| Data informasi | `InfoKos` | Pengumuman/informasi kos (fitur buatan sendiri) |

Model pendukung: `TransaksiKas`, `AppUser`.

## Arsitektur

View -> ViewModel (`ChangeNotifier`) -> Repository -> Service (`Future.delayed`).
Service dan semua Repository didaftarkan di `lib/config/dependencies.dart`
dengan `MultiProvider`, lalu diambil dengan `context.read()`.
`TugasPiketRepository`, `JadwalPiketRepository`, dan `InfoKosRepository` adalah
`ChangeNotifier`, sehingga Beranda dan badge tab Jadwal ikut berubah saat data
diubah.

## Navigasi

Beranda, Jadwal (sub-tab Piket dan Checklist), Info Kos, Profil.
Beranda berisi Info Kos (carousel otomatis), Jadwal Piket Hari Ini, dan
Aktivitas Kos. Profil memuat dua metode pembayaran: E-Wallet dan Rekening Bank.

## Fitur Buatan Sendiri: Info Kos

Papan informasi kos dengan kategori (Pengumuman, Pembayaran, Peraturan,
Fasilitas), filter kategori, halaman detail, respons interaktif
(Ya/Tidak, Sudah/Belum, konfirmasi hadir/baca), dan form pembuatan informasi
baru yang memicu notifikasi.

## Cara Menjalankan

```bash
flutter create .      # sekali saja, untuk membuat folder android/ios dll.
flutter pub get
flutter run
flutter test
```

## Screenshot

- Tab Beranda: _tambahkan_
- Tab Jadwal (sub-tab Piket): _tambahkan_
- Tab Jadwal (sub-tab Checklist): _tambahkan_
- Tab Info Kos: _tambahkan_
- Tab Profil: _tambahkan_
- Beranda sebelum item dicentang: _tambahkan_
- Beranda sesudah item dicentang: _tambahkan_

## Hasil `flutter test`

```
tempel hasil flutter test di sini
```
