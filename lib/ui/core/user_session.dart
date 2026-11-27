import 'package:flutter/foundation.dart';

import '../../domain/models/app_user.dart';

/// Sesi pengguna dummy (belum ada autentikasi).
class UserSession extends ChangeNotifier {
  AppUser _user = const AppUser(
    nama: 'Sahla',
    email: 'sahla@kozera.id',
    role: UserRole.admin,
  );
  final List<String> _notifikasi = [
    'Pengingat: kas Desember dibayar tanggal 1',
    'Rapat penghuni bulanan hari Sabtu',
  ];
  int _notifBaru = 2;
  bool _notifAktif = true;

  AppUser get user => _user;
  List<String> get notifikasi => List.unmodifiable(_notifikasi);
  int get notifCount => _notifAktif ? _notifBaru : 0;
  bool get notifAktif => _notifAktif;

  void setRole(UserRole role) {
    _user = _user.copyWith(role: role);
    notifyListeners();
  }

  void setNotifAktif(bool value) {
    _notifAktif = value;
    notifyListeners();
  }

  void tambahNotifikasi(String pesan) {
    _notifikasi.insert(0, pesan);
    _notifBaru++;
    notifyListeners();
  }

  void tandaiDibaca() {
    _notifBaru = 0;
    notifyListeners();
  }
}
