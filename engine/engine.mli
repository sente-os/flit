(** The engine, reached through the bridge. *)

module Protocol = Protocol

type t

val create : unit -> t
(** An engine not started, which keeps what it is told until it is. *)

val run :
  t ->
  _ Eio.Process.mgr ->
  environment:string array ->
  folder:string ->
  arguments:string list ->
  log:_ Eio.Path.t ->
  (Protocol.event -> unit) ->
  Eio.Process.exit_status
(** Runs the engine kept in [folder], whose [libexec] and [lib] hold its
    programs and libraries, with [arguments] and the program's [environment],
    and has the function hear its events, one at a time, until it ends. What the
    engine and its pages complain of is kept in [log], written anew. *)

val send : t -> string -> unit
(** Has the engine hear a line of {!Protocol}'s, after all it was sent before.
*)
