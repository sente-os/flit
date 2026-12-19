type t = { title : string; address : string; path : string }

let file_type = "application/x-vnd.Be-bookmark"

let all folder =
  List.sort
    (fun a b ->
      String.compare
        (String.lowercase_ascii a.title)
        (String.lowercase_ascii b.title))
    (List.filter_map
       (fun path ->
         Option.map
           (fun address -> { title = Filename.basename path; address; path })
           (Kept.text path "META:url"))
       (Kept.files folder))

let add folder ~title ~address =
  Kept.create (Kept.free folder title) ~type_:file_type
    [ ("META:url", String address); ("META:title", String title) ]

let remove { path; title = _; address = _ } = Kept.remove path
