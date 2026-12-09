@[has_globals]
module core

// Player related stuff: bobbing, pain view, death view, weapon and use
// buttons, power-up countdowns.

// Index of the special effects (INVUL inverse) map.
pub const inversecolormap = 32

__global onground = false

// Moves the given origin along a given angle.
pub fn p_thrust(player &Player, angle u32, move Fixed) {
	fine := angle >> angletofineshift
	unsafe {
		player.mo.momx += fixed_mul(move, finecosine[fine])
		player.mo.momy += fixed_mul(move, finesine[fine])
	}
}

// Calculate the walking / running height adjustment.
fn p_calc_height(mut player Player) {
	// Regular movement bobbing (needs to be calculated for gun swing even
	// if not on ground).
	player.bob = fixed_mul(player.mo.momx, player.mo.momx) + fixed_mul(player.mo.momy, player.mo.momy)
	player.bob >>= 2
	if player.bob > maxbob {
		player.bob = maxbob
	}
	if player.cheats & int(Cheat.nomomentum) != 0 || !onground {
		player.viewz = player.mo.z + viewheight_fixed
		if player.viewz > player.mo.ceilingz - 4 * frac_unit {
			player.viewz = player.mo.ceilingz - 4 * frac_unit
		}
		player.viewz = player.mo.z + player.viewheight
		return
	}
	angle := (fine_angles / 20 * leveltime) & fine_mask
	bob := fixed_mul(player.bob / 2, finesine[angle])
	// move viewheight
	if player.playerstate == .live {
		player.viewheight += player.deltaviewheight
		if player.viewheight > viewheight_fixed {
			player.viewheight = viewheight_fixed
			player.deltaviewheight = 0
		}
		if player.viewheight < viewheight_fixed / 2 {
			player.viewheight = viewheight_fixed / 2
			if player.deltaviewheight <= 0 {
				player.deltaviewheight = 1
			}
		}
		if player.deltaviewheight != 0 {
			player.deltaviewheight += frac_unit / 4
			if player.deltaviewheight == 0 {
				player.deltaviewheight = 1
			}
		}
	}
	player.viewz = player.mo.z + player.viewheight + bob
	if player.viewz > player.mo.ceilingz - 4 * frac_unit {
		player.viewz = player.mo.ceilingz - 4 * frac_unit
	}
}

fn p_move_player(mut player Player) {
	cmd := player.cmd
	player.mo.angle += u32(int(cmd.angleturn)) << 16
	// Do not let the player control movement if not onground.
	onground = player.mo.z <= player.mo.floorz
	if cmd.forwardmove != 0 && onground {
		p_thrust(player, player.mo.angle, Fixed(int(cmd.forwardmove) * 2048))
	}
	if cmd.sidemove != 0 && onground {
		p_thrust(player, player.mo.angle - ang90, Fixed(int(cmd.sidemove) * 2048))
	}
	if (cmd.forwardmove != 0 || cmd.sidemove != 0) && p_mobj_in_state(player.mo, .s_play) {
		p_set_mobj_state(player.mo, .s_play_run1)
	}
}

// Fall on your face when dying. Decrease POV height to floor height.
fn p_death_think(mut player Player) {
	p_move_psprites(mut player)
	// fall to the ground
	if player.viewheight > 6 * frac_unit {
		player.viewheight -= frac_unit
	}
	if player.viewheight < 6 * frac_unit {
		player.viewheight = 6 * frac_unit
	}
	player.deltaviewheight = 0
	onground = player.mo.z <= player.mo.floorz
	p_calc_height(mut player)
	if player.attacker != unsafe { nil } && voidptr(player.attacker) != voidptr(player.mo) {
		angle := r_point_to_angle2(player.mo.x, player.mo.y, player.attacker.x, player.attacker.y)
		delta := angle - player.mo.angle
		if delta < ang5 || delta > u32(0) - ang5 {
			// Looking at killer, so fade damage flash down.
			player.mo.angle = angle
			if player.damagecount != 0 {
				player.damagecount--
			}
		} else if delta < ang180 {
			player.mo.angle += ang5
		} else {
			player.mo.angle -= ang5
		}
	} else if player.damagecount != 0 {
		player.damagecount--
	}
	if int(player.cmd.buttons) & bt_use != 0 {
		player.playerstate = .reborn
	}
}

