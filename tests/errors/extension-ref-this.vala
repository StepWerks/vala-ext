// error: the `this' parameter of an extension method cannot be ref, out or params
void clear (this ref string text) { text = ""; }
void main () {}
