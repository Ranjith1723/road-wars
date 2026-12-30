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
