// error: Can't create instance of abstract class `Shape': one part says abstract
public partial class Shape : Object {}
public abstract partial class Shape {}
void main () { new Shape (); }