fn p_change_weapon(mut player Player) {
	// The actual changing of the weapon is done when the weapon psprite can
	// do it (read: not in the middle of an attack).
	newweapon := p_weapon_for_request(player, unsafe { WeaponType((int(player.cmd.buttons) & bt_weaponmask) >> bt_weaponshift) })
	if player.weaponowned[int(newweapon)] != 0 && newweapon != player.readyweapon {
		// Do not go to plasma or BFG in shareware, even if cheated.
		if (newweapon != .plasma && newweapon != .bfg) || gamemode != .shareware {
			player.pendingweapon = newweapon
		}
	}
}

fn p_count_down(mut player Player, power PowerType) {
	if player.powers[int(power)] != 0 {
		player.powers[int(power)]--
	}
}

pub fn p_player_think(player &Player) {
	mut p := unsafe { player }
	if p.cheats & int(Cheat.noclip) != 0 {
		p.mo.flags |= mf_noclip
	} else {
		p.mo.flags &= ~mf_noclip
	}
	// chain saw run forward
	if p.mo.flags & mf_justattacked != 0 {
		p.cmd.angleturn = 0
		p.cmd.forwardmove = i8(0xc800 / 512)
		p.cmd.sidemove = 0
		p.mo.flags &= ~mf_justattacked
	}
	if p.playerstate == .dead {
		p_death_think(mut p)
		return
	}
	// Move around. Reactiontime is used to prevent movement for a bit after
	// a teleport.
	if p.mo.reactiontime != 0 {
		p.mo.reactiontime--
	} else {
		p_move_player(mut p)
	}
	p_calc_height(mut p)
	if p.mo.subsector.sector.special != 0 {
		p_player_in_special_sector(mut p)
	}
	// Check for weapon change.
	if int(p.cmd.buttons) & bt_change != 0 {
		p_change_weapon(mut p)
	}
	// check for use
	if int(p.cmd.buttons) & bt_use != 0 {
		if p.usedown == 0 {
			p_use_lines(p)
			p.usedown = 1
		}
	} else {
		p.usedown = 0
	}
	// cycle psprites
	p_move_psprites(mut p)
	// Counters, time dependent power ups. Strength counts up to diminish fade.
	if p.powers[int(PowerType.strength)] != 0 {
		p.powers[int(PowerType.strength)]++
	}
	p_count_down(mut p, .invulnerability)
	if p.powers[int(PowerType.invisibility)] != 0 {
		p.powers[int(PowerType.invisibility)]--
		if p.powers[int(PowerType.invisibility)] == 0 {
			p.mo.flags &= ~mf_shadow
		}
	}
	p_count_down(mut p, .infrared)
	p_count_down(mut p, .ironfeet)
	if p.damagecount != 0 {
		p.damagecount--
	}
	if p.bonuscount != 0 {
		p.bonuscount--
	}
	// Handling colormaps.
	invul := p.powers[int(PowerType.invulnerability)]
	infra := p.powers[int(PowerType.infrared)]
	if invul != 0 {
		p.fixedcolormap = if invul > 4 * 32 || invul & 8 != 0 { inversecolormap } else { 0 }
	} else if infra != 0 {
		// almost full bright
		p.fixedcolormap = if infra > 4 * 32 || infra & 8 != 0 { 1 } else { 0 }
	} else {
		p.fixedcolormap = 0
	}
}

// The weapon a request for a slot gives: the fist slot gives the chainsaw
// when the player has one (unless already holding it with berserk), and in
// Doom II the shotgun slot gives the super shotgun unless already holding it.
fn p_weapon_for_request(player &Player, requested WeaponType) WeaponType {
	owned := fn [player] (w WeaponType) bool {
		return player.weaponowned[int(w)] != 0
	}
	if requested == .fist && owned(.chainsaw)
		&& !(player.readyweapon == .chainsaw && player.powers[int(PowerType.strength)] != 0) {
		return .chainsaw
	}
	if gamemode == .commercial && requested == .shotgun && owned(.supershotgun)
		&& player.readyweapon != .supershotgun {
		return .supershotgun
	}
	return requested
}
