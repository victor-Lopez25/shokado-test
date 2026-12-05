// Shokado as a whole is licensed under the following standard MIT license:
//
// ----------------------------------------------------------------------
// Copyright © 2026 Dale Weiler
//
// Permission is hereby granted, free of charge, to any person obtaining
// a copy of this software and associated documentation files (the
// "Software"), to deal in the Software without restriction, including
// without limitation the rights to use, copy, modify, merge, publish,
// distribute, sublicense, and/or sell copies of the Software, and to
// permit persons to whom the Software is furnished to do so, subject to
// the following conditions:
//
// The above copyright notice and this permission notice shall be
// included in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
// IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
// CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
// TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
// SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
// ----------------------------------------------------------------------
//
// Portions of this software are derived from third-party works licensed
// under terms compatible with the above MIT license:
//
// The math library (src/lib/shokado/skd_math.c and src/lib/shokado/math/*)
// is ported from the math library of musl, Copyright © 2005-2020 Rich
// Felker, et al., and licensed under the standard MIT terms.
//
// Much of that code is
// Copyright © 1993,2004 Sun Microsystems or
// Copyright © 2017-2018 Arm Limited
// and labelled as such in comments in the individual source files. All
// have been licensed under extremely permissive terms.
//
// The half-precision arithmetic in src/lib/shokado/skd_math.c is ported
// from Berkeley SoftFloat Release 3e, Copyright © 2011-2018 The Regents
// of the University of California, and licensed under a 3-clause BSD
// license (license text in the source file).
//
// The raymarching test (test/cases/raymarch.bento) is a port of Inigo
// Quilez's "Raymarching - Primitives", Copyright © 2013 Inigo Quilez,
// and licensed under the standard MIT terms (license text in the source
// file).
package bento

// Configuration knobs for Shokado.
SKD_VERSION_MAJOR :: 0
SKD_VERSION_MINOR :: 1
SKD_VERSION_PATCH :: 0

// Memory

// Default arena chunk size in bytes. Larger allocations are a multiple of this chunk size.
SKD_ARENA_DEFAULT_CHUNK_SIZE :: 1048576

// Default scratch chunk size in bytes. Larger allocations are a multiple of this chunk size.
SKD_SCRATCH_DEFAULT_CHUNK_SIZE :: 16384

// Small buffer inline storage size. Larger buffer streams switch to the heap when out of inline
// storage.
SKD_BUFFER_CAPACITY :: 4096

// Words of storage in a SKDExcept for the state of one execution. Exception handling given by the
// host keeps its state there and can store a pointer to more in the first word.
SKD_EXCEPT_WORDS :: 32

// Minimum number of slots a table should start with.
SKD_TABLE_MINIMUM :: 16

// Ratio of slots to entries above which clearing a table frees the slots.
SKD_TABLE_SHRINK_FACTOR :: 8

// IR

// Deepest nesting of ifs and loops in a module, and of types in an IR image. Modules and images
// nested deeper are refused. Calls are not inlined where inlining would nest deeper. This limit is
// necessary to bound the stack, as passes recurse once per level of nesting.
SKD_IR_DEPTH :: 1024

// Deepest nesting of types, counting every level from the type to its scalars. Deeper types are an
// error in sema and when instances are made, and the verifier refuses them. This limit is necessary
// to bound the stack, as walks over types recurse once per level.
SKD_TYPE_DEPTH :: 64

// Maximum number of continue and break edges in one loop. Loops with more edges are refused. Calls
// are left in place when inlining them would go past this. This limit is necessary to bound the
// memory the verifier allocates for the edges of each loop.
SKD_IR_EDGES :: 65536

// Maximum number of scalars in one constant or in the data of one constant global. Larger ones are
// an error. This limit is necessary to bound the memory used to fold constants. The SPIR-V
// generator applies the same limit to the parts of aggregates it rebuilds for copies and selects.
SKD_CONST_LIMIT :: (1<<20)

// Instantiation budget in instructions of generic functions. The number of instructions in the
// module is multiplied by SKD_IR_INSTANCE_GROWTH and SKD_IR_INSTANCE_BASE is added. Calls that
// would instantiate past the budget are an error. This limit is necessary to prevent exponential
// growth, as each instance can call several more.
SKD_IR_INSTANCE_GROWTH :: 4
SKD_IR_INSTANCE_BASE   :: (1<<16)

// Deepest nesting of instantiations, where a compile-time value needs a function defined while
// another is. Deeper nesting is an error. This limit is necessary to bound the stack, as the
// instancer recurses once per level.
SKD_IR_INSTANCE_DEPTH :: 64

// Optimizer

// Inlining budget in units of IR size. The size of the module is multiplied by
// SKD_OPT_INLINE_GROWTH and SKD_OPT_INLINE_BASE is added. Calls that would exceed the budget are
// not inlined. This limit is necessary to prevent exponential growth, as each call inlines a
// separate clone of the callee and clones multiply at every level of the call graph. In the future,
// loop rolling will be used to bound this growth further. Calls to functions marked inline(true)
// skip the budget and stop at SKD_OPT_INLINE_CEILING units instead.
SKD_OPT_INLINE_GROWTH  :: 4
SKD_OPT_INLINE_BASE    :: (1<<21)
SKD_OPT_INLINE_CEILING :: (1<<24)

// Maximum number of leaves a struct or array is split into by scalar replacement of aggregates.
// Larger ones are left whole. This limit is necessary to keep each copy of a large aggregate from
// turning into one instruction per leaf.
SKD_OPT_SROA_LEAVES :: 64

// Growth budget for scalar replacement of aggregates, in instructions. The size of the function is
// multiplied by SKD_OPT_SROA_GROWTH and SKD_OPT_SROA_LEAVES is added. Functions that would grow
// past the budget are not split. This limit is necessary as each PHI and select of an aggregate
// becomes one instruction per leaf.
SKD_OPT_SROA_GROWTH :: 4

// Percentage of the scalars of a loaded struct or array that must be read for the load to stay
// whole. Loads that read less than this are narrowed to loads of only the parts read. This limit is
// necessary as reading nearly all of an aggregate in pieces needs more instructions than one load
// of the whole.
SKD_OPT_NARROW_SHARE :: 90

// Maximum number of instructions in both arms of an if for it to be converted into selects. Larger
// ifs stay branches. This limit is necessary as both arms of a converted if always run.
SKD_OPT_IFCONV_LIMIT :: 16

// Maximum number of instructions cloned to invert a loop, the test of the loop counted once for the
// guard and once for every continue. Larger loops keep their test at the top. This limit is
// necessary as every continue of an inverted loop gets its own clone of the test.
SKD_OPT_INVERT_LIMIT :: 256

// Maximum number of inserts an extract is folded through in one run of the fold pass. The extract
// keeps the value it reached, so the next run goes on from there. This limit is necessary as every
// extract of a long chain of inserts would otherwise walk the whole chain.
SKD_OPT_FOLD_DEPTH :: 64

// Generators

// Most ranges of a domain tested or chosen between one at a time by member and rank. Domains with
// more ranges are searched in halves through constant tables of their ranges instead.
SKD_LOWER_SEARCH :: 8

// Maximum number of outputs of an entry point in SPIR-V. Entry points with more outputs fail. This
// limit is necessary to keep the output variables in a fixed array.
SKD_SPIRV_OUTPUT_LIMIT :: 16

// Formatting

// Maximum padding width in a format such as '{:>8}'. Wider is a malformed format. This limit is
// necessary to keep the width from overflowing while it is parsed.
SKD_FMT_WIDTH_LIMIT :: 9999

// Bits in each word of a bitset, 64 or 32. 32 is faster on 32-bit systems and on targets such as
// WebAssembly where 64-bit operations are slower.
SKD_BITSET_WORD_SIZE :: 64

// Bits in each limb of a big integer, 64 or 32. 32 is faster on 32-bit systems and on targets such
// as WebAssembly where 64-bit operations are slower.
SKD_BIGINT_WORD_SIZE :: 64

// Configuration knobs for Bento.

// Deepest nesting of expressions, statements, and types the parser accepts. Nesting deeper than
// this is an error.
BTO_PARSE_DEPTH :: 1024

// Number of tokens the parser reads from the lexer at a time.
BTO_PARSE_TOKENS :: 64

// Maximum number of overloads allowed in one scope, including those brought in with 'using'. More
// overloads than this is an error. This limit is necessary to prevent quadratic behavior as each
// call is matched against every overload.
BTO_SEMA_OVERLOAD_LIMIT :: 255

// Number of steps of a path compared when checking that references given to one call don't
// overlap and that each sampler samples or compares but not both. Steps past this are ignored,
// which can refuse references that don't overlap but never accepts ones that do, and never takes
// two paths cut at the limit as the same sampler.
BTO_SEMA_PATH_LIMIT :: 32

// Maximum number of samplers one function can use, directly and through its calls, when checking
// that each sampler samples or compares but not both. More samplers than this is an error. This
// limit is necessary to bound the work, since structs reused as fields can hold exponentially many
// samplers.
BTO_SEMA_SAMPLER_LIMIT :: 1024

// Number of times one proof about indices, counts, and 'requires' clauses splits a form at the
// bounds of a 'const for' variable. Past this a form is bounded by the ranges of its unknowns
// alone, which can refuse an index that is always in range but never accepts one that isn't.
BTO_AFFINE_STEPS :: (1<<14)

// Longest chain of 'const for' variables, each bounded by the one before, that one proof follows.
// Past this a form is bounded by the ranges of its unknowns alone, which can refuse an index that
// is always in range but never accepts one that isn't. This limit is necessary to bound the stack,
// as proofs recurse once per variable in the chain.
BTO_AFFINE_DEPTH :: 64

// Longest identifier given in a 'did you mean' hint.
BTO_SEMA_TYPO_LIMIT :: 64

// Maximum number of character comparisons spent on 'did you mean' hints in one run of sema.
// Unknown identifiers past this get no hint. This limit is necessary to prevent quadratic behavior
// as each unknown identifier is compared against every visible identifier.
BTO_SEMA_TYPO_BUDGET :: (1<<24)

// Maximum length of an array spread with '...' into a compound literal that is copied one element
// at a time. Longer arrays are copied by a loop. This limit is necessary to keep the size of the
// IR proportional to the source rather than to the lengths of the arrays.
BTO_BUILD_SPREAD_LIMIT :: 8
SKD_OS_WINDOWS         :: 1
SKD_ARCH_X86_64        :: 1
SKD_COMPILER_CLANG     :: 1
SKD_ABI_MSVC           :: 1
SKD_NULLPTR            :: 0
false                  :: 0
true                   :: 1

SKDSint8    :: i8
SKDSint16   :: i16
SKDSint32   :: i32
SKDSint64   :: i64
SKDUint8    :: u8
SKDUint16   :: u16
SKDUint32   :: u32
SKDUint64   :: u64
SKDFloat32  :: f32
SKDFloat64  :: f64
SKDLength   :: u64
SKDOffset   :: SKDUint64
SKDAddress  :: u64
SKDBool     :: bool
SKDLocation :: SKDUint32

// has the same format as odin string
SKDString :: string

SKDBytes :: struct {
	buffer: ^SKDUint8,
	length: SKDLength,
}

SKDWords :: struct {
	buffer: ^SKDUint32,
	length: SKDLength,
}

SKDElements :: struct {
	buffer: rawptr,
	length: SKDLength,
}

SKD_LOCATION_NONE :: 0xffffffff
SKD_OFFSET_NONE   :: ~SKDOffset(0)
SKD_LENGTH_MAX    :: ~SKDLength(0)

SKDStatus :: enum i32 {
	OK            = 0,
	OOM           = 1,
	IO            = 2,
	EOS           = 3,
	NOT_FOUND     = 4,
	INVALID       = 5,
	UNSUPPORTED   = 6,
	UNIMPLEMENTED = 7,
	LEX           = 8,
	PARSE         = 9,
	SEMA          = 10,
	LINK          = 11,
	GEN           = 12,
}

SKDDiagnosticKind :: enum i32 {
	ERROR   = 0,
	WARNING = 1,
	REMARK  = 2,
	HELP    = 3,
	NOTE    = 4,
}

SKDFloat8 :: struct {
	bits: SKDUint8, // Not currently used but for future ML use.
} // Not currently used but for future ML use.

SKDFloat16 :: struct {
	bits: SKDUint16,
}

SKDWord8 :: struct #raw_union {
	u: SKDUint8,
	i: SKDSint8,
	f: SKDFloat8,
}

SKDWord16 :: struct #raw_union {
	u: SKDUint16,
	i: SKDSint16,
	f: SKDFloat16,
}

SKDWord32 :: struct #raw_union {
	u: SKDUint32,
	i: SKDSint32,
	f: SKDFloat32,
}

SKDWord64 :: struct #raw_union {
	u: SKDUint64,
	i: SKDSint64,
	f: SKDFloat64,
}

SKDUint128 :: struct {
	lo: SKDUint64,
	hi: SKDUint64,
}

SKDLanes :: struct {
	buffer: ^SKDUint64,
	length: SKDLength,
}

SKDDiagnostic :: struct {
	kind:    SKDDiagnosticKind,
	status:  SKDStatus,
	file:    SKDString, // or empty when unknown
	offset:  SKDOffset, // in bytes into file, or SKD_OFFSET_NONE
	line:    SKDUint32, // from 1, or 0 when unknown
	column:  SKDUint32, // from 1, or 0 when unknown
	message: SKDString,
}

// Binary searchable table of offsets to their source lines. Used to accelerate line and column
// lookups from byte offsets.
SKDLocations :: struct {
	// Binary searchable table of offsets to their source lines. Used to accelerate line and column
	// lookups from byte offsets.
	buffer: ^SKDLocation,

	// Binary searchable table of offsets to their source lines. Used to accelerate line and column
	// lookups from byte offsets.
	length: SKDLength,
}

SKDLines :: struct {
	starts: SKDLocations, // backed by skd_lines_init's allocator
	length: SKDLength,    // of the source
}

SKDVecHeader :: struct {
	allocator: ^SKDAllocator, // The backing allocator for this vec
	length:    SKDLength,
	capacity:  SKDLength,
}

SKD_VEC_ALIGNMENT   :: 8
SKD_VEC_HEADER_SIZE :: size_of(SKDVecHeader) + ((0~size_of(SKDVecHeader)+1)&((SKD_VEC_ALIGNMENT)-1))

SKDBitsetWord :: SKDUint64

SKD_BITSET_SHIFT :: 6
SKD_BITSET_BITS  :: (SKDLength(1)<<SKD_BITSET_SHIFT)

SKDBitset :: struct {
	allocator: ^SKDAllocator,  // The backing allocator for this bitset
	words:     ^SKDBitsetWord, // backed by SKDBitset::allocator
	size:      SKDLength,
}

SKDBigintWord :: SKDUint64

// Bits in a big integer. Any f64 fits when printed exactly.
SKD_BIGINT_BITS  :: 1536
SKD_BIGINT_LIMBS :: (SKD_BIGINT_BITS/SKD_BIGINT_WORD_SIZE)

SKDBigint :: struct {
	buffer: [24]SKDBigintWord,
	length: SKDLength,
}

SKDFloatFormat :: struct {
	precision: SKDSint32,
	minimum:   SKDSint32,
	maximum:   SKDSint32,
}

SKDVersion :: struct {
	major: SKDUint8,
	minor: SKDUint8,
	patch: SKDUint8,
}

@(default_calling_convention="c")
foreign lib {
	skd_status_string        :: proc(status: SKDStatus) -> SKDString ---
	skd_diagnostic_kind_name :: proc(kind: SKDDiagnosticKind) -> SKDString ---
	skd_memory_copy          :: proc(destination: rawptr, source: rawptr, length: SKDLength) ---
	skd_memory_fill          :: proc(destination: rawptr, value: SKDUint8, length: SKDLength) ---
	skd_memory_compare       :: proc(a: rawptr, b: rawptr, length: SKDLength) -> SKDSint32 ---
	skd_string_fold_equal    :: proc(lhs: SKDString, rhs: SKDString) -> SKDBool ---
	skd_string_search        :: proc(strings: ^SKDString, count: SKDLength, name: SKDString) -> SKDLength ---
	skd_string_qualify       :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, module: SKDString, name: SKDString, qualified: ^SKDString) -> SKDBool ---
	skd_string_find          :: proc(_string: SKDString, needle: SKDString, index: ^SKDLength) -> SKDBool ---
	skd_string_until         :: proc(_string: SKDString, set: SKDString) -> SKDLength ---
	skd_lines_init           :: proc(ctx: ^SKDContext, lines: ^SKDLines, allocator: ^SKDAllocator, source: SKDString) -> SKDBool ---
	skd_lines_find           :: proc(lines: ^SKDLines, offset: SKDLength, line: ^SKDUint32, column: ^SKDUint32) ---
	skd_diagnostic_make      :: proc(status: SKDStatus, file: SKDString, lines: ^SKDLines, offset: SKDOffset) -> SKDDiagnostic ---
	skd_diagnostic_bare      :: proc(status: SKDStatus) -> SKDDiagnostic ---
}

SKDCompare :: proc "c" (udata: rawptr, a: rawptr, b: rawptr) -> SKDSint32

@(default_calling_convention="c")
foreign lib {
	skd_sort               :: proc(data: rawptr, spare: rawptr, count: SKDLength, size: SKDLength, compare: SKDCompare, udata: rawptr) ---
	skd_vec_new_           :: proc(ctx: ^SKDContext, vec: rawptr, allocator: ^SKDAllocator, elem_size: SKDLength, capacity: SKDLength) -> SKDBool ---
	skd_vec_reserve_       :: proc(ctx: ^SKDContext, vec: rawptr, elem_size: SKDLength, capacity: SKDLength) -> SKDBool ---
	skd_vec_resize_        :: proc(ctx: ^SKDContext, vec: rawptr, elem_size: SKDLength, length: SKDLength) -> SKDBool ---
	skd_vec_delete_        :: proc(vec: rawptr, elem_size: SKDLength) ---
	skd_vec_clone_         :: proc(ctx: ^SKDContext, vec: rawptr, allocator: ^SKDAllocator, elem_size: SKDLength, source: rawptr, length: SKDLength) -> SKDBool ---
	skd_slice_new_         :: proc(ctx: ^SKDContext, data: rawptr, length: ^SKDLength, allocator: ^SKDAllocator, source: rawptr, elem_size: SKDLength, count: SKDLength) -> SKDBool ---
	skd_slice_append_      :: proc(ctx: ^SKDContext, data: rawptr, length: ^SKDLength, allocator: ^SKDAllocator, source: rawptr, elem_size: SKDLength, count: SKDLength) -> SKDBool ---
	skd_bitset_init        :: proc(ctx: ^SKDContext, bitset: ^SKDBitset, allocator: ^SKDAllocator, size: SKDLength) -> SKDBool ---
	skd_bitset_fini        :: proc(bitset: ^SKDBitset) ---
	skd_bitset_resize      :: proc(ctx: ^SKDContext, bitset: ^SKDBitset, size: SKDLength) -> SKDBool ---
	skd_bitset_mark_range  :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) ---
	skd_bitset_clear_range :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) ---
	skd_bitset_copy_range  :: proc(bitset: ^SKDBitset, to: SKDLength, from: SKDLength, count: SKDLength) ---
	skd_bitset_test_range  :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) -> SKDBool ---
	skd_bigint_set         :: proc(big: ^SKDBigint, value: SKDUint64, shift: SKDLength) ---
	skd_bigint_mul         :: proc(big: ^SKDBigint, factor: SKDUint32, carry: SKDUint32) -> ^SKDBigint ---
	skd_bigint_shift       :: proc(big: ^SKDBigint, bits: SKDLength) ---
	skd_bigint_add         :: proc(sum: ^SKDBigint, left: ^SKDBigint, right: ^SKDBigint) -> ^SKDBigint ---
	skd_bigint_sub         :: proc(big: ^SKDBigint, right: ^SKDBigint) ---
	skd_bigint_compare     :: proc(left: ^SKDBigint, right: ^SKDBigint) -> SKDSint32 ---
	skd_bigint_bits        :: proc(big: ^SKDBigint) -> SKDSint32 ---
}

SKDExcept :: struct {
	words: [32]rawptr,
}

SKDExceptHandling :: struct {
	execute: proc "c" (env: ^SKDExcept, fn: proc "c" (udata: rawptr), udata: rawptr) -> SKDBool,
	raise:   proc "c" (env: ^SKDExcept),
}

@(default_calling_convention="c")
foreign lib {
	skd_except_execute :: proc(ctx: ^SKDContext, env: ^SKDExcept, fn: proc "c" (udata: rawptr), udata: rawptr) -> SKDBool ---
	skd_except_raise   :: proc(ctx: ^SKDContext, env: ^SKDExcept) ---
	skd_except_builtin :: proc() -> ^SKDExceptHandling ---
}

SKDFile :: struct {}

SKDAllocator :: struct {
	alloc:   proc "c" (udata: rawptr, size: SKDLength, alignment: SKDLength) -> rawptr,
	realloc: proc "c" (udata: rawptr, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr,
	free:    proc "c" (udata: rawptr, data: rawptr, size: SKDLength, alignment: SKDLength),
	udata:   rawptr,
}

SKDFileMode :: enum i32 {
	READ  = 0,
	WRITE = 1,
}

SKDFilesystem :: struct {
	open:    proc "c" (udata: rawptr, path: SKDString, mode: SKDFileMode, file: ^^SKDFile) -> SKDStatus,
	close:   proc "c" (udata: rawptr, file: ^SKDFile),
	query:   proc "c" (udata: rawptr, file: ^SKDFile, length: ^SKDUint64) -> SKDBool,
	read:    proc "c" (udata: rawptr, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus,
	write:   proc "c" (udata: rawptr, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus,
	abspath: proc "c" (udata: rawptr, path: SKDString, allocator: ^SKDAllocator, result: ^SKDString) -> SKDStatus,
	udata:   rawptr,
}

SKDClock :: struct {
	now:   proc "c" (udata: rawptr) -> SKDUint64,
	udata: rawptr,
}

SKDRandom :: struct {
	fill:  proc "c" (udata: rawptr, data: rawptr, size: SKDLength) -> SKDBool,
	udata: rawptr,
}

SKDSystem :: struct {
	filesystem: ^SKDFilesystem,
	allocator:  ^SKDAllocator,      // the host allocator, beneath every other allocator
	random:     ^SKDRandom,
	clock:      ^SKDClock,
	except:     ^SKDExceptHandling, // the built-in exception handling of the target when null
}

// Called with each diagnostic as it is reported.
SKDReporter :: struct {
	display: proc "c" (udata: rawptr, diagnostic: ^SKDDiagnostic),
	udata:   rawptr,
}

@(default_calling_convention="c")
foreign lib {
	skd_alloc        :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, size: SKDLength, alignment: SKDLength, zero: SKDBool) -> rawptr ---
	skd_alloc_array  :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, size: SKDLength, count: SKDLength, alignment: SKDLength, zero: SKDBool) -> rawptr ---
	skd_realloc      :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr ---
	skd_alloc_fail   :: proc(ctx: ^SKDContext) -> rawptr ---
	skd_free         :: proc(allocator: ^SKDAllocator, data: rawptr, size: SKDLength, alignment: SKDLength) ---
	skd_file_open    :: proc(filesystem: ^SKDFilesystem, path: SKDString, mode: SKDFileMode, file: ^^SKDFile) -> SKDStatus ---
	skd_file_close   :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile) ---
	skd_file_query   :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, length: ^SKDUint64) -> SKDBool ---
	skd_file_read    :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus ---
	skd_file_write   :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus ---
	skd_file_load    :: proc(ctx: ^SKDContext, filesystem: ^SKDFilesystem, path: SKDString, allocator: ^SKDAllocator, contents: ^SKDString) -> SKDStatus ---
	skd_file_abspath :: proc(filesystem: ^SKDFilesystem, path: SKDString, allocator: ^SKDAllocator, result: ^SKDString) -> SKDStatus ---
}

