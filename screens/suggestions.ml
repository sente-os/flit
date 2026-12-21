(* What an address half typed may mean: first what is typed, to open or to
   search the web for, then the open tabs and the pages known. *)

module Drawing = Guitype.Drawing
module Search_panel = Guitype.Search_panel
module Seek = Store.Seek

type row = Typed of string | Known of Seek.t

let same a b =
  match (a, b) with
  | Typed a, Typed b -> String.equal a b
  | Known a, Known b -> Seek.equal a b
  | (Typed _ | Known _), _ -> false

(* A guess at what the engine makes of it, for the label alone: the engine is
   sent what was typed and decides. *)
let is_address text =
  (not (String.contains text ' '))
  && (String.equal text "localhost"
     || List.exists (String.contains text) [ '.'; ':'; '/' ])

let magnifier ({ left; top; right; bottom } : Drawing.rect) =
  let wide = right -. left and tall = bottom -. top in
  let at x y : Drawing.point =
    { x = left +. (wide *. x); y = top +. (tall *. y) }
  in
  let line =
    Drawing.stroke ~ends:Round History_page.muted ~width:(wide /. 11.)
  in
  [
    line (Drawing.circle (at 0.42 0.42) ~radius:(wide *. 0.26));
    line [ Move_to (at 0.61 0.61); Line_to (at 0.86 0.86) ];
  ]

let picture ~icon address =
  Search_panel.Icon
    (match icon (History_page.site address) with
    | Some file -> Guitype.Icon.Picture file
    | None -> Type "text/html")

let item ~icon ~engine row =
  match row with
  | Typed text when is_address text ->
      Search_panel.item ~picture:(picture ~icon text) ~name:text
        ~detail:"Open this address" row
  | Typed text ->
      Search_panel.item
        ~picture:(Drawn { draw = magnifier })
        ~name:text ~detail:("Search with " ^ engine) row
  | Known place ->
      let address = Seek.address place in
      let group =
        match place with
        | Tab _ -> "Open tabs"
        | Bookmark _ | Visit _ -> "Bookmarks and history"
      in
      Search_panel.item ~picture:(picture ~icon address)
        ~name:(Seek.title place) ~detail:address ~group row
