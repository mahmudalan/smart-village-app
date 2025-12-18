import 'package:smart_city/widget/sensor_model.dart';

List<SensorModel> sensor = [
  SensorModel(
      imagePath: 'lib/assets/dht22.jpg',
      descSensor: 'DHT22 adalah sensor yang digunakan untuk mengukur suhu dan kelembaban. Sensor ini lebih akurat dibandingkan DHT11, dengan rentang pengukuran suhu dari -40°C hingga 80°C dan kelembaban dari 0% hingga 100% RH.',
      funcSensor: 'Sensor memiliki elemen resistif untuk mengukur kelembaban dan termistor untuk mengukur suhu.\nData diubah menjadi sinyal digital yang dikirim melalui satu pin data ke mikrokontroler (seperti ESP32).\nKomunikasi menggunakan protokol data serial dengan format tertentu.',
      nameSensor: 'DHT11 Sensor'
  ),
  SensorModel(
      imagePath: 'lib/assets/mq135.webp',
      descSensor: 'MQ135 adalah sensor gas yang digunakan untuk mendeteksi kualitas udara, termasuk gas beracun seperti amonia (NH3), alkohol, benzena, asap, dan karbon dioksida (CO2).',
      funcSensor: 'Sensor bekerja berdasarkan perubahan resistansi material sensitif (SnO2) di dalam sensor, yang berubah ketika terpapar gas tertentu.\nPerubahan resistansi dikonversi menjadi tegangan analog, yang kemudian dibaca oleh ADC pada mikrokontroler.\nDengan menggunakan kalibrasi, nilai tersebut dapat dikonversi menjadi konsentrasi gas dalam ppm (parts per million).',
      nameSensor: 'MQ135 Sensor'
  ),
  SensorModel(
      imagePath: 'lib/assets/bh1750.jpeg',
      descSensor: 'BH1750 adalah sensor cahaya digital yang digunakan untuk mengukur intensitas cahaya dalam satuan lux. Sensor ini sering digunakan dalam aplikasi otomasi cahaya atau perangkat IoT.',
      funcSensor: 'Sensor menggunakan komunikasi I2C untuk mengirim data ke mikrokontroler.\nSensor membaca intensitas cahaya menggunakan fotodioda internal, lalu mengonversinya menjadi nilai digital.\nBH1750 memiliki beberapa mode pengukuran (high/low resolution), yang dapat diatur melalui perintah dari mikrokontroler.',
      nameSensor: 'BH1750 Sensor'
  ),
  SensorModel(
      imagePath: 'lib/assets/32cam.jpeg',
      descSensor: 'ESP32-CAM adalah modul mikrokontroler yang dilengkapi dengan kamera (OV2640) untuk aplikasi pengambilan gambar atau video. Modul ini memiliki Wi-Fi dan Bluetooth, sehingga sering digunakan untuk aplikasi IoT seperti pengawasan jarak jauh.',
      funcSensor: 'ESP32 mengontrol kamera untuk mengambil gambar atau video.\nGambar/video disimpan di memori atau langsung dikirimkan melalui jaringan Wi-Fi.\nData dapat diakses melalui server lokal (web server) atau platform cloud, tergantung konfigurasi.Modul juga dapat digunakan untuk aplikasi AI, seperti pengenalan wajah atau deteksi objek, karena ESP32 memiliki daya pemrosesan yang cukup untuk inferensi model ringan.',
      nameSensor: 'ESP32 Camera'
  ),
];