SKDArenaChunk :: struct {}

SKDArena :: struct {
	allocator:  SKDAllocator,  // allocates from this arena
	backing:    ^SKDAllocator, // The backing allocator for this arena
	chunk:      ^SKDArenaChunk,
	chunk_size: SKDLength,
	last:       ^SKDUint8,
	next:       ^SKDArena,     // The next usable arena in the held or free scratch lists
	prev:       ^SKDArena,     // previous arena in the same list
}

@(default_calling_convention="c")
foreign lib {
	skd_arena_init    :: proc(arena: ^SKDArena, backing: ^SKDAllocator, chunk_size: SKDLength) ---
	skd_arena_alloc   :: proc(arena: ^SKDArena, size: SKDLength, alignment: SKDLength) -> rawptr ---
	skd_arena_realloc :: proc(arena: ^SKDArena, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr ---
	skd_arena_free    :: proc(arena: ^SKDArena, data: rawptr) ---
	skd_arena_reset   :: proc(arena: ^SKDArena) ---
	skd_arena_fini    :: proc(arena: ^SKDArena) ---
}

SKD_HASH_SEED :: 0xcbf29ce484222325

SKDHashSeed :: struct {
	k0: SKDUint64,
	k1: SKDUint64,
}

// Digest of any hash kind. SHA-256 fills all 32 bytes, MD5 and DXBC the first 16 with zeros after.
// Source files in the IR are identified by the SHA-256 of their text. Metal libraries contain the
// SHA-256 of every module, and DXIL containers the MD5 of their bitcode and a DXBC checksum.
SKDDigest :: struct {
	bytes: [32]SKDUint8,
}

SKDHashKind :: enum i32 {
	MD5    = 0,
	SHA256 = 1,
	DXBC   = 2, // Identical to MD5 except finalization uses a different padding scheme
}

// Incremental MD5 or SHA-256 state.
SKDHashState :: struct {
	kind:   SKDHashKind,
	state:  [8]SKDUint32,
	block:  [64]SKDUint8,
	length: SKDUint64, // bytes fed so far
}

@(default_calling_convention="c")
foreign lib {
	skd_hash_begin  :: proc(hash: ^SKDHashState, kind: SKDHashKind) ---
	skd_hash_update :: proc(hash: ^SKDHashState, data: rawptr, length: SKDLength) ---
	skd_hash_stream :: proc(hash: ^SKDHashState, stream: ^SKDStream, from: SKDOffset, to: SKDOffset) ---
	skd_hash_final  :: proc(hash: ^SKDHashState) -> SKDDigest ---
	skd_hash_bytes  :: proc(hash: SKDUint64, data: rawptr, length: SKDLength) -> SKDUint64 ---
}

SKDTableEqual :: proc "c" (udata: rawptr, index: SKDUint32, key: rawptr) -> SKDBool

SKD_TABLE_START :: SKD_LENGTH_MAX

SKDTableSlot :: struct {
	hash:   SKDUint64,
	value:  SKDUint32,
	spread: SKDUint32,
}

SKDTable :: struct {
	allocator: ^SKDAllocator, // The backing allocator for this table
	slots:     ^SKDTableSlot,
	capacity:  SKDLength,
	count:     SKDLength,
	seed:      SKDHashSeed,
}

@(default_calling_convention="c")
foreign lib {
	skd_table_spread  :: proc(seed: SKDHashSeed, hash: SKDUint64) -> SKDLength ---
	skd_table_init    :: proc(table: ^SKDTable, allocator: ^SKDAllocator, seed: SKDHashSeed) ---
	skd_table_insert  :: proc(ctx: ^SKDContext, table: ^SKDTable, hash: SKDUint64, index: SKDUint32) -> SKDBool ---
	skd_table_replace :: proc(table: ^SKDTable, cursor: SKDLength, index: SKDUint32) ---
	skd_table_clear   :: proc(table: ^SKDTable) ---
	skd_table_fini    :: proc(table: ^SKDTable) ---
}

skd_pointer_table_compare :: SKD_NULLPTR
skd_u64_table_compare     :: SKD_NULLPTR

SKDTypes :: struct {
	buffer: ^^SKDType,
	length: SKDLength,
}

SKDEnums :: struct {
	buffer: ^SKDEnumerator,
	length: SKDLength,
}

SKDRanges :: struct {
	buffer: ^SKDRange,
	length: SKDLength,
}

SKDArgs :: struct {
	buffer: ^SKDArg,
	length: SKDLength,
}

SKDValues :: struct {
	buffer: ^SKDUint64,
	length: SKDLength,
}

SKD_TYPE_SPANS :: 16

SKDSpace :: enum i32 {
	THREAD    = 0,
	WORKGROUP = 1,
	STORAGE   = 2,
	CONSTANT  = 3,
	IMAGE     = 4,
	COUNT     = 5,
}

SKDScalarKind :: enum i32 {
	BOOL  = 0,
	SINT  = 1,
	UINT  = 2,
	FLOAT = 3,
}

SKDTypeKind :: enum i32 {
	SCALAR    = 0,
	VECTOR    = 1,
	MATRIX    = 2,
	ARRAY     = 3,
	TABLE     = 4,
	ENUM      = 5,
	DOMAIN    = 6,
	STRUCT    = 7,
	SIGNATURE = 8,
	FUNCTION  = 9,
	TUPLE     = 10,
	REFERENCE = 11,
	IMAGE     = 12,
	SAMPLER   = 13,
	SPACE     = 14,
	PARAM     = 15,
	POISON    = 16,
	INFER     = 17,
}

SKDBound :: enum i32 {
	ANY             = 0,
	NUMERIC         = 1,
	INTEGRAL        = 2,
	SIGNED          = 3,
	UNSIGNED        = 4,
	FLOATING        = 5,
	BOOLEAN         = 6,
	NUMERIC_VECTOR  = 7,
	INTEGRAL_VECTOR = 8,
	SIGNED_VECTOR   = 9,
	UNSIGNED_VECTOR = 10,
	FLOATING_VECTOR = 11,
	BOOLEAN_VECTOR  = 12,
	NUMERIC_LIKE    = 13,
	INTEGRAL_LIKE   = 14,
	SIGNED_LIKE     = 15,
	UNSIGNED_LIKE   = 16,
	FLOATING_LIKE   = 17,
	BOOLEAN_LIKE    = 18,
	READABLE        = 19,
	WRITABLE        = 20,
	ATOMIC          = 21,
	COUNT           = 22,
}

SKDScalarType :: struct {
	kind: SKDScalarKind,
	bits: SKDUint32,
}

SKDEnumerator :: struct {
	name:  SKDString,
	value: SKDSint64,
}

SKDEnumType :: struct {
	name:  SKDString,
	enums: SKDEnums,
	order: ^SKDUint32, // positions sorted by value, stably, one per enumerator
}

SKDRange :: struct {
	low:  SKDUint64,
	high: SKDUint64,
}

SKDDomainType :: struct {
	name:      SKDString,
	ranges:    SKDRanges,
	positions: ^SKDUint64, // position of each range, then the count, saturated
}

SKDStructFlag :: enum i32 {
	BOUND   = 1, // Fields have bindings
	DATA    = 2, // Derived: a field is not a context input, nested structs by their own
	FEATURE = 4,
}

SKDLayoutRule :: enum i32 {
	NONE   = 0,
	STD140 = 1,
	STD430 = 2,
	SCALAR = 3,
	COUNT  = 4,
}

SKDStructType :: struct {
	name:     SKDString,
	names:    ^SKDString,
	inputs:   ^SKDUint8,
	offsets:  ^SKDUint64,
	contexts: SKDUint32, // Derived: context inputs in the fields, nested structs included
	operand:  SKDUint16,
	flags:    SKDUint8,
	layout:   SKDUint8,
}

SKDSignatureType :: struct {
	arity:    SKDLength,
	contexts: SKDLength,
	consts:   SKDUint64,
	constant: SKDBool,
}

SKDImageKind :: enum i32 {
	STORAGE = 0,
	SAMPLED = 1,
	TEXTURE = 2,
}

SKDImageType :: struct {
	dimensions:   SKDUint32, // 1, 2, or 3, or 6 for a cube
	kind:         SKDImageKind,
	layered:      SKDBool,
	multisampled: SKDBool,
}

SKDParamType :: struct {
	name:   SKDString,
	values: SKDRanges,
	index:  SKDUint32,
	bound:  SKDBound,
}

SKDArg :: struct {
	type:  ^SKDType,
	value: SKDValues,
}

SKDTypeFlag :: enum i32 {
	GENERIC = 1, // A parameter is in the parts or args
	HANDLES = 2, // A handle is the type or in its fields, elements, or tuple items
	TEXELS  = 4, // Every image in the parts has f32, i32, or u32 texels
	DENSE   = 8, // Enums only: each enumerator's value is its position
	PADDED  = 16,
	SAMPLED = 32,
}

SKD_TYPE_CONTENT_SCALARS :: 8
SKD_TYPE_CONTENT_KINDS   :: 12

SKDType :: struct {
	kind:  SKDTypeKind,
	depth: SKDUint16, // Longest chain through parts and args, 1 for a leaf
	flags: SKDUint8,
	heap:  SKDUint8,  // Heap of every handle: 1 resource, 2 sampler, 0 none or mixed
	parts: SKDTypes,
	args:  SKDArgs,

	as: struct #raw_union {
		scalar:      SKDScalarType,
		enumeration: SKDEnumType,
		domain:      SKDDomainType,
		structure:   SKDStructType,
		signature:   SKDSignatureType,
		function:    SKDString,
		space:       SKDSpace,
		image:       SKDImageType,
		param:       SKDParamType,
	},

	contents: SKDUint32, // Widths, then scalar kinds and type kinds of the type and its members
	leaves:   SKDUint32, // Scalar lanes and handles in a value of the type, saturated
	nodes:    SKDUint32, // Aggregates and lanes in a constant of the type, saturated
	align:    SKDUint32,
	size:     SKDUint64,
}

SKDSequentialType :: struct {
	type:  SKDType,
	elem:  ^SKDType,
	count: SKDArg,
	value: SKDUint64,
}

SKDTypeTable :: struct {
	allocator: ^SKDAllocator, // The backing allocator for this table

	types: struct {
		table: SKDTable,  // backed by allocator, keys made by the first intern
		keys:  ^^SKDType, // backed by allocator, keys made by the first intern
	}, // backed by allocator, keys made by the first intern
}

SKDTypeCloner :: struct {
	ctx:       ^SKDContext,
	table:     ^SKDTypeTable,
	different: ^SKDType,

	clones: struct {
		table:        SKDTable,  // by source, backed by a scratch arena of the context
		keys, values: ^^SKDType, // by source, backed by a scratch arena of the context
	}, // by source, backed by a scratch arena of the context

	nominals: struct {
		table:  SKDTable,   // each struct and enum once, by qualified name, backed by a scratch arena of the context
		keys:   ^SKDString, // each struct and enum once, by qualified name, backed by a scratch arena of the context
		values: ^^SKDType,  // each struct and enum once, by qualified name, backed by a scratch arena of the context
	}, // each struct and enum once, by qualified name, backed by a scratch arena of the context
}

@(default_calling_convention="c")
foreign lib {
	skd_type_fits_handle      :: proc(handle: ^SKDType, bits: ^SKDType) -> SKDBool ---
	skd_type_void             :: proc() -> SKDType ---
	skd_type_scalar           :: proc(kind: SKDScalarKind, bits: SKDUint32) -> SKDType ---
	skd_type_space            :: proc(space: SKDSpace) -> SKDType ---
	skd_type_compose          :: proc(kind: SKDTypeKind, parts: ^^SKDType, count: SKDLength) -> SKDType ---
	skd_type_sequential       :: proc(seq: ^SKDSequentialType, kind: SKDTypeKind, elem: ^SKDType, count: SKDUint64) ---
	skd_type_param            :: proc(name: SKDString, index: SKDUint32, bound: SKDBound) -> SKDType ---
	skd_type_bound_name       :: proc(bound: SKDBound) -> SKDString ---
	skd_type_bound_kinds      :: proc(bound: SKDBound) -> SKDUint32 ---
	skd_type_bound_restrict   :: proc(bound: SKDBound, kinds: SKDUint32, found: ^SKDBound) -> SKDBool ---
	skd_type_bound_find       :: proc(name: SKDString, bound: ^SKDBound) -> SKDBool ---
	skd_type_bound_allows     :: proc(bound: SKDBound, type: ^SKDType) -> SKDBool ---
	skd_type_is_space         :: proc(type: ^SKDType) -> SKDBool ---
	skd_type_readable         :: proc(space: ^SKDType) -> SKDBool ---
	skd_type_writable         :: proc(space: ^SKDType) -> SKDBool ---
	skd_type_scalar_row       :: proc(scalar: SKDScalarType) -> SKDLength ---
	skd_type_scalar_name      :: proc(scalar: SKDScalarType) -> SKDString ---
	skd_type_space_name       :: proc(space: SKDSpace) -> SKDString ---
	skd_type_space_find       :: proc(name: SKDString, space: ^SKDSpace) -> SKDBool ---
	skd_type_builtin_at       :: proc(index: SKDLength, scalar: ^SKDScalarType, cols: ^SKDUint32, rows: ^SKDUint32) -> SKDBool ---
	skd_type_derive           :: proc(type: ^SKDType) ---
	skd_type_store            :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, value: ^SKDType, type: ^^SKDType) -> SKDBool ---
	skd_type_table_init       :: proc(table: ^SKDTypeTable, allocator: ^SKDAllocator, seed: SKDHashSeed) ---
	skd_type_intern           :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, value: SKDType, type: ^^SKDType) -> SKDBool ---
	skd_type_adopt            :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, type: ^^SKDType) -> SKDBool ---
	skd_type_intern_vector    :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, scalar: SKDScalarType, lanes: SKDUint32, type: ^^SKDType) -> SKDBool ---
	skd_type_intern_matrix    :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, scalar: SKDScalarType, cols: SKDUint32, rows: SKDUint32, type: ^^SKDType) -> SKDBool ---
	skd_type_intern_reference :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, target: ^SKDType, space: SKDSpace, type: ^^SKDType) -> SKDBool ---
	skd_type_cloner_init      :: proc(cloner: ^SKDTypeCloner, ctx: ^SKDContext, table: ^SKDTypeTable) ---
	skd_type_cloner_fini      :: proc(cloner: ^SKDTypeCloner) ---
	skd_type_clone            :: proc(cloner: ^SKDTypeCloner, prefix: SKDString, source: ^SKDType, type: ^^SKDType) ---
	skd_type_deduce           :: proc(ctx: ^SKDContext, pattern: ^SKDType, type: ^SKDType, bindings: ^SKDArg) -> SKDBool ---
	skd_arg_equal             :: proc(a: SKDArg, b: SKDArg) -> SKDBool ---
	skd_arg_allows            :: proc(param: ^SKDType, arg: SKDArg) -> SKDBool ---
	skd_type_intern_signature :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, signature: ^SKDType, type: ^^SKDType) -> SKDBool ---
	skd_type_substitute       :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, type: ^SKDType, bindings: ^SKDArg, result: ^^SKDType) ---
	skd_type_component        :: proc(type: ^SKDType, scalar: ^SKDScalarType) -> SKDBool ---
	skd_type_scalar_of        :: proc(type: ^SKDType) -> SKDScalarType ---
	skd_type_length           :: proc(type: ^SKDType) -> SKDLength ---
	skd_type_elem             :: proc(type: ^SKDType) -> ^SKDType ---
	skd_type_member           :: proc(type: ^SKDType, index: SKDLength) -> ^SKDType ---
	skd_type_name_count       :: proc(nominal: ^SKDType) -> SKDLength ---
	skd_type_name             :: proc(nominal: ^SKDType, index: SKDLength) -> SKDString ---
	skd_type_params           :: proc(type: ^SKDType) -> SKDTypes ---
	skd_type_arguments        :: proc(signature: ^SKDType) -> SKDLength ---
	skd_type_takes_functions  :: proc(signature: ^SKDType) -> SKDBool ---
	skd_type_generics         :: proc(type: ^SKDType) -> SKDArgs ---
	skd_type_static_first     :: proc(signature: ^SKDType, functions: ^SKDLength) -> SKDLength ---
	skd_type_constants        :: proc(signature: ^SKDType) -> SKDLength ---
	skd_type_constant_index   :: proc(signature: ^SKDType, generic: SKDLength) -> SKDLength ---
	skd_type_product          :: proc(lhs: ^SKDType, rhs: ^SKDType, cols: ^SKDArg, rows: ^SKDArg) -> SKDBool ---
	skd_type_scalar_part      :: proc(type: ^SKDType) -> ^SKDType ---
	skd_type_kinds            :: proc(type: ^SKDType) -> SKDUint32 ---
	skd_type_domain_compare   :: proc(scalar: SKDScalarType, a: SKDUint64, b: SKDUint64) -> SKDSint32 ---
	skd_type_domain_count     :: proc(domain: ^SKDType) -> SKDUint64 ---
	skd_type_domain_find      :: proc(domain: ^SKDType, value: SKDUint64, position: ^SKDUint64) -> SKDBool ---
	skd_type_key_find         :: proc(keys: ^SKDType, value: SKDUint64, position: ^SKDUint64) -> SKDBool ---
	skd_type_key_count        :: proc(keys: ^SKDType) -> SKDUint64 ---
	skd_type_enum_find        :: proc(enumeration: ^SKDType, value: SKDSint64, position: ^SKDUint64) -> SKDBool ---
	skd_type_index            :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, type: ^SKDType) -> SKDBool ---
	skd_type_is_runtime_sized :: proc(type: ^SKDType) -> SKDBool ---
	skd_type_hash             :: proc(hash: SKDUint64, type: ^SKDType) -> SKDUint64 ---
	skd_type_print            :: proc(stream: ^SKDStream, type: ^SKDType) ---
	skd_type_print_open       :: proc(stream: ^SKDStream, type: ^SKDType, open: ^SKDTypes) ---
	skd_type_print_generics   :: proc(stream: ^SKDStream, generics: SKDArgs) ---
	skd_type_print_arg        :: proc(stream: ^SKDStream, arg: SKDArg) ---
}

SKDOperator :: enum i32 {
	NONE   = 0,
	ADD    = 1,
	SUB    = 2,
	MUL    = 3,
	DIV    = 4,
	MOD    = 5,
	POW    = 6,
	BAND   = 7,
	BOR    = 8,
	BXOR   = 9,
	BNOT   = 10,
	LSHIFT = 11,
	RSHIFT = 12,
	LAND   = 13,
	LOR    = 14,
	LNOT   = 15,
	EQ     = 16,
	NE     = 17,
	LT     = 18,
	LEQ    = 19,
	GT     = 20,
	GEQ    = 21,
	ANY    = 22,
	ALL    = 23,
	AT     = 24,
}

SKDConst :: struct {
	type:   ^SKDType,
	values: SKDLanes,
}

@(default_calling_convention="c")
foreign lib {
	skd_operator_name       :: proc(op: SKDOperator) -> SKDString ---
	skd_const_parse_integer :: proc(text: SKDString, value: ^SKDUint64) -> SKDBool ---
	skd_const_parse         :: proc(text: SKDString, type: ^SKDType) -> SKDUint64 ---
	skd_const_truncate      :: proc(text: SKDString, negate: SKDBool, magnitude: ^SKDUint64) -> SKDBool ---
	skd_const_offset        :: proc(type: ^SKDType, index: SKDLength) -> SKDLength ---
	skd_const_init          :: proc(ctx: ^SKDContext, constant: ^SKDConst, allocator: ^SKDAllocator, type: ^SKDType) -> SKDBool ---
	skd_const_copy          :: proc(out: ^SKDConst, offset: SKDLength, _in: ^SKDConst) -> SKDLength ---
	skd_const_normalize     :: proc(type: ^SKDType, value: SKDUint64) -> SKDUint64 ---
	skd_const_round         :: proc(type: ^SKDType, lane: SKDUint64) -> SKDUint64 ---
	skd_const_real          :: proc(type: ^SKDType, value: SKDFloat64) -> SKDUint64 ---
	skd_const_number        :: proc(type: ^SKDType, number: SKDSint64) -> SKDUint64 ---
	skd_const_instantiate   :: proc(generic: SKDUint64, param: ^SKDType, type: ^SKDType) -> SKDUint64 ---
	skd_const_lookup        :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, table: ^SKDConst, key: ^SKDConst, result: ^SKDConst, error: ^SKDString) -> SKDStatus ---
	skd_const_swizzle       :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, base: ^SKDConst, components: SKDString, type: ^SKDType, result: ^SKDConst) -> SKDBool ---
	skd_const_pack          :: proc(single: SKDUint64, half: SKDUint64) -> SKDUint64 ---
	skd_const_encode        :: proc(scalar: SKDScalarType, value: SKDUint64) -> SKDUint64 ---
	skd_const_decode        :: proc(scalar: SKDScalarType, bits: SKDUint64) -> SKDUint64 ---
	skd_const_store         :: proc(type: ^SKDType, at: ^SKDUint8, lanes: ^SKDUint64, i: ^SKDLength) ---
	skd_const_load          :: proc(type: ^SKDType, at: ^SKDUint8, lanes: ^SKDUint64, i: ^SKDLength) ---
}

