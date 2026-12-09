// Hanya dikompilasi di platform dengan dart:io (Android/desktop).
// Dipilih lewat conditional import di main.dart, jadi file ini tidak pernah
// ikut dalam build web.
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void initDesktopSqlite() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}
