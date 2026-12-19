(** Bookmarks, each a file as Haiku's own browsers keep them: named for the
    page, its address an attribute, so that Tracker shows, sorts, renames and
    deletes them, and a folder in the folder is the person's to make. *)

val file_type : string

type t = { title : string; address : string; path : string }

val all : string -> t list
(** The bookmarks in the folder, by title. None if there is no such folder, or
    on a system without attributes. *)

val add :
  string -> title:string -> address:string -> (unit, [> Kept.error ]) result
(** Keeps a bookmark in the folder, under a name not taken yet, or says why it
    could not be. *)

val remove : t -> (unit, [> Kept.error ]) result
