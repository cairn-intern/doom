module core

// Aiming across a line flagged two sided but with no back sector must not
// dereference the missing back sector. p_line_opening leaves the opening
// globals stale for such a line, so set them to a wide open window first:
// on the unfixed code the slope code then reads li.backsector.floorheight
// through nil. Crispy Doom treats a line with no back sector as not
// restricting the aim, so the traverse continues (returns true).

fn test_aim_traverse_two_sided_line_without_back_sector() {
	mut front := &Sector{
		floorheight:   0
		ceilingheight: Fixed(128 * frac_unit)
	}
	mut line := &Line{
		flags:       i16(ml_twosided)
		frontsector: front
	}
	line.sidenum[0] = 0
	line.sidenum[1] = -1
	// Stale opening from an earlier, genuinely open line.
	opentop = Fixed(128 * frac_unit)
	openbottom = 0
	shootz = Fixed(32 * frac_unit)
	attackrange = Fixed(1024 * frac_unit)
	topslope = Fixed(100 * frac_unit / 160)
	bottomslope = Fixed(-100 * frac_unit / 160)
	inter := Intercept{
		frac:    frac_unit
		isaline: true
		line:    line
	}
	assert ptr_aim_traverse(&inter), 'aim should continue past a line with no back sector'
}
