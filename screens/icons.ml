module Drawing = Guitype.Drawing

type t = Reload | Stop

let file = function Reload -> "reload.hvif" | Stop -> "stop.hvif"

let draw ~folder icon (frame : Drawing.rect) =
  let side = frame.right -. frame.left in
  let inset = side *. -0.2 in
  let frame : Drawing.rect =
    {
      left = frame.left +. inset;
      top = frame.top +. inset;
      right = frame.right -. inset;
      bottom = frame.bottom -. inset;
    }
  in
  [ Drawing.icon (Picture (Filename.concat folder (file icon))) frame ]
