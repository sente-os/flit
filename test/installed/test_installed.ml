(* Flit as a person meets it once installed: a page opened with it is shown, by
   an engine that starts, reads it and runs its script. *)

let program = "/boot/system/apps/Flit"

let page =
  {|<!doctype html><title>Not run</title><p>A page.</p>
<script>document.title = "Answer" + 6 * 7</script>|}

let until ~mono_clock ~seconds what is_so =
  let rec look () =
    if not (is_so ()) then (
      Eio.Time.Mono.sleep_span mono_clock Mtime.Span.(200 * ms);
      look ())
  in
  match
    Eio.Time.Timeout.run
      (Eio.Time.Timeout.v mono_clock Mtime.Span.(seconds * s))
      (fun () -> Ok (look ()))
  with
  | Ok () -> ()
  | Error `Timeout -> Alcotest.failf "not so in %d seconds: %s" seconds what

(* Its engine's programs have its signature too: hey is told which is meant. *)
let itself running = string_of_int (Eio.Process.pid running)

let quit hey running =
  (match Hey.ask hey (itself running) "quit" with
  | Ok _ -> ()
  | Error e -> Alcotest.failf "asked to quit: %s" (Hey.error_to_string e));
  Eio.Process.await_exn running

let shows_a_page ~hey ~process_mgr ~mono_clock () =
  Eio.Switch.run @@ fun sw ->
  let file = Filename.temp_file "page" ".html" in
  Out_channel.with_open_bin file (fun out -> output_string out page);
  let flit = Eio.Process.spawn ~sw process_mgr [ program; file ] in
  until ~mono_clock ~seconds:60
    "a window shows with the title the page's script gave" (fun () ->
      match Hey.ask hey (itself flit) "get Hidden of Window Answer42" with
      | Ok (Some (Bool hidden)) -> not hidden
      | Ok _ | Error _ -> false);
  quit hey flit;
  Sys.remove file

let () =
  Eio_main.run @@ fun env ->
  let process_mgr = Eio.Stdenv.process_mgr env
  and mono_clock = Eio.Stdenv.mono_clock env in
  let hey = Hey.create ~process_mgr ~mono_clock in
  Alcotest.run "Flit, installed"
    [
      ( "a page",
        [
          Alcotest.test_case "is shown" `Quick
            (shows_a_page ~hey ~process_mgr ~mono_clock);
        ] );
    ]
