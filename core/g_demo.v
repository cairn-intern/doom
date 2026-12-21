@[has_globals]
module core

import os

// Demos: a recording of the tic commands of a game, played back by running
// the game again on them. The format is Doom 1.9's, so the demos in the
// IWADs play and recorded ones play in other ports: a 13 byte header, then
// four bytes a tic for each player in the game (forward move, side move,
// the high byte of the turn, buttons), then an end marker.

const demo_version = 109
const demo_marker = u8(0x80)
const demo_header_size = 13

__global demobuffer = []u8{}
__global demo_pos = 0
__global demo_record_path = ''
__global defdemoname = ''
// Whether the demo to play is a lump only, as the title loop's are.
__global defdemo_lump_only = false
__global demo_start_ms = i64(0)
__global demo_tics = 0

// The attract loop: title, credits and the IWAD's demos in turn.
__global demosequence = -1
__global pagetic = 0
__global pagename = ''
__global page_screen = []u8{}
__global page_screen_name = ''

// Starts a new game at once and records it to `path`.
pub fn g_record_demo(path string, skill int, episode int, mapnum int) {
	// Replaces any new game already asked for.
	set_game_action(.nothing)
	demo_record_path = path
	ep, mp := d_clamp_episode_map(logical_game_mission(), game_mode(), episode, mapnum)
	g_init_new(skill, ep, mp)
	g_begin_recording()
	demorecording = true
}

// Writes the header for the game just started.
pub fn g_begin_recording() {
	demobuffer = []u8{}
	demobuffer << u8(demo_version)
	demobuffer << u8(gameskill)
	demobuffer << u8(gameepisode)
	demobuffer << u8(gamemap)
	demobuffer << u8(deathmatch)
	demobuffer << u8(if respawnparm { 1 } else { 0 })
	demobuffer << u8(if fastparm { 1 } else { 0 })
	demobuffer << u8(if nomonsters { 1 } else { 0 })
	demobuffer << u8(consoleplayer)
	for i in 0 .. 4 {
		demobuffer << u8(if i < playeringame.len && playeringame[i] { 1 } else { 0 })
	}
}

// Plays a demo once the current tic is done. `name` is a lump such as
// DEMO1, or a file.
pub fn g_defered_play_demo(name string) {
	defdemoname = name
	defdemo_lump_only = false
	set_game_action(.playdemo)
}

// Plays one demo and quits when it ends.
pub fn g_play_demo(name string) {
	singledemo = true
	g_defered_play_demo(name)
}

// Plays one demo as fast as it will go, then reports the time it took.
pub fn g_time_demo(name string) {
	timingdemo = true
	singletics = true
	singledemo = true
	g_defered_play_demo(name)
}

// The bytes of a demo: a file if one is there, else the lump. The title
// loop asks for the lump alone, so a stray DEMO1.lmp in the folder does not
// stand in for the IWAD's.
fn demo_data(name string, lump_only bool) ![]u8 {
	if !lump_only {
		for path in [name, name + '.lmp'] {
			if os.is_file(path) {
				return os.read_bytes(path)!
			}
		}
	}
	wad := get_iwad() or { return error('no IWAD') }
	return wad.read_lump(name.to_upper())!
}

pub fn g_do_play_demo() {
	set_game_action(.nothing)
	data := demo_data(defdemoname, defdemo_lump_only) or {
		println('cannot play demo ${defdemoname}: ${err}')
		demo_failed()
		return
	}
	if data.len < demo_header_size + 1 || data[0] != demo_version {
		v := if data.len > 0 { int(data[0]) } else { -1 }
		println('cannot play demo ${defdemoname}: version ${v}, not ${demo_version}')
		demo_failed()
		return
	}
	skill := int(data[1])
	episode := int(data[2])
	mapnum := int(data[3])
	// Validate the header into locals first: the globals are only
	// replaced once the demo is known to be playable, so a malformed
	// demo cannot leave an out-of-range consoleplayer behind for the
	// next tic to index players[] with.
	new_deathmatch := int(data[4])
	new_respawnparm := data[5] != 0
	new_fastparm := data[6] != 0
	new_nomonsters := data[7] != 0
	new_consoleplayer := int(data[8])
	mut new_playeringame := []bool{len: 4}
	for i in 0 .. 4 {
		new_playeringame[i] = data[9 + i] != 0
	}
	if new_consoleplayer < 0 || new_consoleplayer >= 4 || !new_playeringame[new_consoleplayer] {
		println('cannot play demo ${defdemoname}: no console player')
		demo_failed()
		return
	}
	deathmatch = new_deathmatch
	respawnparm = new_respawnparm
	fastparm = new_fastparm
	nomonsters = new_nomonsters
	consoleplayer = new_consoleplayer
	for i in 0 .. 4 {
		if i < playeringame.len {
			playeringame[i] = new_playeringame[i]
		}
	}
	demobuffer = data.clone()
	demo_pos = demo_header_size
	precache = false
	g_init_new(skill, episode, mapnum)
	precache = true
	usergame = false
	demoplayback = true
	demo_tics = 0
	demo_start_ms = i_get_time_ms()
}

// A demo that cannot be played: on to the next page, or out.
fn demo_failed() {
	if singledemo {
		i_quit()
	}
	d_advance_demo()
}

