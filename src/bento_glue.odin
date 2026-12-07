#+vet style
#+vet unused
#+vet unused-variables
#+vet unused-imports
#+vet shadowing
package main

import "base:runtime"

import "core:os"
import "core:log"
import "core:mem"
import "core:time"
import "core:slice"
import "core:math/rand"

import skd "../bento"

BENTO_STD_NAME :: "src/shaders/std.sbc"

Odin_Context :: struct {
  ctx: runtime.Context,
}

bento_log_version :: #force_inline proc() {
  log.infof("bento v%d.%d.%d", skd.SKD_VERSION_MAJOR, skd.SKD_VERSION_MINOR, skd.SKD_VERSION_PATCH)
}

bento_heap_alloc :: proc "c"(udata: rawptr, size, align: skd.SKDLength) -> rawptr {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  memory, _ := mem.alloc(int(size), int(align))
  return memory
}

bento_heap_realloc :: proc "c"(udata, data: rawptr, old_size, size, align: skd.SKDLength) -> rawptr {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  memory, _ := mem.alloc(int(size), int(align))
  mem.copy_non_overlapping(memory, data, int(old_size))
  mem.free(data)
  return memory
}

bento_heap_free :: proc "c"(udata, data: rawptr, size, align: skd.SKDLength) {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  mem.free(data)
}

bento_random_fill :: proc "c"(udata, data: rawptr, size: skd.SKDLength) -> skd.SKDBool {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  bytes := slice.bytes_from_ptr(data, int(size))
  n := rand.read(bytes)
  return n == int(size)
}

bento_display :: proc "c"(udata: rawptr, d: ^skd.SKDDiagnostic) {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  kind := skd.skd_diagnostic_kind_name(d.kind)

  if d.line != 0 {
    log.errorf("%s:%d:%d: %s: %s", d.file, d.line, d.column, kind, d.message)
  } else {
    log.errorf("%s: %s", kind, d.message)
  }
}

bento_open :: proc "c"(udata: rawptr, path: skd.SKDString, mode: skd.SKDFileMode, file: ^^skd.SKDFile) -> skd.SKDStatus {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  f, err := os.open(path, {.Read} if mode == .READ else {.Write})
  if err != nil {
    // TODO: other errors...
    return .NOT_FOUND
  }

  file^ = cast(^skd.SKDFile)f
  return .OK
}

bento_close :: proc "c"(udata: rawptr, file: ^skd.SKDFile) {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  os.close(cast(^os.File)file)
}

bento_query :: proc "c"(udata: rawptr, file: ^skd.SKDFile, length: ^skd.SKDUint64) -> skd.SKDBool {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  sz, err := os.file_size(cast(^os.File)file)
  if err != nil {
    return false
  }

  length^ = u64(sz)
  return true
}

bento_read :: proc "c"(udata: rawptr, file: ^skd.SKDFile, offset: skd.SKDOffset, data: rawptr, length: skd.SKDUint64, transferred: ^skd.SKDUint64) -> skd.SKDStatus {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  sdata := slice.bytes_from_ptr(data, int(length))
  n, err := os.read_at(cast(^os.File)file, sdata, i64(offset))
  if err != nil {
    return .INVALID
  }

  transferred^ = u64(n)
  return .OK
}

bento_write :: proc "c"(udata: rawptr, file: ^skd.SKDFile, offset: skd.SKDOffset, data: rawptr, length: skd.SKDUint64, transferred: ^skd.SKDUint64) -> skd.SKDStatus {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  sdata := slice.bytes_from_ptr(data, int(length))
  n, err := os.write_at(cast(^os.File)file, sdata, i64(offset))
  if err != nil {
    return .INVALID
  }

  transferred^ = u64(n)
  return .OK
}

bento_abspath :: proc "c"(udata: rawptr, path: skd.SKDString, allocator: ^skd.SKDAllocator, result: ^skd.SKDString) -> skd.SKDStatus {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  res, err := os.get_absolute_path(path, context.allocator)
  if err != nil {
    return .INVALID
  }

  result^ = res
  return .OK
}

bento_now :: proc "c"(udata: rawptr) -> skd.SKDUint64 {
  ctx := cast(^runtime.Context)udata
  context = ctx^

  return u64(time.tick_now()._nsec)
}

Bento_Context :: struct {
  odin_ctx: Odin_Context,
  filesystem: skd.SKDFilesystem,
  heap: skd.SKDAllocator,
  random: skd.SKDRandom,
  clock: skd.SKDClock,
  system: skd.SKDSystem,
  reporter: skd.SKDReporter,

  skd_context: skd.SKDContext,
  parser: skd.BTOParser,
  ast: skd.BTOAST,
  // bento std module
  std_module: skd.SKDIRModule,
  module: skd.SKDIRModule,
  stats: skd.SKDOptStats,
  out: skd.SKDBufferStream,
}

