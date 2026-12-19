(** What is kept as Haiku's own programs keep it: an empty file, what it says
    its attributes, so that Tracker and any query find it. *)

type error = [ `Storage of string ]

val name : string -> string
(** A file's name for a page of that title: no longer than a file's may be, and
    with nothing in it that a path gives a meaning. *)

val free : string -> string -> string
(** [free folder title] is a path in the folder that is not taken, named for the
    title. *)

val create :
  string ->
  type_:string ->
  (string * Guitype_haiku.Attribute.value) list ->
  (unit, [> error ]) result
(** [create path ~type_ attributes] makes the file, or leaves none. *)

val remove : string -> (unit, [> error ]) result

val text : string -> string -> string option
(** [text path name] is the file's attribute [name], if it is a text. *)

val files : string -> string list
(** The paths of what is in the folder: none if there is no such folder. *)
