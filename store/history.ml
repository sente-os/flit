module Attribute = Guitype_haiku.Attribute
module File_type = Guitype_haiku.File_type
module Addresses = Set.Make (String)
module Pages = Map.Make (String)

type page = {
  path : string;
  address : string;
  title : string;
  at : Ptime.t;
  count : int;
}

let file_type = "application/x-vnd.sente-visited-page"

(* Each a file, of 2 KB on a disk as Haiku formats it. *)
let most = 5_000

let install ~app =
  let column name label (kind : File_type.kind) width ~indexed :
      File_type.attribute =
    { name; label; kind; shown = true; width; indexed }
  in
  File_type.install file_type ~description:"Visited page"
    ~long_description:"A page of the web that was visited" ~app
    ~attributes:
      (* A file has its page's title for a name, which is indexed already. *)
      [
        column "META:title" "Title" String 20. ~indexed:false;
        column "META:url" "URL" String 25. ~indexed:true;
        column "Visit:Last" "Last visited" Time 12. ~indexed:true;
        column "Visit:Count" "Visits" Int32 4. ~indexed:false;
      ]
    ()

let warn why =
  Logs.warn (fun m -> m "history: %s" (Guitype_haiku.error_to_string why))

let done_ = function Ok () -> () | Error why -> warn why

let page path =
  match (Kept.text path "META:url", Attribute.read ~name:"Visit:Last" path) with
  | Some address, Some (Time at) ->
      let title = Option.value (Kept.text path "META:title") ~default:"" in
      let count =
        match Attribute.read ~name:"Visit:Count" path with
        | Some (Int32 count) -> Int32.to_int count
        | Some (String _ | Int64 _ | Time _) | None -> 1
      in
      Some { path; address; title; at; count }
  | (Some _ | None), _ -> None

let read folder =
  let newest =
    List.sort
      (fun a b -> Ptime.compare b.at a.at)
      (List.filter_map page (Kept.files folder))
  in
  let _, pages =
    List.fold_left
      (fun (seen, pages) page ->
        if Addresses.mem page.address seen then (seen, pages)
        else (Addresses.add page.address seen, page :: pages))
      (Addresses.empty, []) newest
  in
  let pages = List.rev pages in
  List.iter (fun page -> done_ (Kept.remove page.path)) (List.drop most pages);
  List.take most pages

(* A page is named for its title, or for its address until it has one. *)
let named { address; title; _ } =
  if String.equal title "" then address else title

let make folder page =
  let path = Kept.free folder (named page) in
  Result.map
    (fun () -> { page with path })
    (Kept.create path ~type_:file_type
       [
         ("META:url", String page.address);
         ("META:title", String page.title);
         ("Visit:Last", Time page.at);
         ("Visit:Count", Int32 (Int32.of_int page.count));
       ])

let renamed folder page =
  let path = Kept.free folder (named page) in
  match Sys.rename page.path path with
  | () -> Ok { page with path }
  | exception Sys_error why -> Error (`Storage why)

let change folder before page =
  let ( let* ) = Result.bind in
  let* page =
    if String.equal before.title "" && not (String.equal page.title "") then
      renamed folder page
    else Ok page
  in
  let* () =
    if String.equal before.title page.title then Ok ()
    else Attribute.write ~name:"META:title" page.path (String page.title)
  in
  let* () =
    Attribute.write ~name:"Visit:Count" page.path
      (Int32 (Int32.of_int page.count))
  in
  let* () = Attribute.write ~name:"Visit:Last" page.path (Time page.at) in
  Ok page

let a_minute = Ptime.Span.of_int_s 60

let visit folder pages ~at ~address ~title =
  let is_it page = String.equal page.address address in
  let kept =
    match List.find_opt is_it pages with
    | Some before when Sys.file_exists before.path ->
        let again =
          Ptime.Span.compare (Ptime.diff at before.at) a_minute >= 0
        in
        let title = if String.equal title "" then before.title else title in
        let count = if again then before.count + 1 else before.count in
        change folder before { before with at; title; count }
    | Some _ | None -> make folder { path = ""; address; title; at; count = 1 }
  in
  match kept with
  | Ok page -> page :: List.filter (fun page -> not (is_it page)) pages
  | Error why ->
      warn why;
      pages

let still_there = List.filter (fun page -> Sys.file_exists page.path)

let forget folder =
  List.iter
    (fun path -> if Option.is_some (page path) then done_ (Kept.remove path))
    (Kept.files folder)

let line text =
  match String.split_on_char '\t' text with
  | [ at; address; title ] ->
      Option.map
        (fun (at, _, _) -> { path = ""; address; title; at; count = 1 })
        (Result.to_option (Ptime.of_rfc3339 at))
  | _ -> None

let take_in folder ~file =
  match In_channel.with_open_bin file In_channel.input_lines with
  | exception Sys_error _ -> ()
  | lines ->
      let pages =
        List.fold_left
          (fun pages page ->
            Pages.update page.address
              (function
                | None -> Some page
                | Some before ->
                    let last, other =
                      if Ptime.is_later page.at ~than:before.at then
                        (page, before)
                      else (before, page)
                    in
                    let title =
                      if String.equal last.title "" then other.title
                      else last.title
                    in
                    Some { last with title; count = before.count + 1 })
              pages)
          Pages.empty
          (List.filter_map line lines)
      in
      let newest =
        List.sort
          (fun a b -> Ptime.compare b.at a.at)
          (List.map snd (Pages.bindings pages))
      in
      let failed =
        List.filter_map
          (fun page ->
            Result.fold (make folder page)
              ~ok:(fun _ -> None)
              ~error:Option.some)
          (List.take most newest)
      in
      List.iter warn failed;
      if List.is_empty failed then done_ (Kept.remove file)

let holds text part =
  let n = String.length part in
  let rec from i =
    i + n <= String.length text
    && (String.equal (String.sub text i n) part || from (i + 1))
  in
  from 0

let words text =
  List.filter
    (fun word -> not (String.equal word ""))
    (String.split_on_char ' ' (String.lowercase_ascii text))

let holds_all words title address =
  let whole = String.lowercase_ascii (title ^ " " ^ address) in
  List.for_all (holds whole) words

let matching text pages =
  let words = words text in
  if List.is_empty words then pages
  else
    List.filter
      (fun { title; address; _ } -> holds_all words title address)
      pages
