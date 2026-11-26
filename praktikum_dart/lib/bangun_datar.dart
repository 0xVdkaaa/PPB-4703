// Praktikum 2: Class bangun datar & bangun ruang (file class terpisah)
import 'dart:math';

class Persegi {
  double sisi;
  Persegi(this.sisi);

  double luas() => sisi * sisi;
  double keliling() => 4 * sisi;
}

class Segitiga {
  double alas;
  double tinggi;
  double sisiA;
  double sisiB;
  double sisiC;
  Segitiga(this.alas, this.tinggi, this.sisiA, this.sisiB, this.sisiC);

  double luas() => 0.5 * alas * tinggi;
  double keliling() => sisiA + sisiB + sisiC;
}

class Lingkaran {
  double jariJari;
  Lingkaran(this.jariJari);

  double luas() => pi * jariJari * jariJari;
  double keliling() => 2 * pi * jariJari;
}

class Kubus {
  double rusuk;
  Kubus(this.rusuk);

  double luasPermukaan() => 6 * rusuk * rusuk;
  double volume() => rusuk * rusuk * rusuk;
}
