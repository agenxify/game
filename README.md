# Solana Coast

An open world driving and exploration prototype for Godot 4.7.2. Two channel bridges link the main islands. A boat or aircraft gets you to Isla Flora. The map spans 8,192 × 8,192 metres including the water.

## Start playing

Extract the archive. Open Godot's Project Manager, import the extracted `project.godot`, let the assets import, and press **F5**. Press **Enter** to start. The game builds the terrain and districts on launch.

If you already have a complete **Solana Coast** or **Island Roads 4K** project, you can use the smaller update ZIP instead. Make a copy of the old folder. Close Godot and merge the contents of the update into that copy beside `project.godot`, allowing file replacements. Keep the 18 existing `terrain/*.bank` files. Open the copy in Godot. Solana Coast uses its own save, shared across its versions.

## Vegetation

Look for arching palms at South Beach and on Isla Flora, flowering beds by shop entrances, and pale deciduous trunks mixed with dark firs inland. The northern ridges collect snow on exposed boughs. Ground ferns and shrubs grow in clusters away from roads and buildings.

The game builds the trees from shared meshes in `groves.gd`. Distant forest cells use simpler silhouettes. The original cutout textures are included. To regenerate them, run `python3 tools/botany.py` with Pillow installed.

## Driving and lighting

The performance update keeps the 100 civilian models in rotation, with up to 26 roaming pedestrians around the player. They follow sidewalks or walk in open areas and keep a buffer from vehicle lanes, even while fleeing. Named residents, shop staff and police are separate. Pursuing officers can enter traffic. All traffic routes remain active during the day. Distant cars advance in batches and nearby vehicles update every physics tick.

The renderer uses the enclosed sections of towers to skip hidden geometry. Wet streets and coastal water keep their reflections. On dry land away from water the second camera can sleep. Sound effects and minimap queries reuse cached data.

![Wet pavement at night in Meridian](screens/wet.png)

To see the reflections, use **T** to reach dusk, **Y** to select rain and **U** to hold the weather. Give the road time to get wet. Near the shops, look for neon reflections breaking up over exposed asphalt, small ripples and spray from moving tires. High quality is on by default. **Q** switches to Performance if the second camera costs too much on your GPU.

For a controlled slide, accelerate on an open stretch, steer with **A** or **D** and tap **Space**. Release the handbrake and steer into the slide to recover. Braking shifts load onto the front axle. Acceleration, turning and wet surfaces affect the available grip. Steering assistance helps catch the rear end after you release the handbrake. **N** toggles the speed blur.

![Driving camera at speed](screens/speed.png)

The project opens in Compatibility. For native skin subsurface scattering, volumetric fog, screen-space ambient occlusion and physical camera attributes, select **Forward+** in the top right of Godot, restart the editor and press **F5**. To try it without changing the project, run `godot --path . --rendering-method forward_plus --rendering-driver vulkan -- --4k` on a Vulkan-capable PC.

Compatibility uses warm skin backlighting, depth-based occlusion and light scattering, and focal-length-based field of view. Both paths include sun shafts, a sky blended with the Venice Sunset HDRI, contact shadows, clear-coat car paint, neon bloom and color grading. Speed blur is a screen effect driven by vehicle motion. The planar reflection pass uses a single reduced-resolution view for either the local road slope or the ocean. Reflections fade with distance and changes in slope. Steep hills and objects outside the reflected view can break the illusion.

## World

![South Beach and the oceanfront](screens/coast.png)

The release has 1,319 building plots across two main islands and a tropical island. The highest northern peak reaches about 1,066 metres. Houses and towers combine shared building parts, different footprints, setbacks, finishes, roofs and garden layouts. Each visit to an upper floor builds just that level. Stores and airports have different layouts from residential buildings.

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
| H, Q, N | Toggle 2K and 4K terrain banks, High or Performance graphics, speed blur |

Godot reserves **F8** for Stop. Use **H** in play. The 4K switch can pause rendering while the banks load. To start directly in 4K use `godot --path . -- --4k`. All nine terrain material pairs include mipmaps. Machines without the banks use the 512 px fallback set.

## Destinations

![Map](screens/map.png)

