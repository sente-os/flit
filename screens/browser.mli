(** Flit's window, its tabs and its pages. *)

type engine = {
  send : string -> unit;  (** Has it hear a line of {!Engine.Protocol}'s. *)
  run : (Engine.Protocol.event -> unit) -> Eio.Process.exit_status;
      (** Runs it until it ends, the function hearing its events. *)
}
(** The engine, as the browser needs it. *)

val make :
  app:string ->
  engine:engine ->
  notify:(id:string -> title:string -> opens:string option -> string -> unit) ->
  now:(unit -> Ptime.t) ->
  mono_clock:_ Eio.Time.Mono.t ->
  icons:string ->
  settings:string ->
  cache:string ->
  fetch:Extensions_page.fetch ->
  unit ->
  unit
(** Opens the window of the program whose signature is [app]. [notify] tells the
    person of what ended or what a site says, in place of what was told with the
    same [id], and opens the file or folder if it is pressed. The toolbar's
    pictures are in the folder [icons]; what is kept goes in a folder of Flit's
    in [settings], and what can be fetched again in one in [cache]. [fetch] asks
    the catalogue of extensions. *)
