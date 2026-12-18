@[has_globals]
module core

pub enum FinaleStage {
	text
	artscreen
	cast
}

__global finale_stage = FinaleStage.text
__global finale_count = u32(0)
__global finaletext = ''
__global finaleflat = ''

pub const textspeed = 3
pub const textwait = 250

struct TextScreen {
	mission    GameMission
	episode    int
	level      int
	background string
	text       string
}

const c1text = "YOU HAVE ENTERED DEEPLY INTO THE INFESTED\nSTARPORT. BUT SOMETHING IS WRONG. THE\nMONSTERS HAVE BROUGHT THEIR OWN REALITY\nWITH THEM, AND THE STARPORT'S TECHNOLOGY\nIS BEING SUBVERTED BY THEIR PRESENCE.\n\nAHEAD, YOU SEE AN OUTPOST OF HELL, A\nFORTIFIED ZONE. IF YOU CAN GET PAST IT,\nYOU CAN PENETRATE INTO THE HAUNTED HEART\nOF THE STARBASE AND FIND THE CONTROLLING\nSWITCH WHICH HOLDS EARTH'S POPULATION\nHOSTAGE."

const c2text = "YOU HAVE WON! YOUR VICTORY HAS ENABLED\nHUMANKIND TO EVACUATE EARTH AND ESCAPE\nTHE NIGHTMARE.  NOW YOU ARE THE ONLY\nHUMAN LEFT ON THE FACE OF THE PLANET.\nCANNIBAL MUTATIONS, CARNIVOROUS ALIENS,\nAND EVIL SPIRITS ARE YOUR ONLY NEIGHBORS.\nYOU SIT BACK AND WAIT FOR DEATH, CONTENT\nTHAT YOU HAVE SAVED YOUR SPECIES.\n\nBUT THEN, EARTH CONTROL BEAMS DOWN A\nMESSAGE FROM SPACE: \"SENSORS HAVE LOCATED\nTHE SOURCE OF THE ALIEN INVASION. IF YOU\nGO THERE, YOU MAY BE ABLE TO BLOCK THEIR\nENTRY.  THE ALIEN BASE IS IN THE HEART OF\nYOUR OWN HOME CITY, NOT FAR FROM THE\nSTARPORT.\" SLOWLY AND PAINFULLY YOU GET\nUP AND RETURN TO THE FRAY."

const c3text = "YOU ARE AT THE CORRUPT HEART OF THE CITY,\nSURROUNDED BY THE CORPSES OF YOUR ENEMIES.\nYOU SEE NO WAY TO DESTROY THE CREATURES'\nENTRYWAY ON THIS SIDE, SO YOU CLENCH YOUR\nTEETH AND PLUNGE THROUGH IT.\n\nTHERE MUST BE A WAY TO CLOSE IT ON THE\nOTHER SIDE. WHAT DO YOU CARE IF YOU'VE\nGOT TO GO THROUGH HELL TO GET TO IT?"

const c4text = "THE HORRENDOUS VISAGE OF THE BIGGEST\nDEMON YOU'VE EVER SEEN CRUMBLES BEFORE\nYOU, AFTER YOU PUMP YOUR ROCKETS INTO\nHIS EXPOSED BRAIN. THE MONSTER SHRIVELS\nUP AND DIES, ITS THRASHING LIMBS\nDEVASTATING UNTOLD MILES OF HELL'S\nSURFACE.\n\nYOU'VE DONE IT. THE INVASION IS OVER.\nEARTH IS SAVED. HELL IS A WRECK. YOU\nWONDER WHERE BAD FOLKS WILL GO WHEN THEY\nDIE, NOW. WIPING THE SWEAT FROM YOUR\nFOREHEAD YOU BEGIN THE LONG TREK BACK\nHOME. REBUILDING EARTH OUGHT TO BE A\nLOT MORE FUN THAN RUINING IT WAS.\n"

const c5text = "CONGRATULATIONS, YOU'VE FOUND THE SECRET\nLEVEL! LOOKS LIKE IT'S BEEN BUILT BY\nHUMANS, RATHER THAN DEMONS. YOU WONDER\nWHO THE INMATES OF THIS CORNER OF HELL\nWILL BE."

const c6text = "CONGRATULATIONS, YOU'VE FOUND THE\nSUPER SECRET LEVEL!  YOU'D BETTER\nBLAZE THROUGH THIS ONE!\n"

// The story screens shown after certain maps, with the flat behind them.
const textscreens = [
	TextScreen{.doom2, 1, 6, 'SLIME16', c1text},
	TextScreen{.doom2, 1, 11, 'RROCK14', c2text},
	TextScreen{.doom2, 1, 20, 'RROCK07', c3text},
	TextScreen{.doom2, 1, 30, 'RROCK17', c4text},
	TextScreen{.doom2, 1, 15, 'RROCK13', c5text},
	TextScreen{.doom2, 1, 31, 'RROCK19', c6text},
]

