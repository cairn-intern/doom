@[has_globals]
module core


__global maplumpinfo = &LumpInfo(unsafe { nil })
__global level_setup_count = 0
__global last_setup_episode = 0
__global last_setup_map = 0
__global totallines = 0

pub fn p_setup_level(episode int, mapnum int, playermask int, skill int) {
	level_setup_count++
	// Make sure all sounds are stopped before the level changes.
	s_start()
	s_level_music(episode, mapnum)
	hu_start()
	automapactive = false
	last_setup_episode = episode
	last_setup_map = mapnum
	gameskill = skill
	gameepisode = episode
	gamemap = mapnum
	_ = playermask
	leveltime = 0
	set_game_state(.level)
	render_was_patch = false
	totalkills = 0
	totalitems = 0
	totalsecret = 0
	for i in 0 .. maxplayers {
		players[i].killcount = 0
		players[i].secretcount = 0
		players[i].itemcount = 0
		players[i].mo = unsafe { nil }
	}
	mobjs.clear()
	braintargets.clear()
	r_init_data()
	p_init_pic_anims()
	p_init_switch_list()
	
	// Get the map lump name
	mut lumpname := ''
	if gamemode == .commercial {
		if mapnum < 10 {
			lumpname = 'MAP0${mapnum}'
		} else {
			lumpname = 'MAP${mapnum}'
		}
	} else {
		lumpname = 'E${episode}M${mapnum}'
	}
	// Load map data from WAD
	wad := load_wad_with_options(iwad_path, true, false) or {
		println('p_setup_level: failed to load wad: ${err}')
		return
	}
	
	if !wad.has_lump(lumpname) {
		println('p_setup_level: lump ${lumpname} not found')
		return
	}
	
	map_base := wad.find_lump_index(lumpname)
	
	// Load all map components
	p_load_blockmap(map_base + 10) // ML_BLOCKMAP
	p_load_vertexes(map_base + 4) // ML_VERTEXES
	p_load_sectors(map_base + 8)  // ML_SECTORS
	p_load_sidedefs(map_base + 3) // ML_SIDEDEFS
	p_load_linedefs(map_base + 2) // ML_LINEDEFS
	p_load_subsectors(map_base + 6) // ML_SSECTORS
	p_load_nodes(map_base + 7)    // ML_NODES
	p_load_segs(map_base + 5)     // ML_SEGS
	p_load_reject(map_base + 9)   // ML_REJECT
	p_group_lines()
	// The sky flat's number, as Doom sets it with each level: shots and
	// missiles check for sky, whether or not a frame has been drawn.
	skyflatnum = get_flat_num_for_name(skyflatname)
	// Things need the finished sectors, so they come last. A save being
	// loaded brings its own things, and replaces the specials set up here.
	if !savegame_loading {
		p_load_things(map_base + 1) // ML_THINGS
		if playeringame[0] && players[0].mo == unsafe { nil } {
			eprintln('p_setup_level: ${lumpname} has no player 1 start')
		}
	}
	// set up world state
	p_spawn_specials()

	v_clear_screen(0)
	_ = r_patch_num_for_name('TITLEPIC')
}

pub fn p_init() {
	level_setup_count = 0
}

pub fn p_load_things(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numthings := data.len / 10
	
	for i in 0 .. numthings {
		offset := i * 10
		mt := &MapThing{
			x: i16(data[offset]) | (i16(data[offset + 1]) << 8)
			y: i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)
			angle: i16(data[offset + 4]) | (i16(data[offset + 5]) << 8)
			typ: i16(data[offset + 6]) | (i16(data[offset + 7]) << 8)
			options: i16(data[offset + 8]) | (i16(data[offset + 9]) << 8)
		}
		p_spawn_map_thing(mt)
	}
}

pub fn p_load_vertexes(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numvertexes = data.len / 4
	println('p_load_vertexes: lump=${lump}, data.len=${data.len}, numvertexes=${numvertexes}')
	vertexes = []Vertex{len: numvertexes}
	
	for i in 0 .. numvertexes {
		offset := i * 4
		x := i16(data[offset]) | (i16(data[offset + 1]) << 8)
		y := i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)
		vertexes[i] = Vertex{
			x: Fixed(int(x) << frac_bits)
			y: Fixed(int(y) << frac_bits)
		}
	}
}

