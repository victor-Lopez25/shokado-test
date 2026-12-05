## This is a repo for testing out bento + shokado

Currently using these libraries:
 - [shokado](https://shokado.org)
 - [vulkan](https://vulkan.org)
 - [glfw](https://www.glfw.org)

Using [odin](https://odin-lang.org) programming language

Shokado library odin bindings were made using [odin-c-bindgen](https://github.com/karl-zylinski/odin-c-bindgen) and some minor manual changes

### Building

`bento-imports.odin` does not contain imports for linux currently, only for windows.

Building requires having `bento.lib` and `shokado.lib` in `bento/lib` folder

```shell
odin build src -out:gpu-bento.exe -debug
```
