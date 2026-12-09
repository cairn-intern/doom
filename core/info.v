module core

// The sprite, state and thing tables of Doom. Generated from the reference
// info.c; edit the game logic, not these rows.

// Top bit of a state's frame: draw at full brightness.
pub const ff_fullbright = 0x8000
pub const ff_framemask = 0x7fff

pub enum SpriteNum {
	spr_troo
	spr_shtg
	spr_pung
	spr_pisg
	spr_pisf
	spr_shtf
	spr_sht2
	spr_chgg
	spr_chgf
	spr_misg
	spr_misf
	spr_sawg
	spr_plsg
	spr_plsf
	spr_bfgg
	spr_bfgf
	spr_blud
	spr_puff
	spr_bal1
	spr_bal2
	spr_plss
	spr_plse
	spr_misl
	spr_bfs1
	spr_bfe1
	spr_bfe2
	spr_tfog
	spr_ifog
	spr_play
	spr_poss
	spr_spos
	spr_vile
	spr_fire
	spr_fatb
	spr_fbxp
	spr_skel
	spr_manf
	spr_fatt
	spr_cpos
	spr_sarg
	spr_head
	spr_bal7
	spr_boss
	spr_bos2
	spr_skul
	spr_spid
	spr_bspi
	spr_apls
	spr_apbx
	spr_cybr
	spr_pain
	spr_sswv
	spr_keen
	spr_bbrn
	spr_bosf
	spr_arm1
	spr_arm2
	spr_bar1
	spr_bexp
	spr_fcan
	spr_bon1
	spr_bon2
	spr_bkey
	spr_rkey
	spr_ykey
	spr_bsku
	spr_rsku
	spr_ysku
	spr_stim
	spr_medi
	spr_soul
	spr_pinv
	spr_pstr
	spr_pins
	spr_mega
	spr_suit
	spr_pmap
	spr_pvis
	spr_clip
	spr_ammo
	spr_rock
	spr_brok
	spr_cell
	spr_celp
	spr_shel
	spr_sbox
	spr_bpak
	spr_bfug
	spr_mgun
	spr_csaw
	spr_laun
	spr_plas
	spr_shot
	spr_sgn2
	spr_colu
	spr_smt2
	spr_gor1
	spr_pol2
	spr_pol5
	spr_pol4
	spr_pol3
	spr_pol1
	spr_pol6
	spr_gor2
	spr_gor3
	spr_gor4
	spr_gor5
	spr_smit
	spr_col1
	spr_col2
	spr_col3
	spr_col4
	spr_cand
	spr_cbra
	spr_col6
	spr_tre1
	spr_tre2
	spr_elec
	spr_ceye
	spr_fsku
	spr_col5
	spr_tblu
	spr_tgrn
	spr_tred
	spr_smbt
	spr_smgt
	spr_smrt
	spr_hdb1
	spr_hdb2
	spr_hdb3
	spr_hdb4
	spr_hdb5
	spr_hdb6
	spr_pob1
	spr_pob2
	spr_brs1
	spr_tlmp
	spr_tlp2
}

pub const sprnames = ['TROO', 'SHTG', 'PUNG', 'PISG', 'PISF', 'SHTF', 'SHT2', 'CHGG', 'CHGF', 'MISG', 'MISF', 'SAWG', 'PLSG', 'PLSF', 'BFGG', 'BFGF', 'BLUD', 'PUFF', 'BAL1', 'BAL2', 'PLSS', 'PLSE', 'MISL', 'BFS1', 'BFE1', 'BFE2', 'TFOG', 'IFOG', 'PLAY', 'POSS', 'SPOS', 'VILE', 'FIRE', 'FATB', 'FBXP', 'SKEL', 'MANF', 'FATT', 'CPOS', 'SARG', 'HEAD', 'BAL7', 'BOSS', 'BOS2', 'SKUL', 'SPID', 'BSPI', 'APLS', 'APBX', 'CYBR', 'PAIN', 'SSWV', 'KEEN', 'BBRN', 'BOSF', 'ARM1', 'ARM2', 'BAR1', 'BEXP', 'FCAN', 'BON1', 'BON2', 'BKEY', 'RKEY', 'YKEY', 'BSKU', 'RSKU', 'YSKU', 'STIM', 'MEDI', 'SOUL', 'PINV', 'PSTR', 'PINS', 'MEGA', 'SUIT', 'PMAP', 'PVIS', 'CLIP', 'AMMO', 'ROCK', 'BROK', 'CELL', 'CELP', 'SHEL', 'SBOX', 'BPAK', 'BFUG', 'MGUN', 'CSAW', 'LAUN', 'PLAS', 'SHOT', 'SGN2', 'COLU', 'SMT2', 'GOR1', 'POL2', 'POL5', 'POL4', 'POL3', 'POL1', 'POL6', 'GOR2', 'GOR3', 'GOR4', 'GOR5', 'SMIT', 'COL1', 'COL2', 'COL3', 'COL4', 'CAND', 'CBRA', 'COL6', 'TRE1', 'TRE2', 'ELEC', 'CEYE', 'FSKU', 'COL5', 'TBLU', 'TGRN', 'TRED', 'SMBT', 'SMGT', 'SMRT', 'HDB1', 'HDB2', 'HDB3', 'HDB4', 'HDB5', 'HDB6', 'POB1', 'POB2', 'BRS1', 'TLMP', 'TLP2']

pub enum StateNum {
	s_null
	s_lightdone
	s_punch
	s_punchdown
	s_punchup
	s_punch1
	s_punch2
	s_punch3
	s_punch4
	s_punch5
	s_pistol
	s_pistoldown
	s_pistolup
	s_pistol1
	s_pistol2
	s_pistol3
	s_pistol4
	s_pistolflash
	s_sgun
	s_sgundown
	s_sgunup
	s_sgun1
	s_sgun2
	s_sgun3
	s_sgun4
	s_sgun5
	s_sgun6
	s_sgun7
	s_sgun8
	s_sgun9
	s_sgunflash1
	s_sgunflash2
	s_dsgun
	s_dsgundown
	s_dsgunup
	s_dsgun1
	s_dsgun2
	s_dsgun3
	s_dsgun4
	s_dsgun5
	s_dsgun6
	s_dsgun7
	s_dsgun8
	s_dsgun9
	s_dsgun10
	s_dsnr1
	s_dsnr2
	s_dsgunflash1
	s_dsgunflash2
	s_chain
	s_chaindown
	s_chainup
	s_chain1
	s_chain2
	s_chain3
	s_chainflash1
	s_chainflash2
	s_missile
	s_missiledown
	s_missileup
	s_missile1
	s_missile2
	s_missile3
	s_missileflash1
	s_missileflash2
	s_missileflash3
	s_missileflash4
	s_saw
	s_sawb
	s_sawdown
	s_sawup
	s_saw1
	s_saw2
	s_saw3
	s_plasma
	s_plasmadown
	s_plasmaup
	s_plasma1
	s_plasma2
	s_plasmaflash1
	s_plasmaflash2
	s_bfg
	s_bfgdown
	s_bfgup
	s_bfg1
	s_bfg2
	s_bfg3
	s_bfg4
	s_bfgflash1
	s_bfgflash2
	s_blood1
	s_blood2
	s_blood3
	s_puff1
	s_puff2
	s_puff3
	s_puff4
	s_tball1
	s_tball2
	s_tballx1
	s_tballx2
	s_tballx3
	s_rball1
	s_rball2
	s_rballx1
	s_rballx2
	s_rballx3
	s_plasball
	s_plasball2
	s_plasexp
	s_plasexp2
	s_plasexp3
	s_plasexp4
	s_plasexp5
	s_rocket
	s_bfgshot
	s_bfgshot2
	s_bfgland
	s_bfgland2
	s_bfgland3
	s_bfgland4
	s_bfgland5
	s_bfgland6
	s_bfgexp
	s_bfgexp2
	s_bfgexp3
	s_bfgexp4
	s_explode1
	s_explode2
	s_explode3
	s_tfog
	s_tfog01
	s_tfog02
	s_tfog2
	s_tfog3
	s_tfog4
	s_tfog5
	s_tfog6
	s_tfog7
	s_tfog8
	s_tfog9
	s_tfog10
	s_ifog
	s_ifog01
	s_ifog02
	s_ifog2
	s_ifog3
	s_ifog4
	s_ifog5
	s_play
	s_play_run1
	s_play_run2
	s_play_run3
	s_play_run4
	s_play_atk1
	s_play_atk2
	s_play_pain
	s_play_pain2
	s_play_die1
	s_play_die2
	s_play_die3
	s_play_die4
	s_play_die5
	s_play_die6
	s_play_die7
	s_play_xdie1
	s_play_xdie2
	s_play_xdie3
	s_play_xdie4
	s_play_xdie5
	s_play_xdie6
	s_play_xdie7
	s_play_xdie8
	s_play_xdie9
	s_poss_stnd
	s_poss_stnd2
	s_poss_run1
	s_poss_run2
	s_poss_run3
	s_poss_run4
	s_poss_run5
	s_poss_run6
	s_poss_run7
	s_poss_run8
	s_poss_atk1
	s_poss_atk2
	s_poss_atk3
	s_poss_pain
	s_poss_pain2
	s_poss_die1
	s_poss_die2
	s_poss_die3
	s_poss_die4
	s_poss_die5
	s_poss_xdie1
	s_poss_xdie2
	s_poss_xdie3
	s_poss_xdie4
	s_poss_xdie5
	s_poss_xdie6
	s_poss_xdie7
	s_poss_xdie8
	s_poss_xdie9
	s_poss_raise1
	s_poss_raise2
	s_poss_raise3
	s_poss_raise4
	s_spos_stnd
	s_spos_stnd2
	s_spos_run1
	s_spos_run2
	s_spos_run3
	s_spos_run4
	s_spos_run5
	s_spos_run6
	s_spos_run7
	s_spos_run8
	s_spos_atk1
	s_spos_atk2
	s_spos_atk3
	s_spos_pain
	s_spos_pain2
	s_spos_die1
	s_spos_die2
	s_spos_die3
	s_spos_die4
	s_spos_die5
	s_spos_xdie1
	s_spos_xdie2
	s_spos_xdie3
	s_spos_xdie4
	s_spos_xdie5
	s_spos_xdie6
	s_spos_xdie7
	s_spos_xdie8
	s_spos_xdie9
	s_spos_raise1
	s_spos_raise2
	s_spos_raise3
	s_spos_raise4
	s_spos_raise5
	s_vile_stnd
	s_vile_stnd2
	s_vile_run1
	s_vile_run2
	s_vile_run3
	s_vile_run4
	s_vile_run5
	s_vile_run6
	s_vile_run7
	s_vile_run8
	s_vile_run9
	s_vile_run10
	s_vile_run11
	s_vile_run12
	s_vile_atk1
	s_vile_atk2
	s_vile_atk3
	s_vile_atk4
	s_vile_atk5
	s_vile_atk6
	s_vile_atk7
	s_vile_atk8
	s_vile_atk9
	s_vile_atk10
	s_vile_atk11
	s_vile_heal1
	s_vile_heal2
	s_vile_heal3
	s_vile_pain
	s_vile_pain2
	s_vile_die1
	s_vile_die2
	s_vile_die3
	s_vile_die4
	s_vile_die5
	s_vile_die6
	s_vile_die7
	s_vile_die8
	s_vile_die9
	s_vile_die10
	s_fire1
	s_fire2
	s_fire3
	s_fire4
	s_fire5
	s_fire6
	s_fire7
	s_fire8
	s_fire9
	s_fire10
	s_fire11
	s_fire12
	s_fire13
	s_fire14
	s_fire15
	s_fire16
	s_fire17
	s_fire18
	s_fire19
	s_fire20
	s_fire21
	s_fire22
	s_fire23
	s_fire24
	s_fire25
	s_fire26
	s_fire27
	s_fire28
	s_fire29
	s_fire30
	s_smoke1
	s_smoke2
	s_smoke3
	s_smoke4
	s_smoke5
	s_tracer
	s_tracer2
	s_traceexp1
	s_traceexp2
	s_traceexp3
	s_skel_stnd
	s_skel_stnd2
	s_skel_run1
	s_skel_run2
	s_skel_run3
	s_skel_run4
	s_skel_run5
	s_skel_run6
	s_skel_run7
	s_skel_run8
	s_skel_run9
	s_skel_run10
	s_skel_run11
	s_skel_run12
	s_skel_fist1
	s_skel_fist2
	s_skel_fist3
	s_skel_fist4
	s_skel_miss1
	s_skel_miss2
	s_skel_miss3
	s_skel_miss4
	s_skel_pain
	s_skel_pain2
	s_skel_die1
	s_skel_die2
	s_skel_die3
	s_skel_die4
	s_skel_die5
	s_skel_die6
	s_skel_raise1
	s_skel_raise2
	s_skel_raise3
	s_skel_raise4
	s_skel_raise5
	s_skel_raise6
	s_fatshot1
	s_fatshot2
	s_fatshotx1
	s_fatshotx2
	s_fatshotx3
	s_fatt_stnd
	s_fatt_stnd2
	s_fatt_run1
	s_fatt_run2
	s_fatt_run3
	s_fatt_run4
	s_fatt_run5
	s_fatt_run6
	s_fatt_run7
	s_fatt_run8
	s_fatt_run9
	s_fatt_run10
	s_fatt_run11
	s_fatt_run12
	s_fatt_atk1
	s_fatt_atk2
	s_fatt_atk3
	s_fatt_atk4
	s_fatt_atk5
	s_fatt_atk6
	s_fatt_atk7
	s_fatt_atk8
	s_fatt_atk9
	s_fatt_atk10
	s_fatt_pain
	s_fatt_pain2
	s_fatt_die1
	s_fatt_die2
	s_fatt_die3
	s_fatt_die4
	s_fatt_die5
	s_fatt_die6
	s_fatt_die7
	s_fatt_die8
	s_fatt_die9
	s_fatt_die10
	s_fatt_raise1
	s_fatt_raise2
	s_fatt_raise3
	s_fatt_raise4
	s_fatt_raise5
	s_fatt_raise6
	s_fatt_raise7
	s_fatt_raise8
	s_cpos_stnd
	s_cpos_stnd2
	s_cpos_run1
	s_cpos_run2
	s_cpos_run3
	s_cpos_run4
	s_cpos_run5
	s_cpos_run6
	s_cpos_run7
	s_cpos_run8
	s_cpos_atk1
	s_cpos_atk2
	s_cpos_atk3
	s_cpos_atk4
	s_cpos_pain
	s_cpos_pain2
	s_cpos_die1
	s_cpos_die2
	s_cpos_die3
	s_cpos_die4
	s_cpos_die5
	s_cpos_die6
	s_cpos_die7
	s_cpos_xdie1
	s_cpos_xdie2
	s_cpos_xdie3
	s_cpos_xdie4
	s_cpos_xdie5
	s_cpos_xdie6
	s_cpos_raise1
	s_cpos_raise2
	s_cpos_raise3
	s_cpos_raise4
	s_cpos_raise5
	s_cpos_raise6
	s_cpos_raise7
	s_troo_stnd
	s_troo_stnd2
	s_troo_run1
	s_troo_run2
	s_troo_run3
	s_troo_run4
	s_troo_run5
	s_troo_run6
	s_troo_run7
	s_troo_run8
	s_troo_atk1
	s_troo_atk2
	s_troo_atk3
	s_troo_pain
	s_troo_pain2
	s_troo_die1
	s_troo_die2
	s_troo_die3
	s_troo_die4
	s_troo_die5
	s_troo_xdie1
	s_troo_xdie2
	s_troo_xdie3
	s_troo_xdie4
	s_troo_xdie5
	s_troo_xdie6
	s_troo_xdie7
	s_troo_xdie8
	s_troo_raise1
	s_troo_raise2
	s_troo_raise3
	s_troo_raise4
	s_troo_raise5
	s_sarg_stnd
	s_sarg_stnd2
	s_sarg_run1
	s_sarg_run2
	s_sarg_run3
	s_sarg_run4
	s_sarg_run5
	s_sarg_run6
	s_sarg_run7
	s_sarg_run8
	s_sarg_atk1
	s_sarg_atk2
	s_sarg_atk3
	s_sarg_pain
	s_sarg_pain2
	s_sarg_die1
	s_sarg_die2
	s_sarg_die3
	s_sarg_die4
	s_sarg_die5
	s_sarg_die6
	s_sarg_raise1
	s_sarg_raise2
	s_sarg_raise3
	s_sarg_raise4
	s_sarg_raise5
	s_sarg_raise6
	s_head_stnd
	s_head_run1
	s_head_atk1
	s_head_atk2
	s_head_atk3
	s_head_pain
	s_head_pain2
	s_head_pain3
	s_head_die1
	s_head_die2
	s_head_die3
	s_head_die4
	s_head_die5
	s_head_die6
	s_head_raise1
	s_head_raise2
	s_head_raise3
	s_head_raise4
	s_head_raise5
	s_head_raise6
	s_brball1
	s_brball2
	s_brballx1
	s_brballx2
	s_brballx3
	s_boss_stnd
	s_boss_stnd2
	s_boss_run1
	s_boss_run2
	s_boss_run3
	s_boss_run4
	s_boss_run5
	s_boss_run6
	s_boss_run7
	s_boss_run8
	s_boss_atk1
	s_boss_atk2
	s_boss_atk3
	s_boss_pain
	s_boss_pain2
	s_boss_die1
	s_boss_die2
	s_boss_die3
	s_boss_die4
	s_boss_die5
	s_boss_die6
	s_boss_die7
	s_boss_raise1
	s_boss_raise2
	s_boss_raise3
	s_boss_raise4
	s_boss_raise5
	s_boss_raise6
	s_boss_raise7
	s_bos2_stnd
	s_bos2_stnd2
	s_bos2_run1
	s_bos2_run2
	s_bos2_run3
	s_bos2_run4
	s_bos2_run5
	s_bos2_run6
	s_bos2_run7
	s_bos2_run8
	s_bos2_atk1
	s_bos2_atk2
	s_bos2_atk3
	s_bos2_pain
	s_bos2_pain2
	s_bos2_die1
	s_bos2_die2
	s_bos2_die3
	s_bos2_die4
	s_bos2_die5
	s_bos2_die6
	s_bos2_die7
	s_bos2_raise1
	s_bos2_raise2
	s_bos2_raise3
	s_bos2_raise4
	s_bos2_raise5
	s_bos2_raise6
	s_bos2_raise7
	s_skull_stnd
	s_skull_stnd2
	s_skull_run1
	s_skull_run2
	s_skull_atk1
	s_skull_atk2
	s_skull_atk3
	s_skull_atk4
	s_skull_pain
	s_skull_pain2
	s_skull_die1
	s_skull_die2
	s_skull_die3
	s_skull_die4
	s_skull_die5
	s_skull_die6
	s_spid_stnd
	s_spid_stnd2
	s_spid_run1
	s_spid_run2
	s_spid_run3
	s_spid_run4
	s_spid_run5
	s_spid_run6
	s_spid_run7
	s_spid_run8
	s_spid_run9
	s_spid_run10
	s_spid_run11
	s_spid_run12
	s_spid_atk1
	s_spid_atk2
	s_spid_atk3
	s_spid_atk4
	s_spid_pain
	s_spid_pain2
	s_spid_die1
	s_spid_die2
	s_spid_die3
	s_spid_die4
	s_spid_die5
	s_spid_die6
	s_spid_die7
	s_spid_die8
	s_spid_die9
	s_spid_die10
	s_spid_die11
	s_bspi_stnd
	s_bspi_stnd2
	s_bspi_sight
	s_bspi_run1
	s_bspi_run2
	s_bspi_run3
	s_bspi_run4
	s_bspi_run5
	s_bspi_run6
	s_bspi_run7
	s_bspi_run8
	s_bspi_run9
	s_bspi_run10
	s_bspi_run11
	s_bspi_run12
	s_bspi_atk1
	s_bspi_atk2
	s_bspi_atk3
	s_bspi_atk4
	s_bspi_pain
	s_bspi_pain2
	s_bspi_die1
	s_bspi_die2
	s_bspi_die3
	s_bspi_die4
	s_bspi_die5
	s_bspi_die6
	s_bspi_die7
	s_bspi_raise1
	s_bspi_raise2
	s_bspi_raise3
	s_bspi_raise4
	s_bspi_raise5
	s_bspi_raise6
	s_bspi_raise7
	s_arach_plaz
	s_arach_plaz2
	s_arach_plex
	s_arach_plex2
	s_arach_plex3
	s_arach_plex4
	s_arach_plex5
	s_cyber_stnd
	s_cyber_stnd2
	s_cyber_run1
	s_cyber_run2
	s_cyber_run3
	s_cyber_run4
	s_cyber_run5
	s_cyber_run6
	s_cyber_run7
	s_cyber_run8
	s_cyber_atk1
	s_cyber_atk2
	s_cyber_atk3
	s_cyber_atk4
	s_cyber_atk5
	s_cyber_atk6
	s_cyber_pain
	s_cyber_die1
	s_cyber_die2
	s_cyber_die3
	s_cyber_die4
	s_cyber_die5
	s_cyber_die6
	s_cyber_die7
	s_cyber_die8
	s_cyber_die9
	s_cyber_die10
	s_pain_stnd
	s_pain_run1
	s_pain_run2
	s_pain_run3
	s_pain_run4
	s_pain_run5
	s_pain_run6
	s_pain_atk1
	s_pain_atk2
	s_pain_atk3
	s_pain_atk4
	s_pain_pain
	s_pain_pain2
	s_pain_die1
	s_pain_die2
	s_pain_die3
	s_pain_die4
	s_pain_die5
	s_pain_die6
	s_pain_raise1
	s_pain_raise2
	s_pain_raise3
	s_pain_raise4
	s_pain_raise5
	s_pain_raise6
	s_sswv_stnd
	s_sswv_stnd2
	s_sswv_run1
	s_sswv_run2
	s_sswv_run3
	s_sswv_run4
	s_sswv_run5
	s_sswv_run6
	s_sswv_run7
	s_sswv_run8
	s_sswv_atk1
	s_sswv_atk2
	s_sswv_atk3
	s_sswv_atk4
	s_sswv_atk5
	s_sswv_atk6
	s_sswv_pain
	s_sswv_pain2
	s_sswv_die1
	s_sswv_die2
	s_sswv_die3
	s_sswv_die4
	s_sswv_die5
	s_sswv_xdie1
	s_sswv_xdie2
	s_sswv_xdie3
	s_sswv_xdie4
	s_sswv_xdie5
	s_sswv_xdie6
	s_sswv_xdie7
	s_sswv_xdie8
	s_sswv_xdie9
	s_sswv_raise1
	s_sswv_raise2
	s_sswv_raise3
	s_sswv_raise4
	s_sswv_raise5
	s_keenstnd
	s_commkeen
	s_commkeen2
	s_commkeen3
	s_commkeen4
	s_commkeen5
	s_commkeen6
	s_commkeen7
	s_commkeen8
	s_commkeen9
	s_commkeen10
	s_commkeen11
	s_commkeen12
	s_keenpain
	s_keenpain2
	s_brain
	s_brain_pain
	s_brain_die1
	s_brain_die2
	s_brain_die3
	s_brain_die4
	s_braineye
	s_braineyesee
	s_braineye1
	s_spawn1
	s_spawn2
	s_spawn3
	s_spawn4
	s_spawnfire1
	s_spawnfire2
	s_spawnfire3
	s_spawnfire4
	s_spawnfire5
	s_spawnfire6
	s_spawnfire7
	s_spawnfire8
	s_brainexplode1
	s_brainexplode2
	s_brainexplode3
	s_arm1
	s_arm1a
	s_arm2
	s_arm2a
	s_bar1
	s_bar2
	s_bexp
	s_bexp2
	s_bexp3
	s_bexp4
	s_bexp5
	s_bbar1
	s_bbar2
	s_bbar3
	s_bon1
	s_bon1a
	s_bon1b
	s_bon1c
	s_bon1d
	s_bon1e
	s_bon2
	s_bon2a
	s_bon2b
	s_bon2c
	s_bon2d
	s_bon2e
	s_bkey
	s_bkey2
	s_rkey
	s_rkey2
	s_ykey
	s_ykey2
	s_bskull
	s_bskull2
	s_rskull
	s_rskull2
	s_yskull
	s_yskull2
	s_stim
	s_medi
	s_soul
	s_soul2
	s_soul3
	s_soul4
	s_soul5
	s_soul6
	s_pinv
	s_pinv2
	s_pinv3
	s_pinv4
	s_pstr
	s_pins
	s_pins2
	s_pins3
	s_pins4
	s_mega
	s_mega2
	s_mega3
	s_mega4
	s_suit
	s_pmap
	s_pmap2
	s_pmap3
	s_pmap4
	s_pmap5
	s_pmap6
	s_pvis
	s_pvis2
	s_clip
	s_ammo
	s_rock
	s_brok
	s_cell
	s_celp
	s_shel
	s_sbox
	s_bpak
	s_bfug
	s_mgun
	s_csaw
	s_laun
	s_plas
	s_shot
	s_shot2
	s_colu
	s_stalag
	s_bloodytwitch
	s_bloodytwitch2
	s_bloodytwitch3
	s_bloodytwitch4
	s_deadtorso
	s_deadbottom
	s_headsonstick
	s_gibs
	s_headonastick
	s_headcandles
	s_headcandles2
	s_deadstick
	s_livestick
	s_livestick2
	s_meat2
	s_meat3
	s_meat4
	s_meat5
	s_stalagtite
	s_tallgrncol
	s_shrtgrncol
	s_tallredcol
	s_shrtredcol
	s_candlestik
	s_candelabra
	s_skullcol
	s_torchtree
	s_bigtree
	s_techpillar
	s_evileye
	s_evileye2
	s_evileye3
	s_evileye4
	s_floatskull
	s_floatskull2
	s_floatskull3
	s_heartcol
	s_heartcol2
	s_bluetorch
	s_bluetorch2
	s_bluetorch3
	s_bluetorch4
	s_greentorch
	s_greentorch2
	s_greentorch3
	s_greentorch4
	s_redtorch
	s_redtorch2
	s_redtorch3
	s_redtorch4
	s_btorchshrt
	s_btorchshrt2
	s_btorchshrt3
	s_btorchshrt4
	s_gtorchshrt
	s_gtorchshrt2
	s_gtorchshrt3
	s_gtorchshrt4
	s_rtorchshrt
	s_rtorchshrt2
	s_rtorchshrt3
	s_rtorchshrt4
	s_hangnoguts
	s_hangbnobrain
	s_hangtlookdn
	s_hangtskull
	s_hangtlookup
	s_hangtnobrain
	s_colongibs
	s_smallpool
	s_brainstem
	s_techlamp
	s_techlamp2
	s_techlamp3
	s_techlamp4
	s_tech2lamp
	s_tech2lamp2
	s_tech2lamp3
	s_tech2lamp4
}

