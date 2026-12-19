module Protocol = Protocol

let src = Logs.Src.create "flit.engine"

module Log = (val Logs.src_log src : Logs.LOG)

type t = { lines : string Eio.Stream.t }

let longest_line = 1 lsl 20

(* Where Haiku looks for libraries, unless the one who starts a program says. *)
let haiku's_libraries =
  "%A/lib:/boot/home/config/non-packaged/lib:/boot/home/config/lib:/boot/system/non-packaged/lib:/boot/system/lib"

(* The engine's own libraries come first. The system's stay after them, as its
   graphics drivers are among them. *)
let with_ours folder inherited =
  let inherited = Array.to_list inherited in
  let value name =
    let prefix = name ^ "=" in
    List.find_map
      (fun entry ->
        if String.starts_with ~prefix entry then
          let skipped = String.length prefix in
          Some (String.sub entry skipped (String.length entry - skipped))
        else None)
      inherited
  in
  let libraries =
    Option.value (value "LIBRARY_PATH") ~default:haiku's_libraries
  in
  let ours =
    [
      ("FONTCONFIG_FILE", Filename.concat folder "fonts.conf");
      ("LIBRARY_PATH", Filename.concat folder "lib" ^ ":" ^ libraries);
    ]
  in
  let is_ours entry =
    List.exists
      (fun (name, _) -> String.starts_with ~prefix:(name ^ "=") entry)
      ours
  in
  Array.of_list
    (List.map (fun (name, value) -> name ^ "=" ^ value) ours
    @ List.filter (fun entry -> not (is_ours entry)) inherited)

let create () = { lines = Eio.Stream.create max_int }
let send t line = Eio.Stream.add t.lines line

let run t processes ~environment ~folder ~arguments ~log heard =
  Eio.Switch.run @@ fun sw ->
  let said = Eio.Path.open_out ~sw ~create:(`Or_truncate 0o600) log in
  let commands, into = Eio.Process.pipe ~sw processes in
  let out, events = Eio.Process.pipe ~sw processes in
  let process =
    Eio.Process.spawn ~sw processes ~stdin:commands ~stdout:events ~stderr:said
      ~env:(with_ours folder environment)
      (Filename.concat folder "libexec/flit-bridge" :: arguments)
  in
  Eio.Flow.close commands;
  Eio.Flow.close events;
  Eio.Fiber.fork_daemon ~sw (fun () ->
      let rec write () =
        match Eio.Flow.copy_string (Eio.Stream.take t.lines ^ "\n") into with
        | () -> write ()
        | exception Eio.Io _ -> `Stop_daemon
      in
      write ());
  let from = Eio.Buf_read.of_flow ~max_size:longest_line out in
  let rec read () =
    match Eio.Buf_read.line from with
    | line ->
        (match Protocol.event line with
        | Some event -> heard event
        | None -> Log.debug (fun m -> m "the bridge said: %s" line));
        read ()
    | exception (End_of_file | Eio.Io _) -> ()
  in
  read ();
  Eio.Process.await process
