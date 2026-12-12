# Flappy Bird – Skybound

A one-button arcade game built with **Godot 4.7** and **GDScript**. Flap through the gaps to score one point per pipe pair. Touch a pipe, the ground, or the top of the screen and the flight ends.

The entire game runs in one scene. Godot draws the bird, pipes, scrolling landscape, and menus directly from code, so there are no sprite packs or plugins to install.

## Run the game

1. Install [Godot 4.7](https://godotengine.org/download/) (standard edition).
2. [Download the ZIP](https://github.com/20120217Aryan/Flappy-bird-on-GOdot/archive/refs/heads/main.zip) and extract it, or clone the repository.

   ```sh
   git clone https://github.com/20120217Aryan/Flappy-bird-on-GOdot.git
   ```

3. In Godot’s Project Manager, select **Import** and choose [`project.godot`](project.godot) from the project folder.
4. Open the project, press **F5**, then tap **Space** to take off.

> **Windows:** [`Play.bat`](Play.bat) points to a specific local Godot installation. To use the launcher on your PC, edit its `GODOT` path to match your executable.

## Controls

| Action | Input |
| --- | --- |
| Start or flap | **Space**, **↑**, left click, or tap |
| Pause or resume | **P** |
| Reset to the ready screen | **R** |
| Quit | **Esc** |

After a crash, wait for the flash to fade. Use the flap control once to return to the ready screen and again to start the next flight. Your best score carries over between sessions.

## How it works

[**main.tscn**](main.tscn) contains a single `Node2D`. Its script, [**main.gd**](main.gd), handles the game loop and rendering.

- **Flight physics** — Each flap sets the bird’s upward speed to 390 pixels per second. Gravity pulls it back down, so timing matters more than rapid tapping.
- **Pipe generation** — A new pair appears every 1.55 seconds. The opening stays 185 pixels tall, but its height above the ground changes randomly.
- **Collision detection** — The game finds the closest point on each pipe rectangle to the bird’s center. A hit occurs when that point is within the bird’s 16-pixel radius.
- **Parallax scrolling** — Clouds drift at 13 pixels per second while the ground and pipes move at 180, giving the scene depth.
- **Local high score** — When a flight ends with a new record, Godot saves it to `user://best.cfg` using `ConfigFile`.

---

Built by [Aryan Dahiya](https://github.com/20120217Aryan).
