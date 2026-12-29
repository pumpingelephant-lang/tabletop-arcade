# Tidepost · Last Ferry

One parcel. Four city blocks. A yellow van with room for exactly one box.

**[Watch the 66-second run](https://raw.githubusercontent.com/pumpingelephant-lang/tabletop-arcade/tidepost-courier/Last-Ferry.mp4)** · **[Installable arm64 test build](https://raw.githubusercontent.com/pumpingelephant-lang/tabletop-arcade/tidepost-courier/Tidepost.apk)** · **[Project](source/project.godot)** · **[Asset register](ASSETS.md)**

![The courier and van outside the post office](Courier.png)

[Download the source project only](https://raw.githubusercontent.com/pumpingelephant-lang/tabletop-arcade/tidepost-courier/Tidepost-source.zip) · [Verification log](checks.txt) · [File hashes](SHA256SUMS.txt)

This is an original, offline third-person courier game built with **Godot 4.7.2 stable**, official build **ed1daf0bf**, using GDScript and the Compatibility renderer. It opens straight onto a sidewalk in Cala Rosa. The delivery clock waits for you, so you can explore the port, climb into the van or try the camera first.

## Your first delivery

1. Approach the gold ring **A** in front of the post office on foot. The parcel is collected automatically. The 75-second clock starts.
2. Move beside the yellow van and tap **Drive**. The parcel goes onto the roof. Or leave the van where it is and run.
3. Follow the first avenue north. At the central junction turn right, cross to the seafront and turn left. Aim for the striped lighthouse. Enter the mint ring **B** beside the ferry sign just before the crosswalk. The van and the courier can both finish.
4. The result screen gives your time. Tap **Restart route** for another try. If the timer runs out, the same button resets the whole route, van and traffic. Restart is always available from pause.

| Action | Touch | Desktop |
|---|---|---|
| Walk or run | Left stick. Push past 77% to run. | WASD or arrows. Hold Shift to walk. |
| Orbit camera | Drag empty screen space | Drag left mouse button |
| Enter or leave | Drive near the van. Exit below 7 km/h. | E or Space |
| Steer | Drag left stick horizontally | A / D or left / right |
| Accelerate | Hold Gas | W or up |
| Brake or reverse | Hold Brake through a stop | S or down |
| Pause or resume | Pause button or Android back | P or Esc |
| Reset | Pause → Restart route | R |
| Sound and licences | Pause, use Sound or Credits | Click in pause. C opens credits. |

Steering, throttle and camera gestures have independent touch IDs. On foot the stick follows the camera, so rotate the view when you want to face another street. The map stays north-up. Its coral arrow shows camera heading on foot and vehicle heading at the wheel. The destination letter moves slightly away from the arrow at close range for legibility. If both doors and the rear are blocked, move the van a little before stepping out.

## Install and rebuild

The supplied **Tidepost.apk** is a release-template binary signed with a local development certificate for testing. Its package is `io.packlens.tidepost`, version 1.0. It targets API 36, minimum 24, landscape, **arm64-v8a**. APK size **26,653,095 bytes (25.42 MiB)**. On a compatible test device, open the APK with Android's package installer or use `adb install Tidepost.apk` on your own development device. No login, network or server is required. No signing material is distributed. For publishing, use your own release signing configuration.

For desktop play, open `source/project.godot` in the exact Godot version above and press F6 with port.tscn open, or F5. On a fresh command-line checkout, run the editor import once to build the script class cache and import the icon.

```sh
cd source
godot --headless --editor --quit
godot --path .
```

For Android, install the official [matching templates](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable), a supported JDK, Android SDK platform tools and build tools. See [Godot Android export setup](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html). Set the Java and Android SDK paths in Editor Settings → Export → Android. The art is generated at launch, so no asset packs, Gradle project, add-ons or external imports are needed. The preset builds an unsigned APK, keeping signing separate for every team.

```sh
# From source/ with the SDK build tools on PATH
godot --headless --export-release Android ../unsigned.apk
zipalign -c -p 4 ../unsigned.apk
apksigner sign --ks /path/to/your/local.keystore --out ../local.apk ../unsigned.apk
apksigner verify --verbose ../local.apk
aapt dump badging ../local.apk
```

Use interactive signing prompts on the build machine. The kit was exported with the stock Godot Android release template, OpenJDK 21 and local Android build tools including apksigner 35.0.2. The kit's APK passes alignment and APK v2/v3 signature verification. Manifest inspection found the launcher alias and zero requested permissions, including no INTERNET permission. The expanded source tree was imported, tested, benchmarked and exported before packaging. Re-signing changes the file hash.

![Driving the parcel to the lighthouse](Drive.png)

## Measurements and test coverage

**Target** is a 64-bit mid-range Android phone with GLES 3, such as the Snapdragon 695 / 6 GB class, at 30 fps or better. **I tested on Linux only. I have no measurements from Android hardware or an emulator.** Installation, frame rate, heat and real touch feel on a handset still need validation. These are measured results from the Linux reference build on the identical gameplay source.

Debian 13 · Intel Xeon Platinum 8573C · four CPU cores allowed · Mesa 25.0.7 llvmpipe software renderer (LLVM 19.1.7) · Xvfb 960 × 540 · no hardware GPU. Fixed physics at 60 Hz. The benchmark ran in real time, with no movie writer and no forced render rate. See [timings.json](timings.json) and [test output](checks.txt).

| Sequence | Frames / seconds | Average FPS | Median / P95 frame time | Peak draws / primitives |
|---|---:|---:|---:|---:|
| Walk, turn and collect | 195 / 5.906 | 33.02 | 29.81 / 37.81 ms | 140 / 33,155 |
| Accelerate, turn twice and arrive | 561 / 12.845 | 43.67 | 21.77 / 32.32 ms | 144 / 33,320 |

The profiler times successive rendered frames with a monotonic clock, after warm-up. It writes `user://timings.json`. Pause shows a live FPS and draw-call readout for device spot checks. Re-run on your target phone after a second loop and check frame pacing at the covered sidewalks. The demo uses 30 fps fixed-time capture and scripted touch events through the ordinary control code. The on-screen counter in that capture does not measure device performance. The only video post-processing is H.264/AAC encoding, pixel-format conversion and a 6 dB sound lift.

```sh
# Run after the import above. Smoke exits nonzero on a failed check.
godot --headless --audio-driver Dummy --fixed-fps 60 --script res://qa/smoke.gd
# Use an actual display for timing and capture.
godot --script res://qa/perf.gd
godot --fixed-fps 30 --write-movie ../run.avi --script res://qa/reel.gd
```

The 17 checks exercise camera drag, idle stability, distance gates, pickup, pause, credits, resume, entering, a safe exit, reverse, speed lockout, failure, restart, both wins and building collision. A separate 70-second crowd run helped find and fix a traffic snag near the beacon.

## How the prototype stays small

- Procedural coloured geometry, one baked shell per block and one mesh of shop details per side. A plane test hides detail facing away from the camera. The silhouette stays put. Labels end at 48 m. There is no baked occlusion data or automatic mesh LOD.
- Flat face shading, painted contact shadows, no realtime shadow maps, post-processing stack or imported scene textures. The original SVG icon is 192 × 192. Godot rasterizes the lettering from its built-in font.
- On Android the 3D scale aims for 720 vertical pixels within a 0.5–1.0 range. The HUD remains at canvas resolution. Simple capsule and box collisions and a constant-size crowd bound the physics work.
- Five traffic cars run in both directions. Twelve pedestrians use rounded paths. They test the next stretch before moving. A blocked walker eventually turns around. A car waits if you obstruct its lane.

## Extend it

| File under source/game | Responsibility |
|---|---|
| session.gd | Constructs the scene, owns pause, entry, exit, replay, credits and the route definition |
| walker.gd | Camera-relative movement and articulated walking rig |
| auto.gd | Van mesh, steering, acceleration, brake, reverse, collision and cargo |
| rig.gd | Damped follow, drag, steering recenter and obstruction ray |
| delivery.gd | Pickup, transit, timeout, win and rotating markers |
| locals.gd | Arc-length routes, spacing and avoidance |
| hud.gd | Touch ownership, keyboard fallback, map, controls and results |
| district.gd, shapes.gd | City layout, collision volumes and reusable mesh builder |
| noise.gd | Local non-musical cues and speed-dependent engine sound |

**Another mission.** Duplicate the ROUTE dictionary in session.gd. Change the two positions, hints, title and duration. Keep A on open pavement and B on a street clear of props. Pass the new dictionary to `task.begin()` from restart after selecting the next route. The existing HUD reads these fields and supports either travel mode. Add a waypoint run to qa/smoke.gd.

**Another car.** For ambient traffic, add a TouringCar built with `build(paint, false)` and a Resident at a vacant offset in StreetLife.populate. For a second drivable car, create it with `build(paint, true)` and place both postal vehicles in an array. While walking, bind the nearest vehicle to the session's `car` and the HUD's `van` reference. Keep that selection locked whenever controlled. Save a separate parking transform for each and call stop on both during restart.

**Scope.** The port is one small district, with solid façades, a flat movement plane, ornamental water, fixed-time lighting and one delivery. Traffic follows routes and waits instead of planning detours. Steering uses a kinematic bicycle approximation and a simplified chassis. There are no interiors, vehicle damage, pedestrians boarding cars, persistence or network systems. The player is free to explore before taking the parcel.

Original project code, art, writing and game effects are MIT licensed. Retain the [licence](LICENSE.txt) and separate upstream notices in source/. AI-assisted prototype by PackLens Fieldnotes.