SKDStreamRead  :: proc "c" (stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus
SKDStreamWrite :: proc "c" (stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) -> SKDStatus

// Display callback for pointers. skd_fmt has no format for them. The address of the value is passed
// along with the SKDTag.
SKDStreamDisplay :: proc "c" (stream: ^SKDStream, data: rawptr, tag: SKDUint32)

SKDStream :: struct {
	read:    SKDStreamRead,
	write:   SKDStreamWrite,
	display: SKDStreamDisplay, // skd_stream_display unless set
	status:  SKDStatus,
	offset:  SKDOffset,
}

SKDMemoryStream :: struct {
	stream: SKDStream,
	memory: SKDString,
}

SKDFileStream :: struct {
	stream:     SKDStream,
	filesystem: ^SKDFilesystem,
	file:       ^SKDFile,
}

// Growable stream over memory. The first SKD_BUFFER_CAPACITY bytes are stored inline. Streams with
// an allocator move to the heap past that.
SKDBufferStream :: struct {
	stream:    SKDStream,
	ctx:       ^SKDContext,
	allocator: ^SKDAllocator, // The backing allocator for this stream
	heap:      ^SKDUint8,
	length:    SKDLength,
	capacity:  SKDLength,
	storage:   [4096]SKDUint8,
}

@(default_calling_convention="c")
foreign lib {
	skd_stream_init          :: proc(stream: ^SKDStream, read: SKDStreamRead, write: SKDStreamWrite) ---
	skd_stream_display       :: proc(stream: ^SKDStream, data: rawptr, tag: SKDUint32) ---
	skd_stream_fail          :: proc(stream: ^SKDStream, status: SKDStatus) ---
	skd_stream_seek          :: proc(stream: ^SKDStream, offset: SKDOffset) ---
	skd_stream_read_at       :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) -> SKDUint64 ---
	skd_stream_write_at      :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) ---
	skd_stream_read          :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) -> SKDUint64 ---
	skd_stream_read_exact_at :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) ---
	skd_stream_read_exact    :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) ---
	skd_stream_read_u8       :: proc(stream: ^SKDStream) -> SKDUint8 ---
	skd_stream_read_u16      :: proc(stream: ^SKDStream) -> SKDUint16 ---
	skd_stream_read_u32      :: proc(stream: ^SKDStream) -> SKDUint32 ---
	skd_stream_read_u64      :: proc(stream: ^SKDStream) -> SKDUint64 ---
	skd_stream_write         :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) ---
	skd_stream_write_u8      :: proc(stream: ^SKDStream, value: SKDUint8) ---
	skd_stream_write_u16     :: proc(stream: ^SKDStream, value: SKDUint16) ---
	skd_stream_write_u32     :: proc(stream: ^SKDStream, value: SKDUint32) ---
	skd_stream_write_u64     :: proc(stream: ^SKDStream, value: SKDUint64) ---
	skd_stream_align         :: proc(stream: ^SKDStream, start: SKDOffset, alignment: SKDUint64) ---
	skd_stream_print         :: proc(stream: ^SKDStream, _string: SKDString) ---
	skd_stream_print_char    :: proc(stream: ^SKDStream, value: SKDUint8) ---
	skd_stream_print_u64     :: proc(stream: ^SKDStream, value: SKDUint64) ---
	skd_stream_print_s64     :: proc(stream: ^SKDStream, value: SKDSint64) ---
	skd_stream_print_base    :: proc(stream: ^SKDStream, value: SKDUint64, base: SKDUint32, digits: SKDUint32) ---
	skd_stream_print_repeat  :: proc(stream: ^SKDStream, _c: SKDUint8, count: SKDLength) ---
	skd_memory_stream_init   :: proc(memory_stream: ^SKDMemoryStream, memory: SKDString) -> ^SKDStream ---
	skd_file_stream_init     :: proc(file_stream: ^SKDFileStream, filesystem: ^SKDFilesystem, file: ^SKDFile) -> ^SKDStream ---
	skd_buffer_stream_init   :: proc(buffer_stream: ^SKDBufferStream, ctx: ^SKDContext, allocator: ^SKDAllocator) -> ^SKDStream ---
	skd_buffer_stream_result :: proc(buffer_stream: ^SKDBufferStream, result: ^SKDString) -> SKDStatus ---
	skd_buffer_stream_reset  :: proc(buffer_stream: ^SKDBufferStream) ---
	skd_buffer_stream_fini   :: proc(buffer_stream: ^SKDBufferStream) ---
}

SKDTag :: enum i32 {
	S8      = 0,
	S16     = 1,
	S32     = 2,
	S64     = 3,
	U8      = 4,
	U16     = 5,
	U32     = 6,
	U64     = 7,
	F32     = 8,
	F64     = 9,
	BOOL    = 10,
	STRING  = 11,

	// Pointer tags, left to SKDStream::display.
	POINTER = 12,

	// Pointer tags, left to SKDStream::display.
	TYPE    = 13,

	// Pointer tags, left to SKDStream::display.
	ARG     = 14,
}

SKDAny :: struct {
	data: rawptr,
	tag:  SKDTag,
}

@(default_calling_convention="c")
foreign lib {
	skd_fmt_ :: proc(stream: ^SKDStream, format: SKDString, args: ^SKDAny, count: SKDLength) -> SKDBool ---
}

SKDSpan :: struct {
	name:  SKDString,
	begin: SKDUint64,
	end:   SKDUint64,
}

SKDContext :: struct {
	version:  SKDVersion,
	system:   ^SKDSystem,
	reporter: ^SKDReporter,
	except:   ^SKDExceptHandling,
	env:      ^SKDExcept,
	spans:    ^SKDSpan,        // backed by the system's allocator
	acquired: ^SKDArena,       // acquired scratch arenas, backed by the system's allocator
	free:     ^SKDArena,       // released scratch arenas with the first chunk still allocated, backed by the system's allocator
	message:  SKDBufferStream, // backed by the system's allocator
	raised:   SKDStatus,       // by the running execute
	oom:      SKDBool,         // set by skd_raise, never cleared
	seed:     SKDHashSeed,
	seeds:    SKDUint64,
}

@(default_calling_convention="c")
foreign lib {
	skd_context_init    :: proc(ctx: ^SKDContext, system: ^SKDSystem, reporter: ^SKDReporter) -> SKDBool ---
	skd_report_         :: proc(ctx: ^SKDContext, diag: SKDDiagnostic, format: SKDString, args: ^SKDAny, count: SKDLength) ---
	skd_context_execute :: proc(ctx: ^SKDContext, fn: proc "c" (udata: rawptr), udata: rawptr) -> SKDStatus ---
	skd_raise           :: proc(ctx: ^SKDContext, status: SKDStatus) -> SKDBool ---
	skd_profile_begin   :: proc(ctx: ^SKDContext, name: SKDString) ---
	skd_profile_end     :: proc(ctx: ^SKDContext, status: SKDStatus) -> SKDStatus ---
	skd_profile_write   :: proc(ctx: ^SKDContext, stream: ^SKDStream) ---

	// False when a scratch arena was never released.
	skd_context_fini           :: proc(ctx: ^SKDContext) -> SKDBool ---
	skd_acquire_scratch        :: proc(ctx: ^SKDContext) -> ^SKDArena ---
	skd_acquire_seed           :: proc(ctx: ^SKDContext) -> SKDHashSeed ---
	skd_release_scratch        :: proc(ctx: ^SKDContext, scratch: ^SKDArena) ---
	skd_acquire_scratch_vec_   :: proc(ctx: ^SKDContext, elem_size: SKDLength, capacity: SKDLength) -> rawptr ---
	skd_release_scratch_vec_   :: proc(ctx: ^SKDContext, vec: rawptr) ---
	skd_acquire_scratch_table  :: proc(ctx: ^SKDContext) -> SKDTable ---
	skd_release_scratch_table  :: proc(ctx: ^SKDContext, table: ^SKDTable) ---
	skd_acquire_scratch_map_   :: proc(ctx: ^SKDContext, table: ^SKDTable, keys: rawptr, key_size: SKDLength, values: rawptr, value_size: SKDLength, capacity: SKDLength) ---
	skd_acquire_scratch_bitset :: proc(ctx: ^SKDContext, size: SKDLength) -> SKDBitset ---
	skd_release_scratch_bitset :: proc(ctx: ^SKDContext, bitset: ^SKDBitset) ---
	skd_acquire_scratch_stream :: proc(ctx: ^SKDContext, stream: ^SKDBufferStream) -> ^SKDStream ---
	skd_release_scratch_stream :: proc(ctx: ^SKDContext, stream: ^SKDBufferStream) ---
}

SKDIREdit  :: struct {}
SKDIRFrame :: struct {}
SKDIRImms  :: SKDLanes

SKDIRInsts :: struct {
	buffer: ^SKDIRSlot,
	length: SKDLength,
}

SKDIRBlocks :: struct {
	buffer: ^^SKDIRBlock,
	length: SKDLength,
}

SKDIRValueInfos :: struct {
	buffer: ^SKDIRValueInfo,
	length: SKDLength,
}

SKDIRBindings :: struct {
	buffer: ^SKDIRBinding,
	length: SKDLength,
}

SKDIRFunctions :: struct {
	buffer: ^^SKDIRFunction,
	length: SKDLength,
}

SKDIRNames :: struct {
	buffer: ^SKDString,
	length: SKDLength,
}

SKDIRFiles :: struct {
	buffer: ^SKDIRFile,
	length: SKDLength,
}

SKDIRAliases :: struct {
	buffer: ^SKDIRAlias,
	length: SKDLength,
}

SKDIRCallees :: struct {
	buffer: ^SKDIRCallee,
	length: SKDLength,
}

SKDIRGlobals :: struct {
	buffer: ^^SKDIRGlobal,
	length: SKDLength,
}

SKDIRModules :: struct {
	buffer: ^^SKDIRModule,
	length: SKDLength,
}

SKDIRVisit  :: proc "c" (udata: rawptr, inst: ^SKDIRInst) -> SKDBool
SKDIRLocate :: proc "c" (udata: rawptr, at: SKDLocation) -> SKDDiagnostic

SKDIROpcode :: enum i32 {
	NOP                = 0,
	UNDEF              = 1,
	IADD               = 2,
	FADD               = 3,
	ISUB               = 4,
	FSUB               = 5,
	IMUL               = 6,
	FMUL               = 7,
	IDIV               = 8,
	UDIV               = 9,
	FDIV               = 10,
	IREM               = 11,
	UREM               = 12,
	FREM               = 13,
	IADDC              = 14,
	ISUBB              = 15,
	IMULE              = 16,
	UMULE              = 17,
	IADDSAT            = 18,
	UADDSAT            = 19,
	ISUBSAT            = 20,
	USUBSAT            = 21,
	IMADSAT            = 22,
	UMADSAT            = 23,
	IABSDIFF           = 24,
	UABSDIFF           = 25,
	IHADD              = 26,
	UHADD              = 27,
	IRHADD             = 28,
	URHADD             = 29,
	IMULHI             = 30,
	UMULHI             = 31,
	IMADHI             = 32,
	UMADHI             = 33,
	IMUL24             = 34,
	UMUL24             = 35,
	IMAD24             = 36,
	UMAD24             = 37,
	IMAD               = 38,
	INEG               = 39,
	FNEG               = 40,
	IMIN               = 41,
	UMIN               = 42,
	FMIN               = 43,
	IMAX               = 44,
	UMAX               = 45,
	FMAX               = 46,
	IMIN3              = 47,
	UMIN3              = 48,
	FMIN3              = 49,
	IMAX3              = 50,
	UMAX3              = 51,
	FMAX3              = 52,
	IMED3              = 53,
	UMED3              = 54,
	FMED3              = 55,
	FABS               = 56,
	FSIGN              = 57,
	FFLOOR             = 58,
	FTRUNC             = 59,
	IABS               = 60,
	FCANONICALIZE      = 61,
	FMA                = 62,
	FROUND             = 63,
	FCEIL              = 64,
	FFRACT             = 65,
	ISIGN              = 66,
	FRADIANS           = 67,
	FDEGREES           = 68,
	FSIN               = 69,
	FCOS               = 70,
	FTAN               = 71,
	FASIN              = 72,
	FACOS              = 73,
	FATAN              = 74,
	FSINH              = 75,
	FCOSH              = 76,
	FTANH              = 77,
	FASINH             = 78,
	FACOSH             = 79,
	FATANH             = 80,
	FATAN2             = 81,
	FSINPI             = 82,
	FCOSPI             = 83,
	FTANPI             = 84,
	FSINCOS            = 85,
	FPOW               = 86,
	FEXP               = 87,
	FLOG               = 88,
	FEXP2              = 89,
	FLOG2              = 90,
	FEXP10             = 91,
	FLOG10             = 92,
	FSQRT              = 93,
	FRSQRT             = 94,
	FCLAMP             = 95,
	UCLAMP             = 96,
	ICLAMP             = 97,
	FSATURATE          = 98,
	FMIX               = 99,
	FSTEP              = 100,
	FSMOOTHSTEP        = 101,
	FMODF              = 102,
	FFREXP             = 103,
	FLDEXP             = 104,
	FNEXTAFTER         = 105,
	FLENGTH            = 106,
	FDIST              = 107,
	FNORMALIZE         = 108,
	FFACEFORWARD       = 109,
	FREFLECT           = 110,
	FREFRACT           = 111,
	MFDET              = 112,
	MFINV              = 113,
	ILSB               = 114,
	IMSB               = 115,
	UMSB               = 116,
	BCOUNT             = 117,
	BREV               = 118,
	ICLZ               = 119,
	ICTZ               = 120,
	PACKSNORM4X8       = 121,
	PACKUNORM4X8       = 122,
	PACKSNORM2X16      = 123,
	PACKUNORM2X16      = 124,
	PACKHALF2X16       = 125,
	UNPACKSNORM4X8     = 126,
	UNPACKUNORM4X8     = 127,
	UNPACKSNORM2X16    = 128,
	UNPACKUNORM2X16    = 129,
	UNPACKHALF2X16     = 130,
	PACKUNORM10A2      = 131,
	PACKSNORM10A2      = 132,
	PACKUNORM565       = 133,
	PACKSRGB4X8        = 134,
	UNPACKUNORM10A2    = 135,
	UNPACKSNORM10A2    = 136,
	UNPACKUNORM565     = 137,
	UNPACKSRGB4X8      = 138,
	PACK8              = 139,
	PACKCLAMPU8        = 140,
	PACKCLAMPS8        = 141,
	UNPACKU8           = 142,
	UNPACKS8           = 143,
	PACKHALF           = 144,
	UNPACKHALF         = 145,
	IPOWI_VIRT         = 146,
	FPOWI_VIRT         = 147,
	IDOT               = 148,
	FDOT               = 149,
	DOT4ADDI8          = 150,
	DOT4ADDU8          = 151,
	FDOT2ADD           = 152,
	MSAD               = 153,
	FCROSS             = 154,
	MFMUL              = 155,
	MTRANSPOSE         = 156,
	DPDX               = 157,
	DPDY               = 158,
	DPDXFINE           = 159,
	DPDYFINE           = 160,
	DPDXCOARSE         = 161,
	DPDYCOARSE         = 162,
	FWIDTHFINE         = 163,
	FWIDTHCOARSE       = 164,
	FWIDTH             = 165,
	ISNAN              = 166,
	ISINF              = 167,
	ISFINITE           = 168,
	ISNORMAL           = 169,
	BAND               = 170,
	BOR                = 171,
	BXOR               = 172,
	BNOT               = 173,
	ISHL               = 174,
	ISHR               = 175,
	USHR               = 176,
	IROTATE            = 177,
	BFI                = 178,
	IBFE               = 179,
	UBFE               = 180,
	IEQ                = 181,
	FEQ                = 182,
	BEQ                = 183,
	INE                = 184,
	FNE                = 185,
	BNE                = 186,
	ILT                = 187,
	ULT                = 188,
	FLT                = 189,
	ILEQ               = 190,
	ULEQ               = 191,
	FLEQ               = 192,
	IGT                = 193,
	UGT                = 194,
	FGT                = 195,
	IGEQ               = 196,
	UGEQ               = 197,
	FGEQ               = 198,
	LAND               = 199,
	LOR                = 200,
	LNOT               = 201,
	ANY                = 202,
	ALL                = 203,
	SELECT             = 204,
	CONVERT            = 205,
	BITCAST            = 206,
	CONSTRUCT          = 207,
	EXTRACT            = 208,
	INSERT             = 209,
	SHUFFLE            = 210,
	ALLOCA             = 211,
	GLOBAL             = 212,
	INPUT              = 213,
	ACCESS             = 214,
	LOAD               = 215,
	STORE              = 216,
	IMGLOAD            = 217,
	IMGSTORE           = 218,
	LAYER              = 219,
	SAMPLED            = 220,
	MEMBER_VIRT        = 221,
	RANK_VIRT          = 222,
	SAMPLE             = 223,
	SAMPLELOD          = 224,
	GATHER             = 225,
	QUERYLOD           = 226,
	FILOGB             = 227,
	SPARSESAMPLE       = 228,
	SPARSESAMPLELOD    = 229,
	SPARSEGATHER       = 230,
	SAMPLECMP          = 231,
	SAMPLECMPLOD       = 232,
	GATHERCMP          = 233,
	SPARSESAMPLECMP    = 234,
	SPARSESAMPLECMPLOD = 235,
	SPARSEGATHERCMP    = 236,
	QUERYSIZE          = 237,
	QUERYLEVELS        = 238,
	QUERYSAMPLES       = 239,
	DEMOTE             = 240,
	BARRIER            = 241,
	FENCE              = 242,
	TEXEL              = 243,
	ATOMICLOAD         = 244,
	ATOMICSTORE        = 245,
	ATOMICXCHG         = 246,
	ATOMICCMPXCHG      = 247,
	ATOMICIADD         = 248,
	ATOMICISUB         = 249,
	ATOMICIMIN         = 250,
	ATOMICUMIN         = 251,
	ATOMICIMAX         = 252,
	ATOMICUMAX         = 253,
	ATOMICBAND         = 254,
	ATOMICBOR          = 255,
	ATOMICBXOR         = 256,
	ATOMICFADD         = 257,
	ATOMICFMIN         = 258,
	ATOMICFMAX         = 259,
	SIMDELECT          = 260,
	SIMDALL            = 261,
	SIMDANY            = 262,
	SIMDIALLEQUAL      = 263,
	SIMDFALLEQUAL      = 264,
	SIMDBALLEQUAL      = 265,
	SIMDBALLOT         = 266,
	SIMDINVERSEBALLOT  = 267,
	SIMDBALLOTBIT      = 268,
	SIMDBALLOTCOUNT    = 269,
	SIMDBALLOTLSB      = 270,
	SIMDBALLOTMSB      = 271,
	SIMDBROADCAST      = 272,
	SIMDBROADCASTFIRST = 273,
	SIMDSHUFFLE        = 274,
	SIMDSHUFFLEXOR     = 275,
	SIMDSHUFFLEUP      = 276,
	SIMDSHUFFLEDOWN    = 277,
	SIMDROTATE         = 278,
	SIMDIADD           = 279,
	SIMDFADD           = 280,
	SIMDIMUL           = 281,
	SIMDFMUL           = 282,
	SIMDIMIN           = 283,
	SIMDUMIN           = 284,
	SIMDFMIN           = 285,
	SIMDIMAX           = 286,
	SIMDUMAX           = 287,
	SIMDFMAX           = 288,
	SIMDBAND           = 289,
	SIMDBOR            = 290,
	SIMDBXOR           = 291,
	SIMDLAND           = 292,
	SIMDLOR            = 293,
	SIMDBNE            = 294,
	QUADBROADCAST      = 295,
	QUADSWAP           = 296,
	NURI               = 297,
	ISHELPERLANE       = 298,
	SLOT               = 299,
	CALL               = 300,
	PHI                = 301,
	CALL_CONST         = 302,
	PICK_CONST         = 303,
	IF                 = 304,
	IF_CONST           = 305,
	LOOP_CONST         = 306,
	IV_CONST           = 307,
	LATCH_CONST        = 308,
	LOOP               = 309,
	YIELD              = 310,
	BR                 = 311,
	BREAK              = 312,
	CONTINUE           = 313,
	RETURN             = 314,
	KILL               = 315,
	OPCODE_COUNT       = 316,
}

SKDIRIntrinsic :: enum i32 {
	NONE     = 0,
	SIZE_OF  = 1,
	ALIGN_OF = 2,
	COUNT_OF = 3,
	COUNT    = 4,
}

SKDIREffect :: enum i32 {
	PURE       = 0,
	CONVERGENT = 1,
	IMPURE     = 2,
	DERIVATIVE = 4,
}

SKDIRPhase :: enum i32 {
	REAL  = 0,
	CONST = 1,
	VIRT  = 2,
}

SKDIRDemand :: enum i32 {
	ALL     = 0,  // every bit of every operand
	PASS    = 1,  // the bits read from the result
	SELECT  = 2,  // the condition whole, the bits read from the result of either arm
	INDEX   = 3,  // the index whole, the bits read from the result of the rest
	BAND    = 4,
	BOR     = 5,
	BXOR    = 6,
	LOW     = 7,  // every bit up to the highest read from the result
	IMUL    = 8,
	ISHL    = 9,
	USHR    = 10,
	ISHR    = 11,
	IROTATE = 12,
	BREV    = 13,
	BFI     = 14,
	IBFE    = 15,
	UBFE    = 16,
	ILT     = 17, // ilt and igeq against a literal bound
	ILEQ    = 18, // ileq and igt against a literal bound less 1
	ULT     = 19, // ult and ugeq against a literal bound
	ULEQ    = 20, // uleq and ugt against a literal bound less 1
	BITCAST = 21,
	CONVERT = 22,
	CANON   = 23, // the bits read from the result when all are exponent bits, or every bit
}

SKD_IR_VERIFY_FLOAT   :: 8
SKD_IR_VERIFY_INT     :: 6
SKD_IR_VERIFY_NUMBER  :: 14
SKD_IR_VERIFY_SINT    :: 2
SKD_IR_VERIFY_BOOL    :: 1
SKD_IR_VERIFY_UINT    :: 4
SKD_IR_VERIFY_BITWISE :: 7
SKD_IR_VERIFY_ANY     :: 15

SKDIRTypes :: enum i32 {
	SAME    = 1,
	SPLAT   = 2,
	MATRIX  = 4,
	W32     = 8,
	COMPARE = 16,
}

