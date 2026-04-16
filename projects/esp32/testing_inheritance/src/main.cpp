#include <Arduino.h>

constexpr unsigned long kBlinkOnMs = 200;
constexpr unsigned long kBlinkOffMs = 200;
constexpr unsigned long kPauseMs = 1500;
constexpr unsigned long kAnimalIntervalMs = 10000;
constexpr int kBlinkCount = 5;
constexpr size_t kMatrixLineLength = 32;

#ifdef LED_BUILTIN
constexpr uint8_t kLedPin = LED_BUILTIN;
#else
constexpr uint8_t kLedPin = 2;
#endif

unsigned long gLastAnimalMs = 0;

void printMatrixLine() {
  static const char kChars[] =
      "01ABCDEFGHIJKLMNOPQRSTUVWXYZ#$%&*+-=<>?/\\[]{}";

  for (size_t i = 0; i < kMatrixLineLength; ++i) {
    Serial.print(kChars[random(sizeof(kChars) - 1)]);
  }
  Serial.println();
}

void printAsciiAnimal() {
  const int animalIndex = random(3);

  Serial.println();
  if (animalIndex == 0) {
    Serial.println(" /\\_/\\\\");
    Serial.println("( o.o )");
    Serial.println(" > ^ <");
  } else if (animalIndex == 1) {
    Serial.println(" / \\__");
    Serial.println("(    @\\___");
    Serial.println(" /         O");
    Serial.println("/   (_____/");
    Serial.println("/_____/   U");
  } else {
    Serial.println("  /)  (\\\\");
    Serial.println(" (  . . )");
    Serial.println(" C(\\\"\\\")(\\\")");
  }
  Serial.println();
}

void setup() {
  pinMode(kLedPin, OUTPUT);
  digitalWrite(kLedPin, LOW);

  Serial.begin(9600);
  delay(250);
  randomSeed(micros());
  Serial.println("MATRIX LINK ONLINE");
  printMatrixLine();
  printMatrixLine();
  gLastAnimalMs = millis();
}

void loop() {
  if (millis() - gLastAnimalMs >= kAnimalIntervalMs) {
    printAsciiAnimal();
    gLastAnimalMs = millis();
  }

  printMatrixLine();

  for (int i = 0; i < kBlinkCount; ++i) {
    if (millis() - gLastAnimalMs >= kAnimalIntervalMs) {
      printAsciiAnimal();
      gLastAnimalMs = millis();
    }

    printMatrixLine();

    digitalWrite(kLedPin, HIGH);
    delay(kBlinkOnMs);
    digitalWrite(kLedPin, LOW);
    delay(kBlinkOffMs);
  }

  printMatrixLine();
  delay(kPauseMs);
}
