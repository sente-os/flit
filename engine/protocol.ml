module Live = Guitype.Live

type tab = int
type question = int
type prompt = { text : string; default : string }
type choice = { item : int; selected : bool; label : string }

type pressed = {
  editable : bool;
  link : string option;
  image : string option;
  selection : string option;
}

type privacy = Ordinary | Private
type steer = Pause | Resume | Cancel | Retry | Forget
type consent = Always | Once | Never | Later
type sound = Silent | Playing | Muted
type permission = Camera | Geolocation | Microphone | Notifications

type allowed = {
  camera : consent;
  microphone : consent;
  notifications : consent;
}

type safety = Encrypted | Plain | Unknown
type connection = { safety : safety; origin : string }
type colours = Light | Dark
type autoplay = Aloud | Quiet | Still

type setting =
  | Standard_zoom of int
  | Colours of colours
  | Autoplay of autoplay
  | May_ask of permission * bool
  | Block_adverts of bool
  | Do_not_sell of bool

type kept = Copies | Site_data | Answers | Downloads
type notice = { title : string; text : string; site : string }
type state = Going | Paused | Done | Stopped | Failed

type download = {
  number : int;
  state : state;
  got : int;
  size : int option;
  speed : int;
  resumes : bool;
  retries : bool;
  path : string;
}

type edit = Undo | Redo | Cut | Copy | Paste | Select_all
type zoom = In | Out | Actual_size
type found = { at : int; of_ : int }
type size = { width : int; height : int; scale : float }

type command =
  | New of tab * privacy
  | Close of tab
  | Show of tab
  | Hide of tab
  | Size of tab * size
  | Filled of tab * bool
  | Unfill of tab
  | Mute of tab
  | Open of tab * string
  | Reload of tab
  | Refetch of tab
  | Stop of tab
  | Go of tab * int
  | Shown of tab
  | Edit of tab * edit
  | Alerted of tab
  | Confirmed of tab * bool
  | Prompted of tab * string option
  | Answer of tab * question * bool
  | Permit of tab * question * consent
  | Let of tab * permission * consent * string
  | Chosen of tab * question * int option
  | Picked of tab * string list
  | Download of tab * string
  | Copy_image of tab
  | Place of question * string option
  | Steer of int * steer
  | Search_with of string
  | Set of setting
  | Clear of kept
  | Icons of string
  | Zoom of tab * zoom
  | Find of tab * string
  | Find_next of tab
  | Find_previous of tab
  | Find_end of tab
  | Tabs of tab list * int
  | Arranged of question
  | Install of string
  | Enable of string * bool
  | Review of string
  | Remove of string
  | Options of tab * string
  | Accept of question * bool
  | Grant of question * bool
  | Press of tab * string
  | Popup_shown of tab
  | Popup_closed of tab

type history = { back : bool; forward : bool }

type installed = {
  id : string;
  name : string;
  version : string;
  enabled : bool;
  to_review : bool;
  waits : bool;
  has_options : bool;
  trouble : string option;
  may : string;
}

type badge = {
  text : string;
  ground : Guitype.Color.t option;
  ink : Guitype.Color.t option;
}

type button = {
  extension : string;
  tab : tab option;
  name : string;
  picture : string option;
  badge : badge option;
  enabled : bool;
  page_only : bool;
}

type extent = { across : int; down : int }

type event =
  | Ready
  | Title of tab * string
  | Address of tab * string
  | Connection of tab * connection
  | Allowed of tab * allowed
  | Loading of tab * bool
  | History of tab * history
  | Frame of tab * Live.frame
  | Cursor of tab * Live.cursor
  | Wants of tab * string
  | Opened of tab * bool
  | Closed of tab
  | Fill of tab * bool
  | Sound of tab * sound
  | Crashed of tab * bool
  | Permission of tab * question * permission * string
  | Outside of tab * question * string
  | Notice of int * notice
  | Alert of tab * string
  | Confirm of tab * string
  | Prompt of tab * prompt
  | Leave of tab * question
  | Choose of tab * question * choice list list
  | Menu of tab * pressed
  | Files of tab * bool
  | Where of question * string
  | Downloading of download
  | Forgotten of int
  | Zoomed of tab * int
  | Found of tab * found
  | Visited of tab * string * string
  | Icon of tab * string option
  | Trouble of string
  | Move of tab * int
  | Select of tab
  | Arrange of question
  | Offered of question * bool * string
  | Asks_more of question * string
  | Pick_extension
  | Buttons of button list
  | Installed of installed list
  | Popup of tab * tab * extent * string
  | Popup_size of tab * extent
  | Popup_ready of tab
  | Popup_gone of tab
  | Told of string * string

