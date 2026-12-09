@[has_globals]
module core

// The automap: an overhead line drawing of the parts of the level seen so
// far, centred on the player. Tab opens and closes it.

pub const am_msgheader = int(`a`) * 16777216 + int(`m`) * 65536
pub const am_msgentered = am_msgheader + int(`e`) * 256
pub const am_msgexited = am_msgheader + int(`x`) * 256

const am_wall_color = 176 // red: one sided
const am_floor_color = 64 // brown: floor height changes
const am_ceiling_color = 231 // yellow: ceiling height changes
const am_seen_color = 96 // grey: everything else, with the computer map
const am_player_color = 209 // white
const am_min_scale = 2
const am_max_scale = 32

__global cheat_amap = CheatSeq{}
// Map units per screen pixel.
__global am_scale = 8

pub fn am_responder(ev &Event) bool {
	if ev.typ != .keydown || gamestate != .level {
		return false
	}
	if ev.data1 == key_tab {
		automapactive = !automapactive
		return true
	}
	if !automapactive {
		return false
	}
	if ev.data1 == key_equals && am_scale > am_min_scale {
		am_scale /= 2
		return true
	}
	if ev.data1 == key_minus && am_scale < am_max_scale {
		am_scale *= 2
		return true
	}
	return false
}

pub fn am_ticker() {}

pub fn am_stop() {
	automapactive = false
}

// Draws a line in screen pixels, clipped to the view above the status bar.
fn am_draw_line(x0 int, y0 int, x1 int, y1 int, color u8) {
	// Wholly off one side: nothing to draw.
	if (x0 < 0 && x1 < 0) || (x0 >= screenwidth && x1 >= screenwidth) || (y0 < 0 && y1 < 0)
		|| (y0 >= r_viewheight && y1 >= r_viewheight) {
		return
	}
	mut buf := v_buffer()
	dx := if x1 > x0 { x1 - x0 } else { x0 - x1 }
	dy := if y1 > y0 { y1 - y0 } else { y0 - y1 }
	// Lines running far off screen are not worth walking pixel by pixel.
	if dx + dy > 4 * (screenwidth + screenheight) {
		return
	}
	sx := if x0 < x1 { 1 } else { -1 }
	sy := if y0 < y1 { 1 } else { -1 }
	mut err := dx - dy
	mut x := x0
	mut y := y0
	for {
		if x >= 0 && x < screenwidth && y >= 0 && y < r_viewheight {
			buf[y * screenwidth + x] = color
		}
		if x == x1 && y == y1 {
			break
		}
		e2 := 2 * err
		if e2 > -dy {
			err -= dy
			x += sx
		}
		if e2 < dx {
			err += dx
			y += sy
		}
	}
}

// Screen position of a map point with the player at the centre.
fn am_to_screen(x Fixed, y Fixed, cx Fixed, cy Fixed) (int, int) {
	px := screenwidth / 2 + int((x - cx) >> frac_bits) / am_scale
	py := r_viewheight / 2 - int((y - cy) >> frac_bits) / am_scale
	return px, py
}

pub fn am_drawer() {
	if consoleplayer < 0 || consoleplayer >= players.len || players[consoleplayer].mo == unsafe { nil } {
		return
	}
	p := players[consoleplayer]
	cx := p.mo.x
	cy := p.mo.y
	mut buf := v_buffer()
	for i in 0 .. r_viewheight * screenwidth {
		buf[i] = 0
	}
	allmap := p.powers[int(PowerType.allmap)] != 0
	for i in 0 .. numlines {
		line := unsafe { &lines[i] }
		flags := int(line.flags)
		seen := flags & ml_mapped != 0
		if !seen && !allmap {
			continue
		}
		if flags & ml_dontdraw != 0 {
			continue
		}
		mut color := u8(am_seen_color)
		if seen {
			if line.backsector == unsafe { nil } || flags & ml_secret != 0 {
				color = am_wall_color
			} else if line.backsector.floorheight != line.frontsector.floorheight {
				color = am_floor_color
			} else if line.backsector.ceilingheight != line.frontsector.ceilingheight {
				color = am_ceiling_color
			} else if !allmap {
				continue
			}
		}
		x0, y0 := am_to_screen(line.v1.x, line.v1.y, cx, cy)
		x1, y1 := am_to_screen(line.v2.x, line.v2.y, cx, cy)
		am_draw_line(x0, y0, x1, y1, color)
	}
	// The player: an arrow pointing the way they face.
	fine := p.mo.angle >> angletofineshift
	len := Fixed(16 * frac_unit)
	tipx := cx + fixed_mul(len, finecosine[fine])
	tipy := cy + fixed_mul(len, finesine[fine])
	tailx := cx - fixed_mul(len, finecosine[fine])
	taily := cy - fixed_mul(len, finesine[fine])
	tx, ty := am_to_screen(tipx, tipy, cx, cy)
	bx, by := am_to_screen(tailx, taily, cx, cy)
	am_draw_line(bx, by, tx, ty, am_player_color)
	for side in [u32(ang90 + ang45), u32(ang180 + ang45)] {
		wing := (p.mo.angle + side) >> angletofineshift
		half := Fixed(len / 2)
		wx, wy := am_to_screen(tipx + fixed_mul(half, finecosine[wing]), tipy +
			fixed_mul(half, finesine[wing]), cx, cy)
		am_draw_line(tx, ty, wx, wy, am_player_color)
	}
}
