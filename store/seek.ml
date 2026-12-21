type tab = { id : int; title : string; address : string }
type t = Tab of tab | Bookmark of Bookmarks.t | Visit of History.page

let address = function
  | Tab { address; _ } -> address
  | Bookmark { address; _ } -> address
  | Visit { address; _ } -> address

let title place =
  let title =
    match place with
    | Tab { title; _ } -> title
    | Bookmark { title; _ } -> title
    | Visit { title; _ } -> title
  in
  if String.equal title "" then address place else title

let equal a b =
  match (a, b) with
  | Tab a, Tab b -> a.id = b.id
  | Bookmark a, Bookmark b -> String.equal a.path b.path
  | Visit a, Visit b -> String.equal a.address b.address
  | (Tab _ | Bookmark _ | Visit _), _ -> false

(* As many as leave most of the page in sight; a longer text finds the rest. *)
let most = 7
let most_tabs = 3

module Addresses = Set.Make (String)

(* An address as a person types it. *)
let typed_as address =
  let without prefix text =
    if String.starts_with ~prefix text then
      let from = String.length prefix in
      String.sub text from (String.length text - from)
    else text
  in
  String.lowercase_ascii address
  |> without "https://" |> without "http://" |> without "www."

(* A site has one page at several addresses, as a search engine its results:
   they are one to who reads their title. *)
let same_page place =
  let address = address place and title = title place in
  if String.equal title address then address
  else
    match String.split_on_char '/' (typed_as address) with
    | site :: _ -> site ^ " " ^ title
    | [] -> address

(* The browser's own pages have no address. *)
let shown_at place =
  match address place with "" -> title place | address -> address

let once_each key places =
  let _seen, found =
    List.fold_left
      (fun (seen, found) place ->
        let key = key place in
        if Addresses.mem key seen then (seen, found)
        else (Addresses.add key seen, place :: found))
      (Addresses.empty, []) places
  in
  List.rev found

module Counts = Map.Make (String)

(* The tabs first: to go to one is less than to open its page again. *)
let suggest text ~tabs ~bookmarks ~visits =
  let typed = typed_as (String.trim text) in
  let words = History.words typed in
  if List.is_empty words then []
  else
    let counts =
      List.fold_left
        (fun counts (page : History.page) ->
          Counts.add page.address page.count counts)
        Counts.empty visits
    in
    let weighed place =
      let address = address place in
      ( String.starts_with ~prefix:typed (typed_as address),
        Option.value (Counts.find_opt address counts) ~default:0,
        place )
    in
    let holding =
      List.filter (fun place ->
          History.holds_all words (title place) (address place))
    in
    let tabs =
      List.take most_tabs (holding (List.map (fun tab -> Tab tab) tabs))
    in
    let places =
      List.map (fun b -> Bookmark b) bookmarks
      @ List.map (fun v -> Visit v) visits
    in
    let found =
      holding places |> List.map weighed
      |> List.stable_sort (fun (begins, count, _) (begins', count', _) ->
          match Bool.compare begins' begins with
          | 0 -> Int.compare count' count
          | order -> order)
      |> List.map (fun (_, _, place) -> place)
    in
    tabs @ found |> once_each same_page |> once_each shown_at |> List.take most
