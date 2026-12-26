# Fall Guys–Style Game: Research & Development Plan

> A complete design, visual, gameplay, and 3D character asset plan for building a *Fall Guys*–inspired party-royale obstacle course game.

---

## 1. Core Game Design & Philosophy

*Fall Guys* succeeds because it flips traditional battle-royale tension into lighthearted, slapstick playground competition inspired by TV game shows like *Takeshi's Castle* and *Wipeout*.

### Core Design Pillars
1. **3-Word Clarity (Low Barrier to Entry):** Every round must be understandable within seconds of spawning (e.g., *"Race to finish"*, *"Don't fall"*, *"Grab a tail"*, *"Match the fruit"*).
2. **50% Skill, 50% Chaos:** Mastery of timing, camera angles, and dive-slides gives experienced players an edge, while physics collisions and crowd bottlenecks keep outcomes unpredictable so beginners still have fun.
3. **Comedy Over Frustration:** Falling off a platform, getting bonked by a swinging hammer, or tumbling into a crowd pile-up looks and sounds goofy rather than punishing.

### Match ("Show") Structure
A full match filters a large lobby (e.g., 32–60 players or bots) across 3–5 escalating rounds:
1. **Early Rounds (Mass Elimination):** High-player-count obstacle races that funnel players through tight chokepoints to thin the crowd.
2. **Mid Rounds (Strategy & Survival):** Survival arenas, point-hunt games, team cooperation rounds, or memory/logic puzzles.
3. **Final Round (The Crown):** Low-player-count, high-tension showdown where one winner claims the Crown.

---

## 2. Visual Style & Art Direction ("How It Looks")

The visual identity rejects realism in favor of a **tactile, candy-coated toy aesthetic** that keeps 60 overlapping players visually readable.

### Color Palette
- **High-Contrast Neon & Pastel:** Saturated pinks, cyans, sunny yellows, mint greens, and purples dominate platforms and props.
- **Role Separation:** Playable paths use clean, bright tones; hazards (spinning hammers, bumpers, rising **pink slime**) use unmistakable high-alert accent colors (hot pink, bright orange, hazard stripes).
- **Sky & Background:** Floating sky-island arenas suspended above fluffy stylized clouds, pastel horizons, oversized background inflatable arches, balloons, and stadium banners.

### Materials & Shaders
- **Toy / Inflatable / Vinyl Look:** Platforms and characters look like gloss-finished plastic, dense EVA foam, matte rubber, or vinyl inflatables.
- **Shader Settings (PBR / Stylized):**
  - Low-to-moderate roughness (`0.3`–`0.45`) for soft plastic specular highlights.
  - Subtle **Fresnel / Layer Weight** rim lighting so characters pop clearly against bright floors and crowds.
  - Flat color palettes, vertex colors, or compact gradient/color-atlas textures to minimize draw calls.

### Lighting & VFX
- **High-Key Cheerful Lighting:** Warm directional sunlight with soft shadows and bright hemisphere/sky ambient fill (no harsh dark corners).
- **Gameplay VFX:**
  - Dust puffs on jump, land, and dive.
  - Star/impact burst particles on heavy collisions.
  - Pink slime splash on elimination.
  - Confetti cannons and spotlight beams at finish lines and winner podiums.

---

## 3. Character Design ("The Beans")

### Proportions & Silhouette
- **Chunky Jellybean Form:** Bipedal capsule/bean torso with roughly a **1:1 to 1:1.2 head-to-body ratio**.
- **Limbs:** Short, stubby, pill-shaped legs and slightly longer, flexible noodle-like arms with rounded mitten hands (no complex fingers or visible elbows/knees).
- **Faceplate:** Smooth recessed/flush oval face region with two simple vertical pill eyes—serving as a blank canvas that expresses emotion purely through movement, posture, and cosmetics.

### Movement & Physics Mechanics
The physics feel deliberately **"floaty yet heavy"**—characters have sluggish acceleration, noticeable inertia, and imperfect stopping power.

