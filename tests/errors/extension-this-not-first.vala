// error: only the first parameter of an extension method can be `this'
int count (int start, this string text) { return start; }
void main () {}
