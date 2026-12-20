// Argument labels (vala-ext, src/01-argument-labels.patch). A label is part of the
// method's name: move (from: a, to: b) calls move_from_to (a, b). Needs vala-ext.

void check (string actual, string expected, int line = Log.LINE) {
    if (actual != expected)
        error ("line %d: expected \"%s\", got \"%s\"", line, expected, actual);
}

struct Point {
    int x;
    int y;
}

// The first parameter goes unlabelled, its name already in the method's name.
string add_row (string code, result: string) {
    return @"$code=$result";
}

// All labelled; `label: Type' is short for `label: Type label'.
string move (from: Point start, to: Point end) {
    return @"$(start.x),$(start.y)>$(end.x),$(end.y)";
}

int sum (of: int a, and: int b) {
    return a + b;
}

// Labelled parameters with default values can be left out, from the end.
string greet (string name, greeting: string = "Hello", mark: string = "!") {
    return @"$greeting, $name$mark";
}

// out and ref arguments.
void divide (int a, by: int, quotient: out int, remainder: out int) {
    quotient = a / by;
    remainder = a % by;
}

void bump (counter: ref int, step: int = 1) {
    counter += step;
}

errordomain ParseError {
    EMPTY
}

// A default value with throws.
int parse (string text, radix: int = 10) throws Error {
    if (text == "")
        throw new ParseError.EMPTY ("empty");
    return (int) long.parse (text, radix);
}

// Variable arguments after a label; when there is no method of the labelled name, the
// call is kept as written.
string format_line (string level, format: string, ...) {
    var args = va_list ();
    return level + ": " + format.vprintf (args);
}

class View : Object {
    public string title { get; set; default = ""; }
    public int x;
    public int y;

    public void offset (int dx, dy: int) {
        x += dx;
        y += dy;
    }

    public virtual string draw (scale: double = 1.0, alpha: double = 1.0) {
        return @"view $scale $alpha";
    }

    public static int twice (int n, by: int = 2) {
        return n * by;
    }

    public bool read (into: out int value, plus: int = 1) {
        value = 41 + plus;
        return true;
    }
}

class Fancy : View {
    public override string draw (scale: double = 1.0, alpha: double = 1.0) {
        return @"fancy $scale $alpha";
    }
}

void test_names () {
    check (add_row ("a", result: "1"), "a=1");
    check (add_row_result ("b", "2"), "b=2");
    check (move (from: { 1, 2 }, to: { 3, 4 }), "1,2>3,4");
    check (move_from_to ({ 5, 6 }, { 7, 8 }), "5,6>7,8");
    check (sum (of: 3, and: 4).to_string (), "7");
    check (sum_of_and (5, 6).to_string (), "11");
}

void test_defaults () {
    check (greet ("Ann"), "Hello, Ann!");
    check (greet ("Ann", greeting: "Hi"), "Hi, Ann!");
    check (greet ("Ann", greeting: "Hi", mark: "?"), "Hi, Ann?");
    check (greet_greeting_mark ("Bo", "Yo", "."), "Yo, Bo.");
    try {
        check (@"$(parse ("42")) $(parse ("ff", radix: 16))", "42 255");
        parse ("");
        error ("parse (\"\") should have thrown");
    } catch (Error e) {
        check (e.message, "empty");
    }
}

void test_out_and_ref () {
    int q, r;
    divide (17, by: 5, quotient: out q, remainder: out r);
    check (@"$q $r", "3 2");
    int n = 1;
    bump (counter: ref n);
    bump (counter: ref n, step: 10);
    check (n.to_string (), "12");
}

void test_methods () {
    var view = new View () { title = "t" };
    view.offset (2, dy: 3);
    view.offset (1, dy: 1);
    check (@"$(view.x),$(view.y)", "3,4");
    View fancy = new Fancy ();
    check (fancy.draw (), "fancy 1 1");
    check (fancy.draw (scale: 2.0), "fancy 2 1");
    check (fancy.draw (scale: 2.0, alpha: 0.5), "fancy 2 0.5");
    check (view.draw (), "view 1 1");
    check (@"$(View.twice (5)) $(View.twice (5, by: 3))", "10 15");
    int value;
    view.read (into: out value);
    check (value.to_string (), "42");
    view.read (into: out value, plus: 2);
    check (value.to_string (), "43");
    // Object's own constructor keeps its property names, which are not labels.
    var made = (View) Object.new (typeof (View), "title", "x");
    check (made.title, "x");
}

void test_varargs () {
    check (format_line ("info", format: "%d + %d", 2, 3), "info: 2 + 3");
}

void main () {
    test_names ();
    test_defaults ();
    test_out_and_ref ();
    test_methods ();
    test_varargs ();
}
