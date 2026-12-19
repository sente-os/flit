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

(* As many as are gone through by eye; a longer text finds the rest. *)
let most = 8

module Addresses = Set.Make (String)

(* Those not seen yet, up to [most], and what is seen after them. *)
let fresh seen places =
  let rec go seen count found = function
    | place :: rest when count < most ->
        let address = address place in
        if Addresses.mem address seen then go seen count found rest
        else go (Addresses.add address seen) (count + 1) (place :: found) rest
    | _ :: _ | [] -> (seen, List.rev found)
  in
  go seen 0 [] places

let find text ~tabs ~bookmarks ~visits =
  let words = History.words text in
  let tabs = List.map (fun tab -> Tab tab) tabs in
  if List.is_empty words then tabs
  else
    let holding places =
      List.filter
        (fun place -> History.holds_all words (title place) (address place))
        places
    in
    let tabs = holding tabs in
    let seen = Addresses.of_list (List.map address tabs) in
    let seen, bookmarks =
      fresh seen (holding (List.map (fun b -> Bookmark b) bookmarks))
    in
    let (_ : Addresses.t), visits =
      fresh seen (holding (List.map (fun v -> Visit v) visits))
    in
    tabs @ bookmarks @ visits
