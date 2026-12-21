module core

// P_RadiusAttack must scan the blockmap box for damage << FRACBITS only.
// In C Doom the (damage + MAXRADIUS) << FRACBITS sum wraps in 32 bits and
// the 32 unit MAXRADIUS term drops out, so a thing in the extra ring of
// blocks the sum would otherwise reach is never even visited.

fn test_radius_attack_does_not_scan_extra_block() {
	r_init_tables() // p_damage_mobj thrust reads finecosine
	// One sector, no BSP, no lines: sight between things in it is clear.
	sectors = []Sector{len: 1}
	numsectors = 1
	subsectors = []Subsector{len: 1}
	subsectors[0].sector = unsafe { &sectors[0] }
	subsectors[0].numlines = 0
	numnodes = 0
	rejectmatrix = []u8{}
	// Blockmap of 4x4 blocks of 128 units, origin at 0,0.
	bmaporgx = 0
	bmaporgy = 0
	bmapwidth = 4
	bmapheight = 4
	blocklinks = []&Mobj{len: bmapwidth * bmapheight, init: unsafe { nil }}

	spot := &Mobj{
		x:         Fixed(250 * frac_unit)
		y:         Fixed(250 * frac_unit)
		z:         0
		height:    Fixed(56 * frac_unit)
		subsector: unsafe { &subsectors[0] }
	}
	// The victim sits in block x=3. Damage 128 reaches blocks x=0..2 from
	// the spot at x=250 (122..378); the old 160 unit reach reached block 3
	// (90..410). Its distance less radius is 140-20=120 < 128, so if its
	// block is visited it takes 128-120=8 damage.
	mut victim := &Mobj{
		x:         Fixed(390 * frac_unit)
		y:         Fixed(250 * frac_unit)
		z:         0
		height:    Fixed(56 * frac_unit)
		radius:    Fixed(20 * frac_unit)
		flags:     mf_shootable
		health:    100
		threshold: 1
		subsector: unsafe { &subsectors[0] }
		info:      &MobjInfo{
			mass:       100
			painchance: 0
		}
	}
	blocklinks[1 * bmapwidth + 3] = victim

	p_radius_attack(spot, spot, 128)
	assert victim.health == 100, 'victim in the extra block took damage, health ${victim.health}'
}