// What a state does when a thing or weapon enters it.
pub enum Action {
	no_action
	a_light0
	a_weaponready
	a_lower
	a_raise
	a_punch
	a_refire
	a_firepistol
	a_light1
	a_fireshotgun
	a_light2
	a_fireshotgun2
	a_checkreload
	a_openshotgun2
	a_loadshotgun2
	a_closeshotgun2
	a_firecgun
	a_gunflash
	a_firemissile
	a_saw
	a_fireplasma
	a_bfgsound
	a_firebfg
	a_bfgspray
	a_explode
	a_pain
	a_playerscream
	a_fall
	a_xscream
	a_look
	a_chase
	a_facetarget
	a_posattack
	a_scream
	a_sposattack
	a_vilechase
	a_vilestart
	a_viletarget
	a_vileattack
	a_startfire
	a_fire
	a_firecrackle
	a_tracer
	a_skelwhoosh
	a_skelfist
	a_skelmissile
	a_fatraise
	a_fatattack1
	a_fatattack2
	a_fatattack3
	a_bossdeath
	a_cposattack
	a_cposrefire
	a_troopattack
	a_sargattack
	a_headattack
	a_bruisattack
	a_skullattack
	a_metal
	a_spidrefire
	a_babymetal
	a_bspiattack
	a_hoof
	a_cyberattack
	a_painattack
	a_paindie
	a_keendie
	a_brainpain
	a_brainscream
	a_braindie
	a_brainawake
	a_brainspit
	a_spawnsound
	a_spawnfly
	a_brainexplode
}

pub enum MobjType {
	mt_player
	mt_possessed
	mt_shotguy
	mt_vile
	mt_fire
	mt_undead
	mt_tracer
	mt_smoke
	mt_fatso
	mt_fatshot
	mt_chainguy
	mt_troop
	mt_sergeant
	mt_shadows
	mt_head
	mt_bruiser
	mt_bruisershot
	mt_knight
	mt_skull
	mt_spider
	mt_baby
	mt_cyborg
	mt_pain
	mt_wolfss
	mt_keen
	mt_bossbrain
	mt_bossspit
	mt_bosstarget
	mt_spawnshot
	mt_spawnfire
	mt_barrel
	mt_troopshot
	mt_headshot
	mt_rocket
	mt_plasma
	mt_bfg
	mt_arachplaz
	mt_puff
	mt_blood
	mt_tfog
	mt_ifog
	mt_teleportman
	mt_extrabfg
	mt_misc0
	mt_misc1
	mt_misc2
	mt_misc3
	mt_misc4
	mt_misc5
	mt_misc6
	mt_misc7
	mt_misc8
	mt_misc9
	mt_misc10
	mt_misc11
	mt_misc12
	mt_inv
	mt_misc13
	mt_ins
	mt_misc14
	mt_misc15
	mt_misc16
	mt_mega
	mt_clip
	mt_misc17
	mt_misc18
	mt_misc19
	mt_misc20
	mt_misc21
	mt_misc22
	mt_misc23
	mt_misc24
	mt_misc25
	mt_chaingun
	mt_misc26
	mt_misc27
	mt_misc28
	mt_shotgun
	mt_supershotgun
	mt_misc29
	mt_misc30
	mt_misc31
	mt_misc32
	mt_misc33
	mt_misc34
	mt_misc35
	mt_misc36
	mt_misc37
	mt_misc38
	mt_misc39
	mt_misc40
	mt_misc41
	mt_misc42
	mt_misc43
	mt_misc44
	mt_misc45
	mt_misc46
	mt_misc47
	mt_misc48
	mt_misc49
	mt_misc50
	mt_misc51
	mt_misc52
	mt_misc53
	mt_misc54
	mt_misc55
	mt_misc56
	mt_misc57
	mt_misc58
	mt_misc59
	mt_misc60
	mt_misc61
	mt_misc62
	mt_misc63
	mt_misc64
	mt_misc65
	mt_misc66
	mt_misc67
	mt_misc68
	mt_misc69
	mt_misc70
	mt_misc71
	mt_misc72
	mt_misc73
	mt_misc74
	mt_misc75
	mt_misc76
	mt_misc77
	mt_misc78
	mt_misc79
	mt_misc80
	mt_misc81
	mt_misc82
	mt_misc83
	mt_misc84
	mt_misc85
	mt_misc86
}

pub struct State {
pub:
	sprite    SpriteNum
	frame     int
	tics      int
	action    Action
	nextstate StateNum
	misc1     int
	misc2     int
}

pub struct MobjInfo {
pub:
	doomednum int
	spawnstate StateNum
	spawnhealth int
	seestate StateNum
	seesound Sfx
	reactiontime int
	attacksound Sfx
	painstate StateNum
	painchance int
	painsound Sfx
	meleestate StateNum
	missilestate StateNum
	deathstate StateNum
	xdeathstate StateNum
	deathsound Sfx
	speed int
	radius Fixed
	height Fixed
	mass int
	damage int
	activesound Sfx
	flags int
	raisestate StateNum
}

