let free ~taken folder name =
  let stem = Filename.remove_extension name in
  let extension = Filename.extension name in
  let rec from n =
    let path =
      Filename.concat folder
        (if n = 1 then name else Printf.sprintf "%s %d%s" stem n extension)
    in
    if taken path then from (n + 1) else path
  in
  from 1
