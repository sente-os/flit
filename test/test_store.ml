module History = Store.History
module Seek = Store.Seek
module Bookmarks = Store.Bookmarks
module Session = Store.Session

let instant seconds =
  Option.value (Ptime.of_float_s seconds) ~default:Ptime.epoch

let visit seconds address title : History.page =
  { at = instant seconds; address; title; path = address; count = 1 }

let titles visits = List.map (fun (v : History.page) -> v.title) visits
let check = Alcotest.(check (list string))

let with_file f =
  let path = Filename.temp_file "flit" "history" in
  Fun.protect ~finally:(fun () -> Sys.remove path) (fun () -> f path)

let missing () =
  check "no file" [] (titles (History.read "/nowhere/at/all"));
  Alcotest.(check int)
    "no folder" 0
    (List.length (Bookmarks.all "/nowhere/at/all"))

let found () =
  let visits =
    [ visit 2. "https://haiku-os.org/" "Home"; visit 1. "https://b.org/" "Bee" ]
  in
  let found text = titles (History.matching text visits) in
  check "nothing asked" [ "Home"; "Bee" ] (found " ");
  check "by address and title" [ "Home" ] (found "HOME haiku");
  check "every word" [] (found "home bee")

let sought () =
  let tabs =
    [
      { Seek.id = 1; title = "Haiku"; address = "https://haiku-os.org/" };
      { Seek.id = 2; title = ""; address = "https://b.org/" };
    ]
  in
  let bookmark title address : Bookmarks.t = { title; address; path = title } in
  let bookmarks =
    [
      bookmark "The Haiku system" "https://haiku-os.org/";
      bookmark "Haiku's forum" "https://forum.org/";
    ]
  in
  let visits =
    visit 9. "https://forum.org/" "Haiku, the forum"
    :: visit 8. "https://c.org/" "Haiku C"
    :: visit 7. "https://c.org/" "Haiku C, before"
    :: List.init 20 (fun i ->
        visit 1. ("https://d.org/" ^ Int.to_string i) ("Dee " ^ Int.to_string i))
  in
  let found text =
    List.map
      (fun place ->
        (match (place : Seek.t) with
          | Tab _ -> "tab "
          | Bookmark _ -> "bookmark "
          | Visit _ -> "visit ")
        ^ Seek.title place)
      (Seek.suggest text ~tabs ~bookmarks ~visits)
  in
  check "nothing typed" [] (found " ");
  check "each page once, the tabs first"
    [ "tab Haiku"; "bookmark Haiku's forum"; "visit Haiku C" ]
    (found "HAIKU");
  check "a tab by its address" [ "tab https://b.org/" ] (found "b.org");
  check "every word" [] (found "haiku dee");
  Alcotest.(check int) "no more than is read" 7 (List.length (found "dee"))

let suggested () =
  let bookmark title address : Bookmarks.t = { title; address; path = title } in
  let often count page : History.page = { page with count } in
  let bookmarks = [ bookmark "Forum" "https://forum.haiku-os.org/" ] in
  let visits =
    [
      visit 9. "https://news.org/haiku" "News of Haiku";
      visit 8. "https://www.haiku-os.org/" "Haiku Project";
      often 5 (visit 7. "https://haiku-os.org/guides" "Guides");
      visit 6. "https://forum.haiku-os.org/" "The forum";
    ]
    @ List.init 20 (fun i ->
        visit 1. ("https://d.org/" ^ Int.to_string i) ("Dee " ^ Int.to_string i))
  in
  let found text =
    List.map Seek.address (Seek.suggest text ~tabs:[] ~bookmarks ~visits)
  in
  check "nothing typed" [] (found " ");
  check "a scheme alone" [] (found "https://");
  check "what begins so first, the most visited before the rest"
    [
      "https://haiku-os.org/guides";
      "https://www.haiku-os.org/";
      "https://forum.haiku-os.org/";
      "https://news.org/haiku";
    ]
    (found "Haiku");
  check "an address with its scheme"
    [
      "https://haiku-os.org/guides";
      "https://www.haiku-os.org/";
      "https://forum.haiku-os.org/";
    ]
    (found "https://haiku-os");
  check "every word" [ "https://news.org/haiku" ] (found "haiku news");
  check "nothing like it" [] (found "haiku dee");
  check "one page at two addresses"
    [ "https://duck.org/?q=kor" ]
    (List.map Seek.address
       (Seek.suggest "kor" ~tabs:[] ~bookmarks:[]
          ~visits:
            [
              visit 2. "https://duck.org/?q=kor" "kor at Duck";
              visit 1. "https://duck.org/?q=kor&ia=web" "kor at Duck";
            ]));
  Alcotest.(check int) "no more than is read" 7 (List.length (found "dee"))

let names () =
  let is expected title =
    Alcotest.(check string) title expected (Store.Kept.name title)
  in
  is "a b" "a/b";
  is "Untitled" " ";
  is "_.hidden" ".hidden";
  let long = String.concat "" (List.init 150 (fun _ -> "\u{e9}")) in
  let name = Store.Kept.name ("a" ^ long) in
  Alcotest.(check bool) "cut" true (String.length name <= 200);
  Alcotest.(check bool) "at a letter" true (String.is_valid_utf_8 name)

let opened () =
  let is expected opened =
    Alcotest.(check string) opened expected (Store.Opened.address opened)
  in
  is "https://a.org/?q=a b" "https://a.org/?q=a b";
  is "file:///boot/home/a%20b%23%3F%25%C3%A9.html"
    "/boot/home/a b#?%\u{e9}.html"

let reopened () =
  with_file @@ fun path ->
  let tab address title shown : Session.tab = { address; title; shown } in
  Session.write path
    [ tab "https://a.org/" "A\tb" false; tab "https://b.org/" "" true ];
  check "in order, on a line each"
    [ "https://a.org/ A b false"; "https://b.org/  true" ]
    (List.map
       (fun ({ address; title; shown } : Session.tab) ->
         Printf.sprintf "%s %s %b" address title shown)
       (Session.read path));
  Session.forget path;
  Alcotest.(check int) "forgotten" 0 (List.length (Session.read path));
  Session.write path []

let saved () =
  let taken path =
    List.exists (String.equal path) [ "/d/a.tar"; "/d/a 2.tar" ]
  in
  let is name path =
    Alcotest.(check string) name path (Store.Saving.free ~taken "/d" name)
  in
  is "b.tar" "/d/b.tar";
  is "a.tar" "/d/a 3.tar"

let () =
  Alcotest.run "store"
    [
      ( "store",
        [
          Alcotest.test_case "nothing there" `Quick missing;
          Alcotest.test_case "history searched" `Quick found;
          Alcotest.test_case "tabs suggested with the pages" `Quick sought;
          Alcotest.test_case "suggestions for an address" `Quick suggested;
          Alcotest.test_case "bookmarks' names" `Quick names;
          Alcotest.test_case "tabs kept" `Quick reopened;
          Alcotest.test_case "what another program opens" `Quick opened;
          Alcotest.test_case "where to save" `Quick saved;
        ] );
    ]