pub const states = [
	State{.spr_troo, 0, -1, .no_action, .s_null, 0, 0}, // s_null
	State{.spr_shtg, 4, 0, .a_light0, .s_null, 0, 0}, // s_lightdone
	State{.spr_pung, 0, 1, .a_weaponready, .s_punch, 0, 0}, // s_punch
	State{.spr_pung, 0, 1, .a_lower, .s_punchdown, 0, 0}, // s_punchdown
	State{.spr_pung, 0, 1, .a_raise, .s_punchup, 0, 0}, // s_punchup
	State{.spr_pung, 1, 4, .no_action, .s_punch2, 0, 0}, // s_punch1
	State{.spr_pung, 2, 4, .a_punch, .s_punch3, 0, 0}, // s_punch2
	State{.spr_pung, 3, 5, .no_action, .s_punch4, 0, 0}, // s_punch3
	State{.spr_pung, 2, 4, .no_action, .s_punch5, 0, 0}, // s_punch4
	State{.spr_pung, 1, 5, .a_refire, .s_punch, 0, 0}, // s_punch5
	State{.spr_pisg, 0, 1, .a_weaponready, .s_pistol, 0, 0}, // s_pistol
	State{.spr_pisg, 0, 1, .a_lower, .s_pistoldown, 0, 0}, // s_pistoldown
	State{.spr_pisg, 0, 1, .a_raise, .s_pistolup, 0, 0}, // s_pistolup
	State{.spr_pisg, 0, 4, .no_action, .s_pistol2, 0, 0}, // s_pistol1
	State{.spr_pisg, 1, 6, .a_firepistol, .s_pistol3, 0, 0}, // s_pistol2
	State{.spr_pisg, 2, 4, .no_action, .s_pistol4, 0, 0}, // s_pistol3
	State{.spr_pisg, 1, 5, .a_refire, .s_pistol, 0, 0}, // s_pistol4
	State{.spr_pisf, 32768, 7, .a_light1, .s_lightdone, 0, 0}, // s_pistolflash
	State{.spr_shtg, 0, 1, .a_weaponready, .s_sgun, 0, 0}, // s_sgun
	State{.spr_shtg, 0, 1, .a_lower, .s_sgundown, 0, 0}, // s_sgundown
	State{.spr_shtg, 0, 1, .a_raise, .s_sgunup, 0, 0}, // s_sgunup
	State{.spr_shtg, 0, 3, .no_action, .s_sgun2, 0, 0}, // s_sgun1
	State{.spr_shtg, 0, 7, .a_fireshotgun, .s_sgun3, 0, 0}, // s_sgun2
	State{.spr_shtg, 1, 5, .no_action, .s_sgun4, 0, 0}, // s_sgun3
	State{.spr_shtg, 2, 5, .no_action, .s_sgun5, 0, 0}, // s_sgun4
	State{.spr_shtg, 3, 4, .no_action, .s_sgun6, 0, 0}, // s_sgun5
	State{.spr_shtg, 2, 5, .no_action, .s_sgun7, 0, 0}, // s_sgun6
	State{.spr_shtg, 1, 5, .no_action, .s_sgun8, 0, 0}, // s_sgun7
	State{.spr_shtg, 0, 3, .no_action, .s_sgun9, 0, 0}, // s_sgun8
	State{.spr_shtg, 0, 7, .a_refire, .s_sgun, 0, 0}, // s_sgun9
	State{.spr_shtf, 32768, 4, .a_light1, .s_sgunflash2, 0, 0}, // s_sgunflash1
	State{.spr_shtf, 32769, 3, .a_light2, .s_lightdone, 0, 0}, // s_sgunflash2
	State{.spr_sht2, 0, 1, .a_weaponready, .s_dsgun, 0, 0}, // s_dsgun
	State{.spr_sht2, 0, 1, .a_lower, .s_dsgundown, 0, 0}, // s_dsgundown
	State{.spr_sht2, 0, 1, .a_raise, .s_dsgunup, 0, 0}, // s_dsgunup
	State{.spr_sht2, 0, 3, .no_action, .s_dsgun2, 0, 0}, // s_dsgun1
	State{.spr_sht2, 0|0x8000, 7, .a_fireshotgun2, .s_dsgun3, 0, 0}, // s_dsgun2
	State{.spr_sht2, 1, 7, .no_action, .s_dsgun4, 0, 0}, // s_dsgun3
	State{.spr_sht2, 2, 7, .a_checkreload, .s_dsgun5, 0, 0}, // s_dsgun4
	State{.spr_sht2, 3, 7, .a_openshotgun2, .s_dsgun6, 0, 0}, // s_dsgun5
	State{.spr_sht2, 4, 7, .no_action, .s_dsgun7, 0, 0}, // s_dsgun6
	State{.spr_sht2, 5, 7, .a_loadshotgun2, .s_dsgun8, 0, 0}, // s_dsgun7
	State{.spr_sht2, 6, 6, .no_action, .s_dsgun9, 0, 0}, // s_dsgun8
	State{.spr_sht2, 7, 6, .a_closeshotgun2, .s_dsgun10, 0, 0}, // s_dsgun9
	State{.spr_sht2, 0, 5, .a_refire, .s_dsgun, 0, 0}, // s_dsgun10
	State{.spr_sht2, 1, 7, .no_action, .s_dsnr2, 0, 0}, // s_dsnr1
	State{.spr_sht2, 0, 3, .no_action, .s_dsgundown, 0, 0}, // s_dsnr2
	State{.spr_sht2, 32776, 5-1, .a_light1, .s_dsgunflash2, 0, 0}, // s_dsgunflash1
	State{.spr_sht2, 32777, 4, .a_light2, .s_lightdone, 0, 0}, // s_dsgunflash2
	State{.spr_chgg, 0, 1, .a_weaponready, .s_chain, 0, 0}, // s_chain
	State{.spr_chgg, 0, 1, .a_lower, .s_chaindown, 0, 0}, // s_chaindown
	State{.spr_chgg, 0, 1, .a_raise, .s_chainup, 0, 0}, // s_chainup
	State{.spr_chgg, 0, 4, .a_firecgun, .s_chain2, 0, 0}, // s_chain1
	State{.spr_chgg, 1, 4, .a_firecgun, .s_chain3, 0, 0}, // s_chain2
	State{.spr_chgg, 1, 0, .a_refire, .s_chain, 0, 0}, // s_chain3
	State{.spr_chgf, 32768, 5, .a_light1, .s_lightdone, 0, 0}, // s_chainflash1
	State{.spr_chgf, 32769, 5, .a_light2, .s_lightdone, 0, 0}, // s_chainflash2
	State{.spr_misg, 0, 1, .a_weaponready, .s_missile, 0, 0}, // s_missile
	State{.spr_misg, 0, 1, .a_lower, .s_missiledown, 0, 0}, // s_missiledown
	State{.spr_misg, 0, 1, .a_raise, .s_missileup, 0, 0}, // s_missileup
	State{.spr_misg, 1, 8, .a_gunflash, .s_missile2, 0, 0}, // s_missile1
	State{.spr_misg, 1, 12, .a_firemissile, .s_missile3, 0, 0}, // s_missile2
	State{.spr_misg, 1, 0, .a_refire, .s_missile, 0, 0}, // s_missile3
	State{.spr_misf, 32768, 3, .a_light1, .s_missileflash2, 0, 0}, // s_missileflash1
	State{.spr_misf, 32769, 4, .no_action, .s_missileflash3, 0, 0}, // s_missileflash2
	State{.spr_misf, 32770, 4, .a_light2, .s_missileflash4, 0, 0}, // s_missileflash3
	State{.spr_misf, 32771, 4, .a_light2, .s_lightdone, 0, 0}, // s_missileflash4
	State{.spr_sawg, 2, 4, .a_weaponready, .s_sawb, 0, 0}, // s_saw
	State{.spr_sawg, 3, 4, .a_weaponready, .s_saw, 0, 0}, // s_sawb
	State{.spr_sawg, 2, 1, .a_lower, .s_sawdown, 0, 0}, // s_sawdown
	State{.spr_sawg, 2, 1, .a_raise, .s_sawup, 0, 0}, // s_sawup
	State{.spr_sawg, 0, 4, .a_saw, .s_saw2, 0, 0}, // s_saw1
	State{.spr_sawg, 1, 4, .a_saw, .s_saw3, 0, 0}, // s_saw2
	State{.spr_sawg, 1, 0, .a_refire, .s_saw, 0, 0}, // s_saw3
	State{.spr_plsg, 0, 1, .a_weaponready, .s_plasma, 0, 0}, // s_plasma
	State{.spr_plsg, 0, 1, .a_lower, .s_plasmadown, 0, 0}, // s_plasmadown
	State{.spr_plsg, 0, 1, .a_raise, .s_plasmaup, 0, 0}, // s_plasmaup
	State{.spr_plsg, 0, 3, .a_fireplasma, .s_plasma2, 0, 0}, // s_plasma1
	State{.spr_plsg, 1, 20, .a_refire, .s_plasma, 0, 0}, // s_plasma2
	State{.spr_plsf, 32768, 4, .a_light1, .s_lightdone, 0, 0}, // s_plasmaflash1
	State{.spr_plsf, 32769, 4, .a_light1, .s_lightdone, 0, 0}, // s_plasmaflash2
	State{.spr_bfgg, 0, 1, .a_weaponready, .s_bfg, 0, 0}, // s_bfg
	State{.spr_bfgg, 0, 1, .a_lower, .s_bfgdown, 0, 0}, // s_bfgdown
	State{.spr_bfgg, 0, 1, .a_raise, .s_bfgup, 0, 0}, // s_bfgup
	State{.spr_bfgg, 0, 20, .a_bfgsound, .s_bfg2, 0, 0}, // s_bfg1
	State{.spr_bfgg, 1, 10, .a_gunflash, .s_bfg3, 0, 0}, // s_bfg2
	State{.spr_bfgg, 1, 10, .a_firebfg, .s_bfg4, 0, 0}, // s_bfg3
	State{.spr_bfgg, 1, 20, .a_refire, .s_bfg, 0, 0}, // s_bfg4
	State{.spr_bfgf, 32768, 11, .a_light1, .s_bfgflash2, 0, 0}, // s_bfgflash1
	State{.spr_bfgf, 32769, 6, .a_light2, .s_lightdone, 0, 0}, // s_bfgflash2
	State{.spr_blud, 2, 8, .no_action, .s_blood2, 0, 0}, // s_blood1
	State{.spr_blud, 1, 8, .no_action, .s_blood3, 0, 0}, // s_blood2
	State{.spr_blud, 0, 8, .no_action, .s_null, 0, 0}, // s_blood3
	State{.spr_puff, 32768, 4, .no_action, .s_puff2, 0, 0}, // s_puff1
	State{.spr_puff, 1, 4, .no_action, .s_puff3, 0, 0}, // s_puff2
	State{.spr_puff, 2, 4, .no_action, .s_puff4, 0, 0}, // s_puff3
	State{.spr_puff, 3, 4, .no_action, .s_null, 0, 0}, // s_puff4
	State{.spr_bal1, 32768, 4, .no_action, .s_tball2, 0, 0}, // s_tball1
	State{.spr_bal1, 32769, 4, .no_action, .s_tball1, 0, 0}, // s_tball2
	State{.spr_bal1, 32770, 6, .no_action, .s_tballx2, 0, 0}, // s_tballx1
	State{.spr_bal1, 32771, 6, .no_action, .s_tballx3, 0, 0}, // s_tballx2
	State{.spr_bal1, 32772, 6, .no_action, .s_null, 0, 0}, // s_tballx3
	State{.spr_bal2, 32768, 4, .no_action, .s_rball2, 0, 0}, // s_rball1
	State{.spr_bal2, 32769, 4, .no_action, .s_rball1, 0, 0}, // s_rball2
	State{.spr_bal2, 32770, 6, .no_action, .s_rballx2, 0, 0}, // s_rballx1
	State{.spr_bal2, 32771, 6, .no_action, .s_rballx3, 0, 0}, // s_rballx2
	State{.spr_bal2, 32772, 6, .no_action, .s_null, 0, 0}, // s_rballx3
	State{.spr_plss, 32768, 6, .no_action, .s_plasball2, 0, 0}, // s_plasball
	State{.spr_plss, 32769, 6, .no_action, .s_plasball, 0, 0}, // s_plasball2
	State{.spr_plse, 32768, 4, .no_action, .s_plasexp2, 0, 0}, // s_plasexp
	State{.spr_plse, 32769, 4, .no_action, .s_plasexp3, 0, 0}, // s_plasexp2
	State{.spr_plse, 32770, 4, .no_action, .s_plasexp4, 0, 0}, // s_plasexp3
	State{.spr_plse, 32771, 4, .no_action, .s_plasexp5, 0, 0}, // s_plasexp4
	State{.spr_plse, 32772, 4, .no_action, .s_null, 0, 0}, // s_plasexp5
	State{.spr_misl, 32768, 1, .no_action, .s_rocket, 0, 0}, // s_rocket
	State{.spr_bfs1, 32768, 4, .no_action, .s_bfgshot2, 0, 0}, // s_bfgshot
	State{.spr_bfs1, 32769, 4, .no_action, .s_bfgshot, 0, 0}, // s_bfgshot2
	State{.spr_bfe1, 32768, 8, .no_action, .s_bfgland2, 0, 0}, // s_bfgland
	State{.spr_bfe1, 32769, 8, .no_action, .s_bfgland3, 0, 0}, // s_bfgland2
	State{.spr_bfe1, 32770, 8, .a_bfgspray, .s_bfgland4, 0, 0}, // s_bfgland3
	State{.spr_bfe1, 32771, 8, .no_action, .s_bfgland5, 0, 0}, // s_bfgland4
	State{.spr_bfe1, 32772, 8, .no_action, .s_bfgland6, 0, 0}, // s_bfgland5
	State{.spr_bfe1, 32773, 8, .no_action, .s_null, 0, 0}, // s_bfgland6
	State{.spr_bfe2, 32768, 8, .no_action, .s_bfgexp2, 0, 0}, // s_bfgexp
	State{.spr_bfe2, 32769, 8, .no_action, .s_bfgexp3, 0, 0}, // s_bfgexp2
	State{.spr_bfe2, 32770, 8, .no_action, .s_bfgexp4, 0, 0}, // s_bfgexp3
	State{.spr_bfe2, 32771, 8, .no_action, .s_null, 0, 0}, // s_bfgexp4
	State{.spr_misl, 32769, 8, .a_explode, .s_explode2, 0, 0}, // s_explode1
	State{.spr_misl, 32770, 6, .no_action, .s_explode3, 0, 0}, // s_explode2
	State{.spr_misl, 32771, 4, .no_action, .s_null, 0, 0}, // s_explode3
	State{.spr_tfog, 32768, 6, .no_action, .s_tfog01, 0, 0}, // s_tfog
	State{.spr_tfog, 32769, 6, .no_action, .s_tfog02, 0, 0}, // s_tfog01
	State{.spr_tfog, 32768, 6, .no_action, .s_tfog2, 0, 0}, // s_tfog02
	State{.spr_tfog, 32769, 6, .no_action, .s_tfog3, 0, 0}, // s_tfog2
	State{.spr_tfog, 32770, 6, .no_action, .s_tfog4, 0, 0}, // s_tfog3
	State{.spr_tfog, 32771, 6, .no_action, .s_tfog5, 0, 0}, // s_tfog4
	State{.spr_tfog, 32772, 6, .no_action, .s_tfog6, 0, 0}, // s_tfog5
	State{.spr_tfog, 32773, 6, .no_action, .s_tfog7, 0, 0}, // s_tfog6
	State{.spr_tfog, 32774, 6, .no_action, .s_tfog8, 0, 0}, // s_tfog7
	State{.spr_tfog, 32775, 6, .no_action, .s_tfog9, 0, 0}, // s_tfog8
	State{.spr_tfog, 32776, 6, .no_action, .s_tfog10, 0, 0}, // s_tfog9
	State{.spr_tfog, 32777, 6, .no_action, .s_null, 0, 0}, // s_tfog10
	State{.spr_ifog, 32768, 6, .no_action, .s_ifog01, 0, 0}, // s_ifog
	State{.spr_ifog, 32769, 6, .no_action, .s_ifog02, 0, 0}, // s_ifog01
	State{.spr_ifog, 32768, 6, .no_action, .s_ifog2, 0, 0}, // s_ifog02
	State{.spr_ifog, 32769, 6, .no_action, .s_ifog3, 0, 0}, // s_ifog2
	State{.spr_ifog, 32770, 6, .no_action, .s_ifog4, 0, 0}, // s_ifog3
	State{.spr_ifog, 32771, 6, .no_action, .s_ifog5, 0, 0}, // s_ifog4
	State{.spr_ifog, 32772, 6, .no_action, .s_null, 0, 0}, // s_ifog5
	State{.spr_play, 0, -1, .no_action, .s_null, 0, 0}, // s_play
	State{.spr_play, 0, 4, .no_action, .s_play_run2, 0, 0}, // s_play_run1
	State{.spr_play, 1, 4, .no_action, .s_play_run3, 0, 0}, // s_play_run2
	State{.spr_play, 2, 4, .no_action, .s_play_run4, 0, 0}, // s_play_run3
	State{.spr_play, 3, 4, .no_action, .s_play_run1, 0, 0}, // s_play_run4
	State{.spr_play, 4, 12, .no_action, .s_play, 0, 0}, // s_play_atk1
	State{.spr_play, 32773, 6, .no_action, .s_play_atk1, 0, 0}, // s_play_atk2
	State{.spr_play, 6, 4, .no_action, .s_play_pain2, 0, 0}, // s_play_pain
	State{.spr_play, 6, 4, .a_pain, .s_play, 0, 0}, // s_play_pain2
	State{.spr_play, 7, 10, .no_action, .s_play_die2, 0, 0}, // s_play_die1
	State{.spr_play, 8, 10, .a_playerscream, .s_play_die3, 0, 0}, // s_play_die2
	State{.spr_play, 9, 10, .a_fall, .s_play_die4, 0, 0}, // s_play_die3
	State{.spr_play, 10, 10, .no_action, .s_play_die5, 0, 0}, // s_play_die4
	State{.spr_play, 11, 10, .no_action, .s_play_die6, 0, 0}, // s_play_die5
	State{.spr_play, 12, 10, .no_action, .s_play_die7, 0, 0}, // s_play_die6
	State{.spr_play, 13, -1, .no_action, .s_null, 0, 0}, // s_play_die7
	State{.spr_play, 14, 5, .no_action, .s_play_xdie2, 0, 0}, // s_play_xdie1
	State{.spr_play, 15, 5, .a_xscream, .s_play_xdie3, 0, 0}, // s_play_xdie2
	State{.spr_play, 16, 5, .a_fall, .s_play_xdie4, 0, 0}, // s_play_xdie3
	State{.spr_play, 17, 5, .no_action, .s_play_xdie5, 0, 0}, // s_play_xdie4
	State{.spr_play, 18, 5, .no_action, .s_play_xdie6, 0, 0}, // s_play_xdie5
	State{.spr_play, 19, 5, .no_action, .s_play_xdie7, 0, 0}, // s_play_xdie6
	State{.spr_play, 20, 5, .no_action, .s_play_xdie8, 0, 0}, // s_play_xdie7
	State{.spr_play, 21, 5, .no_action, .s_play_xdie9, 0, 0}, // s_play_xdie8
	State{.spr_play, 22, -1, .no_action, .s_null, 0, 0}, // s_play_xdie9
	State{.spr_poss, 0, 10, .a_look, .s_poss_stnd2, 0, 0}, // s_poss_stnd
	State{.spr_poss, 1, 10, .a_look, .s_poss_stnd, 0, 0}, // s_poss_stnd2
	State{.spr_poss, 0, 4, .a_chase, .s_poss_run2, 0, 0}, // s_poss_run1
	State{.spr_poss, 0, 4, .a_chase, .s_poss_run3, 0, 0}, // s_poss_run2
	State{.spr_poss, 1, 4, .a_chase, .s_poss_run4, 0, 0}, // s_poss_run3
	State{.spr_poss, 1, 4, .a_chase, .s_poss_run5, 0, 0}, // s_poss_run4
	State{.spr_poss, 2, 4, .a_chase, .s_poss_run6, 0, 0}, // s_poss_run5
	State{.spr_poss, 2, 4, .a_chase, .s_poss_run7, 0, 0}, // s_poss_run6
	State{.spr_poss, 3, 4, .a_chase, .s_poss_run8, 0, 0}, // s_poss_run7
	State{.spr_poss, 3, 4, .a_chase, .s_poss_run1, 0, 0}, // s_poss_run8
	State{.spr_poss, 4, 10, .a_facetarget, .s_poss_atk2, 0, 0}, // s_poss_atk1
	State{.spr_poss, 5|0x8000, 8, .a_posattack, .s_poss_atk3, 0, 0}, // s_poss_atk2
	State{.spr_poss, 4, 8, .no_action, .s_poss_run1, 0, 0}, // s_poss_atk3
	State{.spr_poss, 6, 3, .no_action, .s_poss_pain2, 0, 0}, // s_poss_pain
	State{.spr_poss, 6, 3, .a_pain, .s_poss_run1, 0, 0}, // s_poss_pain2
	State{.spr_poss, 7, 5, .no_action, .s_poss_die2, 0, 0}, // s_poss_die1
	State{.spr_poss, 8, 5, .a_scream, .s_poss_die3, 0, 0}, // s_poss_die2
	State{.spr_poss, 9, 5, .a_fall, .s_poss_die4, 0, 0}, // s_poss_die3
	State{.spr_poss, 10, 5, .no_action, .s_poss_die5, 0, 0}, // s_poss_die4
	State{.spr_poss, 11, -1, .no_action, .s_null, 0, 0}, // s_poss_die5
	State{.spr_poss, 12, 5, .no_action, .s_poss_xdie2, 0, 0}, // s_poss_xdie1
	State{.spr_poss, 13, 5, .a_xscream, .s_poss_xdie3, 0, 0}, // s_poss_xdie2
	State{.spr_poss, 14, 5, .a_fall, .s_poss_xdie4, 0, 0}, // s_poss_xdie3
	State{.spr_poss, 15, 5, .no_action, .s_poss_xdie5, 0, 0}, // s_poss_xdie4
	State{.spr_poss, 16, 5, .no_action, .s_poss_xdie6, 0, 0}, // s_poss_xdie5
	State{.spr_poss, 17, 5, .no_action, .s_poss_xdie7, 0, 0}, // s_poss_xdie6
	State{.spr_poss, 18, 5, .no_action, .s_poss_xdie8, 0, 0}, // s_poss_xdie7
	State{.spr_poss, 19, 5, .no_action, .s_poss_xdie9, 0, 0}, // s_poss_xdie8
	State{.spr_poss, 20, -1, .no_action, .s_null, 0, 0}, // s_poss_xdie9
	State{.spr_poss, 10, 5, .no_action, .s_poss_raise2, 0, 0}, // s_poss_raise1
	State{.spr_poss, 9, 5, .no_action, .s_poss_raise3, 0, 0}, // s_poss_raise2
	State{.spr_poss, 8, 5, .no_action, .s_poss_raise4, 0, 0}, // s_poss_raise3
	State{.spr_poss, 7, 5, .no_action, .s_poss_run1, 0, 0}, // s_poss_raise4
	State{.spr_spos, 0, 10, .a_look, .s_spos_stnd2, 0, 0}, // s_spos_stnd
	State{.spr_spos, 1, 10, .a_look, .s_spos_stnd, 0, 0}, // s_spos_stnd2
	State{.spr_spos, 0, 3, .a_chase, .s_spos_run2, 0, 0}, // s_spos_run1
	State{.spr_spos, 0, 3, .a_chase, .s_spos_run3, 0, 0}, // s_spos_run2
	State{.spr_spos, 1, 3, .a_chase, .s_spos_run4, 0, 0}, // s_spos_run3
	State{.spr_spos, 1, 3, .a_chase, .s_spos_run5, 0, 0}, // s_spos_run4
	State{.spr_spos, 2, 3, .a_chase, .s_spos_run6, 0, 0}, // s_spos_run5
	State{.spr_spos, 2, 3, .a_chase, .s_spos_run7, 0, 0}, // s_spos_run6
	State{.spr_spos, 3, 3, .a_chase, .s_spos_run8, 0, 0}, // s_spos_run7
	State{.spr_spos, 3, 3, .a_chase, .s_spos_run1, 0, 0}, // s_spos_run8
	State{.spr_spos, 4, 10, .a_facetarget, .s_spos_atk2, 0, 0}, // s_spos_atk1
	State{.spr_spos, 32773, 10, .a_sposattack, .s_spos_atk3, 0, 0}, // s_spos_atk2
	State{.spr_spos, 4, 10, .no_action, .s_spos_run1, 0, 0}, // s_spos_atk3
	State{.spr_spos, 6, 3, .no_action, .s_spos_pain2, 0, 0}, // s_spos_pain
	State{.spr_spos, 6, 3, .a_pain, .s_spos_run1, 0, 0}, // s_spos_pain2
	State{.spr_spos, 7, 5, .no_action, .s_spos_die2, 0, 0}, // s_spos_die1
	State{.spr_spos, 8, 5, .a_scream, .s_spos_die3, 0, 0}, // s_spos_die2
	State{.spr_spos, 9, 5, .a_fall, .s_spos_die4, 0, 0}, // s_spos_die3
	State{.spr_spos, 10, 5, .no_action, .s_spos_die5, 0, 0}, // s_spos_die4
	State{.spr_spos, 11, -1, .no_action, .s_null, 0, 0}, // s_spos_die5
	State{.spr_spos, 12, 5, .no_action, .s_spos_xdie2, 0, 0}, // s_spos_xdie1
	State{.spr_spos, 13, 5, .a_xscream, .s_spos_xdie3, 0, 0}, // s_spos_xdie2
	State{.spr_spos, 14, 5, .a_fall, .s_spos_xdie4, 0, 0}, // s_spos_xdie3
	State{.spr_spos, 15, 5, .no_action, .s_spos_xdie5, 0, 0}, // s_spos_xdie4
	State{.spr_spos, 16, 5, .no_action, .s_spos_xdie6, 0, 0}, // s_spos_xdie5
	State{.spr_spos, 17, 5, .no_action, .s_spos_xdie7, 0, 0}, // s_spos_xdie6
	State{.spr_spos, 18, 5, .no_action, .s_spos_xdie8, 0, 0}, // s_spos_xdie7
	State{.spr_spos, 19, 5, .no_action, .s_spos_xdie9, 0, 0}, // s_spos_xdie8
	State{.spr_spos, 20, -1, .no_action, .s_null, 0, 0}, // s_spos_xdie9
	State{.spr_spos, 11, 5, .no_action, .s_spos_raise2, 0, 0}, // s_spos_raise1
	State{.spr_spos, 10, 5, .no_action, .s_spos_raise3, 0, 0}, // s_spos_raise2
	State{.spr_spos, 9, 5, .no_action, .s_spos_raise4, 0, 0}, // s_spos_raise3
	State{.spr_spos, 8, 5, .no_action, .s_spos_raise5, 0, 0}, // s_spos_raise4
	State{.spr_spos, 7, 5, .no_action, .s_spos_run1, 0, 0}, // s_spos_raise5
	State{.spr_vile, 0, 10, .a_look, .s_vile_stnd2, 0, 0}, // s_vile_stnd
	State{.spr_vile, 1, 10, .a_look, .s_vile_stnd, 0, 0}, // s_vile_stnd2
	State{.spr_vile, 0, 2, .a_vilechase, .s_vile_run2, 0, 0}, // s_vile_run1
	State{.spr_vile, 0, 2, .a_vilechase, .s_vile_run3, 0, 0}, // s_vile_run2
	State{.spr_vile, 1, 2, .a_vilechase, .s_vile_run4, 0, 0}, // s_vile_run3
	State{.spr_vile, 1, 2, .a_vilechase, .s_vile_run5, 0, 0}, // s_vile_run4
	State{.spr_vile, 2, 2, .a_vilechase, .s_vile_run6, 0, 0}, // s_vile_run5
	State{.spr_vile, 2, 2, .a_vilechase, .s_vile_run7, 0, 0}, // s_vile_run6
	State{.spr_vile, 3, 2, .a_vilechase, .s_vile_run8, 0, 0}, // s_vile_run7
	State{.spr_vile, 3, 2, .a_vilechase, .s_vile_run9, 0, 0}, // s_vile_run8
	State{.spr_vile, 4, 2, .a_vilechase, .s_vile_run10, 0, 0}, // s_vile_run9
	State{.spr_vile, 4, 2, .a_vilechase, .s_vile_run11, 0, 0}, // s_vile_run10
	State{.spr_vile, 5, 2, .a_vilechase, .s_vile_run12, 0, 0}, // s_vile_run11
	State{.spr_vile, 5, 2, .a_vilechase, .s_vile_run1, 0, 0}, // s_vile_run12
	State{.spr_vile, 32774, 0, .a_vilestart, .s_vile_atk2, 0, 0}, // s_vile_atk1
	State{.spr_vile, 32774, 10, .a_facetarget, .s_vile_atk3, 0, 0}, // s_vile_atk2
	State{.spr_vile, 32775, 8, .a_viletarget, .s_vile_atk4, 0, 0}, // s_vile_atk3
	State{.spr_vile, 32776, 8, .a_facetarget, .s_vile_atk5, 0, 0}, // s_vile_atk4
	State{.spr_vile, 32777, 8, .a_facetarget, .s_vile_atk6, 0, 0}, // s_vile_atk5
	State{.spr_vile, 32778, 8, .a_facetarget, .s_vile_atk7, 0, 0}, // s_vile_atk6
	State{.spr_vile, 32779, 8, .a_facetarget, .s_vile_atk8, 0, 0}, // s_vile_atk7
	State{.spr_vile, 32780, 8, .a_facetarget, .s_vile_atk9, 0, 0}, // s_vile_atk8
	State{.spr_vile, 32781, 8, .a_facetarget, .s_vile_atk10, 0, 0}, // s_vile_atk9
	State{.spr_vile, 32782, 8, .a_vileattack, .s_vile_atk11, 0, 0}, // s_vile_atk10
	State{.spr_vile, 32783, 20, .no_action, .s_vile_run1, 0, 0}, // s_vile_atk11
	State{.spr_vile, 32794, 10, .no_action, .s_vile_heal2, 0, 0}, // s_vile_heal1
	State{.spr_vile, 32795, 10, .no_action, .s_vile_heal3, 0, 0}, // s_vile_heal2
	State{.spr_vile, 32796, 10, .no_action, .s_vile_run1, 0, 0}, // s_vile_heal3
	State{.spr_vile, 16, 5, .no_action, .s_vile_pain2, 0, 0}, // s_vile_pain
	State{.spr_vile, 16, 5, .a_pain, .s_vile_run1, 0, 0}, // s_vile_pain2
	State{.spr_vile, 16, 7, .no_action, .s_vile_die2, 0, 0}, // s_vile_die1
	State{.spr_vile, 17, 7, .a_scream, .s_vile_die3, 0, 0}, // s_vile_die2
	State{.spr_vile, 18, 7, .a_fall, .s_vile_die4, 0, 0}, // s_vile_die3
	State{.spr_vile, 19, 7, .no_action, .s_vile_die5, 0, 0}, // s_vile_die4
	State{.spr_vile, 20, 7, .no_action, .s_vile_die6, 0, 0}, // s_vile_die5
	State{.spr_vile, 21, 7, .no_action, .s_vile_die7, 0, 0}, // s_vile_die6
	State{.spr_vile, 22, 7, .no_action, .s_vile_die8, 0, 0}, // s_vile_die7
	State{.spr_vile, 23, 5, .no_action, .s_vile_die9, 0, 0}, // s_vile_die8
	State{.spr_vile, 24, 5, .no_action, .s_vile_die10, 0, 0}, // s_vile_die9
	State{.spr_vile, 25, -1, .no_action, .s_null, 0, 0}, // s_vile_die10
	State{.spr_fire, 32768, 2, .a_startfire, .s_fire2, 0, 0}, // s_fire1
	State{.spr_fire, 32769, 2, .a_fire, .s_fire3, 0, 0}, // s_fire2
	State{.spr_fire, 32768, 2, .a_fire, .s_fire4, 0, 0}, // s_fire3
	State{.spr_fire, 32769, 2, .a_fire, .s_fire5, 0, 0}, // s_fire4
	State{.spr_fire, 32770, 2, .a_firecrackle, .s_fire6, 0, 0}, // s_fire5
	State{.spr_fire, 32769, 2, .a_fire, .s_fire7, 0, 0}, // s_fire6
	State{.spr_fire, 32770, 2, .a_fire, .s_fire8, 0, 0}, // s_fire7
	State{.spr_fire, 32769, 2, .a_fire, .s_fire9, 0, 0}, // s_fire8
	State{.spr_fire, 32770, 2, .a_fire, .s_fire10, 0, 0}, // s_fire9
	State{.spr_fire, 32771, 2, .a_fire, .s_fire11, 0, 0}, // s_fire10
	State{.spr_fire, 32770, 2, .a_fire, .s_fire12, 0, 0}, // s_fire11
	State{.spr_fire, 32771, 2, .a_fire, .s_fire13, 0, 0}, // s_fire12
	State{.spr_fire, 32770, 2, .a_fire, .s_fire14, 0, 0}, // s_fire13
	State{.spr_fire, 32771, 2, .a_fire, .s_fire15, 0, 0}, // s_fire14
	State{.spr_fire, 32772, 2, .a_fire, .s_fire16, 0, 0}, // s_fire15
	State{.spr_fire, 32771, 2, .a_fire, .s_fire17, 0, 0}, // s_fire16
	State{.spr_fire, 32772, 2, .a_fire, .s_fire18, 0, 0}, // s_fire17
	State{.spr_fire, 32771, 2, .a_fire, .s_fire19, 0, 0}, // s_fire18
	State{.spr_fire, 32772, 2, .a_firecrackle, .s_fire20, 0, 0}, // s_fire19
	State{.spr_fire, 32773, 2, .a_fire, .s_fire21, 0, 0}, // s_fire20
	State{.spr_fire, 32772, 2, .a_fire, .s_fire22, 0, 0}, // s_fire21
	State{.spr_fire, 32773, 2, .a_fire, .s_fire23, 0, 0}, // s_fire22
	State{.spr_fire, 32772, 2, .a_fire, .s_fire24, 0, 0}, // s_fire23
	State{.spr_fire, 32773, 2, .a_fire, .s_fire25, 0, 0}, // s_fire24
	State{.spr_fire, 32774, 2, .a_fire, .s_fire26, 0, 0}, // s_fire25
	State{.spr_fire, 32775, 2, .a_fire, .s_fire27, 0, 0}, // s_fire26
	State{.spr_fire, 32774, 2, .a_fire, .s_fire28, 0, 0}, // s_fire27
	State{.spr_fire, 32775, 2, .a_fire, .s_fire29, 0, 0}, // s_fire28
	State{.spr_fire, 32774, 2, .a_fire, .s_fire30, 0, 0}, // s_fire29
	State{.spr_fire, 32775, 2, .a_fire, .s_null, 0, 0}, // s_fire30
	State{.spr_puff, 1, 4, .no_action, .s_smoke2, 0, 0}, // s_smoke1
	State{.spr_puff, 2, 4, .no_action, .s_smoke3, 0, 0}, // s_smoke2
	State{.spr_puff, 1, 4, .no_action, .s_smoke4, 0, 0}, // s_smoke3
	State{.spr_puff, 2, 4, .no_action, .s_smoke5, 0, 0}, // s_smoke4
	State{.spr_puff, 3, 4, .no_action, .s_null, 0, 0}, // s_smoke5
	State{.spr_fatb, 32768, 2, .a_tracer, .s_tracer2, 0, 0}, // s_tracer
	State{.spr_fatb, 32769, 2, .a_tracer, .s_tracer, 0, 0}, // s_tracer2
	State{.spr_fbxp, 32768, 8, .no_action, .s_traceexp2, 0, 0}, // s_traceexp1
	State{.spr_fbxp, 32769, 6, .no_action, .s_traceexp3, 0, 0}, // s_traceexp2
	State{.spr_fbxp, 32770, 4, .no_action, .s_null, 0, 0}, // s_traceexp3
	State{.spr_skel, 0, 10, .a_look, .s_skel_stnd2, 0, 0}, // s_skel_stnd
	State{.spr_skel, 1, 10, .a_look, .s_skel_stnd, 0, 0}, // s_skel_stnd2
	State{.spr_skel, 0, 2, .a_chase, .s_skel_run2, 0, 0}, // s_skel_run1
	State{.spr_skel, 0, 2, .a_chase, .s_skel_run3, 0, 0}, // s_skel_run2
	State{.spr_skel, 1, 2, .a_chase, .s_skel_run4, 0, 0}, // s_skel_run3
	State{.spr_skel, 1, 2, .a_chase, .s_skel_run5, 0, 0}, // s_skel_run4
	State{.spr_skel, 2, 2, .a_chase, .s_skel_run6, 0, 0}, // s_skel_run5
	State{.spr_skel, 2, 2, .a_chase, .s_skel_run7, 0, 0}, // s_skel_run6
	State{.spr_skel, 3, 2, .a_chase, .s_skel_run8, 0, 0}, // s_skel_run7
	State{.spr_skel, 3, 2, .a_chase, .s_skel_run9, 0, 0}, // s_skel_run8
	State{.spr_skel, 4, 2, .a_chase, .s_skel_run10, 0, 0}, // s_skel_run9
	State{.spr_skel, 4, 2, .a_chase, .s_skel_run11, 0, 0}, // s_skel_run10
	State{.spr_skel, 5, 2, .a_chase, .s_skel_run12, 0, 0}, // s_skel_run11
	State{.spr_skel, 5, 2, .a_chase, .s_skel_run1, 0, 0}, // s_skel_run12
	State{.spr_skel, 6, 0, .a_facetarget, .s_skel_fist2, 0, 0}, // s_skel_fist1
	State{.spr_skel, 6, 6, .a_skelwhoosh, .s_skel_fist3, 0, 0}, // s_skel_fist2
	State{.spr_skel, 7, 6, .a_facetarget, .s_skel_fist4, 0, 0}, // s_skel_fist3
	State{.spr_skel, 8, 6, .a_skelfist, .s_skel_run1, 0, 0}, // s_skel_fist4
	State{.spr_skel, 32777, 0, .a_facetarget, .s_skel_miss2, 0, 0}, // s_skel_miss1
	State{.spr_skel, 32777, 10, .a_facetarget, .s_skel_miss3, 0, 0}, // s_skel_miss2
	State{.spr_skel, 10, 10, .a_skelmissile, .s_skel_miss4, 0, 0}, // s_skel_miss3
	State{.spr_skel, 10, 10, .a_facetarget, .s_skel_run1, 0, 0}, // s_skel_miss4
	State{.spr_skel, 11, 5, .no_action, .s_skel_pain2, 0, 0}, // s_skel_pain
	State{.spr_skel, 11, 5, .a_pain, .s_skel_run1, 0, 0}, // s_skel_pain2
	State{.spr_skel, 11, 7, .no_action, .s_skel_die2, 0, 0}, // s_skel_die1
	State{.spr_skel, 12, 7, .no_action, .s_skel_die3, 0, 0}, // s_skel_die2
	State{.spr_skel, 13, 7, .a_scream, .s_skel_die4, 0, 0}, // s_skel_die3
	State{.spr_skel, 14, 7, .a_fall, .s_skel_die5, 0, 0}, // s_skel_die4
	State{.spr_skel, 15, 7, .no_action, .s_skel_die6, 0, 0}, // s_skel_die5
	State{.spr_skel, 16, -1, .no_action, .s_null, 0, 0}, // s_skel_die6
	State{.spr_skel, 16, 5, .no_action, .s_skel_raise2, 0, 0}, // s_skel_raise1
	State{.spr_skel, 15, 5, .no_action, .s_skel_raise3, 0, 0}, // s_skel_raise2
	State{.spr_skel, 14, 5, .no_action, .s_skel_raise4, 0, 0}, // s_skel_raise3
	State{.spr_skel, 13, 5, .no_action, .s_skel_raise5, 0, 0}, // s_skel_raise4
	State{.spr_skel, 12, 5, .no_action, .s_skel_raise6, 0, 0}, // s_skel_raise5
	State{.spr_skel, 11, 5, .no_action, .s_skel_run1, 0, 0}, // s_skel_raise6
	State{.spr_manf, 32768, 4, .no_action, .s_fatshot2, 0, 0}, // s_fatshot1
	State{.spr_manf, 32769, 4, .no_action, .s_fatshot1, 0, 0}, // s_fatshot2
	State{.spr_misl, 32769, 8, .no_action, .s_fatshotx2, 0, 0}, // s_fatshotx1
	State{.spr_misl, 32770, 6, .no_action, .s_fatshotx3, 0, 0}, // s_fatshotx2
	State{.spr_misl, 32771, 4, .no_action, .s_null, 0, 0}, // s_fatshotx3
	State{.spr_fatt, 0, 15, .a_look, .s_fatt_stnd2, 0, 0}, // s_fatt_stnd
	State{.spr_fatt, 1, 15, .a_look, .s_fatt_stnd, 0, 0}, // s_fatt_stnd2
	State{.spr_fatt, 0, 4, .a_chase, .s_fatt_run2, 0, 0}, // s_fatt_run1
	State{.spr_fatt, 0, 4, .a_chase, .s_fatt_run3, 0, 0}, // s_fatt_run2
	State{.spr_fatt, 1, 4, .a_chase, .s_fatt_run4, 0, 0}, // s_fatt_run3
	State{.spr_fatt, 1, 4, .a_chase, .s_fatt_run5, 0, 0}, // s_fatt_run4
	State{.spr_fatt, 2, 4, .a_chase, .s_fatt_run6, 0, 0}, // s_fatt_run5
	State{.spr_fatt, 2, 4, .a_chase, .s_fatt_run7, 0, 0}, // s_fatt_run6
	State{.spr_fatt, 3, 4, .a_chase, .s_fatt_run8, 0, 0}, // s_fatt_run7
	State{.spr_fatt, 3, 4, .a_chase, .s_fatt_run9, 0, 0}, // s_fatt_run8
	State{.spr_fatt, 4, 4, .a_chase, .s_fatt_run10, 0, 0}, // s_fatt_run9
	State{.spr_fatt, 4, 4, .a_chase, .s_fatt_run11, 0, 0}, // s_fatt_run10
	State{.spr_fatt, 5, 4, .a_chase, .s_fatt_run12, 0, 0}, // s_fatt_run11
	State{.spr_fatt, 5, 4, .a_chase, .s_fatt_run1, 0, 0}, // s_fatt_run12
	State{.spr_fatt, 6, 20, .a_fatraise, .s_fatt_atk2, 0, 0}, // s_fatt_atk1
	State{.spr_fatt, 32775, 10, .a_fatattack1, .s_fatt_atk3, 0, 0}, // s_fatt_atk2
	State{.spr_fatt, 8, 5, .a_facetarget, .s_fatt_atk4, 0, 0}, // s_fatt_atk3
	State{.spr_fatt, 6, 5, .a_facetarget, .s_fatt_atk5, 0, 0}, // s_fatt_atk4
	State{.spr_fatt, 32775, 10, .a_fatattack2, .s_fatt_atk6, 0, 0}, // s_fatt_atk5
	State{.spr_fatt, 8, 5, .a_facetarget, .s_fatt_atk7, 0, 0}, // s_fatt_atk6
	State{.spr_fatt, 6, 5, .a_facetarget, .s_fatt_atk8, 0, 0}, // s_fatt_atk7
	State{.spr_fatt, 32775, 10, .a_fatattack3, .s_fatt_atk9, 0, 0}, // s_fatt_atk8
	State{.spr_fatt, 8, 5, .a_facetarget, .s_fatt_atk10, 0, 0}, // s_fatt_atk9
	State{.spr_fatt, 6, 5, .a_facetarget, .s_fatt_run1, 0, 0}, // s_fatt_atk10
	State{.spr_fatt, 9, 3, .no_action, .s_fatt_pain2, 0, 0}, // s_fatt_pain
	State{.spr_fatt, 9, 3, .a_pain, .s_fatt_run1, 0, 0}, // s_fatt_pain2
	State{.spr_fatt, 10, 6, .no_action, .s_fatt_die2, 0, 0}, // s_fatt_die1
	State{.spr_fatt, 11, 6, .a_scream, .s_fatt_die3, 0, 0}, // s_fatt_die2
	State{.spr_fatt, 12, 6, .a_fall, .s_fatt_die4, 0, 0}, // s_fatt_die3
	State{.spr_fatt, 13, 6, .no_action, .s_fatt_die5, 0, 0}, // s_fatt_die4
	State{.spr_fatt, 14, 6, .no_action, .s_fatt_die6, 0, 0}, // s_fatt_die5
	State{.spr_fatt, 15, 6, .no_action, .s_fatt_die7, 0, 0}, // s_fatt_die6
	State{.spr_fatt, 16, 6, .no_action, .s_fatt_die8, 0, 0}, // s_fatt_die7
	State{.spr_fatt, 17, 6, .no_action, .s_fatt_die9, 0, 0}, // s_fatt_die8
	State{.spr_fatt, 18, 6, .no_action, .s_fatt_die10, 0, 0}, // s_fatt_die9
	State{.spr_fatt, 19, -1, .a_bossdeath, .s_null, 0, 0}, // s_fatt_die10
	State{.spr_fatt, 17, 5, .no_action, .s_fatt_raise2, 0, 0}, // s_fatt_raise1
	State{.spr_fatt, 16, 5, .no_action, .s_fatt_raise3, 0, 0}, // s_fatt_raise2
	State{.spr_fatt, 15, 5, .no_action, .s_fatt_raise4, 0, 0}, // s_fatt_raise3
	State{.spr_fatt, 14, 5, .no_action, .s_fatt_raise5, 0, 0}, // s_fatt_raise4
	State{.spr_fatt, 13, 5, .no_action, .s_fatt_raise6, 0, 0}, // s_fatt_raise5
	State{.spr_fatt, 12, 5, .no_action, .s_fatt_raise7, 0, 0}, // s_fatt_raise6
	State{.spr_fatt, 11, 5, .no_action, .s_fatt_raise8, 0, 0}, // s_fatt_raise7
	State{.spr_fatt, 10, 5, .no_action, .s_fatt_run1, 0, 0}, // s_fatt_raise8
	State{.spr_cpos, 0, 10, .a_look, .s_cpos_stnd2, 0, 0}, // s_cpos_stnd
	State{.spr_cpos, 1, 10, .a_look, .s_cpos_stnd, 0, 0}, // s_cpos_stnd2
	State{.spr_cpos, 0, 3, .a_chase, .s_cpos_run2, 0, 0}, // s_cpos_run1
	State{.spr_cpos, 0, 3, .a_chase, .s_cpos_run3, 0, 0}, // s_cpos_run2
	State{.spr_cpos, 1, 3, .a_chase, .s_cpos_run4, 0, 0}, // s_cpos_run3
	State{.spr_cpos, 1, 3, .a_chase, .s_cpos_run5, 0, 0}, // s_cpos_run4
	State{.spr_cpos, 2, 3, .a_chase, .s_cpos_run6, 0, 0}, // s_cpos_run5
	State{.spr_cpos, 2, 3, .a_chase, .s_cpos_run7, 0, 0}, // s_cpos_run6
	State{.spr_cpos, 3, 3, .a_chase, .s_cpos_run8, 0, 0}, // s_cpos_run7
	State{.spr_cpos, 3, 3, .a_chase, .s_cpos_run1, 0, 0}, // s_cpos_run8
	State{.spr_cpos, 4, 10, .a_facetarget, .s_cpos_atk2, 0, 0}, // s_cpos_atk1
	State{.spr_cpos, 32773, 4, .a_cposattack, .s_cpos_atk3, 0, 0}, // s_cpos_atk2
	State{.spr_cpos, 32772, 4, .a_cposattack, .s_cpos_atk4, 0, 0}, // s_cpos_atk3
	State{.spr_cpos, 5|0x8000, 1, .a_cposrefire, .s_cpos_atk2, 0, 0}, // s_cpos_atk4
	State{.spr_cpos, 6, 3, .no_action, .s_cpos_pain2, 0, 0}, // s_cpos_pain
	State{.spr_cpos, 6, 3, .a_pain, .s_cpos_run1, 0, 0}, // s_cpos_pain2
	State{.spr_cpos, 7, 5, .no_action, .s_cpos_die2, 0, 0}, // s_cpos_die1
	State{.spr_cpos, 8, 5, .a_scream, .s_cpos_die3, 0, 0}, // s_cpos_die2
	State{.spr_cpos, 9, 5, .a_fall, .s_cpos_die4, 0, 0}, // s_cpos_die3
	State{.spr_cpos, 10, 5, .no_action, .s_cpos_die5, 0, 0}, // s_cpos_die4
	State{.spr_cpos, 11, 5, .no_action, .s_cpos_die6, 0, 0}, // s_cpos_die5
	State{.spr_cpos, 12, 5, .no_action, .s_cpos_die7, 0, 0}, // s_cpos_die6
	State{.spr_cpos, 13, -1, .no_action, .s_null, 0, 0}, // s_cpos_die7
	State{.spr_cpos, 14, 5, .no_action, .s_cpos_xdie2, 0, 0}, // s_cpos_xdie1
	State{.spr_cpos, 15, 5, .a_xscream, .s_cpos_xdie3, 0, 0}, // s_cpos_xdie2
	State{.spr_cpos, 16, 5, .a_fall, .s_cpos_xdie4, 0, 0}, // s_cpos_xdie3
	State{.spr_cpos, 17, 5, .no_action, .s_cpos_xdie5, 0, 0}, // s_cpos_xdie4
	State{.spr_cpos, 18, 5, .no_action, .s_cpos_xdie6, 0, 0}, // s_cpos_xdie5
	State{.spr_cpos, 19, -1, .no_action, .s_null, 0, 0}, // s_cpos_xdie6
	State{.spr_cpos, 13, 5, .no_action, .s_cpos_raise2, 0, 0}, // s_cpos_raise1
	State{.spr_cpos, 12, 5, .no_action, .s_cpos_raise3, 0, 0}, // s_cpos_raise2
	State{.spr_cpos, 11, 5, .no_action, .s_cpos_raise4, 0, 0}, // s_cpos_raise3
	State{.spr_cpos, 10, 5, .no_action, .s_cpos_raise5, 0, 0}, // s_cpos_raise4
	State{.spr_cpos, 9, 5, .no_action, .s_cpos_raise6, 0, 0}, // s_cpos_raise5
	State{.spr_cpos, 8, 5, .no_action, .s_cpos_raise7, 0, 0}, // s_cpos_raise6
	State{.spr_cpos, 7, 5, .no_action, .s_cpos_run1, 0, 0}, // s_cpos_raise7
	State{.spr_troo, 0, 10, .a_look, .s_troo_stnd2, 0, 0}, // s_troo_stnd
	State{.spr_troo, 1, 10, .a_look, .s_troo_stnd, 0, 0}, // s_troo_stnd2
	State{.spr_troo, 0, 3, .a_chase, .s_troo_run2, 0, 0}, // s_troo_run1
	State{.spr_troo, 0, 3, .a_chase, .s_troo_run3, 0, 0}, // s_troo_run2
	State{.spr_troo, 1, 3, .a_chase, .s_troo_run4, 0, 0}, // s_troo_run3
	State{.spr_troo, 1, 3, .a_chase, .s_troo_run5, 0, 0}, // s_troo_run4
	State{.spr_troo, 2, 3, .a_chase, .s_troo_run6, 0, 0}, // s_troo_run5
	State{.spr_troo, 2, 3, .a_chase, .s_troo_run7, 0, 0}, // s_troo_run6
	State{.spr_troo, 3, 3, .a_chase, .s_troo_run8, 0, 0}, // s_troo_run7
	State{.spr_troo, 3, 3, .a_chase, .s_troo_run1, 0, 0}, // s_troo_run8
	State{.spr_troo, 4, 8, .a_facetarget, .s_troo_atk2, 0, 0}, // s_troo_atk1
	State{.spr_troo, 5, 8, .a_facetarget, .s_troo_atk3, 0, 0}, // s_troo_atk2
	State{.spr_troo, 6, 6, .a_troopattack, .s_troo_run1, 0, 0}, // s_troo_atk3
	State{.spr_troo, 7, 2, .no_action, .s_troo_pain2, 0, 0}, // s_troo_pain
	State{.spr_troo, 7, 2, .a_pain, .s_troo_run1, 0, 0}, // s_troo_pain2
	State{.spr_troo, 8, 8, .no_action, .s_troo_die2, 0, 0}, // s_troo_die1
	State{.spr_troo, 9, 8, .a_scream, .s_troo_die3, 0, 0}, // s_troo_die2
	State{.spr_troo, 10, 6, .no_action, .s_troo_die4, 0, 0}, // s_troo_die3
	State{.spr_troo, 11, 6, .a_fall, .s_troo_die5, 0, 0}, // s_troo_die4
	State{.spr_troo, 12, -1, .no_action, .s_null, 0, 0}, // s_troo_die5
	State{.spr_troo, 13, 5, .no_action, .s_troo_xdie2, 0, 0}, // s_troo_xdie1
	State{.spr_troo, 14, 5, .a_xscream, .s_troo_xdie3, 0, 0}, // s_troo_xdie2
	State{.spr_troo, 15, 5, .no_action, .s_troo_xdie4, 0, 0}, // s_troo_xdie3
	State{.spr_troo, 16, 5, .a_fall, .s_troo_xdie5, 0, 0}, // s_troo_xdie4
	State{.spr_troo, 17, 5, .no_action, .s_troo_xdie6, 0, 0}, // s_troo_xdie5
	State{.spr_troo, 18, 5, .no_action, .s_troo_xdie7, 0, 0}, // s_troo_xdie6
	State{.spr_troo, 19, 5, .no_action, .s_troo_xdie8, 0, 0}, // s_troo_xdie7
	State{.spr_troo, 20, -1, .no_action, .s_null, 0, 0}, // s_troo_xdie8
	State{.spr_troo, 12, 8, .no_action, .s_troo_raise2, 0, 0}, // s_troo_raise1
	State{.spr_troo, 11, 8, .no_action, .s_troo_raise3, 0, 0}, // s_troo_raise2
	State{.spr_troo, 10, 6, .no_action, .s_troo_raise4, 0, 0}, // s_troo_raise3
	State{.spr_troo, 9, 6, .no_action, .s_troo_raise5, 0, 0}, // s_troo_raise4
	State{.spr_troo, 8, 6, .no_action, .s_troo_run1, 0, 0}, // s_troo_raise5
	State{.spr_sarg, 0, 10, .a_look, .s_sarg_stnd2, 0, 0}, // s_sarg_stnd
	State{.spr_sarg, 1, 10, .a_look, .s_sarg_stnd, 0, 0}, // s_sarg_stnd2
	State{.spr_sarg, 0, 2, .a_chase, .s_sarg_run2, 0, 0}, // s_sarg_run1
	State{.spr_sarg, 0, 2, .a_chase, .s_sarg_run3, 0, 0}, // s_sarg_run2
	State{.spr_sarg, 1, 2, .a_chase, .s_sarg_run4, 0, 0}, // s_sarg_run3
	State{.spr_sarg, 1, 2, .a_chase, .s_sarg_run5, 0, 0}, // s_sarg_run4
	State{.spr_sarg, 2, 2, .a_chase, .s_sarg_run6, 0, 0}, // s_sarg_run5
	State{.spr_sarg, 2, 2, .a_chase, .s_sarg_run7, 0, 0}, // s_sarg_run6
	State{.spr_sarg, 3, 2, .a_chase, .s_sarg_run8, 0, 0}, // s_sarg_run7
	State{.spr_sarg, 3, 2, .a_chase, .s_sarg_run1, 0, 0}, // s_sarg_run8
	State{.spr_sarg, 4, 8, .a_facetarget, .s_sarg_atk2, 0, 0}, // s_sarg_atk1
	State{.spr_sarg, 5, 8, .a_facetarget, .s_sarg_atk3, 0, 0}, // s_sarg_atk2
	State{.spr_sarg, 6, 8, .a_sargattack, .s_sarg_run1, 0, 0}, // s_sarg_atk3
	State{.spr_sarg, 7, 2, .no_action, .s_sarg_pain2, 0, 0}, // s_sarg_pain
	State{.spr_sarg, 7, 2, .a_pain, .s_sarg_run1, 0, 0}, // s_sarg_pain2
	State{.spr_sarg, 8, 8, .no_action, .s_sarg_die2, 0, 0}, // s_sarg_die1
	State{.spr_sarg, 9, 8, .a_scream, .s_sarg_die3, 0, 0}, // s_sarg_die2
	State{.spr_sarg, 10, 4, .no_action, .s_sarg_die4, 0, 0}, // s_sarg_die3
	State{.spr_sarg, 11, 4, .a_fall, .s_sarg_die5, 0, 0}, // s_sarg_die4
	State{.spr_sarg, 12, 4, .no_action, .s_sarg_die6, 0, 0}, // s_sarg_die5
	State{.spr_sarg, 13, -1, .no_action, .s_null, 0, 0}, // s_sarg_die6
	State{.spr_sarg, 13, 5, .no_action, .s_sarg_raise2, 0, 0}, // s_sarg_raise1
	State{.spr_sarg, 12, 5, .no_action, .s_sarg_raise3, 0, 0}, // s_sarg_raise2
	State{.spr_sarg, 11, 5, .no_action, .s_sarg_raise4, 0, 0}, // s_sarg_raise3
	State{.spr_sarg, 10, 5, .no_action, .s_sarg_raise5, 0, 0}, // s_sarg_raise4
	State{.spr_sarg, 9, 5, .no_action, .s_sarg_raise6, 0, 0}, // s_sarg_raise5
	State{.spr_sarg, 8, 5, .no_action, .s_sarg_run1, 0, 0}, // s_sarg_raise6
	State{.spr_head, 0, 10, .a_look, .s_head_stnd, 0, 0}, // s_head_stnd
	State{.spr_head, 0, 3, .a_chase, .s_head_run1, 0, 0}, // s_head_run1
	State{.spr_head, 1, 5, .a_facetarget, .s_head_atk2, 0, 0}, // s_head_atk1
	State{.spr_head, 2, 5, .a_facetarget, .s_head_atk3, 0, 0}, // s_head_atk2
	State{.spr_head, 32771, 5, .a_headattack, .s_head_run1, 0, 0}, // s_head_atk3
	State{.spr_head, 4, 3, .no_action, .s_head_pain2, 0, 0}, // s_head_pain
	State{.spr_head, 4, 3, .a_pain, .s_head_pain3, 0, 0}, // s_head_pain2
	State{.spr_head, 5, 6, .no_action, .s_head_run1, 0, 0}, // s_head_pain3
	State{.spr_head, 6, 8, .no_action, .s_head_die2, 0, 0}, // s_head_die1
	State{.spr_head, 7, 8, .a_scream, .s_head_die3, 0, 0}, // s_head_die2
	State{.spr_head, 8, 8, .no_action, .s_head_die4, 0, 0}, // s_head_die3
	State{.spr_head, 9, 8, .no_action, .s_head_die5, 0, 0}, // s_head_die4
	State{.spr_head, 10, 8, .a_fall, .s_head_die6, 0, 0}, // s_head_die5
	State{.spr_head, 11, -1, .no_action, .s_null, 0, 0}, // s_head_die6
	State{.spr_head, 11, 8, .no_action, .s_head_raise2, 0, 0}, // s_head_raise1
	State{.spr_head, 10, 8, .no_action, .s_head_raise3, 0, 0}, // s_head_raise2
	State{.spr_head, 9, 8, .no_action, .s_head_raise4, 0, 0}, // s_head_raise3
	State{.spr_head, 8, 8, .no_action, .s_head_raise5, 0, 0}, // s_head_raise4
	State{.spr_head, 7, 8, .no_action, .s_head_raise6, 0, 0}, // s_head_raise5
	State{.spr_head, 6, 8, .no_action, .s_head_run1, 0, 0}, // s_head_raise6
	State{.spr_bal7, 32768, 4, .no_action, .s_brball2, 0, 0}, // s_brball1
	State{.spr_bal7, 32769, 4, .no_action, .s_brball1, 0, 0}, // s_brball2
	State{.spr_bal7, 32770, 6, .no_action, .s_brballx2, 0, 0}, // s_brballx1
	State{.spr_bal7, 32771, 6, .no_action, .s_brballx3, 0, 0}, // s_brballx2
	State{.spr_bal7, 32772, 6, .no_action, .s_null, 0, 0}, // s_brballx3
	State{.spr_boss, 0, 10, .a_look, .s_boss_stnd2, 0, 0}, // s_boss_stnd
	State{.spr_boss, 1, 10, .a_look, .s_boss_stnd, 0, 0}, // s_boss_stnd2
	State{.spr_boss, 0, 3, .a_chase, .s_boss_run2, 0, 0}, // s_boss_run1
	State{.spr_boss, 0, 3, .a_chase, .s_boss_run3, 0, 0}, // s_boss_run2
	State{.spr_boss, 1, 3, .a_chase, .s_boss_run4, 0, 0}, // s_boss_run3
	State{.spr_boss, 1, 3, .a_chase, .s_boss_run5, 0, 0}, // s_boss_run4
	State{.spr_boss, 2, 3, .a_chase, .s_boss_run6, 0, 0}, // s_boss_run5
	State{.spr_boss, 2, 3, .a_chase, .s_boss_run7, 0, 0}, // s_boss_run6
	State{.spr_boss, 3, 3, .a_chase, .s_boss_run8, 0, 0}, // s_boss_run7
	State{.spr_boss, 3, 3, .a_chase, .s_boss_run1, 0, 0}, // s_boss_run8
	State{.spr_boss, 4, 8, .a_facetarget, .s_boss_atk2, 0, 0}, // s_boss_atk1
	State{.spr_boss, 5, 8, .a_facetarget, .s_boss_atk3, 0, 0}, // s_boss_atk2
	State{.spr_boss, 6, 8, .a_bruisattack, .s_boss_run1, 0, 0}, // s_boss_atk3
	State{.spr_boss, 7, 2, .no_action, .s_boss_pain2, 0, 0}, // s_boss_pain
	State{.spr_boss, 7, 2, .a_pain, .s_boss_run1, 0, 0}, // s_boss_pain2
	State{.spr_boss, 8, 8, .no_action, .s_boss_die2, 0, 0}, // s_boss_die1
	State{.spr_boss, 9, 8, .a_scream, .s_boss_die3, 0, 0}, // s_boss_die2
	State{.spr_boss, 10, 8, .no_action, .s_boss_die4, 0, 0}, // s_boss_die3
	State{.spr_boss, 11, 8, .a_fall, .s_boss_die5, 0, 0}, // s_boss_die4
	State{.spr_boss, 12, 8, .no_action, .s_boss_die6, 0, 0}, // s_boss_die5
	State{.spr_boss, 13, 8, .no_action, .s_boss_die7, 0, 0}, // s_boss_die6
	State{.spr_boss, 14, -1, .a_bossdeath, .s_null, 0, 0}, // s_boss_die7
	State{.spr_boss, 14, 8, .no_action, .s_boss_raise2, 0, 0}, // s_boss_raise1
	State{.spr_boss, 13, 8, .no_action, .s_boss_raise3, 0, 0}, // s_boss_raise2
	State{.spr_boss, 12, 8, .no_action, .s_boss_raise4, 0, 0}, // s_boss_raise3
	State{.spr_boss, 11, 8, .no_action, .s_boss_raise5, 0, 0}, // s_boss_raise4
	State{.spr_boss, 10, 8, .no_action, .s_boss_raise6, 0, 0}, // s_boss_raise5
	State{.spr_boss, 9, 8, .no_action, .s_boss_raise7, 0, 0}, // s_boss_raise6
	State{.spr_boss, 8, 8, .no_action, .s_boss_run1, 0, 0}, // s_boss_raise7
	State{.spr_bos2, 0, 10, .a_look, .s_bos2_stnd2, 0, 0}, // s_bos2_stnd
	State{.spr_bos2, 1, 10, .a_look, .s_bos2_stnd, 0, 0}, // s_bos2_stnd2
	State{.spr_bos2, 0, 3, .a_chase, .s_bos2_run2, 0, 0}, // s_bos2_run1
	State{.spr_bos2, 0, 3, .a_chase, .s_bos2_run3, 0, 0}, // s_bos2_run2
	State{.spr_bos2, 1, 3, .a_chase, .s_bos2_run4, 0, 0}, // s_bos2_run3
	State{.spr_bos2, 1, 3, .a_chase, .s_bos2_run5, 0, 0}, // s_bos2_run4
	State{.spr_bos2, 2, 3, .a_chase, .s_bos2_run6, 0, 0}, // s_bos2_run5
	State{.spr_bos2, 2, 3, .a_chase, .s_bos2_run7, 0, 0}, // s_bos2_run6
	State{.spr_bos2, 3, 3, .a_chase, .s_bos2_run8, 0, 0}, // s_bos2_run7
	State{.spr_bos2, 3, 3, .a_chase, .s_bos2_run1, 0, 0}, // s_bos2_run8
	State{.spr_bos2, 4, 8, .a_facetarget, .s_bos2_atk2, 0, 0}, // s_bos2_atk1
	State{.spr_bos2, 5, 8, .a_facetarget, .s_bos2_atk3, 0, 0}, // s_bos2_atk2
	State{.spr_bos2, 6, 8, .a_bruisattack, .s_bos2_run1, 0, 0}, // s_bos2_atk3
	State{.spr_bos2, 7, 2, .no_action, .s_bos2_pain2, 0, 0}, // s_bos2_pain
	State{.spr_bos2, 7, 2, .a_pain, .s_bos2_run1, 0, 0}, // s_bos2_pain2
	State{.spr_bos2, 8, 8, .no_action, .s_bos2_die2, 0, 0}, // s_bos2_die1
	State{.spr_bos2, 9, 8, .a_scream, .s_bos2_die3, 0, 0}, // s_bos2_die2
	State{.spr_bos2, 10, 8, .no_action, .s_bos2_die4, 0, 0}, // s_bos2_die3
	State{.spr_bos2, 11, 8, .a_fall, .s_bos2_die5, 0, 0}, // s_bos2_die4
	State{.spr_bos2, 12, 8, .no_action, .s_bos2_die6, 0, 0}, // s_bos2_die5
	State{.spr_bos2, 13, 8, .no_action, .s_bos2_die7, 0, 0}, // s_bos2_die6
	State{.spr_bos2, 14, -1, .no_action, .s_null, 0, 0}, // s_bos2_die7
	State{.spr_bos2, 14, 8, .no_action, .s_bos2_raise2, 0, 0}, // s_bos2_raise1
	State{.spr_bos2, 13, 8, .no_action, .s_bos2_raise3, 0, 0}, // s_bos2_raise2
	State{.spr_bos2, 12, 8, .no_action, .s_bos2_raise4, 0, 0}, // s_bos2_raise3
	State{.spr_bos2, 11, 8, .no_action, .s_bos2_raise5, 0, 0}, // s_bos2_raise4
	State{.spr_bos2, 10, 8, .no_action, .s_bos2_raise6, 0, 0}, // s_bos2_raise5
	State{.spr_bos2, 9, 8, .no_action, .s_bos2_raise7, 0, 0}, // s_bos2_raise6
	State{.spr_bos2, 8, 8, .no_action, .s_bos2_run1, 0, 0}, // s_bos2_raise7
	State{.spr_skul, 32768, 10, .a_look, .s_skull_stnd2, 0, 0}, // s_skull_stnd
	State{.spr_skul, 32769, 10, .a_look, .s_skull_stnd, 0, 0}, // s_skull_stnd2
	State{.spr_skul, 32768, 6, .a_chase, .s_skull_run2, 0, 0}, // s_skull_run1
	State{.spr_skul, 32769, 6, .a_chase, .s_skull_run1, 0, 0}, // s_skull_run2
	State{.spr_skul, 32770, 10, .a_facetarget, .s_skull_atk2, 0, 0}, // s_skull_atk1
	State{.spr_skul, 32771, 4, .a_skullattack, .s_skull_atk3, 0, 0}, // s_skull_atk2
	State{.spr_skul, 32770, 4, .no_action, .s_skull_atk4, 0, 0}, // s_skull_atk3
	State{.spr_skul, 32771, 4, .no_action, .s_skull_atk3, 0, 0}, // s_skull_atk4
	State{.spr_skul, 32772, 3, .no_action, .s_skull_pain2, 0, 0}, // s_skull_pain
	State{.spr_skul, 32772, 3, .a_pain, .s_skull_run1, 0, 0}, // s_skull_pain2
	State{.spr_skul, 32773, 6, .no_action, .s_skull_die2, 0, 0}, // s_skull_die1
	State{.spr_skul, 32774, 6, .a_scream, .s_skull_die3, 0, 0}, // s_skull_die2
	State{.spr_skul, 32775, 6, .no_action, .s_skull_die4, 0, 0}, // s_skull_die3
	State{.spr_skul, 32776, 6, .a_fall, .s_skull_die5, 0, 0}, // s_skull_die4
	State{.spr_skul, 9, 6, .no_action, .s_skull_die6, 0, 0}, // s_skull_die5
	State{.spr_skul, 10, 6, .no_action, .s_null, 0, 0}, // s_skull_die6
	State{.spr_spid, 0, 10, .a_look, .s_spid_stnd2, 0, 0}, // s_spid_stnd
	State{.spr_spid, 1, 10, .a_look, .s_spid_stnd, 0, 0}, // s_spid_stnd2
	State{.spr_spid, 0, 3, .a_metal, .s_spid_run2, 0, 0}, // s_spid_run1
	State{.spr_spid, 0, 3, .a_chase, .s_spid_run3, 0, 0}, // s_spid_run2
	State{.spr_spid, 1, 3, .a_chase, .s_spid_run4, 0, 0}, // s_spid_run3
	State{.spr_spid, 1, 3, .a_chase, .s_spid_run5, 0, 0}, // s_spid_run4
	State{.spr_spid, 2, 3, .a_metal, .s_spid_run6, 0, 0}, // s_spid_run5
	State{.spr_spid, 2, 3, .a_chase, .s_spid_run7, 0, 0}, // s_spid_run6
	State{.spr_spid, 3, 3, .a_chase, .s_spid_run8, 0, 0}, // s_spid_run7
	State{.spr_spid, 3, 3, .a_chase, .s_spid_run9, 0, 0}, // s_spid_run8
	State{.spr_spid, 4, 3, .a_metal, .s_spid_run10, 0, 0}, // s_spid_run9
	State{.spr_spid, 4, 3, .a_chase, .s_spid_run11, 0, 0}, // s_spid_run10
	State{.spr_spid, 5, 3, .a_chase, .s_spid_run12, 0, 0}, // s_spid_run11
	State{.spr_spid, 5, 3, .a_chase, .s_spid_run1, 0, 0}, // s_spid_run12
	State{.spr_spid, 32768, 20, .a_facetarget, .s_spid_atk2, 0, 0}, // s_spid_atk1
	State{.spr_spid, 32774, 4, .a_sposattack, .s_spid_atk3, 0, 0}, // s_spid_atk2
	State{.spr_spid, 32775, 4, .a_sposattack, .s_spid_atk4, 0, 0}, // s_spid_atk3
	State{.spr_spid, 32775, 1, .a_spidrefire, .s_spid_atk2, 0, 0}, // s_spid_atk4
	State{.spr_spid, 8, 3, .no_action, .s_spid_pain2, 0, 0}, // s_spid_pain
	State{.spr_spid, 8, 3, .a_pain, .s_spid_run1, 0, 0}, // s_spid_pain2
	State{.spr_spid, 9, 20, .a_scream, .s_spid_die2, 0, 0}, // s_spid_die1
	State{.spr_spid, 10, 10, .a_fall, .s_spid_die3, 0, 0}, // s_spid_die2
	State{.spr_spid, 11, 10, .no_action, .s_spid_die4, 0, 0}, // s_spid_die3
	State{.spr_spid, 12, 10, .no_action, .s_spid_die5, 0, 0}, // s_spid_die4
	State{.spr_spid, 13, 10, .no_action, .s_spid_die6, 0, 0}, // s_spid_die5
	State{.spr_spid, 14, 10, .no_action, .s_spid_die7, 0, 0}, // s_spid_die6
	State{.spr_spid, 15, 10, .no_action, .s_spid_die8, 0, 0}, // s_spid_die7
	State{.spr_spid, 16, 10, .no_action, .s_spid_die9, 0, 0}, // s_spid_die8
	State{.spr_spid, 17, 10, .no_action, .s_spid_die10, 0, 0}, // s_spid_die9
	State{.spr_spid, 18, 30, .no_action, .s_spid_die11, 0, 0}, // s_spid_die10
	State{.spr_spid, 18, -1, .a_bossdeath, .s_null, 0, 0}, // s_spid_die11
	State{.spr_bspi, 0, 10, .a_look, .s_bspi_stnd2, 0, 0}, // s_bspi_stnd
	State{.spr_bspi, 1, 10, .a_look, .s_bspi_stnd, 0, 0}, // s_bspi_stnd2
	State{.spr_bspi, 0, 20, .no_action, .s_bspi_run1, 0, 0}, // s_bspi_sight
	State{.spr_bspi, 0, 3, .a_babymetal, .s_bspi_run2, 0, 0}, // s_bspi_run1
	State{.spr_bspi, 0, 3, .a_chase, .s_bspi_run3, 0, 0}, // s_bspi_run2
	State{.spr_bspi, 1, 3, .a_chase, .s_bspi_run4, 0, 0}, // s_bspi_run3
	State{.spr_bspi, 1, 3, .a_chase, .s_bspi_run5, 0, 0}, // s_bspi_run4
	State{.spr_bspi, 2, 3, .a_chase, .s_bspi_run6, 0, 0}, // s_bspi_run5
	State{.spr_bspi, 2, 3, .a_chase, .s_bspi_run7, 0, 0}, // s_bspi_run6
	State{.spr_bspi, 3, 3, .a_babymetal, .s_bspi_run8, 0, 0}, // s_bspi_run7
	State{.spr_bspi, 3, 3, .a_chase, .s_bspi_run9, 0, 0}, // s_bspi_run8
	State{.spr_bspi, 4, 3, .a_chase, .s_bspi_run10, 0, 0}, // s_bspi_run9
	State{.spr_bspi, 4, 3, .a_chase, .s_bspi_run11, 0, 0}, // s_bspi_run10
	State{.spr_bspi, 5, 3, .a_chase, .s_bspi_run12, 0, 0}, // s_bspi_run11
	State{.spr_bspi, 5, 3, .a_chase, .s_bspi_run1, 0, 0}, // s_bspi_run12
	State{.spr_bspi, 32768, 20, .a_facetarget, .s_bspi_atk2, 0, 0}, // s_bspi_atk1
	State{.spr_bspi, 32774, 4, .a_bspiattack, .s_bspi_atk3, 0, 0}, // s_bspi_atk2
	State{.spr_bspi, 32775, 4, .no_action, .s_bspi_atk4, 0, 0}, // s_bspi_atk3
	State{.spr_bspi, 32775, 1, .a_spidrefire, .s_bspi_atk2, 0, 0}, // s_bspi_atk4
	State{.spr_bspi, 8, 3, .no_action, .s_bspi_pain2, 0, 0}, // s_bspi_pain
	State{.spr_bspi, 8, 3, .a_pain, .s_bspi_run1, 0, 0}, // s_bspi_pain2
	State{.spr_bspi, 9, 20, .a_scream, .s_bspi_die2, 0, 0}, // s_bspi_die1
	State{.spr_bspi, 10, 7, .a_fall, .s_bspi_die3, 0, 0}, // s_bspi_die2
	State{.spr_bspi, 11, 7, .no_action, .s_bspi_die4, 0, 0}, // s_bspi_die3
	State{.spr_bspi, 12, 7, .no_action, .s_bspi_die5, 0, 0}, // s_bspi_die4
	State{.spr_bspi, 13, 7, .no_action, .s_bspi_die6, 0, 0}, // s_bspi_die5
	State{.spr_bspi, 14, 7, .no_action, .s_bspi_die7, 0, 0}, // s_bspi_die6
	State{.spr_bspi, 15, -1, .a_bossdeath, .s_null, 0, 0}, // s_bspi_die7
	State{.spr_bspi, 15, 5, .no_action, .s_bspi_raise2, 0, 0}, // s_bspi_raise1
	State{.spr_bspi, 14, 5, .no_action, .s_bspi_raise3, 0, 0}, // s_bspi_raise2
	State{.spr_bspi, 13, 5, .no_action, .s_bspi_raise4, 0, 0}, // s_bspi_raise3
	State{.spr_bspi, 12, 5, .no_action, .s_bspi_raise5, 0, 0}, // s_bspi_raise4
	State{.spr_bspi, 11, 5, .no_action, .s_bspi_raise6, 0, 0}, // s_bspi_raise5
	State{.spr_bspi, 10, 5, .no_action, .s_bspi_raise7, 0, 0}, // s_bspi_raise6
	State{.spr_bspi, 9, 5, .no_action, .s_bspi_run1, 0, 0}, // s_bspi_raise7
	State{.spr_apls, 32768, 5, .no_action, .s_arach_plaz2, 0, 0}, // s_arach_plaz
	State{.spr_apls, 32769, 5, .no_action, .s_arach_plaz, 0, 0}, // s_arach_plaz2
	State{.spr_apbx, 32768, 5, .no_action, .s_arach_plex2, 0, 0}, // s_arach_plex
	State{.spr_apbx, 32769, 5, .no_action, .s_arach_plex3, 0, 0}, // s_arach_plex2
	State{.spr_apbx, 32770, 5, .no_action, .s_arach_plex4, 0, 0}, // s_arach_plex3
	State{.spr_apbx, 32771, 5, .no_action, .s_arach_plex5, 0, 0}, // s_arach_plex4
	State{.spr_apbx, 32772, 5, .no_action, .s_null, 0, 0}, // s_arach_plex5
	State{.spr_cybr, 0, 10, .a_look, .s_cyber_stnd2, 0, 0}, // s_cyber_stnd
	State{.spr_cybr, 1, 10, .a_look, .s_cyber_stnd, 0, 0}, // s_cyber_stnd2
	State{.spr_cybr, 0, 3, .a_hoof, .s_cyber_run2, 0, 0}, // s_cyber_run1
	State{.spr_cybr, 0, 3, .a_chase, .s_cyber_run3, 0, 0}, // s_cyber_run2
	State{.spr_cybr, 1, 3, .a_chase, .s_cyber_run4, 0, 0}, // s_cyber_run3
	State{.spr_cybr, 1, 3, .a_chase, .s_cyber_run5, 0, 0}, // s_cyber_run4
	State{.spr_cybr, 2, 3, .a_chase, .s_cyber_run6, 0, 0}, // s_cyber_run5
	State{.spr_cybr, 2, 3, .a_chase, .s_cyber_run7, 0, 0}, // s_cyber_run6
	State{.spr_cybr, 3, 3, .a_metal, .s_cyber_run8, 0, 0}, // s_cyber_run7
	State{.spr_cybr, 3, 3, .a_chase, .s_cyber_run1, 0, 0}, // s_cyber_run8
	State{.spr_cybr, 4, 6, .a_facetarget, .s_cyber_atk2, 0, 0}, // s_cyber_atk1
	State{.spr_cybr, 5|0x8000, 12, .a_cyberattack, .s_cyber_atk3, 0, 0}, // s_cyber_atk2
	State{.spr_cybr, 4, 12, .a_facetarget, .s_cyber_atk4, 0, 0}, // s_cyber_atk3
	State{.spr_cybr, 5|0x8000, 12, .a_cyberattack, .s_cyber_atk5, 0, 0}, // s_cyber_atk4
	State{.spr_cybr, 4, 12, .a_facetarget, .s_cyber_atk6, 0, 0}, // s_cyber_atk5
	State{.spr_cybr, 5|0x8000, 12, .a_cyberattack, .s_cyber_run1, 0, 0}, // s_cyber_atk6
	State{.spr_cybr, 6, 10, .a_pain, .s_cyber_run1, 0, 0}, // s_cyber_pain
	State{.spr_cybr, 7, 10, .no_action, .s_cyber_die2, 0, 0}, // s_cyber_die1
	State{.spr_cybr, 8, 10, .a_scream, .s_cyber_die3, 0, 0}, // s_cyber_die2
	State{.spr_cybr, 9, 10, .no_action, .s_cyber_die4, 0, 0}, // s_cyber_die3
	State{.spr_cybr, 10, 10, .no_action, .s_cyber_die5, 0, 0}, // s_cyber_die4
	State{.spr_cybr, 11, 10, .no_action, .s_cyber_die6, 0, 0}, // s_cyber_die5
	State{.spr_cybr, 12, 10, .a_fall, .s_cyber_die7, 0, 0}, // s_cyber_die6
	State{.spr_cybr, 13, 10, .no_action, .s_cyber_die8, 0, 0}, // s_cyber_die7
	State{.spr_cybr, 14, 10, .no_action, .s_cyber_die9, 0, 0}, // s_cyber_die8
	State{.spr_cybr, 15, 30, .no_action, .s_cyber_die10, 0, 0}, // s_cyber_die9
	State{.spr_cybr, 15, -1, .a_bossdeath, .s_null, 0, 0}, // s_cyber_die10
	State{.spr_pain, 0, 10, .a_look, .s_pain_stnd, 0, 0}, // s_pain_stnd
	State{.spr_pain, 0, 3, .a_chase, .s_pain_run2, 0, 0}, // s_pain_run1
	State{.spr_pain, 0, 3, .a_chase, .s_pain_run3, 0, 0}, // s_pain_run2
	State{.spr_pain, 1, 3, .a_chase, .s_pain_run4, 0, 0}, // s_pain_run3
	State{.spr_pain, 1, 3, .a_chase, .s_pain_run5, 0, 0}, // s_pain_run4
	State{.spr_pain, 2, 3, .a_chase, .s_pain_run6, 0, 0}, // s_pain_run5
	State{.spr_pain, 2, 3, .a_chase, .s_pain_run1, 0, 0}, // s_pain_run6
	State{.spr_pain, 3, 5, .a_facetarget, .s_pain_atk2, 0, 0}, // s_pain_atk1
	State{.spr_pain, 4, 5, .a_facetarget, .s_pain_atk3, 0, 0}, // s_pain_atk2
	State{.spr_pain, 32773, 5, .a_facetarget, .s_pain_atk4, 0, 0}, // s_pain_atk3
	State{.spr_pain, 32773, 0, .a_painattack, .s_pain_run1, 0, 0}, // s_pain_atk4
	State{.spr_pain, 6, 6, .no_action, .s_pain_pain2, 0, 0}, // s_pain_pain
	State{.spr_pain, 6, 6, .a_pain, .s_pain_run1, 0, 0}, // s_pain_pain2
	State{.spr_pain, 32775, 8, .no_action, .s_pain_die2, 0, 0}, // s_pain_die1
	State{.spr_pain, 32776, 8, .a_scream, .s_pain_die3, 0, 0}, // s_pain_die2
	State{.spr_pain, 32777, 8, .no_action, .s_pain_die4, 0, 0}, // s_pain_die3
	State{.spr_pain, 32778, 8, .no_action, .s_pain_die5, 0, 0}, // s_pain_die4
	State{.spr_pain, 32779, 8, .a_paindie, .s_pain_die6, 0, 0}, // s_pain_die5
	State{.spr_pain, 32780, 8, .no_action, .s_null, 0, 0}, // s_pain_die6
	State{.spr_pain, 12, 8, .no_action, .s_pain_raise2, 0, 0}, // s_pain_raise1
	State{.spr_pain, 11, 8, .no_action, .s_pain_raise3, 0, 0}, // s_pain_raise2
	State{.spr_pain, 10, 8, .no_action, .s_pain_raise4, 0, 0}, // s_pain_raise3
	State{.spr_pain, 9, 8, .no_action, .s_pain_raise5, 0, 0}, // s_pain_raise4
	State{.spr_pain, 8, 8, .no_action, .s_pain_raise6, 0, 0}, // s_pain_raise5
	State{.spr_pain, 7, 8, .no_action, .s_pain_run1, 0, 0}, // s_pain_raise6
	State{.spr_sswv, 0, 10, .a_look, .s_sswv_stnd2, 0, 0}, // s_sswv_stnd
	State{.spr_sswv, 1, 10, .a_look, .s_sswv_stnd, 0, 0}, // s_sswv_stnd2
	State{.spr_sswv, 0, 3, .a_chase, .s_sswv_run2, 0, 0}, // s_sswv_run1
	State{.spr_sswv, 0, 3, .a_chase, .s_sswv_run3, 0, 0}, // s_sswv_run2
	State{.spr_sswv, 1, 3, .a_chase, .s_sswv_run4, 0, 0}, // s_sswv_run3
	State{.spr_sswv, 1, 3, .a_chase, .s_sswv_run5, 0, 0}, // s_sswv_run4
	State{.spr_sswv, 2, 3, .a_chase, .s_sswv_run6, 0, 0}, // s_sswv_run5
	State{.spr_sswv, 2, 3, .a_chase, .s_sswv_run7, 0, 0}, // s_sswv_run6
	State{.spr_sswv, 3, 3, .a_chase, .s_sswv_run8, 0, 0}, // s_sswv_run7
	State{.spr_sswv, 3, 3, .a_chase, .s_sswv_run1, 0, 0}, // s_sswv_run8
	State{.spr_sswv, 4, 10, .a_facetarget, .s_sswv_atk2, 0, 0}, // s_sswv_atk1
	State{.spr_sswv, 5, 10, .a_facetarget, .s_sswv_atk3, 0, 0}, // s_sswv_atk2
	State{.spr_sswv, 32774, 4, .a_cposattack, .s_sswv_atk4, 0, 0}, // s_sswv_atk3
	State{.spr_sswv, 5, 6, .a_facetarget, .s_sswv_atk5, 0, 0}, // s_sswv_atk4
	State{.spr_sswv, 32774, 4, .a_cposattack, .s_sswv_atk6, 0, 0}, // s_sswv_atk5
	State{.spr_sswv, 5, 1, .a_cposrefire, .s_sswv_atk2, 0, 0}, // s_sswv_atk6
	State{.spr_sswv, 7, 3, .no_action, .s_sswv_pain2, 0, 0}, // s_sswv_pain
	State{.spr_sswv, 7, 3, .a_pain, .s_sswv_run1, 0, 0}, // s_sswv_pain2
	State{.spr_sswv, 8, 5, .no_action, .s_sswv_die2, 0, 0}, // s_sswv_die1
	State{.spr_sswv, 9, 5, .a_scream, .s_sswv_die3, 0, 0}, // s_sswv_die2
	State{.spr_sswv, 10, 5, .a_fall, .s_sswv_die4, 0, 0}, // s_sswv_die3
	State{.spr_sswv, 11, 5, .no_action, .s_sswv_die5, 0, 0}, // s_sswv_die4
	State{.spr_sswv, 12, -1, .no_action, .s_null, 0, 0}, // s_sswv_die5
	State{.spr_sswv, 13, 5, .no_action, .s_sswv_xdie2, 0, 0}, // s_sswv_xdie1
	State{.spr_sswv, 14, 5, .a_xscream, .s_sswv_xdie3, 0, 0}, // s_sswv_xdie2
	State{.spr_sswv, 15, 5, .a_fall, .s_sswv_xdie4, 0, 0}, // s_sswv_xdie3
	State{.spr_sswv, 16, 5, .no_action, .s_sswv_xdie5, 0, 0}, // s_sswv_xdie4
	State{.spr_sswv, 17, 5, .no_action, .s_sswv_xdie6, 0, 0}, // s_sswv_xdie5
	State{.spr_sswv, 18, 5, .no_action, .s_sswv_xdie7, 0, 0}, // s_sswv_xdie6
	State{.spr_sswv, 19, 5, .no_action, .s_sswv_xdie8, 0, 0}, // s_sswv_xdie7
	State{.spr_sswv, 20, 5, .no_action, .s_sswv_xdie9, 0, 0}, // s_sswv_xdie8
	State{.spr_sswv, 21, -1, .no_action, .s_null, 0, 0}, // s_sswv_xdie9
	State{.spr_sswv, 12, 5, .no_action, .s_sswv_raise2, 0, 0}, // s_sswv_raise1
	State{.spr_sswv, 11, 5, .no_action, .s_sswv_raise3, 0, 0}, // s_sswv_raise2
	State{.spr_sswv, 10, 5, .no_action, .s_sswv_raise4, 0, 0}, // s_sswv_raise3
	State{.spr_sswv, 9, 5, .no_action, .s_sswv_raise5, 0, 0}, // s_sswv_raise4
	State{.spr_sswv, 8, 5, .no_action, .s_sswv_run1, 0, 0}, // s_sswv_raise5
	State{.spr_keen, 0, -1, .no_action, .s_keenstnd, 0, 0}, // s_keenstnd
	State{.spr_keen, 0, 6, .no_action, .s_commkeen2, 0, 0}, // s_commkeen
	State{.spr_keen, 1, 6, .no_action, .s_commkeen3, 0, 0}, // s_commkeen2
	State{.spr_keen, 2, 6, .a_scream, .s_commkeen4, 0, 0}, // s_commkeen3
	State{.spr_keen, 3, 6, .no_action, .s_commkeen5, 0, 0}, // s_commkeen4
	State{.spr_keen, 4, 6, .no_action, .s_commkeen6, 0, 0}, // s_commkeen5
	State{.spr_keen, 5, 6, .no_action, .s_commkeen7, 0, 0}, // s_commkeen6
	State{.spr_keen, 6, 6, .no_action, .s_commkeen8, 0, 0}, // s_commkeen7
	State{.spr_keen, 7, 6, .no_action, .s_commkeen9, 0, 0}, // s_commkeen8
	State{.spr_keen, 8, 6, .no_action, .s_commkeen10, 0, 0}, // s_commkeen9
	State{.spr_keen, 9, 6, .no_action, .s_commkeen11, 0, 0}, // s_commkeen10
	State{.spr_keen, 10, 6, .a_keendie, .s_commkeen12, 0, 0}, // s_commkeen11
	State{.spr_keen, 11, -1, .no_action, .s_null, 0, 0}, // s_commkeen12
	State{.spr_keen, 12, 4, .no_action, .s_keenpain2, 0, 0}, // s_keenpain
	State{.spr_keen, 12, 8, .a_pain, .s_keenstnd, 0, 0}, // s_keenpain2
	State{.spr_bbrn, 0, -1, .no_action, .s_null, 0, 0}, // s_brain
	State{.spr_bbrn, 1, 36, .a_brainpain, .s_brain, 0, 0}, // s_brain_pain
	State{.spr_bbrn, 0, 100, .a_brainscream, .s_brain_die2, 0, 0}, // s_brain_die1
	State{.spr_bbrn, 0, 10, .no_action, .s_brain_die3, 0, 0}, // s_brain_die2
	State{.spr_bbrn, 0, 10, .no_action, .s_brain_die4, 0, 0}, // s_brain_die3
	State{.spr_bbrn, 0, -1, .a_braindie, .s_null, 0, 0}, // s_brain_die4
	State{.spr_sswv, 0, 10, .a_look, .s_braineye, 0, 0}, // s_braineye
	State{.spr_sswv, 0, 181, .a_brainawake, .s_braineye1, 0, 0}, // s_braineyesee
	State{.spr_sswv, 0, 150, .a_brainspit, .s_braineye1, 0, 0}, // s_braineye1
	State{.spr_bosf, 32768, 3, .a_spawnsound, .s_spawn2, 0, 0}, // s_spawn1
	State{.spr_bosf, 32769, 3, .a_spawnfly, .s_spawn3, 0, 0}, // s_spawn2
	State{.spr_bosf, 32770, 3, .a_spawnfly, .s_spawn4, 0, 0}, // s_spawn3
	State{.spr_bosf, 32771, 3, .a_spawnfly, .s_spawn1, 0, 0}, // s_spawn4
	State{.spr_fire, 32768, 4, .a_fire, .s_spawnfire2, 0, 0}, // s_spawnfire1
	State{.spr_fire, 32769, 4, .a_fire, .s_spawnfire3, 0, 0}, // s_spawnfire2
	State{.spr_fire, 32770, 4, .a_fire, .s_spawnfire4, 0, 0}, // s_spawnfire3
	State{.spr_fire, 32771, 4, .a_fire, .s_spawnfire5, 0, 0}, // s_spawnfire4
	State{.spr_fire, 32772, 4, .a_fire, .s_spawnfire6, 0, 0}, // s_spawnfire5
	State{.spr_fire, 32773, 4, .a_fire, .s_spawnfire7, 0, 0}, // s_spawnfire6
	State{.spr_fire, 32774, 4, .a_fire, .s_spawnfire8, 0, 0}, // s_spawnfire7
	State{.spr_fire, 32775, 4, .a_fire, .s_null, 0, 0}, // s_spawnfire8
	State{.spr_misl, 32769, 10, .no_action, .s_brainexplode2, 0, 0}, // s_brainexplode1
	State{.spr_misl, 32770, 10, .no_action, .s_brainexplode3, 0, 0}, // s_brainexplode2
	State{.spr_misl, 32771, 10, .a_brainexplode, .s_null, 0, 0}, // s_brainexplode3
	State{.spr_arm1, 0, 6, .no_action, .s_arm1a, 0, 0}, // s_arm1
	State{.spr_arm1, 32769, 7, .no_action, .s_arm1, 0, 0}, // s_arm1a
	State{.spr_arm2, 0, 6, .no_action, .s_arm2a, 0, 0}, // s_arm2
	State{.spr_arm2, 32769, 6, .no_action, .s_arm2, 0, 0}, // s_arm2a
	State{.spr_bar1, 0, 6, .no_action, .s_bar2, 0, 0}, // s_bar1
	State{.spr_bar1, 1, 6, .no_action, .s_bar1, 0, 0}, // s_bar2
	State{.spr_bexp, 32768, 5, .no_action, .s_bexp2, 0, 0}, // s_bexp
	State{.spr_bexp, 32769, 5, .a_scream, .s_bexp3, 0, 0}, // s_bexp2
	State{.spr_bexp, 32770, 5, .no_action, .s_bexp4, 0, 0}, // s_bexp3
	State{.spr_bexp, 32771, 10, .a_explode, .s_bexp5, 0, 0}, // s_bexp4
	State{.spr_bexp, 32772, 10, .no_action, .s_null, 0, 0}, // s_bexp5
	State{.spr_fcan, 32768, 4, .no_action, .s_bbar2, 0, 0}, // s_bbar1
	State{.spr_fcan, 32769, 4, .no_action, .s_bbar3, 0, 0}, // s_bbar2
	State{.spr_fcan, 32770, 4, .no_action, .s_bbar1, 0, 0}, // s_bbar3
	State{.spr_bon1, 0, 6, .no_action, .s_bon1a, 0, 0}, // s_bon1
	State{.spr_bon1, 1, 6, .no_action, .s_bon1b, 0, 0}, // s_bon1a
	State{.spr_bon1, 2, 6, .no_action, .s_bon1c, 0, 0}, // s_bon1b
	State{.spr_bon1, 3, 6, .no_action, .s_bon1d, 0, 0}, // s_bon1c
	State{.spr_bon1, 2, 6, .no_action, .s_bon1e, 0, 0}, // s_bon1d
	State{.spr_bon1, 1, 6, .no_action, .s_bon1, 0, 0}, // s_bon1e
	State{.spr_bon2, 0, 6, .no_action, .s_bon2a, 0, 0}, // s_bon2
	State{.spr_bon2, 1, 6, .no_action, .s_bon2b, 0, 0}, // s_bon2a
	State{.spr_bon2, 2, 6, .no_action, .s_bon2c, 0, 0}, // s_bon2b
	State{.spr_bon2, 3, 6, .no_action, .s_bon2d, 0, 0}, // s_bon2c
	State{.spr_bon2, 2, 6, .no_action, .s_bon2e, 0, 0}, // s_bon2d
	State{.spr_bon2, 1, 6, .no_action, .s_bon2, 0, 0}, // s_bon2e
	State{.spr_bkey, 0, 10, .no_action, .s_bkey2, 0, 0}, // s_bkey
	State{.spr_bkey, 32769, 10, .no_action, .s_bkey, 0, 0}, // s_bkey2
	State{.spr_rkey, 0, 10, .no_action, .s_rkey2, 0, 0}, // s_rkey
	State{.spr_rkey, 32769, 10, .no_action, .s_rkey, 0, 0}, // s_rkey2
	State{.spr_ykey, 0, 10, .no_action, .s_ykey2, 0, 0}, // s_ykey
	State{.spr_ykey, 32769, 10, .no_action, .s_ykey, 0, 0}, // s_ykey2
	State{.spr_bsku, 0, 10, .no_action, .s_bskull2, 0, 0}, // s_bskull
	State{.spr_bsku, 32769, 10, .no_action, .s_bskull, 0, 0}, // s_bskull2
	State{.spr_rsku, 0, 10, .no_action, .s_rskull2, 0, 0}, // s_rskull
	State{.spr_rsku, 32769, 10, .no_action, .s_rskull, 0, 0}, // s_rskull2
	State{.spr_ysku, 0, 10, .no_action, .s_yskull2, 0, 0}, // s_yskull
	State{.spr_ysku, 32769, 10, .no_action, .s_yskull, 0, 0}, // s_yskull2
	State{.spr_stim, 0, -1, .no_action, .s_null, 0, 0}, // s_stim
	State{.spr_medi, 0, -1, .no_action, .s_null, 0, 0}, // s_medi
	State{.spr_soul, 32768, 6, .no_action, .s_soul2, 0, 0}, // s_soul
	State{.spr_soul, 32769, 6, .no_action, .s_soul3, 0, 0}, // s_soul2
	State{.spr_soul, 32770, 6, .no_action, .s_soul4, 0, 0}, // s_soul3
	State{.spr_soul, 32771, 6, .no_action, .s_soul5, 0, 0}, // s_soul4
	State{.spr_soul, 32770, 6, .no_action, .s_soul6, 0, 0}, // s_soul5
	State{.spr_soul, 32769, 6, .no_action, .s_soul, 0, 0}, // s_soul6
	State{.spr_pinv, 32768, 6, .no_action, .s_pinv2, 0, 0}, // s_pinv
	State{.spr_pinv, 32769, 6, .no_action, .s_pinv3, 0, 0}, // s_pinv2
	State{.spr_pinv, 32770, 6, .no_action, .s_pinv4, 0, 0}, // s_pinv3
	State{.spr_pinv, 32771, 6, .no_action, .s_pinv, 0, 0}, // s_pinv4
	State{.spr_pstr, 32768, -1, .no_action, .s_null, 0, 0}, // s_pstr
	State{.spr_pins, 32768, 6, .no_action, .s_pins2, 0, 0}, // s_pins
	State{.spr_pins, 32769, 6, .no_action, .s_pins3, 0, 0}, // s_pins2
	State{.spr_pins, 32770, 6, .no_action, .s_pins4, 0, 0}, // s_pins3
	State{.spr_pins, 32771, 6, .no_action, .s_pins, 0, 0}, // s_pins4
	State{.spr_mega, 32768, 6, .no_action, .s_mega2, 0, 0}, // s_mega
	State{.spr_mega, 32769, 6, .no_action, .s_mega3, 0, 0}, // s_mega2
	State{.spr_mega, 32770, 6, .no_action, .s_mega4, 0, 0}, // s_mega3
	State{.spr_mega, 32771, 6, .no_action, .s_mega, 0, 0}, // s_mega4
	State{.spr_suit, 32768, -1, .no_action, .s_null, 0, 0}, // s_suit
	State{.spr_pmap, 32768, 6, .no_action, .s_pmap2, 0, 0}, // s_pmap
	State{.spr_pmap, 32769, 6, .no_action, .s_pmap3, 0, 0}, // s_pmap2
	State{.spr_pmap, 32770, 6, .no_action, .s_pmap4, 0, 0}, // s_pmap3
	State{.spr_pmap, 32771, 6, .no_action, .s_pmap5, 0, 0}, // s_pmap4
	State{.spr_pmap, 32770, 6, .no_action, .s_pmap6, 0, 0}, // s_pmap5
	State{.spr_pmap, 32769, 6, .no_action, .s_pmap, 0, 0}, // s_pmap6
	State{.spr_pvis, 32768, 6, .no_action, .s_pvis2, 0, 0}, // s_pvis
	State{.spr_pvis, 1, 6, .no_action, .s_pvis, 0, 0}, // s_pvis2
	State{.spr_clip, 0, -1, .no_action, .s_null, 0, 0}, // s_clip
	State{.spr_ammo, 0, -1, .no_action, .s_null, 0, 0}, // s_ammo
	State{.spr_rock, 0, -1, .no_action, .s_null, 0, 0}, // s_rock
	State{.spr_brok, 0, -1, .no_action, .s_null, 0, 0}, // s_brok
	State{.spr_cell, 0, -1, .no_action, .s_null, 0, 0}, // s_cell
	State{.spr_celp, 0, -1, .no_action, .s_null, 0, 0}, // s_celp
	State{.spr_shel, 0, -1, .no_action, .s_null, 0, 0}, // s_shel
	State{.spr_sbox, 0, -1, .no_action, .s_null, 0, 0}, // s_sbox
	State{.spr_bpak, 0, -1, .no_action, .s_null, 0, 0}, // s_bpak
	State{.spr_bfug, 0, -1, .no_action, .s_null, 0, 0}, // s_bfug
	State{.spr_mgun, 0, -1, .no_action, .s_null, 0, 0}, // s_mgun
	State{.spr_csaw, 0, -1, .no_action, .s_null, 0, 0}, // s_csaw
	State{.spr_laun, 0, -1, .no_action, .s_null, 0, 0}, // s_laun
	State{.spr_plas, 0, -1, .no_action, .s_null, 0, 0}, // s_plas
	State{.spr_shot, 0, -1, .no_action, .s_null, 0, 0}, // s_shot
	State{.spr_sgn2, 0, -1, .no_action, .s_null, 0, 0}, // s_shot2
	State{.spr_colu, 32768, -1, .no_action, .s_null, 0, 0}, // s_colu
	State{.spr_smt2, 0, -1, .no_action, .s_null, 0, 0}, // s_stalag
	State{.spr_gor1, 0, 10, .no_action, .s_bloodytwitch2, 0, 0}, // s_bloodytwitch
	State{.spr_gor1, 1, 15, .no_action, .s_bloodytwitch3, 0, 0}, // s_bloodytwitch2
	State{.spr_gor1, 2, 8, .no_action, .s_bloodytwitch4, 0, 0}, // s_bloodytwitch3
	State{.spr_gor1, 1, 6, .no_action, .s_bloodytwitch, 0, 0}, // s_bloodytwitch4
	State{.spr_play, 13, -1, .no_action, .s_null, 0, 0}, // s_deadtorso
	State{.spr_play, 18, -1, .no_action, .s_null, 0, 0}, // s_deadbottom
	State{.spr_pol2, 0, -1, .no_action, .s_null, 0, 0}, // s_headsonstick
	State{.spr_pol5, 0, -1, .no_action, .s_null, 0, 0}, // s_gibs
	State{.spr_pol4, 0, -1, .no_action, .s_null, 0, 0}, // s_headonastick
	State{.spr_pol3, 32768, 6, .no_action, .s_headcandles2, 0, 0}, // s_headcandles
	State{.spr_pol3, 32769, 6, .no_action, .s_headcandles, 0, 0}, // s_headcandles2
	State{.spr_pol1, 0, -1, .no_action, .s_null, 0, 0}, // s_deadstick
	State{.spr_pol6, 0, 6, .no_action, .s_livestick2, 0, 0}, // s_livestick
	State{.spr_pol6, 1, 8, .no_action, .s_livestick, 0, 0}, // s_livestick2
	State{.spr_gor2, 0, -1, .no_action, .s_null, 0, 0}, // s_meat2
	State{.spr_gor3, 0, -1, .no_action, .s_null, 0, 0}, // s_meat3
	State{.spr_gor4, 0, -1, .no_action, .s_null, 0, 0}, // s_meat4
	State{.spr_gor5, 0, -1, .no_action, .s_null, 0, 0}, // s_meat5
	State{.spr_smit, 0, -1, .no_action, .s_null, 0, 0}, // s_stalagtite
	State{.spr_col1, 0, -1, .no_action, .s_null, 0, 0}, // s_tallgrncol
	State{.spr_col2, 0, -1, .no_action, .s_null, 0, 0}, // s_shrtgrncol
	State{.spr_col3, 0, -1, .no_action, .s_null, 0, 0}, // s_tallredcol
	State{.spr_col4, 0, -1, .no_action, .s_null, 0, 0}, // s_shrtredcol
	State{.spr_cand, 32768, -1, .no_action, .s_null, 0, 0}, // s_candlestik
	State{.spr_cbra, 32768, -1, .no_action, .s_null, 0, 0}, // s_candelabra
	State{.spr_col6, 0, -1, .no_action, .s_null, 0, 0}, // s_skullcol
	State{.spr_tre1, 0, -1, .no_action, .s_null, 0, 0}, // s_torchtree
	State{.spr_tre2, 0, -1, .no_action, .s_null, 0, 0}, // s_bigtree
	State{.spr_elec, 0, -1, .no_action, .s_null, 0, 0}, // s_techpillar
	State{.spr_ceye, 32768, 6, .no_action, .s_evileye2, 0, 0}, // s_evileye
	State{.spr_ceye, 32769, 6, .no_action, .s_evileye3, 0, 0}, // s_evileye2
	State{.spr_ceye, 32770, 6, .no_action, .s_evileye4, 0, 0}, // s_evileye3
	State{.spr_ceye, 32769, 6, .no_action, .s_evileye, 0, 0}, // s_evileye4
	State{.spr_fsku, 32768, 6, .no_action, .s_floatskull2, 0, 0}, // s_floatskull
	State{.spr_fsku, 32769, 6, .no_action, .s_floatskull3, 0, 0}, // s_floatskull2
	State{.spr_fsku, 32770, 6, .no_action, .s_floatskull, 0, 0}, // s_floatskull3
	State{.spr_col5, 0, 14, .no_action, .s_heartcol2, 0, 0}, // s_heartcol
	State{.spr_col5, 1, 14, .no_action, .s_heartcol, 0, 0}, // s_heartcol2
	State{.spr_tblu, 32768, 4, .no_action, .s_bluetorch2, 0, 0}, // s_bluetorch
	State{.spr_tblu, 32769, 4, .no_action, .s_bluetorch3, 0, 0}, // s_bluetorch2
	State{.spr_tblu, 32770, 4, .no_action, .s_bluetorch4, 0, 0}, // s_bluetorch3
	State{.spr_tblu, 32771, 4, .no_action, .s_bluetorch, 0, 0}, // s_bluetorch4
	State{.spr_tgrn, 32768, 4, .no_action, .s_greentorch2, 0, 0}, // s_greentorch
	State{.spr_tgrn, 32769, 4, .no_action, .s_greentorch3, 0, 0}, // s_greentorch2
	State{.spr_tgrn, 32770, 4, .no_action, .s_greentorch4, 0, 0}, // s_greentorch3
	State{.spr_tgrn, 32771, 4, .no_action, .s_greentorch, 0, 0}, // s_greentorch4
	State{.spr_tred, 32768, 4, .no_action, .s_redtorch2, 0, 0}, // s_redtorch
	State{.spr_tred, 32769, 4, .no_action, .s_redtorch3, 0, 0}, // s_redtorch2
	State{.spr_tred, 32770, 4, .no_action, .s_redtorch4, 0, 0}, // s_redtorch3
	State{.spr_tred, 32771, 4, .no_action, .s_redtorch, 0, 0}, // s_redtorch4
	State{.spr_smbt, 32768, 4, .no_action, .s_btorchshrt2, 0, 0}, // s_btorchshrt
	State{.spr_smbt, 32769, 4, .no_action, .s_btorchshrt3, 0, 0}, // s_btorchshrt2
	State{.spr_smbt, 32770, 4, .no_action, .s_btorchshrt4, 0, 0}, // s_btorchshrt3
	State{.spr_smbt, 32771, 4, .no_action, .s_btorchshrt, 0, 0}, // s_btorchshrt4
	State{.spr_smgt, 32768, 4, .no_action, .s_gtorchshrt2, 0, 0}, // s_gtorchshrt
	State{.spr_smgt, 32769, 4, .no_action, .s_gtorchshrt3, 0, 0}, // s_gtorchshrt2
	State{.spr_smgt, 32770, 4, .no_action, .s_gtorchshrt4, 0, 0}, // s_gtorchshrt3
	State{.spr_smgt, 32771, 4, .no_action, .s_gtorchshrt, 0, 0}, // s_gtorchshrt4
	State{.spr_smrt, 32768, 4, .no_action, .s_rtorchshrt2, 0, 0}, // s_rtorchshrt
	State{.spr_smrt, 32769, 4, .no_action, .s_rtorchshrt3, 0, 0}, // s_rtorchshrt2
	State{.spr_smrt, 32770, 4, .no_action, .s_rtorchshrt4, 0, 0}, // s_rtorchshrt3
	State{.spr_smrt, 32771, 4, .no_action, .s_rtorchshrt, 0, 0}, // s_rtorchshrt4
	State{.spr_hdb1, 0, -1, .no_action, .s_null, 0, 0}, // s_hangnoguts
	State{.spr_hdb2, 0, -1, .no_action, .s_null, 0, 0}, // s_hangbnobrain
	State{.spr_hdb3, 0, -1, .no_action, .s_null, 0, 0}, // s_hangtlookdn
	State{.spr_hdb4, 0, -1, .no_action, .s_null, 0, 0}, // s_hangtskull
	State{.spr_hdb5, 0, -1, .no_action, .s_null, 0, 0}, // s_hangtlookup
	State{.spr_hdb6, 0, -1, .no_action, .s_null, 0, 0}, // s_hangtnobrain
	State{.spr_pob1, 0, -1, .no_action, .s_null, 0, 0}, // s_colongibs
	State{.spr_pob2, 0, -1, .no_action, .s_null, 0, 0}, // s_smallpool
	State{.spr_brs1, 0, -1, .no_action, .s_null, 0, 0}, // s_brainstem
	State{.spr_tlmp, 32768, 4, .no_action, .s_techlamp2, 0, 0}, // s_techlamp
	State{.spr_tlmp, 32769, 4, .no_action, .s_techlamp3, 0, 0}, // s_techlamp2
	State{.spr_tlmp, 32770, 4, .no_action, .s_techlamp4, 0, 0}, // s_techlamp3
	State{.spr_tlmp, 32771, 4, .no_action, .s_techlamp, 0, 0}, // s_techlamp4
	State{.spr_tlp2, 32768, 4, .no_action, .s_tech2lamp2, 0, 0}, // s_tech2lamp
	State{.spr_tlp2, 32769, 4, .no_action, .s_tech2lamp3, 0, 0}, // s_tech2lamp2
	State{.spr_tlp2, 32770, 4, .no_action, .s_tech2lamp4, 0, 0}, // s_tech2lamp3
	State{.spr_tlp2, 32771, 4, .no_action, .s_tech2lamp, 0, 0}, // s_tech2lamp4
]

