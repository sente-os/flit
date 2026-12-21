(** What is said to the bridge and by it, a line for each thing: the top of
    [bridge/main.cpp] lists them. *)

type tab = int
(** A tab's number: above 0 the browser's own choice, below it the bridge's, for
    one a page opened. *)

type question = int
(** The number of something asked, which its answer names. *)

type edit = Undo | Redo | Cut | Copy | Paste | Select_all
type zoom = In | Out | Actual_size

type size = { width : int; height : int; scale : float }
(** A page's, in the screen's pixels, [scale] of them to a point. *)

(** Whether what is visited is kept once the window is closed. *)
type privacy = Ordinary | Private

type steer = Pause | Resume | Cancel | Retry | Forget
type consent = Always | Once | Never | Later
type permission = Camera | Geolocation | Microphone | Notifications

(** How a page came: encrypted, from a site whose certificate was checked;
    plain, for anyone on the way to read and change; or neither, as a file, an
    error or a page not come yet. *)
type safety = Encrypted | Plain | Unknown

type connection = { safety : safety; origin : string }
(** How the page of that [origin], as [https://a.org], came. It says nothing of
    a page of another. *)

type allowed = {
  camera : consent;
  microphone : consent;
  notifications : consent;
}
(** What a page's site may use: [Later] if it is to ask. *)

(** What sites are asked to be shown in. *)
type colours = Light | Dark

(** How a page's videos may start by themselves: with their sound, without it,
    or not at all. *)
type autoplay = Aloud | Quiet | Still

(** What holds for every page, and is kept. *)
type setting =
  | Standard_zoom of int  (** In hundredths. *)
  | Colours of colours
  | Autoplay of autoplay
  | May_ask of permission * bool
      (** Whether sites may ask for it: what one was allowed already is not
          taken back. *)
  | Block_adverts of bool  (** And what follows a person about. *)
  | Do_not_sell of bool
      (** Whether sites are told not to sell or share what they learn. *)

(** What the engine keeps: copies of pages, what sites keep, cookies among it,
    what sites were allowed, and the list of downloads that have ended. *)
type kept = Copies | Site_data | Answers | Downloads

type command =
  | New of tab * privacy
  | Close of tab
  | Show of tab
  | Hide of tab
  | Size of tab * size
  | Filled of tab * bool  (** Whether its page has the whole screen. *)
  | Unfill of tab  (** Its page is to give the screen back. *)
  | Mute of tab  (** Or let it be heard again. *)
  | Open of tab * string  (** An address, or what to search for. *)
  | Reload of tab
  | Refetch of tab  (** Reloads it with nothing taken from the copies kept. *)
  | Stop of tab
  | Go of tab * int  (** So many pages forward, or back if negative. *)
  | Shown of tab  (** The oldest of its frames not answered yet is copied. *)
  | Edit of tab * edit
  | Alerted of tab
  | Confirmed of tab * bool
  | Prompted of tab * string option  (** What was typed, if not cancelled. *)
  | Answer of tab * question * bool
  | Permit of tab * question * consent
  | Let of tab * permission * consent * string
      (** What the site of that origin may use from now on, for good: [Later],
          it is to ask. [Once] is [Later]. *)
  | Chosen of tab * question * int option  (** The item, if one was. *)
  | Picked of tab * string list  (** The files a page asked for, if any. *)
  | Download of tab * string
  | Copy_image of tab  (** The one its menu was last asked for on. *)
  | Place of question * string option
      (** Where to save the download, or nowhere. *)
  | Steer of int * steer  (** The download of that number. *)
  | Search_with of string
      (** The search engine that {!constructor-Open} asks, by name. *)
  | Set of setting
  | Clear of kept
  | Icons of string  (** The folder to keep sites' icons in. *)
  | Zoom of tab * zoom
  | Find of tab * string  (** Finds the text in its page, whatever its case. *)
  | Find_next of tab
  | Find_previous of tab
  | Find_end of tab

type history = { back : bool; forward : bool }
(** Whether there is a page to go back to, and one to go forward to. *)

type prompt = { text : string; default : string }
type choice = { item : int; selected : bool; label : string }

type pressed = {
  editable : bool;
  link : string option;
  image : string option;
  selection : string option;
}
(** What a page's menu is asked for on: the addresses, and the text selected. *)

type found = { at : int; of_ : int }
(** The match shown, counting from 1, and how many there are: 0 of 0 if none. *)

type state = Going | Paused | Done | Stopped | Failed

type download = {
  number : int;
  state : state;
  got : int;
  size : int option;
  speed : int;
  resumes : bool;
  retries : bool;
  path : string;
}
(** A file being saved at [path]: [got] bytes of [size], if that is known,
    [speed] of them a second; whether it can be resumed, and begun again. *)

type sound = Silent | Playing | Muted

type notice = { title : string; text : string; site : string }
(** A notification a site shows. *)

type event =
  | Ready
  | Title of tab * string
  | Address of tab * string
  | Connection of tab * connection
  | Allowed of tab * allowed
  | Loading of tab * bool
  | History of tab * history
  | Frame of tab * Guitype.Live.frame
  | Cursor of tab * Guitype.Live.cursor
  | Wants of tab * string
      (** A page of the tab's asks for a tab of its own at the address; the tab
          is 0 if none did. *)
  | Opened of tab * bool
      (** A page opened this tab, to be shown at once or not. *)
  | Closed of tab  (** Its page closed it. *)
  | Fill of tab * bool
      (** Its page asks for the whole screen, or gives it back. *)
  | Sound of tab * sound
  | Crashed of tab * bool  (** Its page stopped, or is back. *)
  | Permission of tab * question * permission * string
      (** May the site use it? *)
  | Outside of tab * question * string
      (** May its page open that other program? *)
  | Notice of int * notice
  | Alert of tab * string
  | Confirm of tab * string
  | Prompt of tab * prompt
  | Leave of tab * question
      (** May its page be left, and what is typed in it be lost? *)
  | Choose of tab * question * choice list list  (** From a list, in groups. *)
  | Menu of tab * pressed
  | Files of tab * bool  (** It wants a file, or several. *)
  | Where of question * string
      (** Where is a download to be saved, offered this name? *)
  | Downloading of download
  | Forgotten of int  (** The download is no longer listed. *)
  | Zoomed of tab * int  (** Its page's zoom, in hundredths. *)
  | Found of tab * found
  | Visited of tab * string * string
      (** A page for the history: its address and title, told again when the
          title changes. *)
  | Icon of tab * string option  (** Its site's icon, a picture file. *)
  | Trouble of string

val line : command -> string
(** The command's line, with no newline. A newline in an address is a space. *)

val event : string -> event option
(** The event a line tells of, or [None] if it is none of these. *)

type buttons
(** The pointer's buttons that are down. *)

val no_buttons : buttons

val input :
  tab -> scale:float -> buttons -> Guitype.Live.event -> buttons * string option
(** The line that has the tab's page hear what happened to the view that shows
    it, if it is the page's to hear, and the buttons down after it. Haiku's
    Command key is the web's Control, which a page's shortcuts are made with,
    and its Control the web's Alt. *)
