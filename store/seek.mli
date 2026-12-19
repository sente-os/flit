(** One search of the pages at hand: those open, those bookmarked and those
    visited. *)

type tab = { id : int; title : string; address : string }
type t = Tab of tab | Bookmark of Bookmarks.t | Visit of History.page

val title : t -> string
(** The page's title, or its address if it has none. *)

val address : t -> string

val equal : t -> t -> bool
(** Whether both are the same tab, bookmark or visited page. *)

val find :
  string ->
  tabs:tab list ->
  bookmarks:Bookmarks.t list ->
  visits:History.page list ->
  t list
(** The pages whose title or address holds every word of the text, whatever its
    case: tabs, then bookmarks, then pages visited, the newest first. A page is
    found once, as the first of these that it is. With no text, the tabs alone.
*)
