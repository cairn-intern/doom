module core

// P_DamageMobj thrust is computed in 32 bit signed arithmetic in C Doom:
// damage * (FRACUNIT>>3) * 100 / mass wraps before the division.
// For damage 10000 and mass 100: 10000*8192*100 = 8,192,000,000 wraps to
// -397,934,592, and /100 gives thrust -3,979,345. The target is due east
// of the inflictor, so all of the thrust lands on momx through
// fixed_mul(thrust, finecosine[0]); this port's table has finecosine[0]
// == 65535, so momx should be fixed_mul(-3979345, 65535) == -3,979,285.

fn test_damage_mobj_thrust_wraps_like_c() {
	r_init_tables() // thrust reads finecosine
	mut target := &Mobj{
		x:         Fixed(100 * frac_unit)
		y:         0
		z:         0
		flags:     mf_shootable
		health:    20000
		threshold: 1
		info:      &MobjInfo{
			mass:       100
			painchance: 0
		}
	}
	inflictor := &Mobj{
		x: 0
		y: 0
		z: 0
	}
	nobody := &Mobj(unsafe { nil })
	p_damage_mobj(target, inflictor, nobody, 10000)
	assert target.health == 10000
	assert int(target.momx) == -3979285, 'momx should be fixed_mul of the wrapped C thrust -3979345, got ${int(target.momx)}'
	// The angle quantises slightly off due east, so a little thrust lands
	// on momy too; it stays tiny next to momx.
	assert int(target.momy) > -10000 && int(target.momy) < 10000
}
