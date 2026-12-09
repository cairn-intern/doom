module core

import os

// Saved games hold the whole level: after loading, the game goes on exactly
// as it would have without the save.

fn saveg_start(wad_name string) {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', wad_name)
	assert os.is_file(wad_path), 'missing ${wad_path}'
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	d_handle_game_action()
}

// Walks, turns, fires and presses use in a fixed pattern, from tic `from`.
fn saveg_play(from int, n int) {
	for i in from .. from + n {
		netcmds[0] = TicCmd{}
		netcmds[0].forwardmove = if (i / 70) % 3 == 2 { i8(-25) } else { i8(50) }
		netcmds[0].angleturn = if (i / 50) % 4 == 1 { i16(700) } else { i16(0) }
		if (i / 30) % 2 == 0 {
			netcmds[0].buttons |= u8(bt_attack)
		}
		if i % 20 == 0 {
			netcmds[0].buttons |= u8(bt_use)
		}
		loop_interface.run_tic(netcmds, playeringame)
		gametic++
	}
}

// Everything that decides how the game goes on, as text.
fn saveg_world() string {
	mut s := []string{}
	s << 'tic ${leveltime} rnd ${prndindex} state ${gamestate} map ${gamemap}'
	p := players[0]
	s << 'player ${p.health} ${p.armorpoints} ${p.readyweapon} ${p.pendingweapon} ${p.ammo} ${p.weaponowned} ${p.killcount} ${p.itemcount} ${p.viewz} ${p.playerstate}'
	for i, m in mobjs {
		if m.removed {
			continue
		}
		s << 'mobj ${i} ${m.typ} ${m.x} ${m.y} ${m.z} ${m.angle} ${m.momx} ${m.momy} ${m.momz} ${m.health} ${save_state_index(m.state)} ${m.tics} ${m.flags} ${m.movedir} ${m.movecount} ${m.threshold}'
	}
	for sec in sectors {
		s << 'sector ${sec.floorheight} ${sec.ceilingheight} ${sec.lightlevel} ${sec.special} ${sec.specialdata != unsafe { nil }}'
	}
	s << 'specials ${specials.len} buttons ${buttonlist.len}'
	return s.join('\n')
}

fn saveg_path() string {
	return os.join_path(os.temp_dir(), 'vdoom_saveg_test_${os.getpid()}.dsg')
}

fn saveg_round_trip(wad_name string, before int, after int) {
	saveg_start(wad_name)
	saveg_play(0, before)
	path := saveg_path()
	defer {
		os.rm(path) or {}
	}
	g_save_game_to(path, 'round trip')
	assert p_save_description(path) == 'round trip'
	saveg_play(before, after)
	want := saveg_world()
	// A fresh game, then the save, then the same tics.
	g_init_new(0, 1, 1)
	g_load_game(path)
	saveg_play(before, after)
	got := saveg_world()
	if got != want {
		wl := want.split('\n')
		gl := got.split('\n')
		for i in 0 .. wl.len {
			if i >= gl.len || wl[i] != gl[i] {
				eprintln('first difference at line ${i}:\n want ${wl[i]}\n got  ${gl[i] or { '' }}')
				break
			}
		}
	}
	assert got == want
}

fn test_save_round_trip_shareware() {
	saveg_round_trip('doom1.wad', 35 * 20, 35 * 20)
}

fn test_save_round_trip_freedoom() {
	saveg_round_trip('freedoom2.wad', 35 * 15, 35 * 20)
}

// A save keeps opened doors, moved things and the kit.
fn test_save_keeps_the_level() {
	saveg_start('doom1.wad')
	saveg_play(0, 35 * 10)
	path := saveg_path()
	defer {
		os.rm(path) or {}
	}
	players[0].health = 63
	players[0].mo.health = 63
	players[0].weaponowned[int(WeaponType.shotgun)] = 1
	players[0].ammo[int(AmmoType.shell)] = 12
	x, y := players[0].mo.x, players[0].mo.y
	things := saveg_world()
	g_save_game_to(path, 'kit')
	g_init_new(2, 1, 1)
	assert players[0].health == 100
	g_load_game(path)
	assert gamestate == .level && gamemap == 1
	assert players[0].health == 63 && players[0].mo.health == 63
	assert players[0].weaponowned[int(WeaponType.shotgun)] == 1
	assert players[0].ammo[int(AmmoType.shell)] == 12
	assert players[0].mo.x == x && players[0].mo.y == y
	assert voidptr(players[0].mo.player) == unsafe { voidptr(&players[0]) }
	assert saveg_world() == things
}

