// error: The name `shout' does not exist in the context of `string': A is not named by `using'
namespace A { public string shout (this string s) { return s; } }
void main () { var s = "x".shout (); }
