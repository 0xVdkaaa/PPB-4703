// Praktikum 12 - Tugas: Aplikasi CRUD FirebaseKu
// Data barang disimpan di Cloud Firestore (koleksi 'barang').
// Field: kdbrg, nmbrg, satuan, hrgbeli, hrgjual, stok, stok_min.
//
// CATATAN SETUP: sebelum dijalankan, hubungkan project ini ke
// Firebase milik pengguna (flutterfire configure / google-services.json)
// sesuai langkah Latihan Firebase di modul Praktikum 12.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'form.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'FirebaseKu - Data Barang',
    home: FirebaseKuApp(),
  ));
}

class FirebaseKuApp extends StatefulWidget {
  const FirebaseKuApp({super.key});

  @override
  State<FirebaseKuApp> createState() => _FirebaseKuAppState();
}

class _FirebaseKuAppState extends State<FirebaseKuApp> {
  @override
  Widget build(BuildContext context) {
    FirebaseFirestore firebase = FirebaseFirestore.instance;
    CollectionReference barang = firebase.collection('barang');

    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('FIREBASEKU - DATA BARANG')),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: barang.snapshots(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            var alldata = snapshot.data!.docs;
            return alldata.isNotEmpty
                ? ListView.builder(
                    itemCount: alldata.length,
                    itemBuilder: (_, index) {
                      final item =
                          alldata[index].data() as Map<String, dynamic>;
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(item['nmbrg'][0]),
                        ),
                        title: Text(item['nmbrg'],
                            style: const TextStyle(fontSize: 20)),
                        subtitle: Text(
                            '${item['kdbrg']} - Stok: ${item['stok']} ${item['satuan']} - Jual: Rp ${item['hrgjual']}'),
                        trailing: IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FormPage(
                                    id: snapshot.data!.docs[index].id),
                              ),
                            );
                          },
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      );
                    },
                  )
                : const Center(
                    child: Text('No Data', style: TextStyle(fontSize: 20)),
                  );
          } else {
            return const Center(child: Text('Loading....'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
