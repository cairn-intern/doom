@[has_globals]
module core

// Intermission screen: the tally shown between levels.

// Tics since the tally appeared, and whether a button asked to skip ahead.
__global wi_count = 0
__global wi_skip = false

const wi_min_tics = ticrate
const wi_max_tics = 20 * ticrate

pub fn wi_start() {
	s_change_music(if gamemode == .commercial { int(MusicEnum.mus_dm2int) } else { int(MusicEnum.mus_inter) }, 1)
	wi_count = 0
	wi_skip = false
	set_game_state(.intermission)
}

// A percentage that counts up over the first seconds of the tally.
fn wi_percent(done int, total int) int {
	if total <= 0 {
		return 100
	}
	full := done * 100 / total
	shown := wi_count * 2
	return if shown < full { shown } else { full }
}

pub fn wi_ticker() {
	wi_count++
	if consoleplayer >= 0 && consoleplayer < players.len {
		buttons := int(players[consoleplayer].cmd.buttons)
		if buttons & (bt_attack | bt_use) != 0 && wi_count > wi_min_tics {
			wi_skip = true
		}
	}
	if wi_skip || wi_count > wi_max_tics {
		g_world_done()
	}
}

// Draws the tally over the intermission background.
pub fn wi_drawer() {
	name := if gamemode == .commercial { 'INTERPIC' } else { 'WIMAP${gameepisode - 1}' }
	if _ := st_patch(name) {
		st_draw(name, 0, 0)
	} else {
		v_clear_screen(0)
	}
	p := players[consoleplayer]
	// "Finished" under the name of the level just left.
	level := if gamemode == .commercial {
		'CWILV${finished_map - 1:02}'
	} else {
		'WILV${gameepisode - 1}${finished_map - 1}'
	}
	st_draw_centered(level, 2)
	st_draw_centered('WIF', 20)
	rows := [
		['WIOSTK', '${wi_percent(p.killcount, totalkills)}'],
		['WIOSTI', '${wi_percent(p.itemcount, totalitems)}'],
		['WISCRT2', '${wi_percent(p.secretcount, totalsecret)}'],
	]
	for i, row in rows {
		y := 50 + i * 24
		st_draw(row[0], 50, y)
		wi_draw_percent(row[1].int(), 270, y)
	}
	st_draw('WITIME', 16, 168)
	wi_draw_time(leveltime / ticrate, 144, 168)
	if wminfo.partime > 0 {
		st_draw('WIPAR', 176, 168)
		wi_draw_time(wminfo.partime / ticrate, 304, 168)
	}
}

fn wi_draw_number(value int, right int, y int) int {
	mut v := if value < 0 { 0 } else { value }
	mut x := right
	for {
		digit := 'WINUM${v % 10}'
		width := if img := st_patch(digit) { img.width } else { 12 }
		x -= width
		st_draw(digit, x, y)
		v /= 10
		if v == 0 {
			break
		}
	}
	return x
}

fn wi_draw_percent(value int, right int, y int) {
	st_draw('WIPCNT', right, y)
	wi_draw_number(value, right, y)
}

// Draws minutes:seconds ending at x.
fn wi_draw_time(seconds int, x int, y int) {
	mut right := x
	right = wi_draw_number(seconds % 60, right, y)
	if seconds % 60 < 10 {
		right = wi_draw_number(0, right, y)
	}
	colon := st_patch('WICOLON') or { return }
	right -= colon.width
	st_draw('WICOLON', right, y)
	wi_draw_number(seconds / 60, right, y)
}