// Files that are not saves, or are cut short, are refused and leave the
// game alone.
fn test_bad_saves_are_refused() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	path := saveg_path()
	defer {
		os.rm(path) or {}
	}
	before := saveg_world()
	os.write_file(path, ' Doom V Save Game\nmap=3\n') or { panic(err) }
	g_load_game(path)
	assert saveg_world() == before
	assert p_save_description(path) == ''
	g_save_game_to(path, 'whole')
	data := os.read_bytes(path) or { panic(err) }
	// Cut short: refused, and the game in progress comes back as it was.
	saveg_play(35, 35 * 5)
	playing := saveg_world()
	os.write_file_array(path, data[..data.len / 2]) or { panic(err) }
	g_load_game(path)
	assert players[0].message.starts_with('Cannot load that save')
	assert saveg_world() == playing
	assert players[0].mo != unsafe { nil }
	assert voidptr(players[0].mo.player) == unsafe { voidptr(&players[0]) }
	// And it still plays on.
	saveg_play(35 * 6, 35)
	assert leveltime > 0
}

fn test_save_names_the_map_and_time() {
	saveg_start('doom1.wad')
	saveg_play(0, 35 * 65)
	assert g_save_description() == 'E1M1 1:05'
}

// A save whose first thing has a sprite number past the sprite table is
// refused, not loaded to be drawn.
fn test_bad_sprite_number_is_refused() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	mut data := p_save_game('sprite')
	// The first thing's sprite follows its x, y, z and angle.
	at := saveg_first_mobj_offset(data) + 4 * 4
	data[at] = 0xff
	data[at + 1] = 0xff
	p_load_game(data) or {
		assert err.msg().contains('damaged')
		return
	}
	assert false, 'a bad sprite number loaded'
}

// Where the first thing starts in a save, found by reading up to it.
fn saveg_first_mobj_offset(data []u8) int {
	mut r := SaveReader{
		buf: data
		pos: save_magic.len
	}
	_ = r.text()
	for _ in 0 .. 9 {
		_ = r.int()
	}
	ns := r.int()
	r.pos += ns * (8 * 4 + 1)
	nl := r.int()
	r.pos += nl * 3 * 4
	nsd := r.int()
	r.pos += nsd * 5 * 4
	_ = r.int() // things
	return r.pos
}

// A save that cannot be written leaves the slot's old save whole.
fn test_failed_save_keeps_the_old_one() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	path := saveg_path()
	defer {
		os.rm(path) or {}
		os.rmdir(path + '.tmp') or {}
	}
	g_save_game_to(path, 'old')
	old := os.read_bytes(path) or { panic(err) }
	// Something in the way of the new file makes the write fail.
	os.mkdir(path + '.tmp') or { panic(err) }
	saveg_play(35, 35)
	g_save_game_to(path, 'new')
	assert os.read_bytes(path) or { panic(err) } == old
}

// The menus tell an empty slot from one holding a file they cannot read,
// such as a save from before this format.
fn test_slot_labels() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	dir := os.join_path(os.temp_dir(), 'vdoom_slots_${os.getpid()}')
	save_dir = dir
	defer {
		save_dir = ''
		os.rmdir_all(dir) or {}
	}
	g_save_game(0, 'E1M1 0:01')
	os.write_file(g_save_slot_path(1), ' Doom V Save Game\nmap=3\n') or { panic(err) }
	assert g_save_slot_label(0) == 'E1M1 0:01'
	assert g_save_slot_label(1) == 'UNREADABLE SAVE'
	assert g_save_slot_label(2) == 'EMPTY SLOT'
}

// A boss brain target that has been removed does not spoil the save.
fn test_removed_brain_target_still_loads() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	spot := p_spawn_mobj(players[0].mo.x, players[0].mo.y, 0, .mt_bosstarget)
	braintargets.clear()
	braintargets << spot
	p_remove_mobj(spot)
	p_load_game(p_save_game('brain')) or { assert false, err.msg() }
	assert braintargets.len == 0
}

// Things and specials run in the order they were made, and a load keeps it,
// so a thing made after a light still runs after it.
fn test_load_keeps_the_run_order() {
	saveg_start('doom1.wad')
	saveg_play(0, 35)
	p_spawn_mobj(players[0].mo.x, players[0].mo.y, 0, .mt_possessed)
	p_spawn_light_flash(mut sectors[0])
	want := saveg_run_order()
	assert want.contains('sm'), want
	p_load_game(p_save_game('order')) or { assert false, err.msg() }
	assert saveg_run_order() == want
}

// Thing and special kinds, m and s, in the order they run.
fn saveg_run_order() string {
	mut s := ''
	mut i := 0
	mut j := 0
	for i < mobjs.len || j < specials.len {
		if j >= specials.len || (i < mobjs.len && mobjs[i].seq < specials[j].seq) {
			if !mobjs[i].removed {
				s += 'm'
			}
			i++
		} else {
			if !specials[j].removed {
				s += 's'
			}
			j++
		}
	}
	return s
}
