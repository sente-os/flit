module Attribute = Guitype_haiku.Attribute
module File_type = Guitype_haiku.File_type

type error = [ `Storage of string ]

(* Haiku's limit is 255 bytes; what is left is for a number after it. *)
let longest = 200

let name title =
  let title =
    String.map (function '/' | '\n' | '\t' | '\000' -> ' ' | c -> c) title
  in
  let rec start_of_letter i =
    if i > 0 && Char.code title.[i] land 0xC0 = 0x80 then start_of_letter (i - 1)
    else i
  in
  let title =
    String.trim
      (if String.length title > longest then
         String.sub title 0 (start_of_letter longest)
       else title)
  in
  if String.equal title "" then "Untitled"
  else if String.starts_with ~prefix:"." title then "_" ^ title
  else title

let free folder title =
  let name = name title in
  let rec from n =
    let path =
      Filename.concat folder
        (if n = 1 then name else Printf.sprintf "%s %d" name n)
    in
    if Sys.file_exists path then from (n + 1) else path
  in
  from 1

let remove path =
  match Sys.remove path with
  | () -> Ok ()
  | exception Sys_error why -> Error (`Storage why)

let create path ~type_ attributes =
  match Out_channel.with_open_bin path (fun (_ : out_channel) -> ()) with
  | exception Sys_error why -> Error (`Storage why)
  | () -> (
      let ( let* ) = Result.bind in
      let made =
        let* () = File_type.set ~type_ path in
        List.fold_left
          (fun made (name, value) ->
            let* () = made in
            Attribute.write ~name path value)
          (Ok ()) attributes
      in
      match made with
      | Ok () -> Ok ()
      | Error why ->
          (* Why it failed first is what is told. *)
          Result.iter_error
            (fun (`Storage left) ->
              Logs.warn (fun m -> m "a file was left behind: %s" left))
            (remove path);
          Error why)

let text path name =
  match Attribute.read ~name path with
  | Some (String text) -> Some text
  | Some (Int32 _ | Int64 _ | Time _) | None -> None

let files folder =
  match Sys.readdir folder with
  | exception Sys_error _ -> []
  | names -> List.map (Filename.concat folder) (Array.to_list names)
