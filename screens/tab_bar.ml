(* The row of tabs, as WebPositive's: the system draws the tabs, and their
   icons, titles and buttons to close them go on top. *)

module Canvas = Guitype.Canvas
module Drawing = Guitype.Drawing
module R = Guitype.Reactive

type sound = Engine.Protocol.sound

(* What a tab has before its title: its site's icon, or a globe for a site that
   has none; while its page loads, a ring, so far round of its turn. *)
type mark = Icon of Drawing.icon | Globe | Turning of float
type tab = { value : int; title : string; mark : mark; sound : sound }
type area = Close of int | Mute of int | Add

(* A tab held by the pointer: how far into it, and where it is now. It moves
   once the pointer has gone far enough to mean it. *)
type drag = { held : int; grip : float; at : float; moves : bool }

let height = 2.5
let slack = 0.5
let widest = 18.
let narrowest = 4.

let width ~(size : Drawing.size) tabs =
  let room = size.width -. (height *. size.em) in
  let count = Float.of_int (Int.max 1 (List.length tabs)) in
  Float.round
    (Float.max (narrowest *. size.em)
       (Float.min (widest *. size.em) (room /. count)))

let square ~em ~middle ~side center : Drawing.rect =
  let half = side *. em /. 2. in
  {
    left = center -. half;
    top = middle -. half;
    right = center +. half;
    bottom = middle +. half;
  }

let grey : Drawing.color = Mixed (Panel, Panel_text, 0.5)
let under : Drawing.color = Mixed (Panel, Panel_text, 0.3)

(* What lies under a button of the row while the pointer is on it. *)
let spot ~em square =
  Drawing.fill under (Drawing.rounded ~radius:(em /. 4.) square)

let line color (a : Drawing.point) (b : Drawing.point) =
  Drawing.stroke color ~width:2. [ Move_to a; Line_to b ]

let cross color ({ left; top; right; bottom } : Drawing.rect) =
  [
    line color { x = left; y = top } { x = right; y = bottom };
    line color { x = left; y = bottom } { x = right; y = top };
  ]

let plus ({ left; top; right; bottom } : Drawing.rect) =
  let x = (left +. right) /. 2. and y = (top +. bottom) /. 2. in
  [
    line Panel_text { x; y = top } { x; y = bottom };
    line Panel_text { x = left; y } { x = right; y };
  ]

