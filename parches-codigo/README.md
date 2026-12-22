# OpenCMR2 PortMaster — parches de código (v1.6)

Parches completos y actuales del port, generados desde el árbol que
compiló la v1.6 confirmada en RG40XX H/Knulli. Sustituyen al antiguo
`opencmr2-gles3-fbdev.patch`, que solo traía la primera parte.

## 0001-opencmr2-portmaster-gles3-fbdev-controles.patch

Sobre OpenCMR2 (github.com/pablocpas/OpenCMR2) en el commit
`c4c212636cd9f67e9ff5c30714880682ae39dd63`
(«Sync game source with CMR2Decomp 18b24cc»). 6 archivos:

- `src/render/gfx_gl.cpp` — renderer OpenGL 3.3 → GLES 3.0 sobre EGL
  fbdev (Mali-G31), shaders GLSL ES 3.00, `glGetTexImage` vía
  FBO+`glReadPixels`, BGRA→RGBA con swap R/B, panel real en vez de
  escritorio ficticio 1024×768.
- `src/CMakeLists.txt` — renombre de varyings hasta location 6
  (el séptimo, `outEyePosition`/`inEyePosition`, no enlazaba en ES).
- `src/input/input_sdl.cpp` — init joystick/gamepad sin háptico si
  este falla (si no, SDL apaga el subsistema entero), log de
  enumeración y del mapping aplicado, eventos en segundo plano.
- `src/input/bindings.cpp` — acelerador RT o RB, freno LT o LB.
- `game/FrontendScreens.cpp` — pantallas de nombre sin Intro:
  etiqueta completa + A acepta, Start hace de Intro/fin.
- `src/platform/sys.cpp` — ajustes de plataforma del port.

Aplicar: `git apply 0001-*.patch` en la raíz del repo OpenCMR2.

## 0002-sdl3-evdev-pads-integrados.patch

Sobre SDL 3.4.18. 2 archivos:

- `src/core/linux/SDL_evdev_capabilities.c` — clasificación evdev sin
  libudev: cualquier eje absoluto (fuera de multitáctil) + botones ya
  es joystick; si el nombre del kernel contiene
  Controller/Gamepad/Joystick se acepta por nombre; rechazos logueados.
- `src/joystick/linux/SDL_sysjoystick.c` — botones evdev en orden
  ascendente de código, como SDL2. SDL3 stock pone
  `BTN_JOYSTICK..KEY_MAX` primero y ESC/volumen al final, corriendo
  cada botón 3 puestos en pads integrados RG frente al mapping de
  PortMaster (escrito para el orden SDL2).

Aplicar: `git apply 0002-*.patch` en la raíz del árbol SDL3.

Licencias: OpenCMR2 GPL-3.0, SDL3 zlib. Sin datos del juego (BYOF).
Detalle completo en [`../COMO-SE-HIZO.md`](../COMO-SE-HIZO.md).
