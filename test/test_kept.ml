(* What is kept in files' attributes, which Haiku's disks alone have. *)

module History = Store.History
module Bookmarks = Store.Bookmarks

let instant seconds =
  Option.value (Ptime.of_float_s seconds) ~default:Ptime.epoch

let in_folder f =
  let folder = Filename.temp_dir "flit" "kept" in
  Fun.protect
    ~finally:(fun () ->
      Array.iter
        (fun name -> Sys.remove (Filename.concat folder name))
        (Sys.readdir folder);
      Sys.rmdir folder)
    (fun () -> f folder)

let lines pages =
  List.map
    (fun ({ path; address; title; at; count } : History.page) ->
      Printf.sprintf "%s|%s|%s|%.0f|%d" (Filename.basename path) address title
        (Ptime.to_float_s at) count)
    pages

let check = Alcotest.(check (list string))

let visit folder pages seconds address title =
  History.visit folder pages ~at:(instant seconds) ~address ~title

let visited () =
  in_folder @@ fun folder ->
  let pages = visit folder [] 1000. "https://a.org/" "" in
  let pages = visit folder pages 1010. "https://a.org/" "A/B" in
  check "a title that comes late names the file, and is not a visit"
    [ "A B|https://a.org/|A/B|1010|1" ]
    (lines pages);
  let pages = visit folder pages 2000. "https://b.org/" "A/B" in
  let pages = visit folder pages 3000. "https://a.org/" "" in
  let expected =
    [ "A B|https://a.org/|A/B|3000|2"; "A B 2|https://b.org/|A/B|2000|1" ]
  in
  check "again, later" expected (lines pages);
  check "read back" expected (lines (History.read folder));
  Out_channel.with_open_bin (Filename.concat folder "other") ignore;
  Sys.remove (Filename.concat folder "A B");
  check "one deleted in Tracker" [ "https://b.org/" ]
    (List.map
       (fun (page : History.page) -> page.address)
       (History.still_there pages));
  History.forget folder;
  check "forgotten, and no other file" [ "other" ]
    (Array.to_list (Sys.readdir folder))

let taken_in () =
  in_folder @@ fun folder ->
  in_folder @@ fun other ->
  let file = Filename.concat other "history" in
  Out_channel.with_open_bin file (fun channel ->
      Out_channel.output_string channel
        "2026-12-18T10:00:00Z\thttps://a.org/\tA\n\
         2026-12-18T11:00:00Z\thttps://b.org/\tB\n\
         2026-12-18T12:00:00Z\thttps://a.org/\t\n\
         half a li");
  History.take_in folder ~file;
  check "each page once"
    [ "https://a.org/ A 2"; "https://b.org/ B 1" ]
    (List.map
       (fun ({ address; title; count; _ } : History.page) ->
         Printf.sprintf "%s %s %d" address title count)
       (History.read folder));
  Alcotest.(check bool) "the old file is gone" false (Sys.file_exists file)

let bookmarked () =
  in_folder @@ fun folder ->
  Alcotest.(check bool)
    "made" true
    (Result.is_ok (Bookmarks.add folder ~title:"A/B" ~address:"https://a.org/"));
  (match Bookmarks.all folder with
  | [ ({ title; address; path } as bookmark) ] ->
      check "read back" [ "A B"; "https://a.org/" ] [ title; address ];
      Alcotest.(check string)
        "opened" "https://a.org/"
        (Store.Opened.address path);
      Alcotest.(check bool)
        "removed" true
        (Result.is_ok (Bookmarks.remove bookmark))
  | bookmarks -> Alcotest.failf "%d bookmarks, not one" (List.length bookmarks));
  Alcotest.(check int) "none left" 0 (List.length (Bookmarks.all folder))

let () =
  Alcotest.run "kept"
    [
      ( "kept",
        [
          Alcotest.test_case "pages visited" `Quick visited;
          Alcotest.test_case "the old history" `Quick taken_in;
          Alcotest.test_case "bookmarks" `Quick bookmarked;
        ] );
    ]