- **South Beach** has the vehicle dealer, arms shop, police station, pier and starter vehicles. Use deliveries to earn money for expensive models. Cash and ownership save to `user://solana.json`. The player's location, job, ammunition and wanted level reset between sessions.
- **Meridian** has office blocks and signals. Drive northwest for the villas in Bel Air. The northern highlands hold snow even in fair weather. **Fort Cay** is restricted. Entering triggers an armed response. A tank is inside the south gate.
- **Casino Row** has the resort towers. Each of the 661 commercial towers has a lobby, 5–43 upper floors and ten rooms per upper floor. The 658 homes have one to three upper floors with four rooms each. Enter through the open front door and walk straight to the rear lift. Press **E**, select a level with the arrow keys and press **Enter**. Return to the lift at the end of the hall and use **Home** then **Enter** for the lobby. Upper floors are furnished on demand from shared layouts. Casino props are scenery.
- **West and East International** each have a 420 m passenger hall, a 1.9 km runway, 24 parked jets, eight hangars and a control tower. Approach Departures from the east. Walk west through the central aisle and press **E** at Check In, Security and Gate A1 in order. The transfer takes nine seconds. **Space** skips the flight. Aero Sales is inside the hall, 49 m south of the check-in desk. The parked airliners are scenery. Buy a plane from the dealer to fly yourself. Accelerate with W until at least 80 km/h, then hold Space to climb. Ctrl descends. Helicopters can rise from a standstill. Land and stop before exiting.
- **Port Azul** and **Port del Sol** have cargo cranes and container yards. Choose a port on the chart and walk to the end of the narrow pier. Press **E** to launch the harbor boat.
- **Coral Café** and the other staffed food shops sell coffee and fruit. Approach the clerk behind the left counter and press **E** to buy and regain health.
- **Isla Flora** has a southern pier, palms, birds, insects and wild boars. Bring a boat to the pier or approach the beach slowly.
- **Pacific Arms** sells 54 firearm variants, a grenade and a launcher. Shooting, taking an unowned street vehicle, entering the base, or hitting people can increase the wanted level. Avoid further incidents to lose stars. Officers pursue on foot. At zero health you return to South Beach.

![A villa with a tiled roof](screens/villa.png)

![Numbered rooms off the lift lobby](screens/rooms.png)

![Departures](screens/terminal.png)

![Crossing the channel](screens/bridge.png)

![Northern peaks](screens/ridge.png)

![Coral Café](screens/cafe.png)

![Mirage Motors](screens/shop.png)

## Scope and materials

This is a stylized prototype. The 120 car names identify gameplay profiles across 20 makes. The vehicle meshes share body designs, and performance figures are game tuning values. A bus, tank, 50 motorcycle variants, ten boats, two helicopters and two planes bring the selectable and world fleet to 186. Flight follows terrain. Vehicle collisions, drifting, engine synthesis, AI, gun handling and character animation use simplified models. Dynamic vehicles and pedestrians are local simulations. Day traffic operates from 06:00 to 19:30.

The 20-minute day and 34 weather presets include storms, snow and thaw. Automatic weather changes every 90–178 seconds. Weather affects visibility, ground wetness, snow and grip. Eight wave components control the water surface and the boat's pitch and roll. Sea reflections combine the planar camera with a terrain height-field trace and sky sampling. No hardware ray tracing is required.

The grass and cliff texture pairs from ambientCG are CC0, sourced via [Terrain3D's demo](https://github.com/TokisanGames/Terrain3D/tree/main/project/demo/assets/textures). See [asset credits](art/asset_licenses.txt). The other ground banks use the existing procedural material pipeline.

![Night skyline](screens/night.png)

## Development

- Run `godot --headless --import` and `godot --headless -s smoke.gd` from the project folder. The smoke script covers entrances, selected lift and room journeys, both flight directions, port boat launches, road samples, weather, resident conversations, traffic, wet and dry road mirrors, speed blur, load transfer, drift recovery, camera motion and initial movement of vehicle variants.
- `python3 tools/island.py` rebuilds the atlas, terrain and road data with NumPy and SciPy. Run it from the root. The binary files are already included.
- `chassis.gd` integrates tire forces and yaw. `cinematography.gd` manages the lens, reflected camera, contact shadows and screen effects. See `art/asset_licenses.txt` for the HDRI and material credits.
- `coast.gd` builds the bridges, ports, signals, base and wildlife. `airports.gd` manages the terminals and passenger flights. `citizens.gd` defines civilian outfits and joints. `architecture.gd` creates the building exteriors and grounds. `interiors.gd` creates upper floors and runs the lifts and shop counters. `garage.gd` manages trading and jobs. `motors.gd` and `fleet.gd` define profiles and vehicle geometry. `combat.gd` manages weapons and character responses.
- Use `sh tools/bake.sh` to regenerate terrain banks with a C++17 compiler and OpenMP. `godot --headless -s bake.gd` updates the fallback tiles.
- To export, include all resources and non-resource files matching `terrain/*.bank,terrain/*.bin,terrain/*.tile`. Include the model scenes under `models/` and art files loaded by name.
