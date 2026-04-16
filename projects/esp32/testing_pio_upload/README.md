# ESP32 PlatformIO Project

This is the default ESP32 project blueprint used by Switchboard.

It is intentionally a plain PlatformIO-oriented firmware starter.

Included by default:
- `platformio.ini`
- `src/main.cpp`
- `include/`
- `lib/`
- this project README

This blueprint does not include the orchestrator by default.

If multi-AI review is useful later, it should be added deliberately for a specific project instead of being part of the standard ESP32 day-to-day workflow.

## Default Assumptions

- framework: Arduino
- default environment: `esp32dev`
- default monitor speed: `115200`

Switchboard can layer project settings such as board, port, baud, and later environment selection on top of this starter.