let on_one_line = String.map (function '\n' | '\r' -> ' ' | c -> c)

let escape text =
  let plain = Buffer.create (String.length text) in
  String.iter
    (function
      | '\\' -> Buffer.add_string plain {|\\|}
      | '\n' -> Buffer.add_string plain {|\n|}
      | '\t' -> Buffer.add_string plain {|\t|}
      | c -> Buffer.add_char plain c)
    text;
  Buffer.contents plain

let unescape text =
  let plain = Buffer.create (String.length text) in
  let escaped =
    String.fold_left
      (fun escaped c ->
        match (escaped, c) with
        | false, '\\' -> true
        | true, 'n' ->
            Buffer.add_char plain '\n';
            false
        | true, 't' ->
            Buffer.add_char plain '\t';
            false
        | (true | false), c ->
            Buffer.add_char plain c;
            false)
      false text
  in
  if escaped then Buffer.add_char plain '\\';
  Buffer.contents plain

let edit = function
  | Undo -> "undo"
  | Redo -> "redo"
  | Cut -> "cut"
  | Copy -> "copy"
  | Paste -> "paste"
  | Select_all -> "select"

let zoom = function In -> "in" | Out -> "out" | Actual_size -> "actual"

let steer = function
  | Pause -> "pause"
  | Resume -> "resume"
  | Cancel -> "cancel"
  | Retry -> "retry"
  | Forget -> "forget"

let consent = function
  | Always -> "always"
  | Once -> "once"
  | Never -> "never"
  | Later -> "later"

let permission_name = function
  | Camera -> "camera"
  | Geolocation -> "geolocation"
  | Microphone -> "microphone"
  | Notifications -> "notifications"

let setting = function
  | Standard_zoom zoom -> Printf.sprintf "zoom %d" zoom
  | Colours Light -> "colours light"
  | Colours Dark -> "colours dark"
  | Autoplay Aloud -> "autoplay aloud"
  | Autoplay Quiet -> "autoplay quiet"
  | Autoplay Still -> "autoplay still"
  | May_ask (what, may) ->
      Printf.sprintf "%s %d" (permission_name what) (Bool.to_int may)
  | Block_adverts on -> Printf.sprintf "adverts %d" (Bool.to_int on)
  | Do_not_sell on -> Printf.sprintf "signal %d" (Bool.to_int on)

let kept = function
  | Copies -> "copies"
  | Site_data -> "sites"
  | Answers -> "answers"
  | Downloads -> "downloads"

