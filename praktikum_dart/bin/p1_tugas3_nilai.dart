// Praktikum 1 - Tugas 3: Menghitung nilai akhir mahasiswa
// Bobot: UTS 30%, Tugas 35%, UAS 35%

String getNilaiHuruf(double nilaiAkhir) {
  if (nilaiAkhir >= 85) return 'A';
  if (nilaiAkhir >= 70) return 'B';
  if (nilaiAkhir >= 60) return 'C';
  if (nilaiAkhir >= 50) return 'D';
  return 'E';
}

String getPredikat(String nHuruf) {
  switch (nHuruf) {
    case 'A':
      return 'Sangat Memuaskan';
    case 'B':
      return 'Memuaskan';
    case 'C':
      return 'Cukup';
    case 'D':
      return 'Kurang';
    default:
      return 'Tidak Lulus';
  }
}

double hitungNilai(double nilaiUts, double nilaiTugas, double nilaiUas) {
  double pNilaiUts = 30 / 100 * nilaiUts;
  double pNilaiTugas = 35 / 100 * nilaiTugas;
  double pNilaiUas = 35 / 100 * nilaiUas;
  return pNilaiUts + pNilaiTugas + pNilaiUas;
}

void cetakNilai(String nim, String nama, double nilaiUts, double nilaiTugas,
    double nilaiUas) {
  double nilaiAkhir = hitungNilai(nilaiUts, nilaiTugas, nilaiUas);
  String nHuruf = getNilaiHuruf(nilaiAkhir);
  String predikat = getPredikat(nHuruf);

  print('NIM        : $nim');
  print('Nama       : $nama');
  print('Nilai UTS  : $nilaiUts');
  print('Nilai Tugas: $nilaiTugas');
  print('Nilai UAS  : $nilaiUas');
  print('Nilai Akhir: ${nilaiAkhir.toStringAsFixed(2)}');
  print('Nilai Huruf: $nHuruf');
  print('Predikat   : $predikat');
}

void main() {
  cetakNilai('A11.2020.13139', 'Rizqy Akbar Dinul Putra', 80, 90, 85);
}
