# SE PUEDE PUBLICAR — OpenCMR2 v1.6 (2026-12-22)

![OpenCMR2](cover-azul-opencmr2.png)

![Captura de gameplay Colin McRae Rally 2.0](captura-gameplay-opencmr2.png)

🏁 **OpenCMR2 v1.6 (BYOF)** — ¡Colin McRae Rally 2.0 nativo en la RG!

El clásico de Codemasters del año 2000, corriendo sin emulador gracias
a la descompilación del proyecto OpenCMR2: en **español**, con mando,
vídeos, sonido y **multijugador LAN** entre consolas. Un regalo de
Navidad como Dios manda. 🎄

📦 **Instalación**
1. Copia `opencmr2-v1.6.zip` a la carpeta **autoinstall** de PortMaster.
2. De tu copia PC original instalada, copia las carpetas sueltas a
   `ports/opencmr2/gamedata/`: `Game`, `FrontEnd`, `Sounds`,
   `CountrySpecific` y `SetupRep` (unos 700 MB según la edición).
3. Lanza **OpenCMR2** desde PortMaster y a correr tramos.

🎮 **Controles** (remapeables en el juego)
Cruceta/stick izquierdo: menús y dirección · **A** confirmar y freno de
mano · **B** volver y mirar atrás · **Y** cámara · **RT/RB** acelerar ·
**LT/LB** frenar · **RB/LB** subir/bajar marcha · **Start** pausa ·
Select+Start salir.
En las pantallas de nombre, **Start** hace de Intro/fin y, con la
etiqueta de 3 letras completa, **A** acepta.

🔧 **Técnica:** binario aarch64 nativo con SDL3 propio (mando por evdev,
audio ALSA) y el renderer parcheado de OpenGL 3.3 a **GLES 3.0** sobre el
EGL fbdev de la Mali, shaders a GLSL ES 3.00. Sin gl4es, sin Weston, sin
box64: el juego de 2000 tal cual, en tu bolsillo.

⚠️ BYOF: no incluye datos del juego; el código es GPL-3.0 y los assets
los pones tú de tu copia original. Probado en RG40XX H con Knulli;
ROCKNIX sin probar. Si algo falla, pasa `ports/opencmr2/log.txt` completo.

Proyecto original: https://github.com/pablocpas/OpenCMR2
SHA-256 del zip completo: `cb518412c7f781d75fa8ae8c180e0a80cff47ecc0e8c81af059cc4f7b26cc7ee`