let line = function
  | New (tab, Ordinary) -> Printf.sprintf "new %d 0" tab
  | New (tab, Private) -> Printf.sprintf "new %d 1" tab
  | Close tab -> Printf.sprintf "close %d" tab
  | Show tab -> Printf.sprintf "show %d" tab
  | Hide tab -> Printf.sprintf "hide %d" tab
  | Size (tab, { width; height; scale }) ->
      Printf.sprintf "size %d %d %d %g" tab width height scale
  | Filled (tab, whole) -> Printf.sprintf "filled %d %d" tab (Bool.to_int whole)
  | Unfill tab -> Printf.sprintf "unfill %d" tab
  | Mute tab -> Printf.sprintf "mute %d" tab
  | Open (tab, address) -> Printf.sprintf "open %d %s" tab (on_one_line address)
  | Reload tab -> Printf.sprintf "reload %d" tab
  | Refetch tab -> Printf.sprintf "refetch %d" tab
  | Stop tab -> Printf.sprintf "stop %d" tab
  | Go (tab, pages) -> Printf.sprintf "go %d %d" tab pages
  | Shown tab -> Printf.sprintf "shown %d" tab
  | Edit (tab, what) -> Printf.sprintf "edit %d %s" tab (edit what)
  | Alerted tab -> Printf.sprintf "alerted %d" tab
  | Confirmed (tab, yes) ->
      Printf.sprintf "confirmed %d %d" tab (Bool.to_int yes)
  | Prompted (tab, None) -> Printf.sprintf "prompted %d" tab
  | Prompted (tab, Some text) ->
      Printf.sprintf "prompted %d %s" tab (escape text)
  | Answer (tab, question, yes) ->
      Printf.sprintf "answer %d %d %d" tab question (Bool.to_int yes)
  | Permit (tab, question, answer) ->
      Printf.sprintf "permit %d %d %s" tab question (consent answer)
  | Let (tab, what, answer, site) ->
      Printf.sprintf "let %d %s %s %s" tab (permission_name what)
        (consent answer) site
  | Chosen (tab, list, None) -> Printf.sprintf "chosen %d %d" tab list
  | Chosen (tab, list, Some item) ->
      Printf.sprintf "chosen %d %d %d" tab list item
  | Picked (tab, paths) ->
      Printf.sprintf "files %d %s" tab
        (String.concat "\t" (List.map escape paths))
  | Download (tab, address) ->
      Printf.sprintf "download %d %s" tab (on_one_line address)
  | Copy_image tab -> Printf.sprintf "copy-image %d" tab
  | Place (question, None) -> Printf.sprintf "place %d" question
  | Place (question, Some path) ->
      Printf.sprintf "place %d %s" question (on_one_line path)
  | Steer (download, how) -> Printf.sprintf "%s %d" (steer how) download
  | Search_with engine -> "search " ^ on_one_line engine
  | Set what -> "set " ^ setting what
  | Clear what -> "clear " ^ kept what
  | Icons folder -> "icons " ^ on_one_line folder
  | Zoom (tab, step) -> Printf.sprintf "zoom %d %s" tab (zoom step)
  | Find (tab, text) -> Printf.sprintf "find %d %s" tab (escape text)
  | Find_next tab -> Printf.sprintf "find-next %d" tab
  | Find_previous tab -> Printf.sprintf "find-previous %d" tab
  | Find_end tab -> Printf.sprintf "find-end %d" tab
  | Tabs (tabs, shown) ->
      String.concat " " ("tabs" :: List.map string_of_int (shown :: tabs))
  | Arranged question -> Printf.sprintf "arranged %d" question
  | Install path -> "install " ^ on_one_line path
  | Enable (extension, true) -> "enable " ^ extension
  | Enable (extension, false) -> "disable " ^ extension
  | Review extension -> "review " ^ extension
  | Remove extension -> "remove " ^ extension
  | Options (tab, extension) -> Printf.sprintf "options %d %s" tab extension
  | Accept (question, yes) ->
      Printf.sprintf "accept %d %d" question (Bool.to_int yes)
  | Grant (question, yes) ->
      Printf.sprintf "grant %d %d" question (Bool.to_int yes)
  | Press (tab, extension) -> Printf.sprintf "press %d %s" tab extension
  | Popup_shown tab -> Printf.sprintf "popup-shown %d" tab
  | Popup_closed tab -> Printf.sprintf "popup-closed %d" tab

let cut line =
  match String.index_opt line ' ' with
  | Some i ->
      (String.sub line 0 i, String.sub line (i + 1) (String.length line - i - 1))
  | None -> (line, "")

