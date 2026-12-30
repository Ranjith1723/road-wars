# ROAD WARS • Battle Racing
Windows x64 development build. Run builds/RoadWars.exe offline. Keep the accompanying licenses. Settings and progress live in %APPDATA%/Godot/app_userdata/ROAD WARS Battle Racing/driver.cfg for the standalone game.

Use arrows and Enter or click a menu row. Select Battle Race, choose the setup in the garage, drag to rotate, then Continue and Start. Garage entries cycle with Enter or left/right. Six handling profiles share a coupe. Choose Customize for rims, wing and four upgrade lines at 200 credits per level. Engine levels cost 300 credits. Complete two laps to earn 100–400 credits. A wreck pays zero.

WASD or arrows drive. Hold Space to slide, Shift for boost. E triggers your selected power for 40 energy. EMP disrupts nearby cars, Shockwave hits harder at close range, Oil leaves a hazard. Shield blocks incoming hits. Repair, Turbo and Grip help recover or pass. C cycles views, R centers the car, Esc pauses. Settings → Controls remaps keys. Settings → Accessibility adjusts motion and shake. Gamepad uses triggers, left stick, A drift, RB boost, X power, Y camera and Start pause.

## Choosing an event

Choose Battle Race for a two-lap run against three rivals or Game Modes for other events. On the Circuit page select the course row and use left/right or Enter to change it. Change Rivals to switch difficulty. Press Start. A white countdown leads into racing.

- Time Attack saves your quickest two-lap run per course as a ghost. Abilities and AI cars are disabled. Nitro remains available.
- Survival Arena uses free steering. Ram opponents and use E. Stay inside the shrinking orange circle. Outside the ring you lose health. Last car standing wins.
- Escape starts three pursuit cars behind you. Complete one lap in 52 seconds with health remaining.
- Career begins with Apex. Win each event to advance to the next district. Vehicle choices expand with the championship. Vehicle upgrades are shared. Free play leaves every profile available.

Watch the warning above the road. Take the right lane when the split is closed. When open, the left lane is quicker with less grip. Watch for moving barriers, rain in Neon District, reduced grip on Frozen Edge, the Dust Valley sandstorm and the jump on Skyline Circuit.

## Development
Open project.godot in Godot 4.5.1. The approved editor is under .tools. The Windows preset expects .tools/templates/windows_release_x86_64.exe. Git excludes local tools, node dependencies, import cache and builds. From PowerShell use

```
$g=(Get-Item .tools/*console.exe).FullName
& $g --headless --import
& $g --headless -s tests/smoke.gd --quit-after 180 -- smoke
& $g --headless --fixed-fps 60 --quit-after 8000 -- test
& $g --disable-vsync -- bench medium
& $g --headless --export-release Windows builds/RoadWars.exe
```
The test and benchmark commands use a separate profile. The benchmark writes a screenshot. See TEST_REPORT.md and KNOWN_ISSUES.md.

## On-screen driving
During the race, click the selector underneath the lap counter or press F2 to cycle Arrows, Wheel, Tilt and Hidden. The selected layout is saved. Keyboard and gamepad input remain active.

Hold GAS to accelerate. BRAKE slows the car and then reverses. Tap AUTO GAS for one-handed mouse driving. Brake, change the layout or pause to disengage it. In Arrows, hold either arrow. In Wheel, drag left or right across the wheel and release to center it. On devices that supply accelerometer data to Godot, select Tilt while holding the device level to calibrate, then lean left or right. A desktop without accelerometer input displays NO SENSOR and accepts wheel dragging. No phone pairing is included.

