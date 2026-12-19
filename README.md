# Waveshare ESP32-P4-Nano OV5647 Camera for ESPHome

[![ESPHome](https://github.com/romkey/waveshare-p4-camera/actions/workflows/esphome.yml/badge.svg)](https://github.com/romkey/waveshare-p4-camera/actions/workflows/esphome.yml)
[![Lint](https://github.com/romkey/waveshare-p4-camera/actions/workflows/lint.yml/badge.svg)](https://github.com/romkey/waveshare-p4-camera/actions/workflows/lint.yml)
[![Case](https://github.com/romkey/waveshare-p4-camera/actions/workflows/case.yml/badge.svg)](https://github.com/romkey/waveshare-p4-camera/actions/workflows/case.yml)
[![ESPHome version](https://img.shields.io/badge/ESPHome-2026.12.0%2B-000000?logo=esphome)](https://esphome.io)
[![Home Assistant](https://img.shields.io/badge/Home%20Assistant-compatible-41BDF5?logo=homeassistant&logoColor=white)](https://www.home-assistant.io)
[![Chip](https://img.shields.io/badge/chip-ESP32--P4-4B5563?logo=espressif&logoColor=white)](https://www.espressif.com/en/products/socs/esp32-p4)
[![OpenSCAD](https://img.shields.io/badge/OpenSCAD-case-F9D72C?logo=openscad&logoColor=black)](case/p4-camera-case.scad)
[![Printable: STL and 3MF](https://img.shields.io/badge/printable-STL%20%7C%203MF-blue)](case/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

An [ESPHome](https://esphome.io) firmware that turns a
[Waveshare ESP32-P4-Nano](https://www.waveshare.com/wiki/ESP32-P4-Nano-StartPage) and an OV5647 MIPI-CSI camera
module into a Home Assistant camera, with the ESPHome
[web server v3](https://esphome.io/components/web_server/) UI and MJPEG stream and snapshot endpoints.

It uses ESPHome's native `mipi_csi` component, which first ships in **ESPHome 2026.12.0**. Until 2026.12.0 is
released, use the beta (the CI and Docker Compose file pin `2026.12.0b3`).

> **AI disclaimer:** The code and documentation in this repository were written by an AI (Claude), with a human
> directing and reviewing the work.

## Hardware

| Part                    | Notes                                                            |
| ----------------------- | ---------------------------------------------------------------- |
| Waveshare ESP32-P4-Nano | ESP32-P4, 32 MB PSRAM, 32 MB flash, ESP32-C6 for Wi-Fi over SDIO |
| OV5647 camera module    | Raspberry Pi–style OV5647 module with its own oscillator         |
| Camera cable or adapter | Depends on the camera; see the note below                        |

> [!IMPORTANT]
> **Check the camera's connector before you buy.** The ESP32-P4-Nano's camera socket is the full-size Raspberry Pi
> camera connector: **15-pin, 1 mm pitch**. Waveshare's own kit pairs the Nano with a standard Pi camera and a
> 15-pin cable.
>
> - **Cameras with a 15-pin, 1 mm cable** (the Raspberry Pi 1–4 style) plug straight in.
> - **Cameras made for the Raspberry Pi 5 or Pi Zero** have the smaller **22-pin, 0.5 mm** connector and will not
>   fit. If the camera has a socket on its board, swap in a 15-pin cable. If its ribbon is permanently attached and
>   ends in a 22-pin plug, you need a **22-pin to 15-pin FPC adapter board** (sold for using Pi 5 or Pi Zero cameras
>   on older Pis). The camera's ribbon goes into the adapter's 22-pin socket, and a short 15-pin, 1 mm cable runs
>   from the adapter to the Nano.
> - Keep the total cable run short (15–30 cm) for MIPI signal quality.
> - Orientation matters at every connector. The exposed contacts face the socket's contacts, and each locking tab
>   must be pushed fully closed.

Pins used by the board file:

| Function              | GPIO                                                 |
| --------------------- | ---------------------------------------------------- |
| Camera SCCB (I2C) SDA | GPIO7                                                |
| Camera SCCB (I2C) SCL | GPIO8                                                |
| ESP32-C6 SDIO         | CLK 18, CMD 19, D0 14, D1 15, D2 16, D3 17, reset 54 |

## 3D-printed case

[![The case on its leg](case/images/assembly_leg.png)](case/README.md)

[`case/`](case/README.md) has a snap-together case for the Nano and Seeed Studio's OV5647-67 FOV camera module, made for
watching a 3D printer. It mounts with snap-in magnets, on a tall leg with a fixed or tilting head, on 2020 extrusion, or
on GoPro-style mounts. The OpenSCAD source, STL and 3MF files are included. It has not been test-printed yet, so print
the small fit test first.

## Repository layout

```text
packages/                 Reusable packages, loadable straight from GitHub
  base.yaml               Core: API, OTA, logger, restart buttons, diagnostics
  web-server.yaml         web_server v3 with sorting groups and digest auth
  wifi.yaml               Wi-Fi, fallback AP, Wi-Fi diagnostics
  camera-ov5647.yaml      mipi_csi OV5647 camera, MJPEG servers, camera sensors
examples/
  esp32-p4-nano-ov5647.yaml        Board file that pulls packages from GitHub
  esp32-p4-nano-ov5647-local.yaml  Board file that includes ../packages (this checkout)
  secrets.yaml.example             Template for secrets.yaml
case/                     3D-printed case
  p4-camera-case.scad     OpenSCAD source for every part
  stl/, 3mf/              Printable files, built from the source
  check.py                Fit, mesh and up-to-date checks
docker-compose.yml        ESPHome dashboard for building/flashing the examples
```

The ESP32-P4-Nano–specific parts (chip variant, flash, PSRAM, the ESP32-C6 Wi-Fi co-processor and the camera I2C
pins) live in the example files. Everything else is in `packages/`, so another P4 board only needs a new board file.

## Quick start

### Option 1: use the packages from GitHub (any ESPHome install)

1. Copy [`examples/esp32-p4-nano-ov5647.yaml`](examples/esp32-p4-nano-ov5647.yaml) into your ESPHome config folder
   (for example the Home Assistant ESPHome add-on's `/config/esphome`).
2. Add the keys from [`examples/secrets.yaml.example`](examples/secrets.yaml.example) to your `secrets.yaml`. Make
   your own API key with `openssl rand -base64 32`.
3. Change `name`/`friendly_name`, then install it. For the first flash, connect the Nano's USB-C port.

For reproducible builds, change `ref: main` to a release tag.

### Option 2: build from this repository

```bash
git clone https://github.com/romkey/waveshare-p4-camera.git
```

```bash
cd waveshare-p4-camera && cp examples/secrets.yaml.example examples/secrets.yaml
```

Edit `examples/secrets.yaml`, then either use the ESPHome CLI:

```bash
cd examples && esphome run esp32-p4-nano-ov5647-local.yaml
```

or the dashboard in Docker:

```bash
docker compose up -d
```

and open <http://localhost:6052>. Compose mounts `examples/` as the dashboard's config folder and `packages/` at
`/packages`, so the local example's `../packages/...` includes work. Set `ESPHOME_VERSION` to choose another image
tag. Docker Desktop on macOS cannot reach USB serial ports, so do the first flash with
[ESPHome Web](https://web.esphome.io) or the CLI, and use OTA after that.

## Home Assistant

Once flashed, the device is discovered by the ESPHome integration. It provides:

| Entity                                                                         | Type          | What it does                                         |
| ------------------------------------------------------------------------------ | ------------- | ---------------------------------------------------- |
| Camera                                                                         | camera        | Live view and snapshots in Home Assistant            |
| Camera Streaming                                                               | binary sensor | On while someone is streaming                        |
| Camera Frame Rate                                                              | sensor        | Measured frames per second (10 s window)             |
| Camera Frame Size                                                              | sensor        | Size of the last JPEG frame (diagnostic)             |
| Camera Frames Captured                                                         | sensor        | Frames encoded since boot (diagnostic)               |
| Camera Settings                                                                | text sensor   | The compiled-in resolution/format/quality/frame rate |
| Restart, Restart (Safe Mode)                                                   | button        | Device control                                       |
| Uptime, Chip Temperature, Wi-Fi Signal, IP Address, SSID, MAC, ESPHome Version | sensors       | Diagnostics                                          |

The camera is also served over plain HTTP, which works with Frigate, go2rtc, VLC, browsers, or Home Assistant's
*MJPEG IP Camera* integration:

- MJPEG stream: `http://p4-camera.local:8080/`
- JPEG snapshot: `http://p4-camera.local:8081/`

The web server UI is at `http://p4-camera.local/` (user `admin`, password `web_server_password`).

### Camera settings

ESPHome's `mipi_csi` component sets the camera up at compile time and does not yet have runtime setters for exposure,
quality or flips. So they cannot be Home Assistant number/switch entities yet. Set them as substitutions in your
device file and reflash:

| Substitution                | Default    | Options                                                   |
| --------------------------- | ---------- | --------------------------------------------------------- |
| `camera_resolution`         | `1280x960` | `800x640`, `800x800`, `800x1280`, `1280x960`, `1920x1080` |
| `camera_pixel_format`       | `RGB565`   | `RGB565`, `RGB888`, `YUV422`, `GRAYSCALE`                 |
| `camera_jpeg_quality`       | `"40"`     | `10` (small) to `100` (best)                              |
| `camera_framerate`          | `10 fps`   | 1 to 60 fps, whole numbers, limited by the sensor mode    |
| `camera_idle_framerate`     | `0.1 fps`  | 0 to 1 fps when nobody is streaming                       |
| `camera_frame_buffer_count` | `"2"`      | 1 to 3                                                    |
| `camera_stream_port`        | `"8080"`   | MJPEG stream port                                         |
| `camera_snapshot_port`      | `"8081"`   | Snapshot port                                             |
| `camera_name`               | `Camera`   | Entity name prefix                                        |

The OV5647 driver has no 1280x720 mode; ESPHome refuses resolutions the sensor cannot capture. Auto exposure and
white balance come from the ESP32-P4 ISP.

#### Choosing a resolution

Use `1280x960` for the wider view: it covers the sensor's full field of view by combining pixels (binning).
`1920x1080` is a crop from the centre of the sensor, so it shows a narrower scene in more detail.

Frames travel over the ESP32-C6 Wi-Fi link, so larger frames mean fewer of them. Measured on one ESP32-P4-Nano
with `camera_framerate: 10 fps` and `YUV422`, over 15-second samples (your Wi-Fi and scene will change these):

| Resolution  | JPEG quality | Snapshot size | Streamed rate |
| ----------- | ------------ | ------------- | ------------- |
| `1280x960`  | 60           | about 170 kB  | 5 to 6 fps    |
| `1920x1080` | 60           | about 410 kB  | 2.6 fps       |
| `1920x1080` | 85           | about 865 kB  | 1.8 fps       |

The local example uses these settings:

```yaml
substitutions:
  camera_resolution: 1280x960
  camera_pixel_format: YUV422
  camera_jpeg_quality: "60"
```

#### Flipping the image

There are no flip substitutions. On the OV5647, setting `horizontal_flip` or `vertical_flip` in `mipi_csi`, even to
`false`, can shift the sensor's Bayer pattern and wreck the colours (green skin, purple highlights, speckled noise).
Left unset, the image is the right way round: text in view reads normally.

## CI and linting

| Workflow                                       | What it checks                                                                                                                                                            |
| ---------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`lint.yml`](.github/workflows/lint.yml)       | `yamllint --strict` on all YAML; `markdownlint-cli2` on Markdown                                                                                                          |
| [`esphome.yml`](.github/workflows/esphome.yml) | `esphome config` on both examples with the pinned and latest ESPHome; `esphome compile` of the local example, with the firmware uploaded as an artifact; also runs weekly |
| [`case.yml`](.github/workflows/case.yml)       | Case parts fit and snap, and the STL/3MF files match the source                                                                                                           |

The GitHub example is validated against the commit under test, not `main`: CI rewrites its `url`/`ref` first.
[Dependabot](.github/dependabot.yml) keeps the GitHub Actions and the Compose image up to date.

Run the same checks locally:

```bash
pip install yamllint esphome==2026.12.0b3
```

```bash
yamllint --strict .
```

```bash
cd examples && cp -n secrets.yaml.example secrets.yaml; esphome config esp32-p4-nano-ov5647-local.yaml
```

Or install the [pre-commit](https://pre-commit.com) hooks (yamllint, markdownlint, whitespace fixes):

```bash
pre-commit install
```

## Troubleshooting

- **`engineering_sample`** — most ESP32-P4-Nano boards have pre-v3 silicon, so the board file sets
  `engineering_sample: true`. If the boot log shows chip revision v3.0 or later, set it to `false`.
- **Flash size** — the module has 32 MB of flash, but ESPHome needs experimental IDF features for OTA above 16 MB,
  so the board file declares 16 MB.
- **Camera cable doesn't fit** — the Nano takes a 15-pin, 1 mm cable. Cameras made for the Pi 5 or Pi Zero have a
  22-pin, 0.5 mm connector and need a 22-pin to 15-pin adapter; see [Hardware](#hardware).
- **No camera detected** — check that every cable and adapter is the right way round (contacts facing contacts,
  latches closed) and that the module is an OV5647. Set `log_level: DEBUG` in substitutions for more detail.
- **Low frame rate on Wi-Fi** — lower `camera_resolution` or `camera_jpeg_quality`. The C6 SDIO link limits the
  throughput.

## License

[MIT](LICENSE)
