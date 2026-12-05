package bento

when ODIN_OS == .Windows {
    @(export)
    foreign import lib {
        "lib/bento.lib",
        "lib/shokado.lib",
    }
}
