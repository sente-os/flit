type tab = { address : string; title : string; shown : bool }

let warn why = Logs.warn (fun m -> m "tabs: %s" why)
let word = String.map (function '\n' | '\r' | '\t' -> ' ' | c -> c)

let line { address; title; shown } =
  String.concat "\t"
    [ (if shown then "shown" else "open"); word address; word title ]

let tab line =
  match String.split_on_char '\t' line with
  | [ shown; address; title ] when not (String.equal address "") ->
      Some { address; title; shown = String.equal shown "shown" }
  | _ -> None

let read path =
  match In_channel.with_open_bin path In_channel.input_lines with
  | exception Sys_error _ -> []
  | lines -> List.filter_map tab lines

(* Written beside it first, so that a computer that stops leaves one whole. *)
let write path tabs =
  let beside = path ^ ".new" in
  match
    Out_channel.with_open_gen
      [ Open_wronly; Open_creat; Open_trunc; Open_binary ] 0o600 beside
      (fun file ->
        List.iter
          (fun tab -> Out_channel.output_string file (line tab ^ "\n"))
          tabs;
        Out_channel.flush file);
    Sys.rename beside path
  with
  | () -> ()
  | exception Sys_error why -> warn why

let forget path =
  if Sys.file_exists path then
    match Sys.remove path with () -> () | exception Sys_error why -> warn why
