# DOOM.v

A port of the Doom engine to the [V programming language](https://vlang.io/), written by hand in V. It is a derivative of the GPL Doom source (by way of [crispy-doom](https://github.com/fabiangreffrath/crispy-doom)) and is licensed under the GPL, see [LICENSE](LICENSE).

The repository contains only V. The machine-translated C that upstream [vlang/doom](https://github.com/vlang/doom) ships is not part of this port.

## Status

Playable. The shareware episode runs with monsters, weapons, items, doors, lifts, switches, teleporters, sound effects, music, the automap, the between-level tally, saved games, demos and the title screen loop. Saving and loading keep the whole level. Demos record and play in the Doom 1.9 format, and the demos in the IWADs play exactly as in the original game. Multiplayer is not there. See [ROADMAP.md](ROADMAP.md) for what works and what is missing.

## Layout

```
main.v       entry point and command line
core/        the engine
wads/        doom1.wad (shareware) and Freedoom
```

## Building

You need a current V compiler (tested with V 0.5.3). The only C libraries are the ones V's own `gg` and `sokol.audio` modules use for the window and for sound. On Linux that means the ALSA development headers (`libasound2-dev` on Debian and Ubuntu) next to the usual X11 or Wayland ones.

```
v -enable-globals -o vdoom .
```

Add `-prod` for an optimized build.

## Running

```
./vdoom --window --loop          # title screen and demos in a window; any key for the menu
./vdoom --window --loop --warp 1 3 --skill 4   # straight into E1M3 on Ultra-Violence
./vdoom --window --loop --record mine.lmp     # record a demo of a new game until you quit
./vdoom --window --loop --playdemo mine.lmp   # play a demo (a file or a lump such as DEMO1)
./vdoom --timedemo DEMO1        # headless: play a demo as fast as it goes and print the time
./vdoom                          # headless: writes frames to out/vdoom_frame_*.ppm
./vdoom --help                   # all options
```

Controls: arrows or WASD to move and turn, Shift to run, Alt with left or right to strafe, Ctrl to fire, Space to open doors and press switches, 1 to 8 to pick a weapon, Tab for the automap (`=` and `-` zoom it). Click the window to capture the mouse: it turns, and the left button fires. Escape releases the mouse and opens the menu, which pauses the game.

Controller (Linux only, read from `/dev/input/js*`), laid out as in Doom's PlayStation release: left stick moves and strafes, right stick turns, the d-pad moves and turns, the right trigger fires, the left trigger runs, the bottom face button (Cross or A) is use, the right bumper steps to the next weapon and the left bumper to the previous one. Triangle, or Create, Back or Select, toggles the automap. Options or Start opens and closes the menu, where the d-pad or left stick moves, the bottom face button selects and the right one backs out. Buttons are told apart by what the driver says they are, so PlayStation and Xbox pads both work. It can be plugged in while the game runs.

Saves go to `~/.vdoom/`, eight slots named for the map and the time spent on it. A save holds the whole level as it stands: where you are, every monster and item, opened doors, moving lifts and lights, and everything you carry. Loading it carries on from that moment. Saves from earlier versions of this port, which kept only the kit, are not read and show as UNREADABLE SAVE. A save that turns out damaged is refused with a message, and the game you were playing carries on.

Demos use the Doom 1.9 format. A recording is written when you quit. The demos in the IWADs (Doom 1 shareware, Freedoom 1 and Freedoom 2) play tic for tic as in the original game; the tests check where each one ends against id's released source playing the same demo. Demos recorded with this engine play back exactly in it.

Sound effects and music play in window mode only. Music comes from a built-in FM synth that uses the WAD's own GENMIDI instruments, the way Doom's OPL music sounds, and plays both MUS (Doom) and MIDI (Freedoom) songs.

Without a WAD argument it picks one from `wads/`. To build and run in one step:

```
v -enable-globals -prod run . --window --loop
```

`run_vdoom.sh` does the same with an unoptimized build.

## Tests

```
v -enable-globals test core
```

## References

- [crispy-doom](https://github.com/fabiangreffrath/crispy-doom), the C source this port follows
- [Doom Wiki](https://doomwiki.org/)