SKDIROpcodeRow :: struct {
	name:     SKDString,
	commutes: SKDBool,
	effect:   SKDUint8,
	op:       SKDOperator,
	pick:     SKDUint8,
	results:  SKDUint8,
	least:    SKDUint8,
	most:     SKDUint8,
	types:    SKDUint8,
	kinds:    SKDUint8,
	at:       SKDUint8,
	phase:    SKDUint8,
	demand:   SKDUint8,
	dense:    SKDUint16,
	plain:    SKDUint16,
	scope:    SKDUint8,
	stages:   SKDUint8,
}

SKDIRFastBit :: enum i32 {
	BIT_ALLOWREASSOC   = 0,
	BIT_ALLOWCONTRACT  = 1,
	BIT_ALLOWTRANSFORM = 2,
	BIT_NONANS         = 3,
	BIT_NOINFS         = 4,
	BIT_NOSIGNEDZERO   = 5,
	COUNT              = 6,
}

SKDIRFast :: enum i32 {
	ALLOWREASSOC   = 1,
	ALLOWCONTRACT  = 2,
	ALLOWTRANSFORM = 4,
	NONANS         = 8,
	NOINFS         = 16,
	NOSIGNEDZERO   = 32,
	NONE           = 0,
}

SKDIRSample :: enum i32 {
	COMPARED = 1,
	FETCHED  = 2,
}

SKDIRStage :: enum i32 {
	NONE     = 0,
	VERTEX   = 1,
	FRAGMENT = 2,
	COMPUTE  = 3,
	COUNT    = 4,
}

SKDIRContext :: enum i32 {
	VERTEXID             = 0,
	INSTANCEID           = 1,
	BASEVERTEX           = 2,
	BASEINSTANCE         = 3,
	DRAWVERTEXID         = 4,
	DRAWINSTANCEID       = 5,
	FRAGCOORD            = 6,
	FRONTFACING          = 7,
	POINTCOORD           = 8,
	PRIMITIVEID          = 9,
	VIEWPORTID           = 10,
	SAMPLEID             = 11,
	SAMPLEMASK           = 12,
	DISPATCHTHREADID     = 13,
	WORKGROUPTHREADID    = 14,
	WORKGROUPTHREADINDEX = 15,
	WORKGROUPID          = 16,
	WORKGROUPCOUNT       = 17,
	WORKGROUPSIZE        = 18,
	LANEID               = 19,
	SIMDGROUPSIZE        = 20,
	SIMDGROUPID          = 21,
	SIMDGROUPCOUNT       = 22,
	SIMDGROUPEQMASK      = 23,
	SIMDGROUPGEMASK      = 24,
	SIMDGROUPGTMASK      = 25,
	SIMDGROUPLEMASK      = 26,
	SIMDGROUPLTMASK      = 27,
	COUNT                = 28,
}

SKDIRBuiltin :: enum i32 {
	POSITION     = 0,
	POINTSIZE    = 1,
	CLIPDISTANCE = 2,
	CULLDISTANCE = 3,
	VIEWPORTID   = 4,
	LAYER        = 5,
	DEPTH        = 6,
	SAMPLEMASK   = 7,
	COUNT        = 8,
}

SKD_IR_DISTANCE_LIMIT :: 8

SKDIRBind :: enum i32 {
	NONE      = 0,
	ATTRIBUTE = 1,
	LOCATION  = 2,
	COLOR     = 3,
	STORAGE   = 4,
	CONSTANT  = 5,
	IMAGE     = 6,
	TEXTURE   = 7,
	SAMPLER   = 8,
	BUILTIN   = 9,
	HEAP      = 10,
	CONTEXT   = 11,
	COUNT     = 12,
}

SKDIRSet :: enum i32 {
	BUFFERS  = 0,
	TEXTURES = 1,
	SAMPLERS = 2,
	NONE     = 3,
}

SKDIRHandle :: enum i32 {
	NONE     = 0,
	BOUND    = 1,
	IMPLICIT = 2,
	EXPLICIT = 3,
	MIXED    = 4,
}

SKDIRInterpolate :: enum i32 {
	SMOOTH         = 0,
	FLAT           = 1,
	NO_PERSPECTIVE = 2,
	CENTROID       = 3,
	COUNT          = 4,
}

SKDIRScope :: enum i32 {
	DISPATCH  = 0,
	WORKGROUP = 1,
	SIMDGROUP = 2,
	THREAD    = 3,
}

SKDIRSemantics :: enum i32 {
	ACQUIRE         = 2,
	RELEASE         = 4,
	ACQUIRE_RELEASE = 8,
	STORAGE         = 64,
	WORKGROUP       = 256,
	IMAGE           = 2048,
	ACQUIRES        = 10,
	RELEASES        = 12,
	ORDERS          = 14,
	MEMORY          = 2368,
}

SKDIRScan :: enum i32 {
	REDUCE    = 0,
	INCLUSIVE = 1,
	EXCLUSIVE = 2,
}

SKDIRDirection :: enum i32 {
	HORIZONTAL = 0,
	VERTICAL   = 1,
	DIAGONAL   = 2,
}

SKD_IR_CLUSTER_LIMIT :: 128

SKDIRMode :: enum i32 {
	EARLY_DEPTH   = 1,
	DEPTH_GREATER = 2,
	DEPTH_LESS    = 4,
}

SKDIRDepth :: enum i32 {
	ANY     = 0,
	GREATER = 1,
	LESS    = 2,
	COUNT   = 3,
}

SKDIRInline :: enum i32 {
	AUTO   = 0,
	NEVER  = 1,
	ALWAYS = 2,
}

SKDIRLinkage :: enum i32 {
	INTERNAL = 0,
	EXPORT   = 1,
	IMPORT   = 2,
}

SKDIRStorage :: enum i32 {
	CONSTANT  = 0,
	WORKGROUP = 1,
	BOUND     = 2,
}

SKDIRValue :: SKDUint32

SKDIRValues :: struct {
	buffer: ^SKDIRValue,
	length: SKDLength,
}

SKDIRTypeOf :: proc "c" (udata: rawptr, value: SKDIRValue) -> ^SKDType

SKD_IR_FILE_NONE     :: 0xffffffff
SKD_IR_TEMPLATE_NONE :: 0xffffffff

// Maximum number of operands or results of one instruction.
SKD_IR_LIMIT  :: 255
SKD_IR_PARAMS :: (SKD_IR_LIMIT-2)

// Maximum number of samples of a multisampled image.
SKD_IR_SAMPLE_LIMIT :: 64

SKDIRImageOperand :: enum i32 {
	BIAS    = 1,
	LEVEL   = 2,
	GRAD    = 4,
	OFFSET  = 8,
	OFFSETS = 32,
	CLAMP   = 128,
}

SKD_IR_OPCODE_MASK   :: 0x7fff
SKD_IR_LITERAL_SHIFT :: 15
SKD_IR_MORE          :: (1<<19)
SKD_IR_MARKS         :: 0xf8000
SKD_IR_FLAGS_SHIFT   :: 20
SKD_IR_FLAGS_MASK    :: 0x7
SKD_IR_WIDE          :: (1<<23)
SKD_IR_COUNT_SHIFT   :: 24
SKD_IR_VALUE_NONE    :: 0
SKD_IR_VALUE_LIMIT   :: 0x80000000

// The first word of an instruction.
SKDIRInst :: struct {
	word: SKDUint32,
}

SKDIRSlot :: struct {
	inst:     ^SKDIRInst,
	location: SKDLocation,
}

SKDIRBlock :: struct {
	insts:     SKDIRInsts,
	continues: SKDUint32, // count of continue edges, stored on the body of a loop
	breaks:    SKDUint32, // same as continues, for break edges
	fast:      SKDUint8,
}

SKDIRValueInfo :: struct {
	type: ^SKDType,
	def:  ^SKDIRInst,
}

SKDIRLiteral :: struct {
	type: ^SKDType,
	imm:  SKDUint64,
}

SKDIROperand :: struct {
	word:    SKDUint32,
	high:    SKDUint32,
	literal: SKDBool,
	wide:    SKDBool,
}

SKDIRBinding :: struct {
	number:      SKDUint32,
	kind:        SKDUint8,
	interpolate: SKDUint8,
	index:       SKDUint8,
}

SKDIRBindCounts :: struct {
	constants: SKDUint64,
	textures:  SKDUint64,
	samplers:  SKDUint64,
}

SKDIRCallee :: struct {
	template_id: SKDUint64,
	type:        ^SKDType,
}

SKDIRSymbolKind :: enum i32 {
	FUNCTION = 0,
	TEMPLATE = 1,
	GLOBAL   = 2,
	ALIAS    = 3,
	COUNT    = 4,
}

SKDIRRemap :: proc "c" (udata: rawptr, kind: SKDIRSymbolKind, id: SKDUint32) -> SKDUint32

SKDIRSymbol :: struct {
	name:     SKDString,
	type:     ^SKDType,
	linkage:  SKDIRLinkage,
	overload: SKDUint32,
	file:     SKDUint32,
}

SKDIRSymbolTable :: struct {
	by_name: SKDTable,
	buffers: [4]rawptr,
	lengths: [4]SKDLength,
}

SKDIRFunction :: struct {
	symbol:      SKDIRSymbol,
	values:      SKDIRValueInfos,
	args:        SKDIRValues, // values of the parameters
	blocks:      SKDIRBlocks, // the body first, or none for a declaration
	inputs:      SKDIRBindings,
	outputs:     SKDIRBindings,
	callees:     SKDIRCallees,
	instance:    ^SKDType,
	template_id: SKDUint32,
	workgroup:   [3]SKDUint32,
	opcode:      SKDUint16,   // instruction a body-less function is lowered to, or NOP for none
	intrinsic:   SKDUint8,
	stage:       SKDUint8,
	scope:       SKDUint8,    // least uniform region a call to it is allowed in
	stages:      SKDUint8,    // bit per entry stage it can be called from
	modes:       SKDUint8,
	inlining:    SKDUint8,
	method:      SKDUint8,
}

SKDIRGlobal :: struct {
	symbol:  SKDIRSymbol,
	storage: SKDIRStorage,
	binding: SKDIRBinding, // of a bound global
	data:    SKDIRImms,
}

SKDIRAlias :: struct {
	symbol: SKDIRSymbol,
}

SKDIRFile :: struct {
	name: SKDString,
	path: SKDString,
	hash: SKDDigest,
}

SKDIRModule :: struct {
	arena:     SKDArena,     // backed by skd_ir_module_init's context's system allocator
	name:      SKDString,    // empty for a program
	imports:   SKDIRNames,   // modules imported from
	aliases:   SKDIRAliases, // exported types, by exported name
	files:     SKDIRFiles,
	functions: SKDIRFunctions,
	templates: SKDIRFunctions,
	globals:   SKDIRGlobals,
	named:     SKDTypes,     // types instructions name, by number
	naming:    SKDTable,     // named, by type
	capacity:  SKDLength,    // the capacity of named
	types:     SKDTypeTable,
	symbols:   SKDIRSymbolTable,
}

SKD_IR_NONE_SIZE :: (2+SKD_IR_LIMIT)                // header, result, and every operand

SKDIRInsertion :: struct {
	callees:  ^SKDIRCallee,    // backed by scratch in an open function
	loops:    SKDTable,        // loop bodies by block ID, backed by scratch in an open function
	frames:   ^SKDIRFrame,     // open blocks, backed by scratch in an open function
	insts:    ^SKDIRSlot,      // of the open blocks, backed by scratch in an open function
	allocas:  ^SKDIRSlot,      // of the function, backed by scratch in an open function
	blocks:   ^^SKDIRBlock,    // backed by scratch in an open function
	values:   ^SKDIRValueInfo, // backed by scratch in an open function
	function: ^SKDIRFunction,
	location: SKDLocation,
}

SKDIRBuilder :: struct {
	module:        ^SKDIRModule,
	allocator:     ^SKDAllocator,   // The backing allocator for this builder, from the module arena
	ctx:           ^SKDContext,     // The context for this builder
	functions:     ^^SKDIRFunction, // the module's, backed by the module arena
	templates:     ^^SKDIRFunction, // the module's, backed by the module arena
	globals:       ^^SKDIRGlobal,   // the module's, backed by the module arena
	aliases:       ^SKDIRAlias,
	insertion:     SKDIRInsertion,
	status:        SKDStatus,       // builds are no-ops once it is not OK
	none_type:     SKDType,         // type for no value
	none_block:    SKDIRBlock,
	none_function: SKDIRFunction,
	none_global:   SKDIRGlobal,
	none:          [257]SKDUint32,  // instruction returned by builds after a failure
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_pick                      :: proc(op: SKDUint32, kind: SKDScalarKind, operands: SKDUint32) -> SKDIROpcode ---
	skd_ir_is_fixed                  :: proc(opcode: SKDUint32, index: SKDLength) -> SKDBool ---
	skd_ir_is_typed                  :: proc(opcode: SKDUint32) -> SKDBool ---
	skd_ir_is_masked                 :: proc(opcode: SKDUint32) -> SKDBool ---
	skd_ir_is_atomic                 :: proc(opcode: SKDUint32) -> SKDBool ---
	skd_ir_is_scan                   :: proc(opcode: SKDUint32) -> SKDBool ---
	skd_ir_find_invalid_operand      :: proc(opcode: SKDUint32, operands: SKDIRValues) -> SKDLength ---
	skd_ir_identity                  :: proc(opcode: SKDUint32, scalar: SKDScalarType) -> SKDUint64 ---
	skd_ir_image_mask                :: proc(opcode: SKDUint32) -> SKDLength ---
	skd_ir_image_operand             :: proc(inst: ^SKDIRInst, bit: SKDIRImageOperand) -> SKDLength ---
	skd_ir_image_count               :: proc(inst: ^SKDIRInst) -> SKDLength ---
	skd_ir_inst_size                 :: proc(inst: ^SKDIRInst) -> SKDLength ---
	skd_ir_is_constant               :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> SKDBool ---
	skd_ir_operand_def               :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> ^SKDIRInst ---
	skd_ir_is_constant_construct     :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst) -> SKDBool ---
	skd_ir_is_constant_operand       :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> SKDBool ---
	skd_ir_result_count              :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst) -> SKDUint32 ---
	skd_ir_stage_name                :: proc(stage: SKDIRStage) -> SKDString ---
	skd_ir_scope_name                :: proc(scope: SKDIRScope) -> SKDString ---
	skd_ir_intrinsic_name            :: proc(intrinsic: SKDIRIntrinsic) -> SKDString ---
	skd_ir_intrinsic_value           :: proc(intrinsic: SKDIRIntrinsic, type: ^SKDType) -> SKDUint64 ---
	skd_ir_stage_find                :: proc(name: SKDString, stage: ^SKDIRStage) -> SKDBool ---
	skd_ir_context_name              :: proc(_context: SKDIRContext) -> SKDString ---
	skd_ir_context_type              :: proc(_context: SKDIRContext) -> SKDString ---
	skd_ir_context_stages            :: proc(_context: SKDIRContext) -> SKDUint8 ---
	skd_ir_context_typed             :: proc(_context: SKDIRContext, type: ^SKDType) -> SKDBool ---
	skd_ir_builtin_name              :: proc(builtin: SKDIRBuiltin) -> SKDString ---
	skd_ir_bind_name                 :: proc(kind: SKDIRBind) -> SKDString ---
	skd_ir_builtin_type              :: proc(builtin: SKDIRBuiltin) -> SKDString ---
	skd_ir_builtin_length            :: proc(builtin: SKDIRBuiltin) -> SKDUint32 ---
	skd_ir_builtin_typed             :: proc(builtin: SKDIRBuiltin, type: ^SKDType) -> SKDBool ---
	skd_ir_bind_is_buffer            :: proc(kind: SKDIRBind) -> SKDBool ---
	skd_ir_bind_takes                :: proc(kind: SKDIRBind, type: ^SKDType) -> SKDBool ---
	skd_ir_bind_set                  :: proc(kind: SKDIRBind) -> SKDIRSet ---
	skd_ir_bind_space                :: proc(kind: SKDIRBind) -> SKDSpace ---
	skd_ir_bind_layout               :: proc(kind: SKDIRBind) -> SKDLayoutRule ---
	skd_ir_bind_counts               :: proc(module: ^SKDIRModule) -> SKDIRBindCounts ---
	skd_ir_reach                     :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, marks: ^SKDUint8, stack: ^SKDUint32) ---
	skd_ir_handles                   :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, kinds: ^SKDUint8) ---
	skd_ir_handle_root               :: proc(fn: ^SKDIRFunction, pointer: SKDIRValue) -> SKDIRValue ---
	skd_ir_image_source              :: proc(fn: ^SKDIRFunction, image: SKDIRValue) -> ^SKDIRInst ---
	skd_ir_mark_sample               :: proc(fn: ^SKDIRFunction, inst: ^SKDIRInst, marks: ^SKDUint8) ---
	skd_ir_bind_allowed              :: proc(kind: SKDIRBind, builtin: SKDIRBuiltin, stage: SKDIRStage, output: SKDBool) -> SKDBool ---
	skd_ir_bind_occupy               :: proc(ctx: ^SKDContext, slots: ^SKDTable, kind: SKDIRBind, number: SKDUint32, type: ^SKDType, index: SKDUint32, other: ^SKDUint32) -> SKDBool ---
	skd_ir_builtin_find              :: proc(name: SKDString, builtin: ^SKDIRBuiltin) -> SKDBool ---
	skd_ir_bind_find                 :: proc(name: SKDString, kind: ^SKDIRBind, builtin: ^SKDIRBuiltin) -> SKDBool ---
	skd_ir_encode                    :: proc(inst: ^SKDIRInst, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32) ---
	skd_ir_inst_new                  :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32, inst: ^^SKDIRInst) -> SKDBool ---
	skd_ir_rebuild                   :: proc(module: ^SKDIRModule, ctx: ^SKDContext, function: ^SKDIRFunction, slot: ^SKDIRSlot, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32) ---
	skd_ir_rewrite                   :: proc(module: ^SKDIRModule, ctx: ^SKDContext, function: ^SKDIRFunction, slot: ^SKDIRSlot, replace: ^SKDIROperand, count: SKDLength) ---
	skd_ir_store_operand             :: proc(inst: ^SKDIRInst, index: SKDLength, operand: SKDIROperand) ---
	skd_ir_falls_through             :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst) -> SKDBool ---
	skd_ir_has_const_ops             :: proc(fn: ^SKDIRFunction) -> SKDBool ---
	skd_ir_find_unset                :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction) -> ^SKDIRGlobal ---
	skd_ir_find_nonuniform           :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, values: ^SKDBitset) ---
	skd_ir_find_symbol               :: proc(module: ^SKDIRModule, ctx: ^SKDContext, name: SKDString, kind: SKDIRSymbolKind, cursor: ^SKDLength, id: ^SKDUint32) -> SKDBool ---
	skd_ir_loaded_constant           :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, inst: ^SKDIRInst) -> ^SKDIRGlobal ---
	skd_ir_visit                     :: proc(function: ^SKDIRFunction, block: ^SKDIRBlock, visit: SKDIRVisit, udata: rawptr) -> SKDBool ---
	skd_ir_fast_imply                :: proc(fast: SKDUint32) -> SKDUint32 ---
	skd_ir_block_fast                :: proc(block: ^SKDIRBlock) -> SKDUint32 ---
	skd_ir_fast_name                 :: proc(bit: SKDIRFastBit) -> SKDString ---
	skd_ir_inst_erase                :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst) ---
	skd_ir_block_erase               :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, block: ^SKDIRBlock) ---
	skd_ir_module_init               :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
	skd_ir_module_reset              :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
	skd_ir_module_fini               :: proc(module: ^SKDIRModule) ---
	skd_ir_module_clone              :: proc(clone: ^SKDIRModule, module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
	skd_ir_module_extract            :: proc(piece: ^SKDIRModule, module: ^SKDIRModule, functions: SKDWords, n_bodies: SKDLength, ctx: ^SKDContext) -> SKDStatus ---
	skd_ir_strip                     :: proc(module: ^SKDIRModule) ---
	skd_ir_operand_type              :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
	skd_ir_operand_literal           :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> SKDIRLiteral ---
	skd_ir_narrow                    :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, operands: ^SKDIROperand) -> SKDBool ---
	skd_ir_literal_of                :: proc(type: ^SKDType, imm: SKDUint64) -> SKDIROperand ---
	skd_ir_literal_imm               :: proc(type: ^SKDType, operand: SKDIROperand) -> SKDUint64 ---
	skd_ir_fold_compare              :: proc(opcode: SKDUint32, pair: ^SKDIROperand, folded: ^SKDIROperand) -> SKDBool ---
	skd_ir_name_type                 :: proc(module: ^SKDIRModule, ctx: ^SKDContext, type: ^SKDType, index: ^SKDUint32) -> SKDBool ---
	skd_ir_add_constants             :: proc(module: ^SKDIRModule, ctx: ^SKDContext, constants: ^SKDIRGlobal, count: SKDLength) -> SKDBool ---
	skd_ir_builder_init              :: proc(builder: ^SKDIRBuilder, module: ^SKDIRModule, ctx: ^SKDContext) ---
	skd_ir_builder_finish            :: proc(builder: ^SKDIRBuilder) -> SKDStatus ---
	skd_ir_builder_fini              :: proc(builder: ^SKDIRBuilder) ---
	skd_ir_builder_locate            :: proc(builder: ^SKDIRBuilder, location: SKDLocation) -> SKDLocation ---
	skd_ir_builder_global            :: proc(builder: ^SKDIRBuilder, index: SKDUint32) -> ^SKDIRGlobal ---
	skd_ir_builder_value_type        :: proc(builder: ^SKDIRBuilder, value: SKDIRValue) -> ^SKDType ---
	skd_ir_builder_def               :: proc(builder: ^SKDIRBuilder, value: SKDIRValue) -> ^SKDIRInst ---
	skd_ir_builder_block             :: proc(builder: ^SKDIRBuilder, block: SKDUint32) -> ^SKDIRBlock ---
	skd_ir_builder_current           :: proc(builder: ^SKDIRBuilder) -> ^SKDIRBlock ---
	skd_ir_builder_backup_insertion  :: proc(builder: ^SKDIRBuilder, insertion: ^SKDIRInsertion) ---
	skd_ir_builder_restore_insertion :: proc(builder: ^SKDIRBuilder, insertion: ^SKDIRInsertion) ---
	skd_ir_global_declare            :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, storage: SKDIRStorage, linkage: SKDIRLinkage) -> ^SKDIRGlobal ---
	skd_ir_constant_define           :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, values: ^SKDUint64, count: SKDLength) -> ^SKDIRGlobal ---
	skd_ir_global_bind               :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, binding: SKDIRBinding) -> ^SKDIRGlobal ---
	skd_ir_alias_add                 :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, file: SKDUint32) ---
	skd_ir_global_add                :: proc(builder: ^SKDIRBuilder, from: ^SKDIRGlobal, name: SKDString, type: ^SKDType) -> ^SKDIRGlobal ---
	skd_ir_function_add              :: proc(builder: ^SKDIRBuilder, from: ^SKDIRFunction, name: SKDString, type: ^SKDType, generic: SKDBool) -> ^SKDIRFunction ---
	skd_ir_function_declare          :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, generic: SKDBool) -> ^SKDIRFunction ---
	skd_ir_function_begin            :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, linkage: SKDIRLinkage, generic: SKDBool) -> ^SKDIRFunction ---
	skd_ir_function_resume           :: proc(builder: ^SKDIRBuilder, function: ^SKDIRFunction) -> SKDBool ---
	skd_ir_function_end              :: proc(builder: ^SKDIRBuilder) -> SKDBool ---
	skd_ir_block_begin               :: proc(builder: ^SKDIRBuilder, block: SKDUint32) -> SKDBool ---
	skd_ir_block_end                 :: proc(builder: ^SKDIRBuilder) -> SKDBool ---
	skd_ir_build                     :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32, types: ^^SKDType, results: SKDUint32) -> ^SKDIRInst ---
	skd_ir_build_value               :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIROperand ---
	skd_ir_build_unary               :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand) -> SKDIROperand ---
	skd_ir_build_binary              :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand, b: SKDIROperand) -> SKDIROperand ---
	skd_ir_build_ternary             :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand, b: SKDIROperand, _c: SKDIROperand) -> SKDIROperand ---
	skd_ir_build_cast                :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, value: SKDIROperand, from: ^SKDType) -> SKDIROperand ---
	skd_ir_build_literal             :: proc(builder: ^SKDIRBuilder, type: ^SKDType, imm: SKDUint64) -> SKDIROperand ---
	skd_ir_build_folded              :: proc(builder: ^SKDIRBuilder, type: ^SKDType, values: ^SKDUint64, at: ^SKDLength) -> SKDIROperand ---
	skd_ir_build_f16                 :: proc(builder: ^SKDIRBuilder, number: SKDFloat32) -> SKDIROperand ---
	skd_ir_build_u64                 :: proc(builder: ^SKDIRBuilder, number: SKDUint64) -> SKDIROperand ---
	skd_ir_build_f32                 :: proc(builder: ^SKDIRBuilder, number: SKDFloat32) -> SKDIROperand ---
	skd_ir_build_u8                  :: proc(builder: ^SKDIRBuilder, number: SKDUint8) -> SKDIROperand ---
	skd_ir_build_i64                 :: proc(builder: ^SKDIRBuilder, number: SKDSint64) -> SKDIROperand ---
	skd_ir_build_u16                 :: proc(builder: ^SKDIRBuilder, number: SKDUint16) -> SKDIROperand ---
	skd_ir_build_i16                 :: proc(builder: ^SKDIRBuilder, number: SKDSint16) -> SKDIROperand ---
	skd_ir_build_b16                 :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
	skd_ir_build_b8                  :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
	skd_ir_build_i8                  :: proc(builder: ^SKDIRBuilder, number: SKDSint8) -> SKDIROperand ---
	skd_ir_build_i32                 :: proc(builder: ^SKDIRBuilder, number: SKDSint32) -> SKDIROperand ---
	skd_ir_build_u32                 :: proc(builder: ^SKDIRBuilder, number: SKDUint32) -> SKDIROperand ---
	skd_ir_build_b32                 :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
	skd_ir_build_number              :: proc(builder: ^SKDIRBuilder, type: ^SKDType, number: SKDSint64) -> SKDIROperand ---
	skd_ir_build_convert             :: proc(builder: ^SKDIRBuilder, value: SKDIROperand, from: ^SKDType, to: ^SKDType) -> SKDIROperand ---
	skd_ir_build_template_call       :: proc(builder: ^SKDIRBuilder, template_id: SKDUint32, callee: ^SKDType, operands: ^SKDIROperand, count: SKDUint32, types: ^^SKDType, results: SKDUint32) -> ^SKDIRInst ---
	skd_ir_build_if                  :: proc(builder: ^SKDIRBuilder, condition: SKDIROperand, scope: SKDIRScope) -> SKDUint32 ---
	skd_ir_build_if_const            :: proc(builder: ^SKDIRBuilder, condition: SKDIROperand) -> SKDUint32 ---
	skd_ir_build_loop_const          :: proc(builder: ^SKDIRBuilder) -> SKDUint32 ---
	skd_ir_build_loop                :: proc(builder: ^SKDIRBuilder, scope: SKDIRScope) -> SKDUint32 ---
	skd_ir_build_branch              :: proc(builder: ^SKDIRBuilder, fast: SKDUint8) -> SKDUint32 ---
	skd_ir_build_terminator          :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32) ---
	skd_ir_build_edge                :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, edge: SKDUint32) ---
	skd_ir_print                     :: proc(stream: ^SKDStream, module: ^SKDIRModule) ---
}

