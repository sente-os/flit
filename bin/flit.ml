(* The program: the browser, on this computer. *)

open Guitype

let signature = "application/x-vnd.sente-flit"
let warn why = Logs.warn (fun m -> m "%s" why)

let notify ~id ~title ~opens text =
  match Notification.show ~id ~title ?opens text with
  | Ok () -> ()
  | Error error -> warn (Notification.error_to_string error)

(* Only a program that runs may install one. *)
let install_file_type () =
  match Store.History.install ~app:signature with
  | Ok () -> ()
  | Error why ->
      warn ("history has no file type: " ^ Guitype_haiku.error_to_string why)

let system_folder which =
  match Files.folder which with
  | Ok path -> path
  | Error e ->
      prerr_endline (Files.error_to_string e);
      exit 1

let () =
  Log.setup ();
  let folder =
    Option.value (Sys.getenv_opt "FLIT_ENGINE") ~default:"/boot/system/lib/flit"
  and settings = system_folder Settings
  and cache = system_folder Cache in
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let engine = Engine.create () in
  let run heard =
    Engine.run engine env#process_mgr ~environment:(Unix.environment ()) ~folder
      ~arguments:
        [
          "--force-cpu-painting";
          "--disable-sandbox";
          "--profile-path="
          ^ List.fold_left Filename.concat settings [ "Flit"; "profile" ];
        ]
      ~log:Eio.Path.(env#fs / cache / "Flit" / "engine.log")
      heard
  in
  let about : App.about =
    {
      name = "Flit";
      version = Version.number;
      description =
        "A web browser. Based on the Ladybird browser's engine, copyright the \
         Ladybird contributors, under the BSD 2-Clause licence.";
      maker = "Sente";
      since = 2026;
    }
  in
  let web =
    Guitype_web.create ~sw ~net:env#net ~mono_clock:env#mono_clock ~about
  in
  let fetch ?on_progress ~url file =
    (* An extension may be tens of megabytes. *)
    match
      Guitype_web.download web
        ~timeout:Mtime.Span.(10 * min)
        ?on_progress ~url file
    with
    | Ok Fetched -> Ok ()
    | Ok Not_found -> Error "It is no longer there."
    | Error (`Download _ as error) -> Error (Guitype_web.error_to_string error)
  in
  App.main ~id:signature ~about (fun () ->
      install_file_type ();
      Flit_screens.Browser.make ~app:signature
        ~engine:{ send = Engine.send engine; run }
        ~notify ~now:Ptime_clock.now ~mono_clock:env#mono_clock
        ~icons:(Filename.concat folder "icons")
        ~settings ~cache ~fetch ())
