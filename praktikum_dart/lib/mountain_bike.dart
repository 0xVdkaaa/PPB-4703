// Praktikum 3 - Latihan 1: Pewarisan (class turunan)
import 'bicycle.dart';

class MountainBike extends Bicycle {
  int seatHeight = 0;

  void setHeight(int newValue) {
    seatHeight = newValue;
    print('Seat Height: $seatHeight');
  }
}
