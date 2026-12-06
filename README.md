# Neon Dash

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Web%20%7C%20Android%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A synthwave-themed endless runner arcade game: run through neon city streets, jump and double-jump over turrets, cars and police trucks while collecting energy crystals. Built as a game-jam prototype with Godot 4.7, targeting HTML5 so it can be played right away on a phone through the browser.

![Title](docs/screenshot-title.png)
![Gameplay](docs/screenshot-gameplay.png)

## Features

- One-button endless runner: tap / click / space to jump, tap again in the air to double jump.
- Speed and score increase over time; best score is saved (`user://neon_dash.cfg`).
- Varied obstacles: turrets, double turrets, cars and police trucks, plus bonus crystals.
- Rare shield power-up (absorbs one hit) and crystal combo (x2..x5) for bigger scores.
- "SPEED UP!" banner every 250 points.
- On-screen pause and mute buttons (mobile-friendly), plus keyboard shortcuts.
- Animated character (run, jump, hurt) and an explosion when you lose.
- Juice effects: squash & stretch, particles, screen shake, screen flash, floating score.
- Procedural synthwave background music (octave bass, chord pad, arpeggio) that can be muted.
- Procedural SFX (generated at runtime, no audio files).
- Parallax neon city background from the "Warped City" pixel art, plus a striped sun and floor grid.
- Vertical 480x800 layout with `canvas_items` stretch, safe for many phone aspect ratios.
- Automatic pause when the window loses focus; P / Esc for manual pause.

## Controls

| Action | Control |
| --- | --- |
| Jump / start / retry | Tap the screen, left click, Space, Enter, W, Up arrow |
| Double jump | Tap again while in the air |
| Short jump | Release the button sooner |
| Pause | ⏸ button (top left), P or Esc |
| Mute | ♪ button (top left) or M |

## Running

1. Open Godot 4.7, choose **Import**, then select `neon-dash/project.godot`.
2. Press **F5**.

Or from the terminal:

```powershell
godot --path neon-dash
```

### Demo mode (optional)

Useful for recording a trailer or testing gameplay automatically:

```powershell
godot --path neon-dash -- --demo      # the bot plays automatically (never dies)
godot --path neon-dash -- --demo-die  # passive bot, dies at the first obstacle
```

## Project structure

```
neon-dash/
├─ project.godot          # project settings (480x800, GL Compatibility, nearest filter)
├─ icon.svg
├─ scenes/main.tscn       # main scene (just a Node2D + script)
├─ assets/warped-city/    # CC0 pixel-art assets from ansimuz (see Credits)
│  ├─ bg/                 # sky & building layers for parallax
│  ├─ player/             # run, jump, hurt animations
│  ├─ enemies/            # turret, drone, explosion
│  ├─ vehicles/           # cars & police truck
│  ├─ fx/                 # crystals (neon projectile)
│  └─ LICENSE.txt         # original license from the asset author
└─ scripts/
   ├─ main.gd             # game loop, spawning, score, input, save, demo bot
   ├─ player.gd           # movement, gravity, jump, double jump, character animation
   ├─ obstacle.gd         # sprite-based obstacle + hitbox
   ├─ coin.gd             # bonus crystal
   ├─ background.gd       # city parallax + sky & floor grid
   ├─ hud.gd              # all UI (title, HUD, game over, pause)
   └─ sfx.gd              # simple SFX synthesizer
```

## Asset credits

- **Warped City** by [ansimuz](https://ansimuz.itch.io) - **CC0** license (public domain), downloaded from OpenGameArt.
  Characters, buildings, vehicles, turrets, drones and explosion effects use this asset. Credit is not required for CC0, but we include it anyway. The original license text is in `assets/warped-city/LICENSE.txt`.
- The striped sun, sky gradient, stars and floor grid are drawn in code.
- SFX are synthesized procedurally at runtime; the UI font is Godot's built-in font.

## Web build (HTML5)

Web export templates are not installed on this computer, so this has to be done once:

1. Download **Export Templates** for Godot 4.7.2 (from godotengine.org or the editor: **Editor > Manage Export Templates**).
2. Extract them so that `%APPDATA%\Godot\export_templates\4.7.2.stable\web_release.zip` exists
   (Windows: `C:\Users\<name>\AppData\Roaming\Godot\export_templates\4.7.2.stable\`).
3. In the editor: **Project > Export > Add... > Web**, then **Export Project** to the `build/web` folder.
4. Result: `index.html`, `index.pck`, `index.wasm`, `index.js`, `index.audio.worklet.js`, etc.

Note: the Web preset in this project intentionally has **no thread support**, so it does not need COOP/COEP headers and runs directly on itch.io. To test the export locally, serve `build/web` over HTTP (not `file://`), for example with `python -m http.server`.

## Publish to itch.io

1. Zip the **contents** of `build/web` (not the folder itself), so that `index.html` is at the root of the zip.
2. On itch.io: **Create new project**, fill in the title, then upload the zip.
3. Choose **Kind of project: HTML** and check **This file will be played in the browser**.
4. **Embed options**: set the viewport size, for example `480 x 800`, and check the fullscreen button.
5. Add a cover image, screenshots (`docs/`), the tags `godot`, `arcade`, `endless-runner`, then publish.

Alternative via the CLI (requires [butler](https://itch.io/docs/butler/) + an itch.io API key):

```powershell
butler push build/web.zip <username>/neon-dash:html5
```

## Gameplay tuning

All numbers live in two files:

- `scripts/main.gd`: `BASE_SPEED`, `MAX_SPEED`, `SPEED_GAIN`, spawn patterns and obstacle spacing.
- `scripts/player.gd`: `GRAVITY`, `JUMP_VELOCITY`, `DOUBLE_JUMP_VELOCITY`.

## Ideas for future development

- Power-ups: crystal magnet, shield, slow motion.
- Background theme variants (neon forest, cyber city) switching every 500 points.
- Synthwave music loop and a local leaderboard.
- Daily seed / challenge mode.

## License

MIT - see [LICENSE](LICENSE). Third-party assets keep their own licenses (see Credits).
