# MiniRobots

Firmware and PCB design for small four-motor robots with UWB localization and
lidar mapping. Each robot is one ESP32 board that drives four brushed DC
motors, carries an IMU and magnetometer, and ranges against UWB anchors with a
Decawave DWM1000 module.

| Board | Top | Bottom |
| --- | :---: | :---: |
| [Rev0](Motor%20Driver%20PCB/MotorDriver) | ![Rev0 top](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriver/top.png) | ![Rev0 bottom](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriver/bottom.png) |
| [Rev2](Motor%20Driver%20PCB/MotorDriverRev2) | ![Rev2 top](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev2/top.png) | ![Rev2 bottom](https://raw.githubusercontent.com/Kmshanley/MiniRobots/renders/MotorDriverRev2/bottom.png) |

The renders are made by CI from the latest `main` (see [CI](#ci)).

## Boards

Both revisions are KiCad 5 projects (`MotorDriver.pro`) with the same core
parts:

| Part | Function |
| --- | --- |
| ESP32-WROVER-I | MCU, Wi-Fi/BLE, external antenna (U.FL) |
| DWM1000 | UWB ranging for localization |
| 4x DRV8837 | H-bridge per motor, M1-M4 |
| MPU-6050 | 6-axis IMU |
| HMC5883L | 3-axis magnetometer |

| | Rev0 | Rev2 |
| --- | --- | --- |
| Outline | 29.5 x 62.5 mm, rectangular | 26.5 x 57.4 mm, with side tabs |
| Layers | 2, fab output has no solder mask | 4 |
| Power | Two MIC5216 3.3 V LDOs | ISL9110 buck-boost |
| Connectors | I2C, IO, RX/TX, battery; front, left and right sensor headers | I2C, IO, UART; RST and BOOT |
| Fab outputs | `DriverRev0-FAB/`, `DriverRev0-FAB.zip`, `DriverRev0-FAB-Fix.zip` | `Fab1/` |

## Layout

| Path | Contents |
| --- | --- |
| `Motor Driver PCB/MotorDriver/` | Rev0 board, with fab Gerbers |
| `Motor Driver PCB/MotorDriverRev2/` | Rev2 board, with fab Gerbers |
| `Motor Driver PCB/Parts/` | Footprints, symbols and datasheets for parts not in the KiCad library |
| `Firmware/Testing/BasicMoves/` | PlatformIO (Arduino, `esp32dev`) motor test: drives M1-M4 forward and back every 2 s |
| `ci/`, `.github/workflows/`, `flake.nix` | Board render CI |

## Firmware

`BasicMoves` is a PlatformIO project. Its `TankDrive lib` wraps the DRV8837
(PWM on the ESP32 LEDC channels) and `arduino-dw1000` is the DW1000 driver.
Build and flash with:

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

To render locally with Nix (optionally naming board directories):

```sh
nix develop -c ci/render.sh
nix develop -c ci/render.sh "Motor Driver PCB/MotorDriverRev2"
```

Images land in `out/<board>/{top,bottom}.png`.