pub fn p_load_sectors(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numsectors = data.len / 26
	sectors = []Sector{len: numsectors}
	
	for i in 0 .. numsectors {
		offset := i * 26
		floorheight := i16(data[offset]) | (i16(data[offset + 1]) << 8)
		ceilingheight := i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)
		
		floorpic_name := bytes_to_name(data[offset + 4 .. offset + 12])
		ceilingpic_name := bytes_to_name(data[offset + 12 .. offset + 20])
		
		floorpic := i16(get_flat_num_for_name(floorpic_name))
		ceilingpic := i16(get_flat_num_for_name(ceilingpic_name))
		
		lightlevel := i16(data[offset + 20]) | (i16(data[offset + 21]) << 8)
		special := i16(data[offset + 22]) | (i16(data[offset + 23]) << 8)
		tag := i16(data[offset + 24]) | (i16(data[offset + 25]) << 8)
		
		sectors[i] = Sector{
			floorheight: Fixed(int(floorheight) << frac_bits)
			ceilingheight: Fixed(int(ceilingheight) << frac_bits)
			floorpic: floorpic
			ceilingpic: ceilingpic
			lightlevel: lightlevel
			special: special
			tag: tag
		}
	}
}

pub fn p_load_sidedefs(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numsides = data.len / 30
	sides = []Side{len: numsides}
	
	for i in 0 .. numsides {
		offset := i * 30
		textureoffset := i16(data[offset]) | (i16(data[offset + 1]) << 8)
		rowoffset := i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)
		
		toptexture_name := bytes_to_name(data[offset + 4 .. offset + 12])
		bottomtexture_name := bytes_to_name(data[offset + 12 .. offset + 20])
		midtexture_name := bytes_to_name(data[offset + 20 .. offset + 28])
		
		top_num := i16(get_wall_texture_num_for_name(toptexture_name))
		bottom_num := i16(get_wall_texture_num_for_name(bottomtexture_name))
		mid_num := i16(get_wall_texture_num_for_name(midtexture_name))
		
		sector_idx := i16(data[offset + 28]) | (i16(data[offset + 29]) << 8)
		
		sides[i] = Side{
			textureoffset: Fixed(int(textureoffset) << frac_bits)
			rowoffset: Fixed(int(rowoffset) << frac_bits)
			toptexture: top_num
			bottomtexture: bottom_num
			midtexture: mid_num
		}
		
		// Link to sector
		sec := int(sector_idx)
		if sec >= 0 && sec < numsectors {
			sides[i].sector = unsafe { &sectors[sec] }
		}
	}
}

pub fn p_load_linedefs(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numlines = data.len / 14
	println('p_load_linedefs: lump=${lump}, data.len=${data.len}, numlines=${numlines}, numvertexes=${numvertexes}')
	lines = []Line{len: numlines}
	
	for i in 0 .. numlines {
		offset := i * 14
		v1 := u16(data[offset]) | (u16(data[offset + 1]) << 8)
		v2 := u16(data[offset + 2]) | (u16(data[offset + 3]) << 8)
		flags := i16(data[offset + 4]) | (i16(data[offset + 5]) << 8)
		special := i16(data[offset + 6]) | (i16(data[offset + 7]) << 8)
		tag := i16(data[offset + 8]) | (i16(data[offset + 9]) << 8)
		
		
		mut line := unsafe { &lines[i] }
		if int(v1) < numvertexes {
			line.v1 = unsafe { &vertexes[v1] }
		} else {
			println('ERROR: v1=${v1} >= numvertexes=${numvertexes}')
		}
		if int(v2) < numvertexes {
			line.v2 = unsafe { &vertexes[v2] }
		} else {
			println('ERROR: v2=${v2} >= numvertexes=${numvertexes}')
		}
		line.dx = line.v2.x - line.v1.x
		line.dy = line.v2.y - line.v1.y
		line.flags = flags
		line.special = special
		line.tag = tag
		line.sidenum[0] = i16(data[offset + 10]) | (i16(data[offset + 11]) << 8)
		line.sidenum[1] = i16(data[offset + 12]) | (i16(data[offset + 13]) << 8)
		
		if line.v1.x < line.v2.x {
			line.bbox[box_left] = line.v1.x
			line.bbox[box_right] = line.v2.x
		} else {
			line.bbox[box_left] = line.v2.x
			line.bbox[box_right] = line.v1.x
		}
		if line.v1.y < line.v2.y {
			line.bbox[box_bottom] = line.v1.y
			line.bbox[box_top] = line.v2.y
		} else {
			line.bbox[box_bottom] = line.v2.y
			line.bbox[box_top] = line.v1.y
		}

		// A line rising to the right has positive slope whichever way it
		// was drawn.
		if line.dx == 0 {
			line.slopetype = .vertical
		} else if line.dy == 0 {
			line.slopetype = .horizontal
		} else if (line.dy > 0) == (line.dx > 0) {
			line.slopetype = .positive
		} else {
			line.slopetype = .negative
		}
		
		if line.sidenum[0] >= 0 && line.sidenum[0] < numsides {
			line.frontsector = sides[line.sidenum[0]].sector
		}
		if line.sidenum[1] >= 0 && line.sidenum[1] < numsides {
			line.backsector = sides[line.sidenum[1]].sector
		}
	}
}

