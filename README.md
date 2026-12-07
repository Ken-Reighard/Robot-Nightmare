# Robot Nightmare

A fast-paced arcade maze shooter written in **Motorola 6809 assembly language** for the **TRS-80 Color Computer (CoCo 1, 2, and 3)**.

Navigate a shifting 4-maze rotation while battling waves of patrol robots, two-headed shooters, and maze hazards to unlock the exit trap door—complete with double-buffered `SG12` semi-graphics, 6-bit DAC sound effects, and disk-based high score persistence.

* **Author:** Ken Reighard
* **Version:** 1.0 (August 2022)
* **Target Hardware:** TRS-80 Color Computer (6809 CPU, 32K+ RAM, Disk Extended Color BASIC for high-score saving)

---

## Features & Technical Highlights

* **Graphics Mode:** `SG12` Semi-Graphics (`64 × 96` resolution, 8 colors) with VSYNC-synchronized double buffering (`$0E00` and `$1A00`).
* **8.8 Fixed-Point Sub-Pixel Movement:** Entity coordinates (`Xpos`, `Ypos`) use 16-bit fixed-point words where the MSB is the screen coordinate and the LSB is fractional sub-pixel velocity for smooth speed tuning across the player, robots, hazards, and bullets.
* **Binary-Search Spatial Queries:** Both maze wall coordinates (`Maze1`–`Maze4`) and the 63-node navigation grid (`Intersections`) are stored in sorted tables, allowing `IsWall` and `IsIntersection` to resolve lookups via fast `O(log n)` binary search.
* **Physics & Progression:** 6-digit BCD scoring (`daa`), extra lives awarded when defeating 800-point green robots (up to 9 lives), 20 escalating levels, and an **Invisible Maze Mode** starting at **Level 21**.
* **Persistent High Scores:** Automatically reads and writes the top 3 high scores and 6-character player names directly to Drive 0, Track 17, Sector 18 (`rn.dsk`) via the DECB `DSKCON` vector (`[$C004]`).

---

## Controls

### Title Screen
* **Fire Button:** Start a **Joystick** game
* **`Spacebar`:** Start a **Keyboard** game
* **`1`:** Start at **Level 1** *(default)*
* **`2`:** Start at **Level 6**
* **`3`:** Start at **Level 11**
* **`4`:** Start at **Level 16**
* **`5`:** Enable **Invisible Maze** mode
* **`6` / `7`:** Disable **Invisible Maze** mode

### In-Game & High Score Entry Controls

| Action | Joystick | Keyboard |
| :--- | :--- | :--- |
| **Move** | Left Joystick | Arrow Keys (`Up`, `Down`, `Left`, `Right`) |
| **Fire** | Fire Button | `Spacebar` |
| **High Score Entry** | Joystick Directions + Fire Button | `Up` / `Down` to cycle `A–Z` & Space, `Left` / `Right` to move cursor, `Spacebar` to submit |

---

## Scoring, Enemies & Hazards

| Target / Event | Effect / Points |
| :--- | :--- |
| **Robot (Tier 1)** | +100 |
| **Robot (Tier 2)** | +200 |
| **Robot (Tier 3)** | +400 |
| **Green Robot (Tier 4)** | +800 + **1 Extra Life** *(up to 9 lives)* |
| **Two-Headed Robot** *(later levels)* | Fires forward and backward; later waves use **pursuit AI** across maze intersections |
| **Exit Trap Door** *(spawns at top-center once all required robots are destroyed)* | +`Level × 100` bonus and advances to the next maze |
| **Ammo Box** *(spawns periodically at random intersections)* | +10 bullets *(up to 99)* |
| **Snake** | Temporarily paralyzes the player on contact |
| **Blob** | Steals ammunition on contact |

---

## Building & Assembling from Source

