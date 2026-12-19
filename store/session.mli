(** The tabs that were open, kept in a file as they change, so that they can be
    opened again however Flit ended. *)

type tab = { address : string; title : string; shown : bool }

val read : string -> tab list
(** The tabs in the file, in their order: none if there is no file. *)

val write : string -> tab list -> unit
(** Keeps the tabs in the file, in place of those there. *)

val forget : string -> unit
(** Removes the file, if there is one. *)