pub fn p_load_segs(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numsegs = data.len / 12
	segs = []Seg{len: numsegs}
	
	for i in 0 .. numsegs {
		offset := i * 12
		v1 := u16(data[offset]) | (u16(data[offset + 1]) << 8)
		v2 := u16(data[offset + 2]) | (u16(data[offset + 3]) << 8)
		angle := u16(data[offset + 4]) | (u16(data[offset + 5]) << 8)
		line_idx := i16(data[offset + 6]) | (i16(data[offset + 7]) << 8)
		side := i16(data[offset + 8]) | (i16(data[offset + 9]) << 8)
		offset_ := i16(data[offset + 10]) | (i16(data[offset + 11]) << 8)
		
		mut seg := unsafe { &segs[i] }
		if int(v1) < numvertexes {
			seg.v1 = unsafe { &vertexes[v1] }
		}
		if int(v2) < numvertexes {
			seg.v2 = unsafe { &vertexes[v2] }
		}
		seg.angle = angle
		seg.offset = Fixed(int(offset_) << frac_bits)
		
		if line_idx >= 0 && line_idx < numlines {
			seg.linedef = unsafe { &lines[line_idx] }
			sn := seg.linedef.sidenum[side]
			if sn >= 0 && sn < numsides {
				seg.sidedef = unsafe { &sides[sn] }
			}
			if side == 0 {
				seg.frontsector = seg.linedef.frontsector
				seg.backsector = seg.linedef.backsector
			} else {
				seg.frontsector = seg.linedef.backsector
				seg.backsector = seg.linedef.frontsector
			}
		}
	}
}

pub fn p_load_subsectors(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }
	
	numsubsectors = data.len / 4
	subsectors = []Subsector{len: numsubsectors}
	
	for i in 0 .. numsubsectors {
		offset := i * 4
		// WAD format: numsegs (2 bytes), firstseg (2 bytes)
		seg_count := i16(data[offset]) | (i16(data[offset + 1]) << 8)
		firstseg := i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)

		subsectors[i] = Subsector{
			firstline: firstseg
			numlines: seg_count
		}
	}
	
	// Link to sectors
	for i in 0 .. numsubsectors {
		mut ss := unsafe { &subsectors[i] }
		if ss.firstline >= 0 && int(ss.firstline) < numsegs {
			seg := unsafe { &segs[ss.firstline] }
			ss.sector = seg.frontsector
		}
	}
}

pub fn p_load_nodes(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data := wad.read_lump_num(lump) or { return }

	// Doom mapnode_t is 28 bytes: x(2) y(2) dx(2) dy(2) bbox[2][4](16) children[2](4)
	numnodes = data.len / 28
	if numnodes <= 0 {
		return
	}

	nodes = []Node{len: numnodes}

	for i in 0 .. numnodes {
		offset := i * 28
		if offset + 28 > data.len {
			break
		}

		// Partition line origin and direction (i16 -> Fixed via << 16)
		x := i16(data[offset]) | (i16(data[offset + 1]) << 8)
		y := i16(data[offset + 2]) | (i16(data[offset + 3]) << 8)
		dx := i16(data[offset + 4]) | (i16(data[offset + 5]) << 8)
		dy := i16(data[offset + 6]) | (i16(data[offset + 7]) << 8)

		nodes[i] = Node{
			x: Fixed(int(x) << frac_bits)
			y: Fixed(int(y) << frac_bits)
			dx: Fixed(int(dx) << frac_bits)
			dy: Fixed(int(dy) << frac_bits)
		}

		// Bounding boxes: bbox[2][4] — 4 i16 values per child (top, bottom, left, right)
		// Stored at bytes 8..23 in the node record
		for j in 0 .. 2 {
			for k in 0 .. 4 {
				box_offset := offset + 8 + j * 8 + k * 2
				val := i16(data[box_offset]) | (i16(data[box_offset + 1]) << 8)
				nodes[i].bbox[j][k] = Fixed(int(val) << frac_bits)
			}
		}

		// Children indices (2 u16 values) at bytes 24-27
		for j in 0 .. 2 {
			child_offset := offset + 24 + j * 2
			child := u16(data[child_offset]) | (u16(data[child_offset + 1]) << 8)
			nodes[i].children[j] = child
		}
	}
}

