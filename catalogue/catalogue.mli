(** Mozilla's catalogue of extensions, addons.mozilla.org: what to ask of it,
    and what it answers. Its interface is public, and may change without notice.
*)

type extension = {
  id : string;  (** The extension's own, by which the engine knows it too. *)
  name : string;
  summary : string;
  icon : string option;  (** The address of a PNG. *)
  rating : float;  (** Out of 5; 0 if nobody has rated it. *)
  users : int;  (** Each day. *)
  version : string;
  page : string;  (** The address of its page there. *)
  file : string;  (** The address of the extension itself. *)
  size : int;  (** The file's, in bytes. *)
}

val recommended : string
(** The address of those Mozilla recommends, the most used first. *)

val search : string -> string
(** The address of those that match the text, the best first. *)

val named : string list -> string
(** The address of those with these [id]s. *)

val read : string -> (extension list, [> `Unreadable ]) result
(** What an address above answers. An entry that cannot be read, or whose file
    is not the catalogue's own, is left out. *)

val is_newer : string -> than:string -> bool
(** Whether a version comes after another, as Firefox orders numbers with dots
    between them. One with anything else in it is after none. *)
