module Drawing = Guitype.Drawing

type t = Reload | Stop | Star | No_star

let file = function
  | Reload -> "reload.hvif"
  | Stop -> "stop.hvif"
  | Star -> "star.hvif"
  | No_star -> "no-star.hvif"

let draw ~folder icon (frame : Drawing.rect) =
  let side = frame.right -. frame.left in
  (* Haiku's star fills its icon, where its arrows leave a wide border. *)
  let inset =
    match icon with
    | Reload | Stop -> side *. -0.2
    | Star | No_star -> side /. 8.
  in
  let frame : Drawing.rect =
    {
      left = frame.left +. inset;
      top = frame.top +. inset;
      right = frame.right -. inset;
      bottom = frame.bottom -. inset;
    }
  in
  [ Drawing.icon (Picture (Filename.concat folder (file icon))) frame ]

(* The open tabs: a card, and the edges of those behind it. *)
let tabs ({ left; top; right; bottom } : Drawing.rect) =
  let wide = right -. left and tall = bottom -. top in
  let x part = Float.round (left +. (wide *. part)) in
  let y part = Float.round (top +. (tall *. part)) in
  let line = Drawing.stroke Panel_text ~width:(Float.max 1.5 (wide /. 12.)) in
  let across from upto at : Drawing.path =
    [ Move_to { x = x from; y = y at }; Line_to { x = x upto; y = y at } ]
  in
  [
    line
      (Drawing.rounded ~radius:(wide /. 12.)
         { left = x 0.15; top = y 0.45; right = x 0.85; bottom = y 0.85 });
    line (across 0.22 0.78 0.3);
    line (across 0.3 0.7 0.15);
  ]