////////////////////////////////////////////////////////

bento_init :: proc(ctx: ^Bento_Context) -> bool {
  ctx.odin_ctx.ctx = context

  ctx.filesystem = {
    bento_open, bento_close, bento_query, bento_read, bento_write, bento_abspath, &ctx.odin_ctx,
  }
  ctx.heap = { bento_heap_alloc, bento_heap_realloc, bento_heap_free, &ctx.odin_ctx }
  ctx.random = { bento_random_fill, &ctx.odin_ctx }
  ctx.clock = { bento_now, &ctx.odin_ctx }
  ctx.system = { &ctx.filesystem, &ctx.heap, &ctx.random, &ctx.clock, nil }
  ctx.reporter = { bento_display, &ctx.odin_ctx }

  skd.skd_context_init(&ctx.skd_context, &ctx.system, &ctx.reporter) or_return
  skd.bto_ast_init(&ctx.ast, &ctx.skd_context)
  skd.skd_ir_module_init(&ctx.module, &ctx.skd_context)
  skd.skd_ir_module_init(&ctx.std_module, &ctx.skd_context)
  skd.bto_parse_init(&ctx.parser, &ctx.ast)
  skd.skd_buffer_stream_init(&ctx.out, &ctx.skd_context, &ctx.heap)

  data, err := os.read_entire_file(BENTO_STD_NAME, context.temp_allocator)
  if err != nil {
    log.errorf("Could not read '%s': %v", BENTO_STD_NAME, err)
    return false
  }

  status := skd.skd_ir_image_read(&ctx.std_module, string(data), &ctx.skd_context)
  if status == .OK {
    status = skd.skd_ir_verify(&ctx.std_module, &ctx.skd_context)
  }

  if status != .OK {
    log.errorf("Could not use '%s': %v", BENTO_STD_NAME, status)
  }

  return status == .OK
}

bento_compile_string :: proc(ctx: ^Bento_Context, path, source, target: string, entrypoint: string = "main", opt := u32(skd.SKDOptFlag.ALL), include_std := true) -> (code: string, status: skd.SKDStatus)
{
  options := skd.skd_gen_default_options()
  options.entry = entrypoint
  options.opt = opt
  // vulkan 1.0.0?
  options.version = 100

  status = skd.bto_parse(&ctx.parser, path, source, &ctx.skd_context)
  if status == .OK {
    when false {
      tmp := &ctx.std_module
      modules := skd.SKDIRModules {
        buffer = &tmp,
        length = 1,
      }
    } else {
      modules := skd.SKDIRModules { nil, 0 }
    }

    status = skd.bto_sema(&ctx.ast, modules, &ctx.module, nil, &ctx.skd_context)
  }
  when false {
    if status == .OK {
      tmp := []^skd.SKDIRModule{&ctx.std_module, &ctx.module}
      eval_opt := skd.skd_eval_default_options()
      status = skd.skd_link(&ctx.module, &tmp[0], u64(len(tmp)), &eval_opt, &ctx.skd_context)
    }
  }
  if status == .OK {
    status = skd.skd_opt(&ctx.module, opt, &ctx.stats, &ctx.skd_context)
  }
  if status == .OK {
    status = skd.skd_ir_verify(&ctx.module, &ctx.skd_context)
  }
  if status == .OK {
    status = skd.skd_gen(target, &ctx.module, &options, &ctx.out.stream, &ctx.skd_context)
  }
  if status == .OK {
    status = skd.skd_buffer_stream_result(&ctx.out, &code)
  }
  return
}

bento_compile_file :: proc(ctx: ^Bento_Context, path, target: string, entrypoint: string = "main", opt := u32(skd.SKDOptFlag.ALL)) -> (code: string, status: skd.SKDStatus)
{
  source_bytes, err := os.read_entire_file(path, context.temp_allocator)
  if err != nil {
    status = .NOT_FOUND
    return
  } else {
    return bento_compile_string(ctx, path, string(source_bytes), target, entrypoint, opt)
  }
}

bento_fini :: proc(ctx: ^Bento_Context)
{
  skd.skd_buffer_stream_fini(&ctx.out)
  skd.skd_ir_module_fini(&ctx.module)
  skd.bto_ast_fini(&ctx.ast)
  skd.skd_context_fini(&ctx.skd_context)
}