let cursor : string -> Live.cursor = function
  | "Hidden" -> Hidden
  | "Crosshair" | "Eyedropper" -> Crosshair
  | "IBeam" -> Text
  | "ResizeHorizontal" | "ResizeColumn" -> Resize_across
  | "ResizeVertical" | "ResizeRow" -> Resize_down
  | "ResizeDiagonalTLBR" -> Resize_falling
  | "ResizeDiagonalBLTR" -> Resize_rising
  | "Hand" -> Hand
  | "Help" -> Help
  | "OpenHand" -> Grab
  | "Drag" -> Grabbing
  | "DragCopy" -> Copy
  | "DragLink" -> Link
  | "Move" -> Move
  | "Wait" -> Wait
  | "Progress" -> Progress
  | "Disallowed" -> Forbidden
  | "ZoomIn" -> Zoom_in
  | "ZoomOut" -> Zoom_out
  | _ -> Arrow

let numbers text = List.map int_of_string_opt (String.split_on_char ' ' text)

let choice field =
  let item, rest = cut field in
  let selected, label = cut rest in
  Option.map
    (fun item ->
      { item; selected = String.equal selected "1"; label = unescape label })
    (int_of_string_opt item)

let choices fields =
  let group, groups =
    List.fold_right
      (fun field (group, groups) ->
        if String.equal field "-" then ([], group :: groups)
        else (Option.to_list (choice field) @ group, groups))
      fields ([], [])
  in
  List.filter (fun group -> not (List.is_empty group)) (group :: groups)

let given field = if String.equal field "" then None else Some (unescape field)

let state = function
  | "going" -> Some Going
  | "paused" -> Some Paused
  | "done" -> Some Done
  | "stopped" -> Some Stopped
  | "failed" -> Some Failed
  | _ -> None

let downloading number rest =
  let status, rest = cut rest in
  let got, rest = cut rest in
  let size, rest = cut rest in
  let speed, rest = cut rest in
  let resumes, rest = cut rest in
  let retries, path = cut rest in
  match
    ( state status,
      int_of_string_opt got,
      int_of_string_opt size,
      int_of_string_opt speed )
  with
  | Some state, Some got, Some size, Some speed ->
      let size = if size > 0 then Some size else None in
      let resumes = String.equal resumes "1" in
      let retries = String.equal retries "1" in
      let path = unescape path in
      Some
        (Downloading { number; state; got; size; speed; resumes; retries; path })
  | _ -> None

let permission tab rest =
  let question, rest = cut rest in
  let name, site = cut rest in
  let name =
    match name with
    | "camera" -> Some Camera
    | "geolocation" -> Some Geolocation
    | "microphone" -> Some Microphone
    | "notifications" -> Some Notifications
    | _ -> None
  in
  match (int_of_string_opt question, name) with
  | Some question, Some name ->
      Some (Permission (tab, question, name, unescape site))
  | _ -> None

let allowed tab rest =
  let consent = function
    | "always" -> Some Always
    | "once" -> Some Once
    | "never" -> Some Never
    | "later" -> Some Later
    | _ -> None
  in
  match List.map consent (String.split_on_char ' ' rest) with
  | [ Some camera; Some microphone; Some notifications ] ->
      Some (Allowed (tab, { camera; microphone; notifications }))
  | _ -> None

let connection tab rest =
  let safety, origin = cut rest in
  Option.map
    (fun safety -> Connection (tab, { safety; origin }))
    (match safety with
    | "encrypted" -> Some Encrypted
    | "plain" -> Some Plain
    | "unknown" -> Some Unknown
    | _ -> None)

let colour text =
  Option.map
    (fun rgb -> Guitype.Color.of_hex (rgb land 0xffffff))
    (int_of_string_opt ("0x" ^ text))

let rec buttons = function
  | extension :: tab :: how :: name :: picture :: badge :: ground :: ink :: rest
    ->
      let badge =
        Option.map
          (fun text -> { text; ground = colour ground; ink = colour ink })
          (given badge)
      in
      {
        extension = unescape extension;
        tab =
          Option.bind (int_of_string_opt tab) (function
            | 0 -> None
            | tab -> Some tab);
        name = unescape name;
        picture = given picture;
        badge;
        enabled = String.contains how 'e';
        page_only = String.contains how 'p';
      }
      :: buttons rest
  | _ -> []

