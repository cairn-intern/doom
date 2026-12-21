module core

// gametic must advance exactly once per tic, in the loop
// (try_run_tics), not also in g_ticker. Doom/crispy increment it in
// the loop only; the double increment made a_tracer's gametic & 3
// smoke gate fire every 2 tics instead of 4.

fn gametic_test_run_tic(cmds []TicCmd, ingame []bool) {
	_ = cmds
	_ = ingame
	g_ticker()
}

fn gametic_test_setup() {
	doomstat_init()
	set_game_state(.demoscreen)
	set_game_action(.nothing)
	paused = false
	demoplayback = false
	demorecording = false
	pagetic = 1000
	singletics = true
	ticdup = 1
	gametic = 0
	maketic = 0
	mut iface := LoopInterface{}
	iface.run_tic = gametic_test_run_tic
	d_register_loop_callbacks(&iface)
}

fn test_gametic_advances_once_per_tic() {
	gametic_test_setup()
	try_run_tics()
	assert gametic == 1, 'one tic advanced gametic to ${gametic}'
	try_run_tics()
	try_run_tics()
	assert gametic == 3, 'three tics advanced gametic to ${gametic}'
}

fn test_g_ticker_alone_does_not_advance_gametic() {
	gametic_test_setup()
	g_ticker()
	assert gametic == 0, 'g_ticker alone advanced gametic to ${gametic}'
}
