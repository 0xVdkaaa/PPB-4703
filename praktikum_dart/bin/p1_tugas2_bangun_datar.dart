// Praktikum 1 - Tugas 2: Menghitung luas dan keliling
// Persegi, Lingkaran, dan Kubus (program prosedural)
import 'dart:math';

void main() {
  // 1. Persegi
  double sisi = 8;
  double luasPersegi = sisi * sisi;
  double kelilingPersegi = 4 * sisi;
  print('PERSEGI (sisi = $sisi)');
  print('  Luas     = $luasPersegi');
  print('  Keliling = $kelilingPersegi');

  // 2. Lingkaran
  double jariJari = 7;
  double luasLingkaran = pi * jariJari * jariJari;
  double kelilingLingkaran = 2 * pi * jariJari;
  print('LINGKARAN (jari-jari = $jariJari)');
  print('  Luas     = ${luasLingkaran.toStringAsFixed(2)}');
  print('  Keliling = ${kelilingLingkaran.toStringAsFixed(2)}');

  // 3. Kubus
  double rusuk = 5;
  double luasPermukaanKubus = 6 * rusuk * rusuk;
  double volumeKubus = rusuk * rusuk * rusuk;
  print('KUBUS (rusuk = $rusuk)');
  print('  Luas Permukaan = $luasPermukaanKubus');
  print('  Volume         = $volumeKubus');
}