| Action | Behavior & Feel |
| :--- | :--- |
| **Run** | Momentum-based movement; turning at speed produces a slight lean and wide arc. |
| **Jump** | Moderate arc; timing jumps on moving/tilting platforms requires anticipating inertia. |
| **Dive** | Lunges forward horizontally to clear wide gaps, hit finish lines, or duck under sweepers; triggers a brief sprawl/recovery animation on landing (advanced players chain jump → dive-slide). |
| **Grab** | Reaches arms forward to climb ledges, hold onto moving objects/eggs/penguins, pull tails, or slow down rival players. |
| **Stumble / Active Ragdoll** | Bumping into hazards or dense crowds briefly knocks the bean off balance; the character wobbles or ragdolls before scrambling back upright. |

### Modular Customization System
Characters personalize their bean across independent cosmetic slots:
- **Upper Costume:** Hats, helmets, animal tops, backpacks, upper-body outfits.
- **Lower Costume:** Pants, shorts, skirts, shoes, tails.
- **Color Scheme:** Multi-channel palette (primary, secondary, tertiary) dynamically applied to the base skin and pattern.
- **Pattern:** Texture overlays (stripes, polka dots, camo, gradients, scales) tinted by the chosen Color Scheme.
- **Faceplate:** Color/tint/material variations around the eyes.
- **Emotes & Celebrations:** In-game taunts/dances + post-match Crown victory animations.
- **Nameplate / Banner:** Profile card shown on loading and elimination screens.

---

## 4. Levels, Rounds & Reusable Obstacle Kit

### Round Categories & Reference Levels

| Category | Objective | Iconic Reference Levels | Core Mechanics |
| :--- | :--- | :--- | :--- |
| **Race** | Reach the finish line before qualification slots fill | *Door Dash*, *See Saw*, *Slime Climb*, *Dizzy Heights*, *Fruit Chute*, *Tip Toe*, *Hit Parade* | Breakable vs. solid doors, tilting balance platforms, rising slime tide, conveyor belts, spinning turntables, hidden safe-tile paths |
| **Survival** | Outlast the timer without falling into the slime | *Jump Club*, *Jump Showdown*, *Block Party*, *Roll Out*, *Big Shots*, *Hoverboard Heroes* | Rotating sweeper arms (accelerating), approaching wall cutouts, rotating cylindrical tracks, cannonball dodging |
| **Hunt** | Score points or hold an item before time runs out | *Tail Tag*, *Hoopsie Legends*, *Pegwin Pool Party*, *Button Bashers* | Stealing tails via Grab, diving through floating rings, chasing moving bots, 1v1 glowing button arenas |
| **Team** | Color-coded squads outscore rival teams | *Fall Ball*, *Egg Scramble*, *Rock 'N' Roll*, *Jinxed* | Giant physics soccer, carrying eggs to team nests, pushing giant balls downhill, infection tag |
| **Logic** | Memorize patterns and stand on safe tiles | *Perfect Match* | Grid tiles showing fruit icons that flash and hide; wrong tiles drop away |
| **Final** | Last bean standing or first to grab the Crown wins | *Fall Mountain*, *Hex-A-Gone*, *Thin Ice*, *Blast Ball*, *Royal Fumble* | Uphill obstacle gauntlet to grab a swinging Crown, disappearing multi-layer hex floors, cracking ice tiles, throwable proximity bombs |

### Modular Obstacle Building Blocks
Building a level library becomes fast once these reusable physics prefabs exist:
- **Rotating Hazards:** Sweeper beams, spinning hammers (*Big Yeetus*), turntable discs, giant spinning fans.
- **Platform Dynamics:** Tilting see-saws, conveyor belts, crumbling/disappearing hex tiles, moving hoverboards, bounce pads/drums.
- **Dynamic Doors & Walls:** Breakable foam doors vs. locked fake doors, sliding pusher walls, rising/falling gates.
- **Projectiles & Rolling Objects:** Cannon launchers (fruit/snowballs/balls), giant rolling boulders, throwable blast balls.
- **Checkpoints & Elimination Zones:** Invisible respawn trigger strips + glowing pink slime hazard planes.

---

## 5. Camera, UI/HUD & Audio Design

### Camera
- **Floating Third-Person Follow Camera:** Positioned high and slightly behind the bean so players can read upcoming obstacles and surrounding crowds.
- **Manual Orbit Control:** Essential tactical skill—players rotate the camera to spot gaps behind them, time rotating beams, or line up isometric jumps.
- **Occlusion Handling:** Smoothly pulls closer or fades foreground giant props when blocked.

