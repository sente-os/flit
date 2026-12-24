type extension = {
  id : string;
  name : string;
  summary : string;
  icon : string option;
  rating : float;
  users : int;
  version : string;
  page : string;
  file : string;
  size : int;
}

let site = "https://addons.mozilla.org/"
let at_most = 30

let encoded text =
  let b = Buffer.create (String.length text) in
  String.iter
    (function
      | ('a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '-' | '_' | '.' | '~') as c ->
          Buffer.add_char b c
      | c -> Buffer.add_string b (Printf.sprintf "%%%02X" (Char.code c)))
    text;
  Buffer.contents b

let ask what =
  Printf.sprintf
    "%sapi/v5/addons/search/?app=firefox&type=extension&lang=en-US&page_size=%d&%s"
    site at_most what

let recommended = ask "promoted=recommended&sort=users"
let search text = ask ("q=" ^ encoded text)
let named ids = ask ("guid=" ^ encoded (String.concat "," ids))

module J = Wiretype

(* What is read of an answer. A text is an object of languages, the one asked
   for among them if the extension has it. *)

type ratings = { average : float [@default 0.] } [@@deriving wiretype]
type file = { url : string; size : int [@default 0] } [@@deriving wiretype]
type version = { version : string; file : file } [@@deriving wiretype]

type entry = {
  guid : string;
  name : J.Value.t;
  summary : J.Value.t; [@default J.Value.Null]
  icon_url : string option;
  url : string;
  average_daily_users : int; [@default 0]
  ratings : ratings option;
  current_version : version;
}
[@@deriving wiretype]

type answer = { results : J.Value.t list } [@@deriving wiretype]

(* On one line, as a card has it: an author may have broken it into several. *)
let on_one_line text =
  String.map (function '\n' | '\r' | '\t' -> ' ' | c -> c) text
  |> String.split_on_char ' '
  |> List.filter (fun word -> not (String.equal word ""))
  |> String.concat " "

let text (value : J.Value.t) =
  let in_language = function
    | _, J.Value.String text -> Some text
    | _ -> None
  in
  match (value, J.Value.find "en-US" value) with
  | _, Some (String text) | String text, _ -> text
  | Object texts, _ ->
      Option.value (List.find_map in_language texts) ~default:""
  | _, _ -> ""

let extension entry =
  let { version; file } = entry.current_version in
  if String.starts_with ~prefix:site file.url then
    Some
      {
        id = entry.guid;
        name = on_one_line (text entry.name);
        summary = on_one_line (text entry.summary);
        icon = entry.icon_url;
        rating = Option.fold entry.ratings ~none:0. ~some:(fun r -> r.average);
        users = entry.average_daily_users;
        version;
        page = entry.url;
        file = file.url;
        size = file.size;
      }
  else None

(* One that cannot be read hides no other. *)
let read answer =
  match J.Json.decode answer_shape answer with
  | Error (_ : J.Problem.t list) -> Error `Unreadable
  | Ok { results } ->
      let read value =
        Option.bind (Result.to_option (J.of_value entry_shape value)) extension
      in
      Ok (List.filter_map read results)

let numbers version =
  (* Not what OCaml reads as a number too, as 0b1 is. *)
  let number part =
    if String.for_all (function '0' .. '9' -> true | _ -> false) part then
      int_of_string_opt part
    else None
  in
  let parts = List.map number (String.split_on_char '.' version) in
  if List.for_all Option.is_some parts then Some (List.filter_map Fun.id parts)
  else None

let is_newer version ~than =
  let rec after a b =
    match (a, b) with
    | x :: a, y :: b -> x > y || (x = y && after a b)
    | rest, [] -> List.exists (fun part -> part > 0) rest
    | [], _ :: _ -> false
  in
  match (numbers version, numbers than) with
  | Some version, Some than -> after version than
  | _ -> false
