# Motor Driver Rev3

| Top | Bottom |
| --- | --- |
| ![Top of the board](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev3/top.png) | ![Bottom of the board](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev3/bottom.png) |

Rendered by CI from `MotorDriverRev3.kicad_pcb`.

Four-layer board, 30.5 x 62.8 mm. The DWM1000 antenna overhangs the bottom edge.

## Changes from Rev2

- Qi wireless charging: BQ51050B receiver and Li-ion charger, with a coil header
  (J7), a battery thermistor header (J11) and a charge LED (D1).
- MAX17260 fuel gauge, with a 10 mΩ sense resistor (R5) in the battery line.
- BMP581 barometer in place of the BMP280.
- Two I2C sockets, for a display (J5) and a ToF sensor (J6), in place of one
  I2C header.
- Larger outline, with M3 and the battery pads moved to the wider right side.

## Connectors

Pin 1 is the square pad.

| Ref | Use | Pins, from 1 |
| --- | --- | --- |
| J5 | Display I2C | GND, SCL, SDA, 3V3 |
| J6 | ToF sensor I2C | GND, SCL, SDA, 3V3 |
| J7 | Qi receiver coil | Coil+, Coil- |
| J8 | Battery | GND, BAT+ |
| J9 | UART | GND, TX, RX, 3V3 (TX and RX named from the ESP32) |
| J10 | IO | IO34, IO35 |
| J11 | Battery NTC | GND, NTC |
| J1, J4, J3, J2 | Motors M1, M2, M3, M4 | |

Solder jumpers on the bottom pull a line to GND when bridged: RST (JP1) resets
the ESP32, BOOT (JP2) selects the serial bootloader at reset, and JP3 holds the
DWM1000 in reset.

## ESP32 pins

| GPIO | Function |
| --- | --- |
| 26, 27 | M1 |
| 32, 33 | M2 |
| 12, 25 | M3 |
| 15, 14 | M4 |
| 21, 22 | I2C SDA, SCL: all on-board sensors, fuel gauge, J5 and J6 |
| 18, 19, 23 | SPI SCLK, MISO, MOSI to the DWM1000 |
| 4, 5, 34 | DWM1000 CS, RST, IRQ |
| 36 | Battery voltage, through a 128k/470k divider |
| 35 | J10 and the charger's EN2 pin |

Neither pin on J10 is a spare input. IO34 is the DWM1000 interrupt line. IO35 is
wired to the charger's EN2 pin, so a signal there also drives EN2; GPIO35 is
input-only, so the ESP32 cannot drive EN2 itself.

## Files

| Path | Contents |
| --- | --- |
| `MotorDriverRev3.kicad_pro` | KiCad 8 project; the charger, fuel gauge and regulator are on the `power_supply` sheet |
| `MotorDriverRev3.pro`, `.sch` | KiCad 5 leftovers, without the charger or fuel gauge; use the KiCad 8 files |
| `Fab1/` | Gerbers and drill files, also zipped as `MotorDriverRev3Fab1.zip` |
| `Parts/` | Symbols, footprints and 3D models for parts not in the KiCad library |
| `stencilHelper.*` | 150 x 150 x 1 mm plate with a 31 x 63 mm board cutout, to hold the board for paste stencilling |
