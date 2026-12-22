# 🏁 OpenCMR2 para PortMaster

![Portada de OpenCMR2](screenshots/cover.png)

¡Colin McRae Rally 2.0 nativo en la RG! El clásico de Codemasters del año 2000, corriendo sin emulador gracias a la descompilación del proyecto [OpenCMR2](https://github.com/pablocpas/OpenCMR2): en **español**, con mando, vídeos, sonido y el multijugador LAN del original. Port no oficial **v1.6 BYOF** para consolas con PortMaster (Knulli / ROCKNIX): **el zip no trae el juego**, necesitas tu copia PC original.

## 🖼️ Capturas en partida

|  |  |
| :---: | :---: |
| <a href="screenshots/gameplay.png"><img src="screenshots/gameplay.png" width="380" alt="Gameplay: Focus WRC en tramo de tierra con HUD de tiempos"></a><br>Gameplay (pack v1.6) | <a href="screenshots/screenshot-1.png"><img src="screenshots/screenshot-1.png" width="380" alt="Tramo de bosque con HUD de tiempos y notas"></a><br>Tramo de bosque |
| <a href="screenshots/screenshot-2.png"><img src="screenshots/screenshot-2.png" width="380" alt="Tramo de nieve al atardecer"></a><br>Nieve al atardecer | <a href="screenshots/screenshot-3.png"><img src="screenshots/screenshot-3.png" width="380" alt="Ford Focus WRC de McRae y Grist"></a><br>El Focus de McRae |

La captura de gameplay viene en el pack v1.6 del port; las otras tres son del juego original de Codemasters (vía Gameverse, Intensive Gaming Diary y Traxion) y la portada de arriba es el artwork del paquete.

## ✨ Qué trae

- 🇪🇸 **Español** (idioma de tu instalación; config semilla `language = Spanish`)
- 🎮 **Mando completo** remapeable en el juego, con etiquetas Nintendo
- ✅ **BYOF:** aporta tu instalación PC original (~700 MB); sin datos del juego en el zip ni en este repo
- ✅ Confirmado en **RG40XX H/Knulli**: vídeos, menús, imagen, sonido y controles (2026-12-22)
- 🔧 Técnica: binario aarch64 nativo con SDL3 propio (mando por evdev, audio ALSA) y el renderer parcheado de OpenGL 3.3 a **GLES 3.0** sobre el EGL fbdev de la Mali, shaders a GLSL ES 3.00. Sin gl4es, sin Weston, sin box64

## 📥 Instalación

1. Descarga `opencmr2-v1.6.zip` de la [release v1.6](https://github.com/Smok8/opencmr2-portmaster/releases/tag/v1.6) y cópialo a `ports/autoinstall` de la SD (Knulli: `/userdata/roms/ports/autoinstall`; ROCKNIX: `/roms/ports/autoinstall`). Abre PortMaster y se instala solo.
2. De tu copia PC original instalada, copia las carpetas sueltas a `ports/opencmr2/gamedata/`: `Game`, `FrontEnd`, `Sounds`, `CountrySpecific` y `SetupRep` (unos 700 MB según la edición).
3. Lanza **OpenCMR2** desde PortMaster y a correr tramos.

## 🎮 Controles

Remapeables en el juego (`controls.ini` en `savedata/`):

- **Cruceta / stick izquierdo:** menús y dirección
- **A:** confirmar y freno de mano
- **B:** volver y mirar atrás
- **Y:** cámara
- **RT / RB:** acelerar
- **LT / LB:** frenar
- **RB / LB:** subir / bajar marcha
- **Start:** pausa; en las pantallas de nombre hace de Intro/fin, y con la etiqueta de 3 letras completa **A** acepta
- **Select + Start:** salir

Botones según etiquetas Nintendo (revertir con `conf/no-swap-buttons`).

## 📚 Cómo se ha hecho

- [COMO-SE-HIZO.md](COMO-SE-HIZO.md) — build, parche GLES3/fbdev, SDL3 propio, cadena de fallos v1→v1.6 y pruebas
- [BUILD.md](BUILD.md) — resumen de build y empaquetado
- [ESTADO.md](ESTADO.md) — estado, hashes y qué queda sin probar
- [README-port.md](README-port.md) — readme del paquete tal cual va en el zip
- [docs/post-telegram.md](docs/post-telegram.md) — post del canal
- [`parches-codigo/`](parches-codigo/README.md) — parches completos v1.6: `0001` juego (GLES3/fbdev + controles + pantallas de nombre) y `0002` SDL3 (evdev en pads integrados)
- `package/` — lanzador y metadatos, sin binarios ni datos del juego

## ⚠️ Limitaciones honestas

- ROCKNIX sin probar en hardware; confirmado solo en RG40XX H/Knulli.
- El multijugador LAN es del juego original; no consta probado entre consolas.
- Sin los datos BYOF no arranca, y el log dice qué falta.
- Si falla, pasa `ports/opencmr2/log.txt` completo, con consola y firmware.

## 📄 Licencias

Código OpenCMR2 GPL-3.0 (licencia en `package/opencmr2/licenses/`), SDL3 zlib. Assets de Codemasters: nunca en el zip ni en este repo, BYOF con tu copia original. Port no oficial, sin afiliación con Codemasters ni con el proyecto OpenCMR2.

SHA-256 de `opencmr2-v1.6.zip`: `de669f445d00de6f9d6f157916c4281afbba60ed37a9819b711066f3cfd2306a`
