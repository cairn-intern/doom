@[has_globals]
module core

__global detail_level = 0
__global screenblocks = 0
__global mouse_sensitivity = 5
__global show_messages = 1
__global inhelpscreens = false
__global quick_save_slot = -1
__global message_to_print = 0
__global message_string = ''
__global message_needs_input = false
__global save_string_enter = 0
__global save_slot = 0
__global save_char_index = 0
__global menu_ticks = 0

pub fn m_responder(ev &Event) bool {
	if !menuactive {
		return false
	}
	if ev.typ != .keydown {
		return false
	}
	match ev.data1 {
		key_escape, key_backspace {
			if render_menu_screen != .main {
				render_menu_back()
			} else if players[consoleplayer].mo != unsafe { nil } {
				// Back to the game, if there is one to go back to.
				m_close_control_panel()
			}
			return true
		}
		key_uparrow {
			render_menu_move(-1)
			return true
		}
		key_downarrow {
			render_menu_move(1)
			return true
		}
		key_enter, int(` `) {
			render_menu_activate()
			return true
		}
		else {
			return false
		}
	}
}

pub fn m_ticker() {
	menu_ticks++
}
pub fn m_drawer() {}
pub fn m_init() {
	menuactive = false
	menu_ticks = 0
	paused = false
}

// Opens the main menu over the game and pauses it, keeping the frozen game
// view behind the menu as Doom does.
pub fn m_start_control_panel() {
	paused = true
	mut wad := get_iwad() or {
		paused = false
		return
	}
	menu_over_game = gamestate == .level && consoleplayer >= 0 && consoleplayer < players.len
		&& players[consoleplayer].mo != unsafe { nil }
	rt_menu_over_game = menu_over_game && rt_enabled && rt_display_ready
		&& rt_display.len == rt_width * rt_height * 4
	if rt_menu_over_game {
		rt_menu_backdrop = rt_display.clone()
		menu_backdrop2d = []u8{}
	} else if menu_over_game && i_video_buffer.len == screenwidth * screenheight {
		menu_backdrop2d = i_video_buffer.clone()
		rt_menu_backdrop = []u8{}
	} else {
		menu_backdrop2d = []u8{}
		rt_menu_backdrop = []u8{}
	}
	render_menu_set(mut wad, .main)
}

pub fn m_close_control_panel() {
	menuactive = false
	paused = false
	render_show_menu = false
	menu_over_game = false
	rt_menu_over_game = false
}
