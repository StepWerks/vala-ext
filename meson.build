# vala-ext: Vala 0.56.19 with the patches in src/, applied in order.
#
#   muon setup build && ninja -C build && muon -C build install
#
# Vala 0.56 builds with autotools, so this unpacks it, patches it and runs configure and
# make in the build directory. Give an unpacked Vala or its tarball with -Dvala_source=...;
# without one, the tarball is downloaded from download.gnome.org.
project('vala-ext', 'c', version: '0.56.19', license: 'LGPL-2.1-or-later')

patches = files(
  'src/01-argument-labels.patch',
  'src/02-partial-classes.patch',
  'src/03-extension-methods.patch',
)

fs = import('fs')
sh = find_program('sh')
build_vala = files('tools/build-vala.sh')

vala_ext = custom_target('vala-ext',
  input: patches,
  output: 'vala-ext.stamp',
  depend_files: build_vala,
  command: [
    sh, build_vala,
    meson.project_version(),
    'source=' + get_option('vala_source'),
    meson.current_build_dir() / 'vala',
    get_option('prefix'),
    '@OUTPUT@',
    '@INPUT@',
  ],
  build_by_default: true,
)

# make install, into the prefix configure was given.
meson.add_install_script(sh, '-c', 'make -C "$1" install', 'sh', meson.current_build_dir() / 'vala' / 'vala-' + meson.project_version())

subdir('tests')

if build_machine.system() == 'darwin'
  install_data('tools/vala-language-server', install_dir: get_option('bindir'), install_mode: 'rwxr-xr-x')
endif
