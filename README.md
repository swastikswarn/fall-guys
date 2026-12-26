<p align="center">
  <img src="godot_project/assets/ui/title_splash_nano.jpg" alt="Fall Beans Royale title art" width="920">
</p>

<h1 align="center">Fall Beans Royale</h1>

<p align="center">
  A candy-colored 3D party obstacle-course game.<br>
  Race, survive, and grab the crown across 32 chaotic rounds.
</p>

<p align="center">
  <a href="https://github.com/swastikswarn/fall-guys/releases/latest"><img src="https://img.shields.io/github/v/release/swastikswarn/fall-guys?style=for-the-badge&label=Download" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Godot-4.3-478CBF?style=for-the-badge&logo=godotengine&logoColor=white" alt="Godot 4.3">
  <img src="https://img.shields.io/badge/Platforms-macOS%20%7C%20Windows-ff4fa3?style=for-the-badge" alt="macOS and Windows">
  <img src="https://img.shields.io/badge/Rounds-32-7c4dff?style=for-the-badge" alt="32 rounds">
</p>

<p align="center">
  <a href="#download">Download</a> ·
  <a href="#how-to-play">How to play</a> ·
  <a href="#rounds">Rounds</a> ·
  <a href="#run-from-source">Run from source</a>
</p>

---

## About

**Fall Beans Royale** is a local party game built in **Godot 4.3**. Pick a bean, jump into a show, and bounce through race courses, survival arenas, logic puzzles, team soccer, and crown finales. Rival beans are computer-controlled, so you can play solo.

| | |
| --- | --- |
| **Engine** | Godot 4.3 (Forward+) |
| **Players** | 1 local player vs. bot beans |
| **Characters** | 7 playable beans |
| **Rounds** | 32 courses across race, survival, logic, team, and finals |
| **Input** | Keyboard + mouse, or a gamepad |

---

## Download

Get the latest builds from **[GitHub Releases](https://github.com/swastikswarn/fall-guys/releases/latest)**.

| Platform | File | How to run |
| --- | --- | --- |
| **macOS** | `FallBeansRoyale-macOS.dmg` | Open the disk image and drag **Fall Beans Royale** into Applications. |
| **Windows** | `FallBeansRoyale-Windows.exe` | Double-click the `.exe`. No installer is required. |

These builds are unsigned hobby exports:

- **macOS:** if Gatekeeper blocks the app, right-click it and choose **Open**.
- **Windows:** if SmartScreen appears, choose **More info → Run anyway**.

---

## How to play

From the lobby, pick a bean and a show, then qualify through the course. Finals award a crown to the winner.

| Action | Keyboard / mouse | Gamepad |
| --- | --- | --- |
| Move | `W A S D` or arrow keys | Left stick / D-pad |
| Camera | Mouse, `Q` / `E` | Right stick |
| Jump | `Space` | `A` / Cross |
| Dive | `Left Shift` | `X` / Square |
| Grab / push | `F` | `B` / Circle |
| Pause | `Esc` or `P` | Start / Options |

---

## Characters

<p align="center">
  <img src="renders/01_bean_characters_showcase.png" alt="Playable bean characters" width="860">
</p>

| Bean | Style |
| --- | --- |
| Classic Pink | Original jellybean |
| Astro Bean | Zero-G explorer |
| Dino Bean | Prehistoric dash |
| Knight Bean | Crown defender |
| Sunny Pine | Cool shades |
| Kitty Bean | Purr-fect bounce |
| Ninja Bean | Shadow diver |

---

## Rounds

The show list includes race courses, climb races, survival rings, logic puzzles, a team match, and crown finales.

<p align="center">
  <img src="renders/02_level_01_race_course.png" alt="Blunder Dash race course" width="420">
  <img src="renders/08_level_04_slime_climb.png" alt="Slime Ascent climb course" width="420">
</p>
<p align="center">
  <img src="renders/03_level_02_hex_final.png" alt="Hex-A-Crown finale" width="860">
</p>

| Mode | Rounds |
| --- | --- |
| **Race** | Blunder Dash, Fruit Chute Sprint, Skyline Gauntlet, Starlight Hoverway, Treetop Temple, Pendulum Peak, Door Dash Carnival, Knight Fever XL, Lily Leapers Marathon, Whirlygig Skyway, Block Climb Courtyard, Hit Parade Festival, Cosmic Asteroid Highway, Candy Rush Factory, Tundra Yeti Sprint, Turbo Conveyor Circuit, Barrel Roll Bridge, Blizzard Summit Ascent |
| **Climb** | Slime Ascent, Slime Scraper Tower |
| **Survival** | Block Party Dash, Roll Out Mania, Slime Sweeper XL, Rhino Rampage Ring |
| **Logic** | Tip Toe Mystery, Fruit Memory Match |
| **Team** | Fall Ball Cup |
| **Final** | Royal Blast Finale, Hex-A-Crown XL, Neon Pipe Dream, Jump Blowdown Finale, Fall Mountain Crown |

---

## Run from source

1. Install [Godot 4.3](https://godotengine.org/download/archive/4.3-stable/).
2. Open Godot and import `godot_project/project.godot`.
3. Press **Play**. The main scene is `TitleScreen`.

Export presets for macOS and Windows are already in `godot_project/export_presets.cfg`.

---

## Project layout

```text
fall-guys/
├── godot_project/     Playable Godot project
│   ├── scenes/        Title, lobby, loading, and round scenes
│   ├── scripts/       Gameplay, UI, bots, and audio
│   └── assets/        Models, UI, and sound
├── assets/            Blender / GLB source models
├── levels/            Level source files
├── scripts/           Blender and asset generation scripts
├── renders/           Preview images
├── plan.md            Design notes
└── README.md
```

Local export builds stay out of git and are published on the Releases page instead.

---

## Credits

- Game, characters, levels, and UI by [swastikswarn](https://github.com/swastikswarn)
- Starter platform kit by [Kenney](https://kenney.nl/) (MIT)
- Additional prototype models from [Quaternius](https://quaternius.com/)

This is an original fan-style party game. It is not affiliated with Mediatonic or Epic Games.
