// Format angka ke Rupiah: 150000 -> Rp 150.000
String formatRupiah(int nilai) {
  final s = nilai.toString();
  final buffer = StringBuffer('Rp ');
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return buffer.toString();
}
