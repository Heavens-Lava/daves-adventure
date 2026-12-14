# Dave's Adventure

<img src="Sprites and Animations/logo/player_icon.png" width="96" alt="Dave">

A hand-made 2D platformer for mobile and desktop, built in **Godot 3** (GDScript) in 2022. I wrote all the code; the art and level design were made with a small team (see Credits).

<img src="Sprites and Animations/player/player push animation.gif" width="160" alt="Dave pushing a block">

## What's in it

- **10+ levels** with keys, locked doors, levers, gates, moving platforms, swinging pendulums and traps
- **Player movement:** running, jumping, wall jumps, a dash with a ghost-trail effect, pushing blocks, and a bow with arrows
- **Enemies and a boss:** skeletons, a skeleton wizard, knights, a sprawler, homing meteors and the King's Throne boss fight
- **Save and load:** saves the current level plus the state of every object in it, as JSON
- **Dialog system** with typed-out text and voice blips
- **Mobile controls:** on-screen virtual joystick and buttons for touchscreens
- **Online multiplayer prototype:** lobby and waiting room over Godot's high-level networking, talking to a separate server project

## Run it

1. Install [Godot 3.x](https://godotengine.org/download/archive/) (this project predates Godot 4).
2. Open `project.godot` and press Play. The game starts at `IntroTransitionScreen.tscn`.

Multiplayer needs your own server: set `SERVER_IP` in `Multiplayer/Server.gd`.

## Project layout

| Folder | What's there |
|---|---|
| `Scripts/` | Gameplay scripts: player, enemies, levels, save system, HUD, dialog |
| `Multiplayer/` | Client-side networking, lobby and waiting room |
| `Sprites and Animations/` | Character, enemy, tileset and HUD art |
| `Music/` | Music loops and sound effects (see CREDITS.md) |
| `joystick/` | [Virtual Joystick for Godot](https://github.com/MarcoFazioRandom/Virtual-Joystick-Godot) by Marco Fazio, MIT license |

## Credits

- **Code and lead developer:** Jeffrey Macy
- **Lead artist:** Jared Duong
- **UI and art design:** Jasmine Duong
- **Level design:** Jaden Duong

Music, sound effects and fonts are by other creators and keep their own licenses: see [CREDITS.md](CREDITS.md).

## License

The game's code is © 2022 Jeffrey Macy, shared so people can read it and learn from it. The art, music, sound and fonts are not covered by this and belong to their creators. The `joystick/` add-on is MIT licensed (see `joystick/LICENSE`).
