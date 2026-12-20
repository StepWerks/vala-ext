// Partial classes (vala-ext, src/02-partial-classes.patch): one class written in
// several parts, here and in partial-part.vala. Needs vala-ext.

void check (string actual, string expected, int line = Log.LINE) {
    if (actual != expected)
        error ("line %d: expected \"%s\", got \"%s\"", line, expected, actual);
}

public class Base : Object {
    public virtual string hello () {
        return "base";
    }
}

// The base class and the access modifier need only be written once.
public partial class Thing : Base {
    private int secret = 7;
    public string title { get; set; default = "t"; }
    public signal void changed ();

    public override string hello () {
        return "thing";
    }
}

// abstract on one part makes the whole class abstract.
public abstract partial class Shape : Object {
    public abstract double area ();
}

// Type parameters are written on each part.
public partial class Box<T> : Object {
    public T item;
}

namespace Geometry {
    public partial class Square : Shape {
        public double side;
    }
}

void main () {
    var thing = new Thing ();
    string[] events = {};
    thing.changed.connect (() => events += "changed");
    thing.poked.connect ((n) => events += @"poked $n");
    thing.notify["title"].connect (() => events += "title");
    check (thing.all (), "8 base set 3");
    check (string.joinv (",", events), "changed,poked 2,title");
    check (thing.hello (), "thing");
    // The constructor is in the other part.
    check (thing.made_by, "constructor");

    // Signals of both parts, emitted outside the class in the other file.
    check (emit_from_other_file (thing), "changed poked 5");

    var box = new Box<string> ();
    box.item = "x";
    check (box.describe (), "box of x");

    Shape square = new Geometry.Square () { side = 3 };
    check (square.area ().to_string (), "9");
}