// Replaces this tic's command with the demo's.
pub fn g_read_demo_ticcmd(mut cmd TicCmd) {
	if demo_pos >= demobuffer.len || demobuffer[demo_pos] == demo_marker {
		// end of demo data stream
		g_check_demo_status()
		return
	}
	if demo_pos + 4 > demobuffer.len {
		g_check_demo_status()
		return
	}
	cmd.forwardmove = i8(demobuffer[demo_pos])
	cmd.sidemove = i8(demobuffer[demo_pos + 1])
	cmd.angleturn = i16(u16(demobuffer[demo_pos + 2]) << 8)
	cmd.buttons = demobuffer[demo_pos + 3]
	demo_pos += 4
}

// Records this tic's command, then plays it back from the recording, so
// the game goes on as the demo will: the turn keeps only its high byte.
pub fn g_write_demo_ticcmd(mut cmd TicCmd) {
	start := demobuffer.len
	// A forward move of -128 is the end marker's byte, so the recording
	// keeps it one short. Normal input stays within -50 to 50.
	demobuffer << u8(if cmd.forwardmove == -128 { i8(-127) } else { cmd.forwardmove })
	demobuffer << u8(cmd.sidemove)
	demobuffer << u8((int(cmd.angleturn) + 128) >> 8)
	demobuffer << cmd.buttons
	demo_pos = start
	g_read_demo_ticcmd(mut cmd)
}

// Called when a demo ends, or the game ends while one is being recorded.
// Returns whether a demo was going.
pub fn g_check_demo_status() bool {
	if timingdemo {
		ms := i_get_time_ms() - demo_start_ms
		println('timed ${demo_tics} gametics in ${ms} ms')
		timingdemo = false
		singletics = false
	}
	if demoplayback {
		demoplayback = false
		deathmatch = 0
		respawnparm = false
		fastparm = false
		nomonsters = false
		consoleplayer = 0
		for i in 1 .. playeringame.len {
			playeringame[i] = false
		}
		if singledemo {
			i_quit()
		}
		d_advance_demo()
		return true
	}
	if demorecording {
		demobuffer << demo_marker
		demorecording = false
		os.write_file_array(demo_record_path, demobuffer) or {
			println('cannot write demo ${demo_record_path}: ${err}')
			return true
		}
		println('demo recorded to ${demo_record_path}')
		return true
	}
	return false
}

// Starts the attract loop from the title page.
pub fn d_start_title() {
	set_game_action(.nothing)
	demosequence = -1
	d_advance_demo()
}

// Moves the attract loop on at the start of the next tic.
pub fn d_advance_demo() {
	advancedemo = true
}

// Counts down the page on show.
pub fn d_page_ticker() {
	pagetic--
	if pagetic < 0 {
		d_advance_demo()
	}
}

// The demos the attract loop plays: three, or four for the Ultimate Doom
// layout with a fourth episode.
fn demo_sequence_length() int {
	return if game_mode() == .retail { 7 } else { 6 }
}

pub fn d_do_advance_demo() {
	players[consoleplayer].playerstate = .live
	advancedemo = false
	usergame = false
	paused = false
	set_game_action(.nothing)
	demosequence = (demosequence + 1) % demo_sequence_length()
	commercial := game_mode() == .commercial
	match demosequence {
		0 {
			pagetic = if commercial { 35 * 11 } else { 170 }
			d_show_page('TITLEPIC')
			s_change_music(if commercial { int(MusicEnum.mus_dm2ttl) } else { int(MusicEnum.mus_intro) },
				0)
		}
		1 {
			d_play_title_demo('DEMO1')
		}
		2 {
			pagetic = 200
			d_show_page('CREDIT')
		}
		3 {
			d_play_title_demo('DEMO2')
		}
		4 {
			if commercial {
				pagetic = 35 * 11
				d_show_page('TITLEPIC')
				s_change_music(int(MusicEnum.mus_dm2ttl), 0)
			} else {
				pagetic = 200
				d_show_page(if game_mode() == .retail { 'CREDIT' } else { 'HELP2' })
			}
		}
		5 {
			d_play_title_demo('DEMO3')
		}
		6 {
			d_play_title_demo('DEMO4')
		}
		else {}
	}
}

fn d_show_page(name string) {
	set_game_state(.demoscreen)
	pagename = name
}

// Draws the page on show, decoded once.
pub fn d_page_drawer() {
	if page_screen_name != pagename {
		page_screen_name = pagename
		page_screen = []u8{}
		mut wad := get_iwad() or { return }
		if wad.has_lump(pagename) {
			page_screen = try_decode_patch_fullscreen(mut wad, pagename, true) or { []u8{} }
		}
	}
	if page_screen.len == screenwidth * screenheight {
		v_draw_raw_screen(page_screen)
	} else {
		v_clear_screen(0)
	}
}

// Runs a demo given on the command line with no window, until it ends and
// quits.
pub fn d_demo_loop() {
	for {
		d_handle_game_action()
		try_run_tics()
		render_tick_frame()
	}
}

// Plays one of the IWAD's demos in the title loop.
fn d_play_title_demo(lump string) {
	g_defered_play_demo(lump)
	defdemo_lump_only = true
}
