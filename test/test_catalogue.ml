let newer () =
  let is version ~than expected =
    Alcotest.(check bool)
      (version ^ " after " ^ than)
      expected
      (Catalogue.is_newer version ~than)
  in
  is "1.10" ~than:"1.9" true;
  is "1.9" ~than:"1.10" false;
  is "1.9" ~than:"1.9" false;
  is "1.9.0" ~than:"1.9" false;
  is "1.9.1" ~than:"1.9" true;
  is "1.9" ~than:"1.9.1" false;
  is "2.0b1" ~than:"1.9" false

let asks () =
  let ends what address suffix =
    Alcotest.(check bool) what true (String.ends_with ~suffix address)
  in
  ends "a text, escaped"
    (Catalogue.search "a b&c=\xc3\xa9")
    "&q=a%20b%26c%3D%C3%A9";
  ends "ids, escaped" (Catalogue.named [ "{a}"; "b@c" ]) "&guid=%7Ba%7D%2Cb%40c"

let reads () =
  let count answer =
    match Catalogue.read answer with
    | Ok found -> List.length found
    | Error `Unreadable -> -1
  in
  Alcotest.(check int) "a page that is no answer" (-1) (count "<html>");
  Alcotest.(check int) "none" 0 (count {|{"results":[]}|});
  Alcotest.(check int) "one that is none" 0 (count {|{"results":[1,{}]}|})

let () =
  Alcotest.run "catalogue"
    [
      ( "catalogue",
        [
          Alcotest.test_case "a version comes after another" `Quick newer;
          Alcotest.test_case "what is asked" `Quick asks;
          Alcotest.test_case "what is no answer" `Quick reads;
        ] );
    ]