### Prerequisites
1. **[LWTOOLS (`lwasm`)](http://l-w.ca):** Motorola 6809 cross-assembler (`--6809 --6800compat --format=decb`).
2. **[ToolShed (`decb`)](https://sourceforge.net):** Disk image utility to create `rn.dsk` and copy the compiled binary and BASIC files onto it.
3. **CoCo Emulator (Optional for testing):** [MAME](https://mamedev.org), [VCC](https://github.com), or [XRoar](https://6809.org.uk) (or real CoCo hardware via CoCoSDC / DriveWire / floppy).

### Manual Command-Line Assembly
From the source directory, assemble the main source file into a Disk Extended Color BASIC binary:

```bat
lwasm robotnightmare.asm --6809 --list --symbols --6800compat --output=RN.BIN --format=decb --includedir=.
```

### Building the Disk Image (`rn.dsk`)
Use ToolShed (`decb`) to create a standard 35-track single-sided DECB disk image (`rn.dsk`), copy and tokenize the BASIC programs (`RN.BAS` and `ERASEHS.BAS`), and copy the compiled machine-language binary (`RN.BIN`):

```bat
decb dskini -3 rn.dsk
decb copy -0 -t -r RN.BAS rn.dsk,RN.BAS
decb copy -0 -t -r ERASEHS.BAS rn.dsk,ERASEHS.BAS
decb copy -2 -b -r RN.BIN rn.dsk,RN.BIN
```

### Using the Included Windows Build Script (`assem.bat`)
The repository includes `assem.bat`, which assembles the source, writes the game files to `rn.dsk`, and launches the selected emulator:

1. Edit the tool and directory paths at the top of `assem.bat` (`LWTOOLS_PATH`, `TOOLSHED_PATH`, `MAME_PATH` / `VCC_PATH` / `XROAR_PATH`, `DISKETTE_PATH`, and `CODE_PATH`).
2. Run from Command Prompt:
   ```bat
   :: Assemble only
   assem.bat robotnightmare

   :: Assemble, copy to rn.dsk, and launch in MAME (coco, coco2, coco2b, or coco3)
   assem.bat robotnightmare coco2b
   assem.bat robotnightmare coco3 -rgb

   :: Assemble and launch in VCC or XRoar
   assem.bat robotnightmare vcc
   assem.bat robotnightmare xroar
   ```

### Running on Real Hardware or Emulator
With `rn.dsk` mounted in Drive 0 (`DRIVE 0`), run the loader from Disk Extended Color BASIC (or load the binary directly):

```basic
RUN "RN"
```
*(Or load and execute the machine-language binary directly with `LOADM "RN":EXEC`.)*

### Disk & High Score Persistence (`score.asm`)
* **Drive 0 Sector Storage:** `score.asm` reads and writes the top 3 high scores and 6-character player names directly to **Drive 0, Track 17, Sector 18** via the DECB disk I/O vector (`[$C004]`).
* **Resetting High Scores:** Run `RUN "ERASEHS"` from Disk Extended Color BASIC to clear the saved high scores on `rn.dsk`.
* **Drive 0 Requirement:** Make sure a formatted `.dsk` image (such as `rn.dsk`) is mounted in Drive 0 with write-protection disabled before running so high scores can be loaded and saved.

---

## Project Structure

The codebase is modularized into single-responsibility `.asm` files assembled together via `INCLUDE` directives, with the Direct Page (`DP`) pinned to `$2600` and program code loaded at `$2700`:

| File | Description |
| :--- | :--- |
| `assem.bat` | Windows build script to assemble `robotnightmare.asm`, update `rn.dsk`, and launch an emulator |
| `RN.BAS` | Disk Extended Color BASIC loader that displays the loading screen and executes `RN.BIN` (`LOADM"RN":EXEC`) |
| `ERASEHS.BAS` | Disk Extended Color BASIC utility to clear/reset saved high scores on `rn.dsk` |
| `robotnightmare.asm` *(main)* | Master `INCLUDE` file tying all assembly modules together |
| `objects.asm` | Shared sprite, object, and direction constants |
| `directpage.asm` | Direct Page (`$2600`) zero-overhead variables, timers, and state flags |
| `start.asm` | Entry point and main 60 Hz game loop (`Start` / `MainLoop`) |
| `screen.asm` | `SG12` (`64 × 96`, 8-color) video setup and SAM double-buffered page flipping (`$0E00` & `$1A00`) |
| `interrupts.asm` | 60 Hz VSYNC IRQ setup and acknowledgment (`$010D` vector) |
| `addressoffset.asm` | `SG12` screen coordinate-to-address math helpers |
| `man.asm` | Player movement, sprite rendering, paralysis state, and collision handling |
| `bot.asm` | Patrol robot AI, two-headed firing logic, pursuit behavior, and rendering |
| `monster.asm` | Snake (paralysis) and Blob (ammo-stealing) maze hazard logic and rendering |
| `bullet.asm` | Player and robot bullet physics, rendering, and hitbox collision detection |
| `ammobox.asm` | Timed ammo box spawns (`+10` bullets) at random maze intersections |
| `trapdoor.asm` | Level-exit trap door spawning and level completion bonus handling |
| `maze.asm` | 4 maze layouts and sorted wall coordinate tables (`Maze1`–`Maze4`) |
| `intersection.asm` | 63-node navigation grid and `O(log n)` binary-search queries (`IsWall`, `IsIntersection`) |
| `move.asm` | 8.8 fixed-point movement and velocity tables |
| `calculatedistance.asm` | Distance calculation helpers for robot pursuit AI |
| `level.asm` | 20-level progression table (`Levels`) and level transition / maze flash effects |
| `init.asm` | Game and per-level initialization routines |
| `title.asm` | Animated title and attract screens |
| `score.asm` | 6-digit BCD scoring (`daa`), high-score name entry, and Track 17 / Sector 18 disk save/load (`[$C004]`) |
| `numbers.asm` / `letters.asm` | Custom `2×5` digit and `3×5` font renderers |
| `sound.asm` | Priority-queued 6-bit DAC (`$FF20`) sound effect synthesizer |
| `input.asm` | PIA keyboard matrix scanning and ROM joystick input routines |
| `random.asm` | Fast 8-bit pseudo-random number generator |
| `end.asm` | Program `END Start` execution vector |