SKDIRFeature :: struct {
	name:    SKDString,
	payload: SKDBytes,
}

SKDIRFeatures :: struct {
	buffer: ^SKDIRFeature,
	length: SKDLength,
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_instantiate :: proc(module: ^SKDIRModule, features: SKDIRFeatures, options: ^SKDEvalOptions, ctx: ^SKDContext, locate: SKDIRLocate, udata: rawptr) -> SKDBool ---
}

SKDIREditor :: struct {
	module:     ^SKDIRModule,
	ctx:        ^SKDContext,     // The context for this editor
	function:   ^SKDIRFunction,
	values:     SKDLength,
	capacity:   SKDLength,       // blocks there is room for in the block table of the function
	infos:      ^SKDIRValueInfo, // backed by a scratch arena of the context
	edits:      ^SKDIREdit,      // backed by a scratch arena of the context
	status:     SKDStatus,       // edits are no-ops once it is not OK
	none_type:  SKDType,
	none_info:  SKDIRValueInfo,
	none_block: SKDIRBlock,
	none:       [257]SKDUint32,  // instruction returned by edits after a failure
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_editor_init       :: proc(editor: ^SKDIREditor, module: ^SKDIRModule, ctx: ^SKDContext) ---
	skd_ir_editor_fini       :: proc(editor: ^SKDIREditor) ---
	skd_ir_edit_begin        :: proc(editor: ^SKDIREditor, function: ^SKDIRFunction) ---
	skd_ir_edit_end          :: proc(editor: ^SKDIREditor) ---
	skd_ir_edit_info         :: proc(editor: ^SKDIREditor, value: SKDIRValue) -> ^SKDIRValueInfo ---
	skd_ir_edit_type         :: proc(editor: ^SKDIREditor, value: SKDIRValue) -> ^SKDType ---
	skd_ir_edit_operand_type :: proc(editor: ^SKDIREditor, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
	skd_ir_edit_reserve      :: proc(editor: ^SKDIREditor, count: SKDLength) -> SKDIRValue ---
	skd_ir_edit_define       :: proc(editor: ^SKDIREditor, value: SKDIRValue, type: ^SKDType, inst: ^SKDIRInst) ---
	skd_ir_edit_block        :: proc(editor: ^SKDIREditor, slots: ^SKDIRSlot, count: SKDLength, index: ^SKDUint32) -> ^SKDIRBlock ---
	skd_ir_edit_new          :: proc(editor: ^SKDIREditor, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32) -> ^SKDIRInst ---
	skd_ir_edit_build        :: proc(editor: ^SKDIREditor, block: ^SKDIRBlock, index: SKDLength, opcode: SKDIROpcode, types: ^^SKDType, results: SKDUint32, operands: ^SKDIROperand, count: SKDUint32, values: ^SKDIRValue) ---
	skd_ir_edit_insert       :: proc(editor: ^SKDIREditor, block: ^SKDIRBlock, index: SKDLength, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIRValue ---
}

SKDIRCopy :: struct {
	ctx:    ^SKDContext,
	from:   ^SKDIRModule,
	into:   ^SKDIRModule,
	types:  ^SKDTypeCloner,
	prefix: SKDString,
	remap:  SKDIRRemap,
	udata:  rawptr,
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_compact   :: proc(ctx: ^SKDContext, function: ^SKDIRFunction, scratch: ^SKDAllocator) ---
	skd_ir_copy_make :: proc(ctx: ^SKDContext, from: ^SKDIRModule, into: ^SKDIRModule, types: ^SKDTypeCloner) -> SKDIRCopy ---
	skd_ir_copy_body :: proc(copy: ^SKDIRCopy, fn: ^SKDIRFunction, source: ^SKDIRFunction) ---
	skd_ir_widen     :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
}

SKD_VM_TRACE :: 32
SKD_VM_TYPES :: 6

SKDVMFaults :: SKDUint32

SKDVMFault :: enum i32 {
	UNSPECIFIED = 0,
	DIVZERO     = 1,
	OVERFLOW    = 2,
	SHIFT       = 3,
	CLAMP       = 4,
	BITFIELD    = 5,
	CONVERSION  = 6,
	INDEX       = 7,
	UNINIT      = 8,
	NNAN        = 9,
	NINF        = 10,
	STEPS       = 11,
	ILLEGAL     = 12,
	STACK       = 13,
}

SKD_VM_SLOTS_FIXED    :: 1
SKD_VM_SLOTS_CHECKED  :: 1
SKD_VM_SLOTS_WIDTHS   :: 5
SKD_VM_SLOTS_SCALARS  :: 4
SKD_VM_SLOTS_SPLATS   :: 12
SKD_VM_SLOTS_LANES    :: (SKD_VM_TYPES*4)
SKD_VM_SLOTS_SCALE    :: SKD_VM_SLOTS_LANES
SKD_VM_SLOTS_REDUCE   :: SKD_VM_SLOTS_LANES
SKD_VM_SLOTS_ALIAS    :: SKD_VM_SLOTS_LANES
SKD_VM_SLOTS_CONVERTS :: (SKD_VM_TYPES*SKD_VM_TYPES*8)

SKDVMOpcode :: enum i32 {
	ILLEGAL            = 0,
	ILLEGAL_LAST       = 0,
	TRAP               = 1,
	TRAP_LAST          = 1,
	HALT               = 2,
	HALT_LAST          = 2,
	JUMP               = 3,
	JUMP_LAST          = 3,
	JUMP_BACK          = 4,
	JUMP_BACK_LAST     = 4,
	JUMP_IFNOT         = 5,
	JUMP_IFNOT_LAST    = 5,
	JUMP_IF            = 6,
	JUMP_IF_LAST       = 6,
	CALL               = 7,
	CALL_LAST          = 7,
	ENTER              = 8,
	ENTER_LAST         = 8,
	RET                = 9,
	RET_LAST           = 9,
	LEA                = 10,
	LEA_LAST           = 10,
	LEA_INDEX          = 11,
	LEA_INDEX_LAST     = 11,
	ALLOCA             = 12,
	ALLOCA_LAST        = 12,
	UNDEF              = 13,
	UNDEF_LAST         = 13,
	STORE_UNDEF        = 14,
	STORE_UNDEF_LAST   = 14,
	DEFINED            = 15,
	DEFINED_LAST       = 15,
	PRODUCT_F16        = 16,
	PRODUCT_F16_LAST   = 16,
	PRODUCT_F32        = 17,
	PRODUCT_F32_LAST   = 17,
	MOVE               = 18,
	MOVE_LAST          = 22,
	EXTRACT            = 23,
	EXTRACT_LAST       = 27,
	INSERT             = 28,
	INSERT_LAST        = 32,
	LOAD               = 33,
	LOAD_LAST          = 37,
	STORE              = 38,
	STORE_LAST         = 42,
	MOVE_BLOCK         = 43,
	MOVE_BLOCK_LAST    = 47,
	LOAD_BLOCK         = 48,
	LOAD_BLOCK_LAST    = 52,
	STORE_BLOCK        = 53,
	STORE_BLOCK_LAST   = 57,
	MOVE_IMM           = 58,
	MOVE_IMM_LAST      = 61,
	SELECT             = 62,
	SELECT_LAST        = 65,
	INDEX              = 66,
	INDEX_LAST         = 69,
	SPLAT              = 70,
	SPLAT_LAST         = 81,
	IADD               = 82,
	IADD_LAST          = 105,
	FADD               = 106,
	FADD_LAST          = 129,
	ISUB               = 130,
	ISUB_LAST          = 153,
	FSUB               = 154,
	FSUB_LAST          = 177,
	IMUL               = 178,
	IMUL_LAST          = 201,
	FMUL               = 202,
	FMUL_LAST          = 225,
	IDIV               = 226,
	IDIV_LAST          = 249,
	UDIV               = 250,
	UDIV_LAST          = 273,
	FDIV               = 274,
	FDIV_LAST          = 297,
	IREM               = 298,
	IREM_LAST          = 321,
	UREM               = 322,
	UREM_LAST          = 345,
	FREM               = 346,
	FREM_LAST          = 369,
	INEG               = 370,
	INEG_LAST          = 393,
	FNEG               = 394,
	FNEG_LAST          = 417,
	IMIN               = 418,
	IMIN_LAST          = 441,
	UMIN               = 442,
	UMIN_LAST          = 465,
	FMIN               = 466,
	FMIN_LAST          = 489,
	IMAX               = 490,
	IMAX_LAST          = 513,
	UMAX               = 514,
	UMAX_LAST          = 537,
	FMAX               = 538,
	FMAX_LAST          = 561,
	FABS               = 562,
	FABS_LAST          = 585,
	FSIGN              = 586,
	FSIGN_LAST         = 609,
	FFLOOR             = 610,
	FFLOOR_LAST        = 633,
	FTRUNC             = 634,
	FTRUNC_LAST        = 657,
	IABS               = 658,
	IABS_LAST          = 681,
	FCANONICALIZE      = 682,
	FCANONICALIZE_LAST = 705,
	FROUND             = 706,
	FROUND_LAST        = 729,
	FCEIL              = 730,
	FCEIL_LAST         = 753,
	FFRACT             = 754,
	FFRACT_LAST        = 777,
	ISIGN              = 778,
	ISIGN_LAST         = 801,
	FSQRT              = 802,
	FSQRT_LAST         = 825,
	FCLAMP             = 826,
	FCLAMP_LAST        = 849,
	UCLAMP             = 850,
	UCLAMP_LAST        = 873,
	ICLAMP             = 874,
	ICLAMP_LAST        = 897,
	FLDEXP             = 898,
	FLDEXP_LAST        = 921,
	ILSB               = 922,
	ILSB_LAST          = 945,
	IMSB               = 946,
	IMSB_LAST          = 969,
	UMSB               = 970,
	UMSB_LAST          = 993,
	BCOUNT             = 994,
	BCOUNT_LAST        = 1017,
	BREV               = 1018,
	BREV_LAST          = 1041,
	ICLZ               = 1042,
	ICLZ_LAST          = 1065,
	ICTZ               = 1066,
	ICTZ_LAST          = 1089,
	IROTATE            = 1090,
	IROTATE_LAST       = 1113,
	IADDSAT            = 1114,
	IADDSAT_LAST       = 1137,
	UADDSAT            = 1138,
	UADDSAT_LAST       = 1161,
	ISUBSAT            = 1162,
	ISUBSAT_LAST       = 1185,
	USUBSAT            = 1186,
	USUBSAT_LAST       = 1209,
	IABSDIFF           = 1210,
	IABSDIFF_LAST      = 1233,
	UABSDIFF           = 1234,
	UABSDIFF_LAST      = 1257,
	IHADD              = 1258,
	IHADD_LAST         = 1281,
	UHADD              = 1282,
	UHADD_LAST         = 1305,
	IRHADD             = 1306,
	IRHADD_LAST        = 1329,
	URHADD             = 1330,
	URHADD_LAST        = 1353,
	IMULHI             = 1354,
	IMULHI_LAST        = 1377,
	UMULHI             = 1378,
	UMULHI_LAST        = 1401,
	IMADHI             = 1402,
	IMADHI_LAST        = 1425,
	UMADHI             = 1426,
	UMADHI_LAST        = 1449,
	IMAD               = 1450,
	IMAD_LAST          = 1473,
	IADDC              = 1474,
	IADDC_LAST         = 1497,
	ISUBB              = 1498,
	ISUBB_LAST         = 1521,
	FMA                = 1522,
	FMA_LAST           = 1545,
	FSTEP              = 1546,
	FSTEP_LAST         = 1569,
	FRSQRT             = 1570,
	FRSQRT_LAST        = 1593,
	FSIN               = 1594,
	FSIN_LAST          = 1617,
	FCOS               = 1618,
	FCOS_LAST          = 1641,
	FTAN               = 1642,
	FTAN_LAST          = 1665,
	FASIN              = 1666,
	FASIN_LAST         = 1689,
	FACOS              = 1690,
	FACOS_LAST         = 1713,
	FATAN              = 1714,
	FATAN_LAST         = 1737,
	FSINH              = 1738,
	FSINH_LAST         = 1761,
	FCOSH              = 1762,
	FCOSH_LAST         = 1785,
	FTANH              = 1786,
	FTANH_LAST         = 1809,
	FASINH             = 1810,
	FASINH_LAST        = 1833,
	FACOSH             = 1834,
	FACOSH_LAST        = 1857,
	FATANH             = 1858,
	FATANH_LAST        = 1881,
	FATAN2             = 1882,
	FATAN2_LAST        = 1905,
	FSINPI             = 1906,
	FSINPI_LAST        = 1929,
	FCOSPI             = 1930,
	FCOSPI_LAST        = 1953,
	FTANPI             = 1954,
	FTANPI_LAST        = 1977,
	FPOW               = 1978,
	FPOW_LAST          = 2001,
	FEXP               = 2002,
	FEXP_LAST          = 2025,
	FLOG               = 2026,
	FLOG_LAST          = 2049,
	FEXP2              = 2050,
	FEXP2_LAST         = 2073,
	FLOG2              = 2074,
	FLOG2_LAST         = 2097,
	FEXP10             = 2098,
	FEXP10_LAST        = 2121,
	FLOG10             = 2122,
	FLOG10_LAST        = 2145,
	IDOT               = 2146,
	IDOT_LAST          = 2169,
	FDOT               = 2170,
	FDOT_LAST          = 2193,
	DPDX               = 2194,
	DPDX_LAST          = 2217,
	DPDY               = 2218,
	DPDY_LAST          = 2241,
	DPDXFINE           = 2242,
	DPDXFINE_LAST      = 2265,
	DPDYFINE           = 2266,
	DPDYFINE_LAST      = 2289,
	DPDXCOARSE         = 2290,
	DPDXCOARSE_LAST    = 2313,
	DPDYCOARSE         = 2314,
	DPDYCOARSE_LAST    = 2337,
	FWIDTHFINE         = 2338,
	FWIDTHFINE_LAST    = 2361,
	FWIDTHCOARSE       = 2362,
	FWIDTHCOARSE_LAST  = 2385,
	FWIDTH             = 2386,
	FWIDTH_LAST        = 2409,
	ATOMICIADD         = 2410,
	ATOMICIADD_LAST    = 2433,
	ATOMICISUB         = 2434,
	ATOMICISUB_LAST    = 2457,
	ATOMICIMIN         = 2458,
	ATOMICIMIN_LAST    = 2481,
	ATOMICUMIN         = 2482,
	ATOMICUMIN_LAST    = 2505,
	ATOMICIMAX         = 2506,
	ATOMICIMAX_LAST    = 2529,
	ATOMICUMAX         = 2530,
	ATOMICUMAX_LAST    = 2553,
	ATOMICBAND         = 2554,
	ATOMICBAND_LAST    = 2577,
	ATOMICBOR          = 2578,
	ATOMICBOR_LAST     = 2601,
	ATOMICBXOR         = 2602,
	ATOMICBXOR_LAST    = 2625,
	ATOMICFADD         = 2626,
	ATOMICFADD_LAST    = 2649,
	ATOMICFMIN         = 2650,
	ATOMICFMIN_LAST    = 2673,
	ATOMICFMAX         = 2674,
	ATOMICFMAX_LAST    = 2697,
	ISNAN              = 2698,
	ISNAN_LAST         = 2721,
	ISINF              = 2722,
	ISINF_LAST         = 2745,
	ISFINITE           = 2746,
	ISFINITE_LAST      = 2769,
	ISNORMAL           = 2770,
	ISNORMAL_LAST      = 2793,
	BAND               = 2794,
	BAND_LAST          = 2817,
	BOR                = 2818,
	BOR_LAST           = 2841,
	BXOR               = 2842,
	BXOR_LAST          = 2865,
	BNOT               = 2866,
	BNOT_LAST          = 2889,
	ISHL               = 2890,
	ISHL_LAST          = 2913,
	ISHR               = 2914,
	ISHR_LAST          = 2937,
	USHR               = 2938,
	USHR_LAST          = 2961,
	BFI                = 2962,
	BFI_LAST           = 2985,
	IBFE               = 2986,
	IBFE_LAST          = 3009,
	UBFE               = 3010,
	UBFE_LAST          = 3033,
	IEQ                = 3034,
	IEQ_LAST           = 3057,
	FEQ                = 3058,
	FEQ_LAST           = 3081,
	BEQ                = 3082,
	BEQ_LAST           = 3105,
	INE                = 3106,
	INE_LAST           = 3129,
	FNE                = 3130,
	FNE_LAST           = 3153,
	BNE                = 3154,
	BNE_LAST           = 3177,
	ILT                = 3178,
	ILT_LAST           = 3201,
	ULT                = 3202,
	ULT_LAST           = 3225,
	FLT                = 3226,
	FLT_LAST           = 3249,
	ILEQ               = 3250,
	ILEQ_LAST          = 3273,
	ULEQ               = 3274,
	ULEQ_LAST          = 3297,
	FLEQ               = 3298,
	FLEQ_LAST          = 3321,
	IGT                = 3322,
	IGT_LAST           = 3345,
	UGT                = 3346,
	UGT_LAST           = 3369,
	FGT                = 3370,
	FGT_LAST           = 3393,
	IGEQ               = 3394,
	IGEQ_LAST          = 3417,
	UGEQ               = 3418,
	UGEQ_LAST          = 3441,
	FGEQ               = 3442,
	FGEQ_LAST          = 3465,
	LAND               = 3466,
	LAND_LAST          = 3489,
	LOR                = 3490,
	LOR_LAST           = 3513,
	LNOT               = 3514,
	LNOT_LAST          = 3537,
	ANY                = 3538,
	ANY_LAST           = 3561,
	ALL                = 3562,
	ALL_LAST           = 3585,
	CONVERT            = 3586,
	CONVERT_LAST       = 3873,
	COUNT              = 3874,
}

SKDVM :: struct {
	memory:      SKDBytes,
	initialized: SKDBitset,
	table:       rawptr,
	sp:          ^SKDUint8,
	fp:          ^SKDUint8,
	lr:          SKDUint64,
	index:       SKDUint64,
	steps:       SKDUint64,
	stack_limit: SKDUint64,
	faults:      SKDUint32,
	frames:      SKDUint32,
	trace:       [32]SKDUint32,
	status:      SKDStatus,
}

SKDVMHeader :: struct {
	image:     SKDUint64,
	rodata:    SKDUint64,
	origin:    SKDUint64,
	functions: SKDUint64,
	lines:     SKDUint64,
}

SKDVMProduct :: proc "c" (dims: SKDUint32, out: rawptr, left: rawptr, right: rawptr)
SKDVMKernel  :: proc "c" (fast: SKDUint32, out: rawptr, a: rawptr, b: rawptr, _c: rawptr, d: rawptr) -> SKDVMFaults

@(default_calling_convention="c")
foreign lib {
	skd_vm_init       :: proc(vm: ^SKDVM, memory: SKDBytes, initialized: SKDBitset, steps: SKDUint64) ---
	skd_vm_run        :: proc(vm: ^SKDVM, entry: SKDUint64) -> SKDStatus ---
	skd_vm_fault_text :: proc(faults: SKDVMFaults) -> SKDString ---
	skd_vm_kernel     :: proc(opcode: SKDIROpcode) -> SKDUint32 ---
	skd_vm_place      :: proc(type: ^SKDType, at: ^SKDUint64) -> SKDUint32 ---
	skd_vm_results    :: proc(signature: ^SKDType) -> SKDTypes ---
	skd_vm_convention :: proc(signature: ^SKDType, params: ^SKDUint32, results: ^SKDUint32) -> SKDUint64 ---
	skd_vm_load_value :: proc(vm: ^SKDVM, type: ^SKDType, at: ^SKDUint8, values: ^SKDUint64, i: ^SKDLength) -> SKDBool ---
}

SKDVMLoader :: struct {
	ctx:            ^SKDContext,
	arena:          SKDArena,
	vm:             SKDVM,
	locate:         SKDIRLocate,
	udata:          rawptr,
	memory:         SKDLength,
	checked:        SKDBool,
	image_end:      SKDUint64,
	line_starts:    ^SKDUint32,
	line_locations: ^SKDLocation,
}

@(default_calling_convention="c")
foreign lib {
	skd_vm_loader_init :: proc(loader: ^SKDVMLoader, memory: SKDLength, checked: SKDBool, locate: SKDIRLocate, udata: rawptr, ctx: ^SKDContext) ---
	skd_vm_loader_fini :: proc(loader: ^SKDVMLoader) ---
	skd_vm_loader_load :: proc(loader: ^SKDVMLoader, image: SKDString, entries: ^SKDWords, from: SKDLocation) -> SKDStatus ---
	skd_vm_loader_call :: proc(loader: ^SKDVMLoader, entry: SKDUint32, type: ^SKDType, args: ^SKDConst, result: ^SKDConst, steps: SKDUint64, from: SKDLocation) -> SKDStatus ---
}

SKDEvalOptions :: struct {
	steps:   SKDUint64,
	memory:  SKDUint64,
	checked: SKDBool,
}

SKDEval :: struct {
	ctx:                ^SKDContext,
	piece:              SKDIRModule,
	loader:             SKDVMLoader,
	addresses:          ^SKDUint32,
	steps:              SKDUint64,
	undefined_function: SKDUint32,
}

@(default_calling_convention="c")
foreign lib {
	skd_eval_default_options :: proc() -> SKDEvalOptions ---
	skd_eval_init            :: proc(evaluator: ^SKDEval, options: ^SKDEvalOptions, locate: SKDIRLocate, udata: rawptr, ctx: ^SKDContext) ---
	skd_eval_fini            :: proc(evaluator: ^SKDEval) ---
	skd_eval_acquire         :: proc(evaluator: ^SKDEval) ---
	skd_eval_release         :: proc(evaluator: ^SKDEval) ---
	skd_eval_call            :: proc(evaluator: ^SKDEval, module: ^SKDIRModule, function: SKDUint32, args: ^SKDConst, result: ^SKDConst, from: SKDLocation) -> SKDStatus ---
}

SKDIRPassEffect :: enum i32 {
	CONVERGENT = 1,
	IMPURE     = 2,
	READS      = 4,
	DEMOTES    = 8,
	WRITES     = 16,
	KILLS      = 32,
	HELPER     = 64,
}

SKDIRPassWalk  :: proc "c" (pass: ^SKDIRPass)
SKDIRPassVisit :: proc "c" (pass: ^SKDIRPass, block: ^SKDIRBlock)

// Base of every IR pass. It is imperative that every pass correctly counts its edits in changed or
// passes will break. When no edits are counted during a walk, the function is assumed to be
// untouched. The rewrite, tidy, and compact after the walk are then skipped. Edits made through
// skd_ir_pass_replace, skd_ir_pass_remove, and skd_ir_pass_cut are counted already. Edits made any
// other way must be counted by the pass. One count is enough for a whole transformation.
SKDIRPass :: struct {
	module:      ^SKDIRModule,
	ctx:         ^SKDContext,   // The context for this pass
	function:    ^SKDIRFunction,
	scratch:     ^SKDArena,     // the function being walked, in a scratch arena of the context
	replace:     ^SKDIROperand, // one per value of the function, a scratch vec of the context
	values:      SKDLength,     // value count of the function when the walk began
	changed:     SKDLength,     // count of edits during every walk so far
	drop_undefs: SKDBool,       // drop undefs nothing reads as the function is written again
	concrete:    SKDBool,
	editor:      SKDIREditor,
	loop:        ^SKDIRInst,    // innermost loop around the walk
	exits:       SKDIRInsts,    // PHIs after that loop
	arena:       ^SKDArena,
	effects:     ^SKDUint8,
	order:       ^SKDUint32,
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_pass_init           :: proc(pass: ^SKDIRPass, module: ^SKDIRModule, ctx: ^SKDContext) ---
	skd_ir_pass_fini           :: proc(pass: ^SKDIRPass) ---
	skd_ir_pass_run_function   :: proc(pass: ^SKDIRPass, function: ^SKDIRFunction, walk: SKDIRPassWalk) ---
	skd_ir_pass_run            :: proc(pass: ^SKDIRPass, walk: SKDIRPassWalk) ---
	skd_ir_pass_each_block     :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, visit: SKDIRPassVisit) ---
	skd_ir_pass_each           :: proc(pass: ^SKDIRPass, visit: proc "c" (pass: ^SKDIRPass, block: ^SKDIRBlock, at: SKDLength)) ---
	skd_ir_pass_new_inst       :: proc(pass: ^SKDIRPass, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32, location: SKDLocation) -> SKDIRSlot ---
	skd_ir_pass_new_value      :: proc(pass: ^SKDIRPass, opcode: SKDUint32, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32, location: SKDLocation) -> SKDIRSlot ---
	skd_ir_pass_new_arm        :: proc(pass: ^SKDIRPass, fast: SKDUint8, slots: ^SKDIRSlot, count: SKDLength) -> SKDUint32 ---
	skd_ir_pass_replace        :: proc(pass: ^SKDIRPass, value: SKDIRValue, with: SKDIROperand) ---
	skd_ir_pass_remove         :: proc(pass: ^SKDIRPass, inst: ^SKDIRInst, with: SKDIROperand) ---
	skd_ir_pass_rewrite        :: proc(pass: ^SKDIRPass, slot: ^SKDIRSlot) ---
	skd_ir_pass_detach         :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock) ---
	skd_ir_pass_cut            :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, at: SKDLength) ---
	skd_ir_pass_store          :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, out: ^SKDIRSlot, changed: SKDBool) ---
	skd_ir_pass_prune_incoming :: proc(pass: ^SKDIRPass, branch: ^SKDIRInst, phis: ^SKDIRSlot, count: SKDLength) ---
	skd_ir_pass_effects        :: proc(pass: ^SKDIRPass) ---
	skd_ir_pass_effect_of      :: proc(effects: ^SKDUint8, inst: ^SKDIRInst) -> SKDUint8 ---
	skd_ir_pass_generic        :: proc(pass: ^SKDIRPass, inst: ^SKDIRInst) -> SKDBool ---
}

