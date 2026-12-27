# ftlc-objc

Objective-C / Objective-C++ frontend (`objc2ftlc`), Mach-O dyld import binder + in-process ad-hoc codesigner (`ftlc-bind`), and Apple framework headers built on top of [FTLC](https://rysana.com/ftlc) (`0.4.26`, `a64-macos`) with zero Clang.

## Architecture

```
[.m / .mm]
   │
   ▼
1. Frontend   objc2ftlc       Obj-C/Obj-C++ lexer + parser + C++23 lowerer
   │
   ▼
2. Runtime    ftlc_objc.hpp   libobjc bridge + Apple framework headers (include/fw/)
   │
   ▼
3. Compiler   ftlc 0.4.26     native arm64 Mach-O codegen
   │
   ▼
4. Binder     ftlc-bind       LC_LOAD_DYLIB / LC_DYLD_INFO_ONLY bind opcodes + SHA-256 ad-hoc codesign + entitlements
   │
   ▼
[Signed arm64 Binary]
```

## Build & verify

Requires `ftlc` (`0.4.26+`, `a64-macos`) on `PATH`:

```sh
make -j test
```

Builds `build/ftlc-bind`, `build/objc2ftlc`, `build/hello_objc`, `build/hello_m` (compiled end-to-end from `examples/hello.m`), and `build/mkfont`, verifies strict `codesign` signatures, and runs the binaries.

### Transpile & compile `.m` / `.mm`

```sh
./build/objc2ftlc -o build/app.cpp path/to/app.m
ftlc -Os -Iinclude build/app.cpp -o build/app
./build/ftlc-bind build/app
./build/app
```

## Layout

- `src/objc2ftlc.cpp` — Objective-C / Objective-C++ transpiler to FTLC C++
- `src/ftlc_bind.cpp`, `include/ftlc_bind.hpp` — Mach-O dyld binder (`FTLC_IMPORT_SLOT`, `FTLC_FW_FN`, `FTLC_FW_DATA`, `FTLC_NATIVE_PTR`) and in-process ad-hoc codesigner (`--entitlements`)
- `include/ftlc_objc.hpp` — `libobjc` runtime bridge (`objc_getClass`, `sel_registerName`, `objc_msgSend`, autorelease pools)
- `include/fw/` — direct framework bindings (`CoreFoundation`, `CoreGraphics`, `CoreText`, `Foundation`, `ImageIO`, `Virtualization`)
- `examples/` — `hello.m` (E2E `.m` compile), `hello_objc.cpp`, `mkfont.cpp` (CoreText bitmap font generator)
