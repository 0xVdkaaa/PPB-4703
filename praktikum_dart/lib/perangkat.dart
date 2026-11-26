// Praktikum 3 - Tugas 1: Abstract class & Interface

abstract class Radio {
  void setGelombang(String gel);
}

abstract class Kamera {
  void setPixel(double pixel);
  void ambilGambar();
}

class Telepon {
  int nomer = 0;

  void telpon() {
    print('Sedang Menelepon');
  }
}

class Handphone extends Telepon implements Radio, Kamera {
  double pixel = 0;
  String gelombang = '';

  @override
  void ambilGambar() {
    print('Gambar terambil...');
  }

  @override
  void setGelombang(String gel) {
    gelombang = gel;
  }

  @override
  void setPixel(double pixel) {
    this.pixel = pixel;
  }

  void setNomor(int no) {
    nomer = no;
  }
}