### UI & HUD
- **Main Menu / Lobby:**
  - Top bar tabs: *Play (Show Selector)*, *Locker (Customization)*, *Shop*, *Pass/Progression*, *Settings*.
  - Interactive 3D bean turntable preview in the Locker + grid selector for Upper/Lower/Color/Pattern/Faceplate/Emotes.
  - Currencies in the top corner (earned free currency + premium currency).
- **In-Game HUD:**
  - Top-center/corner **Round Tracker** & **Qualify Counter** (e.g., `QUALIFY: 12 / 40`) or **Countdown Timer**.
  - Emote quick-prompts in the corner.
  - Bold arcade full-screen banners: `3... 2... 1... GO!`, `QUALIFIED!`, `ELIMINATED!`, `ROUND OVER`, `YOU WIN!`.

### Audio & Soundscape
- **Bean Vocalizations:** Pitch-shifted high squeaks, babbles, grunts, and comedic falling wails triggered by jumps, grabs, impacts, and slime falls.
- **Tactile Physics SFX:** Rubber boings, soft plastic thuds, squishes, confetti pops, and air whooshes.
- **Dynamic Music:** Bouncy, brassy/synth game-show tracks that layer extra energy during final rounds or countdowns.

---

## 6. 3D Character Asset Research: Making vs. Downloading

Below is a practical breakdown of the four ways to acquire or create 3D bean characters, along with the recommended pipeline for **Three.js / Web**, **Unity**, or **Godot**.

### Option 1: Download Free Existing Assets (Fastest Prototype)
Great for prototyping movement, physics, and multiplayer lobbies before investing in custom art.

| Source | License | Formats | Notes |
| :--- | :--- | :--- | :--- |
| **Quaternius** | **CC0** (Public Domain) | `.fbx`, `.obj`, `.blend` | Clean, commercial-safe low-poly stylized characters & universal animation packs. No attribution required. |
| **Kenney** | **CC0 1.0** | `.fbx`, `.obj`, `.glb` | Minimalist, toy-like stylized character kits (*Animated Characters*) that fit casual party games out of the box. |
| **Poly Pizza** | **CC0** / CC-BY | `.gltf`, `.glb`, `.obj` | Fast search engine for lightweight low-poly models (search `"bean"`, `"capsule character"`, `"stylized"`). |
| **Sketchfab** | Mixed (filter **CC0** / **CC-BY**) | `.glb`, `.gltf`, `.fbx` | Many fan-made *"Fall Guys bean"* base meshes and rigs exist for download. |

> **Important Licensing / IP Warning:** Fan-made *Fall Guys* models on Sketchfab or CGTrader are great for **private prototypes and learning**, even when tagged CC-BY, because the exact *Fall Guys* character design and brand are owned by Mediatonic / Epic Games. For any **commercial or public release**, either use CC0 generic capsule/bean characters or model your own original bean proportions and costumes.

---

### Option 2: Download Base Mesh + Auto-Rig with Mixamo (Fastest Animated Bean)
If you download a static `.obj` or `.fbx` bean model (or sculpt a simple one) without animations:
1. **Clean Up in Blender:**
   - Import the mesh (`File > Import > FBX / OBJ`).
   - Center at world origin (`Alt + G`, `Alt + R`), ensure character faces **+Y / forward** and stands upright, then apply all transforms (`Ctrl + A` → *All Transforms*).
   - Export as clean `.fbx`.
2. **Auto-Rig on Mixamo (`mixamo.com`):**
   - Upload the `.fbx` via **Upload Character**.
   - Place the 5 symmetry markers: **Chin, Wrists, Elbows, Knees, Groin**.
   - Test Run, Jump, Fall, and Idle animations in the previewer, then download as **FBX Binary** (T-Pose + animation clips).
3. **Fix Deformation in Blender:**
   - Re-import the rigged `.fbx` into Blender.
   - Because chunky bean bodies have short limbs, Mixamo auto-weights often pinch around the waist/shoulders. Use **Weight Paint** mode to smooth shoulder/hip weights and prevent torso collapse.

---

### Option 3: Make Custom Procedural / Modular Bean in Blender (Recommended for Production)
Building your own base bean mesh gives you clean topology, zero licensing issues, tiny file sizes, and easy Upper/Lower costume swapping.

