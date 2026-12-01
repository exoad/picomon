# 0001: The RC reader is also a USB gamepad, on the same device and the same USB ids

Status: Accepted
Date: 2026-12-01
Decided by: exoad (one composite device); daoxe (the core's Joystick library, the board's own USB ids)

## Context
The transmitter should drive a PC game (steering, throttle, brake) while the laptop relay keeps reading the rcread
lines over the same USB serial port. Windows files a USB serial port's COM number under the device's VID:PID, and the
relay is started with that number.

## Decision
rcread is one composite USB device: arduino-pico's CDC serial port, unchanged, then a HID gamepad from the core's own
Joystick library (six 16-bit axes: X steers, Z is the throttle, Rz the brake, each resting at the bottom of its range).
The mapping lives in rp2350.rcpad, through the same calibration and trigger curve as the console. The firmware forces
the board's own VID:PID (USB.setVIDPID) so the core does not flip a PID bit for the joystick, and the serial port keeps
interface 0 and its COM number.

## Alternatives considered
- A laptop bridge from the serial lines to a virtual gamepad: needs a driver (ViGEmBus or vJoy) and a process running
  beside the game.
- Adafruit TinyUSB (USE_TINYUSB) with its HID class: swaps the core's Serial for its own, needs a hand-built report
  descriptor and report, and the core's Joystick library refuses to build with it.
- One combined throttle and brake axis: a game then needs a half-axis binding; separate axes bind as a wheel's pedals.
- Letting the core flip the PID (0xF00F to 0xF00B): Windows would see a new device and give the port a new COM number.

## Consequences
The device needs no driver and the serial lines are byte for byte as before. A recalibrated transmitter needs new
constants in rcpad and a reflash. The board keeps its PID while its interfaces change; if Windows ever shows a stale
view of it, uninstalling the device in Device Manager clears that. The gamepad report is skipped, never waited on, when
the host has not taken the last one, so the serial lines keep their timing.
