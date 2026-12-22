# MiniRobots

Firmware, PCB and chassis design for small four-motor robots with UWB localization and
lidar mapping. Each robot is one ESP32 board that drives four brushed DC
motors, carries an IMU and magnetometer, and ranges against UWB anchors with a
Decawave DWM1000 module.

| Board | Top | Bottom |
| --- | :---: | :---: |
| [Rev0](Motor%20Driver%20PCB/MotorDriver) | ![Rev0 top](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriver/top.png) | ![Rev0 bottom](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriver/bottom.png) |
| [Rev2](Motor%20Driver%20PCB/MotorDriverRev2) | ![Rev2 top](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev2/top.png) | ![Rev2 bottom](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev2/bottom.png) |
| [Rev3](Motor%20Driver%20PCB/MotorDriverRev3) | ![Rev3 top](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev3/top.png) | ![Rev3 bottom](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev3/bottom.png) |

The renders are made by CI from the latest `main` (see [CI](#ci)).

## Boards

Rev3 is the latest. It adds wireless charging and a battery fuel gauge to Rev2;
its [README](Motor%20Driver%20PCB/MotorDriverRev3) has the pinout. All revisions
share the same core parts:

| Part | Function |
| --- | --- |
| ESP32-WROVER-I | MCU, Wi-Fi/BLE, external antenna (U.FL) |
| DWM1000 | UWB ranging for localization |
| 4x DRV8837 | H-bridge per motor, M1-M4 |
| MPU-6050 | 6-axis IMU |
| HMC5883L | 3-axis magnetometer |

| | Rev0 | Rev2 | Rev3 |
| --- | --- | --- | --- |
| Outline | 29.5 x 62.5 mm, rectangular | 26.5 x 57.4 mm, with side tabs | 30.5 x 62.8 mm, with side tabs |
| Layers | 2, fab output has no solder mask | 4 | 4 |
| Power | Two MIC5216 3.3 V LDOs | ISL9110 buck-boost | ISL9110 buck-boost |
| Charging | None | None | BQ51050B Qi receiver and Li-ion charger |
| Fuel gauge | None | None | MAX17260 |
| Barometer | None | BMP280 | BMP581 |
| Connectors | I2C, IO, RX/TX, battery; front, left and right sensor headers | I2C, IO, UART | Display and ToF sensor I2C, IO, UART, charging coil, battery NTC |
| KiCad files | KiCad 5 | KiCad 6, and the older KiCad 5 schematic | KiCad 8, and an outdated KiCad 5 schematic |
| Fab outputs | `DriverRev0-FAB/`, `DriverRev0-FAB.zip`, `DriverRev0-FAB-Fix.zip` | `Fab1/` | `Fab1/` |

## Layout

| Path | Contents |
| --- | --- |
| `Motor Driver PCB/MotorDriver/` | Rev0 board, with fab Gerbers |
| `Motor Driver PCB/MotorDriverRev2/` | Rev2 board, with fab Gerbers |
| `Motor Driver PCB/MotorDriverRev3/` | Rev3 board, with fab Gerbers and its own `Parts/` library |
| `Motor Driver PCB/Parts/` | Footprints, symbols and datasheets for parts not in the KiCad library |
| `Chassis/` | Printed chassis, wheels and track: SolidWorks and OpenSCAD sources, and STLs |
| `Firmware/Testing/BasicMoves/` | PlatformIO (Arduino, `esp32dev`) motor test: drives M1-M4 forward and back every 2 s |
| `Firmware/follower/` | PlatformIO (Arduino, `esp32dev`) sensor bring-up: prints compass heading and ToF distance every second |
| `ci/`, `.github/workflows/`, `flake.nix` | Board render CI |

## Firmware

Both projects use PlatformIO and carry `TankDrive lib`, which wraps the DRV8837
(PWM on the ESP32 LEDC channels), and the `arduino-dw1000` DW1000 driver.

- `Testing/BasicMoves` runs the four motors.
- `follower` starts the IMU, compass, VL53L0X ToF sensor and DW1000, and does not
  drive the motors yet. It stops at startup if no VL53L0X is connected. Its
  compass library is for the QMC5883L, not the HMC5883L in the board designs.

Build and flash with, for example:

```sh
cd Firmware/Testing/BasicMoves
pio run -t upload
```

## CI

[`ci/render.sh`](ci/render.sh) renders the top and bottom of every board with
`kicad-cli` in the Nix dev shell. GitHub Actions runs it on pull requests and
pushes to `main` that touch the boards, and uploads the images as a workflow
artifact. A push to `main` also replaces the `renders` branch with the new
images, which the READMEs show; generated files stay out of `main`'s history.

Some footprints point at 3D models that are not in the repo, so the script swaps
in similar models for the renders. The HMC5883L and Rev0's
MIC5216 regulators have no model and show as bare pads.

To render locally with Nix (optionally naming board directories):

```sh
nix develop -c ci/render.sh
nix develop -c ci/render.sh "Motor Driver PCB/MotorDriverRev3"
```

Images land in `out/<board>/{top,bottom}.png`.