SKDOptFlags :: SKDUint32

SKDOptBit :: enum i32 {
	BIT_DCE     = 0,
	BIT_DSE     = 1,
	BIT_RLE     = 2,
	BIT_CSE     = 3,
	BIT_MEM2REG = 4,
	BIT_FOLD    = 5,
	BIT_ALGEBRA = 6,
	BIT_INLINE  = 7,
	BIT_SROA    = 8,
	BIT_NARROW  = 9,
	BIT_IFCONV  = 10,
	BIT_INVERT  = 11,
	BIT_BITS    = 12,
	PASSES      = 13,
}

SKDOptFlag :: enum i32 {
	DCE     = 1,
	DSE     = 2,
	RLE     = 4,
	CSE     = 8,
	MEM2REG = 16,
	FOLD    = 32,
	ALGEBRA = 64,
	INLINE  = 128,
	SROA    = 256,
	NARROW  = 512,
	IFCONV  = 1024,
	INVERT  = 2048,
	BITS    = 4096,
	ALL     = 8191,
}

SKDOptStats :: struct {
	dce:     SKDLength, // instructions, functions and globals removed as dead
	dse:     SKDLength, // stores removed as dead
	rle:     SKDLength, // loads replaced by a value already known
	cse:     SKDLength, // instructions replaced by an equal earlier one
	mem2reg: SKDLength, // locals promoted to SSA values
	fold:    SKDLength, // instructions folded into constants
	algebra: SKDLength, // instructions rewritten into simpler ones
	inlined: SKDLength, // calls replaced by the body of the callee
	sroa:    SKDLength, // aggregates split into a value per leaf
	narrow:  SKDLength, // loads narrowed to the part that is read
	ifconv:  SKDLength, // ifs replaced by selects
	invert:  SKDLength, // loops turned into guarded loops that test at the bottom
	bits:    SKDLength, // operations bypassed and operands zeroed for bits nothing reads
}

@(default_calling_convention="c")
foreign lib {
	skd_opt_name :: proc(pass: SKDUint32) -> SKDString ---
	skd_opt      :: proc(module: ^SKDIRModule, flags: SKDOptFlags, stats: ^SKDOptStats, ctx: ^SKDContext) -> SKDStatus ---
}

SKDGenExtension :: enum i32 {
	NONE                = 0,
	EXPLICIT_TYPES      = 1,
	SUBGROUP            = 2,
	BINDLESS            = 3,
	SPARSE              = 4,
	CLAMP               = 5,
	SHADOW_LOD          = 6,
	FORMATTED           = 7,
	NOPERSPECTIVE       = 8,
	GPU_SHADER5         = 9,
	DUAL_SOURCE         = 10,
	DEMOTE              = 11,
	FUNCTIONS2          = 12,
	TRINARY             = 13,
	IDOT                = 14,
	MIXDOT              = 15,
	PRESERVE            = 16,
	DRAW                = 17,
	CONTROLS2           = 18,
	STORAGE16           = 19,
	UNIFORM16           = 20,
	INPUT_OUTPUT16      = 21,
	STORAGE8            = 22,
	UNIFORM8            = 23,
	STORAGE_CLASS       = 24,
	DESCRIPTOR_HEAP     = 25,
	UNTYPED_POINTERS    = 26,
	NON_UNIFORM         = 27,
	DESCRIPTOR_ARRAY    = 28,
	SAMPLED_INDEXING    = 29,
	STORAGE_INDEXING    = 30,
	BALLOT              = 31,
	DERIVATIVE          = 32,
	QUERY               = 33,
	SUBGROUP_VOTE       = 34,
	SUBGROUP_BALLOT     = 35,
	SUBGROUP_SHUFFLE    = 36,
	SUBGROUP_RELATIVE   = 37,
	SUBGROUP_ARITHMETIC = 38,
	SUBGROUP_CLUSTERED  = 39,
	SUBGROUP_QUAD       = 40,
	SUBGROUP_ROTATE     = 41,
	ATOMIC_INT64        = 42,
	ATOMIC_FLOAT_ADD    = 43,
	ATOMIC_FLOAT_MINMAX = 44,
	IMAGE_ATOMIC        = 45,
	SUBGROUP_INT8       = 46,
	SUBGROUP_INT16      = 47,
	SUBGROUP_INT64      = 48,
	SUBGROUP_FLOAT16    = 49,
	GEOMETRY            = 50,
	VIEWPORTS           = 51,
	VIEWPORT_LAYER      = 52,
	CLIP_DISTANCE       = 53,
	CULL_DISTANCE       = 54,
	SAMPLE_RATE         = 55,
	SAMPLE_MASK         = 56,
	CONSERVATIVE_DEPTH  = 57,
	COUNT               = 58,
}

SKDGenKind :: enum i32 {
	ANY    = 0,
	BOOL   = 1,
	INT    = 2,
	SINT   = 3,
	UINT   = 4,
	FLOAT  = 5,
	NUMBER = 6,
}

SKDLowerBit :: enum i32 {
	BIT_IDOT         = 0,
	BIT_POWI         = 1,
	BIT_CLASSIFY     = 2,
	BIT_REDUCE       = 3,
	BIT_CLAMP        = 4,
	BIT_SIGN         = 5,
	BIT_ISIGN        = 6,
	BIT_IABS         = 7,
	BIT_POW          = 8,
	BIT_EXP          = 9,
	BIT_LOG          = 10,
	BIT_ATAN2        = 11,
	BIT_HYPERBOLIC   = 12,
	BIT_LDEXP        = 13,
	BIT_LENGTH       = 14,
	BIT_NORMALIZE    = 15,
	BIT_CROSS        = 16,
	BIT_SMOOTHSTEP   = 17,
	BIT_REFLECT      = 18,
	BIT_DISTANCE     = 19,
	BIT_FACEFORWARD  = 20,
	BIT_REFRACT      = 21,
	BIT_DETERMINANT  = 22,
	BIT_INVERSE      = 23,
	BIT_MIX          = 24,
	BIT_STEP         = 25,
	BIT_IREM         = 26,
	BIT_FREM         = 27,
	BIT_ANGLES       = 28,
	BIT_SATURATE     = 29,
	BIT_DECIMAL      = 30,
	BIT_PI           = 31,
	BIT_SINCOS       = 32,
	BIT_NEXTAFTER    = 33,
	BIT_ILOGB        = 34,
	BIT_MODF         = 35,
	BIT_FREXP        = 36,
	BIT_TRINARY      = 37,
	BIT_NANS         = 38,
	BIT_NARROW       = 39,
	BIT_WIDTHS       = 40,
	BIT_ZEROS        = 41,
	BIT_LEADING      = 42,
	BIT_LEADING64    = 43,
	BIT_TRAILING     = 44,
	BIT_TRAILING64   = 45,
	BIT_UNSIGNED     = 46,
	BIT_REVERSED     = 47,
	BIT_FINDLSB      = 48,
	BIT_FINDMSB      = 49,
	BIT_ROTATE       = 50,
	BIT_SATURATING   = 51,
	BIT_MADSAT       = 52,
	BIT_ABSDIFF      = 53,
	BIT_HALVING      = 54,
	BIT_MULHI        = 55,
	BIT_MUL24        = 56,
	BIT_MAD          = 57,
	BIT_FINENESS     = 58,
	BIT_FWIDTH       = 59,
	BIT_NORMS        = 60,
	BIT_PACKS        = 61,
	BIT_SNORMS       = 62,
	BIT_PACK8        = 63,
	BIT_HALF         = 64,
	BIT_HALFBITS     = 65,
	BIT_HALVES       = 66,
	BIT_DOTS         = 67,
	BIT_HALFDOT      = 68,
	BIT_MSAD         = 69,
	BIT_NURI         = 70,
	BIT_ATOMICLOAD   = 71,
	BIT_ATOMICSTORE  = 72,
	BIT_ATOMICSUB    = 73,
	BIT_SIMDROTATE   = 74,
	BIT_SIMDSHUFFLES = 75,
	BIT_SIMDBALLOTS  = 76,
	BIT_SIMDCOUNTS   = 77,
	BIT_SIMDPREFIX   = 78,
	BIT_SIMDLOGICAL  = 79,
	BIT_SIMDCLUSTERS = 80,
	BIT_SIMDSCANS    = 81,
	BIT_SIMDWIDE     = 82,
	BIT_SIMDEQUAL    = 83,
	BIT_SIMDMASKS    = 84,
	BIT_SPILL        = 85,
	BIT_COLUMNS      = 86,
	BIT_PRODUCTS     = 87,
	BIT_HEAPS        = 88,
	BIT_LAYERS       = 89,
	BIT_CUBES        = 90,
	BIT_DEMOTE       = 91,
	BIT_KILL         = 92,
	BIT_RANGES       = 93,
	BIT_BASEVERTEX   = 94,
	BIT_BASEINSTANCE = 95,
	BIT_POINTCOORD   = 96,
	BIT_ZEROSIZE     = 97,
	COUNT            = 98,
}

SKDLowerFlags :: struct {
	words: [2]SKDUint64,
}

SKDGenAPI :: enum i32 {
	NONE = 0,
	GL   = 1,
	VK   = 2,
}

SKDGenEnvironment :: struct {
	missing: SKDLowerFlags,
	native:  SKDLowerFlags,
	api:     SKDGenAPI,
}

SKDGenOptions :: struct {
	entry:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     SKDString,
	environment:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               SKDString,
	version:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   SKDUint32,
	es:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        SKDBool,
	math_override:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             SKDBool,
	math_flags:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                SKDUint32,
	opt:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       SKDOptFlags,
	origin:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    SKDUint64,
	externs:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   SKDWords,
	vk_combined_image_samplers, vk_descriptor_heap, vk_maintenance8, vk_maintenance9, vk_shader_integer_dot_product, vk_shader_integer_functions2, vk_shader_trinary_minmax, vk_shader_mixed_float_dot_product, vk_shader_float_controls2, vk_signed_zero_inf_nan_preserve, vk_shader_atomic_float, vk_shader_atomic_float2, vk_shader_atomic_int64, vk_shader_subgroup_rotate, vk_scalar_block_layout, vk_uniform_buffer_standard_layout, gl_demote_to_helper_invocation, gl_integer_dot_product, gl_shader_integer_functions2, gl_shader_trinary_minmax, gl_shader_atomic_float, gl_shader_atomic_float2, gl_shader_atomic_int64, gl_shader_subgroup_rotate: SKDBool,
	gl_quirk_unpack_unorm4x8:                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  SKDBool,
}

SKDLowerPlace :: struct {
	block: ^SKDIRBlock,
	index: SKDLength,
}

SKDLower :: struct {
	pass:  SKDIRPass,
	flags: SKDLowerFlags,
	at:    SKDLowerPlace,
	slot:  ^SKDIRSlot,
	type:  ^SKDType, // of the result of the instruction rewritten
}

SKDGenEnter :: proc "c" (udata: rawptr, fn: ^SKDIRFunction)
SKDGenVisit :: proc "c" (udata: rawptr, inst: ^SKDIRInst)

SKDGenerator :: struct {
	module:   ^SKDIRModule,
	options:  ^SKDGenOptions,
	stream:   ^SKDStream,
	ctx:      ^SKDContext,
	entry:    ^SKDIRFunction,
	function: ^SKDIRFunction, // function being written
}

@(default_calling_convention="c")
foreign lib {
	skd_generator_find_entry :: proc(generator: ^SKDGenerator, target: SKDString, status: SKDStatus) ---
	skd_gen_default_options  :: proc() -> SKDGenOptions ---
	skd_gen_math             :: proc(options: ^SKDGenOptions, fast: SKDUint32) -> SKDUint32 ---
	skd_gen_execute          :: proc(generator: ^SKDGenerator, size: SKDLength, base: SKDGenerator, execute: proc "c" (udata: rawptr)) -> SKDStatus ---
	skd_gen_check            :: proc(generator: ^SKDGenerator, fn: ^SKDIRFunction) ---
	skd_gen_check_scope      :: proc(generator: ^SKDGenerator, scope: SKDUint32, status: SKDStatus) ---
	skd_gen_buffer_layout    :: proc(contents: ^SKDType) -> SKDLayoutRule ---
	skd_gen_layout_name      :: proc(rule: SKDLayoutRule) -> SKDString ---
	skd_gen_check_gl_buffer  :: proc(generator: ^SKDGenerator, global: ^SKDIRGlobal) -> SKDLayoutRule ---
	skd_gen_check_gl_texels  :: proc(generator: ^SKDGenerator, samples: ^SKDUint8, status: SKDStatus) ---
	skd_gen_walk             :: proc(generator: ^SKDGenerator, samples: ^SKDUint8, enter: SKDGenEnter, visit: SKDGenVisit, udata: rawptr) ---
	skd_gen                  :: proc(target: SKDString, module: ^SKDIRModule, options: ^SKDGenOptions, stream: ^SKDStream, ctx: ^SKDContext) -> SKDStatus ---
	skd_gen_lower            :: proc(target: SKDString, module: ^SKDIRModule, options: ^SKDGenOptions, ctx: ^SKDContext) -> SKDStatus ---
}

SKDLLVMBCGen :: struct {}

SKDLLVMBCValues :: struct {
	buffer: ^SKDUint64,
	length: SKDLength,
}

SKDLLVMBCVersion :: enum i32 {
	LLVM37 = 0,
	LLVM13 = 1,
}

SKDLLVMBCAttribute :: enum i32 {
	NOUNWIND    = 1,
	READNONE    = 2,
	READONLY    = 4,
	WILLRETURN  = 8,
	ARGMEMONLY  = 16,
	CONVERGENT  = 32,
	NODUPLICATE = 64,
}

SKDLLVMBCAtomic :: enum i32 {
	XCHG = 0,
	ADD  = 1,
	SUB  = 2,
	AND  = 3,
	NAND = 4,
	OR   = 5,
	XOR  = 6,
	MAX  = 7,
	MIN  = 8,
	UMAX = 9,
	UMIN = 10,
}

SKDLLVMBCCast :: enum i32 {
	TRUNC    = 0,
	ZEXT     = 1,
	SEXT     = 2,
	FPTOUI   = 3,
	FPTOSI   = 4,
	UITOFP   = 5,
	SITOFP   = 6,
	FPTRUNC  = 7,
	FPEXT    = 8,
	PTRTOINT = 9,
	INTTOPTR = 10,
	BITCAST  = 11,
}

