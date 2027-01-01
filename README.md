# Solana Coast

An open world driving and exploration prototype for Godot 4.7.2. Two channel bridges link the main islands. A boat or aircraft gets you to Isla Flora. The map spans 4,096 × 4,096 metres including the water.

## Start playing

Extract the archive. Open Godot's Project Manager, import the extracted `project.godot`, let the assets import, and press **F5**. Press **Enter** to start. The game builds the terrain and districts on launch.

If you already have the complete **Island Roads 4K** project, you can use the smaller update ZIP instead. Make a copy of the old folder. Close Godot and merge the contents of the update into that copy beside `project.godot`, allowing file replacements. Keep the 18 existing `terrain/*.bank` files. Open the copy in Godot. The new game has a separate save.

![South Beach](screens/port.png)

Walk north from the pier. The starting car is on the left, the motorcycle on the right. The helicopter is on the grass to the left. Turn around for the boat. A little farther up the road, **Mirage Motors** is on the left, **Pacific Arms** on the right. Walk through the door and press **E**. If you see a conversation prompt, move farther inside.

| Keys | Action |
| --- | --- |
| Mouse, WASD, Shift, Space | Look, move, sprint, jump |
| E | Talk, shop, enter a vehicle, exit when stopped, board a flight |
| G | Dispatch an owned vehicle or use the bike, boat and helicopter fleet |
| Arrows, Page Up / Down, Enter | Choose category and model, skip ten, buy or dispatch |
| V | View a neighbor's used vehicle offer near a residential seller |
| X | Sell the selected purchased car at Mirage Motors |
| J | Start or cancel a paid driving job. Stop within 21 metres of the gold waypoint |
| W / S, A / D, Space | Accelerate or brake and reverse, steer, handbrake. Combine throttle, steering and handbrake to slide |
| C, F | Switch viewpoint, toggle torch or headlights |
| M | Open the chart. Click the destination list or the map to set a bearing. Right click to clear |
| Left click, R, wheel or 2, 1 | Fire, reload, cycle weapons, holster |
| T, Y, Shift+Y, U | Advance three hours, cycle weather, go back a preset, lock or resume forecasts |
| Home, Esc, B, F11 | Recover at South Beach, pause, mute, toggle fullscreen |
| H, Q | Toggle 2K and 4K terrain banks, change grass, water reflections and anti-aliasing |

Godot reserves **F8** for Stop. Use **H** in play. The 4K switch can pause rendering while the banks load. To start directly in 4K use `godot --path . -- --4k`. All nine terrain material pairs include mipmaps. Machines without the banks use the 512 px fallback set.

## Destinations

![Map](screens/map.png)

- **South Beach** has the vehicle dealer, arms shop, police station, pier and starter vehicles. Use deliveries to earn money for expensive models. Cash and ownership save to `user://solana.json`. The player's location, job, ammunition and wanted level reset between sessions.
- **Meridian** has office blocks and signals. Drive northwest for the villas in Bel Air. The northern highlands hold snow even in fair weather. **Fort Cay** is restricted. Entering triggers an armed response. A tank is inside the south gate.
- **Casino Row** has the resort towers. Buildings use accessible ground floors and decorative upper stories. Casino props are scenery.
- **West Field and East Field** have terminals, seating, control towers, hangars and runways. Press E under Departures to travel to the other terminal. For a plane, visit Aero Sales by the south hangar. Accelerate with W until at least 80 km/h, then hold Space to climb. Ctrl descends. Helicopters can rise from a standstill. Land and stop before exiting.
- **Isla Flora** has a southern pier, palms, birds, insects and wild boars. Bring a boat to the pier or approach the beach slowly.
- **Pacific Arms** sells 54 firearm variants, a grenade and a launcher. Shooting, taking an unowned street vehicle, entering the base, or hitting people can increase the wanted level. Avoid further incidents to lose stars. Officers pursue on foot. At zero health you return to South Beach.

![Crossing the channel](screens/bridge.png)

![Mirage Motors](screens/shop.png)

## Scope and materials

This is a stylized prototype. The 120 car names identify gameplay profiles across 20 makes. The vehicle meshes share body designs, and performance figures are game tuning values. A bus, tank, 50 motorcycle variants, ten boats, two helicopters and two planes bring the selectable and world fleet to 186. Flight follows terrain. Vehicle collisions, drifting, engine synthesis, AI, gun handling and character animation use simplified models. Dynamic vehicles and pedestrians are local simulations. Day traffic operates from 06:00 to 19:30.

The 20-minute day and 28 weather presets include storms, snow and thaw. Automatic weather changes every 90–178 seconds. Weather affects visibility, ground wetness, snow and grip. Sea reflections trace the height field and sky in GL Compatibility. This does not use hardware ray tracing.

The grass and cliff texture pairs from ambientCG are CC0, sourced via [Terrain3D's demo](https://github.com/TokisanGames/Terrain3D/tree/main/project/demo/assets/textures). See [asset credits](art/asset_licenses.txt). The other ground banks use the existing procedural material pipeline.

![Night skyline](screens/city.png)

## Development

- Run `godot --headless --import` and `godot --headless -s smoke.gd` from the project folder. The smoke script covers entrances, road samples, weather, resident conversations, traffic, camera motion and initial movement of vehicle variants.
- `python3 tools/island.py` rebuilds the atlas, terrain and road data with NumPy and SciPy. Run it from the root. The binary files are already included.
- `coast.gd` builds bridges, towers, airports, base and wildlife. `garage.gd` manages trading and jobs. `motors.gd` and `fleet.gd` define profiles and vehicle geometry. `combat.gd` manages weapons and character responses.
- Use `sh tools/bake.sh` to regenerate terrain banks with a C++17 compiler and OpenMP. `godot --headless -s bake.gd` updates the fallback tiles.
- To export, include all resources and non-resource files matching `terrain/*.bank,terrain/*.bin,terrain/*.tile`. Include the model scenes under `models/` and art files loaded by name.
