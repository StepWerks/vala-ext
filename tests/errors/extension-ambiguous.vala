// error: ambiguous call of extension method `shout'
using A;
using B;
namespace A { public string shout (this string s) { return s; } }
namespace B { public string shout (this string s) { return s; } }
void main () { var s = "x".shout (); }
