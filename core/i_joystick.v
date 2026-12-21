@[has_globals]
module core

import os

#include <sys/ioctl.h>

fn C.ioctl(fd int, request u64, arg voidptr) int

// Game controller input through the Linux joystick devices (/dev/input/js*).
// The command builder polls the device once per tic and samples the state
// below. Polling keeps this on the main thread: a thread blocked reading the
// device stopped the program from exiting.

const joy_max_axes = 8
const joy_max_buttons = 16
const joy_event_size = 8
const joy_event_button = 1
const joy_event_axis = 2
const joy_axis_max = 32767
const joy_deadzone = 8000

// Layout shared by the kernel's PlayStation and Xbox drivers.
const joy_axis_move_x = 0
const joy_axis_move_y = 1
const joy_axis_run = 2 // left trigger
const joy_axis_turn = 3
const joy_axis_fire = 5 // right trigger
const joy_axis_pad_x = 6
const joy_axis_pad_y = 7

// Buttons by the key code the driver gives them (linux/input-event-codes.h),
// laid out as in Doom's PlayStation release. Button numbers alone differ
// between drivers: the PlayStation driver also reports the triggers as
// buttons, so its later numbers are shifted from the Xbox driver's.
const joy_button_use = 0x130 // Cross or A: also selects in menus
const joy_button_back = 0x131 // Circle or B: backs out of menus
const joy_button_map = 0x133 // Triangle: the automap
const joy_button_prev_weapon = 0x136 // L1
const joy_button_weapon = 0x137 // R1: next weapon
const joy_button_run = 0x138 // L2
const joy_button_fire = 0x139 // R2
const joy_button_select = 0x13a // Create, Back or Select: the automap too
const joy_button_start = 0x13b // Options or Start: the menu

// The Xbox driver's codes in button order, used when the driver's map cannot
// be read.
const joy_default_codes = [u16(0x130), 0x131, 0x133, 0x134, 0x136, 0x137, 0x13a, 0x13b, 0x13c,
	0x13d, 0x13e]

// Asks the driver for the key code of each button number (JSIOCGBTNMAP).
const joy_ioctl_button_map = u64(0x84006a34)
const joy_kernel_button_map_len = 512

// Fastest movement and turn a fully pushed stick asks for, per tic; and with
// run held, as Shift does on the keyboard.
const joy_move_max = 25
const joy_side_max = 24
const joy_turn_max = 640
const joy_run_move_max = 50
const joy_run_side_max = 40
const joy_run_turn_max = 1280

__global joy_axes = []int{len: joy_max_axes}
__global joy_buttons = []bool{len: joy_max_buttons}
// The key code of each button number.
__global joy_codes = []u16{len: joy_max_buttons}
__global joy_file = os.File{}
__global joy_path = ''
__global joy_polls = 0
__global joy_weapon_down = false
// Controls held at the last poll, for presses; and how long a menu direction
// has been held, for repeats.
__global joy_held = map[string]bool{}
__global joy_menu_hold = 0
// The tic the controller was last read for. Commands are built once per
// player each tic, and presses must count once.
__global joy_last_tic = -1
// Set when the use button chose a menu item, until it is let go.
__global joy_use_blocked = false

// How many polls pass between looks for a new or vanished controller.
const joy_recheck_polls = 70

// Applies one 8-byte kernel event: time (4), value (2), type (1), number (1).
// The type's top bit marks the state reported when the device is opened.
fn joy_apply_event(ev []u8) {
	if ev.len < joy_event_size {
		return
	}
	value := int(i16(u16(ev[4]) | (u16(ev[5]) << 8)))
	kind := ev[6] & 0x7f
	number := int(ev[7])
	if kind == joy_event_axis && number < joy_max_axes {
		joy_axes[number] = value
	} else if kind == joy_event_button && number < joy_max_buttons {
		joy_buttons[number] = value != 0
	}
}

fn joy_clear() {
	for i in 0 .. joy_max_axes {
		joy_axes[i] = 0
	}
	for i in 0 .. joy_max_buttons {
		joy_buttons[i] = false
	}
}

