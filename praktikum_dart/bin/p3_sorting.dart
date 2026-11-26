// Praktikum 3 - Tugas 2: Aplikasi sorting
import '../lib/sorting.dart';

void main() {
  List<int> data = [29, 10, 14, 37, 13, 5, 22, 8];
  print('Data awal      : $data');
  print('Insertion Sort : ${insertionSort(data)}');
  print('Selection Sort : ${selectionSort(data)}');
  print('Bubble Sort    : ${bubbleSort(data)}');
  print('Merge Sort     : ${mergeSort(data)}');
  print('Quick Sort     : ${quickSort(data)}');
}
