import 'package:flutter/material.dart';

String formatRupiah(num number) {
  final isNegative = number < 0;
  final str = number.abs().toInt().toString();
  final buffer = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    buffer.write(str[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      buffer.write('.');
    }
  }
  final formatted = buffer.toString().split('').reversed.join();
  return '${isNegative ? '-Rp ' : 'Rp '}$formatted';
}

Widget buildProductImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
      ),
    );
  }
  return Image.asset(
    path,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 48,
        color: Colors.grey,
      ),
    ),
  );
}
