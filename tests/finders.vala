// The finders that "wtk valac" writes for a record, as VALA_EXT_EDITOR=1 declares them.
public class Record : Object {
}

public class Person : Record {
    [Key] public string email { get; set; default = ""; }
}

public class Note : Record {
    [Key] public string owner { get; set; default = ""; }
    [SortKey] public string title { get; set; default = ""; }
    [Indexed] public string? tag { get; set; }
    [Indexed] public int64 rank { get; set; }
}

void main () {
    Person? person = Person.find ("ada") ?? new Person ();
    person = Person.take ("ada");
    Note? note = Note.find ("ada", sort_key: "a");
    note = Note.take ("ada", sort_key: "a");
    GenericArray<Note> notes = Note.find_all ("ada");
    notes = Note.find_all ("ada", descending: true);
    notes = Note.find_all ("ada", prefix: "a");
    notes = Note.find_all ("ada", prefix: "a", descending: true);
    notes = Note.find_all_by_tag ("work");
    notes = Note.find_all_by_rank (3, descending: true);
    notes = Note.find_all_where ("tag", equals: "work");
    notes = Note.find_all_where ("tag", starts_with: "w", descending: true);
    notes = Note.find_all_where ("rank", from: 1, to: null);
    print ("%s %s %u", person.email, note.title, notes.length);
}
