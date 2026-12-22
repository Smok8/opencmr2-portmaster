# OpenCMR2 — cómo se ha hecho (v1 → v1.6)

Spike de la noche del 2026-12-21: regalo de Navidad para un amigo de
Smok. **Sin probar en RG real** al entregar; host solo prueba que
compila, enlaza y empaqueta.

## Qué es y licencia

- OpenCMR2 (https://github.com/pablocpas/OpenCMR2), commit
  `c4c212636cd9f67e9ff5c30714880682ae39dd63` (2026-12-07), port nativo
  de Colin McRae Rally 2.0 desde la descompilación CMR2Decomp.
- Código GPL-3.0; sin assets. BYOF: instalación PC original del usuario
  (`Game`, `FrontEnd`, `Sounds`, `CountrySpecific`, `SetupRep`, ~700 MB)
  en `ports/opencmr2/gamedata/`. Español es idioma de instalación;
  config semilla `language = Spanish`, `sku = EUROPE`.
- No localizado en el catálogo oficial PortMaster el 2026-12-21
  (re-verificar antes de publicar).

## El problema

Dos rutas gráficas upstream: SDL_GPU (Vulkan/D3D12/Metal) u OpenGL 3.3
core con shaders GLSL 330. En Knulli/H700 no hay Vulkan útil, gl4es no
traduce contexto core 3.3, y SDL3 no tiene driver fbdev para la Mali
(solo dummy/offscreen/kmsdrm/x11/wayland). Un shim SDL3→SDL2 serían
414 símbolos SDL usados: descartado.

## La ruta elegida: GLES 3.0 + EGL fbdev

La Mali-G31 hace GLES 3.2, y el renderer GL de OpenCMR2 ya es casi
GLES3: UBO, VAO, samplers, FBO/blit, fence sync y MapBufferRange son
GLES 3.0. Parche completo y actual en
`parches-codigo/0001-opencmr2-portmaster-gles3-fbdev-controles.patch`
(6 archivos; esta sección detalla los 2 gráficos):

- `src/CMakeLists.txt`: SPIRV-Cross traduce los shaders a
  `--version 300 --es` (GLSL ES 3.00) en vez de GLSL 330; se conservan
  `--flip-vert-y --fixup-clipspace` y los renombres de varyings.
  Verificado en host: los tres shaders (fixed3d, fixedtl, fixed)
  generan ES 3.00 válido.
- `src/render/gfx_gl.cpp`:
  - Declaraciones GLES3/EGL mínimas propias (sin headers del sysroot);
    funciones cargadas con `eglGetProcAddress` y fallback
    `dlopen("libGLESv2.so.2")`.
  - Contexto EGL fbdev propio: `eglGetDisplay` + config RGBA8/GLES3 +
    `eglCreateWindowSurface` con `fbdev_window {width,height}` del
    panel (`OPENCMR2_PANEL_WIDTH/HEIGHT` desde el launcher), swap con
    `eglSwapBuffers`. Es el mismo mecanismo que gl4es usa con
    `LIBGL_FB=2` en la RG, ya probado en otros ports.
  - `glDepthRange`/`glClearDepth` → versiones `f`.
  - `glGetTexImage` (no existe en GLES) → FBO + `glReadPixels`.
  - `glDrawElementsBaseVertex` (extensión en ES) → offset de base en
    los `glVertexAttribPointer` + `glDrawElements`.
  - Ventana SDL dummy (eventos/mando), sin `SDL_WINDOW_OPENGL`;
    Present usa el tamaño del panel y no se salta por ventana oculta.
  - Quedan como riesgo en hardware: `GL_BGRA` en texturas/readback
    (EXT_texture_format_BGRA8888, habitual en Mali) y S3TC (el código
    ya comprueba la extensión y tiene fallback).

## SDL3 propio aarch64

Vendored por CMake (release-3.4.18), mínimo para la RG:
`SDL_UNIX_CONSOLE_BUILD=ON`, video dummy/offscreen, joystick linux
(evdev), audio ALSA compartido (dlopen de `libasound.so.2` del
firmware), sin X11/Wayland/KMSDRM/OpenGL/Vulkan/HIDAPI/D-Bus/render/
GPU/cámara/diálogos. Headers ALSA tomados del prefix arm64 de Warmux
(solo `include/alsa`, el resto del prefix contamina glibc).
Se empaqueta `libSDL3.so.0` en `libs.aarch64/` con su licencia zlib.

## Build

Host x86_64, clang 23 (`/usr/lib/llvm-23/bin/clang++`, el juego exige
clang con `-fms-extensions`), sysroot jammy de Witch Blast
(`work/toolchain-aarch64.cmake`: target aarch64, cortex-a53, lld).
Herramientas host: glslang 15.1 (deb `glslang-tools` extraído en
`work/tools/`) y SPIRV-Cross compilado para host desde el FetchContent
(el de dentro del build cruzado sale aarch64 y no se puede ejecutar:
`Exec format error`).

```bash
cmake -S src -B work/build2 \
  -DCMAKE_TOOLCHAIN_FILE=$PWD/work/toolchain-aarch64.cmake \
  -DCMAKE_BUILD_TYPE=Release -DOPENCMR2_BUILD_TESTS=OFF \
  -DOPENCMR2_VENDORED_SDL=ON \
  -DGLSLANG_VALIDATOR=$PWD/work/tools/root/usr/bin/glslang \
  -DSPIRV_CROSS_EXECUTABLE=$PWD/work/spirv-cross-host/spirv-cross \
  -DALSA_INCLUDE_DIR=$PWD/work/alsa-overlay/include \
  -DALSA_LIBRARY=$PWD/work/alsa-overlay/lib/libasound.so \
  -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_X11=OFF -DSDL_WAYLAND=OFF \
  -DSDL_KMSDRM=OFF -DSDL_OPENGL=OFF -DSDL_OPENGLES=OFF -DSDL_VULKAN=OFF \
  -DSDL_OSS=OFF -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_JACK=OFF \
  -DSDL_SNDIO=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=ON -DSDL_HIDAPI=OFF \
  -DSDL_LIBUDEV=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF -DSDL_RENDER=OFF \
  -DSDL_GPU=OFF -DSDL_CAMERA=OFF -DSDL_DIALOG=OFF -DSDL_TRAY=OFF
cmake --build work/build2 -j4
```

Resultado: `opencmr2` ELF aarch64 PIE 3,4 MB, NEEDED libSDL3/libstdc++/
libm/libgcc_s/libc; GLIBC máx 2.35, GLIBCXX máx 3.4.29 (firmware viejo
OK, sin runtime condicional). SDL3 2,3 MB, NEEDED libasound/libm/libc.

## Launcher

`OpenCMR2.sh`: patrón PortMaster (control.txt, get_controls),
preflight BYOF sin distinguir mayúsculas (`Game/Bigfiles/common.bfl`,
`FrontEnd/common.bfl`, `Sounds/surface.bfl`, `CountrySpecific/`,
`SetupRep/`) con mensaje claro y salida limpia si falta algo,
`SDL_VIDEODRIVER=dummy`, `SDL_AUDIODRIVER=alsa`, panel desde
`DISPLAY_WIDTH/HEIGHT`, config semilla en `savedata/opencmr2.ini`
(español, `graphics_api = opengl`, `menu_shortcut = 0`), gptokeyb para
Select+Start, log completo en `opencmr2/log.txt`.
Datos con `--data gamedata --user-dir savedata`.

## Verificado / sin probar

Verificado: build y enlace aarch64 completos, shaders ES 3.00
generados, `bash -n`, JSON/XML, layout simulado `ports/`, ejecutables
en el zip, cero symlinks, `port.json` versión 4/`exp:false`, cover
640×480 en raíz y carpeta.

Sin probar (solo la RG lo dice): contexto EGL fbdev GLES3 en la Mali
real, BGRA en texturas/readback, mando evdev con el mapping de la RG,
audio ALSA, vídeos Bink, rendimiento en tramo y LAN. Si cae, pedir
`log.txt` completo: el launcher y el renderer loguean EGL, versión
GLES, renderer y extensiones que falten.

## v1.1 (2026-12-22) — primer log RG de Smok

Log real RG40XX H/Knulli: datos BYOF detectados (carpetas en mayúsculas),
EGL 1.4 fbdev 640x480 y GLES 3.2 Mali-G31 OK, pero segfault (139) tras:

```
gfx: program: L0007 Fragment shader uses a varying inEyePosition that has not been declared in the vertex shader. (x2)
gfx: could not set 1024x768
```

Causa raíz: el CMake upstream renombra varyings por location solo
`RANGE 5` (0-5); la location 6 (`outEyePosition`/`inEyePosition`) quedaba
sin renombrar. En GLSL 330 de escritorio el enlace por location lo tapaba;
en GLSL ES 3.00 SPIRV-Cross quita `layout(location)` de los varyings y el
enlace es por nombre, así que ambos programas fallaban al enlazar,
`CreateDevice` devolvía false, `Gfx_SetVideoMode` FALSE y el juego
segfaulteaba al seguir. Arreglo: `RANGE 6`; generado verificado
(`varying6` en fixed3d/fixedtl/fixed).

Además, en la misma v1.1:
- SDL dummy reportaba escritorio 1024x768 y el juego pedía ese modo.
  `Sys_GetDesktopSize` ahora usa `OPENCMR2_PANEL_WIDTH/HEIGHT` del
  launcher: modo por defecto y lista de modos = panel (640x480).
- Subidas/readback `GL_BGRA` (extensión en GLES, con internalformat
  `GL_RGBA8` puede dar INVALID_OPERATION en Mali) pasan a `GL_RGBA`
  core con swap R/B en `ConvertLevel` (incl. bump y BC decodificado),
  `ReadTexture` y readback PBO. Era el siguiente fallo probable tras
  arreglar el shader; no llegó a verse en el log v1.

Verificado: rebuild aarch64 completo, `varying6` en los tres GLSL ES
generados, `bash -n`, `unzip -t`, ejecutables en zip, cero symlinks.
Sin probar aún en RG: si cae, `log.txt` completo de `ports/opencmr2/`.

## v1.2 (2026-12-22) — arrancó en RG, controles muertos

Log v1.1 de Smok (RG40XX H/Knulli): datos BYOF en mayúsculas
detectados, EGL 1.4 fbdev 640x480, GLES 3.2 Mali-G31, fuentes/iconos
vectorizados, vídeos Bink `cm.bik` e `Intro.bik` reproducidos, salida
limpia (exit 0). **Pero ninguna línea `controller:`**: SDL no enumeró
ningún mando, y por eso no respondía ningún botón. El mapping de
PortMaster sí llegaba en `SDL_GAMECONTROLLERCONFIG`.

Sospechosos y arreglo v1.2 (tres frentes, el log nuevo los separa):
1. `EnsureInit` ignoraba el resultado de
   `SDL_InitSubSystem(JOYSTICK|GAMEPAD|HAPTIC)`; si el init háptico
   falla, SDL apaga también el subsistema joystick entero
   (`quit_and_error` en SDL.c) y no se enumera nada. Ahora se loguea
   el error y se reintenta sin háptico; `ScanJoysticks` loguea
   cuántos joysticks enumera SDL cuando cambia el número.
2. Sin libudev, SDL3 clasifica el mando por capacidades evdev
   (`SDL_EVDEV_GuessDeviceClass`): exigía BTN_A/BTN_TRIGGER o ejes
   RX/RY/RZ junto a ABS_X/Y. Parche en el SDL3 vendored: ABS_X/Y más
   cualquier tecla/botón (EV_KEY) ya es gamepad (pads RG con stick
   derecho en ABS_Z/RZ o botones KEY_* quedaban fuera).
3. gptokeyb sin `.gptk` puede capturar el mando en exclusiva y dejar
   a SDL sin eventos: nuevo `opencmr2.gptk` vacío con
   `exclusive = false` (patrón Escape Goat), gptokeyb solo para
   Select+Start. Además `SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1`,
   intercambio a<->b/x<->y para etiquetas Nintendo (revertir con
   `conf/no-swap-buttons`) y el launcher loguea `/dev/input` y los
   nombres de `/proc/bus/input/devices`.

Controles por defecto del perfil gamepad upstream: stick izquierdo
dirección, RT acelerador, LT freno, A freno de mano/confirmar,
RB/LB subir/bajar marcha, Y cámara, B mirar atrás/volver,
Start o Select pausa, cruceta menús.

Verificado: rebuild aarch64 (juego + SDL3), `bash -n`, zip completo
y parche `unzip -t`, ejecutables en zip, cero symlinks, port.json
versión 4/`exp:false`. Sin confirmar aún en RG: si sigue sin mando,
el log v1.2 dirá si SDL enumera 0, si el init falló y qué
dispositivos ve el kernel.

## v1.3 (2026-12-22) — SDL enumeraba 0 mandos

Log v1.2 de Smok: el kernel sí ve el mando
(`Anbernic RG40XX-H Controller`, handlers `kbd js0 event1`,
`/dev/input/event0-2` + `js0` presentes, mapping de PortMaster en
`SDL_GAMECONTROLLERCONFIG`), el juego arranca (EGL/GLES 3.2, vídeos,
exit 0), pero `controllers: SDL enumerates 0 joystick(s)`. Es decir:
no era gptokeyb ni el háptico (arreglos v1.2); SDL3 descartaba el
dispositivo al enumerar. Sin libudev, el driver Linux escanea
`/dev/input/event*` y clasifica por capacidades evdev
(`SDL_EVDEV_GuessDeviceClass`), que exigía ABS_X+ABS_Y para ser
joystick; un pad integrado con ejes/hat en otros ABS quedaba fuera
sin dejar rastro en el log.

Arreglo v1.3, en el SDL3 propio:
1. `SDL_evdev_capabilities.c`: cualquier eje absoluto (fuera de los
   multitáctil ABS_MT_*) más EV_KEY, sin marcadores de ratón/táctil,
   ya clasifica como joystick.
2. `SDL_sysjoystick.c`: si aun así la clasificación rechaza un
   dispositivo cuyo nombre de kernel contiene Controller/Gamepad/
   Joystick, se acepta por nombre; todo rechazo y todo fallo de
   apertura se loguea con ruta, nombre y clase, para que el próximo
   log separe las causas sin adivinar.
3. El launcher loguea también las líneas `B:` de
   `/proc/bus/input/devices` (capacidades EV/ABS/KEY del kernel).

Verificado: rebuild aarch64 de SDL3+juego, `bash -n`, zip completo
y parche `unzip -t`, ejecutables en zip, cero symlinks, port.json
versión 4/`exp:false`. Sin confirmar aún en RG: si sigue sin mando,
el log v1.3 dirá qué candidatos rechazó SDL y con qué capacidades.

## v1.4 (2026-12-22): mando enumerado, sin gas en carrera

Log v1.3 de Smok: SDL enumera 1 joystick, `controller: Anbernic
RG40XX-H Controller (0001:0001), gamepad, 4 axes, 17 buttons, 1 hats,
rumble; GUID 1900041e010000000100000000010000; [gamepad]`. Cruceta y X
aceptaban en menús, imagen y sonido bien, pero en carrera no aceleraba.
El GUID real difiere del mapping de PortMaster solo en el CRC16
(bytes 2-3), que SDL3 limpia al casar mappings, así que el mapping sí
aplica. Sospechosos: el intercambio a<->b/x<->y del launcher (aceptaba
X, no A: el mapping de esta RG ya va por etiquetas), un `controls.ini`
guardado de versiones anteriores con perfil device/joystick (acelerador
en eje Y) y gatillos como botones b13/b14 que no disparan el eje
righttrigger/lefttrigger del perfil gamepad.

Arreglos v1.4: sin intercambio de botones por defecto (opt-in
`conf/swap-buttons`), el launcher aparta una vez el `controls.ini`
anterior como `controls.ini.v13.bak` (marcador `conf/controls-v14-reset`)
y el perfil gamepad por defecto liga acelerador a `righttrigger |
rightshoulder`, freno a `lefttrigger | leftshoulder` y dirección también
a cruceta. Recompilado solo el juego (bindings.cpp) con el build2
existente. Sin confirmar en RG: si sigue sin gas, pedir log completo y
qué botones responden en carrera.

## v1.5 (2026-12-22): botones corridos 3 puestos (SDL3 vs SDL2)

Logs v1.3/v1.4 de Smok: el mando se enumera como gamepad
(`Anbernic RG40XX-H Controller`, 4 ejes, 17 botones, 1 hat, GUID
`1900041e010000000100000000010000`, perfil `[gamepad]`), cruceta y stick
izquierdo mueven menús, imagen y sonido bien. Pero aceptar caía en la X
en v1.3 (con intercambio a<->b/x<->y, mapping `a:b3`) y en L1 en v1.4
(sin intercambio, `a:b4`); el resto de botones no hacía nada útil y en
la config salía configurado por mando. Es decir: el perfil gamepad del
repo es correcto (`menu_confirm = a`, acelerador `righttrigger |
rightshoulder` desde v1.4, en `src/input/bindings.cpp`), lo corrido era
el mapping.

Causa raíz, en el SDL3 vendored (`SDL_sysjoystick.c`, `ConfigJoystick`):
SDL3 numera los botones evdev poniendo primero los códigos
`BTN_JOYSTICK..KEY_MAX` y después los bajos, mientras SDL2 los numeraba
en orden ascendente de código. El pad integrado de la RG declara 17
códigos: `KEY_ESC` (1), volumen (114/115), `BTN_SOUTH..BTN_MODE`
(304-316) y uno más (354), según las líneas `B: KEY=` del log. El
mapping de PortMaster está escrito para el orden SDL2 (`b:b3,a:b4,
x:b5,y:b6,leftshoulder:b7,...`, con b0-b2 = ESC/volumen), así que en
SDL3 cada botón caía 3 puestos corrido: `a:b3` era el código 307
(etiqueta X, arriba) y `a:b4` el 308 (L1). Cuadra exacto con lo que
probó Smok en v1.3 y v1.4. Los ejes no se movían (orden ascendente
en ambos SDL), por eso cruceta y stick sí iban.

Arreglo v1.5:
1. SDL3 propio: botones en orden ascendente de código evdev, como SDL2.
   Los mandos que solo declaran códigos `BTN_*` quedan igual (su orden
   relativo no cambia); solo se corrigen pads integrados con teclas
   bajas tipo ESC/volumen, que es justo el caso PortMaster.
2. Launcher: vuelve el intercambio a<->b/x<->y por defecto, para que
   confirmar caiga en la A marcada (el mapping de PortMaster es
   posicional); revertir con `conf/no-swap-buttons`. Se retira el
   opt-in `conf/swap-buttons` de v1.4.
3. `controls.ini` anterior apartado una vez como `controls.ini.v14.bak`
   (marcador `conf/controls-v15-reset`), por si hubo remapeos a ciegas
   con los botones corridos.
4. El juego loguea el mapping gamepad realmente aplicado
   (`controller mapping: ...`), para separar mapping corrido de perfil
   equivocado en futuros logs.

Controles esperados: cruceta/stick izquierdo menús y dirección, A
confirmar y freno de mano, B volver y mirar atrás, Y cámara, LB/RB
bajar/subir marcha, LT freno, RT acelerador (también RB gas y LB freno
desde v1.4), Start pausa, Select+Start salir.

Verificado: rebuild aarch64 de SDL3 y juego, `bash -n`, zip completo y
parche `unzip -t`, ejecutables en zip, cero symlinks, port.json versión
4/`exp:false`. Sin confirmar aún en RG: si algún botón sigue corrido,
pedir log completo (traerá el mapping aplicado) y qué botón físico hace
qué.

## v1.5 final publicable (2026-12-22)

Smok confirmó en RG40XX H/Knulli: «valeee parece que yaa» — controles
funcionando con el orden evdev de SDL2 en el SDL3 propio. Zip final
completo v1.5 a autoinstall **sin** este COMO-SE-HIZO.md dentro (va solo
en el repo de git, petición de Smok), con portada nueva 640×480
entera (`portada-opencmr2.png`, también cover.png raíz y carpeta) y post
de Telegram SE PUEDE PUBLICAR. Binario y libSDL3 idénticos a la v1.5
probada; solo cambian portada, README/metadatos y la etiqueta
EXPERIMENTAL retirada del launcher. SHA-256 zip final:
`2d04935c453d876eca2884c9761a6af6535a3b4261e534479beccb104b3ed566`.
ROCKNIX sin probar.

## v1.6 (2026-12-22): pantalla de nombre pedía Intro

Fotos de Smok en RG: creando conductor, etiqueta de 3 letras «gab»
introducida con cruceta/A, pero el pie dice «pulsa Intro para confirmar»
y no hay Intro en el mando; en la página de controles «Aceptar» sale sin
asignación visible (menu_confirm no es acción remapeable de esa página).
En el código, A sobre la entrada «fin» (`_` en la fila
`uvwxyz. <_`, `FrontendProfile_PickNameCharacter`) ya aceptaba, pero con
la etiqueta completa A en cualquier otra posición solo daba sonido de
error y había que cazar «fin» con el cursor.

Arreglo v1.6 (recompilado solo el juego, `game/FrontendScreens.cpp`):
1. Etiqueta completa (3 letras) + A en cualquier posición salvo «borr»:
   acepta, como Intro.
2. En las dos pantallas de nombre (etiqueta y nombre largo/rename),
   **Start hace de Intro**: `FrontendMenu_UpdateAndSwitchActive` mueve el
   cursor a «fin» (fila 2, columna 9) y sintetiza el bit de confirmar
   0x10 cuando llega el bit de pausa (1<<INPUT_PAUSE). B sigue siendo
   volver; «borr» en pantalla borra letra.
3. Cover del juego: el azul original que Smok pasó tal cual
   (`cover-azul-opencmr2.png`, SHA-256
   `5444dc0ef21318d2987173e4d4571eb2d40fbb98b1f08b890e9096c6baf2f679`),
   sin tocar, en raíz del zip y en `opencmr2/cover.png`. No regenerarlo
   ni sustituirlo: Smok lo corrigió expresamente el 2026-12-22.

Controles de la foto, confirmados tal cual en la config del juego:
izquierda/derecha stick izquierdo o cruceta, acelerar RT/RB, frenar
LT/LB, freno de mano A, subir marcha RB, bajar LB, cámara Y, vista
atrás B, pausa Start/Select, aceptar A.

Verificado: rebuild aarch64, `bash -n`, JSON, `unzip -t` en completa y
parche v1.5→v1.6, ejecutables en zip, cero symlinks, sin COMO-SE-HIZO
en el zip jugable, cover exacto en raíz y carpeta (hash comprobado
contra el archivo de Smok), layout simulado `ports/`.
Smok confirmó el 2026-12-22 «los controles bien» y pidió el MD para
publicar solo con la versión final completa (sin mención del parche):
post **SE PUEDE PUBLICAR** v1.6. ROCKNIX sin probar; nada subido.
SHA-256 completa v1.6 a autoinstall:
`cb518412c7f781d75fa8ae8c180e0a80cff47ecc0e8c81af059cc4f7b26cc7ee`;
parche v1.5→v1.6 encima de `ports/` (existe, no va en el post):
`2a82f4d8ac23ad647c75f18941967490b82b8e3e600568aae581e62aa53d8cc5`.
