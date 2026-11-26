# Robot Nightmare

**Robot Nightmare** is a fast-paced arcade maze shooter written in **Motorola 6809 Assembly** for the **TRS-80 Color Computer (CoCo 1/2/3)** using Semigraphics 12 (`SG12`) double-buffered graphics, 60 Hz VSYNC page flipping, 6-bit DAC sound effects, and Disk Extended Color BASIC (DECB) high-score persistence.

* **Author:** Ken Reighard
* **Version:** 1.0 (August 2022)
* **Target Hardware:** TRS-80 Color Computer (6809 CPU, 32K+ RAM, Disk BASIC for high-score saving)

---

## Gameplay Overview

Navigate a shifting 4-maze rotation while battling waves of patrol robots and hazards to unlock the level exit trap door:

- **Robots:** Up to 4 robots patrol each level in four color tiers worth **100, 200, 400, and 800 points** (defeating the 800-point green robot also awards an extra life, up to 9 lives). Later levels introduce **two-headed robots** (capable of firing forward and backward) and **pursuit AI** that tracks the player across maze intersections.
- **Snake:** Touching the snake paralyzes the player temporarily, leaving you vulnerable to incoming robots and fire.
- **Blob:** Touching the blob steals your ammunition (with a distinct sound effect).
- **Ammo Box:** Spawns periodically at random maze intersections—collect it to add **+10 bullets** (up to 99).
- **Exit Trap Door:** Appears at the top-center of the maze once all required robots for the level are destroyed. Stepping onto the trap door awards a level completion bonus (`Level × 100` points) and advances to the next maze.
- **Invisible Maze Mode:** Reaching **Level 21** turns the maze walls invisible for an extra challenge.

---

## Controls

On the title screens, press **Spacebar** to start a **Keyboard** game, or press a **Joystick Fire Button** to start a **Joystick** game:

| Action | Keyboard | Joystick |
| :--- | :--- | :--- |
| **Move** | Arrow Keys (`Up`, `Down`, `Left`, `Right`) | Left Joystick |
| **Fire** | `Spacebar` | Fire Button |
| **High Score Entry** | `Up` / `Down` to cycle `A–Z` & Space, `Left` / `Right` to move cursor, `Spacebar` to submit | Joystick directions + Fire Button |

### Title Screen Hotkeys (Level Select & Practice Modes)
Pressing number keys `1`–`6` on the title screens configures starting options:
- **`1`** — Start at **Level 1** (default)
- **`2`** — Start at **Level 6**
- **`3`** — Start at **Level 11**
- **`4`** — Start at **Level 16**
- **`5`** — Enable **Invisible Maze** mode
- **`6` / `7`** — Disable **Invisible Maze** mode

---

## Building & Running

### Toolchain & Emulators
The project builds cleanly using:
- **[LWTOOLS (`lwasm`)](http://l-w.ca)** — 6809 cross-assembler (`--6809 --6800compat --format=decb`)
- **[ToolShed (`decb`)](https://sourceforge.net)** — Copies the compiled `.BIN` onto a `.dsk` floppy image (`rn.dsk`) for Disk BASIC high-score saving
- **Emulators:** [MAME](https://mamedev.org), [VCC](https://github.com), or [XRoar](https://6809.org.uk) (or real CoCo hardware via CoCoSDC / DriveWire / floppy)

### Build Commands
Assemble the main entry file (`robotnightmare.asm` or your top-level source file) into a DECB binary:

```bat
lwasm robotnightmare.asm --6809 --6800compat --output=ROBOTNIGHTMARE.BIN --format=decb
```

Copy the binary onto a DECB disk image (`rn.dsk`) and run it in CoCo BASIC:

```bat
decb copy -2 -b ROBOTNIGHTMARE.BIN -r rn.dsk,ROBOTNIGHTMARE.BIN
```

In Color BASIC / Disk Extended Color BASIC:
```basic
LOADM"ROBOTNIGHTMARE":EXEC
```
*(You can also use the included `build.bat` script on Windows after adjusting the tool and source paths at the top of the file.)*

---

## Architecture & Source Layout

The codebase is modularized into single-responsibility `.asm` files assembled together via `INCLUDE` directives, with the direct page (`DP`) pinned to `$2600` and program code loaded at `$2700`:

| File(s) | Responsibility |
| :--- | :--- |
| `directpage.asm`, `start.asm`, `end.asm` | `$2600` direct-page variables, main 60 Hz game loop (`Start` / `MainLoop`), and program entry vector |
| `screen.asm`, `interrupts.asm`, `addressoffset.asm` | `SG12` (`64×96` 8-color) video setup, SAM double-buffered page flipping (`$0E00` & `$1A00`), and `$010D` VSYNC IRQ handler |
| `man.asm`, `bot.asm`, `monster.asm`, `bullet.asm` | Player, 4 patrol robots, Snake & Blob hazards, bullet physics, sprite rendering, and hitbox collisions |
| `ammobox.asm`, `trapdoor.asm`, `objects.asm` | Timed ammo box spawns, level-exit trap door, and shared sprite/direction constants |
| `maze.asm`, `intersection.asm`, `move.asm`, `calculatedistance.asm` | 4 maze layouts, sorted coordinate tables, `O(log n)` binary-search wall/intersection queries (`IsWall`, `IsIntersection`), and 8.8 fixed-point velocity tables |
| `level.asm`, `init.asm`, `title.asm` | 20-level progression table (`Levels`), level transitions/maze flash effects, and animated title/attract screens |
| `score.asm`, `numbers.asm`, `letters.asm` | 6-digit BCD scoring (`DAA`), custom `2×5` digit and `3×5` font renderers, high-score name entry, and track 17 / sector 18 disk save/load (`$C004` / `$C006`) |
| `sound.asm`, `input.asm`, `random.asm` | Priority-queued 6-bit DAC (`$FF20`) sound effects, PIA keyboard matrix & ROM joystick input, and 8-bit PRNG |

### Technical Highlights
- **Tear-Free Double Buffering:** Renders each frame to an off-screen `$0C00`-byte buffer (`$0E00` or `$1A00`) and programs the SAM video address registers (`$FFC6–$FFD3`) inside the 60 Hz VSYNC interrupt (`StartIrq`).
- **8.8 Fixed-Point Sub-Pixel Movement:** Entity coordinates (`Xpos`, `Ypos`) use a 16-bit word where the MSB is the screen coordinate and the LSB is fractional sub-pixel velocity, allowing smooth speed tuning across the player, robots, monsters, and bullets.
- **Binary-Search Spatial Queries:** Both maze wall coordinates (`Maze1`–`Maze4`) and the 63-node navigation grid (`Intersections`) are stored in sorted tables, allowing `IsWall` and `IsIntersection` to resolve lookups via fast binary search.
- **Persistent Top-3 High Scores:** Automatically reads and writes the top 3 scores and 6-character player names directly to **Drive 0, Track 17, Sector 18** via the DECB `DSKCON` vector (`[$C004]`).