let rec installed = function
  | id :: name :: version :: how :: trouble :: may :: rest ->
      {
        id = unescape id;
        name = unescape name;
        version = unescape version;
        enabled = String.contains how 'e';
        to_review = String.contains how 'r';
        waits = String.contains how 'u';
        has_options = String.contains how 'o';
        trouble = given trouble;
        may = unescape may;
      }
      :: installed rest
  | _ -> []

let event line =
  let what, rest = cut line in
  if String.equal what "ready" then Some Ready
  else if String.equal what "trouble" then Some (Trouble (unescape rest))
  else if String.equal what "pick-extension" then Some Pick_extension
  else if String.equal what "buttons" then
    Some (Buttons (buttons (String.split_on_char '\t' rest)))
  else if String.equal what "installed" then
    Some (Installed (installed (String.split_on_char '\t' rest)))
  else if String.equal what "told" then
    match String.split_on_char '\t' rest with
    | [ title; text ] -> Some (Told (unescape title, unescape text))
    | _ -> None
  else
    let tab, rest = cut rest in
    Option.bind (int_of_string_opt tab) (fun tab ->
        match (what, numbers rest) with
        | "title", _ -> Some (Title (tab, rest))
        | "address", _ -> Some (Address (tab, rest))
        | "wants", _ -> Some (Wants (tab, rest))
        | "opened", [ Some opened; Some shown ] ->
            Some (Opened (opened, shown = 1))
        | "closed", _ -> Some (Closed tab)
        | "fill", [ Some whole ] -> Some (Fill (tab, whole = 1))
        | "crashed", [ Some down ] -> Some (Crashed (tab, down = 1))
        | "sound", _ ->
            Option.map
              (fun sound -> Sound (tab, sound))
              (match rest with
              | "silent" -> Some Silent
              | "playing" -> Some Playing
              | "muted" -> Some Muted
              | _ -> None)
        | "permission", _ -> permission tab rest
        | "connection", _ -> connection tab rest
        | "allowed", _ -> allowed tab rest
        | "outside", _ ->
            let question, program = cut rest in
            Option.map
              (fun question -> Outside (tab, question, unescape program))
              (int_of_string_opt question)
        | "notice", _ -> (
            match List.map unescape (String.split_on_char '\t' rest) with
            | [ title; text; site ] ->
                Some (Notice (tab, { title; text; site }))
            | _ -> None)
        | "alert", _ -> Some (Alert (tab, unescape rest))
        | "confirm", _ -> Some (Confirm (tab, unescape rest))
        | "prompt", _ -> (
            match String.split_on_char '\t' rest with
            | [ default; text ] ->
                let default = unescape default and text = unescape text in
                Some (Prompt (tab, { text; default }))
            | _ -> None)
        | "leave", [ Some question ] -> Some (Leave (tab, question))
        | "choose", _ ->
            let list, items = cut rest in
            Option.map
              (fun list ->
                Choose (tab, list, choices (String.split_on_char '\t' items)))
              (int_of_string_opt list)
        | "menu", _ -> (
            let editable, rest = cut rest in
            match String.split_on_char '\t' rest with
            | [ link; image; selection ] ->
                let editable = String.equal editable "1" in
                let link = given link and image = given image in
                let selection = given selection in
                Some (Menu (tab, { editable; link; image; selection }))
            | _ -> None)
        | "files", [ Some several ] -> Some (Files (tab, several = 1))
        | "where", _ -> Some (Where (tab, unescape rest))
        | "download", _ -> downloading tab rest
        | "forgotten", _ -> Some (Forgotten tab)
        | "zoomed", [ Some hundredths ] -> Some (Zoomed (tab, hundredths))
        | "found", [ Some at; Some of_ ] -> Some (Found (tab, { at; of_ }))
        | "visited", _ -> (
            match String.split_on_char '\t' rest with
            | [ address; title ] ->
                Some (Visited (tab, unescape address, unescape title))
            | _ -> None)
        | "icon", _ -> Some (Icon (tab, given rest))
        | "move", [ Some place ] -> Some (Move (tab, place))
        | "select", _ -> Some (Select tab)
        | "arrange", _ -> Some (Arrange tab)
        | "offered", _ ->
            let update, text = cut rest in
            Some (Offered (tab, String.equal update "1", unescape text))
        | "popup", Some owner :: Some across :: Some down :: _ ->
            let _, rest = cut rest in
            let _, rest = cut rest in
            let _, extension = cut rest in
            Some (Popup (tab, owner, { across; down }, extension))
        | "popup-size", [ Some across; Some down ] ->
            Some (Popup_size (tab, { across; down }))
        | "popup-ready", _ -> Some (Popup_ready tab)
        | "popup-gone", _ -> Some (Popup_gone tab)
        | "asks-more", _ -> Some (Asks_more (tab, unescape rest))
        | "cursor", _ -> Some (Cursor (tab, cursor rest))
        | "loading", [ Some loading ] -> Some (Loading (tab, loading = 1))
        | "history", [ Some back; Some forward ] ->
            Some (History (tab, { back = back = 1; forward = forward = 1 }))
        | "frame", [ Some memory; Some stride; Some width; Some height ] ->
            Some (Frame (tab, { memory; stride; width; height }))
        | _ -> None)

