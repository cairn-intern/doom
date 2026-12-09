# Roadmap

Status as of 2026-12-09, checked by building with V 0.5.3 and running the tests on `doom1.wad`, `freedoom1.wad` and `freedoom2.wad`. This file lists only what the code does. "Tested" below means an automated test in `core/` covers it. Nothing here has had a long play session in a window yet, so expect bugs the tests do not reach.

## Works

- WAD reading: directory, lump lookup by name, extraction
- Map loading: vertexes, linedefs, sidedefs, sectors, segs, subsectors, nodes, blockmap, reject
- Rendering of walls, floors, ceilings and sky through the BSP, textured and with distance lighting
- Sprites: monsters, items, decorations and projectiles, with the 8 viewing angles, clipped against walls, spectre fuzz, full-bright frames (tested)
- See-through middle textures (grates, railings, bars)
- Animated flats and wall textures, scrolling walls
- Window, keyboard and mouse input, headless frame output, 35 tics a second whatever the display rate
- Controller on Linux: moving, turning, firing, use, weapons, the menus and the automap (tested)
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
- Main menu over the game, pausing it: new game with the episode and skill menus, load, save, options, quit (tested)
- Save and load: the whole level, its things and their links, movers, lights, switches and the player, so a loaded game goes on exactly as it would have (tested)
- Sound effects with distance fade and stereo panning
- Music: MUS (Doom) and MIDI (Freedoom) songs for levels, the tally and the finale, played by an FM synth with the WAD's GENMIDI instruments (tested)
- Demos: record and play in the Doom 1.9 format, with --record, --playdemo and --timedemo, and the title screen loop of pages and the IWAD's demos; a recorded demo plays back to the same game (tested)

## Partial

- Tally screen: kills, items, secrets and time over the episode map, without the animated map or par times
- Finale: a line of text, then the main menu
- Face: health, pain, god mode and glancing. No turning toward the attacker and no grin on a weapon pickup
- Invisibility: monsters aim badly at a partly invisible player, but the player's own weapon is drawn solid
- Controller: Linux only
- Demo sync: the IWADs' demos play to their end but drift out of step with the original game, which this engine does not yet play bit for bit

## Missing

- Networking and deathmatch
- Cheat codes
- DeHackEd
- Player color translation for multiplayer sprites

## Plan

1. Play through the shareware episode in a window and fix what turns up.
2. The animated tally screen and the real finale.
3. Restructure into idiomatic V: state in structs instead of globals, no raw pointers, so that it builds without `-enable-globals`.
4. Play exactly as the original does, so the IWADs' demos stay in step: compare tic by tic against id's source and fix each difference.
