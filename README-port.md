# OpenCMR2 v1.6 BYOF — PortMaster

Colin McRae Rally 2.0 nativo (proyecto OpenCMR2, descompilación) para
Anbernic RG aarch64 (Knulli/ROCKNIX), en español, con mando y LAN.
**Arranca en RG40XX H/Knulli** (v1.1, 2026-12-22: EGL/GLES 3.2, vídeos
y menús, imagen y sonido bien). Los botones salían corridos en v1.3/v1.4
(aceptaba X, luego L1): SDL3 numeraba los botones evdev distinto que SDL2
y el mapping de PortMaster caía 3 botones desplazado. La v1.5 corrige el
orden en el SDL3 propio y restaura el intercambio por etiquetas; confirmado en RG40XX H/Knulli el 2026-12-22: controles funcionando.
La v1.6 arregla la pantalla de nombre del conductor, que pedía Intro:
con la etiqueta de 3 letras completa, **A** acepta desde cualquier
posición, y **Start** hace de Intro en las dos pantallas de nombre
(etiqueta y nombre largo). Portada nueva tipo cover con captura real.

## Instalación

1. Copia el zip a la carpeta **autoinstall** de PortMaster.
2. De tu copia PC original instalada, copia las carpetas sueltas a
   `ports/opencmr2/gamedata/`:
   `Game`, `FrontEnd`, `Sounds`, `CountrySpecific` y `SetupRep`
   (unos 700 MB según la edición). Sin esos datos no arranca y el log
   dice qué falta.
3. Lanza **OpenCMR2** desde PortMaster.

No se incluyen datos del juego (BYOF): el código es GPL-3.0, los assets
son de Codemasters y los pones tú de tu copia.

## Controles

Mando nativo del juego (remapeable, `controls.ini` en `savedata/`):
cruceta/stick izquierdo menús y dirección, **A** confirmar y freno de
mano, **B** volver y mirar atrás, **Y** cámara, **LB/RB** bajar/subir
marcha, **LT** freno, **RT** acelerador, **Start** pausa (en pantallas de nombre, Intro/fin).
Select+Start sale al menú de PortMaster. Botones según etiquetas
Nintendo (revertir con `conf/no-swap-buttons`); acelerador RT o RB, freno LT o LB.

## Técnica en corto

SDL3 propio compilado aarch64 (video dummy, mando por evdev, audio ALSA)
y el renderer parcheado de OpenGL 3.3 a **GLES 3.0** sobre el EGL fbdev
de la Mali: shaders traducidos a GLSL ES 3.00 con SPIRV-Cross, sin
gl4es ni Weston. Detalle técnico en el repo de git.

## Si falla

Pasa `ports/opencmr2/log.txt` completo, con consola y firmware. El log
dice si faltan datos, si EGL/GLES3 creó contexto y qué extensión falta.
