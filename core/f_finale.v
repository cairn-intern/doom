@[has_globals]
module core

pub enum FinaleStage {
	text
	artscreen
	cast
}

__global finale_stage = FinaleStage.text
__global finale_count = u32(0)

pub const textspeed = 3
pub const textwait = 250

pub fn f_responder(ev &Event) bool {
	_ = ev
	return false
}

pub fn f_ticker() {
	finale_count++
	// Minimal finale: a line of text, then back to the main menu.
	if finale_count > u32(textwait * 4) {
		set_game_state(.demoscreen)
		finale_count = 0
		players[consoleplayer].mo = unsafe { nil }
		m_start_control_panel()
	}
}

pub fn f_drawer() {
	v_clear_screen(0)
	text := 'You have finished the episode.'
	hu_draw_text((screenwidth - hu_text_width(text)) / 2, 90, text)
}
pub fn f_start_finale() {
	s_change_music(if gamemode == .commercial { int(MusicEnum.mus_read_m) } else { int(MusicEnum.mus_victor) }, 1)
	set_game_state(.finale)
	finale_stage = .text
	finale_count = 0
	set_game_action(.nothing)
}
