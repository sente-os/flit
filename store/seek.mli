(** One search of the pages at hand: those open, those bookmarked and those
    visited. *)

type tab = { id : int; title : string; address : string }
type t = Tab of tab | Bookmark of Bookmarks.t | Visit of History.page

val title : t -> string
(** The page's title, or its address if it has none. *)

val address : t -> string

val equal : t -> t -> bool
(** Whether both are the same tab, bookmark or visited page. *)

val suggest :
  string ->
  tabs:tab list ->
  bookmarks:Bookmarks.t list ->
  visits:History.page list ->
  t list
(** What an address half typed may mean: of what has every word of it in its
    title or address, up to three of the tabs, then the pages whose address
    begins so, then the rest, the most visited before the others. A page is
    there once, as the first of these it is, a site's pages of one title are
    one, and there are no more than are gone through by eye: seven. Nothing
    typed is nothing. *)
