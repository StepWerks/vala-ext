// Extension methods (vala-ext, src/03-extension-methods.patch): methods added to a
// type from outside it, written as in C# or in an `extension Type { ... }' block.
// Needs vala-ext.

using Text;
using Shapes;
using Closures;

void check (string actual, string expected, int line = Log.LINE) {
    if (actual != expected)
        error ("line %d: expected \"%s\", got \"%s\"", line, expected, actual);
}

public interface Shape : Object {
    public abstract double area ();
}

public class Square : Object, Shape {
    public double side;

    public double area () {
        return side * side;
    }

    // A member of the type always wins over an extension of the same name.
    public string name () {
        return "square";
    }
}

public class Rectangle : Object {
    public double width;
    public double height;

    public Rectangle (double width, double height) {
        this.width = width;
        this.height = height;
    }

    public string describe () {
        return @"$width x $height";
    }
}

namespace Text {
    // As in C#: the first parameter is written `this Type name'.
    public int word_count (this string text) {
        int count = 0;
        foreach (unowned string word in text.split (" ")) {
            if (word != "")
                count++;
        }
        return count;
    }

    // Labels and default values, as for any method.
    public string pad (this string text, width: int = 6, fill: char = '.') {
        var result = new StringBuilder (text);
        while (result.len < width)
            result.append_c (fill);
        return result.str;
    }

    // Never called: string has a reverse () of its own.
    public string reverse (this string text) {
        return "extension";
    }

    // As in Swift: a block, whose methods are written as if inside the type.
    extension string {
        public string shout () {
            return up () + "!";             // this.up ()
        }

        public string twice () {
            return this + this;
        }

        public string loud_twice () {
            return this.shout ().twice ();  // other extensions, through this
        }
    }

    // A block for another type may use the same method names.
    extension int {
        public string twice () {
            return (this * 2).to_string ();
        }

        public bool is_even () {
            return this % 2 == 0;
        }
    }

    // Static methods of a class are found as well.
    public class Joins {
        public static string joined (this string[] parts, by: string = ",") {
            return string.joinv (by, parts);
        }
    }
}

namespace Shapes {
    public string name (this Shape shape) {
        return "shape";
    }

    // On an interface: for every class that implements it.
    extension Shape {
        public string summary () {
            return "area %g".printf (area ());
        }
    }

    // A class of this program, with labels, defaults and its own members.
    extension Rectangle {
        public double area () {
            return width * height;
        }

        public Rectangle scaled (by: double = 2) {
            return new Rectangle (width * by, height * by);
        }

        public string summary () {
            return describe () + @" = $(this.area ())";
        }
    }

    // Generic: a type argument of a single capital letter is a type parameter.
    extension GenericArray<T> {
        public unowned T? last_item () {
            return length > 0 ? this[length - 1] : null;
        }
    }

    public T? first_item<T> (this GenericArray<T> array) {
        return array.length > 0 ? array[0] : null;
    }

    // When several fit, the most specific receiver wins, as in C#.
    extension double {
        public string kind () { return "double"; }
    }
    extension int {
        public string kind () { return "int"; }
    }
    extension Shape {
        public string kind () { return "shape"; }
    }
    extension Square {
        public string kind () { return "square"; }
    }
}

public delegate string Later ();

public struct Point {
    public int x;
    public int y;
}

// Lambda expressions in a block capture the receiver, written or implied.
namespace Closures {
    extension string {
        public Later later () {
            return () => this + "!";
        }

        public Later implied () {
            return () => up ();
        }

        public Later nested (suffix: string = "?") {
            return () => {
                Later inner = () => up () + this + suffix;
                return inner ();
            };
        }
    }

    extension int {
        public Later doubled () {
            return () => (this * 2).to_string ();
        }
    }

    extension Point {
        public Later sum () {
            return () => (x + this.y).to_string ();
        }
    }

    extension Rectangle {
        public Later wider (by: double) {
            return () => {
                width += by;
                return describe ();
            };
        }
    }

    extension GenericArray<T> {
        public Later count () {
            return () => length.to_string ();
        }
    }
}

void test_csharp_style () {
    check ("the quick  brown fox".word_count ().to_string (), "4");
    check ("ab".pad (), "ab....");
    check ("ab".pad (width: 4), "ab..");
    check ("ab".pad (width: 4, fill: '-'), "ab--");
    // Still an ordinary function.
    check (Text.word_count ("a b").to_string (), "2");
    check (word_count ("a b c").to_string (), "3");
    check ("abc".reverse (), "cba");
    string[] parts = { "a", "b" };
    check (parts.joined (), "a,b");
    check (parts.joined (by: "+"), "a+b");
}

void test_blocks () {
    check ("hi".shout (), "HI!");
    check ("ab".twice (), "abab");
    check ("hi".loud_twice (), "HI!HI!");
    check (21.twice (), "42");
    int n = 7;
    check (n.is_even () ? "even" : "odd", "odd");
    check ((n + 1).is_even () ? "even" : "odd", "even");
}

void test_classes () {
    var square = new Square () { side = 3 };
    check (square.summary (), "area 9");
    check (square.name (), "square");
    Shape shape = square;
    check (shape.name (), "shape");     // Shape has no name (): the extension
    check (shape.summary (), "area 9");

    var box = new Rectangle (2, 3);
    check (box.area ().to_string (), "6");
    check (box.scaled ().describe (), "4 x 6");
    check (box.scaled (by: 3).summary (), "6 x 9 = 54");
}

void test_generics () {
    var words = new GenericArray<string> ();
    check (words.last_item () ?? "(none)", "(none)");
    words.add ("one");
    words.add ("two");
    check (words.last_item (), "two");
    check (words.first_item (), "one");
}

void test_most_specific () {
    check (1.kind (), "int");
    check (1.5.kind (), "double");
    uint8 small = 1;
    check (small.kind (), "int");
    check (new Square ().kind (), "square");
    Shape shape = new Square ();
    check (shape.kind (), "shape");
}

// Each closure is called after the method, and what it captured, are gone.
void test_closures () {
    var later = (new StringBuilder ("hi")).str.later ();
    check (later (), "hi!");
    check (later (), "hi!");
    later = "ab".implied ();
    check (later (), "AB");
    later = "ab".nested ();
    check (later (), "ABab?");
    later = "ab".nested (suffix: ".");
    check (later (), "ABab.");
    later = 21.doubled ();
    check (later (), "42");
    Point point = { 3, 4 };
    later = point.sum ();
    check (later (), "7");

    var box = new Rectangle (2, 3);
    later = box.wider (by: 1);
    check (box.ref_count.to_string (), "2");
    check (later (), "3 x 3");
    check (box.width.to_string (), "3");
    later = null;
    check (box.ref_count.to_string (), "1");

    var words = new GenericArray<string> ();
    words.add ("one");
    later = words.count ();
    check (later (), "1");
}

void main () {
    test_csharp_style ();
    test_most_specific ();
    test_blocks ();
    test_classes ();
    test_generics ();
    test_closures ();
}
