# vala-ext

vala-ext is a dialect of Vala: Vala with argument labels, partial classes and extension
methods. A plain Vala program compiles with it unchanged. Its
`valac` is Vala's, with the patches in `src/`, one per feature, made against Vala 0.56.19. Apply them
in order: each builds on the ones before it.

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

## Building

### Prerequisites

- **muon**, to set up the build from `meson.build`, and **ninja**, to run it
- **A C compiler and make**, for Vala's configure and make
- **GLib 2.48 or later**, with its headers, and **pkg-config**
- **flex** and **bison**
- **valac**: the patches change Vala's own `.vala` sources, so an installed Vala, preferably
  0.56.x, has to compile the patched compiler
- **gobject-introspection**'s GIR files, which configure looks for
- **curl**, **tar** with xz support, and **patch**. curl is only needed when no
  `-Dvala_source` is given.

The build downloads Vala 0.56.19, the version the patches are made against,
applies them and builds it with configure and make.

### macOS

Install the prerequisites with Homebrew:

```sh
brew install muon ninja glib pkg-config flex bison vala gobject-introspection
```

Then build and install:

```sh
muon setup build
ninja -C build
sudo muon -C build install
```

### Debian and Ubuntu

Install the prerequisites:

```sh
sudo apt install muon-meson ninja-build build-essential libglib2.0-dev pkg-config flex bison valac gobject-introspection xz-utils patch curl
```

Then build and install. The muon command here is `muon-meson`:

```sh
muon-meson setup build
ninja -C build
sudo muon-meson -C build install
```

### By hand

```sh
cd vala-0.56.19
for p in .../vala-ext/src/0*.patch; do patch -p1 < "$p"; done
```

On macOS with Homebrew, configure cannot find the GIR directory by itself:

```sh
GI_GIRDIR=/opt/homebrew/share/gir-1.0 ./configure --disable-valadoc --prefix=$HOME/.local && make && make install
```


## Tests

They are in WTK's `tests/vala-lang` (not in this repository), and run with the others (`muon -C build test`) when
the `valac` found is vala-ext: WTK's `meson.build` first tries to compile a label, and
leaves them and UIKit out with a warning if it cannot. `tests/uikit` also tests bindings that
vala-ext wrote: it uses UIKit only through them.

- `labels.vala`, `partial.vala` with `partial-part.vala`, and `extensions.vala` run on
  each version of WTK, natively, and against the real GLib.
- Each file in `errors/` must fail to compile, for the reason on its first line.

## Language server

vala-language-server parses with libvala, so it understands vala-ext once it loads
vala-ext's library. `tools/vala-language-server` is a wrapper that runs
Homebrew's server with `~/.local/lib` first in `DYLD_LIBRARY_PATH`; copy it to
`~/.local/bin` and point the editor at it. vala-ext's libvala has to be the
same Vala version as Homebrew's (0.56.19 now): rebuild the patch after
`brew upgrade vala`.
