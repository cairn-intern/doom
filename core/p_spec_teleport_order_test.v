module core

// Issue #22: ev_teleport must pick the teleportman in the lowest-index
// sector carrying the tag, as Doom does, not the first one in mobj
// spawn order.

fn test_teleport_picks_lowest_index_sector() {
	r_init_data()
	sectors = []Sector{len: 2}
	numsectors = 2
	for i in 0 .. 2 {
		sectors[i].tag = 7
		sectors[i].floorheight = 0
		sectors[i].ceilingheight = 128 * frac_unit
	}
	subsectors = []Subsector{len: 1}
	subsectors[0].sector = unsafe { &sectors[0] }
	numnodes = 0
	bmapwidth = 0
	bmapheight = 0
	mut ta := &Mobj{
		typ: .mt_teleportman
		x:   1000 * frac_unit
		y:   0
	}
	ta.subsector = &Subsector{
		sector: unsafe { &sectors[0] }
	}
	mut tb := &Mobj{
		typ: .mt_teleportman
		x:   2000 * frac_unit
		y:   0
	}
	tb.subsector = &Subsector{
		sector: unsafe { &sectors[1] }
	}
	sectors[0].thinglist = ta
	sectors[1].thinglist = tb
	// Spawn order is the reverse of sector order.
	mobjs = [tb, ta]
	mut thing := &Mobj{
		typ:    .mt_troop
		x:      0
		y:      0
		z:      0
		radius: 16 * frac_unit
	}
	thing.subsector = unsafe { &subsectors[0] }
	line := &Line{
		tag: 7
	}
	ok := ev_teleport(line, 0, thing)
	assert ok, 'teleport should succeed'
	assert thing.x == 1000 * frac_unit, 'thing landed at x=${thing.x}, want the sector-0 destination ${1000 * frac_unit}'
}
