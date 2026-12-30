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

## Five-mode build, latest Windows x64 validation

The earlier benchmarks refer to earlier builds. The table below covers RoadWars.exe after physics, course, mode and sound changes. Windows 11, Iris Xe, Vulkan Mobile, 1280 × 720 windowed, vsync off. 1,200 rendered frames per run after 40 warmup frames, throttle held, screenshot included.

| Circuit | Quality | Mean FPS | Frame interval p99 |
|---|---|---:|---:|
| Dust Valley | Low | 105.38 | 14.643 ms |
| Dust Valley | Medium | 66.75 | 23.876 ms |
| Neon District | Medium | 88.65 | 20.029 ms |

All three exported runs exited 0. A headless exported two-lap Battle Race completed in 88.63 simulated seconds at 60 physics ticks per second. The throttle-only car finished fourth with 20 HP and earned 100 credits. All four cars crossed the final gate. No errors in those four logs.

Automated project checks passed on the final revision.

- tests/inputs.gd exercised pedals, simultaneous steering, brake, reverse, drag modes and pause.
- tests/handling.gd checked all six profiles, shift progression, surface braking, roll, pitch, drift, boost and reverse. A low-grip double braking bug was fixed.
- tests/smoke.gd checked menus, armour-scaled EMP damage, cooldown, shield, wreck, simulated win and reading credits back.
- tests/modes.gd used controlled positions and times to check ghost saving and playback, arena last survivor, Escape finish and timeout and career unlock. These were rule tests, not full human runs.
- tests/tracks.gd drove three AI opponents to gate 9 on all six circuits. The throttle-only test car completed five and wrecked on Frozen Edge.
- tests/loop.gd ran graphically and injected menu keys, cycled five cameras, paused, activated all seven abilities, forced a finish, then returned to the menu. tests/views.gd was used to inspect renders during development.

Run each project check with the project-local console executable and --headless --quit-after 300 -s tests/handling.gd -- smoke, replacing the test filename as appropriate. Omit --headless for loop.gd and views.gd. Inspect logs for assertion errors and PASS markers. The packaged benchmark accepts --disable-vsync -- bench medium track1 for Neon District, and track0 for Dust Valley.

These are short samples. No claim of a sustained minimum, hardware controller compatibility, subjective audio quality, finished visual quality or complete balance testing.

## Mobile browser build
The Web export uses Godot 4.5.1 Compatibility with WebGL 2 and the official single-threaded template. Tested the packaged mobile page on localhost with an emulated 844 × 390 touch viewport in Chrome. Opened Battle Race and the garage, started a race, cycled steering, drove using Auto Gas, and paused. The mobile shell renders at 960 × 540 on coarse-pointer devices. The gameplay, engine and page downloads total about 33 MB before HTTP overhead.

Synthetic DeviceOrientation events were sent to the local build. After establishing a neutral reading, an injected left lean changed the steering value from 0 to approximately -0.96 and moved the car to the left rail. A separate run without orientation data showed the drag fallback. This test cannot establish the physical orientation or sensitivity on any particular phone. After switching web audio to stream playback, no repeat of the previous browser sample buffer error was observed. Audible mix quality, iOS motion prompts, low-memory devices and real mobile frame rates remain unverified.

Desktop regression checks inputs.gd, smoke.gd and modes.gd passed after mobile changes.
