module Live = Guitype.Live
module Protocol = Engine.Protocol

let check = Alcotest.(check (option string))

let none : Live.held =
  { shift = false; control = false; option = false; command = false }

let typed ?(held = none) key =
  snd
    (Protocol.input 1 ~scale:1. Protocol.no_buttons
       (Key_down (key, false, held)))

let commands () =
  let is line command =
    Alcotest.(check string) line line (Protocol.line command)
  in
  is "open 3 haiku os" (Open (3, "haiku os"));
  is "open 3 one new 9" (Open (3, "one\nnew 9"));
  is "new 2 1" (New (2, Private));
  is "size 2 800 600 1.5" (Size (2, { width = 800; height = 600; scale = 1.5 }));
  is "filled 2 0" (Filled (2, false));
  is "permit 1 8 once" (Permit (1, 8, Once));
  is "resume 4" (Steer (4, Resume));
  is "search Brave" (Search_with "Brave");
  is "set zoom 110" (Set (Standard_zoom 110));
  is "set microphone 0" (Set (May_ask (Microphone, false)));
  is "clear sites" (Clear Site_data);
  is "go 1 -1" (Go (1, -1));
  is "refetch 1" (Refetch 1)

let events () =
  let heard line (expected : Protocol.event option) =
    Alcotest.(check bool)
      line true
      (match (Protocol.event line, expected) with
      | Some (Title (a, b)), Some (Title (c, d))
      | Some (Address (a, b)), Some (Address (c, d)) ->
          a = c && String.equal b d
      | Some (History (a, b)), Some (History (c, d)) ->
          a = c && b.back = d.back && b.forward = d.forward
      | Some (Frame (a, b)), Some (Frame (c, d)) ->
          a = c && b.memory = d.memory && b.stride = d.stride
          && b.width = d.width && b.height = d.height
      | None, None -> true
      | _ -> false)
  in
  heard "title 1 Home | Haiku Project"
    (Some (Title (1, "Home | Haiku Project")));
  heard "title 1 " (Some (Title (1, "")));
  heard "address 2 https://a.org/" (Some (Address (2, "https://a.org/")));
  heard "history 1 1 0" (Some (History (1, { back = true; forward = false })));
  heard "frame 1 77 3200 800 600"
    (Some (Frame (1, { memory = 77; stride = 3200; width = 800; height = 600 })));
  heard "frame 1 77 3200 800" None;
  heard "frame x 77 3200 800 600" None;
  heard "" None;
  heard "nothing 1 2" None

