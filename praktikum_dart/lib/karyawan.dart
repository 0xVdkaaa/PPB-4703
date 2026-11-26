// Praktikum 3 - Studi Kasus: Program Pengelola Data Karyawan
// Menerapkan null safety: alamat boleh null, npp & nama tidak boleh null.
class Karyawan {
  String npp; // not nullable
  String nama; // not nullable
  String? alamat; // nullable
  int thnMasuk;
  int _gaji = 2900000;

  Karyawan(this.npp, this.nama, {this.thnMasuk = 2015, this.alamat});

  int get gaji => _gaji;

  void presensi(DateTime jamMasuk) {
    if (jamMasuk.hour > 8) {
      print('$nama datang terlambat');
    } else {
      print('$nama datang tepat waktu');
    }
  }

  String deskripsi() {
    String teks = '''
=================================
NPP: $npp
Nama: $nama
Gaji: $_gaji
''';
    return teks;
  }
}

// Praktikum 3 - Tugas 3: Karyawan Tetap
// Total gaji = gaji pokok + tunjangan anak
class KaryawanTetap extends Karyawan {
  int gajiPokok;
  int tunjanganAnak;
  int jumlahAnak;

  KaryawanTetap(String npp, String nama,
      {int thnMasuk = 2015,
      required this.gajiPokok,
      this.tunjanganAnak = 200000,
      this.jumlahAnak = 0})
      : super(npp, nama, thnMasuk: thnMasuk);

  int hitungTotalGaji() => gajiPokok + (tunjanganAnak * jumlahAnak);

  @override
  String deskripsi() {
    return '''
=================================
NPP: $npp
Nama: $nama
Status: Karyawan Tetap
Gaji Pokok: $gajiPokok
Tunjangan Anak: ${tunjanganAnak * jumlahAnak} ($jumlahAnak anak)
Total Gaji: ${hitungTotalGaji()}
''';
  }
}

// Praktikum 3 - Tugas 3: Karyawan Kontrak
// Total upah = (upah harian x hari masuk) + tunjangan anak
class KaryawanKontrak extends Karyawan {
  int upahHarian;
  int hariMasuk;
  int tunjanganAnak;
  int jumlahAnak;

  KaryawanKontrak(String npp, String nama,
      {int thnMasuk = 2015,
      required this.upahHarian,
      this.hariMasuk = 0,
      this.tunjanganAnak = 150000,
      this.jumlahAnak = 0})
      : super(npp, nama, thnMasuk: thnMasuk);

  int hitungTotalUpah() =>
      (upahHarian * hariMasuk) + (tunjanganAnak * jumlahAnak);

  @override
  String deskripsi() {
    return '''
=================================
NPP: $npp
Nama: $nama
Status: Karyawan Kontrak
Upah Harian: $upahHarian x $hariMasuk hari
Tunjangan Anak: ${tunjanganAnak * jumlahAnak} ($jumlahAnak anak)
Total Upah: ${hitungTotalUpah()}
''';
  }
}
