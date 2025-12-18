import 'package:firebase_database/firebase_database.dart';

final database = FirebaseDatabase.instance.ref();
final dataSuhu = database.child('dataSuhu');
final dataKelembaban = database.child('dataKelembaban');
final dataJarak = database.child('dataJarak');
final dataUdara = database.child('dataUdara');
final dataCahaya = database.child('dataCahaya');
final modeLampu = database.child('modeLampu');
final lamp1 = database.child('lamp1');
final lamp2 = database.child('lamp2');