let questions () =
  let is line command =
    Alcotest.(check string) line line (Protocol.line command)
  in
  is {|prompted 1 a\tb\\n|} (Prompted (1, Some "a\tb\\n"));
  is "prompted 1" (Prompted (1, None));
  is "chosen -1 7 3" (Chosen (-1, 7, Some 3));
  is "chosen -1 7" (Chosen (-1, 7, None));
  is "files 1 /a b\t/c" (Picked (1, [ "/a b"; "/c" ]));
  is "place 4 /boot/home/a b" (Place (4, Some "/boot/home/a b"));
  is "place 4" (Place (4, None));
  is {|find 1 a\tb|} (Find (1, "a\tb"));
  is "zoom 1 actual" (Zoom (1, Actual_size));
  let heard line expected =
    Alcotest.(check bool)
      line true
      (Option.fold (Protocol.event line) ~none:false ~some:expected)
  in
  heard {|alert 2 one\ntwo \\n|} (function
    | Alert (2, text) -> String.equal text "one\ntwo \\n"
    | _ -> false);
  heard "prompt 2 Ann\tName?" (function
    | Prompt (2, { text = "Name?"; default = "Ann" }) -> true
    | _ -> false);
  heard "choose 1 9 1 0 One\t2 1 Two words\t-\t3 0 Three" (function
    | Choose (1, 9, [ [ one; two ]; [ three ] ]) ->
        one.item = 1 && two.selected
        && String.equal two.label "Two words"
        && three.item = 3
    | _ -> false);
  heard "menu 1 0 https://a.org/\t\t" (function
    | Menu
        ( 1,
          {
            editable = false;
            link = Some "https://a.org/";
            image = None;
            selection = None;
          } ) ->
        true
    | _ -> false);
  heard "found 1 2 12" (function
    | Found (1, { at = 2; of_ = 12 }) -> true
    | _ -> false);
  heard "visited 1 https://a.org/\tA page" (function
    | Visited (1, "https://a.org/", "A page") -> true
    | _ -> false);
  heard "icon 1 " (function Icon (1, None) -> true | _ -> false);
  heard "opened 1 -1 1" (function Opened (-1, true) -> true | _ -> false);
  heard "download 3 paused 5 0 7 1 0 /boot/home/a b" (function
    | Downloading
        {
          number = 3;
          state = Paused;
          got = 5;
          size = None;
          speed = 7;
          resumes = true;
          retries = false;
          path;
        } ->
        String.equal path "/boot/home/a b"
    | _ -> false);
  heard "connection 2 encrypted https://a.org" (function
    | Connection (2, { safety = Encrypted; origin = "https://a.org" }) -> true
    | _ -> false);
  heard "allowed 2 always once later" (function
    | Allowed (2, { camera = Always; microphone = Once; notifications = Later })
      ->
        true
    | _ -> false);
  is "let 2 camera never https://a.org"
    (Let (2, Camera, Never, "https://a.org"));
  heard "connection 2 plain http://a.org" (function
    | Connection (2, { safety = Plain; origin = "http://a.org" }) -> true
    | _ -> false);
  heard "connection 2 unknown " (function
    | Connection (2, { safety = Unknown; origin = "" }) -> true
    | _ -> false);
  heard "fill 2 1" (function Fill (2, true) -> true | _ -> false);
  heard "sound 2 muted" (function Sound (2, Muted) -> true | _ -> false);
  heard "permission 2 5 camera https://a.org" (function
    | Permission (2, 5, Camera, "https://a.org") -> true
    | _ -> false);
  heard "notice 7 New mail\tFrom\\nAnn\thttps://a.org" (function
    | Notice
        (7, { title = "New mail"; text = "From\nAnn"; site = "https://a.org" })
      ->
        true
    | _ -> false);
  let unheard line =
    Alcotest.(check bool) line true (Option.is_none (Protocol.event line))
  in
  unheard "permission 2 5 bluetooth https://a.org";
  unheard "allowed 2 always once";
  unheard "allowed 2 always once perhaps";
  unheard "sound 2 loud";
  unheard "connection 2 safe https://a.org"

let the_pointer () =
  let buttons, pressed =
    Protocol.input 1 ~scale:2. Protocol.no_buttons
      (Pressed (Primary, 10, 20, 2, { none with shift = true }))
  in
  check "pressed" (Some "mouse 1 down 10 20 1 1 4 2") pressed;
  let buttons, moved =
    Protocol.input 1 ~scale:2. buttons (Moved (11, 20, none))
  in
  check "moved, held" (Some "mouse 1 move 11 20 0 1 0 0") moved;
  let buttons, _ =
    Protocol.input 1 ~scale:2. buttons (Released (Primary, 11, 20, none))
  in
  check "moved, let go" (Some "mouse 1 move 12 20 0 0 0 0")
    (snd (Protocol.input 1 ~scale:2. buttons (Moved (12, 20, none))));
  check "the wheel" (Some "wheel 1 5 6 0 -200 0")
    (snd (Protocol.input 1 ~scale:2. buttons (Scrolled (0., -1., 5, 6, none))))

let keys () =
  check "a letter" (Some "key 1 down - 97 0") (typed (Text "a"));
  check "one past ASCII" (Some "key 1 down - 233 0") (typed (Text "\u{e9}"));
  check "Enter" (Some "key 1 down Return 10 0") (typed (Named Enter));
  check "Tab" (Some "key 1 down Tab 9 4")
    (typed ~held:{ none with shift = true } Tab);
  check "Command is the web's Control" (Some "key 1 down - 99 2")
    (typed ~held:{ none with command = true } (Text "c"))

let () =
  Alcotest.run "protocol"
    [
      ( "protocol",
        [
          Alcotest.test_case "commands" `Quick commands;
          Alcotest.test_case "events" `Quick events;
          Alcotest.test_case "questions" `Quick questions;
          Alcotest.test_case "the pointer" `Quick the_pointer;
          Alcotest.test_case "keys" `Quick keys;
        ] );
    ]