type buttons = int

let no_buttons = 0

let bit : Live.button -> int = function
  | Primary -> 1
  | Secondary -> 2
  | Middle -> 4
  | Back -> 8
  | Forward -> 16

let modifiers ({ shift; control; command; option = _ } : Live.held) =
  (if control then 1 else 0)
  lor (if command then 2 else 0)
  lor if shift then 4 else 0

let code_point text =
  if String.equal text "" then 0
  else Uchar.to_int (Uchar.utf_decode_uchar (String.get_utf_8_uchar text 0))

let rec named : Guitype.Key.t -> string * int = function
  | Left -> ("Left", 0)
  | Right -> ("Right", 0)
  | Up -> ("Up", 0)
  | Down -> ("Down", 0)
  | Page_up -> ("PageUp", 0)
  | Page_down -> ("PageDown", 0)
  | Home -> ("Home", 0)
  | End -> ("End", 0)
  | Enter -> ("Return", 10)
  | Escape -> ("Escape", 0)
  | Backspace -> ("Backspace", 8)
  | Delete -> ("Delete", 127)
  | Char c -> ("-", Char.code c)
  | Command key -> named key

let key : Live.key -> string * int = function
  | Tab -> ("Tab", 9)
  | Insert -> ("Insert", 0)
  | Function n -> (Printf.sprintf "F%d" n, 0)
  | Named key -> named key
  | Text text -> ("-", code_point text)

(* What a step of the wheel scrolls, in points, as most browsers have it. *)
let step = 100.

let input tab ~scale buttons : Live.event -> buttons * string option =
  let mouse what (x, y) button buttons held clicks =
    Some
      (Printf.sprintf "mouse %d %s %d %d %d %d %d %d" tab what x y button
         buttons (modifiers held) clicks)
  in
  let typed what pressed held =
    let name, code_point = key pressed in
    Some
      (Printf.sprintf "key %d %s %s %d %d" tab what name code_point
         (modifiers held))
  in
  function
  | Moved (x, y, held) -> (buttons, mouse "move" (x, y) 0 buttons held 0)
  | Pressed (button, x, y, clicks, held) ->
      let buttons = buttons lor bit button in
      (buttons, mouse "down" (x, y) (bit button) buttons held clicks)
  | Released (button, x, y, held) ->
      let buttons = buttons land lnot (bit button) in
      (buttons, mouse "up" (x, y) (bit button) buttons held 1)
  | Scrolled (across, down, x, y, held) ->
      let pixels steps = steps *. step *. scale in
      ( buttons,
        Some
          (Printf.sprintf "wheel %d %d %d %g %g %d" tab x y (pixels across)
             (pixels down) (modifiers held)) )
  | Key_down (pressed, repeats, held) ->
      (buttons, typed (if repeats then "again" else "down") pressed held)
  | Key_up (pressed, held) -> (buttons, typed "up" pressed held)
  | Focused focused ->
      (buttons, Some (Printf.sprintf "focus %d %d" tab (Bool.to_int focused)))
  | Resized _ | Shown | Left -> (buttons, None)
