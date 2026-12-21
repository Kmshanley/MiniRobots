#include <Arduino.h>
#include <Wire.h>
#include <VL53L0X.h>
#include "I2Cdev.h"
#include "MPU6050.h"
#include <QMC5883LCompass.h>
#include <SPI.h>
#include <DW1000.h>

QMC5883LCompass compass;
VL53L0X distanceSensor;
MPU6050 accelgyro;

const uint8_t PIN_RST = 5; // reset pin
const uint8_t PIN_IRQ = 34; // irq pin
const uint8_t PIN_SS = 4; // spi select pin

void setup() {
  Serial.begin(115200);
  Wire.begin();

  accelgyro.initialize();
  compass.init();

  delay(5000);

  distanceSensor.setTimeout(500);
  if (!distanceSensor.init())
  {
    Serial.println("Failed to detect and initialize sensor!");
    while (1) {}
  }

  // Start continuous back-to-back mode (take readings as
  // fast as possible).  To use continuous timed mode
  // instead, provide a desired inter-measurement period in
  // ms (e.g. sensor.startContinuous(100)).
  distanceSensor.startContinuous();

  Serial.println(accelgyro.testConnection() ? "MPU6050 connection successful" : "MPU6050 connection failed");


  DW1000.begin(PIN_IRQ, PIN_RST);
  DW1000.select(PIN_SS);
  Serial.println(F("DW1000 initialized ..."));
  // general configuration
  DW1000.newConfiguration();
  DW1000.setDeviceAddress(5);
  DW1000.setNetworkId(10);
  DW1000.commitConfiguration();
  Serial.println(F("Committed configuration ..."));

  char msg[128];
  DW1000.getPrintableDeviceIdentifier(msg);
  Serial.print("Device ID: "); Serial.println(msg);
  DW1000.getPrintableExtendedUniqueIdentifier(msg);
  Serial.print("Unique ID: "); Serial.println(msg);
  DW1000.getPrintableNetworkIdAndShortAddress(msg);
  Serial.print("Network ID & Device Address: "); Serial.println(msg);
  DW1000.getPrintableDeviceMode(msg);
  Serial.print("Device mode: "); Serial.println(msg);
}

void loop() {

  int a;
  // Read compass values
  compass.read();

  // Return Azimuth reading
  a = compass.getAzimuth();
  
  Serial.print("A: ");
  Serial.print(a);
  Serial.println();

  Serial.print(distanceSensor.readRangeContinuousMillimeters());
  if (distanceSensor.timeoutOccurred()) { Serial.print(" TIMEOUT"); }
  Serial.println();

  delay(1000);
}
