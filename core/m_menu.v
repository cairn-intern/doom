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

// Opens the main menu over the game and pauses it.
pub fn m_start_control_panel() {
	paused = true
	mut wad := get_iwad() or {
		paused = false
		return
	}
	render_menu_set(mut wad, .main)
}

pub fn m_close_control_panel() {
	menuactive = false
	paused = false
	render_show_menu = false
}
