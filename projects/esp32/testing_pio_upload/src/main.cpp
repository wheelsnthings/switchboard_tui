#include <Arduino.h>

#ifndef LED_BUILTIN
#define LED_BUILTIN 2
#endif

namespace {
constexpr uint8_t kLedPin = LED_BUILTIN;
constexpr unsigned long kBlinkOnMs = 200;
constexpr unsigned long kBlinkOffMs = 200;
constexpr unsigned long kPatternPauseMs = 1000;

void blinkCount(uint8_t count) {
  for (uint8_t i = 0; i < count; ++i) {
    Serial.println(i + 1);
    digitalWrite(kLedPin, HIGH);
    delay(kBlinkOnMs);
    digitalWrite(kLedPin, LOW);
    delay(kBlinkOffMs);
  }
}
}  // namespace

void setup() {
  Serial.begin(115200);
  delay(250);
  pinMode(kLedPin, OUTPUT);
  digitalWrite(kLedPin, LOW);
  Serial.println("Starting 3-blink, pause, 2-blink LED pattern.");
}

void loop() {
  blinkCount(5);
  Serial.println("pause");
  delay(kPatternPauseMs);
  blinkCount(1);
  Serial.println("pause");
  delay(kPatternPauseMs);
}
