@[has_globals]
module core

// Play functions, animation, global header.

pub const float_speed = frac_unit * 4
pub const maxhealth = 100
pub const viewheight_fixed = 41 * frac_unit
pub const viewheight = 41

pub const maxbob = 0x100000
// mapblocks are used to check movement against lines and things
pub const mapblockunits = 128
pub const mapblocksize = mapblockunits * frac_unit
pub const mapblockshift = frac_bits + 7
pub const mapbmask = mapblocksize - 1
pub const mapbtofrac = mapblockshift - frac_bits

// player radius for movement checking
pub const playerradius = 16 * frac_unit
// maxradius is for precalculated sector block boxes; the spider demon is
// larger, but we do not have any moving sectors nearby
pub const maxradius = 32 * frac_unit
pub const gravity = frac_unit
pub const maxmove = 30 * frac_unit
pub const userange = 64 * frac_unit
pub const meleerange = 64 * frac_unit
pub const missilerange = 32 * 64 * frac_unit
// follow a player exlusively for 3 seconds
pub const basethreshold = 100
pub const onfloorz = int_min
pub const onceilingz = int_max

pub struct DivLine {
pub mut:
	x  Fixed
	y  Fixed
	dx Fixed
	dy Fixed
}

// The REJECT lump: which sector pairs can never see each other.
__global rejectmatrix = []u8{}
// The BLOCKMAP lump, and the same data past its four word header.
__global blockmaplump = []i16{}
__global blockmap = []i16{}
__global bmapwidth = 0
__global bmapheight = 0 // size in mapblocks
// origin of block map
__global bmaporgx = Fixed(0)
__global bmaporgy = Fixed(0)
// for thing chains
__global blocklinks = []&Mobj{}
