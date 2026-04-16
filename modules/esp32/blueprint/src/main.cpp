#include <Arduino.h>

// Minimal Switchboard ESP32 starter sketch.
void setup() {
  Serial.begin(115200);
  delay(250);
  Serial.println("Switchboard ESP32 project started.");
}

void loop() {
  delay(1000);
}
