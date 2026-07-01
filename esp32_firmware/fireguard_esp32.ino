/*
 * ============================================================
 *  FireGuard ESP32 Firmware
 *  Compatible with the FireGuard Flutter app
 * ============================================================
 *  PHASE 1 (Current): DHT11/DHT22 — Temperature & Humidity
 *  PHASE 2 (Later)  : MQ-2 Smoke sensor + Flame sensor + Relay
 *
 *  API endpoints served by this firmware:
 *    GET /status    → JSON: { "temp": 28.4, "hum": 55.2, "smoke": 0, "flame": false }
 *    GET /dispense?state=1  → turns relay ON  (returns "OK")
 *    GET /dispense?state=0  → turns relay OFF (returns "OK")
 * ============================================================
 *
 *  Required Libraries (install via Arduino IDE → Sketch → Include Library → Manage Libraries):
 *    1. DHT sensor library  by Adafruit  (search "DHT sensor library")
 *    2. Adafruit Unified Sensor           (search "Adafruit Unified Sensor")
 *    3. ArduinoJson                       (search "ArduinoJson" by Benoit Blanchon, v6 or v7)
 *
 *  Wiring — PHASE 1:
 *    DHT11/DHT22  DATA pin  →  ESP32 GPIO 4
 *    DHT11/DHT22  VCC       →  3.3V or 5V
 *    DHT11/DHT22  GND       →  GND
 *    (Add a 10kΩ pull-up resistor between DATA and VCC)
 *
 *  Wiring — PHASE 2 (future):
 *    MQ-2  AOUT  →  ESP32 GPIO 34  (analog read)
 *    MQ-2  VCC   →  5V,  GND → GND
 *    Flame sensor  DO   →  ESP32 GPIO 35  (digital, LOW = flame detected)
 *    Relay  IN   →  ESP32 GPIO 26  (LOW = relay ON)
 *    Relay  VCC  →  5V,  GND → GND
 * ============================================================
 */

#include <WiFi.h>
#include <WebServer.h>
#include <DHT.h>
#include <ArduinoJson.h>

// ─────────────────────────────────────────────
//  Wi-Fi credentials  ← CHANGE THESE
// ─────────────────────────────────────────────
const char* WIFI_SSID     = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

// ─────────────────────────────────────────────
//  Pin definitions
// ─────────────────────────────────────────────
#define DHT_PIN      4       // GPIO connected to DHT data line
#define DHT_TYPE     DHT11   // Change to DHT22 if you have a DHT22

// ── PHASE 2: uncomment these when you add the sensors ──
// #define SMOKE_PIN    34   // Analog pin for MQ-2
// #define FLAME_PIN    35   // Digital pin for flame sensor (LOW = flame)
// #define RELAY_PIN    26   // Digital pin for relay (LOW = ON)

// ─────────────────────────────────────────────
//  Objects
// ─────────────────────────────────────────────
DHT        dht(DHT_PIN, DHT_TYPE);
WebServer  server(80);

// ─────────────────────────────────────────────
//  Globals
// ─────────────────────────────────────────────
float lastTemp  = 0.0;
float lastHum   = 0.0;
int   lastSmoke = 0;
bool  lastFlame = false;

unsigned long lastSensorRead = 0;
const unsigned long SENSOR_INTERVAL = 2000; // Read DHT every 2 seconds

// ─────────────────────────────────────────────
//  Read all sensors and store in globals
// ─────────────────────────────────────────────
void readSensors() {
  // --- DHT (Temperature & Humidity) ---
  float h = dht.readHumidity();
  float t = dht.readTemperature();  // Celsius

  if (!isnan(h) && !isnan(t)) {
    lastTemp = t;
    lastHum  = h;
  } else {
    Serial.println("[WARN] DHT read failed, using last known values");
  }

  // ── PHASE 2: uncomment to read smoke & flame ──
  // lastSmoke = analogRead(SMOKE_PIN);           // 0-4095 on ESP32 12-bit ADC
  // lastFlame = (digitalRead(FLAME_PIN) == LOW); // LOW means flame detected
}

// ─────────────────────────────────────────────
//  HTTP handler: GET /status
//  Returns JSON matching what the Flutter app expects
// ─────────────────────────────────────────────
void handleStatus() {
  // CORS header so the Flutter app can fetch from any origin
  server.sendHeader("Access-Control-Allow-Origin", "*");

  StaticJsonDocument<128> doc;
  doc["temp"]  = round(lastTemp * 10.0) / 10.0;  // 1 decimal place
  doc["hum"]   = round(lastHum  * 10.0) / 10.0;
  doc["smoke"] = lastSmoke;
  doc["flame"] = lastFlame;

  String json;
  serializeJson(doc, json);
  server.send(200, "application/json", json);

  Serial.printf("[/status] temp=%.1f hum=%.1f smoke=%d flame=%d\n",
                lastTemp, lastHum, lastSmoke, (int)lastFlame);
}

// ─────────────────────────────────────────────
//  HTTP handler: GET /dispense?state=1  or  ?state=0
//  Controls the relay (water dispenser)
// ─────────────────────────────────────────────
void handleDispense() {
  server.sendHeader("Access-Control-Allow-Origin", "*");

  String stateStr = server.arg("state");
  bool   turnOn   = (stateStr == "1");

  // ── PHASE 2: uncomment to actually drive the relay ──
  // digitalWrite(RELAY_PIN, turnOn ? LOW : HIGH); // Relay is active-LOW

  Serial.printf("[/dispense] Relay %s (PHASE 2 relay not wired yet)\n",
                turnOn ? "ON" : "OFF");

  server.send(200, "text/plain", "OK");
}

// ─────────────────────────────────────────────
//  HTTP handler: catch-all 404
// ─────────────────────────────────────────────
void handleNotFound() {
  server.send(404, "text/plain", "Not found");
}

// ─────────────────────────────────────────────
//  setup()
// ─────────────────────────────────────────────
void setup() {
  Serial.begin(115200);
  delay(500);
  Serial.println("\n========== FireGuard ESP32 ==========");

  // ── PHASE 2: uncomment to configure relay pin ──
  // pinMode(RELAY_PIN, OUTPUT);
  // digitalWrite(RELAY_PIN, HIGH); // Make sure relay starts OFF

  // ── PHASE 2: uncomment to configure flame sensor pin ──
  // pinMode(FLAME_PIN, INPUT);

  // Start DHT sensor
  dht.begin();
  Serial.println("[OK] DHT sensor initialized");

  // Connect to Wi-Fi
  Serial.printf("[WIFI] Connecting to %s", WIFI_SSID);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  int tries = 0;
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
    tries++;
    if (tries > 30) {
      Serial.println("\n[ERR] Could not connect to Wi-Fi! Check SSID/Password.");
      break;
    }
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println();
    Serial.print("[WIFI] Connected! IP address: ");
    Serial.println(WiFi.localIP());
    Serial.println("[HINT] Enter this IP in the FireGuard app settings.");
  }

  // Register HTTP routes
  server.on("/status",   HTTP_GET, handleStatus);
  server.on("/dispense", HTTP_GET, handleDispense);
  server.onNotFound(handleNotFound);
  server.begin();
  Serial.println("[OK] HTTP server started on port 80");
  Serial.println("=====================================\n");
}

// ─────────────────────────────────────────────
//  loop()
// ─────────────────────────────────────────────
void loop() {
  // Handle incoming HTTP requests
  server.handleClient();

  // Read sensors at a fixed interval (non-blocking)
  unsigned long now = millis();
  if (now - lastSensorRead >= SENSOR_INTERVAL) {
    lastSensorRead = now;
    readSensors();
  }
}
