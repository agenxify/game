# Grey Rock • Island Roads

An original, free-roaming coastal game for Godot 4.7.2. Extract the whole archive, import `Island-Roads/project.godot` in Godot, let it import the art, then press F5. Enter starts or resumes the session. The first run constructs the terrain and settlements before the menu appears.

## Where to start

Walk straight ahead for the harbor café, shops, and vehicle parking. The helicopter is on the grass to your left and the four piers are marked on the chart. Turn around at the starting point for the boat. Follow the boardwalk inland to pick up the coast highway. All homes and commercial buildings have an open entrance in the middle of the front wall. Enter on foot. The motor pool can recall you and your chosen vehicle to the harbor at any time.

| Control | Use |
| --- | --- |
| WASD • Shift • Space | Move, sprint and jump |
| Mouse or arrows | Free look. In chase view you can orbit without holding a button |
| E or left click | Board, exit when stopped, talk or advance dialogue |
| G | Motor pool. Up/down picks category, left/right changes vehicle, Page Up/Down cycles land trims. Enter deploys at the harbor |
| W / S • A / D • Space | Throttle or reverse, steer and brake on land or water |
| Helicopter | Hold Space to lift. W/S flies forward or backward, A/D turns. Hold Ctrl to descend over clear ground, then E to disembark |
| C • F | Toggle vehicle camera and torch or vehicle beam |
| M | Chart with time and weather. Left click for a waypoint, right click to clear |
| T | Advance three hours |
| Y • Shift+Y • U | Next or previous weather, toggle automatic forecasts |
| R • Esc | Recover all vehicles at the harbor, pause or resume |
| Q | Toggle grass, water tracing and anti-aliasing as a group |
| H | Switch terrain detail between 2048 and 4096 pixels |
| B • F11 | Mute or toggle fullscreen |

## Field notes

- A day lasts 20 minutes. Weather changes every 90–178 seconds. Try heavy snow, wait about 40 seconds, then switch to thaw or heatwave. Temperature, daylight, and precipitation affect snow, meltwater, puddles, and grip. Weather changes blend over a few seconds. Footprints and tire marks persist locally for up to 44 seconds. Thunderstorms can include flashes.
- Traffic operates from 06:00 to 19:30. Some residents shelter indoors in bad weather. Follow asphalt, dirt, gravel, stone, and timber routes between nine settlements. The mainland has 625 enterable buildings with eight reusable furnished layouts and 33 conversational residents.
- The motor pool has ten car families and ten motorcycle families with five equipment and handling variants each, ten powered boats and ships, and two helicopters. These are modular vehicles. Flight is terrain-relative, and the sailing model samples multiple points on the same waves as the water shader. This is an arcade simulation.
- High quality water traces reflection rays against the terrain height field and shades misses using the moving sky, sun and moon. Dynamic objects use rasterized lighting and shadow maps. Foam and breaking waves are procedural. The game uses GL Compatibility and requires no hardware ray tracing.
- The release includes nine 4K ground materials, each with color, roughness, normal, height and cavity data plus mipmaps. The default loads the 2K levels for lower memory use. Press H in the running game to switch terrain detail between 2048 and 4096 pixels, or start with `godot --path . -- --4k`. Switching can briefly pause rendering. The 4K banks total about 1.61 GB before compression. Allow additional memory for the game, graphics driver and editor. F8 remains available in standalone builds; in the Godot editor, F8 stops the running project, so use H there.

## Development

- Run `godot --headless --import` and `godot --headless -s smoke.gd` from the project directory. The smoke test checks building entrances, roads, weather, conversations, traffic, camera changes between physics ticks, and boarding, dismounting, and initial movement for the full vehicle list.
- `tools/island.py` rebuilds the atlas, grading and road fields with NumPy and SciPy. `terrain/atlas.json` contains route control samples and building sites. `world.gd`, `town.gd` and `streets.gd` instantiate the island at run time. `fleet.gd` constructs the vehicles, and `climate.gd` contains all 28 weather presets.
- Source-only checkouts use small 512px fallback tiles. The full ZIP already contains the high-resolution banks. To regenerate those banks on Linux with a C++17 compiler and OpenMP, run `sh tools/bake.sh`. Run `godot --headless -s bake.gd` to refresh fallback tiles from the banks.
- When exporting, include all resources plus non-resource files matching `terrain/*.bank,terrain/*.bin,terrain/*.tile`. Ship the model scenes under `models/` as well, since several are loaded by name.
