module core

// Issue #16: a_tracer must always aim at dest.z + 40 units, as in Doom
// 1.9/crispy. The port's height branch aims a short target lower, which
// flips the vertical correction when the tracer flies above the target.

fn test_tracer_aims_at_fixed_40_units_for_short_target() {
	sectors = []Sector{len: 1}
	numsectors = 1
	subsectors = []Subsector{len: 1}
	subsectors[0].sector = unsafe { &sectors[0] }
	numnodes = 0
	gametic = 0
	r_init_data()
	mut dest := &Mobj{
		typ:    .mt_bruiser
		health: 100
		x:      128 * frac_unit
		y:      0
		z:      0
		height: 32 * frac_unit
	}
	mut actor := &Mobj{
		typ:  .mt_tracer
		x:    0
		y:    0
		z:    30 * frac_unit
		momz: 0
	}
	actor.info = unsafe { &mobjinfo[int(MobjType.mt_tracer)] }
	actor.tracer = dest
	a_tracer(actor)
	// Doom slope: (0 + 40 - 30) / dist > 0, so momz steps up by frac_unit/8.
	// The height branch gives (0 + 32*2/3 - 30) / dist < 0, stepping down.
	assert actor.momz == frac_unit / 8, 'momz=${actor.momz}, want ${frac_unit / 8}'
}
