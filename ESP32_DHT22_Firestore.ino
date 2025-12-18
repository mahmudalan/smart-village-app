#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include <DHT.h>
#include <time.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>

// WiFi credentials
#define WIFI_SSID "Alan Nation"
#define WIFI_PASSWORD "Alan300703"

// Firebase credentials
#define API_KEY "AIzaSyA3-PlmMSUkTm_BLa04K_mAeh85aZemRB0"
#define DATABASE_URL "https://sk-project-16921-default-rtdb.firebaseio.com/"
#define USER_EMAIL "mahmud@gmail.com"
#define USER_PASSWORD "Mahmud12345"

// DHT22 sensor setup
#define DHTPIN 26
#define DHTTYPE DHT22
DHT dht(DHTPIN, DHTTYPE);

// Firebase objects
FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

// NTP Time setup
const char* ntpServer = "pool.ntp.org";
const long gmtOffset_sec = 25200; // GMT+7
const int daylightOffset_sec = 0;

void setup() {
  Serial.begin(115200);
  delay(1000);

  // WiFi connection
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting to Wi-Fi");
  while (WiFi.status() != WL_CONNECTED) {
    Serial.print(".");
    delay(300);
  }
  Serial.println();
  Serial.print("Connected with IP: ");
  Serial.println(WiFi.localIP());
  Serial.println();

  // Time setup
  configTime(gmtOffset_sec, daylightOffset_sec, ntpServer);

  // Firebase config
  config.api_key = API_KEY;
  config.database_url = DATABASE_URL;
  auth.user.email = USER_EMAIL;
  auth.user.password = USER_PASSWORD;
  config.token_status_callback = tokenStatusCallback;

  // Start Firebase
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);

  // Initialize DHT sensor
  Serial.println("Initializing DHT sensor...");
  dht.begin();
  delay(2000); // DHT needs time after begin()
}

void loop() {
  delay(5000); // delay 5 detik antara pembacaan

  float humidity = dht.readHumidity();
  float temperature = dht.readTemperature();

  if (isnan(humidity) || isnan(temperature)) {
    Serial.println("Failed to read from DHT sensor!");
    Serial.println("Check wiring connections. Make sure DHT22 is connected to GPIO26 (or the pin you defined)");
    return;
  }

  // Get timestamp
  struct tm timeinfo;
  if (!getLocalTime(&timeinfo)) {
    Serial.println("Failed to obtain time");
    return;
  }

  char timeStringBuff[30];
  strftime(timeStringBuff, sizeof(timeStringBuff), "%Y-%m-%d %H:%M:%S", &timeinfo);
  String timeString = String(timeStringBuff);

  // Print to serial
  Serial.print("Temperature: ");
  Serial.print(temperature);
  Serial.print(" °C, Humidity: ");
  Serial.print(humidity);
  Serial.println(" %");

  // Push to Firebase
  if (Firebase.ready()) {
    FirebaseJson json;
    json.set("temperature", temperature);
    json.set("humidity", humidity);
    json.set("timestamp", timeString);
    json.set("timestampMillis", millis());

    String path = "/sensorData/" + String(millis());
    if (Firebase.RTDB.setJSON(&fbdo, path.c_str(), &json)) {
      Serial.println("Data sent to Firebase successfully.");
    } else {
      Serial.println("Failed to send data to Firebase.");
      Serial.println("Reason: " + fbdo.errorReason());
    }
  } else {
    Serial.println("Firebase not ready.");
  }
}