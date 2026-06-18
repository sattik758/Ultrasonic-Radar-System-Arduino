#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <Servo.h>

#define TRIG_PIN 9
#define ECHO_PIN 10
#define GREEN_LED 2
#define RED_LED 3
#define BUZZER 4
#define SERVO_PIN 6

LiquidCrystal_I2C lcd(0x20, 16, 2);
Servo myServo;

int angle = 0;
int direction = 1;

bool objectDetected = false;
int lockAngle = 0;

long readDistance() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  long duration = pulseIn(ECHO_PIN, HIGH);
  return duration * 0.034 / 2;
}

void setup() {
  Serial.begin(9600);

  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  pinMode(GREEN_LED, OUTPUT);
  pinMode(RED_LED, OUTPUT);
  pinMode(BUZZER, OUTPUT);

  myServo.attach(SERVO_PIN);

  lcd.init();
  lcd.backlight();
}

void loop() {

  long distance = readDistance();

  // 🔍 Object detection
  if (distance > 0 && distance <= 20) {
    objectDetected = true;
    lockAngle = angle;
  } else {
    objectDetected = false;
  }

  // 🔁 Servo behavior
  if (objectDetected) {
    // oscillate around detected angle
    if (angle < lockAngle - 10) direction = 1;
    if (angle > lockAngle + 10) direction = -1;

    angle += direction;  
    delay(40);  // slow movement
  } else {
    // normal scanning
    angle += direction;

    if (angle >= 180 || angle <= 0) {
      direction = -direction;
    }

    delay(15);
  }

  myServo.write(angle);

  // 📡 Send data
  Serial.print(angle);
  Serial.print(",");
  Serial.println(distance);

  // 🔴 LED + Buzzer
  if (objectDetected) {
    digitalWrite(GREEN_LED, LOW);
    digitalWrite(RED_LED, HIGH);
    digitalWrite(BUZZER, HIGH);
  } else {
    digitalWrite(GREEN_LED, HIGH);
    digitalWrite(RED_LED, LOW);
    digitalWrite(BUZZER, LOW);
  }

  // LCD
  lcd.setCursor(0, 0);
  if (objectDetected) {
    lcd.print("Object Detected ");
  } else {
    lcd.print("Scanning...     ");
  }

  lcd.setCursor(0, 1);
  lcd.print("Dist:");
  lcd.print(distance);
  lcd.print("cm   ");
}