#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/pixmaps/renpy7.png
export APPNAME=RenPy7
export DEPLOY_OPENGL=1
export DEPLOY_SDL=1
export DEPLOY_PULSE=1

SDK_ROOT=/usr/lib/renpy7
PLAT_DIR="${SDK_ROOT}/lib/py2-linux-${ARCH}"

if [ ! -d "$PLAT_DIR" ]; then
	>&2 echo "ERROR: Missing Ren'Py 7 platform directory: $PLAT_DIR"
	exit 1
fi

# Stage platform-agnostic SDK files in AppDir/share/renpy7 before quick-sharun
# (foreign-arch lib/py2-* templates are copied after quick-sharun so strip
# doesn't touch them).
mkdir -p ./AppDir/share/renpy7/lib ./AppDir/bin
for item in \
	LICENSE.txt \
	doc \
	gui \
	launcher \
	renpy \
	renpy.app \
	renpy.exe \
	renpy-32.exe \
	renpy.py \
	renpy.sh \
	sdk-fonts \
	the_question \
	tutorial
do
	if [ -e "${SDK_ROOT}/${item}" ]; then
		cp -a "${SDK_ROOT}/${item}" ./AppDir/share/renpy7/
	fi
done
cp -a "${SDK_ROOT}/lib/python2.7" ./AppDir/share/renpy7/lib/

# Launcher wrapper so AppDir/bin/renpy doesn't collide with the renpy/ Python package
cat <<'EOF' > ./AppDir/bin/renpy7
#!/bin/sh
HERE=$(dirname "$(readlink -f "$0")")
exec "$HERE/python" -EO "$HERE/../share/renpy7/renpy.py" "$@"
EOF
chmod +x ./AppDir/bin/renpy7

# Deploy native Ren'Py 7 binaries, librenpython.so, and runtime dlopen libs
quick-sharun \
	"${PLAT_DIR}/python" \
	"${PLAT_DIR}/pythonw" \
	"${PLAT_DIR}/zsync" \
	"${PLAT_DIR}/zsyncmake" \
	"${PLAT_DIR}/librenpython.so" \
	/usr/lib/libpulse-simple.so* \
	/usr/lib/libasound.so* \
	/usr/lib/libsamplerate.so* \
	/usr/lib/libXxf86vm.so*

# librenpython2 looks for <exedir>/lib/python2.7/site.pyo relative to argv[0]
ln -sfn ../share/renpy7/lib ./AppDir/bin/lib

# Stage cross-platform SDK distribution templates so "Build Distributions"
# works inside the Ren'Py 7 launcher.
for plat in "${SDK_ROOT}"/lib/py2-*; do
	[ -d "$plat" ] || continue
	cp -a "$plat" ./AppDir/share/renpy7/lib/
done

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Smoke-test the produced AppImage (shared library check + Ren'Py 7 Python 2.7 boot check)
quick-sharun --simple-test ./dist/*.AppImage
APPIMAGE_EXTRACT_AND_RUN=1 ./dist/*.AppImage --version
