# Windows validation
Godot 4.5.1, Intel Iris Xe driver 32.0.101.7076. Vsync off, scripted acceleration, windowed 1280 × 720. Timing uses elapsed wall time over 1,200 frames after 40 warmup frames, including a screenshot. Frame times are CPU-observed intervals, not isolated GPU timings.

| Scene | Average FPS | 99th percentile ms |
|---|---:|---:|
| Earlier simplified scene Compatibility Low | 127.0 | 20.08 |
| Earlier simplified scene Mobile Low | 272.4 | 7.62 |
| Revised scene Mobile Medium editor runtime | 74.0 | 16.32 |
| Revised scene Mobile Low exported EXE | 127.1 | 10.36 |

Short samples only. No sustained minimum guaranteed. 900p, 1080p, High and battery performance untested.
* Final export launched graphically and exited 0. Headless exported race completed in 77.30 simulated seconds, fourth place, 58 HP, 100 credits. All four cars reached gate count 9 including the first start crossing. No errors in either final export log.
* tests/smoke.gd passed programmatic menu transitions, EMP damage, cooldown rejection, shield, forced wreck, forced first place, rewards and config readback. Separate test profile. Early audio shutdown leaks addressed by stopping playback before exit and disabling audio playback in headless tests.
* Inspected actual menu and race captures. No human input playthrough, subjective audio check, comprehensive ability balance test or corrupted save suite yet. See KNOWN_ISSUES.md.

## Updated driving view and control layouts
The previous table covers the prior build. With pine stands, shrubs, reflections, new road material and pedal controls enabled, 1,200 frames on Iris Xe measured 61.85 FPS average and 20.465 ms p99 at 720p Medium in the Windows export. Low measured 99.94 FPS and 16.295 ms p99 in the project runtime with --disable-vsync -- bench low. Two exported Low runs exited without printing timings. This remains unverified for the packaged Low preset. The final Medium run exited cleanly without the shutdown warning seen with a forced frame limit during development.

tests/inputs.gd passed simulated simultaneous gas and steering, left/right, braking through reverse, wheel, tilt drag fallback, mouse, Auto Gas disengagement and pause clearing. tests/smoke.gd passed. Exported simulation finished two laps in 77.30 simulated seconds, fourth place and 100 credits. Inspected race screenshots for arrow and wheel layouts. Physical tilt and touchscreen hardware remain unverified.
