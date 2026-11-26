// Praktikum 2 - Tugas 3: Class NilaiMahasiswa
// Bobot: UTS 30%, Tugas 35%, UAS 35%
class NilaiMahasiswa {
  String nim;
  String nama;
  double nilaiUts;
  double nilaiTugas;
  double nilaiUas;

  NilaiMahasiswa(
      this.nim, this.nama, this.nilaiUts, this.nilaiTugas, this.nilaiUas);

  double get pNilaiUts => 30 / 100 * nilaiUts;
  double get pNilaiTugas => 35 / 100 * nilaiTugas;
  double get pNilaiUas => 35 / 100 * nilaiUas;

  double hitungNilai() => pNilaiUts + pNilaiTugas + pNilaiUas;

  String getNilaiHuruf() {
    double nilaiAkhir = hitungNilai();
    if (nilaiAkhir >= 85) return 'A';
    if (nilaiAkhir >= 70) return 'B';
    if (nilaiAkhir >= 60) return 'C';
    if (nilaiAkhir >= 50) return 'D';
    return 'E';
  }

  String getPredikat() {
    switch (getNilaiHuruf()) {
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

  void cetakNilai() {
    print('NIM        : $nim');
    print('Nama       : $nama');
    print('Nilai UTS  : $nilaiUts');
    print('Nilai Tugas: $nilaiTugas');
    print('Nilai UAS  : $nilaiUas');
    print('Nilai Akhir: ${hitungNilai().toStringAsFixed(2)}');
    print('Nilai Huruf: ${getNilaiHuruf()}');
    print('Predikat   : ${getPredikat()}');
  }
}
