#!/bin/sh
# build-vala.sh VERSION source=[SOURCE] WORKDIR PREFIX STAMP PATCH...
# Copies or unpacks Vala into WORKDIR, applies the patches in order, then configures and
# builds it. Everything is redone from a clean tree, so a changed patch is never applied twice.
set -e
version=$1 source=${2#source=} work=$3 prefix=$4 stamp=$5
shift 5
tree="$work/vala-$version"
rm -rf "$tree"
mkdir -p "$work"
if [ -z "$source" ]; then
  source="$work/vala-$version.tar.xz"
  [ -f "$source" ] || curl -fL -o "$source" \
    "https://download.gnome.org/sources/vala/${version%.*}/vala-$version.tar.xz"
fi
if [ -d "$source" ]; then
  cp -R "$source" "$tree"
else
  tar -xf "$source" -C "$work"
fi
for p in "$@"; do
  patch -d "$tree" -p1 < "$p"
done
cd "$tree"
# Homebrew's GIR directory is not found by configure on its own.
if [ -z "$GI_GIRDIR" ] && [ -d /opt/homebrew/share/gir-1.0 ]; then
  export GI_GIRDIR=/opt/homebrew/share/gir-1.0
fi
./configure --disable-valadoc --prefix="$prefix"
make
touch "$stamp"
