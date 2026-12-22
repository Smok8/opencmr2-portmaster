#!/bin/bash
# OpenCMR2 v1.6 BYOF para PortMaster (aarch64).
# Colin McRae Rally 2.0 nativo (descompilación), en español.
# Técnica: SDL3 propio (dummy video + gamepad evdev + ALSA) y renderer
# parcheado de OpenGL 3.3 a GLES 3.0 sobre EGL fbdev de la Mali.
# Datos BYOF: copia tu instalación PC original en opencmr2/gamedata/
# (carpetas Game, FrontEnd, Sounds, CountrySpecific y SetupRep).
# Select+Start salir (gptokeyb). Licencia código GPL-3.0.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/opencmr2
mkdir -p "$GAMEDIR/conf" "$GAMEDIR/savedata" "$GAMEDIR/gamedata"
cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== OpenCMR2 v1.6 BYOF GLES3 fbdev ==="
echo "CFW_NAME=$CFW_NAME directory=$directory DISPLAY=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"
ls -la "$GAMEDIR/gamedata" 2>/dev/null | head -20

missing=""
for f in "Game/Bigfiles/common.bfl" "FrontEnd/common.bfl" "Sounds/surface.bfl"; do
  # nombres sin distinguir mayúsculas en la copia del usuario
  found=$(find "$GAMEDIR/gamedata" -ipath "*/$f" -size +0c 2>/dev/null | head -1)
  [ -z "$found" ] && missing="$missing $f"
done
for d in CountrySpecific SetupRep; do
  found=$(find "$GAMEDIR/gamedata" -maxdepth 2 -iname "$d" -type d 2>/dev/null | head -1)
  [ -z "$found" ] && missing="$missing $d/"
done
if [ -n "$missing" ]; then
  echo "FALTAN DATOS:$missing"
  echo "Copia tu instalación PC original de Colin McRae Rally 2.0 en ports/opencmr2/gamedata/"
  echo "(carpetas Game, FrontEnd, Sounds, CountrySpecific y SetupRep, sueltas)."
  sleep 5
  exit 1
fi

export LD_LIBRARY_PATH="$GAMEDIR/libs.aarch64:$LD_LIBRARY_PATH"
export HOME="$GAMEDIR/conf"
export LANG="es_ES.UTF-8" LC_ALL="es_ES.UTF-8" LANGUAGE="es"
export SDL_VIDEODRIVER=dummy
export SDL_AUDIODRIVER=alsa
export OPENCMR2_PANEL_WIDTH="${DISPLAY_WIDTH:-640}"
export OPENCMR2_PANEL_HEIGHT="${DISPLAY_HEIGHT:-480}"
export OPENCMR2_DATA="$GAMEDIR/gamedata"
SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:-$sdl_controllerconfig}"
export SDL_GAMECONTROLLERCONFIG
# Botones según etiquetas Nintendo: el mapping de PortMaster es posicional
# (a=abajo/etiqueta B, b=derecha/etiqueta A, x=izquierda/etiqueta Y,
# y=arriba/etiqueta X), así que se intercambian a<->b y x<->y para que
# confirmar caiga en la A marcada. Revertir con conf/no-swap-buttons.
# (El desplazamiento de v1.3/v1.4 no era esto: SDL3 numeraba los botones
# evdev distinto que SDL2 y el mapping caía 3 botones corrido; v1.5 lo
# corrige en el SDL3 propio.)
if [ ! -f "$GAMEDIR/conf/no-swap-buttons" ]; then
  SDL_GAMECONTROLLERCONFIG=$(echo "$SDL_GAMECONTROLLERCONFIG" | sed -e 's/,a:/,A_SWAP:/;s/,b:/,a:/;s/,A_SWAP:/,b:/;s/,x:/,X_SWAP:/;s/,y:/,x:/;s/,X_SWAP:/,y:/')
  export SDL_GAMECONTROLLERCONFIG
fi
export SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1
echo "panel=${OPENCMR2_PANEL_WIDTH}x${OPENCMR2_PANEL_HEIGHT} SDL_VIDEODRIVER=$SDL_VIDEODRIVER"
echo "SDL_GAMECONTROLLERCONFIG=$SDL_GAMECONTROLLERCONFIG"
echo "--- /dev/input ---"; ls -la /dev/input 2>/dev/null
echo "--- dispositivos de entrada ---"; grep -E "^N: Name=|^H: Handlers=|^B: " /proc/bus/input/devices 2>/dev/null

# Config semilla: español, renderer GL (GLES3 en este build), sin atajo de menú.
if [ ! -f "$GAMEDIR/savedata/opencmr2.ini" ]; then
  cat > "$GAMEDIR/savedata/opencmr2.ini" <<'EOF'
[install]
language = Spanish
sku = EUROPE
menu_shortcut = 0

[video]
fullscreen = 1
graphics_api = opengl
vsync = 1
smooth_scaling = 1
anisotropy = 1
EOF
fi

# v1.5: apartar una vez el controls.ini guardado con los botones corridos
# de v1.3/v1.4 (remapeos hechos a ciegas taparían el perfil por defecto).
if [ -f "$GAMEDIR/savedata/controls.ini" ] && [ ! -f "$GAMEDIR/conf/controls-v15-reset" ]; then
  mv "$GAMEDIR/savedata/controls.ini" "$GAMEDIR/savedata/controls.ini.v14.bak"
  echo "controls.ini anterior apartado como controls.ini.v14.bak"
fi
touch "$GAMEDIR/conf/controls-v15-reset"
chmod +x "$GAMEDIR/opencmr2.aarch64" "$GAMEDIR"/libs.aarch64/*.so* 2>/dev/null
if [ ! -x "$GAMEDIR/opencmr2.aarch64" ]; then echo "ERROR: binario no ejecutable"; exit 1; fi

$GPTOKEYB "opencmr2.aarch64" &
pm_platform_helper "$GAMEDIR/opencmr2.aarch64" 2>/dev/null
./opencmr2.aarch64 --data "$GAMEDIR/gamedata" --user-dir "$GAMEDIR/savedata"
EXIT=$?
echo "OpenCMR2 exit code: $EXIT"
kill -9 $(pidof gptokeyb) 2>/dev/null
pm_finish 2>/dev/null
exit $EXIT
