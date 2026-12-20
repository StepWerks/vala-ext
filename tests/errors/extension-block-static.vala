// error: methods in an extension block cannot be static or class methods
namespace A {
    extension string { public static int count () { return 0; } }
}
void main () {}
