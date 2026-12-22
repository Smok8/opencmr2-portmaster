# BUILD — OpenCMR2 PortMaster

Resumen; detalle y comandos exactos en `COMO-SE-HIZO.md`.
Upstream https://github.com/pablocpas/OpenCMR2 commit
c4c212636cd9f67e9ff5c30714880682ae39dd63, parches en `parches-codigo/`
(0001 juego: GLES3 fbdev + controles; 0002 SDL3: evdev), SDL3 propio
aarch64 mínimo (dummy video, evdev, ALSA) con clasificación evdev
relajada y orden de botones SDL2. Ver `parches-codigo/README.md`.
Cross-build clang aarch64, GLIBC máx 2.35. Empaquetado PortMaster:
cover/screenshot PNG 640×480 en raíz y carpeta, gameinfo.xml a
./opencmr2/cover.png, port.json versión 4 / exp:false, cero symlinks.

## v1.6

Mismo build que la v1.5 confirmada, con el arreglo de la pantalla de
nombre (A acepta con la etiqueta completa, Start = Intro) y portada
azul. Zip `opencmr2-v1.6.zip` SHA-256
`de669f445d00de6f9d6f157916c4281afbba60ed37a9819b711066f3cfd2306a`.
