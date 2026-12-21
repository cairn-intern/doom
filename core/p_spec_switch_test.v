module core

// Issue #14: re-pressing a switch whose button is still active must be
// ignored, like Doom/crispy's P_StartButton, or the switch ends up stuck
// on the toggled texture.

fn test_repressing_active_switch_is_ignored() {
	switchlist = [10, 11]
	buttonlist = []Button{}
	sides = []Side{len: 1}
	sides[0].toptexture = 10
	mut line := &Line{
		special: 42
	}
	line.sidenum[0] = 0
	p_change_switch_texture(line, true)
	assert sides[0].toptexture == 11, 'first press should toggle the texture'
	assert buttonlist.len == 1, 'first press should queue one button'
	// Second press while the button is still counting down.
	p_change_switch_texture(line, true)
	assert buttonlist.len == 1, 're-press queued a second button (len=${buttonlist.len})'
	assert sides[0].toptexture == 11, 're-press toggled the texture back (=${sides[0].toptexture})'
}
