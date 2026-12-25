# vala-ext

vala-ext is a dialect of Vala: Vala with argument labels, partial classes and extension
methods. A plain Vala program compiles with it unchanged. Its
`valac` is Vala's, with the patches in `src/`, one per feature, applied in order: each builds on the ones before
it.

## Language Additions

### Argument labels

```vala
public class Canvas : Object {
    public void move (from: Point start, to: Point end) { ... }        // move_from_to
    public void add_shape (Shape s, color: string = "black") { ... }   // add_shape, add_shape_color
}

canvas.move (from: a, to: b);
canvas.add_shape (circle);                  // the label, and its default, can be left out
canvas.add_shape (circle, color: "red");
```

Swift-style labels go before the parameter's type and become part of the method's name, so
`move (from:, to:)` is `move_from_to`. Labelled parameters at the end of the list can have
default values. A call with a wrong label fails to compile.

### Partial classes

```vala
// Dog.vala
public partial class Dog : Animal {
    public override string sound () { return "woof"; }
}

// DogNaming.vala
partial class Dog : Named {
    public string name { owned get { return "rex"; } }
}
```

One class across several files, as in C#. Any part can hold the constructor; the parts'
modifiers, base class and interfaces are combined; and there is no "experimental" warning.

### Extension methods

```vala
namespace TextKit {
    public int word_count (this string s) { return s.split (" ").length; }
}

using TextKit;
println ("%d", "the quick fox".word_count ());
```

Methods added to a type you don't own, as in C#. They are found through the enclosing
namespaces and `using`, and a member of the type itself always wins. Libraries keep them in
the `.vapi` that `--vapi` writes, so callers use them the same way.

### Extension blocks

```vala
namespace TextKit {
    extension string {
        public string shout () { return up () + "!"; }   // `this` is the string
    }
}

println ("%s", "hi".shout ());
```

The same extension methods grouped by type, as in Swift or an Objective-C category. The body
is written as if it were inside the type: `this` is the receiver, and its members can be used
without it.

## Source Overview

| Patch | Feature |
|---|---|
| `01-argument-labels.patch` | Swift-style argument labels, with default values |
| `02-partial-classes.patch` | Partial classes that behave as in C# |
| `03-extension-methods.patch` | Extension methods as in C#, and `extension Type { }` blocks, kept in the bindings that `--vapi` writes |
| `04-gir-directories.patch` | More than one system directory for GIR files, as on Debian and Ubuntu, where GLib's are in `/usr/lib/<architecture>/gir-1.0` |
| `05-editor-finders.patch` | With `VALA_EXT_EDITOR=1`, which `tools/vala-language-server` sets, the finders (`find`, `find_all`...) that WTK's `wtk valac` writes for a `ServerKit.Record` subclass are declared, so that editors know them. Compiling is unchanged |

## Building

### Prerequisites

- **muon**, to set up the build from `meson.build`, and **ninja**, to run it
- **A C compiler and make**, for Vala's configure and make
- **GLib 2.48 or later**, with its headers, and **pkg-config**
- **flex** and **bison**
- **valac**: the patches change Vala's own `.vala` sources, so an installed Vala, of a recent release, has to compile the patched compiler
- **gobject-introspection**'s GIR files, which configure looks for
- **curl**, **tar** with xz support, and **patch**. curl is only needed when no
  `-Dvala_source` is given.

The build downloads the newest stable Vala release from download.gnome.org, applies the
patches and builds it with configure and make. For a particular release, give its version:
`make install VALA_VERSION=0.56.19`. If a patch does not apply to a release, the build stops
and says which.

### macOS

Install the prerequisites with Homebrew:

```sh
brew install muon ninja glib pkg-config flex bison vala gobject-introspection
```

### Debian and Ubuntu

Install the prerequisites:

```sh
sudo apt install muon-meson ninja-build build-essential libglib2.0-dev pkg-config flex bison valac gobject-introspection xz-utils patch curl
```

### Build and install

On either system:

```sh
make install
```

This builds as you and installs with `sudo`. `make` alone only builds.

To check the install, run:

```sh
valac --version
```

It should print the Vala version followed by `(vala-ext)`, such as `Vala 0.56.19 (vala-ext)`. If
it has no `(vala-ext)`, or `valac` is not found, the shell is finding another `valac` first,
such as the one from Ubuntu's `valac` package in `/usr/bin`. Check with `type -a valac`, then
put `/usr/local/bin` first on your PATH (for example in `~/.bashrc`) and open a new terminal:

```sh
export PATH=/usr/local/bin:$PATH
```

## Tests

The tests are in `tests/`, and compile with the `valac` this repository builds, before it is
installed:

```sh
make test
```

- `labels.vala`, `partial.vala` with `partial-part.vala`, and `extensions.vala` are programs
  that check the additions as they run, against the system's GLib.
- `Sample-1.0.gir` is turned into bindings, which needs GLib's own GIR files.
- Each file in `tests/errors/` must fail to compile, for the reason on its first line.

## Language server

vala-language-server parses with libvala, so it understands vala-ext once it loads
vala-ext's library. `tools/vala-language-server` is a wrapper that runs
Homebrew's server with `~/.local/lib` first in `DYLD_LIBRARY_PATH`; copy it to
`~/.local/bin` and point the editor at it. vala-ext's libvala has to be the
same Vala version as Homebrew's: after `brew upgrade vala`, rebuild vala-ext with
`make clean install VALA_VERSION=<version>`, using the version `brew list --versions vala`
prints.