// The cast of Doom II, in the order the ending shows them.
struct CastInfo {
	name string
	typ  MobjType
}

const castorder = [
	CastInfo{'ZOMBIEMAN', .mt_possessed},
	CastInfo{'SHOTGUN GUY', .mt_shotguy},
	CastInfo{'HEAVY WEAPON DUDE', .mt_chainguy},
	CastInfo{'IMP', .mt_troop},
	CastInfo{'DEMON', .mt_sergeant},
	CastInfo{'LOST SOUL', .mt_skull},
	CastInfo{'CACODEMON', .mt_head},
	CastInfo{'HELL KNIGHT', .mt_knight},
	CastInfo{'BARON OF HELL', .mt_bruiser},
	CastInfo{'ARACHNOTRON', .mt_baby},
	CastInfo{'PAIN ELEMENTAL', .mt_pain},
	CastInfo{'REVENANT', .mt_undead},
	CastInfo{'MANCUBUS', .mt_fatso},
	CastInfo{'ARCH-VILE', .mt_vile},
	CastInfo{'THE SPIDER MASTERMIND', .mt_spider},
	CastInfo{'THE CYBERDEMON', .mt_cyborg},
	CastInfo{'OUR HERO', .mt_player},
]

__global castnum = 0
__global casttics = 0
__global caststate_n = StateNum.s_null
__global castdeath = false
__global castframes = 0
__global castonmelee = 0
__global castattacking = false

pub fn f_responder(ev &Event) bool {
	if finale_stage != .cast {
		return false
	}
	if ev.typ != .keydown {
		return false
	}
	if castdeath {
		return true // already in dying frames
	}
	castdeath = true
	info := mobjinfo[int(castorder[castnum].typ)]
	caststate_n = info.deathstate
	casttics = states[int(caststate_n)].tics
	castframes = 0
	castattacking = false
	if info.deathsound != .sfx_none {
		s_start_sound(voidptr(unsafe { nil }), int(info.deathsound))
	}
	return true
}

pub fn f_ticker() {
	if finale_stage == .cast {
		f_cast_ticker()
		return
	}
	if gamemode == .commercial {
		// A Doom II text screen waits for a button once 50 tics have passed.
		if finale_count > 50 {
			mut skip := false
			for i in 0 .. maxplayers {
				if i < players.len && players[i].cmd.buttons != 0 {
					skip = true
				}
			}
			if skip {
				if gamemap == 30 {
					f_start_cast()
				} else {
					set_game_action(.worlddone)
				}
			}
		}
		finale_count++
		return
	}
	finale_count++
	// Doom 1 for now: a line of text, then back to the main menu.
	if finale_count > u32(textwait * 4) {
		set_game_state(.demoscreen)
		finale_count = 0
		players[consoleplayer].mo = unsafe { nil }
		m_start_control_panel()
	}
}

pub fn f_drawer() {
	if gamemode != .commercial {
		v_clear_screen(0)
		text := 'You have finished the episode.'
		hu_draw_text((screenwidth - hu_text_width(text)) / 2, 90, text)
		return
	}
	match finale_stage {
		.text { f_text_write() }
		.cast { f_cast_drawer() }
		else { v_clear_screen(0) }
	}
}

pub fn f_start_finale() {
	set_game_action(.nothing)
	set_game_state(.finale)
	finale_stage = .text
	finale_count = 0
	finaletext = ''
	finaleflat = ''
	if gamemode == .commercial {
		s_change_music(int(MusicEnum.mus_read_m), 1)
		for screen in textscreens {
			if screen.mission == gamemission && screen.level == gamemap
				&& (gamemission != .doom || screen.episode == gameepisode) {
				finaletext = screen.text
				finaleflat = screen.background
			}
		}
	} else {
		s_change_music(int(MusicEnum.mus_victor), 1)
	}
}

// Fills the screen with a 64x64 flat tiled across it.
fn f_fill_flat(name string) {
	flat := get_flat(name)
	mut dest := v_buffer()
	if flat.len < 64 * 64 || dest.len < screenwidth * screenheight {
		v_clear_screen(0)
		return
	}
	for y in 0 .. screenheight {
		row := (y & 63) * 64
		base := y * screenwidth
		for x in 0 .. screenwidth {
			dest[base + x] = flat[row + (x & 63)]
		}
	}
}

// Writes out the text, one character every three tics.
fn f_text_write() {
	f_fill_flat(finaleflat)
	count := (int(finale_count) - 10) / textspeed
	if count <= 0 || finaletext.len == 0 {
		return
	}
	bytes := finaletext.bytes()
	mut cx := 10
	mut cy := 10
	for i in 0 .. count {
		if i >= bytes.len {
			break
		}
		mut c := bytes[i]
		if c >= `a` && c <= `z` {
			c -= 32
		}
		if c == `\n` {
			cx = 10
			cy += 11
			continue
		}
		if int(c) < hu_fontstart || int(c) > hu_fontend {
			cx += 4
			continue
		}
		img := st_patch('STCFN${int(c):03}') or {
			cx += 4
			continue
		}
		if cx + img.width > screenwidth {
			break
		}
		draw_patch_image(cx, cy, img)
		cx += img.width
	}
}