(* For a tab whose site has no icon. *)
let globe ({ left; top; right; bottom } : Drawing.rect) =
  let x = (left +. right) /. 2. and y = (top +. bottom) /. 2. in
  let radius = ((right -. left) /. 2.) -. 0.5 in
  (* Half an ellipse's control points, so that it is as wide as told. *)
  let bend = radius *. 0.55 *. 4. /. 3. in
  let meridian side : Drawing.path =
    let x' = x +. (side *. bend) in
    [
      Move_to { x; y = y -. radius };
      Curve_to
        ( { x = x'; y = y -. (radius *. 0.6) },
          { x = x'; y = y +. (radius *. 0.6) },
          { x; y = y +. radius } );
    ]
  in
  let line = Drawing.stroke grey ~width:1. in
  [
    line (Drawing.circle { x; y } ~radius);
    line (meridian (-1.));
    line (meridian 1.);
    line [ Move_to { x = x -. radius; y }; Line_to { x = x +. radius; y } ];
  ]

(* As guitype's [Icon_button] draws its own: a quarter of it is seen to turn. *)
let ring ~em ({ left; top; right; bottom } : Drawing.rect) turn =
  let x = (left +. right) /. 2. and y = (top +. bottom) /. 2. in
  let radius = em *. 0.46 and width = em /. 6. and steps = 12 in
  let at step : Drawing.point =
    let part = Float.of_int step /. Float.of_int (4 * steps) in
    let angle = (turn +. part) *. 2. *. Float.pi in
    {
      x = x +. (radius *. Float.sin angle);
      y = y -. (radius *. Float.cos angle);
    }
  in
  [
    Drawing.stroke
      (Faded (Panel_text, 0.15))
      ~width
      (Drawing.circle { x; y } ~radius);
    Drawing.stroke Link ~width
      (Drawing.Move_to (at 0)
      :: List.init steps (fun step -> Drawing.Line_to (at (step + 1))));
  ]

let before ~em place = function
  | Icon icon -> [ Drawing.icon icon place ]
  | Globe -> globe place
  | Turning turn -> ring ~em place turn

(* A tab behind is lower than the one in front, and what is on it too, as is
   the button after them. *)
let middle ~front (size : Drawing.size) =
  (size.height /. 2.) +. if front then 0.5 else 2.5

(* A loudspeaker, and what comes out of it, or a line through it. *)
let speaker ~muted ({ left; top; right; bottom } : Drawing.rect) =
  let wide = right -. left and y = (top +. bottom) /. 2. in
  let x part = left +. (wide *. part) and up part = y -. (wide *. part) in
  let down part = y +. (wide *. part) in
  let wave part : Drawing.path =
    [
      Move_to { x = x (0.5 +. (part /. 2.)); y = up part };
      Curve_to
        ( { x = x (0.6 +. part); y = up (part /. 2.) },
          { x = x (0.6 +. part); y = down (part /. 2.) },
          { x = x (0.5 +. (part /. 2.)); y = down part } );
    ]
  in
  Drawing.fill Panel_text
    [
      Move_to { x = x 0.; y = up 0.16 };
      Line_to { x = x 0.2; y = up 0.16 };
      Line_to { x = x 0.46; y = up 0.4 };
      Line_to { x = x 0.46; y = down 0.4 };
      Line_to { x = x 0.2; y = down 0.16 };
      Line_to { x = x 0.; y = down 0.16 };
      Close;
    ]
  ::
  (if muted then
     cross Panel_text
       ({ left = x 0.62; top = up 0.18; right = x 0.98; bottom = down 0.18 }
         : Drawing.rect)
   else
     List.map
       (fun part -> Drawing.stroke Panel_text ~width:1.5 (wave part))
       [ 0.2; 0.4 ])

let on_tab ~(size : Drawing.size) ~front ~hovered
    (({ left; right; _ } : Drawing.rect), { value; title; mark; sound }) =
  let em = size.em in
  let middle = middle ~front size in
  let close = right -. em in
  let hovered =
    match hovered with
    | Some (Close over) -> over = value
    | Some (Mute _ | Add) | None -> false
  in
  let start = left +. (Look.edge *. em) in
  let side = 7. /. 6. in
  let place = square ~em ~middle ~side (start +. (side *. em /. 2.)) in
  let start = start +. ((side +. 0.6) *. em) in
  let heard = close -. (1.6 *. em) in
  let speaker ~muted =
    [ Drawing.area (square ~em ~middle ~side:1.5 heard) (Mute value) ]
    |> List.append (speaker ~muted (square ~em ~middle ~side:1. heard))
  in
  let sound, text_end =
    match sound with
    | Silent -> ([], close)
    | Playing -> (speaker ~muted:false, heard)
    | Muted -> (speaker ~muted:true, heard)
  in
  before ~em place mark @ sound
  @ [
      Drawing.text Panel_text ~size:em
        ~within:(text_end -. (0.9 *. em) -. start)
        { x = start; y = middle } title;
    ]
  @ (if hovered then [ spot ~em (square ~em ~middle ~side:1.25 close) ] else [])
  @ cross
      (if hovered then Panel_text else grey)
      (square ~em ~middle ~side:0.6 close)
  @ [ Drawing.area (square ~em ~middle ~side:1.7 close) (Close value) ]

(* The tab at a place along the row, and its left edge. *)
let tab_at ~size tabs x =
  let width = width ~size tabs in
  let i = Int.of_float (Float.floor (x /. width)) in
  Option.map
    (fun tab -> (tab, width *. Float.of_int i))
    (if i < 0 then None else List.nth_opt tabs i)

(* Where a held tab is drawn, never past either end of the row's tabs. *)
let left_of ~width ~count { grip; at; _ } =
  Float.max 0. (Float.min (at -. grip) (width *. Float.of_int (count - 1)))

(* The place, counting from 0, that a held tab is nearest to. *)
let place ~size tabs drag =
  let width = width ~size tabs in
  Int.of_float
    (Float.round (left_of ~width ~count:(List.length tabs) drag /. width))

let draw ~tabs ~selected ~hovered ~drag (size : Drawing.size) =
  let width = width ~size tabs in
  let count = List.length tabs in
  let is_moving tab =
    match drag with
    | Some { held; moves; _ } -> moves && held = tab.value
    | None -> false
  in
  let frame i tab : Drawing.rect =
    let left =
      match drag with
      | Some drag when is_moving tab -> left_of ~width ~count drag
      | Some _ | None -> width *. Float.of_int i
    in
    { left; top = 0.; right = left +. width; bottom = size.height }
  in
  let row : Drawing.rect =
    { left = 0.; top = 0.; right = size.width; bottom = size.height }
  in
  let placed = List.mapi (fun i tab -> (frame i tab, tab)) tabs in
  let moving, still = List.partition (fun (_, tab) -> is_moving tab) placed in
  let front =
    List.find_index (fun ((_ : Drawing.rect), tab) -> selected tab.value) still
  in
  let on_tab (frame, tab) =
    on_tab ~size ~front:(selected tab.value) ~hovered (frame, tab)
  in
  let em = size.em and middle = middle ~front:false size in
  let add = (width *. Float.of_int count) +. (height *. em /. 2.) in
  Drawing.tab_row ?front row (List.map fst still)
  :: List.concat_map on_tab still
  @ (match hovered with
    | Some Add -> [ spot ~em (square ~em ~middle ~side:1.5 add) ]
    | Some (Close _ | Mute _) | None -> [])
  @ plus (square ~em ~middle ~side:0.8 add)
  @ [ Drawing.area (square ~em ~middle ~side:height add) Add ]
  @ List.concat_map
      (fun (frame, tab) ->
        Drawing.tab_row ~front:0 frame [ frame ] :: on_tab (frame, tab))
      moving

let make ~tabs ~selected ~on_select ~on_move ~on_close ~on_mute ~on_add () =
  let hovered, set_hovered = R.create_signal None in
  let drag, set_drag = R.create_signal None in
  let measured = ref None in
  let follow size (at : Drawing.point) drag =
    let far = Float.abs (at.x -. drag.at) > slack *. size.Drawing.em in
    if drag.moves || far then (
      let drag = { drag with at = at.x; moves = true } in
      R.set set_drag (Some drag);
      on_move drag.held (place ~size (R.get tabs) drag))
  in
  let press size (at : Drawing.point) =
    Option.iter
      (fun (tab, left) ->
        R.set set_drag
          (Some
             { held = tab.value; grip = at.x -. left; at = at.x; moves = false });
        on_select tab.value)
      (tab_at ~size (R.get tabs) at.x)
  in
  Canvas.make
    ~width:(R.Const (narrowest *. 2.))
    ~height:(R.Const (fun (_ : Drawing.size) -> height))
    ~draw:
      (R.Derived
         (fun () ->
           draw ~tabs:(R.get tabs) ~selected:(R.get selected)
             ~hovered:(R.get hovered) ~drag:(R.get drag)))
    ~on_size:(fun size -> measured := Some size)
    ~on_press:(function
      | Close value -> on_close value
      | Mute value -> on_mute value
      | Add -> on_add ())
    ~on_pointer:(fun what at ->
      match (what, !measured) with
      | (Pressed | Double_pressed), Some size -> press size at
      | Dragged, Some size -> Option.iter (follow size at) (R.get drag)
      | Released, _ -> R.set set_drag None
      | (Pressed | Double_pressed | Dragged), None
      | (Secondary_pressed | Scrolled _), _ ->
          ())
    ~on_hover:(R.set set_hovered)
    ~tip:(function
      | Close _ -> "Close tab" | Mute _ -> "Mute or unmute" | Add -> "New tab")
    ()
