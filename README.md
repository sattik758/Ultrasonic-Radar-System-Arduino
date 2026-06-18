# Ultrasonic Radar System using Arduino

## Overview

This project implements a radar-like object detection system using:

- Arduino UNO
- HC-SR04 Ultrasonic Sensor
- Servo Motor
- I2C LCD Display
- Processing IDE

The ultrasonic sensor scans the environment by rotating through 180° using a servo motor. Distance and angle data are transmitted through serial communication and visualized in Processing as a radar interface.

## Features

- 180° scanning
- Real-time object detection
- LCD distance display
- LED and buzzer alerts
- Radar visualization
- Target locking system

## Components Used

- Arduino UNO
- HC-SR04
- SG90 Servo
- 16x2 I2C LCD
- LEDs
- Buzzer

## Software Used

- Arduino IDE
- Processing IDE

## Working Principle

The HC-SR04 measures distance using ultrasonic echo reflection. The servo motor rotates the sensor to scan the environment. Angle and distance data are sent to Processing, which generates a radar-style visualization.

## Author

Sattik Das
B.Tech CSE
KIIT University