// Learns from the driver which button number is which, or takes the Xbox
// driver's order when it will not say. Returns whether the driver said.
fn joy_read_codes(fd int) bool {
	mut kmap := []u16{len: joy_kernel_button_map_len}
	ok := C.ioctl(fd, joy_ioctl_button_map, kmap.data) >= 0
	for i in 0 .. joy_max_buttons {
		joy_codes[i] = if ok {
			kmap[i]
		} else if i < joy_default_codes.len {
			joy_default_codes[i]
		} else {
			u16(0)
		}
	}
	return ok
}

// Whether the button with this key code is held.
fn joy_button(code int) bool {
	for i in 0 .. joy_max_buttons {
		if joy_buttons[i] && int(joy_codes[i]) == code {
			return true
		}
	}
	return false
}

// Stick position past the dead zone, scaled to -limit..limit.
fn joy_scaled(value int, limit int) int {
	if value > -joy_deadzone && value < joy_deadzone {
		return 0
	}
	sign := if value < 0 { -1 } else { 1 }
	mut travel := value * sign - joy_deadzone
	span := joy_axis_max - joy_deadzone
	if travel > span {
		travel = span
	}
	return sign * travel * limit / span
}

// The first controller that is not a motion sensor, or '' when there is none.
fn joy_find_device() string {
	for i in 0 .. 8 {
		path := '/dev/input/js${i}'
		if !os.exists(path) {
			continue
		}
		name := os.read_file('/sys/class/input/js${i}/device/name') or { '' }
		if name.contains('Motion Sensors') {
			continue
		}
		return path
	}
	return ''
}

// Takes in whatever the controller has reported since the last call, without
// waiting. Every so often it looks for a controller that was plugged in, or
// notices that the current one is gone.
pub fn i_joystick_poll() {
	joy_polls++
	recheck := joy_polls % joy_recheck_polls == 1
	if !joy_file.is_opened {
		if !recheck {
			return
		}
		path := joy_find_device()
		if path == '' {
			return
		}
		// 'n' opens without blocking, so reads return at once when idle.
		joy_file = os.open_file(path, 'rn') or { return }
		if !joy_read_codes(joy_file.fd) {
			eprintln('joystick: ${path} gave no button map; using the Xbox button order')
		}
		joy_path = path
	}
	for {
		data, n := os.fd_read(joy_file.fd, joy_event_size * 32)
		if n <= 0 {
			break
		}
		bytes := data.bytes()
		for off := 0; off + joy_event_size <= bytes.len; off += joy_event_size {
			joy_apply_event(bytes[off..off + joy_event_size])
		}
	}
	if recheck && !os.exists(joy_path) {
		joy_file.close()
		joy_clear()
	}
}

// Adds the controller to a command: left stick moves and strafes, right stick
// turns, the d-pad moves and turns, the left trigger runs, the right trigger
// fires, the bottom face button is use and the right bumper steps to the next
// weapon. Keys that are held still win where both ask for the same thing.
fn g_add_joystick(mut cmd TicCmd) {
	// A trigger rests at the bottom of its range and reads positive past half.
	run := joy_axes[joy_axis_run] > 0 || joy_button(joy_button_run)
	move_max := if run { joy_run_move_max } else { joy_move_max }
	side_max := if run { joy_run_side_max } else { joy_side_max }
	turn_max := if run { joy_run_turn_max } else { joy_turn_max }
	mut forward := -joy_scaled(joy_axes[joy_axis_move_y], move_max)
	side := joy_scaled(joy_axes[joy_axis_move_x], side_max)
	mut turn := -joy_scaled(joy_axes[joy_axis_turn], turn_max)
	if joy_axes[joy_axis_pad_y] != 0 {
		forward = if joy_axes[joy_axis_pad_y] < 0 { move_max } else { -move_max }
	}
	if joy_axes[joy_axis_pad_x] != 0 {
		turn = if joy_axes[joy_axis_pad_x] < 0 { turn_max } else { -turn_max }
	}
	if cmd.forwardmove == 0 {
		cmd.forwardmove = i8(forward)
	}
	if cmd.sidemove == 0 {
		cmd.sidemove = i8(side)
	}
	total := int(cmd.angleturn) + turn
	cmd.angleturn = i16(if total > 32767 {
		32767
	} else if total < -32768 {
		-32768
	} else {
		total
	})
	if joy_axes[joy_axis_fire] > 0 || joy_button(joy_button_fire) {
		cmd.buttons |= 1 // BT_ATTACK
	}
	// A press that chose a menu item is not also a use, even when the game it
	// started is running before the button comes up.
	if !joy_button(joy_button_use) {
		joy_use_blocked = false
	}
	if joy_button(joy_button_use) && !menuactive && !joy_use_blocked {
		cmd.buttons |= 2 // BT_USE
	}
	// One press steps to the next weapon the player owns; not from a menu, where
	// the request would wait and change the weapon of the game it starts.
	if joy_button(joy_button_weapon) && !joy_weapon_down && !menuactive {
		joy_cycle_weapon(1)
	}
	joy_weapon_down = joy_button(joy_button_weapon)
}

