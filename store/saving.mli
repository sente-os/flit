(** Where a download is saved when nobody is asked. *)

val free : taken:(string -> bool) -> string -> string -> string
(** [free ~taken folder name] is the path of [name] in the folder, or of the
    first of "name 2", "name 3" and so on, its extension kept, that is not
    [taken]. *)
