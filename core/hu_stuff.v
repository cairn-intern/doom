@[has_globals]
module core

// Heads-up display: the message line at the top of the screen.

pub const hu_fontstart = int(`!`)
pub const hu_fontend = int(`_`)
pub const hu_fontsize = hu_fontend - hu_fontstart + 1
pub const hu_broadcast = 5
pub const hu_msgx = 0
pub const hu_msgy = 0
pub const hu_msgwidth = 64
pub const hu_msgheight = 1
pub const hu_msgtimeout = 4 * ticrate

__global chat_macros = []string{len: 10}
// The message on screen and the tics it has left.
__global hu_message = ''
__global hu_message_tics = 0

pub fn hu_init() {}

pub fn hu_start() {
	hu_message = ''
	hu_message_tics = 0
}

pub fn hu_responder(ev &Event) bool {
	_ = ev
	return false
}

// Picks up a new message from the player and times out the old one.
pub fn hu_ticker() {
	if hu_message_tics > 0 {
		hu_message_tics--
	}
	if consoleplayer < 0 || consoleplayer >= players.len {
		return
	}
	if players[consoleplayer].message != '' {
		if show_messages != 0 {
			hu_message = players[consoleplayer].message
			hu_message_tics = hu_msgtimeout
		}
		players[consoleplayer].message = ''
	}
}

// Width in pixels of a string in the small red font.
pub fn hu_text_width(text string) int {
	mut w := 0
	for c in text.to_upper() {
		if int(c) < hu_fontstart || int(c) > hu_fontend {
			w += 4
			continue
		}
		img := st_patch('STCFN${int(c):03}') or {
			w += 4
			continue
		}
		w += img.width
	}
	return w
}

// Draws a string in the small red font.
pub fn hu_draw_text(x int, y int, text string) {
	mut cx := x
	for c in text.to_upper() {
		if int(c) < hu_fontstart || int(c) > hu_fontend {
			cx += 4
			continue
		}
		name := 'STCFN${int(c):03}'
		img := st_patch(name) or {
			cx += 4
			continue
		}
		if cx + img.width > screenwidth {
			break
		}
		draw_patch_image(cx, y, img)
		cx += img.width
	}
}

pub fn hu_drawer() {
	if hu_message_tics > 0 {
		hu_draw_text(hu_msgx, hu_msgy, hu_message)
	}
}

pub fn hu_dequeue_chat_char() u8 {
	return 0
}

pub fn hu_erase() {}

fn init() {
	for i in 0 .. chat_macros.len {
		chat_macros[i] = 'macro ${i + 1}'
	}
}