// True on the poll a control goes down.
fn joy_pressed(name string, down bool) bool {
	was := joy_held[name]
	joy_held[name] = down
	return down && !was
}

// Menu directions repeat while held: first at once, then every few polls.
const joy_repeat_delay = 12
const joy_repeat_every = 4

// Turns controller presses into the key events the menu and the automap
// read: Options or Start opens and closes the menu, Triangle (or Create, Back
// or Select) toggles the automap, and in the menu the d-pad or left stick
// moves, the bottom face button selects and the right face button backs out.
// The left bumper steps back a weapon.
pub fn joy_post_events() {
	if joy_pressed('start', joy_button(joy_button_start)) {
		joy_post_key(key_escape)
	}
	if menuactive {
		up := joy_axes[joy_axis_pad_y] < 0 || joy_axes[joy_axis_move_y] < -joy_axis_max / 2
		down := joy_axes[joy_axis_pad_y] > 0 || joy_axes[joy_axis_move_y] > joy_axis_max / 2
		if up || down {
			if joy_menu_hold == 0
				|| (joy_menu_hold >= joy_repeat_delay && (joy_menu_hold - joy_repeat_delay) % joy_repeat_every == 0) {
				joy_post_key(if up { key_uparrow } else { key_downarrow })
			}
			joy_menu_hold++
		} else {
			joy_menu_hold = 0
		}
		if joy_pressed('select', joy_button(joy_button_use)) {
			joy_post_key(key_enter)
			joy_use_blocked = true
		}
		if joy_pressed('back', joy_button(joy_button_back)) {
			joy_post_key(key_backspace)
		}
		return
	}
	joy_menu_hold = 0
	// A button held into or out of the menu must not count as a new press.
	joy_held['select'] = joy_button(joy_button_use)
	joy_held['back'] = joy_button(joy_button_back)
	if gamestate == .level && joy_pressed('map', joy_button(joy_button_map) || joy_button(joy_button_select)) {
		joy_post_key(key_tab)
	}
	if joy_pressed('prev', joy_button(joy_button_prev_weapon)) {
		joy_cycle_weapon(-1)
	}
}

fn joy_post_key(key int) {
	d_post_event(&Event{
		typ:   .keydown
		data1: key
	})
	d_post_event(&Event{
		typ:   .keyup
		data1: key
	})
}

// Reads the controller and turns its presses into events, once per tic
// however many players' commands are built in it.
pub fn joy_tic(tic int) {
	if tic == joy_last_tic {
		return
	}
	joy_last_tic = tic
	i_joystick_poll()
	joy_post_events()
}

// The order the bumpers step through, each weapon beside its slot partner.
const joy_weapon_order = [WeaponType.fist, .chainsaw, .pistol, .shotgun, .supershotgun, .chaingun,
	.missile, .plasma, .bfg]

// Asks for the next (dir 1) or previous (dir -1) weapon the player owns. A
// request is a 3 bit slot, so the super shotgun is asked for as the shotgun,
// which the player code turns into the super shotgun, as key 3 does. A step
// whose request the player code would turn back into the weapon in hand (the
// fist while holding the chainsaw) is passed over.
fn joy_cycle_weapon(dir int) {
	if consoleplayer < 0 || consoleplayer >= players.len {
		return
	}
	p := players[consoleplayer]
	cur := joy_weapon_order.index(p.readyweapon)
	n := joy_weapon_order.len
	for step in 1 .. n {
		w := joy_weapon_order[(cur + dir * step + n * 2) % n]
		if p.weaponowned[int(w)] == 0 {
			continue
		}
		req := if w == .supershotgun { WeaponType.shotgun } else { w }
		if p_weapon_for_request(p, req) != p.readyweapon {
			weapon_request = int(req)
			return
		}
	}
}
