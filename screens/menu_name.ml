let widest = 30.

let cut name =
  let size = Guitype.Drawing.font_size () in
  let fits text = Guitype.Drawing.text_width ~size text <= widest *. size in
  let rec start_of_char i =
    if i > 0 && Char.code name.[i] land 0xc0 = 0x80 then start_of_char (i - 1)
    else i
  in
  let first upto = String.trim (String.sub name 0 (start_of_char upto)) ^ "…" in
  let rec longest fitting too_long =
    if too_long - fitting <= 1 then first fitting
    else
      let middle = (fitting + too_long) / 2 in
      if fits (first middle) then longest middle too_long
      else longest fitting middle
  in
  if fits name then name else longest 0 (String.length name)
