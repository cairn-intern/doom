module core

// Issue #15: ev_light_turn_on must keep the running maximum across all
// tagged sectors, like Doom. Resetting it per sector gives later sectors
// only their own neighbourhood maximum.

fn test_light_turn_on_carries_bright_across_sectors() {
	sectors = []Sector{len: 3}
	numsectors = 3
	levels := [160, 64, 96]
	for i in 0 .. 3 {
		sectors[i].tag = 5
		sectors[i].lightlevel = 0
		mut ln := &Line{
			flags: ml_twosided
		}
		ln.frontsector = unsafe { &sectors[i] }
		ln.backsector = &Sector{
			lightlevel: i16(levels[i])
		}
		sectors[i].lines = [ln]
		sectors[i].linecount = 1
	}
	line := &Line{
		tag: 5
	}
	ev_light_turn_on(line, 0)
	for i in 0 .. 3 {
		assert sectors[i].lightlevel == 160, 'sector ${i} light=${sectors[i].lightlevel}, want 160'
	}
}
