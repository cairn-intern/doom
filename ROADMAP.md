# Roadmap

Status as of 2026-12-02, checked by building with V 0.5.2 and running the tests and headless frames on `doom1.wad`. This file lists only what the code does. "Tested" below means an automated test in `core/` covers it. Nothing here has had a long play session in a window yet, so expect bugs the tests do not reach.

## Works

- WAD reading: directory, lump lookup by name, extraction
- Map loading: vertexes, linedefs, sidedefs, sectors, segs, subsectors, nodes, blockmap, reject
- Rendering of walls, floors, ceilings and sky through the BSP, textured and with distance lighting
- Sprites: monsters, items, decorations and projectiles, with the 8 viewing angles, clipped against walls, spectre fuzz, full-bright frames (tested)
- See-through middle textures (grates, railings, bars)
- Animated flats and wall textures, scrolling walls
- Window, keyboard and mouse input, headless frame output, 35 tics a second whatever the display rate
- Controller input on Linux
- The thing, state and sprite tables for every Doom and Doom II thing
- Map object thinking: momentum, friction, gravity, missiles, states, nightmare respawn
- Collision: things against walls and each other, steps and drops, sliding along walls
- Monster AI for all Doom and Doom II monsters: waking on sight and sound, chasing, melee and missile attacks, pain, death, infighting, the arch-vile, pain elemental and boss brain (waking and attacking tested on E1M1)
- All nine weapons with Doom's frame timings: raise and lower, ammo, hitscan, rockets, plasma, BFG, chainsaw, berserk (pistol tested)
- Damage, armor, death, barrels and splash damage (tested)
- Item pickup: health, armor, ammo, weapons, keys, powerups (tested)
- Doors, locked doors, lifts, floors, stairs, crushers, ceilings, the donut, light effects, switches and buttons, teleporters, walk, use and shoot triggers (manual door tested)
- Damaging floors, secret sectors, exits and secret exits
- Level flow: exit, tally screen, next map, secret map routing, restart on death (tested)
- Every map of `doom1.wad`, `freedoom1.wad` and `freedoom2.wad` loads and survives 30 seconds of walking, shooting and use (tested)
- Status bar with ammo, health, armor, weapon slots, keys, ammo table and a face that reacts
- Screen tints for damage, pickups, berserk and the radiation suit
- HUD messages (tested)
- Automap of the walls seen so far, with zoom (tested)
- Main menu over the game, pausing it: new game, load, save, options, quit
- Sound effects with distance fade and stereo panning
- Music: MUS (Doom) and MIDI (Freedoom) songs for levels, the tally and the finale, played by an FM synth with the WAD's GENMIDI instruments (tested)

## Partial

- Save and load: a save keeps the level, skill and the player's kit, and loading restarts that level with it. Positions, monsters and opened doors are not saved (tested for what it does)
- Tally screen: kills, items, secrets and time over the episode map, without the animated map or par times
- Finale: a line of text, then the main menu
- Face: health, pain, god mode and glancing. No turning toward the attacker and no grin on a weapon pickup
- Menu: the skill and episode choices are skipped. New game starts E1M1 on Hurt Me Plenty
- Invisibility: monsters aim badly at a partly invisible player, but the player's own weapon is drawn solid
- Controller: Linux only

## Missing

- Demo recording and playback
- Networking and deathmatch
- Cheat codes
- DeHackEd
- Player color translation for multiplayer sprites

## Plan

1. Play through the shareware episode in a window and fix what turns up.
2. Full save and load: things, sectors, lines and movers.
3. Skill and episode menus, the animated tally screen, the real finale.
4. Restructure into idiomatic V: state in structs instead of globals, no raw pointers, so that it builds without `-enable-globals`.
5. Demos.