pub const mobjinfo = [
	// mt_player
	MobjInfo{
		doomednum: -1
		spawnstate: .s_play
		spawnhealth: 100
		seestate: .s_play_run1
		seesound: .sfx_none
		reactiontime: 0
		attacksound: .sfx_none
		painstate: .s_play_pain
		painchance: 255
		painsound: .sfx_plpain
		meleestate: .s_null
		missilestate: .s_play_atk1
		deathstate: .s_play_die1
		xdeathstate: .s_play_xdie1
		deathsound: .sfx_pldeth
		speed: 0
		radius: 16 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_shootable | mf_dropoff | mf_pickup | mf_notdmatch
		raisestate: .s_null
	},
	// mt_possessed
	MobjInfo{
		doomednum: 3004
		spawnstate: .s_poss_stnd
		spawnhealth: 20
		seestate: .s_poss_run1
		seesound: .sfx_posit1
		reactiontime: 8
		attacksound: .sfx_pistol
		painstate: .s_poss_pain
		painchance: 200
		painsound: .sfx_popain
		meleestate: .s_null
		missilestate: .s_poss_atk1
		deathstate: .s_poss_die1
		xdeathstate: .s_poss_xdie1
		deathsound: .sfx_podth1
		speed: 8
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_posact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_poss_raise1
	},
	// mt_shotguy
	MobjInfo{
		doomednum: 9
		spawnstate: .s_spos_stnd
		spawnhealth: 30
		seestate: .s_spos_run1
		seesound: .sfx_posit2
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_spos_pain
		painchance: 170
		painsound: .sfx_popain
		meleestate: .s_null
		missilestate: .s_spos_atk1
		deathstate: .s_spos_die1
		xdeathstate: .s_spos_xdie1
		deathsound: .sfx_podth2
		speed: 8
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_posact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_spos_raise1
	},
	// mt_vile
	MobjInfo{
		doomednum: 64
		spawnstate: .s_vile_stnd
		spawnhealth: 700
		seestate: .s_vile_run1
		seesound: .sfx_vilsit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_vile_pain
		painchance: 10
		painsound: .sfx_vipain
		meleestate: .s_null
		missilestate: .s_vile_atk1
		deathstate: .s_vile_die1
		xdeathstate: .s_null
		deathsound: .sfx_vildth
		speed: 15
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 500
		damage: 0
		activesound: .sfx_vilact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_null
	},
	// mt_fire
	MobjInfo{
		doomednum: -1
		spawnstate: .s_fire1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_undead
	MobjInfo{
		doomednum: 66
		spawnstate: .s_skel_stnd
		spawnhealth: 300
		seestate: .s_skel_run1
		seesound: .sfx_skesit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_skel_pain
		painchance: 100
		painsound: .sfx_popain
		meleestate: .s_skel_fist1
		missilestate: .s_skel_miss1
		deathstate: .s_skel_die1
		xdeathstate: .s_null
		deathsound: .sfx_skedth
		speed: 10
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 500
		damage: 0
		activesound: .sfx_skeact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_skel_raise1
	},
	// mt_tracer
	MobjInfo{
		doomednum: -1
		spawnstate: .s_tracer
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_skeatk
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_traceexp1
		xdeathstate: .s_null
		deathsound: .sfx_barexp
		speed: 10 * frac_unit
		radius: 11 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 10
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_smoke
	MobjInfo{
		doomednum: -1
		spawnstate: .s_smoke1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_fatso
	MobjInfo{
		doomednum: 67
		spawnstate: .s_fatt_stnd
		spawnhealth: 600
		seestate: .s_fatt_run1
		seesound: .sfx_mansit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_fatt_pain
		painchance: 80
		painsound: .sfx_mnpain
		meleestate: .s_null
		missilestate: .s_fatt_atk1
		deathstate: .s_fatt_die1
		xdeathstate: .s_null
		deathsound: .sfx_mandth
		speed: 8
		radius: 48 * frac_unit
		height: 64 * frac_unit
		mass: 1000
		damage: 0
		activesound: .sfx_posact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_fatt_raise1
	},
	// mt_fatshot
	MobjInfo{
		doomednum: -1
		spawnstate: .s_fatshot1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_firsht
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_fatshotx1
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 20 * frac_unit
		radius: 6 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 8
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_chainguy
	MobjInfo{
		doomednum: 65
		spawnstate: .s_cpos_stnd
		spawnhealth: 70
		seestate: .s_cpos_run1
		seesound: .sfx_posit2
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_cpos_pain
		painchance: 170
		painsound: .sfx_popain
		meleestate: .s_null
		missilestate: .s_cpos_atk1
		deathstate: .s_cpos_die1
		xdeathstate: .s_cpos_xdie1
		deathsound: .sfx_podth2
		speed: 8
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_posact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_cpos_raise1
	},
	// mt_troop
	MobjInfo{
		doomednum: 3001
		spawnstate: .s_troo_stnd
		spawnhealth: 60
		seestate: .s_troo_run1
		seesound: .sfx_bgsit1
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_troo_pain
		painchance: 200
		painsound: .sfx_popain
		meleestate: .s_troo_atk1
		missilestate: .s_troo_atk1
		deathstate: .s_troo_die1
		xdeathstate: .s_troo_xdie1
		deathsound: .sfx_bgdth1
		speed: 8
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_bgact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_troo_raise1
	},
	// mt_sergeant
	MobjInfo{
		doomednum: 3002
		spawnstate: .s_sarg_stnd
		spawnhealth: 150
		seestate: .s_sarg_run1
		seesound: .sfx_sgtsit
		reactiontime: 8
		attacksound: .sfx_sgtatk
		painstate: .s_sarg_pain
		painchance: 180
		painsound: .sfx_dmpain
		meleestate: .s_sarg_atk1
		missilestate: .s_null
		deathstate: .s_sarg_die1
		xdeathstate: .s_null
		deathsound: .sfx_sgtdth
		speed: 10
		radius: 30 * frac_unit
		height: 56 * frac_unit
		mass: 400
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_sarg_raise1
	},
	// mt_shadows
	MobjInfo{
		doomednum: 58
		spawnstate: .s_sarg_stnd
		spawnhealth: 150
		seestate: .s_sarg_run1
		seesound: .sfx_sgtsit
		reactiontime: 8
		attacksound: .sfx_sgtatk
		painstate: .s_sarg_pain
		painchance: 180
		painsound: .sfx_dmpain
		meleestate: .s_sarg_atk1
		missilestate: .s_null
		deathstate: .s_sarg_die1
		xdeathstate: .s_null
		deathsound: .sfx_sgtdth
		speed: 10
		radius: 30 * frac_unit
		height: 56 * frac_unit
		mass: 400
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_shadow | mf_countkill
		raisestate: .s_sarg_raise1
	},
	// mt_head
	MobjInfo{
		doomednum: 3005
		spawnstate: .s_head_stnd
		spawnhealth: 400
		seestate: .s_head_run1
		seesound: .sfx_cacsit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_head_pain
		painchance: 128
		painsound: .sfx_dmpain
		meleestate: .s_null
		missilestate: .s_head_atk1
		deathstate: .s_head_die1
		xdeathstate: .s_null
		deathsound: .sfx_cacdth
		speed: 8
		radius: 31 * frac_unit
		height: 56 * frac_unit
		mass: 400
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_float | mf_nogravity | mf_countkill
		raisestate: .s_head_raise1
	},
	// mt_bruiser
	MobjInfo{
		doomednum: 3003
		spawnstate: .s_boss_stnd
		spawnhealth: 1000
		seestate: .s_boss_run1
		seesound: .sfx_brssit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_boss_pain
		painchance: 50
		painsound: .sfx_dmpain
		meleestate: .s_boss_atk1
		missilestate: .s_boss_atk1
		deathstate: .s_boss_die1
		xdeathstate: .s_null
		deathsound: .sfx_brsdth
		speed: 8
		radius: 24 * frac_unit
		height: 64 * frac_unit
		mass: 1000
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_boss_raise1
	},
	// mt_bruisershot
	MobjInfo{
		doomednum: -1
		spawnstate: .s_brball1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_firsht
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_brballx1
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 15 * frac_unit
		radius: 6 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 8
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_knight
	MobjInfo{
		doomednum: 69
		spawnstate: .s_bos2_stnd
		spawnhealth: 500
		seestate: .s_bos2_run1
		seesound: .sfx_kntsit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_bos2_pain
		painchance: 50
		painsound: .sfx_dmpain
		meleestate: .s_bos2_atk1
		missilestate: .s_bos2_atk1
		deathstate: .s_bos2_die1
		xdeathstate: .s_null
		deathsound: .sfx_kntdth
		speed: 8
		radius: 24 * frac_unit
		height: 64 * frac_unit
		mass: 1000
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_bos2_raise1
	},
	// mt_skull
	MobjInfo{
		doomednum: 3006
		spawnstate: .s_skull_stnd
		spawnhealth: 100
		seestate: .s_skull_run1
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_sklatk
		painstate: .s_skull_pain
		painchance: 256
		painsound: .sfx_dmpain
		meleestate: .s_null
		missilestate: .s_skull_atk1
		deathstate: .s_skull_die1
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 8
		radius: 16 * frac_unit
		height: 56 * frac_unit
		mass: 50
		damage: 3
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_float | mf_nogravity
		raisestate: .s_null
	},
	// mt_spider
	MobjInfo{
		doomednum: 7
		spawnstate: .s_spid_stnd
		spawnhealth: 3000
		seestate: .s_spid_run1
		seesound: .sfx_spisit
		reactiontime: 8
		attacksound: .sfx_shotgn
		painstate: .s_spid_pain
		painchance: 40
		painsound: .sfx_dmpain
		meleestate: .s_null
		missilestate: .s_spid_atk1
		deathstate: .s_spid_die1
		xdeathstate: .s_null
		deathsound: .sfx_spidth
		speed: 12
		radius: 128 * frac_unit
		height: 100 * frac_unit
		mass: 1000
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_null
	},
	// mt_baby
	MobjInfo{
		doomednum: 68
		spawnstate: .s_bspi_stnd
		spawnhealth: 500
		seestate: .s_bspi_sight
		seesound: .sfx_bspsit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_bspi_pain
		painchance: 128
		painsound: .sfx_dmpain
		meleestate: .s_null
		missilestate: .s_bspi_atk1
		deathstate: .s_bspi_die1
		xdeathstate: .s_null
		deathsound: .sfx_bspdth
		speed: 12
		radius: 64 * frac_unit
		height: 64 * frac_unit
		mass: 600
		damage: 0
		activesound: .sfx_bspact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_bspi_raise1
	},
	// mt_cyborg
	MobjInfo{
		doomednum: 16
		spawnstate: .s_cyber_stnd
		spawnhealth: 4000
		seestate: .s_cyber_run1
		seesound: .sfx_cybsit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_cyber_pain
		painchance: 20
		painsound: .sfx_dmpain
		meleestate: .s_null
		missilestate: .s_cyber_atk1
		deathstate: .s_cyber_die1
		xdeathstate: .s_null
		deathsound: .sfx_cybdth
		speed: 16
		radius: 40 * frac_unit
		height: 110 * frac_unit
		mass: 1000
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_null
	},
	// mt_pain
	MobjInfo{
		doomednum: 71
		spawnstate: .s_pain_stnd
		spawnhealth: 400
		seestate: .s_pain_run1
		seesound: .sfx_pesit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_pain_pain
		painchance: 128
		painsound: .sfx_pepain
		meleestate: .s_null
		missilestate: .s_pain_atk1
		deathstate: .s_pain_die1
		xdeathstate: .s_null
		deathsound: .sfx_pedth
		speed: 8
		radius: 31 * frac_unit
		height: 56 * frac_unit
		mass: 400
		damage: 0
		activesound: .sfx_dmact
		flags: mf_solid | mf_shootable | mf_float | mf_nogravity | mf_countkill
		raisestate: .s_pain_raise1
	},
	// mt_wolfss
	MobjInfo{
		doomednum: 84
		spawnstate: .s_sswv_stnd
		spawnhealth: 50
		seestate: .s_sswv_run1
		seesound: .sfx_sssit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_sswv_pain
		painchance: 170
		painsound: .sfx_popain
		meleestate: .s_null
		missilestate: .s_sswv_atk1
		deathstate: .s_sswv_die1
		xdeathstate: .s_sswv_xdie1
		deathsound: .sfx_ssdth
		speed: 8
		radius: 20 * frac_unit
		height: 56 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_posact
		flags: mf_solid | mf_shootable | mf_countkill
		raisestate: .s_sswv_raise1
	},
	// mt_keen
	MobjInfo{
		doomednum: 72
		spawnstate: .s_keenstnd
		spawnhealth: 100
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_keenpain
		painchance: 256
		painsound: .sfx_keenpn
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_commkeen
		xdeathstate: .s_null
		deathsound: .sfx_keendt
		speed: 0
		radius: 16 * frac_unit
		height: 72 * frac_unit
		mass: 10000000
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity | mf_shootable | mf_countkill
		raisestate: .s_null
	},
	// mt_bossbrain
	MobjInfo{
		doomednum: 88
		spawnstate: .s_brain
		spawnhealth: 250
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_brain_pain
		painchance: 255
		painsound: .sfx_bospn
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_brain_die1
		xdeathstate: .s_null
		deathsound: .sfx_bosdth
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 10000000
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_shootable
		raisestate: .s_null
	},
	// mt_bossspit
	MobjInfo{
		doomednum: 89
		spawnstate: .s_braineye
		spawnhealth: 1000
		seestate: .s_braineyesee
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 32 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nosector
		raisestate: .s_null
	},
	// mt_bosstarget
	MobjInfo{
		doomednum: 87
		spawnstate: .s_null
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 32 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nosector
		raisestate: .s_null
	},
	// mt_spawnshot
	MobjInfo{
		doomednum: -1
		spawnstate: .s_spawn1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_bospit
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 10 * frac_unit
		radius: 6 * frac_unit
		height: 32 * frac_unit
		mass: 100
		damage: 3
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity | mf_noclip
		raisestate: .s_null
	},
	// mt_spawnfire
	MobjInfo{
		doomednum: -1
		spawnstate: .s_spawnfire1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_barrel
	MobjInfo{
		doomednum: 2035
		spawnstate: .s_bar1
		spawnhealth: 20
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_bexp
		xdeathstate: .s_null
		deathsound: .sfx_barexp
		speed: 0
		radius: 10 * frac_unit
		height: 42 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_shootable | mf_noblood
		raisestate: .s_null
	},
	// mt_troopshot
	MobjInfo{
		doomednum: -1
		spawnstate: .s_tball1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_firsht
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_tballx1
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 10 * frac_unit
		radius: 6 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 3
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_headshot
	MobjInfo{
		doomednum: -1
		spawnstate: .s_rball1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_firsht
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_rballx1
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 10 * frac_unit
		radius: 6 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 5
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_rocket
	MobjInfo{
		doomednum: -1
		spawnstate: .s_rocket
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_rlaunc
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_explode1
		xdeathstate: .s_null
		deathsound: .sfx_barexp
		speed: 20 * frac_unit
		radius: 11 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 20
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_plasma
	MobjInfo{
		doomednum: -1
		spawnstate: .s_plasball
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_plasma
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_plasexp
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 25 * frac_unit
		radius: 13 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 5
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_bfg
	MobjInfo{
		doomednum: -1
		spawnstate: .s_bfgshot
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_bfgland
		xdeathstate: .s_null
		deathsound: .sfx_rxplod
		speed: 25 * frac_unit
		radius: 13 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 100
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_arachplaz
	MobjInfo{
		doomednum: -1
		spawnstate: .s_arach_plaz
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_plasma
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_arach_plex
		xdeathstate: .s_null
		deathsound: .sfx_firxpl
		speed: 25 * frac_unit
		radius: 13 * frac_unit
		height: 8 * frac_unit
		mass: 100
		damage: 5
		activesound: .sfx_none
		flags: mf_noblockmap | mf_missile | mf_dropoff | mf_nogravity
		raisestate: .s_null
	},
	// mt_puff
	MobjInfo{
		doomednum: -1
		spawnstate: .s_puff1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_blood
	MobjInfo{
		doomednum: -1
		spawnstate: .s_blood1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap
		raisestate: .s_null
	},
	// mt_tfog
	MobjInfo{
		doomednum: -1
		spawnstate: .s_tfog
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_ifog
	MobjInfo{
		doomednum: -1
		spawnstate: .s_ifog
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_teleportman
	MobjInfo{
		doomednum: 14
		spawnstate: .s_null
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nosector
		raisestate: .s_null
	},
	// mt_extrabfg
	MobjInfo{
		doomednum: -1
		spawnstate: .s_bfgexp
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc0
	MobjInfo{
		doomednum: 2018
		spawnstate: .s_arm1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc1
	MobjInfo{
		doomednum: 2019
		spawnstate: .s_arm2
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc2
	MobjInfo{
		doomednum: 2014
		spawnstate: .s_bon1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_misc3
	MobjInfo{
		doomednum: 2015
		spawnstate: .s_bon2
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_misc4
	MobjInfo{
		doomednum: 5
		spawnstate: .s_bkey
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc5
	MobjInfo{
		doomednum: 13
		spawnstate: .s_rkey
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc6
	MobjInfo{
		doomednum: 6
		spawnstate: .s_ykey
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc7
	MobjInfo{
		doomednum: 39
		spawnstate: .s_yskull
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc8
	MobjInfo{
		doomednum: 38
		spawnstate: .s_rskull
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc9
	MobjInfo{
		doomednum: 40
		spawnstate: .s_bskull
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_notdmatch
		raisestate: .s_null
	},
	// mt_misc10
	MobjInfo{
		doomednum: 2011
		spawnstate: .s_stim
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc11
	MobjInfo{
		doomednum: 2012
		spawnstate: .s_medi
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc12
	MobjInfo{
		doomednum: 2013
		spawnstate: .s_soul
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_inv
	MobjInfo{
		doomednum: 2022
		spawnstate: .s_pinv
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_misc13
	MobjInfo{
		doomednum: 2023
		spawnstate: .s_pstr
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_ins
	MobjInfo{
		doomednum: 2024
		spawnstate: .s_pins
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_misc14
	MobjInfo{
		doomednum: 2025
		spawnstate: .s_suit
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc15
	MobjInfo{
		doomednum: 2026
		spawnstate: .s_pmap
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_misc16
	MobjInfo{
		doomednum: 2045
		spawnstate: .s_pvis
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_mega
	MobjInfo{
		doomednum: 83
		spawnstate: .s_mega
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special | mf_countitem
		raisestate: .s_null
	},
	// mt_clip
	MobjInfo{
		doomednum: 2007
		spawnstate: .s_clip
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc17
	MobjInfo{
		doomednum: 2048
		spawnstate: .s_ammo
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc18
	MobjInfo{
		doomednum: 2010
		spawnstate: .s_rock
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc19
	MobjInfo{
		doomednum: 2046
		spawnstate: .s_brok
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc20
	MobjInfo{
		doomednum: 2047
		spawnstate: .s_cell
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc21
	MobjInfo{
		doomednum: 17
		spawnstate: .s_celp
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc22
	MobjInfo{
		doomednum: 2008
		spawnstate: .s_shel
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc23
	MobjInfo{
		doomednum: 2049
		spawnstate: .s_sbox
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc24
	MobjInfo{
		doomednum: 8
		spawnstate: .s_bpak
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc25
	MobjInfo{
		doomednum: 2006
		spawnstate: .s_bfug
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_chaingun
	MobjInfo{
		doomednum: 2002
		spawnstate: .s_mgun
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc26
	MobjInfo{
		doomednum: 2005
		spawnstate: .s_csaw
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc27
	MobjInfo{
		doomednum: 2003
		spawnstate: .s_laun
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc28
	MobjInfo{
		doomednum: 2004
		spawnstate: .s_plas
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_shotgun
	MobjInfo{
		doomednum: 2001
		spawnstate: .s_shot
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_supershotgun
	MobjInfo{
		doomednum: 82
		spawnstate: .s_shot2
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_special
		raisestate: .s_null
	},
	// mt_misc29
	MobjInfo{
		doomednum: 85
		spawnstate: .s_techlamp
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc30
	MobjInfo{
		doomednum: 86
		spawnstate: .s_tech2lamp
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc31
	MobjInfo{
		doomednum: 2028
		spawnstate: .s_colu
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc32
	MobjInfo{
		doomednum: 30
		spawnstate: .s_tallgrncol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc33
	MobjInfo{
		doomednum: 31
		spawnstate: .s_shrtgrncol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc34
	MobjInfo{
		doomednum: 32
		spawnstate: .s_tallredcol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc35
	MobjInfo{
		doomednum: 33
		spawnstate: .s_shrtredcol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc36
	MobjInfo{
		doomednum: 37
		spawnstate: .s_skullcol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc37
	MobjInfo{
		doomednum: 36
		spawnstate: .s_heartcol
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc38
	MobjInfo{
		doomednum: 41
		spawnstate: .s_evileye
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc39
	MobjInfo{
		doomednum: 42
		spawnstate: .s_floatskull
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc40
	MobjInfo{
		doomednum: 43
		spawnstate: .s_torchtree
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc41
	MobjInfo{
		doomednum: 44
		spawnstate: .s_bluetorch
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc42
	MobjInfo{
		doomednum: 45
		spawnstate: .s_greentorch
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc43
	MobjInfo{
		doomednum: 46
		spawnstate: .s_redtorch
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc44
	MobjInfo{
		doomednum: 55
		spawnstate: .s_btorchshrt
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc45
	MobjInfo{
		doomednum: 56
		spawnstate: .s_gtorchshrt
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc46
	MobjInfo{
		doomednum: 57
		spawnstate: .s_rtorchshrt
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc47
	MobjInfo{
		doomednum: 47
		spawnstate: .s_stalagtite
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc48
	MobjInfo{
		doomednum: 48
		spawnstate: .s_techpillar
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc49
	MobjInfo{
		doomednum: 34
		spawnstate: .s_candlestik
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc50
	MobjInfo{
		doomednum: 35
		spawnstate: .s_candelabra
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc51
	MobjInfo{
		doomednum: 49
		spawnstate: .s_bloodytwitch
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 68 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc52
	MobjInfo{
		doomednum: 50
		spawnstate: .s_meat2
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 84 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc53
	MobjInfo{
		doomednum: 51
		spawnstate: .s_meat3
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 84 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc54
	MobjInfo{
		doomednum: 52
		spawnstate: .s_meat4
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 68 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc55
	MobjInfo{
		doomednum: 53
		spawnstate: .s_meat5
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 52 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc56
	MobjInfo{
		doomednum: 59
		spawnstate: .s_meat2
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 84 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc57
	MobjInfo{
		doomednum: 60
		spawnstate: .s_meat4
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 68 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc58
	MobjInfo{
		doomednum: 61
		spawnstate: .s_meat3
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 52 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc59
	MobjInfo{
		doomednum: 62
		spawnstate: .s_meat5
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 52 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc60
	MobjInfo{
		doomednum: 63
		spawnstate: .s_bloodytwitch
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 68 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc61
	MobjInfo{
		doomednum: 22
		spawnstate: .s_head_die6
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc62
	MobjInfo{
		doomednum: 15
		spawnstate: .s_play_die7
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc63
	MobjInfo{
		doomednum: 18
		spawnstate: .s_poss_die5
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc64
	MobjInfo{
		doomednum: 21
		spawnstate: .s_sarg_die6
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc65
	MobjInfo{
		doomednum: 23
		spawnstate: .s_skull_die6
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc66
	MobjInfo{
		doomednum: 20
		spawnstate: .s_troo_die5
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc67
	MobjInfo{
		doomednum: 19
		spawnstate: .s_spos_die5
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc68
	MobjInfo{
		doomednum: 10
		spawnstate: .s_play_xdie9
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc69
	MobjInfo{
		doomednum: 12
		spawnstate: .s_play_xdie9
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc70
	MobjInfo{
		doomednum: 28
		spawnstate: .s_headsonstick
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc71
	MobjInfo{
		doomednum: 24
		spawnstate: .s_gibs
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: 0
		raisestate: .s_null
	},
	// mt_misc72
	MobjInfo{
		doomednum: 27
		spawnstate: .s_headonastick
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc73
	MobjInfo{
		doomednum: 29
		spawnstate: .s_headcandles
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc74
	MobjInfo{
		doomednum: 25
		spawnstate: .s_deadstick
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc75
	MobjInfo{
		doomednum: 26
		spawnstate: .s_livestick
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc76
	MobjInfo{
		doomednum: 54
		spawnstate: .s_bigtree
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 32 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc77
	MobjInfo{
		doomednum: 70
		spawnstate: .s_bbar1
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid
		raisestate: .s_null
	},
	// mt_misc78
	MobjInfo{
		doomednum: 73
		spawnstate: .s_hangnoguts
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 88 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc79
	MobjInfo{
		doomednum: 74
		spawnstate: .s_hangbnobrain
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 88 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc80
	MobjInfo{
		doomednum: 75
		spawnstate: .s_hangtlookdn
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 64 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc81
	MobjInfo{
		doomednum: 76
		spawnstate: .s_hangtskull
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 64 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc82
	MobjInfo{
		doomednum: 77
		spawnstate: .s_hangtlookup
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 64 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc83
	MobjInfo{
		doomednum: 78
		spawnstate: .s_hangtnobrain
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 16 * frac_unit
		height: 64 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_solid | mf_spawnceiling | mf_nogravity
		raisestate: .s_null
	},
	// mt_misc84
	MobjInfo{
		doomednum: 79
		spawnstate: .s_colongibs
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap
		raisestate: .s_null
	},
	// mt_misc85
	MobjInfo{
		doomednum: 80
		spawnstate: .s_smallpool
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap
		raisestate: .s_null
	},
	// mt_misc86
	MobjInfo{
		doomednum: 81
		spawnstate: .s_brainstem
		spawnhealth: 1000
		seestate: .s_null
		seesound: .sfx_none
		reactiontime: 8
		attacksound: .sfx_none
		painstate: .s_null
		painchance: 0
		painsound: .sfx_none
		meleestate: .s_null
		missilestate: .s_null
		deathstate: .s_null
		xdeathstate: .s_null
		deathsound: .sfx_none
		speed: 0
		radius: 20 * frac_unit
		height: 16 * frac_unit
		mass: 100
		damage: 0
		activesound: .sfx_none
		flags: mf_noblockmap
		raisestate: .s_null
	},
]
