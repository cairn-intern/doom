module core

// Issue #13: a player crossing a 125 (monster-only teleport) line must not
// disarm it. Only things allowed to trigger the special may clear it.

fn test_player_crossing_125_keeps_special() {
	mobjs = []&Mobj{}
	mut line := &Line{
		special: 125
		tag:     7
	}
	mut player_mo := &Mobj{
		typ: .mt_player
	}
	player_mo.player = &Player{}
	p_cross_special_line(line, 0, player_mo)
	assert line.special == 125, 'player crossing disarmed line 125 (special=${line.special})'
}

fn test_monster_crossing_125_clears_special() {
	mobjs = []&Mobj{}
	mut line := &Line{
		special: 125
		tag:     7
	}
	monster := &Mobj{
		typ: .mt_troop
	}
	p_cross_special_line(line, 0, monster)
	assert line.special == 0, 'monster crossing should clear line 125 (special=${line.special})'
}
