module core

// Which ammunition each weapon uses and which states animate it.
pub struct WeaponInfo {
pub:
	ammo       AmmoType
	upstate    StateNum
	downstate  StateNum
	readystate StateNum
	atkstate   StateNum
	flashstate StateNum
}

// Indexed by WeaponType.
pub const weaponinfo = [
	WeaponInfo{.noammo, .s_punchup, .s_punchdown, .s_punch, .s_punch1, .s_null}, // fist
	WeaponInfo{.clip, .s_pistolup, .s_pistoldown, .s_pistol, .s_pistol1, .s_pistolflash}, // pistol
	WeaponInfo{.shell, .s_sgunup, .s_sgundown, .s_sgun, .s_sgun1, .s_sgunflash1}, // shotgun
	WeaponInfo{.clip, .s_chainup, .s_chaindown, .s_chain, .s_chain1, .s_chainflash1}, // chaingun
	WeaponInfo{.misl, .s_missileup, .s_missiledown, .s_missile, .s_missile1, .s_missileflash1}, // missile launcher
	WeaponInfo{.cell, .s_plasmaup, .s_plasmadown, .s_plasma, .s_plasma1, .s_plasmaflash1}, // plasma rifle
	WeaponInfo{.cell, .s_bfgup, .s_bfgdown, .s_bfg, .s_bfg1, .s_bfgflash1}, // bfg 9000
	WeaponInfo{.noammo, .s_sawup, .s_sawdown, .s_saw, .s_saw1, .s_null}, // chainsaw
	WeaponInfo{.shell, .s_dsgunup, .s_dsgundown, .s_dsgun, .s_dsgun1, .s_dsgunflash1}, // super shotgun
]
