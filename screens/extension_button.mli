(** The toolbar's button of an extension: its picture, and its badge over it. *)

val make :
  size:float ->
  button:Engine.Protocol.button Guitype.Reactive.accessor ->
  lit:bool Guitype.Reactive.accessor ->
  on_press:(unit -> unit) ->
  unit ->
  Guitype.View.t
(** [size] ems wide; it looks pressed while [lit].

    @raise Invalid_argument outside [Guitype.App.run]. *)
