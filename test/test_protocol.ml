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
  is "tabs 1 1 -1 3" (Tabs ([ 1; -1; 3 ], 1));
  is "arranged 4" (Arranged 4);
  is "install /boot/home/a b.xpi" (Install "/boot/home/a b.xpi");
  is "accept 5 1" (Accept (5, true));
  is "grant 6 0" (Grant (6, false));
  heard "move -1 2" (function Move (-1, 2) -> true | _ -> false);
  heard "select 3" (function Select 3 -> true | _ -> false);
  heard "arrange 4" (function Arrange 4 -> true | _ -> false);
  heard "offered 5 0 Add it?\\n• Read pages" (function
    | Offered (5, false, "Add it?\n• Read pages") -> true
    | _ -> false);
  heard "asks-more 6 More?" (function
    | Asks_more (6, "More?") -> true
    | _ -> false);
  is "press 2 {a-b}" (Press (2, "{a-b}"));
  is "popup-shown -2" (Popup_shown (-2));
  is "popup-closed -2" (Popup_closed (-2));
  heard "buttons " (function Buttons [] -> true | _ -> false);
  heard
    "buttons {a}\t0\te\tA name\t/a.png\t\t\t\t{a}\t-3\tp\tA \
     name\t\t12\tff8000\t" (function
    | Buttons
        [
          {
            extension = "{a}";
            tab = None;
            name = "A name";
            picture = Some "/a.png";
            badge = None;
            enabled = true;
            page_only = false;
          };
          {
            tab = Some -3;
            picture = None;
            badge = Some { text = "12"; ground = Some ground; ink = None };
            enabled = false;
            page_only = true;
            _;
          };
        ] ->
        ground = Guitype.Color.rgb ~red:255 ~green:128 ~blue:0
    | _ -> false);
  heard "popup -2 1 480 600 {a-b}" (function
    | Popup (-2, 1, { across = 480; down = 600 }, "{a-b}") -> true
    | _ -> false);
  heard "popup-size -2 300 200" (function
    | Popup_size (-2, { across = 300; down = 200 }) -> true
    | _ -> false);
  heard "popup-ready -2" (function Popup_ready -2 -> true | _ -> false);
  heard "popup-gone -2" (function Popup_gone -2 -> true | _ -> false);
  is "enable {a-b}" (Enable ("{a-b}", true));
  is "disable {a-b}" (Enable ("{a-b}", false));
  is "review {a-b}" (Review "{a-b}");
  is "remove {a-b}" (Remove "{a-b}");
  is "options 2 {a-b}" (Options (2, "{a-b}"));
  heard "installed " (function Installed [] -> true | _ -> false);
  heard
    "installed {a}\tA name\t1.2\teo\t\tRead pages\t{b}\tB\t3\tru\tIt broke.\t"
    (function
    | Installed
        [
          {
            id = "{a}";
            name = "A name";
            version = "1.2";
            enabled = true;
            to_review = false;
            waits = false;
            has_options = true;
            trouble = None;
            may = "Read pages";
          };
          {
            id = "{b}";
            enabled = false;
            to_review = true;
            waits = true;
            has_options = false;
            trouble = Some "It broke.";
            _;
          };
        ] ->
        true
    | _ -> false);
  heard "pick-extension" (function Pick_extension -> true | _ -> false);
  heard "told Not added\tIt is not signed." (function
    | Told ("Not added", "It is not signed.") -> true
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