SKDLLVMBCFlag :: enum i32 {
	SPLIT_AGGREGATES = 1, // struct and array values are split into parts
	ZERO_UNDEF       = 2, // undef is written as zero
	HIDDEN_CONTEXTS  = 4, // context parameters are passed as hidden parameters
	HIDDEN_GLOBALS   = 8, // bound globals are passed as hidden parameters
}

SKDLLVMBCAddress :: struct {
	base:     SKDUint64,
	offset:   SKDUint64,
	_dynamic: SKDUint64,
	align:    SKDUint64,
	global:   SKDUint32,
}

SKD_LLVMBC_NULL_NODE :: (SKDUint64(1))
SKD_LLVMBC_NOTHING   :: (SKDUint64(0xffffffff))

SKDLLVMBCPrepare       :: proc "c" (udata: rawptr, function: ^SKDIRFunction)
SKDLLVMBCLowerArgument :: proc "c" (udata: rawptr, binding: SKDIRBinding, type: ^SKDType, value: SKDIRValue) -> SKDUint64
SKDLLVMBCBind          :: proc "c" (udata: rawptr, global: SKDUint32, type: ^SKDType, value: SKDIRValue) -> SKDUint64
SKDLLVMBCLowerReturn   :: proc "c" (udata: rawptr, inst: ^SKDIRInst) -> SKDUint64
SKDLLVMBCTranslate     :: proc "c" (udata: rawptr, inst: ^SKDIRInst) -> SKDUint64
SKDLLVMBCLowerResource :: proc "c" (udata: rawptr, type: ^SKDType) -> SKDUint32
SKDLLVMBCLowerBuffer   :: proc "c" (udata: rawptr, address: ^SKDLLVMBCAddress, offset: SKDUint64, scalar: SKDScalarType, lanes: SKDUint32, stored: SKDUint64) -> SKDUint64
SKDLLVMBCRun           :: proc "c" (udata: rawptr, gen: ^SKDLLVMBCGen, entry: ^SKDIRFunction)

SKDLLVMBCTarget :: struct {
	name:           SKDString,
	version:        SKDLLVMBCVersion,
	index_bits:     SKDUint32,
	address_spaces: ^SKDUint8,
	fast:           ^SKDUint8,
	flags:          SKDUint64,
	prepare:        SKDLLVMBCPrepare,       // prepares per-function state before translation
	lower_argument: SKDLLVMBCLowerArgument, // reads a builtin or a parameter binding of the entry
	bind:           SKDLLVMBCBind,          // binds a bound global to a value in the target
	lower_return:   SKDLLVMBCLowerReturn,   // writes the outputs of the entry at a return
	translate:      SKDLLVMBCTranslate,     // translates an instruction, or 0 for the shared form
	lower_resource: SKDLLVMBCLowerResource, // lowers an image or sampler type, or 0 for the shared
	lower_buffer:   SKDLLVMBCLowerBuffer,
}

@(default_calling_convention="c")
foreign lib {
	skd_llvmbc_generate           :: proc(base: SKDGenerator, target: ^SKDLLVMBCTarget, run: SKDLLVMBCRun, udata: rawptr) ---
	skd_llvmbc_translate          :: proc(gen: ^SKDLLVMBCGen, result: SKDUint32) ---
	skd_llvmbc_lower              :: proc(gen: ^SKDLLVMBCGen, type: ^SKDType) -> SKDUint32 ---
	skd_llvmbc_lower_struct       :: proc(gen: ^SKDLLVMBCGen, type: ^SKDType, packed: SKDBool) -> SKDUint32 ---
	skd_llvmbc_void               :: proc(gen: ^SKDLLVMBCGen) -> SKDUint32 ---
	skd_llvmbc_alignment          :: proc(type: ^SKDType) -> SKDUint32 ---
	skd_llvmbc_function           :: proc(gen: ^SKDLLVMBCGen) -> ^SKDIRFunction ---
	skd_llvmbc_address            :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDLLVMBCAddress ---
	skd_llvmbc_index_add          :: proc(gen: ^SKDLLVMBCGen, _dynamic: SKDUint64, constant: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_buffer_pointer     :: proc(gen: ^SKDLLVMBCGen, address: ^SKDLLVMBCAddress, offset: SKDUint64, type: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_argument           :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_value              :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> SKDUint64 ---
	skd_llvmbc_splat              :: proc(gen: ^SKDLLVMBCGen, ref: SKDUint64, type: SKDUint32, lanes: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_spread             :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, a: ^SKDUint64, b: ^SKDUint64) -> ^SKDType ---
	skd_llvmbc_operand_def        :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDIRInst ---
	skd_llvmbc_operand_type       :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
	skd_llvmbc_result_type        :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst) -> ^SKDType ---
	skd_llvmbc_extract_value      :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, aggregate: SKDUint64, index: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_insert_value       :: proc(gen: ^SKDLLVMBCGen, aggregate: SKDUint64, part: SKDUint64, index: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_ret                :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_ret_void           :: proc(gen: ^SKDLLVMBCGen) -> SKDUint64 ---
	skd_llvmbc_add                :: proc(gen: ^SKDLLVMBCGen, ref: SKDUint64) ---
	skd_llvmbc_mark               :: proc(gen: ^SKDLLVMBCGen) -> SKDLength ---
	skd_llvmbc_string_            :: proc(gen: ^SKDLLVMBCGen, text: SKDString) -> SKDUint64 ---
	skd_llvmbc_format_            :: proc(gen: ^SKDLLVMBCGen, format: SKDString, args: ^SKDAny, count: SKDLength) -> SKDString ---
	skd_llvmbc_node               :: proc(gen: ^SKDLLVMBCGen, operands: ^SKDUint64, count: SKDLength) -> SKDUint64 ---
	skd_llvmbc_node_from          :: proc(gen: ^SKDLLVMBCGen, mark: SKDLength) -> SKDUint64 ---
	skd_llvmbc_named_list         :: proc(gen: ^SKDLLVMBCGen, name: SKDString, mark: SKDLength) ---
	skd_llvmbc_named_from         :: proc(gen: ^SKDLLVMBCGen, name: SKDString, mark: SKDLength) ---
	skd_llvmbc_entry_node         :: proc(gen: ^SKDLLVMBCGen) -> SKDUint64 ---
	skd_llvmbc_write_module       :: proc(gen: ^SKDLLVMBCGen, triple: SKDString, layout: SKDString) -> SKDUint64 ---
	skd_llvmbc_math               :: proc(gen: ^SKDLLVMBCGen) -> SKDUint32 ---
	skd_llvmbc_int                :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDUint32 ---
	skd_llvmbc_scalar             :: proc(gen: ^SKDLLVMBCGen, scalar: SKDScalarType) -> SKDUint32 ---
	skd_llvmbc_overload           :: proc(text: ^SKDUint8, scalar: SKDScalarType, lanes: SKDUint32) -> SKDString ---
	skd_llvmbc_vector             :: proc(gen: ^SKDLLVMBCGen, count: SKDUint32, elem: SKDUint32) -> SKDUint32 ---
	skd_llvmbc_array              :: proc(gen: ^SKDLLVMBCGen, count: SKDUint64, elem: SKDUint32) -> SKDUint32 ---
	skd_llvmbc_pointer            :: proc(gen: ^SKDLLVMBCGen, target: SKDUint32, space: SKDUint32) -> SKDUint32 ---
	skd_llvmbc_named_struct       :: proc(gen: ^SKDLLVMBCGen, name: SKDString, fields: ^SKDUint32, count: SKDLength) -> SKDUint32 ---
	skd_llvmbc_opaque             :: proc(gen: ^SKDLLVMBCGen, name: SKDString) -> SKDUint32 ---
	skd_llvmbc_struct             :: proc(gen: ^SKDLLVMBCGen, fields: ^SKDUint32, count: SKDLength, packed: SKDBool) -> SKDUint32 ---
	skd_llvmbc_intrinsic          :: proc(gen: ^SKDLLVMBCGen, name: SKDString, result: SKDUint32, args: SKDLLVMBCValues, attributes: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_constant_int       :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_constant_undef     :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_constant_null      :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_constant_number    :: proc(gen: ^SKDLLVMBCGen, scalar: SKDScalarType, imm: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_constant_aggregate :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, values: SKDLLVMBCValues) -> SKDUint64 ---
	skd_llvmbc_value_node         :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_int_node           :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_extract_element    :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, vector: SKDUint64, lane: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_extract_element_at :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, vector: SKDUint64, index: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_build_vector       :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, parts: SKDLLVMBCValues) -> SKDUint64 ---
	skd_llvmbc_op                 :: proc(gen: ^SKDLLVMBCGen, opcode: SKDIROpcode, a: SKDUint64, b: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_cast               :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64, type: SKDUint32, code: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_compare_null       :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64, opcode: SKDIROpcode) -> SKDUint64 ---
	skd_llvmbc_atomic             :: proc(gen: ^SKDLLVMBCGen, operation: SKDLLVMBCAtomic, pointer: SKDUint64, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_compare_exchange   :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, compare: SKDUint64, value: SKDUint64) -> SKDUint64 ---
	skd_llvmbc_alloca             :: proc(gen: ^SKDLLVMBCGen, allocated: SKDUint32, align: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_local              :: proc(gen: ^SKDLLVMBCGen, target: ^SKDType) -> SKDUint64 ---
	skd_llvmbc_load               :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, type: SKDUint32, align: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_store              :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, value: SKDUint64, align: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_map_value          :: proc(gen: ^SKDLLVMBCGen, value: SKDIRValue, ref: SKDUint64) ---
	skd_llvmbc_index_value        :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength, bits: SKDUint32) -> SKDUint64 ---
	skd_llvmbc_scope              :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, at: SKDLength) -> SKDUint32 ---
	skd_llvmbc_uses_int           :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDBool ---
	skd_llvmbc_uses_float         :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDBool ---
	skd_llvmbc_uses_type          :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDBool ---
}

SKDIREvalFlags :: SKDUint32

SKDIREvalFlag :: enum i32 {
	// Treat results that targets are allowed to compute differently, like the zero from
	// min(-0.0, 0.0), as unsupported.
	SKD_IR_EVAL_PORTABLE = 1,
}

SKDIREvalResult :: enum i32 {
	// Evaluated and written to 'out'.
	OK          = 0,

	// Not evaluated because an operand is unknown, the opcode is not implemented for these operands,
	// or the result differs by target under SKD_IR_EVAL_PORTABLE.
	UNSUPPORTED = 1,

	// Undefined behaviour for these operands, as in a division by zero or a clamp with the low bound
	// above the high bound. The defined result is written to 'out' and a description to 'reason'.
	UNDEFINED   = 2,
}

SKDIREval :: struct {
	module:   ^SKDIRModule,
	function: ^SKDIRFunction,
	fast:     SKDUint32,
	flags:    SKDIREvalFlags,
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_evaluates         :: proc(opcode: SKDUint32) -> SKDBool ---
	skd_ir_eval_canonicalize :: proc(eval: ^SKDIREval, type: ^SKDType, lane: SKDUint64) -> SKDUint64 ---
	skd_ir_eval_opcode       :: proc(eval: ^SKDIREval, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDConst, count: SKDLength, out: ^SKDUint64, reason: ^SKDString) -> SKDIREvalResult ---
	skd_ir_eval              :: proc(eval: ^SKDIREval, inst: ^SKDIRInst, operands: ^SKDConst, out: ^SKDUint64, reason: ^SKDString) -> SKDIREvalResult ---
	skd_ir_eval_operand      :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, constants: ^SKDConst, inst: ^SKDIRInst, index: SKDLength, storage: ^SKDUint64) -> SKDConst ---
	skd_ir_eval_value        :: proc(ctx: ^SKDContext, eval: ^SKDIREval, constants: ^SKDConst, inst: ^SKDIRInst, allocator: ^SKDAllocator) -> SKDBool ---
	skd_ir_image_write       :: proc(module: ^SKDIRModule, stream: ^SKDStream, ctx: ^SKDContext) -> SKDStatus ---
	skd_ir_image_read        :: proc(module: ^SKDIRModule, bytes: SKDString, ctx: ^SKDContext) -> SKDStatus ---
}

SKDIRCloneKey :: struct {
	buffer: ^SKDUint64,
	length: SKDLength,
}

SKDIRResolved :: struct {
	template_id: SKDUint32,
	instance:    ^SKDType,
}

SKDIRInstancer :: struct {
	ctx:       ^SKDContext,
	module:    ^SKDIRModule,
	builder:   ^SKDIRBuilder,
	evaluator: ^SKDEval,
	locate:    SKDIRLocate,
	udata:     rawptr,
	allocator: ^SKDAllocator,

	clones: struct {
		table:  SKDTable,       // made for a template and type, or a function and its argument roots
		keys:   ^SKDIRCloneKey, // made for a template and type, or a function and its argument roots
		values: ^SKDUint32,     // made for a template and type, or a function and its argument roots
	}, // made for a template and type, or a function and its argument roots

	resolved_callees: struct {
		table:  SKDTable,       // by the function type named
		keys:   ^^SKDType,      // by the function type named
		values: ^SKDIRResolved, // by the function type named
	}, // by the function type named

	n_functions:         SKDLength,
	n_templates:         SKDLength,
	n_values:            SKDUint64,
	n_cloned_values:     SKDUint64,
	max_cloned_values:   SKDUint64,
	instantiation_depth: SKDLength,
	built_values:        ^SKDIROperand, // by template value, backed by a scratch arena of the context
	pending_phis:        ^^SKDIRInst,   // backed by a scratch arena of the context

	substituted: struct {
		table:        SKDTable,  // types of this instance, backed by a scratch arena of the context
		keys, values: ^^SKDType, // types of this instance, backed by a scratch arena of the context
	}, // types of this instance, backed by a scratch arena of the context

	runtime_steps:          ^SKDIROperand, // of the call being cloned for, backed by a scratch arena of the context
	constants:              ^SKDConst,     // by template value, backed by a scratch arena of the context
	phi_jumped_arms:        ^SKDUint8,     // by template value, backed by a scratch arena of the context
	iv_values:              ^SKDUint64,    // of the loop.consts being unrolled, backed by a scratch arena of the context
	key:                    ^SKDUint64,    // of the clone being looked up, backed by a scratch arena of the context
	pending_instantiations: ^SKDUint32,    // backed by a scratch arena of the context
	pending:                SKDBitset,
	callers_to_clone_for:   ^SKDUint32,    // backed by a scratch arena of the context
	dropped_args:           ^SKDIRValue,
	value_uses:             ^SKDUint32,
	scratch:                ^SKDArena,
	eval:                   SKDIREval,
	bindings:               ^SKDArg,
	latch_value:            SKDUint64,
	loop_unrolls:           SKDLength,
	jumped_arms:            SKDUint8,
	unreachable:            SKDBool,
	loop_breaks:            SKDBool,
	latched:                SKDBool,
}

