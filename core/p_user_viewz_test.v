module core

// Issue #21: in the NOMOMENTUM/off-ground branch, p_calc_height clamped
// viewz against the ceiling and then overwrote it with the unclamped
// mo.z + viewheight. The clamped viewheight_fixed result must be kept.

fn test_calc_height_keeps_ceiling_clamp_off_ground() {
	players = []Player{len: 1}
	mut mo := &Mobj{
		z:        0
		ceilingz: 36 * frac_unit
		momx:     0
		momy:     0
	}
	players[0].mo = mo
	players[0].cheats = int(Cheat.nomomentum)
	players[0].viewheight = 20 * frac_unit
	onground = false
	p_calc_height(mut players[0])
	// viewheight_fixed is 41 units; the ceiling clamp caps viewz at
	// ceilingz - 4 = 32 units. The buggy overwrite gave 0 + 20 = 20.
	assert players[0].viewz == 32 * frac_unit, 'viewz=${players[0].viewz}, want ${32 * frac_unit}'
}
