module core

// Carries out all thinking of monsters and players, once per tic.
pub fn p_ticker() {
	state := game_state()
	if state == .intermission {
		wi_ticker()
		return
	}
	if state == .finale {
		f_ticker()
		return
	}
	// run the tic
	if paused {
		return
	}
	// pause if in menu and at least one tic has been run
	if !netgame && menuactive && !demoplayback && consoleplayer >= 0 && consoleplayer < players.len {
		if players[consoleplayer].viewz != Fixed(1) {
			return
		}
	}
	for i in 0 .. maxplayers {
		if i < playeringame.len && playeringame[i] && players[i].mo != unsafe { nil } {
			p_player_think(unsafe { &players[i] })
		}
	}
	p_run_mobjs()
	p_run_specials()
	p_update_specials()
	// for par times
	leveltime++
}