@(default_calling_convention="c")
foreign lib {
	skd_ir_instancer_init        :: proc(instancer: ^SKDIRInstancer, builder: ^SKDIRBuilder, allocator: ^SKDAllocator, evaluator: ^SKDEval, locate: SKDIRLocate, udata: rawptr) ---
	skd_ir_instancer_fini        :: proc(instancer: ^SKDIRInstancer) ---
	skd_ir_instancer_instantiate :: proc(instancer: ^SKDIRInstancer) -> SKDBool ---
	skd_ir_instancer_request     :: proc(instancer: ^SKDIRInstancer, template_id: SKDUint32, type: ^SKDType, at: SKDLocation, id: ^SKDUint32) -> SKDBool ---
	skd_ir_verify                :: proc(module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
}

SKDLinkSource :: struct {
	module:    ^SKDIRModule,
	prefix:    SKDString,
	ids:       [4]^SKDUint32,
	file_ids:  ^SKDUint32,
	n_aliases: SKDLength,
}

SKDLinker :: struct {
	ctx:               ^SKDContext,
	status:            SKDStatus,
	builder:           ^SKDIRBuilder,
	output:            ^SKDIRModule,
	allocator:         ^SKDAllocator,
	types:             SKDTypeCloner,
	different:         ^SKDType,
	sources:           ^SKDLinkSource,
	sources_by_module: SKDTable,

	given: struct {
		table: SKDTable,
		keys:  ^SKDString,
	},

	undefined: SKDTable,

	imports: struct {
		table: SKDTable,
		keys:  ^SKDString,
	},

	files: struct {
		table: SKDTable,
		keys:  ^SKDIRFile,
	},

	file_capacity: SKDLength, // of the files of the output
	instancer:     SKDIRInstancer,
}

@(default_calling_convention="c")
foreign lib {
	skd_linker_init        :: proc(linker: ^SKDLinker, builder: ^SKDIRBuilder, allocator: ^SKDAllocator, evaluator: ^SKDEval, locate: SKDIRLocate, udata: rawptr) ---
	skd_linker_fini        :: proc(linker: ^SKDLinker) ---
	skd_linker_add         :: proc(linker: ^SKDLinker, module: ^SKDIRModule) -> SKDStatus ---
	skd_linker_instantiate :: proc(linker: ^SKDLinker) -> SKDStatus ---
	skd_linker_instance    :: proc(linker: ^SKDLinker, module: ^SKDIRModule, generic: SKDUint32, type: ^SKDType, at: SKDLocation, id: ^SKDUint32) -> SKDStatus ---
	skd_linker_function    :: proc(linker: ^SKDLinker, module: ^SKDIRModule, function: SKDUint32, id: ^SKDUint32) -> SKDBool ---
	skd_link               :: proc(output: ^SKDIRModule, modules: ^^SKDIRModule, count: SKDLength, options: ^SKDEvalOptions, ctx: ^SKDContext) -> SKDStatus ---
}

SKD_F16_MANTISSA :: 10
SKD_F16_EXPONENT :: 5
SKD_F16_SIGN     :: (SKD_F16_MANTISSA+SKD_F16_EXPONENT)
SKD_F16_UEXP_MAX :: ((1<<SKD_F16_EXPONENT)-1)
SKD_F16_BIAS     :: (SKD_F16_UEXP_MAX>>1)
SKD_F16_IEXP_MIN :: (1-SKD_F16_BIAS)
SKD_F16_IEXP_MAX :: SKD_F16_BIAS
SKD_F32_MANTISSA :: 23
SKD_F32_EXPONENT :: 8
SKD_F32_SIGN     :: (SKD_F32_MANTISSA+SKD_F32_EXPONENT)
SKD_F32_UEXP_MAX :: ((1<<SKD_F32_EXPONENT)-1)
SKD_F32_BIAS     :: (SKD_F32_UEXP_MAX>>1)
SKD_F32_IEXP_MIN :: (1-SKD_F32_BIAS)
SKD_F32_IEXP_MAX :: SKD_F32_BIAS
SKD_F64_MANTISSA :: 52
SKD_F64_EXPONENT :: 11
SKD_F64_SIGN     :: (SKD_F64_MANTISSA+SKD_F64_EXPONENT)
SKD_F64_UEXP_MAX :: ((1<<SKD_F64_EXPONENT)-1)
SKD_F64_BIAS     :: (SKD_F64_UEXP_MAX>>1)
SKD_F64_IEXP_MIN :: (1-SKD_F64_BIAS)
SKD_F64_IEXP_MAX :: SKD_F64_BIAS
SKD_ILOGB_NONE   :: (-0x7fffffff-1)
SKD_ILOGB_INF    :: 0x7fffffff

@(default_calling_convention="c")
foreign lib {
	skd_f16_modf        :: proc(x: SKDFloat16, whole: ^SKDFloat16) -> SKDFloat16 ---
	skd_f16_scalbn      :: proc(x: SKDFloat16, n: SKDSint32) -> SKDFloat16 ---
	skd_f16_frexp       :: proc(x: SKDFloat16, exponent: ^SKDSint32) -> SKDFloat16 ---
	skd_f16_rint        :: proc(x: SKDFloat16) -> SKDFloat16 ---
	skd_f16_fmod        :: proc(x: SKDFloat16, y: SKDFloat16) -> SKDFloat16 ---
	skd_f16_ilogb       :: proc(x: SKDFloat16) -> SKDSint32 ---
	skd_f16_floor       :: proc(x: SKDFloat16) -> SKDFloat16 ---
	skd_f16_trunc       :: proc(x: SKDFloat16) -> SKDFloat16 ---
	skd_f16_ceil        :: proc(x: SKDFloat16) -> SKDFloat16 ---
	skd_f16_round       :: proc(x: SKDFloat16) -> SKDFloat16 ---
	skd_f16_significand :: proc(x: SKDFloat16) -> SKDFloat16 ---
}

@(default_calling_convention="c")
foreign lib {
	skd_f32_modf        :: proc(x: SKDFloat32, whole: ^SKDFloat32) -> SKDFloat32 ---
	skd_f32_significand :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_frexp       :: proc(x: SKDFloat32, exponent: ^SKDSint32) -> SKDFloat32 ---
	skd_f32_rint        :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_fmod        :: proc(x: SKDFloat32, y: SKDFloat32) -> SKDFloat32 ---
	skd_f32_ceil        :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_trunc       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_floor       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_round       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_scalbn      :: proc(x: SKDFloat32, n: SKDSint32) -> SKDFloat32 ---
	skd_f32_ilogb       :: proc(x: SKDFloat32) -> SKDSint32 ---
}

@(default_calling_convention="c")
foreign lib {
	skd_f64_modf        :: proc(x: SKDFloat64, whole: ^SKDFloat64) -> SKDFloat64 ---
	skd_f64_ilogb       :: proc(x: SKDFloat64) -> SKDSint32 ---
	skd_f64_scalbn      :: proc(x: SKDFloat64, n: SKDSint32) -> SKDFloat64 ---
	skd_f64_significand :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_rint        :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_round       :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_frexp       :: proc(x: SKDFloat64, exponent: ^SKDSint32) -> SKDFloat64 ---
	skd_f64_floor       :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_trunc       :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_ceil        :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f64_fmod        :: proc(x: SKDFloat64, y: SKDFloat64) -> SKDFloat64 ---
}

@(default_calling_convention="c")
foreign lib {
	skd_f16_add       :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
	skd_f16_sub       :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
	skd_f16_mul       :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
	skd_f16_div       :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
	skd_f32_from_f16  :: proc(bits: SKDUint16) -> SKDFloat32 ---
	skd_f16_from_f32  :: proc(x: SKDFloat32) -> SKDUint16 ---
	skd_f16_from_f64  :: proc(value: SKDFloat64) -> SKDUint16 ---
	skd_f64_sqrt      :: proc(x: SKDFloat64) -> SKDFloat64 ---
	skd_f16_fma       :: proc(a: SKDFloat16, b: SKDFloat16, _c: SKDFloat16) -> SKDFloat16 ---
	skd_f32_sqrt      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_rsqrt     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_fma       :: proc(x: SKDFloat32, y: SKDFloat32, z: SKDFloat32) -> SKDFloat32 ---
	skd_f32_sin       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_cos       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_tan       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_asin      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_acos      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_atan      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_atan2     :: proc(y: SKDFloat32, x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_sinh      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_cosh      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_tanh      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_asinh     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_acosh     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_atanh     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_sinpi     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_cospi     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_tanpi     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_exp       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_exp2      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_exp10     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_log       :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_log2      :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_log10     :: proc(x: SKDFloat32) -> SKDFloat32 ---
	skd_f32_pow       :: proc(x: SKDFloat32, y: SKDFloat32) -> SKDFloat32 ---
	skd_opt_dce       :: proc(module: ^SKDIRModule, removed: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_globaldce :: proc(module: ^SKDIRModule, removed: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_cse       :: proc(module: ^SKDIRModule, replaced: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_fold      :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_algebra   :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_bits      :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---

	// Memory walk for IR modules that does dead store elimination, redundant load elimination, and load
	// narrowing as selected by the flags.
	skd_opt_mem :: proc(module: ^SKDIRModule, flags: SKDOptFlags, stats: ^SKDOptStats, ctx: ^SKDContext) ---

	// Promotion of locals into SSA values. Only locals that are loaded and stored whole are promoted.
	// PHIs are inserted after every if and at both the top and the exit of every loop.
	skd_opt_mem2reg :: proc(module: ^SKDIRModule, promoted: ^SKDLength, ctx: ^SKDContext) ---

	// Scalar replacement of aggregates in values. Structs and arrays built and read in pieces become
	// one value per leaf. Extracts at a constant index read the leaf directly.
	skd_opt_sroa :: proc(module: ^SKDIRModule, split: ^SKDLength, ctx: ^SKDContext) ---

	// Inliner for IR modules. Every call to a function with a body is replaced by a clone of that body.
	// Callees are inlined before their callers.
	skd_opt_inline        :: proc(module: ^SKDIRModule, inlined: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_inline_always :: proc(module: ^SKDIRModule, inlined: ^SKDLength, ctx: ^SKDContext) ---

	// If-conversion for IR modules. Ifs whose arms only compute a few values are replaced by both arms
	// and selects between the results. Inner ifs are converted before outer ones.
	skd_opt_ifconv :: proc(module: ^SKDIRModule, converted: ^SKDLength, ctx: ^SKDContext) ---
	skd_opt_invert :: proc(module: ^SKDIRModule, inverted: ^SKDLength, ctx: ^SKDContext) ---
}

BTO_AFFINE_TERMS :: 4
BTO_AFFINE_HUGE  :: 0x3fffffffffffffff
BTO_AFFINE_NONE  :: 0xffffffff

BTOAffineSlot :: enum i32 {
	LANES     = 0,
	LENGTH    = 1,
	LAYERS    = 2,
	SAMPLES   = 3,
	UNCOUNTED = 4,
}

BTOAffineResult :: enum i32 {
	ALWAYS    = 0,
	SOMETIMES = 1,
	NEVER     = 2,
}

BTOAffineSpan :: struct {
	low:  SKDSint64,
	high: SKDSint64,
}

BTOAffineSet :: struct {
	inexact: SKDBool,

	spans: struct {
		buffer: [16]BTOAffineSpan,
		length: SKDLength,
	},
}

BTOAffineTerm :: struct {
	unknown: SKDUint32,
	scale:   SKDSint64,
}

BTOAffine :: struct {
	bits: SKDUint32,
	sign: SKDBool,
	low:  SKDSint64,
	high: SKDSint64,

	terms: struct {
		buffer: [4]BTOAffineTerm,
		length: SKDLength,
	},
}

BTOAffineUnknown :: struct {
	name:    SKDString,
	set:     BTOAffineSet,
	least:   BTOAffine,
	most:    BTOAffine,
	bounded: SKDBool,
}

BTOAffineSpace :: struct {
	ctx:      ^SKDContext,
	unknowns: ^BTOAffineUnknown,
}

BTOAffineProof :: struct {
	result:  BTOAffineResult,
	unknown: SKDUint32,
	witness: SKDSint64,
	want:    BTOAffineSet,
	have:    BTOAffineSet,
}

@(default_calling_convention="c")
foreign lib {
	bto_affine_value      :: proc(type: ^SKDType, value: SKDUint64) -> SKDSint64 ---
	bto_affine_mul_sat    :: proc(a: SKDSint64, b: SKDSint64) -> SKDSint64 ---
	bto_affine_set        :: proc(low: SKDSint64, high: SKDSint64) -> BTOAffineSet ---
	bto_affine_type_set   :: proc(type: ^SKDType) -> BTOAffineSet ---
	bto_affine_least      :: proc(set: ^BTOAffineSet) -> SKDSint64 ---
	bto_affine_most       :: proc(set: ^BTOAffineSet) -> SKDSint64 ---
	bto_affine_add_span   :: proc(set: ^BTOAffineSet, low: SKDSint64, high: SKDSint64) ---
	bto_affine_intersect  :: proc(a: ^BTOAffineSet, b: ^BTOAffineSet) -> BTOAffineSet ---
	bto_affine_union      :: proc(a: ^BTOAffineSet, b: ^BTOAffineSet) -> BTOAffineSet ---
	bto_affine_within     :: proc(inner: ^BTOAffineSet, outer: ^BTOAffineSet) -> SKDBool ---
	bto_affine_print      :: proc(stream: ^SKDStream, set: ^BTOAffineSet, top: SKDSint64) ---
	bto_affine_relation   :: proc(op: SKDOperator, negate: SKDBool) -> BTOAffineSet ---
	bto_affine_counts     :: proc(slot: BTOAffineSlot) -> BTOAffineSet ---
	bto_affine_values     :: proc(param: ^SKDType) -> BTOAffineSet ---
	bto_affine_range      :: proc(ctx: ^SKDContext, owner: ^SKDType, index: SKDUint32) -> BTOAffineSet ---
	bto_affine_ranges_of  :: proc(ctx: ^SKDContext, owner: ^SKDType, sets: ^BTOAffineSet) ---
	bto_affine_exact      :: proc(value: SKDSint64) -> BTOAffine ---
	bto_affine_interval   :: proc(low: SKDSint64, high: SKDSint64) -> BTOAffine ---
	bto_affine_unknown    :: proc(unknown: SKDUint32) -> BTOAffine ---
	bto_affine_is_exact   :: proc(form: ^BTOAffine) -> SKDBool ---
	bto_affine_add        :: proc(space: ^BTOAffineSpace, a: ^BTOAffine, b: ^BTOAffine) -> BTOAffine ---
	bto_affine_scale      :: proc(form: ^BTOAffine, scale: SKDSint64) -> BTOAffine ---
	bto_affine_sub        :: proc(space: ^BTOAffineSpace, a: ^BTOAffine, b: ^BTOAffine) -> BTOAffine ---
	bto_affine_hull       :: proc(space: ^BTOAffineSpace, form: ^BTOAffine) -> BTOAffineSpan ---
	bto_affine_fit        :: proc(form: ^BTOAffine, type: ^SKDType) -> BTOAffine ---
	bto_affine_normalize  :: proc(space: ^BTOAffineSpace, form: ^BTOAffine) -> BTOAffine ---
	bto_affine_space_init :: proc(space: ^BTOAffineSpace, ctx: ^SKDContext) ---
	bto_affine_space_fini :: proc(space: ^BTOAffineSpace) ---
	bto_affine_push       :: proc(space: ^BTOAffineSpace, name: SKDString, set: ^BTOAffineSet) -> SKDUint32 ---
	bto_affine_bound      :: proc(space: ^BTOAffineSpace, unknown: SKDUint32, least: ^BTOAffine, most: ^BTOAffine) ---
	bto_affine_prove      :: proc(space: ^BTOAffineSpace, form: ^BTOAffine, allowed: ^BTOAffineSet, proof: ^BTOAffineProof) ---
	bto_affine_solve      :: proc(form: ^BTOAffine, allowed: ^BTOAffineSet) -> BTOAffineSet ---
	bto_affine_explain    :: proc(stream: ^SKDStream, space: ^BTOAffineSpace, proof: ^BTOAffineProof) ---
}

BTOTokenKind :: enum i32 {
	EOF        = 0,
	IDENT      = 1,
	LIT_INT    = 2,
	LIT_FLOAT  = 3,
	LIT_STRING = 4,
	ERROR      = 5,
	FN         = 6,
	IF         = 7,
	ELSE       = 8,
	FOR        = 9,
	RETURN     = 10,
	BREAK      = 11,
	CONTINUE   = 12,
	KILL       = 13,
	DEMOTE     = 14,
	ENUM       = 15,
	DOMAIN     = 16,
	STRUCT     = 17,
	FEATURE    = 18,
	INTERFACE  = 19,
	TYPE       = 20,
	LET        = 21,
	CONST      = 22,
	IMPORT     = 23,
	EXPORT     = 24,
	MODULE     = 25,
	USING      = 26,
	WITH       = 27,
	REQUIRES   = 28,
	IN         = 29,
	SELF       = 30,
	THREAD     = 31,
	SIMDGROUP  = 32,
	WORKGROUP  = 33,
	STORAGE    = 34,
	CONSTANT   = 35,
	TRUE       = 36,
	FALSE      = 37,
	ANY        = 38,
	ALL        = 39,
	LPAREN     = 40,
	RPAREN     = 41,
	LBRACKET   = 42,
	RBRACKET   = 43,
	LBRACE     = 44,
	RBRACE     = 45,
	COMMA      = 46,
	SEMI       = 47,
	COLON      = 48,
	DEFINE     = 49,
	DOT        = 50,
	DDOT       = 51,
	IRANGE     = 52,
	XRANGE     = 53,
	ELLIPSIS   = 54,
	DOLLAR     = 55,
	QUESTION   = 56,
	ARROW      = 57,
	ASSIGN     = 58,
	EQ         = 59,
	LNOT       = 60,
	NE         = 61,
	LT         = 62,
	LEQ        = 63,
	LSHIFT     = 64,
	CLSHIFT    = 65,
	GT         = 66,
	GEQ        = 67,
	RSHIFT     = 68,
	CRSHIFT    = 69,
	ADD        = 70,
	CADD       = 71,
	SUB        = 72,
	CSUB       = 73,
	MUL        = 74,
	CMUL       = 75,
	POW        = 76,
	CPOW       = 77,
	DIV        = 78,
	CDIV       = 79,
	MOD        = 80,
	CMOD       = 81,
	BAND       = 82,
	CBAND      = 83,
	LAND       = 84,
	CLAND      = 85,
	BOR        = 86,
	CBOR       = 87,
	LOR        = 88,
	CLOR       = 89,
	BXOR       = 90,
	CBXOR      = 91,
	AT         = 92,
	CAT        = 93,
	BNOT       = 94,
	COUNT      = 95,
}

BTOTokenFlag :: enum i32 {
	SYMBOLIC = 1,
	OPENS    = 2,
	CLOSES   = 4,
	ENDS     = 8,
	STARTS   = 16,
	SPACE    = 32,
	COMPOUND = 64,
	COMPARE  = 128,
	LOGICAL  = 256,
	BITWISE  = 512,
}

BTOToken :: struct {
	kind:     BTOTokenKind,
	location: SKDLocation,
	text:     SKDString,

	as: struct #raw_union {
		doc:   SKDString,
		error: SKDString,
	},
}

BTOLexer :: struct {
	source:   SKDString,
	position: SKDLength,
	previous: BTOTokenKind,
}

@(default_calling_convention="c")
foreign lib {
	bto_token_kind_name    :: proc(kind: BTOTokenKind) -> SKDString ---
	bto_token_operator     :: proc(kind: BTOTokenKind) -> SKDOperator ---
	bto_lex_literal        :: proc(token: BTOTokenKind, text: SKDString, type: ^SKDType, negate: SKDBool) -> SKDUint64 ---
	bto_lex_init           :: proc(lexer: ^BTOLexer, source: SKDString) ---
	bto_lex_tokens         :: proc(lexer: ^BTOLexer, tokens: ^BTOToken, count: SKDLength) -> SKDLength ---
	bto_lex_split_doc_line :: proc(doc: ^SKDString, line: ^SKDString) -> SKDBool ---
}

BTOASTNodes :: struct {
	buffer: ^^BTOASTNode,
	length: SKDLength,
}

BTOASTKind :: enum i32 {
	ROOT          = 0,
	POISON        = 1,
	MODULE        = 2,
	IMPORT        = 3,
	USING         = 4,
	USING_MODULE  = 5,
	FN            = 6,
	PARAM         = 7,
	PARAMS        = 8,
	WITH          = 9,
	WITH_PARAM    = 10,
	GENERICS      = 11,
	REQUIRES      = 12,
	GENERIC       = 13,
	STRUCT        = 14,
	FIELD         = 15,
	FIELDS        = 16,
	ENUM          = 17,
	ENUMERATOR    = 18,
	DOMAIN        = 19,
	ALIAS         = 20,
	DECL          = 21,
	LET           = 22,
	PATTERN       = 23,
	BIT_FIELD     = 24,
	CONST         = 25,
	ATTR          = 26,
	ATTRS         = 27,
	BLOCK         = 28,
	IF            = 29,
	FOR           = 30,
	CONST_IF      = 31,
	CONST_FOR     = 32,
	RETURN        = 33,
	BREAK         = 34,
	CONTINUE      = 35,
	KILL          = 36,
	DEMOTE        = 37,
	ASSIGN        = 38,
	EXPR_STMT     = 39,
	IDENT         = 40,
	LIT_INT       = 41,
	LIT_FLOAT     = 42,
	LIT_STRING    = 43,
	LIT_BOOL      = 44,
	SELECTOR      = 45,
	UNARY         = 46,
	REF           = 47,
	DEREF         = 48,
	BINARY        = 49,
	RANGE         = 50,
	CONDITIONAL   = 51,
	CAST          = 52,
	SPREAD        = 53,
	KEY_VALUE     = 54,
	CALL          = 55,
	INSTANCE      = 56,
	PLACEHOLDER   = 57,
	INDEX         = 58,
	FIELD_EXPR    = 59,
	COMPOUND      = 60,
	PACK          = 61,
	TYPE_NAME     = 62,
	TYPE_ARRAY    = 63,
	TYPE_VECTOR   = 64,
	TYPE_MATRIX   = 65,
	TYPE_UNSIZED  = 66,
	TYPE_INFERRED = 67,
	TYPE_TABLE    = 68,
	TYPE_IMAGE    = 69,
	TYPE_SAMPLED  = 70,
	TYPE_TEXTURE  = 71,
	TYPE_LAYER    = 72,
	TYPE_TUPLE    = 73,
	TYPE_REF      = 74,
	TYPE_FUNCTION = 75,
	TYPE_SPACE    = 76,
}

BTOASTClass :: enum i32 {
	NODE    = 0,
	LITERAL = 1,
	STMT    = 2,
	EXPR    = 3,
	REF     = 4,
	DECL    = 5,
}

BTOASTNode :: struct {
	kind:     SKDUint8,
	op:       SKDUint8,
	count:    SKDUint32,
	location: [2]SKDLocation,
	resolved: ^SKDType,
	constant: ^SKDConst,
}

BTOASTLiteral :: struct {
	node: BTOASTNode,
	text: SKDString,
}

BTOASTStmt :: struct {
	node:   BTOASTNode,
	attrs:  ^BTOASTNode,
	target: ^BTOASTNode,
}

BTOASTExpr :: struct {
	node:   BTOASTNode,
	target: ^BTOASTNode,
	type:   ^BTOASTNode,
}

BTOASTRef :: struct {
	expr:  BTOASTExpr,
	name:  SKDString,
	index: SKDUint32, // position of a field or enumerator, or scope with stages above it for a function, set by sema
	at:    SKDLocation,
}

BTOASTDecl :: struct {
	ref:   BTOASTRef,
	attrs: ^BTOASTNode,
	doc:   SKDString,
}

BTOAST :: struct {
	arena:    SKDArena,    // backed by the context's system allocator
	name:     SKDString,
	path:     SKDString,
	source:   SKDString,
	lines:    SKDLines,    // backed by BTOAST::arena
	hash:     SKDDigest,
	root:     ^BTOASTNode,
	imported: BTOASTNodes, // nodes made by sema for exports of the imports
}

BTOParser :: struct {
	ctx:    ^SKDContext,
	status: SKDStatus,
	ast:    ^BTOAST,
	lexer:  BTOLexer,

	tokens: struct {
		buffer: [64]BTOToken,
		length: SKDLength,
	},

	next:      SKDLength,
	token:     BTOToken, // reads as the end of the input while the parser unwinds
	held:      BTOToken, // the real token while the parser unwinds
	depth:     SKDUint32,
	peak:      SKDUint32,
	open:      SKDLength,
	header:    SKDBool,
	unwinding: SKDBool,
	last:      SKDLocation,
}

@(default_calling_convention="c")
foreign lib {
	bto_ast_kind_name        :: proc(kind: BTOASTKind) -> SKDString ---
	bto_ast_attribute        :: proc(node: ^BTOASTNode, name: SKDString) -> ^BTOASTNode ---
	bto_ast_count_items      :: proc(list: ^BTOASTNode, first: SKDLength) -> SKDLength ---
	bto_ast_find_item        :: proc(list: ^BTOASTNode, first: SKDLength, index: SKDLength, part: ^SKDLength) -> ^BTOASTNode ---
	bto_ast_part_values      :: proc(item: ^BTOASTNode, part: SKDLength) -> ^SKDUint64 ---
	bto_ast_find_arg_value   :: proc(list: ^BTOASTNode, first: SKDLength, index: SKDLength, from: ^^BTOASTNode, value: ^SKDUint64) -> SKDBool ---
	bto_ast_stage            :: proc(fn: ^BTOASTNode) -> SKDUint8 ---
	bto_ast_body             :: proc(fn: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_with             :: proc(fn: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_requires         :: proc(fn: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_params           :: proc(structure: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_generics         :: proc(fn: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_param_count      :: proc(fn: ^BTOASTNode) -> SKDLength ---
	bto_ast_struct_of        :: proc(type: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_is_type          :: proc(node: ^BTOASTNode) -> SKDBool ---
	bto_ast_chosen           :: proc(node: ^BTOASTNode) -> ^BTOASTNode ---
	bto_ast_has_const_params :: proc(fn: ^BTOASTNode) -> SKDBool ---
	bto_ast_scope            :: proc(node: ^BTOASTNode) -> SKDUint8 ---
	bto_ast_endless          :: proc(loop: ^BTOASTNode) -> SKDBool ---
	bto_ast_declared         :: proc(node: ^BTOASTNode, space: SKDString) -> SKDBool ---
	bto_ast_init             :: proc(ast: ^BTOAST, ctx: ^SKDContext) ---
	bto_ast_new              :: proc(ctx: ^SKDContext, ast: ^BTOAST, kind: BTOASTKind, loc: SKDLocation, children: ^^BTOASTNode, count: SKDLength, spare: SKDLength, result: ^^BTOASTNode) -> SKDBool ---
	bto_ast_fini             :: proc(ast: ^BTOAST) ---
	bto_parse_init           :: proc(parser: ^BTOParser, ast: ^BTOAST) ---
	bto_parse                :: proc(parser: ^BTOParser, name: SKDString, source: SKDString, ctx: ^SKDContext) -> SKDStatus ---
	bto_ast_print            :: proc(stream: ^SKDStream, ast: ^BTOAST) ---
	bto_ast_diagnostic       :: proc(ast: ^BTOAST, status: SKDStatus, loc: SKDLocation) -> SKDDiagnostic ---
	bto_ast_locate           :: proc(udata: rawptr, at: SKDLocation) -> SKDDiagnostic ---
	bto_ast_attach           :: proc(ast: ^BTOAST, status: SKDStatus, loc: SKDLocation, kind: SKDDiagnosticKind) -> SKDDiagnostic ---
	bto_ast_poisoned         :: proc(node: ^BTOASTNode) -> SKDBool ---
	bto_parse_is             :: proc(kind: BTOTokenKind, flag: BTOTokenFlag) -> SKDBool ---
	bto_ast_find             :: proc(node: ^BTOASTNode, offset: SKDLocation) -> ^BTOASTNode ---
}

BTOBuild :: struct {}

@(default_calling_convention="c")
foreign lib {
	bto_build_new           :: proc(ast: ^BTOAST, module: ^SKDIRModule, ctx: ^SKDContext) -> ^BTOBuild ---
	bto_build_delete        :: proc(build: ^BTOBuild) ---
	bto_build_part          :: proc(build: ^BTOBuild, fns: BTOASTNodes) -> SKDStatus ---
	bto_build_find_function :: proc(build: ^BTOBuild, fn: ^BTOASTNode, id: ^SKDUint32) -> SKDBool ---
	bto_build_instance_of   :: proc(build: ^BTOBuild, call: ^BTOASTNode) -> ^SKDType ---
	bto_build_rest          :: proc(build: ^BTOBuild, options: ^SKDEvalOptions) -> SKDStatus ---
}

BTOEval :: struct {
	ctx:       ^SKDContext,
	ast:       ^BTOAST,
	home:      ^SKDIRModule,
	imports:   SKDIRModules,
	module:    SKDIRModule,
	evaluator: SKDEval,
	builder:   SKDIRBuilder,
	linker:    SKDLinker,
	scratch:   ^SKDArena,
	linked:    SKDBool,
}

@(default_calling_convention="c")
foreign lib {
	bto_eval_init    :: proc(eval: ^BTOEval, ast: ^BTOAST, home: ^SKDIRModule, imports: SKDIRModules, options: ^SKDEvalOptions, ctx: ^SKDContext) ---
	bto_eval_fini    :: proc(eval: ^BTOEval) ---
	bto_eval_acquire :: proc(eval: ^BTOEval) ---
	bto_eval_release :: proc(eval: ^BTOEval) ---
	bto_eval_call    :: proc(eval: ^BTOEval, function: SKDUint32, instance: ^SKDType, args: ^SKDConst, result: ^SKDConst, from: SKDLocation) -> SKDStatus ---
}

BTOSemaOptions :: struct {
	eval: SKDEvalOptions,
}

@(default_calling_convention="c")
foreign lib {
	bto_sema_default_options :: proc() -> BTOSemaOptions ---
	bto_sema                 :: proc(ast: ^BTOAST, imports: SKDIRModules, module: ^SKDIRModule, options: ^BTOSemaOptions, ctx: ^SKDContext) -> SKDStatus ---
}

