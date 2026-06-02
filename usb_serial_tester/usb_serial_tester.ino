// USB Serial Tester firmware for validating Web Serial device naming on Windows.
// Target used here: Adafruit Feather nRF52840 Sense (TinyUSB CDC on COM4).
//
// The actual USB product/manufacturer descriptors are supplied at build time
// for the Adafruit nRF52 core, because TinyUSB starts before setup(). See
// README.md for the exact arduino-cli compile/upload commands.

#include <Arduino.h>
#include <Adafruit_TinyUSB.h>

#ifndef DINO_FIRMWARE_NAME
#define DINO_FIRMWARE_NAME "dino USB"
#endif

void setup() {
  pinMode(LED_BUILTIN, OUTPUT);

  Serial.begin(115200);
  const uint32_t start = millis();
  while (!Serial && millis() - start < 5000) {
    delay(10);
  }

  Serial.println();
  Serial.println("================================");
  Serial.println(DINO_FIRMWARE_NAME);
  Serial.println("USB serial tester is running");
  Serial.println("Expected Windows port friendly name: USB Serial Device (COMx)");
  Serial.println("Expected USB product string: dino USB");
  Serial.println("================================");
}

void loop() {
  static uint32_t counter = 0;
  digitalWrite(LED_BUILTIN, counter & 1);

  Serial.print(DINO_FIRMWARE_NAME);
  Serial.print(" heartbeat ");
  Serial.println(counter++);

  delay(1000);
}
