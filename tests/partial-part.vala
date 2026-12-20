// The other parts of the classes in partial.vala.

public partial class Thing {
    private int other = 1;
    public int count { get; set; }
    public string made_by = "";
    public signal void poked (int n);

    public Thing () {
        made_by = "constructor";
    }

    public string all () {
        changed ();         // a signal of the other part
        poked (2);          // a signal of this part
        title = "set";      // a property of the other part
        count = 3;          // a property of this part
        return @"$(secret + other) $(base.hello ()) $title $count";
    }
}

// Outside the class, in another file than the one that declares `changed'.
string emit_from_other_file (Thing thing) {
    string result = "";
    ulong changed_id = thing.changed.connect (() => result += "changed ");
    ulong poked_id = thing.poked.connect ((n) => result += @"poked $n");
    thing.changed ();
    thing.poked (5);
    thing.disconnect (changed_id);
    thing.disconnect (poked_id);
    return result;
}

public partial class Box<T> {
    public string describe () {
        return @"box of $((string) item)";
    }
}

namespace Geometry {
    public partial class Square {
        public override double area () {
            return side * side;
        }
    }
}
