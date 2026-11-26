// Praktikum 3 - Latihan 1: Pewarisan Bicycle -> MountainBike
import '../lib/mountain_bike.dart';

void main() {
  // Membuat object
  var mbike = MountainBike();

  // Memanggil method di object
  mbike.speedUp(10);
  mbike.changeGear(2);
  mbike.setHeight(20);
}
