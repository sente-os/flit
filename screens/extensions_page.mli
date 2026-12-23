(** The extensions installed, and Mozilla's catalogue to install more from. *)

type fetch =
  ?on_progress:(int -> unit) -> url:string -> string -> (unit, string) result
(** Fetches the address into the file, telling the bytes that have come, or says
    in a sentence why it could not. *)

val installed_card :
  icon:Guitype.Icon.source Guitype.Reactive.accessor ->
  updates:bool Guitype.Reactive.accessor ->
  in_toolbar:bool option Guitype.Reactive.accessor ->
  on_toolbar:(bool -> unit) ->
  on_update:(unit -> unit) ->
  on_options:(unit -> unit) ->
  on_page:(unit -> unit) ->
  tell:(Engine.Protocol.command -> unit) ->
  Engine.Protocol.installed Guitype.Reactive.accessor ->
  Guitype.View.t
(** An installed extension, and what is done with it; it can be updated if it
    [updates]. A click on it opens its settings, or, where it has none, its page
    in the catalogue. [in_toolbar] is whether its button is there, or [None] if
    it has none, and [on_toolbar] is told whether it is to be. *)

val make :
  fetch:fetch ->
  mono_clock:_ Eio.Time.Mono.t ->
  folder:string ->
  shown:bool Guitype.Reactive.accessor ->
  installed:Engine.Protocol.installed list Guitype.Reactive.accessor ->
  picture:(string -> string option) ->
  in_toolbar:(string -> bool option) ->
  on_toolbar:(string -> bool -> unit) ->
  tell:(Engine.Protocol.command -> unit) ->
  on_options:(string -> unit) ->
  on_visit:(string -> unit) ->
  on_file:(unit -> unit) ->
  unit ->
  Guitype.View.t
(** The page. Nothing is asked of the catalogue until it is first [shown]; what
    comes from it is kept in [folder]. [picture] gives the file with the picture
    an extension has now. [in_toolbar] and [on_toolbar] are as {!row}'s, of the
    extension named. [on_options] opens an extension's own settings, [on_visit]
    an address, and [on_file] has a file chosen to install. *)