fn f_start_cast() {
	if sprite_frames.len == 0 {
		r_init_sprites()
	}
	castnum = 0
	info := mobjinfo[int(castorder[castnum].typ)]
	caststate_n = info.seestate
	casttics = states[int(caststate_n)].tics
	castdeath = false
	finale_stage = .cast
	castframes = 0
	castonmelee = 0
	castattacking = false
	s_change_music(int(MusicEnum.mus_evil), 1)
}

fn f_cast_stop_attack() {
	castattacking = false
	castframes = 0
	caststate_n = mobjinfo[int(castorder[castnum].typ)].seestate
}

fn f_cast_sound(st StateNum) int {
	return match st {
		.s_play_atk1 { int(Sfx.sfx_dshtgn) }
		.s_poss_atk2 { int(Sfx.sfx_pistol) }
		.s_spos_atk2 { int(Sfx.sfx_shotgn) }
		.s_vile_atk2 { int(Sfx.sfx_vilatk) }
		.s_skel_fist2 { int(Sfx.sfx_skeswg) }
		.s_skel_fist4 { int(Sfx.sfx_skepch) }
		.s_skel_miss2 { int(Sfx.sfx_skeatk) }
		.s_fatt_atk8, .s_fatt_atk5, .s_fatt_atk2 { int(Sfx.sfx_firsht) }
		.s_cpos_atk2, .s_cpos_atk3, .s_cpos_atk4 { int(Sfx.sfx_shotgn) }
		.s_troo_atk3 { int(Sfx.sfx_claw) }
		.s_sarg_atk2 { int(Sfx.sfx_sgtatk) }
		.s_boss_atk2, .s_bos2_atk2, .s_head_atk2 { int(Sfx.sfx_firsht) }
		.s_skull_atk2 { int(Sfx.sfx_sklatk) }
		.s_spid_atk2, .s_spid_atk3 { int(Sfx.sfx_shotgn) }
		.s_bspi_atk2 { int(Sfx.sfx_plasma) }
		.s_cyber_atk2, .s_cyber_atk4, .s_cyber_atk6 { int(Sfx.sfx_rlaunc) }
		.s_pain_atk3 { int(Sfx.sfx_sklatk) }
		else { 0 }
	}
}

fn f_cast_ticker() {
	casttics--
	if casttics > 0 {
		return // not time to change state yet
	}
	st := states[int(caststate_n)]
	if st.tics == -1 || st.nextstate == .s_null {
		// Switch from deathstate to next monster.
		castnum++
		castdeath = false
		if castnum >= castorder.len {
			castnum = 0
		}
		info := mobjinfo[int(castorder[castnum].typ)]
		if info.seesound != .sfx_none {
			s_start_sound(voidptr(unsafe { nil }), int(info.seesound))
		}
		caststate_n = info.seestate
		castframes = 0
	} else if caststate_n == .s_play_atk1 {
		f_cast_stop_attack()
	} else {
		stnext := st.nextstate
		caststate_n = stnext
		castframes++
		sfx := f_cast_sound(stnext)
		if sfx != 0 {
			s_start_sound(voidptr(unsafe { nil }), sfx)
		}
		if castframes == 12 {
			// Go into attack frame.
			castattacking = true
			info := mobjinfo[int(castorder[castnum].typ)]
			caststate_n = if castonmelee != 0 { info.meleestate } else { info.missilestate }
			castonmelee ^= 1
			if caststate_n == .s_null {
				caststate_n = if castonmelee != 0 { info.meleestate } else { info.missilestate }
			}
		}
		if castattacking {
			info := mobjinfo[int(castorder[castnum].typ)]
			if castframes == 24 || caststate_n == info.seestate {
				f_cast_stop_attack()
			}
		}
	}
	casttics = states[int(caststate_n)].tics
	if casttics == -1 {
		casttics = 15
	}
}

fn f_cast_drawer() {
	if img := st_patch('BOSSBACK') {
		draw_patch_image(0, 0, img)
	} else {
		v_clear_screen(0)
	}
	info := castorder[castnum]
	hu_draw_text((screenwidth - hu_text_width(info.name)) / 2, 180, info.name)
	if sprite_frames.len == 0 {
		r_init_sprites()
	}
	st := states[int(caststate_n)]
	sprite := int(st.sprite)
	frame := st.frame & ff_framemask
	if sprite < 0 || sprite >= sprite_frames.len || frame < 0 || frame >= sprite_frames[sprite].len {
		return
	}
	def := sprite_frames[sprite][frame]
	if !def.present || def.lump[0].len == 0 {
		return
	}
	img := st_patch(def.lump[0]) or { return }
	if def.flip[0] {
		draw_patch_image_flipped(screenwidth / 2, 170, img)
	} else {
		draw_patch_image(screenwidth / 2, 170, img)
	}
}
