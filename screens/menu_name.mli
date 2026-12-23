(** A page's name as a menu has it. A menu is as wide as its widest item, and
    the name of a page may be an address of any length. *)

val widest : float
(** The most a name takes, in ems. *)

val cut : string -> string
(** The name, or as much of its start as is no wider than {!widest} with an
    ellipsis after it. *)
