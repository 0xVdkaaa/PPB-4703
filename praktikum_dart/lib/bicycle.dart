// Praktikum 3 - Latihan 1: Pewarisan (class induk)
class Bicycle {
  int speed = 0;
  int gear = 0;

  void changeGear(int newValue) {
    gear = gear + newValue;
    print('\nGear: $gear');
  }

  void speedUp(int increment) {
    speed = speed + increment;
    print('\nSpeed: $speed');
  }
}