pub fn p_load_blockmap(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data :=wad.read_lump_num(lump) or { return }
	
	if data.len < 8 {
		return
	}
	
	count := data.len / 2
	if count >= 0x10000 {
		return
	}
	
	blockmaplump = []i16{len: count}
	for i in 0 .. count {
		mut t := i16(data[i * 2]) | (i16(data[i * 2 + 1]) << 8)
		blockmaplump[i] = t
	}
	
	blockmap = blockmaplump[4..]
	
	bmaporgx = Fixed(int(blockmaplump[0]) << frac_bits)
	bmaporgy = Fixed(int(blockmaplump[1]) << frac_bits)
	bmapwidth = int(blockmaplump[2])
	bmapheight = int(blockmaplump[3])
	
	blocklinks = []&Mobj{len: bmapwidth * bmapheight, init: unsafe { nil }}
}

pub fn p_load_reject(lump int) {
	wad := load_wad_with_options(iwad_path, true, false) or { return }
	data :=wad.read_lump_num(lump) or { return }
	
	rejectmatrix = data.clone()
	println('p_load_reject: ${data.len} bytes')
}

pub fn p_group_lines() {
	// Look up sector number for each subsector
	for i in 0 .. numsubsectors {
		mut ss := unsafe { &subsectors[i] }
		if int(ss.firstline) < numsegs {
			seg := unsafe { &segs[ss.firstline] }
			// The subsector lies on the side of the line its seg faces,
			// which is the back side for about half of them.
			if seg.sidedef != unsafe { nil } {
				ss.sector = seg.sidedef.sector
			}
		}
	}
	
	// Reset linecount for all sectors
	for i in 0 .. numsectors {
		sectors[i].linecount = 0
	}
	
	// Count lines in each sector
	totallines = 0
	for i in 0 .. numlines {
		mut li := unsafe { &lines[i] }
		if li.frontsector != unsafe { nil } {
			li.frontsector.linecount++
			totallines++
		}
		if li.backsector != unsafe { nil } && voidptr(li.backsector) != voidptr(li.frontsector) {
			li.backsector.linecount++
			totallines++
		}
	}
	
	// Allocate line buffer for each sector
	for i in 0 .. numsectors {
		if sectors[i].linecount > 0 {
			sectors[i].lines = unsafe { []&Line{len: sectors[i].linecount} }
		}
		sectors[i].linecount = 0
	}
	
	// Assign lines to sectors
	for i in 0 .. numlines {
		li := unsafe { &lines[i] }
		
		if li.frontsector != unsafe { nil } {
			mut sector := li.frontsector
			sector.lines[sector.linecount] = li
			sector.linecount++
		}
		
		if li.backsector != unsafe { nil } && voidptr(li.frontsector) != voidptr(li.backsector) {
			mut sector := li.backsector
			sector.lines[sector.linecount] = li
			sector.linecount++
		}
	}
	
	// Generate bounding boxes for sectors
	for i in 0 .. numsectors {
		mut sec := unsafe { &sectors[i] }
		if sec.linecount > 0 {
			mut minx := Fixed(0x7fffffff)
			mut maxx := Fixed(-0x80000000)
			mut miny := Fixed(0x7fffffff)
			mut maxy := Fixed(-0x80000000)
			
			for j in 0 .. sec.linecount {
				li := sec.lines[j]
				if li.v1.x < minx { minx = li.v1.x }
				if li.v1.x > maxx { maxx = li.v1.x }
				if li.v2.x < minx { minx = li.v2.x }
				if li.v2.x > maxx { maxx = li.v2.x }
				if li.v1.y < miny { miny = li.v1.y }
				if li.v1.y > maxy { maxy = li.v1.y }
				if li.v2.y < miny { miny = li.v2.y }
				if li.v2.y > maxy { maxy = li.v2.y }
			}
			// set the sound origin to the middle of the bounding box
			sec.soundorg.x = (maxx + minx) / 2
			sec.soundorg.y = (maxy + miny) / 2
			// The blockmap cells the sector can touch, grown by the largest
			// thing radius, for finding things when the sector moves.
			sec.blockbox[box_top] = p_clamp_block(int(maxy - bmaporgy + maxradius) >> mapblockshift,
				bmapheight)
			sec.blockbox[box_bottom] = p_clamp_block(int(miny - bmaporgy - maxradius) >> mapblockshift,
				bmapheight)
			sec.blockbox[box_right] = p_clamp_block(int(maxx - bmaporgx + maxradius) >> mapblockshift,
				bmapwidth)
			sec.blockbox[box_left] = p_clamp_block(int(minx - bmaporgx - maxradius) >> mapblockshift,
				bmapwidth)
		}
	}
}

fn p_clamp_block(v int, size int) int {
	if v < 0 {
		return 0
	}
	if v >= size {
		return size - 1
	}
	return v
}


pub fn p_get_num_for_map(episode int, mapnum int) int {
	_ = episode
	_ = mapnum
	return 0
}

pub fn p_remove_slime_trails() {}

pub fn p_check_lump_for_emerald() {
	// Check if level has emerald
}
