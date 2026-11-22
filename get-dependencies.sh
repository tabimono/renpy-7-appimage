#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	alsa-lib \
	alsa-plugins \
	bzip2 \
	ca-certificates \
	curl \
	dbus \
	libglvnd \
	libpulse \
	libsamplerate \
	libx11 \
	libxcursor \
	libxext \
	libxfixes \
	libxi \
	libxinerama \
	libxkbcommon \
	libxrandr \
	libxss \
	libxxf86vm \
	mesa \
	systemd-libs \
	wayland

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano libdecor-mini

echo "Resolving Ren'Py 7 SDK release..."
echo "---------------------------------------------------------------"
if [ -n "${RENPY_VERSION:-}" ]; then
	RENPY_VER="$RENPY_VERSION"
else
	RENPY_VER=$(curl -fsSL "https://www.renpy.org/dl/" \
		| grep -oE 'href="7\.[0-9]+\.[0-9]+/"' \
		| sed 's/^href="//; s|/"$||' \
		| sort -V \
		| tail -n 1)
fi

if [ -z "$RENPY_VER" ]; then
	>&2 echo "ERROR: Could not determine Ren'Py 7 version from https://www.renpy.org/dl/"
	exit 1
fi

case "$ARCH" in
	x86_64)
		TARBALL="renpy-${RENPY_VER}-sdk.tar.bz2"
		SDK_DIR="renpy-${RENPY_VER}-sdk"
		;;
	aarch64)
		TARBALL="renpy-${RENPY_VER}-sdkarm.tar.bz2"
		SDK_DIR="renpy-${RENPY_VER}-sdkarm"
		;;
	*)
		>&2 echo "ERROR: Unsupported architecture: $ARCH"
		exit 1
		;;
esac

BASE_URL="https://www.renpy.org/dl/${RENPY_VER}"
WORK_DIR="/tmp/renpy7-download"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"

echo "Downloading ${TARBALL} (Ren'Py ${RENPY_VER} for ${ARCH})..."
curl -fL --retry 3 --retry-delay 5 -o "${WORK_DIR}/${TARBALL}" "${BASE_URL}/${TARBALL}"

if curl -fsSL --retry 3 -o "${WORK_DIR}/checksums.txt" "${BASE_URL}/checksums.txt"; then
	EXPECTED_SHA256=$(awk -v f="$TARBALL" '$2 == f && length($1) == 64 { print $1; exit }' "${WORK_DIR}/checksums.txt")
	if [ -n "$EXPECTED_SHA256" ]; then
		echo "Verifying SHA256 checksum for ${TARBALL}..."
		echo "${EXPECTED_SHA256}  ${WORK_DIR}/${TARBALL}" | sha256sum -c -
	fi
fi

echo "Extracting Ren'Py 7 SDK to /usr/lib/renpy7..."
rm -rf /usr/lib/renpy7
mkdir -p /usr/lib/renpy7
tar -xjf "${WORK_DIR}/${TARBALL}" -C /usr/lib/renpy7 --strip-components=1

rm -rf "$WORK_DIR"

# Remove updater metadata (AppImage handles updates via self-updater/zsync)
rm -rf /usr/lib/renpy7/update

# Extract full build version (e.g. 7.8.7.25031702) for AppImage metadata & release tag
FULL_VERSION=$(sed -n "s/^version *= *u\?['\"]\([^'\"]*\)['\"].*/\1/p" /usr/lib/renpy7/renpy/vc_version.py | head -n 1 || true)
if [ -z "$FULL_VERSION" ]; then
	FULL_VERSION="$RENPY_VER"
fi
echo "$FULL_VERSION" > ~/version
echo "Resolved Ren'Py 7 version: $(cat ~/version)"

# Install icon to standard system path for quick-sharun
mkdir -p /usr/share/pixmaps
cp -v /usr/lib/renpy7/launcher/game/images/window-icon.png /usr/share/pixmaps/renpy7.png
