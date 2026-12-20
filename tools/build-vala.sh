#!/bin/sh
# build-vala.sh version=VERSION source=[SOURCE] WORKDIR PREFIX STAMP PATCH...
# Gets Vala into WORKDIR/src, applies the patches in order, then configures and builds it.
# VERSION "latest" is the newest stable release on download.gnome.org (stable releases have
# an even minor version). Everything is redone from a clean tree, so a changed patch is never
# applied twice.
set -e
version=${1#version=} source=${2#source=} work=$3 prefix=$4 stamp=$5
shift 5
tree="$work/src"
rm -rf "$tree"
mkdir -p "$work"
if [ -z "$source" ]; then
  if [ "$version" = latest ]; then
    version=$(curl -fsSL https://download.gnome.org/sources/vala/cache.json |
      grep -o '/vala-[0-9]*\.[0-9]*\.[0-9]*\.tar\.xz"' |
      sed 's|^/vala-||; s|\.tar\.xz"$||' |
      awk -F. '$2 % 2 == 0' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)
    [ -n "$version" ] || { echo "could not find the latest Vala on download.gnome.org" >&2; exit 1; }
  fi
  echo "vala-ext: building on Vala $version"
  source="$work/vala-$version.tar.xz"
  [ -f "$source" ] || curl -fL -o "$source" \
    "https://download.gnome.org/sources/vala/${version%.*}/vala-$version.tar.xz"
fi
if [ -d "$source" ]; then
  cp -R "$source" "$tree"
else
  mkdir "$tree"
  tar -xf "$source" -C "$tree" --strip-components 1
fi
for p in "$@"; do
  patch -d "$tree" -p1 < "$p" || {
    echo "vala-ext: $(basename "$p") does not apply to this Vala; set -Dvala_version to one it was made for" >&2
    exit 1
  }
done
cd "$tree"
# Homebrew's GIR directory is not found by configure on its own.
if [ -z "$GI_GIRDIR" ] && [ -d /opt/homebrew/share/gir-1.0 ]; then
  export GI_GIRDIR=/opt/homebrew/share/gir-1.0
fi
# Debian and Ubuntu keep the GIR files that differ between architectures, GLib's among them,
# in a directory of their own. src/04-gir-directories.patch lets GI_GIRDIR name both.
if [ -z "$GI_GIRDIR" ]; then
  arch=$(${CC:-cc} -print-multiarch 2>/dev/null || true)
  girdir=$(pkg-config --variable=girdir gobject-introspection-1.0 || true)
  if [ -n "$girdir" ] && [ -n "$arch" ] && [ -d "/usr/lib/$arch/gir-1.0" ]; then
    export GI_GIRDIR="$girdir:/usr/lib/$arch/gir-1.0"
  fi
fi
./configure --disable-valadoc --prefix="$prefix"
make
touch "$stamp"
