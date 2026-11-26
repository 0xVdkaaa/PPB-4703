// Praktikum 2 - Tugas 1: Luas & keliling dengan konsep class & object
import '../lib/bangun_datar.dart';

void main() {
  var persegi = Persegi(8);
  print('PERSEGI (sisi = ${persegi.sisi})');
  print('  Luas     = ${persegi.luas()}');
  print('  Keliling = ${persegi.keliling()}');

  var segitiga = Segitiga(6, 4, 5, 5, 6);
  print('SEGITIGA (alas = ${segitiga.alas}, tinggi = ${segitiga.tinggi})');
  print('  Luas     = ${segitiga.luas()}');
  print('  Keliling = ${segitiga.keliling()}');

  var lingkaran = Lingkaran(7);
  print('LINGKARAN (jari-jari = ${lingkaran.jariJari})');
  print('  Luas     = ${lingkaran.luas().toStringAsFixed(2)}');
  print('  Keliling = ${lingkaran.keliling().toStringAsFixed(2)}');

  var kubus = Kubus(5);
  print('KUBUS (rusuk = ${kubus.rusuk})');
  print('  Luas Permukaan = ${kubus.luasPermukaan()}');
  print('  Volume         = ${kubus.volume()}');
}
