# ROAD WARS • Battle Racing

[**Play Road Wars in your browser**](https://ranjith1723.github.io/road-wars/)

A 3D arcade battle racer built with Godot 4.5.1 and GDScript. Drive six circuits, race your ghost or enter a shrinking survival arena.

![Dust Valley gameplay](web/cover.jpg)

## Play on a phone
Open the link in an up-to-date browser with WebGL 2 and turn the phone sideways. The initial download is about 30 MB. Tap Enable Tilt and allow motion access if you want tilt steering. Then tap Play Now. Choose Steering on the main menu or tap the steering selector below the lap counter during a race. Select Tilt and press Center Tilt while holding the phone comfortably. Arrows and Wheel work without sensors. If the in-app browser blocks motion, open the link in Safari or Chrome.

Use Gas or Auto Gas and Brake. Hold Drift or N2O. Tap the bottom power bar to use an ability. The buttons at the top right reset the car, cycle the camera and pause. Progress is stored locally in the browser when storage is available.

## Browser build
Use Godot 4.5.1 with the matching standard Web export templates installed. From the project root run `python web/build.py /path/to/godot`. The Python script uses the standard library. It creates an isolated build in builds/mobile-src, scales texture imports, limits high-density scenery and exports a single-threaded WebGL build. The script packages the files in builds/mobile/dist for static HTTPS hosting. Serve that directory over HTTP locally for testing. The gh-pages branch contains the deployed files. See [asset notices](ASSET_LICENSES.md) for third-party credits. The source repository does not grant a separate redistribution license for the full project.

## Windows
After a Windows export, run builds/RoadWars.exe offline. Keep the accompanying licenses. Settings and progress live in %APPDATA%/Godot/app_userdata/ROAD WARS Battle Racing/driver.cfg for the standalone game.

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
Open project.godot in Godot 4.5.1. Local tools in .tools are excluded from Git. A fresh checkout needs Godot and matching templates. The Windows preset expects .tools/templates/windows_release_x86_64.exe or you can clear the custom template path to use installed templates. Git excludes local tools, node dependencies, import cache and builds. From PowerShell use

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


