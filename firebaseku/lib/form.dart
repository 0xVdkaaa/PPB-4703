// Form tambah & ubah data barang FirebaseKu (Cloud Firestore)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.id});
  final String? id;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  var kdbrgController = TextEditingController();
  var nmbrgController = TextEditingController();
  var satuanController = TextEditingController();
  var hrgbeliController = TextEditingController();
  var hrgjualController = TextEditingController();
  var stokController = TextEditingController();
  var stokMinController = TextEditingController();

  FirebaseFirestore firebase = FirebaseFirestore.instance;
  CollectionReference? barang;

  Future<void> getData() async {
    barang = firebase.collection('barang');
    if (widget.id != null) {
      var data = await barang!.doc(widget.id).get();
      var item = data.data() as Map<String, dynamic>;
      setState(() {
        kdbrgController = TextEditingController(text: item['kdbrg']);
        nmbrgController = TextEditingController(text: item['nmbrg']);
        satuanController = TextEditingController(text: item['satuan']);
        hrgbeliController =
            TextEditingController(text: item['hrgbeli'].toString());
        hrgjualController =
            TextEditingController(text: item['hrgjual'].toString());
        stokController = TextEditingController(text: item['stok'].toString());
        stokMinController =
            TextEditingController(text: item['stok_min'].toString());
      });
    }
  }

  @override
  void initState() {
    getData();
    super.initState();
  }

  Widget _field(String label, TextEditingController controller,
      {bool angka = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: angka ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            fillColor: Colors.white,
            filled: true,
          ),
          validator: (value) =>
              value!.isEmpty ? '$label is Required!' : null,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FORM BARANG'),
        actions: [
          widget.id != null
              ? IconButton(
                  onPressed: () {
                    barang!.doc(widget.id).delete();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                        '/', (Route<dynamic> route) => false);
                  },
                  icon: const Icon(Icons.delete),
                )
              : const SizedBox(),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const CircleAvatar(
              radius: 30,
              child: Icon(Icons.inventory, size: 30),
            ),
            const SizedBox(height: 20),
            _field('Kode Barang', kdbrgController),
            _field('Nama Barang', nmbrgController),
            _field('Satuan', satuanController),
            _field('Harga Beli', hrgbeliController, angka: true),
            _field('Harga Jual', hrgjualController, angka: true),
            _field('Stok', stokController, angka: true),
            _field('Stok Minimum', stokMinController, angka: true),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Submit',
                  style: TextStyle(color: Colors.white)),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  barang = firebase.collection('barang');
                  final data = {
                    'kdbrg': kdbrgController.text,
                    'nmbrg': nmbrgController.text,
                    'satuan': satuanController.text,
                    'hrgbeli': int.tryParse(hrgbeliController.text) ?? 0,
                    'hrgjual': int.tryParse(hrgjualController.text) ?? 0,
                    'stok': int.tryParse(stokController.text) ?? 0,
                    'stok_min': int.tryParse(stokMinController.text) ?? 0,
                  };
                  if (widget.id == null) {
                    barang!.add(data);
                  } else {
                    barang!.doc(widget.id).update(data);
                  }
                  const snackBar =
                      SnackBar(content: Text('Data saved successfully!'));
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      '/', (Route<dynamic> route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
