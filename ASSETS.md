# Asset register

The setting is the fictional port of Cala Rosa. The courier, envelope insignia, municipal parcel van, lighthouse, layout, shops, delivery and interface were built for this prototype. PackLens Fieldnotes used AI assistance for design, programming and testing. All original project material is provided under [MIT](source/LICENSE.txt).

| Component | Source in this kit | Rights and origin |
|---|---|---|
| City, sea, pier, boats, lighthouse, signs and street props | game/district.gd, game/shapes.gd | Original primitive meshes, vertex colours and generated geometry, MIT |
| Pedestrians, courier, backpack and clothing | game/walker.gd | Original mesh rig and animation, MIT |
| Postal van, traffic, cargo and beacon | game/auto.gd, game/locals.gd, game/delivery.gd | Original meshes and paths, MIT |
| Controls, map, HUD, icon | game/hud.gd, stamp.svg | Original drawing code and paths, MIT |
| Tires, engine rumble, footsteps, door, paper and alert effects | game/noise.gd | Original oscillator and noise synthesis. Generated in RAM, MIT. No recorded samples or music. |
| Trailer | Captured from this project with qa/reel.gd | Original gameplay footage and game-generated sound. Scripted inputs, no stock material. |
| Game engine and Android template | [Godot 4.7.2 stable release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) | [Godot MIT](https://github.com/godotengine/godot/blob/4.7.2-stable/LICENSE.txt). See [third-party notices](source/Godot-COPYRIGHT.txt) and [upstream component register](https://github.com/godotengine/godot/blob/4.7.2-stable/thirdparty/README.md). |
| UI and world lettering | Engine's built-in [Open Sans SemiBold](https://github.com/godotengine/godot/blob/4.7.2-stable/thirdparty/fonts/OpenSans_SemiBold.woff2) selected by [the default theme](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/theme/default_theme.cpp#L1403) | Copyright 2020 The Open Sans Project Authors, SIL Open Font License 1.1. This uses the engine's font with an occasional runtime weight variation. No font file added to the project. Full notice in Godot-COPYRIGHT.txt. |

The release binary includes the unmodified runtime under its original licences. The engine's licensing and dependency texts are also accessible inside the game through **Pause → Credits & licences**. Scroll with a drag. Keep the notices when redistributing a build. No standalone third-party model, sprite, texture, sound library, font file, scene or plugin was imported. FFmpeg was used externally for video encoding. No video encoder ships with the game.
