// error: extension blocks must be declared in a namespace
class Holder {
    extension string { public int count () { return 0; } }
}
void main () {}
