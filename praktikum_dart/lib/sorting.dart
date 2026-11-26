// Praktikum 3 - Tugas 2: Algoritma sorting

List<int> insertionSort(List<int> data) {
  var list = List<int>.from(data);
  for (int i = 1; i < list.length; i++) {
    int key = list[i];
    int j = i - 1;
    while (j >= 0 && list[j] > key) {
      list[j + 1] = list[j];
      j--;
    }
    list[j + 1] = key;
  }
  return list;
}

List<int> selectionSort(List<int> data) {
  var list = List<int>.from(data);
  for (int i = 0; i < list.length - 1; i++) {
    int minIdx = i;
    for (int j = i + 1; j < list.length; j++) {
      if (list[j] < list[minIdx]) minIdx = j;
    }
    int temp = list[i];
    list[i] = list[minIdx];
    list[minIdx] = temp;
  }
  return list;
}

List<int> bubbleSort(List<int> data) {
  var list = List<int>.from(data);
  for (int i = 0; i < list.length - 1; i++) {
    for (int j = 0; j < list.length - i - 1; j++) {
      if (list[j] > list[j + 1]) {
        int temp = list[j];
        list[j] = list[j + 1];
        list[j + 1] = temp;
      }
    }
  }
  return list;
}

List<int> mergeSort(List<int> data) {
  if (data.length <= 1) return List<int>.from(data);
  int mid = data.length ~/ 2;
  var left = mergeSort(data.sublist(0, mid));
  var right = mergeSort(data.sublist(mid));
  var result = <int>[];
  int i = 0, j = 0;
  while (i < left.length && j < right.length) {
    if (left[i] <= right[j]) {
      result.add(left[i++]);
    } else {
      result.add(right[j++]);
    }
  }
  result.addAll(left.sublist(i));
  result.addAll(right.sublist(j));
  return result;
}

List<int> quickSort(List<int> data) {
  var list = List<int>.from(data);

  void qs(int low, int high) {
    if (low < high) {
      int pivot = list[high];
      int i = low - 1;
      for (int j = low; j < high; j++) {
        if (list[j] < pivot) {
          i++;
          int temp = list[i];
          list[i] = list[j];
          list[j] = temp;
        }
      }
      int temp = list[i + 1];
      list[i + 1] = list[high];
      list[high] = temp;
      int pi = i + 1;
      qs(low, pi - 1);
      qs(pi + 1, high);
    }
  }

  qs(0, list.length - 1);
  return list;
}