1. **Modeling & Proportions:**
   - Start from a subdivided Cube (Cast-to-Sphere) or UV Sphere/Capsule for the bean torso; extrude stubby legs and noodle arms cleanly from quad loops.
   - Keep the base mesh **low-poly (~1,500–4,000 triangles)** so 32–60 beans on screen render smoothly even on web/mobile.
2. **Topology & UVs:**
   - Place clean concentric edge loops around **shoulders, hips, and waist** for clean bending/squashing.
   - Hide UV seams under the arms, along the inner legs, and around the faceplate border.
   - Separate or mask the **Faceplate** material slot so eyes/face tinting stays independent of body patterns.
3. **Materials & Pattern System:**
   - Use a **Principled BSDF** with `Roughness` ~ `0.32–0.4` for a vinyl/plastic finish.
   - Support dynamic **Color Schemes + Patterns** in-engine via a simple custom shader (RGB mask texture where Red = Primary Color, Green = Secondary Color, Blue = Tertiary/Pattern Accent).
4. **Procedural Variations (Optional):**
   - Blender **Geometry Nodes** can parameterize chubbiness, limb length, or eye shapes to generate distinct character variants cleanly.
5. **Rigging & Export:**
   - Build a lightweight **Armature** (Root, Pelvis, Spine, Head, L/R UpperArm/LowerArm/Hand, L/R Thigh/Shin/Foot) + attachment sockets on the Head/Pelvis for modular hats and lower costumes.
   - Export as **`.glb` / `.gltf`** (best for **Three.js** and **Godot**) or **`.fbx`** (standard for **Unity**).

---

### Option 4: AI 3D Generators (Meshy, Tripo, Rodin) — Best for Props & Costumes
- **Tripo:** Fastest for quick blockouts and rough low-poly drafts; includes basic auto-rigging.
- **Meshy:** Best all-around balance of PBR textures and Blender/Unity/Godot workflow plugins.
- **Rodin (Hyper3D):** Highest geometric detail for hero costume pieces/hats, though heavier polycount.
- **Best Use Case:** Use AI generators for **costume accessories (crowns, fruit hats, backpacks) and arena props**, not for your main animated bean body—AI meshes typically have messy triangle topology that deforms poorly unless retopologized and decimated.

---

### Engine & Physics Setup Summary (Active Ragdoll)
To capture the signature wobbly, physical comedy rather than stiff capsule-controller movement:
- **Unity:** Use the **Ragdoll Wizard** (`CharacterJoint` + capsule colliders) paired with an active ragdoll script that drives `ConfigurableJoint.targetRotation` toward the animated skeleton's target pose.
- **Godot 4:** Use `Skeleton3D` → **Create Physical Skeleton** (`PhysicalBone3D`) combined with spring/target-pose blending (or community active-ragdoll add-ons).
- **Three.js / Web:** Use lightweight `.glb` characters with **Rapier3D** or **Cannon-es** physics capsules/joints, blending procedural lean, squash-and-stretch, and knockback impulses when hit by rotating obstacles.

---

## 7. Recommended Execution Roadmap

1. **Choose Target Engine & Scope:**
   - Web playable prototype (`Three.js` / `React Three Fiber` + `Rapier3D`) vs. Native game engine (`Godot 4` or `Unity`).
2. **Phase 1 — Character & Movement Sandbox:**
   - Source or model 1 clean `.glb`/`.fbx` bean character (with Idle, Run, Jump, Dive, Fall, Grab/Climb animations).
   - Build the momentum character controller, third-person camera, jump, dive-slide, and knockback/stumble test room.
3. **Phase 2 — Modular Obstacle Kit & First Race Level:**
   - Build reusable rotating beams, see-saws, breakable doors, conveyor belts, checkpoints, and slime elimination planes.
   - Assemble 1 complete playable Race level (e.g., *Door Dash* + *Whirlygig*-style course) with AI bot beans to test crowd physics.
4. **Phase 3 — Customization & Game-Show UI:**
   - Implement RGB-masked color/pattern shader + modular Upper/Lower hat/accessory sockets.
   - Build the Lobby/Locker screen, Qualification HUD, Countdown, and `QUALIFIED!` / `ELIMINATED!` flow.
5. **Phase 4 — Multi-Round Show & Polish:**
   - Add 1 Survival round (e.g., *Jump Club*) and 1 Final round (e.g., *Hex-A-Gone*).
   - Layer in vinyl shaders, confetti/dust VFX, bouncy sound effects, and upbeat music.
