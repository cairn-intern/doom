module core

import os

// The new game menus: episode (when the WAD has more than one) and skill.

fn menu_game_start(wad_name string) {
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

fn menu_key(key int) {
	ev := Event{
		typ:   .keydown
		data1: key
	}
	if !m_responder(&ev) {
		_ = g_responder(&ev)
	}
}

fn test_one_episode_goes_straight_to_skill() {
	menu_game_start('doom1.wad')
	menu_key(key_escape)
	assert render_menu_screen == .main
	menu_key(key_enter) // New Game
	assert render_menu_screen == .skill
	assert render_menu_item == 2 // Hurt Me Plenty
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter) // Nightmare
	assert !menuactive
	d_handle_game_action()
	assert gameskill == sk_nightmare
	assert respawnmonsters
	assert gameepisode == 1 && gamemap == 1
}

fn test_episode_menu_picks_the_episode() {
	menu_game_start('freedoom1.wad')
	menu_key(key_escape)
	menu_key(key_enter) // New Game
	assert render_menu_screen == .episode
	assert render_menu_items.len == 4
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter) // Episode 3
	assert render_menu_screen == .skill
	// Back returns to the episode menu, then forward again.
	menu_key(key_backspace)
	assert render_menu_screen == .episode
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter)
	menu_key(key_uparrow)
	menu_key(key_uparrow)
	menu_key(key_enter) // I'm Too Young To Die
	d_handle_game_action()
	assert gameskill == 0
	assert gameepisode == 3 && gamemap == 1
	assert players[0].mo != unsafe { nil }
}
