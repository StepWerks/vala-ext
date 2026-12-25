# The tests compile with the valac built here, from its own tree, so they run before
# `install`. Each program runs natively, against the system's GLib.
tree = meson.project_build_root() / 'vala' / 'src'
built_valac = [tree / 'compiler' / 'valac', '--vapidir', tree / 'vapi']

glib = [dependency('glib-2.0'), dependency('gobject-2.0')]

programs = {
  'labels': files('labels.vala'),
  'partial': files('partial.vala', 'partial-part.vala'),
  'extensions': files('extensions.vala'),
}
foreach name, sources : programs
  outputs = []
  foreach s : sources
    outputs += fs.name(s).replace('.vala', '.c')
  endforeach
  c = custom_target(name + '-c',
    input: sources,
    output: outputs,
    depends: vala_ext,
    command: built_valac + ['--ccode', '-d', '@OUTDIR@', '@INPUT@'],
  )
  test(name, executable(name, c, dependencies: glib, c_args: ['-w']))
endforeach

# Reading a GIR file needs GLib's, which Debian and Ubuntu keep in a directory per architecture.
test('gir-directories', find_program('sh'),
  args: ['-c', '"$@"', 'sh', tree / 'vapigen' / 'vapigen', '--vapidir', tree / 'vapi',
         '--library', 'sample', '-d', meson.current_build_dir(), files('Sample-1.0.gir')],
)

# The finders of a record, which only an editor has declared: see 05-editor-finders.patch.
finders = built_valac + ['--ccode', '-d', meson.current_build_dir() / 'finders', files('finders.vala')]
test('finders-editor', find_program('sh'), args: ['-c', 'VALA_EXT_EDITOR=1 "$@"', 'sh'] + finders)
test('finders-compiler', find_program('sh'), args: ['-c', '"$@"', 'sh'] + finders, should_fail: true)

# Each must fail to compile, for the reason on its first line.
errors = [
  'label-default-not-last', 'label-unknown',
  'extension-not-static', 'extension-this-not-first', 'extension-ref-this',
  'extension-ambiguous', 'extension-not-in-scope',
  'extension-block-in-class', 'extension-block-field', 'extension-block-static',
  'partial-mixed', 'partial-access-conflict', 'partial-abstract-new',
]
foreach name : errors
  test('error-' + name, find_program('sh'),
    args: ['-c', '"$@"', 'sh'] + built_valac + ['--ccode', '-d', meson.current_build_dir() / 'errors',
           files('errors' / name + '.vala')],
    should_fail: true,
  )
endforeach
