(* The line, in ems from the window's side, that what is drawn starts at, as
   the menu's and the headings' text does. *)
let edge = 2. /. 3.

(* The side, in ems, of the square that a picture in the address field has. *)
let in_field = 1.4

(* The toolbar's height, in ems, and so the address bar's. *)
let toolbar_tall = 3.4

(* The room, in ems, between the buttons and the line that parts them from the
   address bar. *)
let before_line = 0.9

(* The most that the address bar's list takes, in ems, before it scrolls. *)
let list_tall = 30.

(* The star of a bookmark, as Maps draws a favourite's: gold when [filled],
   else its outline in the document's faded text colour. *)
let star ~filled ~radius (middle : Guitype.Drawing.point) :
    unit Guitype.Drawing.t list =
  let rgb red green blue : Guitype.Drawing.color =
    Rgb (Guitype.Color.rgb ~red ~green ~blue)
  in
  let corner i : Guitype.Drawing.point =
    let angle = (Float.of_int i *. Float.pi /. 5.) -. (Float.pi /. 2.) in
    let out = if i land 1 = 0 then radius else radius *. 0.45 in
    {
      x = middle.x +. (Float.cos angle *. out);
      y = middle.y +. (Float.sin angle *. out);
    }
  in
  let shape = Guitype.Drawing.polygon (List.init 10 corner) in
  if filled then
    [
      Guitype.Drawing.fill (rgb 240 180 30) shape;
      Guitype.Drawing.stroke (rgb 170 115 10) ~width:1. shape;
    ]
  else
    [
      Guitype.Drawing.stroke
        (Faded (Document_text, 0.45))
        ~width:(radius /. 7.) shape;
    ]
