import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF3B3F63);
  static const beige = Color(0xFFF0EBDF);
  static const sky = Color(0xFFA3B8D9);
  static const dark = Color(0xFF353535);
  static const lost = Color(0xFFD64545);
  static const found = Color(0xFF2E8B57);
  static const grey = Color(0xFF8A8A8A);
}

class AppData {
  static const String typeLost = 'lost';
  static const String typeFound = 'found';
  static const String statusOpen = 'open';
  static const String statusReturned = 'returned';

  static const List<String> categories = [
    'Dompet',
    'Handphone',
    'Tas',
    'Kunci',
    'Kartu (KTM/KTP/ATM)',
    'Laptop & Elektronik',
    'Pakaian',
    'Buku & Alat Tulis',
    'Lainnya',
  ];

  static const List<String> colors = [
    'Hitam',
    'Putih',
    'Merah',
    'Biru',
    'Hijau',
    'Kuning',
    'Coklat',
    'Abu-abu',
    'Pink',
    'Lainnya',
  ];
}