// Praktikum 3 - Tugas 1: Abstract & Interface (Handphone)
import '../lib/perangkat.dart';

void main() {
  var hp = Handphone();
  hp.setNomor(812345678);
  hp.setGelombang('FM 101.5');
  hp.setPixel(108.0);

  print('Nomor Telepon : ${hp.nomer}');
  print('Gelombang     : ${hp.gelombang}');
  print('Kamera        : ${hp.pixel} MP');
  hp.telpon();
  hp.ambilGambar();
}
