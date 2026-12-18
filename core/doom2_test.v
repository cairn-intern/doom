module core

import os

// Doom II: story screens between maps, the ending cast, and the Doom II IWAD
// when it is present.

fn doom2_test_start(wad_name string) bool {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', wad_name)
	if !os.is_file(wad_path) {
		return false
	}
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	d_handle_game_action()
	advancedemo = false
	demosequence = -1
	return true
}

fn doom2_test_tic(buttons u8) {
	netcmds[0] = TicCmd{}
	netcmds[0].buttons = buttons
	d_handle_game_action()
	loop_interface.run_tic(netcmds, playeringame)
	gametic++
}

fn doom2_menu_key(key int) {
	ev := Event{
		typ:   .keydown
		data1: key
	}
	if !m_responder(&ev) {
		_ = g_responder(&ev)
	}
}

fn test_doom2_goes_straight_to_the_skill_menu() {
	if !doom2_test_start('freedoom2.wad') {
		return
	}
	doom2_menu_key(key_escape)
	assert menuactive && render_menu_screen == .main
	doom2_menu_key(key_enter) // New Game
	assert render_menu_screen == .skill
	assert render_menu_items.len == 5
	assert render_menu_item == 2 // Hurt Me Plenty
	doom2_menu_key(key_enter)
	assert !menuactive
	d_handle_game_action()
	assert gameskill == 2
	assert gameepisode == 1 && gamemap == 1
	assert players[0].mo != unsafe { nil }
}

fn test_doom2_story_screen_then_next_map() {
	if !doom2_test_start('freedoom2.wad') {
		return
	}
	g_init_new(2, 1, 6)
	assert gamestate == .level && gamemap == 6
	g_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	assert wminfo.partime == 150 * ticrate // MAP06 par
	render_tick_frame()
	g_world_done()
	d_handle_game_action()
	assert gamestate == .finale && finale_stage == .text
	assert finaleflat == 'SLIME16'
	assert finaletext.starts_with('YOU HAVE ENTERED DEEPLY')
	render_tick_frame()
	// A button skips the screen once 50 tics have passed.
	for _ in 0 .. 45 {
		doom2_test_tic(u8(bt_use))
	}
	assert gamestate == .finale && gamemap == 6
	for _ in 0 .. 20 {
		doom2_test_tic(u8(bt_use))
	}
	assert gamestate == .level
	assert gamemap == 7 && players[0].mo != unsafe { nil }
}

fn test_doom2_secret_maps_get_their_story_screens() {
	if !doom2_test_start('freedoom2.wad') {
		return
	}
	g_init_new(2, 1, 15)
	g_secret_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	g_world_done()
	d_handle_game_action()
	assert gamestate == .finale
	assert finaleflat == 'RROCK13'
	assert finaletext.starts_with('CONGRATULATIONS, YOU\'VE FOUND THE SECRET')
	for _ in 0 .. 60 {
		doom2_test_tic(u8(bt_use))
	}
	assert gamestate == .level && gamemap == 31
	// The super secret exit leads to MAP32 through its own screen.
	g_secret_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	g_world_done()
	d_handle_game_action()
	assert gamestate == .finale
	assert finaleflat == 'RROCK19'
	assert finaletext.starts_with('CONGRATULATIONS, YOU\'VE FOUND THE')
	for _ in 0 .. 60 {
		doom2_test_tic(u8(bt_use))
	}
	assert gamestate == .level && gamemap == 32
	// And MAP31's regular exit has no story screen.
	g_init_new(2, 1, 31)
	g_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	g_world_done()
	d_handle_game_action()
	assert gamestate == .level && gamemap == 16
}

fn test_doom2_ending_text_then_cast() {
	if !doom2_test_start('freedoom2.wad') {
		return
	}
	g_init_new(2, 1, 30)
	g_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	g_world_done()
	d_handle_game_action()
	assert gamestate == .finale && finale_stage == .text
	assert finaleflat == 'RROCK17'
	assert finaletext.starts_with('THE HORRENDOUS VISAGE')
	for _ in 0 .. 60 {
		doom2_test_tic(u8(bt_use))
	}
	assert gamestate == .finale && finale_stage == .cast
	assert castnum == 0
	assert mus_current == 'D_EVIL'
	render_tick_frame()
	// A key press kills the monster on show, and the next one follows.
	ev := Event{
		typ:   .keydown
		data1: key_enter
	}
	assert g_responder(&ev)
	assert castdeath
	for _ in 0 .. 400 {
		doom2_test_tic(0)
		if castnum == 1 {
			break
		}
	}
	assert castnum == 1 && !castdeath
	render_tick_frame()
}

// The real Doom II IWAD is not redistributable, so only check it when it is
// in wads/.
fn test_doom2_iwad_ending_and_cast() {
	if !doom2_test_start('doom2.wad') {
		return
	}
	g_init_new(2, 1, 30)
	g_exit_level()
	doom2_test_tic(0)
	assert gamestate == .intermission
	g_world_done()
	d_handle_game_action()
	assert gamestate == .finale && finale_stage == .text
	assert finaleflat == 'RROCK17'
	assert finaletext.starts_with('THE HORRENDOUS VISAGE')
	render_tick_frame()
	for _ in 0 .. 60 {
		doom2_test_tic(u8(bt_use))
	}
	assert finale_stage == .cast && castnum == 0
	assert mus_current == 'D_EVIL'
	render_tick_frame()
	mut lit := false
	for b in i_video_buffer {
		if b != 0 {
			lit = true
			break
		}
	}
	assert lit
}
