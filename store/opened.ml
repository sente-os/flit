let is_web text =
  match String.index_opt text ':' with
  | Some at ->
      String.starts_with ~prefix:"://"
        (String.sub text at (String.length text - at))
  | None -> false

(* What a path may hold and an address gives a meaning, and every byte that is
   not ASCII's. *)
let escaped path =
  String.concat ""
    (List.map
       (fun c ->
         match c with
         | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' -> String.make 1 c
         | '/' | '-' | '_' | '.' | '~' -> String.make 1 c
         | c -> Printf.sprintf "%%%02X" (Char.code c))
       (List.of_seq (String.to_seq path)))

let address opened =
  if is_web opened then opened
  else
    match Kept.text opened "META:url" with
    | Some address -> address
    | None -> "file://" ^ escaped opened
