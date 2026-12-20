// error: extension methods must be static
class Text {
    public int count (this string text) { return 0; }
}
void main () {}
