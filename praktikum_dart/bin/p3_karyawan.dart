// Praktikum 3 - Studi Kasus 1: Program Pengelola Data Karyawan
// + Tugas 3: Karyawan Tetap & Karyawan Kontrak (turunan Karyawan)
import '../lib/karyawan.dart';

void main() {
  var staff1 = Karyawan('A123456', 'Paijo');
  var staff2 = Karyawan('B234567', 'Dinda', thnMasuk: 2020);

  print(staff1.deskripsi());
  print(staff2.deskripsi());

  staff1.presensi(DateTime.parse('2024-10-01 08:30:07'));
  staff2.presensi(DateTime.parse('2024-10-01 08:01:03'));

  List<Karyawan> dataStaf = [];
  dataStaf.add(Karyawan('A123456', 'Paijo'));
  dataStaf.add(Karyawan('B123456', 'Nina'));
  dataStaf.add(Karyawan('C123456', 'Bocil'));

  for (int x = 0; x < dataStaf.length; x++) {
    print(dataStaf[x].deskripsi());
  }

  print('\n===== TUGAS 3: KARYAWAN TETAP & KONTRAK =====');
  var tetap = KaryawanTetap('T123456', 'Rizqy',
      gajiPokok: 5000000, jumlahAnak: 2);
  var kontrak = KaryawanKontrak('K123456', 'Ghiyatsi',
      upahHarian: 150000, hariMasuk: 22, jumlahAnak: 1);

  print(tetap.deskripsi());
  print(kontrak.deskripsi());
}
