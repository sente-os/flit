(** The pages visited, each a file in a folder, as Haiku's People keeps people:
    its address, its title, when it was last visited and how often are the
    file's attributes, so that Tracker lists and deletes them, and any program's
    query finds them. *)

type page = {
  path : string;
  address : string;
  title : string;  (** Empty if it has none. *)
  at : Ptime.t;  (** When it was last visited. *)
  count : int;
}

val file_type : string

val install : app:string -> (unit, [> Kept.error ]) result
(** Installs the file type, its files opened by the program whose signature is
    [app], and the indexes that pages and bookmarks are found by. *)

val read : string -> page list
(** The pages in the folder, the last visited first, each address once. Those
    past the five thousand last visited are deleted. *)

val visit :
  string ->
  page list ->
  at:Ptime.t ->
  address:string ->
  title:string ->
  page list
(** [visit folder pages ~at ~address ~title] keeps the visit in the folder, and
    is the pages with it. The engine tells of one visit twice when the title
    comes late: within a minute of the last it is not counted again. *)

val still_there : page list -> page list
(** Those whose files have not been deleted or renamed since. *)

val forget : string -> unit
(** Deletes every page's file in the folder. *)

val take_in : string -> file:string -> unit
(** Makes the pages of a [file] that kept a line for each visit, as Flit's
    history was until it was files, and deletes it once they are made. *)

val words : string -> string list
(** The words of what was typed, in small letters. *)

val holds_all : string list -> string -> string -> bool
(** [holds_all words title address] is whether each of {!words} is in the title
    or the address, whatever its case. *)

val matching : string -> page list -> page list
(** Those whose title or address holds every word of the text, whatever its
    case. *)
