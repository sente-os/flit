// Flit's bridge to the engine: starts ladybird-hub, and speaks its private
// protocol, so that the browser speaks only this one, a line for each thing.
//
// Read from standard input:
//   new TAB 0|1                    private if 1
//   close TAB                      show TAB               hide TAB
//   size TAB WIDTH HEIGHT SCALE    of its page, in pixels
//   filled TAB 0|1                 whether its page has the whole screen
//   unfill TAB                     its page is to give the screen back
//   mute TAB                       or let it be heard again
//   open TAB ADDRESS               reload TAB    stop TAB    go TAB STEPS
//   refetch TAB                    reloads it with no copy kept of it used
//   mouse TAB down|up|move X Y BUTTON BUTTONS MODIFIERS CLICKS
//   wheel TAB X Y DX DY MODIFIERS
//   key TAB down|again|up KEY CODE_POINT MODIFIERS, KEY by Ladybird's name,
//     or - for the one CODE_POINT is typed with
//   focus TAB 0|1                  whether what is typed goes to the page
//   shown TAB                      its oldest frame not answered yet is copied
//   edit TAB undo|redo|cut|copy|paste|select
//   alerted TAB                    confirmed TAB 0|1
//   prompted TAB [TEXT*]           without it, the prompt was cancelled
//   answer TAB QUESTION 0|1
//   permit TAB QUESTION always|once|never|later
//   let TAB NAME always|never|later ORIGIN
//                                  what its site may use from now on, NAME by
//                                  Ladybird's name; later, it is to ask
//   chosen TAB LIST [ITEM]         without it, the list was closed
//   files TAB PATH*...             the files picked, a tab between them
//   download TAB ADDRESS           copy-image TAB, that the menu was asked on
//   place QUESTION [PATH]          where to save it; without it, nowhere
//   pause NUMBER, resume NUMBER, cancel NUMBER, retry NUMBER, forget NUMBER
//                                  a download
//   search NAME                    the engine what is no address is sought with
//   set zoom HUNDREDTHS, set colours light|dark, set autoplay aloud|quiet|still,
//   set NAME 0|1, whether sites may ask for it, NAME by Ladybird's name,
//   set adverts 0|1, whether they are blocked, set signal 0|1, whether sites
//     are told not to sell or share what they learn: for every page, and kept
//   clear copies|sites|answers|downloads
//     copies of pages, what sites keep, what they were allowed, or the list of
//     downloads that have ended
//   icons FOLDER                   where to keep the icons of sites
//   zoom TAB in|out|actual
//   find TAB TEXT*                 in its page; then find-next TAB,
//   find-previous TAB, and at last find-end TAB
//   tabs SHOWN TAB...              those of the window, in order, and the place
//                                  of the one shown, from 0: for extensions
//   arranged REQUEST               what came before that arrange is done, and
//                                  the tabs told of
//   install PATH                   the extension in that file
//   enable EXTENSION, disable EXTENSION, remove EXTENSION
//   review EXTENSION               one that waits to be agreed to: offered comes
//   options TAB EXTENSION          its own page of settings, in a tab
//   accept QUESTION 0|1            whether it is to be installed
//   grant QUESTION 0|1             whether an extension may do more
//   press TAB EXTENSION            its button, with that tab shown
//   popup-shown TAB                it is on the screen, and may hear input
//   popup-closed TAB
//   save TAB FILE                  the frame shown, as a PNG: for tests
// Written to standard output:
//   ready
//   title TAB TEXT                 address TAB ADDRESS
//   loading TAB 0|1                history TAB BACK FORWARD, each 0|1
//   connection TAB encrypted|plain|unknown ORIGIN
//     how the page shown came; ORIGIN is its own, empty if unknown
//   allowed TAB CAMERA MICROPHONE NOTIFICATIONS
//     what its site may use, each always|once|never|later, later if it is to ask
//   frame TAB AREA STRIDE WIDTH HEIGHT
//     a frame to show, at the start of that area, its rows STRIDE bytes apart;
//     the engine draws in it again only once it and those before are shown
//   cursor TAB NAME                by Ladybird's name
//   wants TAB ADDRESS              a page asked for a tab of its own; TAB is 0
//                                  if none did
//   opened TAB NEW 0|1             a page opened NEW, a tab the bridge numbers,
//                                  below 0, and whether it is to be shown
//   closed TAB                     its page closed it
//   fill TAB 0|1                   its page asks for the screen, or gives it back
//   sound TAB silent|playing|muted
//   crashed TAB 0|1                its page stopped, or is back
//   alert TAB TEXT*                confirm TAB TEXT*
//   prompt TAB DEFAULT*<tab>TEXT*
//   leave TAB QUESTION             may the page be left, and what is typed lost?
//   permission TAB QUESTION NAME SITE*, NAME by Ladybird's name
//   outside TAB QUESTION PROGRAM*  may its page open that program?
//   notice NUMBER TITLE*<tab>TEXT*<tab>SITE*
//   choose TAB LIST ITEM<tab>...   a list to choose from, each ITEM being
//                                  NUMBER SELECTED LABEL*, or - for a line
//   menu TAB EDITABLE LINK*<tab>IMAGE*<tab>SELECTION*
//   files TAB 0|1                  it wants a file, or files if 1
//   where QUESTION NAME*           where is a download to be saved?
//   download NUMBER STATUS DONE TOTAL SPEED RESUMES RETRIES PATH*
//     STATUS is going, paused, done, stopped or failed; TOTAL 0 if not known;
//     SPEED in bytes a second; RESUMES and RETRIES are 0|1, whether it can
//   forgotten NUMBER               the download is no longer listed
//   zoomed TAB HUNDREDTHS          found TAB MATCH COUNT, both 0 if none
//   visited TAB ADDRESS*<tab>TITLE*
//     for the history; said again when the page's title changes
//   icon TAB FILE*                 its site's, a PNG; without it, it has none
//   move TAB PLACE, select TAB     an extension moves it there, from 0, or
//                                  shows it
//   arrange REQUEST                an extension waits for what was asked until
//                                  now to be done
//   offered QUESTION 0|1 TEXT*     is this extension to be installed, or updated
//                                  if 1? The text says what it may do
//   asks-more QUESTION TEXT*       may an extension do this too?
//   pick-extension                 a file to install one from is to be chosen
//   buttons [EXTENSION*<tab>TAB<tab>HOW<tab>NAME*<tab>PICTURE*<tab>BADGE*<tab>
//            GROUND<tab>INK]...    all the extensions' buttons there are, a tab
//                                  between them: what each shows with TAB, or
//                                  with any that has none of its own if 0. HOW
//                                  has e if it is enabled, p if it is there only
//                                  then; PICTURE is a PNG; the badge's colours
//                                  are RRGGBB, or empty
//   popup TAB OWNER WIDTH HEIGHT EXTENSION
//                                  its popup, with the tab OWNER shown: a page
//                                  as a tab's is, WIDTH by HEIGHT points
//   popup-size TAB WIDTH HEIGHT
//   popup-ready TAB                it is to be shown
//   popup-gone TAB
//   installed [EXTENSION*<tab>NAME*<tab>VERSION*<tab>HOW<tab>TROUBLE*<tab>
//              MAY*]...            all the extensions there are, a tab between
//                                  them. HOW has e if it is enabled, r if it is
//                                  to be reviewed first, u if a new version of
//                                  it waits for the next start, o if it has
//                                  options; TROUBLE is why it does not run, if
//                                  it should; MAY is what it may do
//   told TITLE*<tab>TEXT*          of an extension
//   trouble TEXT*
// In what is marked *, a backslash, a newline and a tab are \\, \n and \t.

#include "clipboard.h"
#include <Unheard.h>

#include <AK/HashFunctions.h>
#include <AK/HashMap.h>
#include <AK/HashTable.h>
#include <AK/Hex.h>
#include <AK/JsonArray.h>
#include <AK/JsonObject.h>
#include <AK/StringHash.h>
#include <LibCore/Environment.h>
#include <LibCore/EventLoop.h>
#include <LibCore/Notifier.h>
#include <LibCore/Process.h>
#include <LibCore/System.h>
#include <LibGfx/Cursor.h>
#include <LibGfx/ImageFormats/PNGWriter.h>
#include <LibGfx/SharedImageBuffer.h>
#include <LibGfx/SystemTheme.h>
#include <LibIPC/Encoder.h>
#include <LibMain/Main.h>
#include <LibURL/Parser.h>
#include <LibWebCommon/Clipboard/SystemClipboard.h>
#include <LibWebCommon/HTML/SelectItem.h>
#include <LibWebCommon/HTML/SelectedFile.h>
#include <LibWebCommon/MimeSniff/MimeType.h>
#include <LibWebCommon/Page/InputEvent.h>
#include <LibWebCommon/Permissions/Permissions.h>
#include <LibWebCommon/SecureContexts/AbstractOperations.h>
#include <LibWebCommon/WebView/Utilities.h>
#include <LibWebView/PageBackingStores.h>
#include <LibWebView/SearchEngine.h>
#include <LibWebView/URL.h>
#include <LibWebView/Utilities.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#include <Entry.h>
#include <FindDirectory.h>
#include <OS.h>
#include <Roster.h>

template<typename... Parameters>
static void say(CheckedFormatString<Parameters...>&& format, Parameters const&... parameters)
{
    auto line = ByteString::formatted(move(format), parameters...).replace("\n"sv, " "sv, ReplaceMode::All);
    outln("{}", line);
    fflush(stdout);
}

static ByteString escaped(auto const& text)
{
    return ByteString::formatted("{}", text)
        .replace("\\"sv, "\\\\"sv, ReplaceMode::All)
        .replace("\n"sv, "\\n"sv, ReplaceMode::All)
        .replace("\t"sv, "\\t"sv, ReplaceMode::All);
}

static ByteString unescaped(StringView text)
{
    StringBuilder plain;
    for (size_t i = 0; i < text.length(); ++i) {
        if (text[i] != '\\' || i + 1 == text.length()) {
            plain.append(text[i]);
            continue;
        }
        auto c = text[++i];
        plain.append(c == 'n' ? '\n' : c == 't' ? '\t' : c);
    }
    return plain.to_byte_string();
}

struct Tab {
    AK_ALLOC_WITH_KMALLOC;

    u64 view_id { 0 };
    u64 page_id { 0 };
    URL::URL url;
    int zoom { 100 };
    bool is_popup { false };
    StringView sound { "silent"sv };
    ByteString connection;
    ByteString allowed;
    WebView::PageBackingStores frames;

    // Frames told of and answered, and the buffers to give back once as many
    // are answered as were told of by then.
    struct Held {
        u64 page_id;
        i32 id;
        u64 until;
    };
    u64 told { 0 };
    u64 answered { 0 };
    Vector<Held> held;
};

class Engine final : public Unheard {
    C_OBJECT_ABSTRACT(Engine)

public:
    explicit Engine(NonnullOwnPtr<IPC::Transport> transport)
        : Unheard(*this, move(transport))
    {
    }

    void obey(StringView line)
    {
        auto words = line.split_view(' ', SplitBehavior::KeepEmpty);
        auto number = [&](size_t i) { return i < words.size() ? words[i].to_number<double>().value_or(0) : 0; };
        auto word = [&](size_t i) { return i < words.size() ? words[i] : ""sv; };
        auto rest = [&](size_t i) {
            size_t start = 0;
            for (size_t k = 0; k < i && k < words.size(); ++k)
                start += words[k].length() + 1;
            return start < line.length() ? line.substring_view(start) : ""sv;
        };
        auto command = word(0);

        if (command == "search"sv) {
            m_search = rest(1);
            return;
        }

        if (command == "place"sv) {
            Optional<ByteString> path;
            if (words.size() > 2)
                path = rest(2);
            async_answer_download_path(static_cast<u64>(number(1)), move(path));
            return;
        }

        if (command == "set"sv) {
            set(word(1), word(2));
            return;
        }

        if (command == "clear"sv) {
            auto what = word(1);
            async_clear_browsing_data(what == "copies"sv, what == "sites"sv, what == "answers"sv, what == "downloads"sv);
            return;
        }

        if (command == "icons"sv) {
            m_icons = rest(1);
            tell_buttons();
            return;
        }

        if (command == "tabs"sv) {
            report_window(words.span().slice(1));
            return;
        }

        if (command == "arranged"sv) {
            async_window_request_done(static_cast<u64>(number(1)), {}, s_window);
            return;
        }

        if (command == "install"sv) {
            async_install_extension_from_file(rest(1));
            return;
        }

        if (command == "enable"sv || command == "disable"sv) {
            async_set_extension_enabled(String::from_utf8_with_replacement_character(rest(1)), command == "enable"sv);
            return;
        }

        if (command == "review"sv) {
            async_review_extension(String::from_utf8_with_replacement_character(rest(1)));
            return;
        }

        if (command == "remove"sv) {
            async_remove_extension(String::from_utf8_with_replacement_character(rest(1)));
            return;
        }

        if (command == "accept"sv) {
            async_answer_extension_install(static_cast<u64>(number(1)), number(2) != 0);
            return;
        }

        if (command == "grant"sv) {
            async_answer_extension_permission_prompt(static_cast<u64>(number(1)), number(2) != 0);
            return;
        }

        if (steer(command, static_cast<u64>(number(1))))
            return;

        auto id = static_cast<i64>(number(1));
        if (command == "new"sv) {
            open_tab(id, number(2) != 0 ? WebView::IsPrivate::Yes : WebView::IsPrivate::No);
            return;
        }
        auto found = m_tabs.get(id);
        if (!found.has_value())
            return;
        auto& tab = **found;
        auto view = tab.view_id;

        if (command == "open"sv) {
            auto url = WebView::sanitize_url(rest(2), search_engine());
            if (url.has_value())
                async_view_load(view, *url, Web::Bindings::NavigationHistoryBehavior::Auto);
        } else if (command == "press"sv) {
            async_extension_action_clicked(view, String::from_utf8_with_replacement_character(rest(2)));
        } else if (command == "options"sv) {
            async_open_extension_options_page(view, String::from_utf8_with_replacement_character(rest(2)));
        } else if (command == "popup-shown"sv) {
            async_extension_popup_did_show(view);
        } else if (command == "popup-closed"sv) {
            async_extension_popup_dismissed(view);
            m_tabs.remove(id);
        } else if (command == "size"sv && tab.is_popup) {
            async_view_set_viewport(view, Gfx::IntSize { static_cast<int>(number(2)), static_cast<int>(number(3)) }.to_type<Web::DevicePixels>(), max(number(4), 0.5));
        } else if (command == "size"sv) {
            m_size = { static_cast<int>(number(2)), static_cast<int>(number(3)) };
            m_scale = max(number(4), 0.5);
            async_view_set_viewport(view, m_size.to_type<Web::DevicePixels>(), m_scale);
        } else if (command == "show"sv) {
            set_shown(view, true);
            async_active_view_changed(view);
        } else if (command == "hide"sv) {
            set_shown(view, false);
        } else if (command == "filled"sv) {
            async_view_set_is_fullscreen(view, number(2) != 0 ? Web::ViewportIsFullscreen::Yes : Web::ViewportIsFullscreen::No);
        } else if (command == "unfill"sv) {
            async_view_exit_fullscreen(view);
        } else if (command == "mute"sv) {
            async_view_toggle_page_mute_state(view);
        } else if (command == "close"sv) {
            async_destroy_view(view);
            m_tabs.remove(id);
        } else if (command == "reload"sv) {
            async_view_reload(view, WebView::BypassCache::No);
        } else if (command == "refetch"sv) {
            async_view_reload(view, WebView::BypassCache::Yes);
        } else if (command == "stop"sv) {
            async_view_stop_loading(view);
        } else if (command == "go"sv) {
            async_view_traverse_the_history_by_delta(view, static_cast<i32>(number(2)));
        } else if (command == "mouse"sv) {
            Web::MouseEvent event {};
            event.type = word(2) == "down"sv ? Web::MouseEvent::Type::MouseDown
                : word(2) == "up"sv          ? Web::MouseEvent::Type::MouseUp
                                             : Web::MouseEvent::Type::MouseMove;
            event.position = { static_cast<int>(number(3)), static_cast<int>(number(4)) };
            event.screen_position = event.position;
            event.button = static_cast<Web::UIEvents::MouseButton>(static_cast<u8>(number(5)));
            event.buttons = static_cast<Web::UIEvents::MouseButton>(static_cast<u8>(number(6)));
            event.modifiers = static_cast<Web::UIEvents::KeyModifier>(static_cast<u32>(number(7)));
            event.click_count = static_cast<int>(number(8));
            event.id = ++m_input_id;
            async_view_enqueue_mouse_event(view, m_input_id, move(event));
        } else if (command == "wheel"sv) {
            Web::MouseEvent event {};
            event.type = Web::MouseEvent::Type::MouseWheel;
            event.position = { static_cast<int>(number(2)), static_cast<int>(number(3)) };
            event.screen_position = event.position;
            event.wheel_delta_x = number(4);
            event.wheel_delta_y = number(5);
            event.modifiers = static_cast<Web::UIEvents::KeyModifier>(static_cast<u32>(number(6)));
            event.id = ++m_input_id;
            async_view_enqueue_mouse_event(view, m_input_id, move(event));
        } else if (command == "key"sv) {
            Web::KeyEvent event {};
            event.type = word(2) == "up"sv ? Web::KeyEvent::Type::KeyUp : Web::KeyEvent::Type::KeyDown;
            event.code_point = static_cast<u32>(number(4));
            event.key = word(3) == "-"sv
                ? Web::UIEvents::code_point_to_key_code(event.code_point)
                : Web::UIEvents::key_code_from_string(Utf16String::from_utf8(word(3)));
            event.modifiers = static_cast<Web::UIEvents::KeyModifier>(static_cast<u32>(number(5)));
            event.repeat = word(2) == "again"sv;
            event.should_insert_text = event.type == Web::KeyEvent::Type::KeyDown && event.code_point != 0
                && !(event.modifiers & (Web::UIEvents::Mod_Ctrl | Web::UIEvents::Mod_Alt | Web::UIEvents::Mod_Super));
            event.id = ++m_input_id;
            async_view_enqueue_key_event(view, m_input_id, move(event));
        } else if (command == "focus"sv) {
            async_view_set_has_system_focus(view, number(2) != 0);
        } else if (command == "edit"sv) {
            edit(view, word(2));
        } else if (command == "alerted"sv) {
            async_view_alert_closed(view);
        } else if (command == "confirmed"sv) {
            async_view_confirm_closed(view, number(2) != 0);
        } else if (command == "prompted"sv) {
            Optional<Utf16String> text;
            if (words.size() > 2)
                text = Utf16String::from_utf8(unescaped(rest(2)));
            async_view_prompt_closed(view, move(text));
        } else if (command == "answer"sv) {
            async_view_answer(view, static_cast<u64>(number(2)), number(3) != 0);
        } else if (command == "permit"sv) {
            using enum Web::Permissions::PromptOutcome;
            auto outcome = word(3) == "always"sv ? AllowAlways
                : word(3) == "once"sv            ? AllowOnce
                : word(3) == "never"sv           ? Block
                                                 : Dismissed;
            async_view_answer_permission_request(view, static_cast<u64>(number(2)), outcome);
        } else if (command == "let"sv) {
            auto name = Web::Permissions::permission_name_from_string(word(2));
            auto site = URL::Parser::basic_parse(rest(4));
            if (!name.has_value() || !site.has_value())
                return;
            Optional<WebView::PermissionDecision> decision;
            if (word(3) == "always"sv)
                decision = WebView::PermissionDecision::Allow;
            else if (word(3) == "never"sv)
                decision = WebView::PermissionDecision::Block;
            async_view_set_site_permission(view, site->origin(), *name, decision);
        } else if (command == "chosen"sv) {
            Optional<u32> item;
            if (words.size() > 3)
                item = static_cast<u32>(number(3));
            async_view_select_dropdown_closed(view, static_cast<u64>(number(2)), item);
        } else if (command == "files"sv) {
            Vector<Web::HTML::SelectedFile> files;
            for (auto path : rest(2).split_view('\t')) {
                if (auto file = WebView::create_selected_file(unescaped(path)); file.is_error())
                    say("trouble {}", escaped(ByteString::formatted("{} cannot be opened: {}.", unescaped(path), file.error())));
                else
                    files.append(file.release_value());
            }
            async_view_file_picker_closed(view, move(files));
        } else if (command == "download"sv) {
            if (auto url = URL::Parser::basic_parse(rest(2)); url.has_value())
                async_view_download_url(view, *url, true, {});
        } else if (command == "zoom"sv) {
            if (word(2) == "in"sv)
                async_view_zoom_in(view);
            else if (word(2) == "out"sv)
                async_view_zoom_out(view);
            else
                async_view_reset_zoom(view);
        } else if (command == "find"sv) {
            async_view_find_in_page(view, Utf16String::from_utf8(unescaped(rest(2))), CaseSensitivity::CaseInsensitive);
        } else if (command == "find-next"sv) {
            async_view_find_in_page_next_match(view);
        } else if (command == "find-previous"sv) {
            async_view_find_in_page_previous_match(view);
        } else if (command == "find-end"sv) {
            async_view_find_in_page_end(view);
        } else if (command == "copy-image"sv) {
            async_view_copy_context_menu_image(view);
        } else if (command == "shown"sv) {
            tab.answered = min(tab.answered + 1, tab.told);
            while (!tab.held.is_empty() && tab.held.first().until <= tab.answered) {
                auto held = tab.held.take_first();
                async_release_backing_store(held.page_id, held.id);
            }
        } else if (command == "save"sv) {
            if (auto result = save(tab, rest(2)); result.is_error())
                say("error {}", result.error());
            else
                say("saved {}", rest(2));
        }
    }

private:
    void set_shown(u64 view, bool is_shown)
    {
        async_view_set_system_visibility_state(view, is_shown ? Web::HTML::VisibilityState::Visible : Web::HTML::VisibilityState::Hidden);
        async_view_set_current_tab_of_window(view, is_shown);
        async_view_set_has_system_focus(view, is_shown);
    }

    bool steer(StringView command, u64 download)
    {
        if (command == "pause"sv)
            async_pause_download(download);
        else if (command == "resume"sv)
            async_resume_download(download);
        else if (command == "cancel"sv)
            async_cancel_download(download);
        else if (command == "retry"sv)
            async_retry_download(download);
        else if (command == "forget"sv)
            async_remove_inactive_download(download);
        else
            return false;
        return true;
    }

    // A tab the engine was not told of yet, or a page of Flit's own, has no view.
    void report_window(ReadonlySpan<StringView> words)
    {
        if (words.is_empty())
            return;
        WebView::WindowReport report;
        report.window_key = s_window;
        report.is_focused = true;
        report.bounds = { 0, 0, round_to<int>(m_size.width() / m_scale), round_to<int>(m_size.height() / m_scale) };
        report.current_index = words[0].to_number<u32>();
        for (auto word : words.slice(1)) {
            auto tab = m_tabs.get(word.to_number<i64>().value_or(0));
            report.view_ids.append(tab.has_value() ? Optional<u64> { (*tab)->view_id } : Optional<u64> {});
        }
        async_window_did_report(move(report));
    }

    // Flit has one window: what an extension opens as a window is a tab of it,
    // and it is never closed, moved or resized for one.
    virtual void window_request(WebView::WindowRequest request) override
    {
        auto refuse = [&](StringView why) { async_window_request_done(request.id, MUST(String::from_utf8(why)), {}); };
        using enum WebView::WindowRequest::Kind;
        switch (request.kind) {
        case MoveTabs:
            for (auto const& step : request.moves)
                with_tab(step.view_id, [&](i64 id, Tab&) { say("move {} {}", id, step.index); });
            break;
        case ActivateTab:
            with_tab(request.view_id.value_or(0), [&](i64 id, Tab&) { say("select {}", id); });
            break;
        case SetTabPinned:
            return refuse("This browser pins no tabs"sv);
        case OpenWindow:
            if (request.view_id.has_value())
                return refuse("This browser has one window"sv);
            if (request.urls.is_empty())
                adopt(create(WebView::IsPrivate::No), {}, true);
            for (size_t i = 0; i < request.urls.size(); ++i) {
                auto view = create(WebView::IsPrivate::No);
                adopt(view, {}, i == 0);
                if (i != 0)
                    set_shown(view, false);
                async_view_load(view, request.urls[i], Web::Bindings::NavigationHistoryBehavior::Auto);
            }
            break;
        case ChangeWindow:
            if (request.state.has_value() || request.left.has_value() || request.top.has_value() || request.width.has_value() || request.height.has_value())
                return refuse("This browser's window is not an extension's to change"sv);
            break;
        case RemoveWindow:
            return refuse("This browser's window is not an extension's to close"sv);
        }
        say("arrange {}", request.id);
    }

    static void add_groups(StringBuilder& text, Vector<Hub::ExtensionPermissionGroup> const& groups)
    {
        for (auto const& group : groups) {
            text.appendff("\n\n{}", group.heading);
            for (auto const& line : group.lines)
                text.appendff("\n\u2022 {}", line);
        }
    }
    static void add_paragraph(StringBuilder& text, StringView paragraph)
    {
        if (!paragraph.is_empty())
            text.appendff("\n\n{}", paragraph);
    }
    virtual void extension_install_prompt(Hub::ExtensionInstallPrompt prompt) override
    {
        StringBuilder text;
        text.append(prompt.title);
        add_paragraph(text, prompt.version_line);
        add_paragraph(text, prompt.intro);
        add_groups(text, prompt.groups);
        if (prompt.kept_intro.has_value())
            add_paragraph(text, *prompt.kept_intro);
        add_groups(text, prompt.kept_groups);
        add_paragraph(text, prompt.notice);
        say("offered {} {} {}", prompt.request_id, prompt.is_update ? 1 : 0, escaped(text.string_view()));
    }
    virtual void extension_permission_prompt(Hub::ExtensionPermissionPrompt prompt) override
    {
        StringBuilder text;
        text.append(prompt.title);
        add_paragraph(text, prompt.intro);
        add_groups(text, prompt.groups);
        say("asks-more {} {}", prompt.request_id, escaped(text.string_view()));
    }
    virtual void extension_actions_changed(Vector<Hub::ExtensionAction> actions, bool) override
    {
        m_buttons = move(actions);
        tell_buttons();
    }
    void tell_buttons()
    {
        StringBuilder line;
        auto add = [&](Hub::ExtensionAction const& button, i64 tab, Hub::ExtensionActionState const& state) {
            auto colour = [](Optional<Gfx::Color> const& colour) {
                return colour.has_value() ? ByteString::formatted("{:02x}{:02x}{:02x}", colour->red(), colour->green(), colour->blue()) : ByteString {};
            };
            line.appendff("{}{}\t{}\t{}{}\t{}\t{}\t{}\t{}\t{}", line.is_empty() ? ""sv : "\t"sv, escaped(button.extension_id), tab,
                state.enabled ? "e"sv : ""sv, button.is_page_action ? "p"sv : ""sv, escaped(button.display_name), escaped(picture(state)),
                escaped(state.badge_text), colour(state.badge_background_color), colour(state.badge_text_color));
        };
        for (auto const& button : m_buttons) {
            add(button, 0, button.state);
            for (auto const& own : button.tabs)
                with_tab(own.tab_id, [&](i64 id, Tab&) { add(button, id, own.state); });
        }
        say("buttons {}", line.string_view());
    }
    // The file is named by what it shows, as a picture once read is not read again.
    ByteString picture(Hub::ExtensionActionState const& state)
    {
        if (m_icons.is_empty() || !state.icon.has_value() || !state.icon->is_valid())
            return {};
        auto const& bitmap = *state.icon->bitmap();
        u32 shows = pair_int_hash(bitmap.width(), bitmap.height());
        for (int y = 0; y < bitmap.height(); ++y)
            shows = pair_int_hash(shows, string_hash(reinterpret_cast<char const*>(bitmap.scanline_u8(y)), bitmap.width() * sizeof(u32)));
        auto path = ByteString::formatted("{}/.button-{:08x}.png", m_icons, shows);
        if (m_pictures.contains(path))
            return path;
        if (auto result = write_png(bitmap, path); result.is_error()) {
            warnln("flit-bridge: a button's picture was not kept: {}", result.error());
            return {};
        }
        m_pictures.set(path);
        return path;
    }
    virtual void extension_popup_open(u64 view_id, u64 owner, String extension, Gfx::IntSize size) override
    {
        i64 from = 0;
        with_tab(owner, [&](i64 id, Tab&) { from = id; });
        if (from == 0) {
            async_extension_popup_dismissed(view_id);
            return;
        }
        auto id = --m_opened;
        auto tab = make<Tab>();
        tab->view_id = view_id;
        tab->is_popup = true;
        async_view_set_presents_from_cpu_memory(view_id, true);
        async_view_set_system_visibility_state(view_id, Web::HTML::VisibilityState::Visible);
        m_tabs.set(id, move(tab));
        say("popup {} {} {} {} {}", id, from, size.width(), size.height(), extension);
    }
    virtual void extension_popup_resize(u64 view_id, Gfx::IntSize size) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("popup-size {} {} {}", id, size.width(), size.height()); });
    }
    virtual void extension_popup_show(u64 view_id) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("popup-ready {}", id); });
    }
    virtual void extension_popup_close(u64 view_id) override
    {
        i64 gone = 0;
        with_tab(view_id, [&](i64 id, Tab&) { gone = id; });
        if (gone == 0)
            return;
        m_tabs.remove(gone);
        say("popup-gone {}", gone);
    }
    virtual void installed_extensions_changed(String extensions) override
    {
        auto parsed = JsonValue::from_string(extensions);
        if (parsed.is_error() || !parsed.value().is_array())
            return;
        StringBuilder line;
        parsed.value().as_array().for_each([&](JsonValue const& value) {
            auto const& extension = value.as_object();
            auto is = [&](StringView name) { return extension.get_bool(name).value_or(false); };
            auto text = [&](StringView name) { return escaped(extension.get_string(name).value_or({})); };
            if (is("removed"sv))
                return;
            StringBuilder may;
            if (auto groups = extension.get_array("permissions"sv); groups.has_value()) {
                groups->for_each([&](JsonValue const& group) {
                    add_paragraph(may, group.as_object().get_string("heading"sv).value_or({}));
                    group.as_object().get_array("lines"sv)->for_each([&](JsonValue const& permission) {
                        may.appendff("\n{}", permission.as_string());
                    });
                });
            }
            line.appendff("{}{}\t{}\t{}\t{}{}{}{}\t{}\t{}", line.is_empty() ? ""sv : "\t"sv, text("id"sv), text("name"sv), text("version"sv),
                is("enabled"sv) ? "e"sv : ""sv, is("canReview"sv) ? "r"sv : ""sv, is("updatePending"sv) ? "u"sv : ""sv, is("hasOptions"sv) ? "o"sv : ""sv,
                text("loadError"sv), escaped(may.string_view().trim_whitespace()));
        });
        say("installed {}", line.string_view());
    }
    virtual void extension_notice(String title, String text) override { say("told {}\t{}", escaped(title), escaped(text)); }
    virtual void choose_extension_to_install() override { say("pick-extension"); }

    // By the names that LibWebView/Settings.cpp keeps them under.
    void set(StringView what, StringView value)
    {
        auto within = [](StringView name, JsonValue held) {
            JsonObject object;
            object.set(name, move(held));
            return object;
        };
        bool const on = value == "1"sv;
        JsonObject changes;
        if (what == "zoom"sv) {
            changes.set("content"sv, within("defaultZoomLevelFactor"sv, value.to_number<double>().value_or(100) / 100));
        } else if (what == "colours"sv) {
            changes.set("appearance"sv, within("websiteColorScheme"sv, value == "dark"sv ? "dark"sv : "light"sv));
        } else if (what == "autoplay"sv) {
            auto policy = value == "aloud"sv ? "allow-audio-and-video"sv
                : value == "still"sv         ? "block-audio-and-video"sv
                                             : "block-audio"sv;
            changes.set("autoplay"sv, within("policy"sv, policy));
        } else if (what == "signal"sv) {
            changes.set("globalPrivacyControl"sv, on);
        } else if (what == "adverts"sv) {
            JsonObject lists;
            lists.set("easyList"sv, on);
            lists.set("easyPrivacy"sv, on);
            auto blockers = within("enabled"sv, on);
            blockers.set("builtInLists"sv, move(lists));
            changes.set("contentBlockers"sv, move(blockers));
            changes.set("backgroundNetworking"sv, within("features"sv, within("contentBlockerSubscriptionUpdates"sv, on)));
        } else if (Web::Permissions::permission_name_from_string(what).has_value()) {
            changes.set(what, within("policy"sv, on ? "ask"sv : "block"sv));
        } else {
            return;
        }
        async_update_settings(++m_settings_change, changes.serialized().to_byte_string());
    }

    Optional<WebView::SearchEngine> search_engine() const
    {
        for (auto const& engine : WebView::builtin_search_engines()) {
            if (engine.name == m_search.view())
                return engine;
        }
        return {};
    }

    void edit(u64 view, StringView what)
    {
        if (what == "undo"sv)
            async_view_undo(view);
        else if (what == "redo"sv)
            async_view_redo(view);
        else if (what == "cut"sv)
            async_view_cut_selection(view);
        else if (what == "copy"sv)
            async_view_copy_selection(view);
        else if (what == "paste"sv)
            async_view_paste(view, Web::Clipboard::PasteMode::AllMimeTypes);
        else if (what == "select"sv)
            async_view_select_all(view);
    }

    void adopt(u64 view_id, Optional<u64> source, bool is_shown)
    {
        i64 from = 0;
        if (source.has_value())
            with_tab(*source, [&](i64 id, Tab&) { from = id; });
        auto id = --m_opened;
        add_tab(id, view_id);
        say("opened {} {} {}", from, id, is_shown ? 1 : 0);
    }

    void open_tab(i64 id, WebView::IsPrivate is_private) { add_tab(id, create(is_private)); }

    // A link pressed with the web's Control, Shift or the middle button.
    void open_in_new_tab(Web::HTML::PreparedNavigationDescriptor navigation, Optional<u64> source, WebView::IsPrivate is_private, bool is_shown)
    {
        auto view = create(is_private);
        adopt(view, source, is_shown);
        if (!is_shown)
            set_shown(view, false);
        async_view_load_navigation(view, move(navigation));
    }

    u64 create(WebView::IsPrivate is_private)
    {
        auto answer = create_view({
            .is_private = is_private,
            .device_pixel_ratio = m_scale,
            .maximum_frames_per_second = 60,
            .display_id = {},
            .high_dynamic_range_headroom = {},
            .system_theme = m_theme,
            .screen_rects = {},
            .owner_view_id = {},
            .websites_prefer_dark = false,
            .is_tab = true,
        });
        return answer.view_id();
    }

    // The engine loads no page whose certificate it refuses, and blocks or
    // upgrades what an encrypted page asks for unencrypted, so its origin says
    // it all. An error has the address of the page it stands for, but an
    // opaque origin.
    static ByteString connection(Optional<URL::Origin> const& origin)
    {
        if (!origin.has_value() || origin->is_opaque())
            return "unknown "sv;
        auto scheme = origin->scheme();
        if (scheme == "https"sv)
            return ByteString::formatted("encrypted {}", origin->serialize());
        if (scheme == "http"sv && Web::SecureContexts::is_origin_potentially_trustworthy(*origin) == Web::SecureContexts::Trustworthiness::NotTrustworthy)
            return ByteString::formatted("plain {}", origin->serialize());
        return "unknown "sv;
    }

    static ByteString allowed(Vector<WebView::SitePermissionRow> const& rows)
    {
        auto answer = [&](Web::Permissions::PermissionName name) {
            for (auto const& row : rows) {
                if (row.name != name || !row.decision.has_value())
                    continue;
                switch (*row.decision) {
                case WebView::PermissionDecision::Allow:
                    return "always"sv;
                case WebView::PermissionDecision::AllowOnce:
                    return "once"sv;
                case WebView::PermissionDecision::Block:
                    return "never"sv;
                }
            }
            return "later"sv;
        };
        using enum Web::Permissions::PermissionName;
        return ByteString::formatted("{} {} {}", answer(Camera), answer(Microphone), answer(Notifications));
    }

    void add_tab(i64 id, u64 view_id)
    {
        auto tab = make<Tab>();
        tab->view_id = view_id;
        async_view_set_presents_from_cpu_memory(tab->view_id, true);
        async_view_set_viewport(tab->view_id, m_size.to_type<Web::DevicePixels>(), m_scale);
        m_tabs.set(id, move(tab));
    }

    static ErrorOr<void> save(Tab& tab, StringView path)
    {
        auto frame = tab.frames.displayed_frame();
        if (!frame.has_value() || !frame->shared_image_buffer)
            return Error::from_string_literal("no frame yet");
        auto bitmap = frame->shared_image_buffer->bitmap();
        return write_png(*TRY(bitmap->cropped({ {}, frame->size })), path);
    }

    static ErrorOr<void> write_png(Gfx::Bitmap const& bitmap, StringView path)
    {
        auto png = TRY(Gfx::PNGWriter::encode(bitmap));
        auto file = TRY(Core::File::open(path, Core::File::OpenMode::Write));
        return file->write_until_depleted(png);
    }

    void with_tab(u64 view_id, auto&& f)
    {
        for (auto& it : m_tabs) {
            if (it.value->view_id == view_id) {
                f(it.key, *it.value);
                return;
            }
        }
    }

    virtual void view_install_backing_stores(u64 view_id, u64 page_id, Vector<i32> ids, Vector<Gfx::SharedImage> images) override
    {
        with_tab(view_id, [&](i64, Tab& tab) {
            auto front = ids.first();
            if (tab.frames.install(move(ids), move(images)).is_error())
                async_release_backing_store(page_id, front);
            else
                tab.page_id = page_id;
        });
    }
    virtual void view_add_backing_stores(u64 view_id, Vector<i32> ids, Vector<Gfx::SharedImage> images) override
    {
        with_tab(view_id, [&](i64, Tab& tab) {
            if (auto result = tab.frames.add(move(ids), move(images)); result.is_error())
                warnln("flit-bridge: a page's frame was refused: {}", result.error());
        });
    }
    virtual void view_retire_backing_stores(u64 view_id, Vector<i32> ids) override
    {
        with_tab(view_id, [&](i64, Tab& tab) { tab.frames.retire(ids); });
    }
    virtual void view_present_backing_store(u64 view_id, u64 page_id, i32 id, Gfx::IntSize size, double scale) override
    {
        with_tab(view_id, [&](i64, Tab& tab) {
            auto release = tab.frames.present(id, size, scale).bitmap_id_to_release;
            if (tab.answered < tab.told)
                tab.held.append({ page_id, release, tab.told });
            else
                async_release_backing_store(page_id, release);
        });
    }
    virtual void view_accept_presented_backing_store(u64 view_id, i32, Gfx::IntRect) override
    {
        with_tab(view_id, [&](i64 id, Tab& tab) {
            auto frame = tab.frames.displayed_frame();
            if (!frame.has_value() || !frame->shared_image_buffer)
                return;
            auto bitmap = frame->shared_image_buffer->bitmap();
            auto area = area_for(bitmap->scanline_u8(0));
            area_info info;
            if (get_area_info(area, &info) != B_OK || info.address != bitmap->scanline_u8(0)) {
                warnln("flit-bridge: a frame is not at the start of its memory");
                return;
            }
            // Haiku lets another program map memory only once its owner says so.
            if (!(info.protection & B_CLONEABLE_AREA)) {
                auto status = set_area_protection(area, B_READ_AREA | B_WRITE_AREA | B_CLONEABLE_AREA);
                if (status != B_OK) {
                    warnln("flit-bridge: a frame's memory cannot be shared: {}", strerror(status));
                    return;
                }
            }
            ++tab.told;
            say("frame {} {} {} {} {}", id, area, bitmap->pitch(), frame->size.width(), frame->size.height());
        });
    }
    virtual void view_keep_front_backing_store_as_backup(u64 view_id) override
    {
        with_tab(view_id, [&](i64, Tab& tab) { tab.frames.keep_front_as_backup(); });
    }
    virtual void view_clear_backup_backing_store(u64 view_id) override
    {
        with_tab(view_id, [&](i64, Tab& tab) { tab.frames.clear_backup(); });
    }
    virtual void view_clear_backing_stores(u64 view_id) override
    {
        with_tab(view_id, [&](i64, Tab& tab) { tab.frames.clear(); });
    }
    virtual void view_cursor_change(u64 view_id, Gfx::Cursor cursor) override
    {
        with_tab(view_id, [&](i64 id, Tab&) {
            // FIXME: A picture a page gives for its cursor is not shown.
            auto const* standard = cursor.get_pointer<Gfx::StandardCursor>();
            say("cursor {} {}", id, standard ? Gfx::standard_cursor_to_string(*standard) : "Arrow"sv);
        });
    }
    virtual void view_title_change(u64 view_id, Utf16String title) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("title {} {}", id, title); });
    }
    virtual void view_url_change(u64 view_id, URL::URL url) override
    {
        with_tab(view_id, [&](i64 id, Tab& tab) {
            tab.url = url;
            say("address {} {}", id, url);
        });
    }
    virtual void view_loading_state_change(u64 view_id, bool is_loading) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("loading {} {}", id, is_loading ? 1 : 0); });
    }
    virtual void view_state_changed(u64 view_id, Hub::ViewState state) override
    {
        with_tab(view_id, [&](i64 id, Tab& tab) {
            say("history {} {} {}", id, state.can_navigate_back ? 1 : 0, state.can_navigate_forward ? 1 : 0);
            if (auto zoom = round_to<int>(state.zoom_level * 100); zoom != tab.zoom) {
                tab.zoom = zoom;
                say("zoomed {} {}", id, zoom);
            }
            if (auto now = connection(state.permission_origin); now != tab.connection) {
                tab.connection = now;
                say("connection {} {}", id, now);
            }
            if (auto now = allowed(state.site_permission_rows); now != tab.allowed) {
                tab.allowed = now;
                say("allowed {} {}", id, now);
            }
            auto sound = state.page_mute_state == Web::HTML::MuteState::Muted ? "muted"sv
                : state.plays_audio_indicator_visible                         ? "playing"sv
                                                                              : "silent"sv;
            if (sound != tab.sound) {
                tab.sound = sound;
                say("sound {} {}", id, sound);
            }
        });
    }
    virtual void view_find_in_page(u64 view_id, size_t match, Optional<size_t> count) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("found {} {} {}", id, count.value_or(0) ? match + 1 : 0, count.value_or(0)); });
    }
    virtual void view_visited_page(u64 view_id, URL::URL url, Optional<String> title, WebView::HistoryVisitTransition) override
    {
        visited(view_id, url, title.value_or({}));
    }
    virtual void view_visited_page_title_change(u64 view_id, URL::URL url, String title) override
    {
        visited(view_id, url, title);
    }
    void visited(u64 view_id, URL::URL const& url, String const& title)
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("visited {} {}\t{}", id, escaped(url), escaped(title)); });
    }
    virtual void view_favicon_change(u64 view_id, Optional<Gfx::ShareableBitmap> favicon, Optional<URL::URL>, Vector<URL::URL>) override
    {
        with_tab(view_id, [&](i64 id, Tab& tab) {
            auto host = tab.url.serialized_host().to_byte_string();
            if (m_icons.is_empty() || host.is_empty() || host.starts_with('.') || host.contains('/') || !favicon.has_value() || !favicon->is_valid()) {
                say("icon {} ", id);
                return;
            }
            auto path = ByteString::formatted("{}/{}.png", m_icons, host);
            if (auto result = write_png(*favicon->bitmap(), path); result.is_error())
                warnln("flit-bridge: an icon was not kept: {}", result.error());
            else
                say("icon {} {}", id, escaped(path));
        });
    }
    virtual void view_open_new_view(u64 view_id, u64 new_view_id, Hub::ViewState, Web::HTML::ActivateTab activate, Web::HTML::WebViewHints) override
    {
        adopt(new_view_id, view_id, activate == Web::HTML::ActivateTab::Yes);
    }
    virtual void app_open_view_in_new_tab(u64 view_id, Optional<u64> source, WebView::IsPrivate, Web::HTML::ActivateTab activate) override
    {
        adopt(view_id, source, activate == Web::HTML::ActivateTab::Yes);
    }
    virtual void view_fullscreen_window(u64 view_id) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("fill {} 1", id); });
    }
    virtual void view_exit_fullscreen_window(u64 view_id) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("fill {} 0", id); });
    }
    virtual void view_crash_overlay_state_change(u64 view_id, bool is_down) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("crashed {} {}", id, is_down ? 1 : 0); });
    }
    virtual void view_close(u64 view_id) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("closed {}", id); });
    }
    // What the page has no use for of what is typed.
    virtual void view_finish_handling_key_event(u64 view_id, u64, Web::KeyEvent event) override
    {
        using enum Web::UIEvents::KeyCode;
        auto held = event.modifiers & (Web::UIEvents::Mod_Ctrl | Web::UIEvents::Mod_Alt | Web::UIEvents::Mod_Super);
        if (event.type != Web::KeyEvent::Type::KeyDown || held != Web::UIEvents::Mod_Ctrl)
            return;
        bool shift = event.modifiers & Web::UIEvents::Mod_Shift;
        if (event.key == Key_Z)
            edit(view_id, shift ? "redo"sv : "undo"sv);
        else if (event.key == Key_X)
            edit(view_id, "cut"sv);
        else if (event.key == Key_C)
            edit(view_id, "copy"sv);
        else if (event.key == Key_V)
            edit(view_id, "paste"sv);
        else if (event.key == Key_A)
            edit(view_id, "select"sv);
    }
    virtual void view_request_alert(u64 view_id, Utf16String text) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("alert {} {}", id, escaped(text)); });
    }
    virtual void view_request_confirm(u64 view_id, Utf16String text) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("confirm {} {}", id, escaped(text)); });
    }
    virtual void view_request_prompt(u64 view_id, Utf16String text, Utf16String otherwise) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("prompt {} {}\t{}", id, escaped(otherwise), escaped(text)); });
    }
    virtual void view_request_before_unload(u64 view_id, u64 question, String) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("leave {} {}", id, question); });
    }
    virtual void view_request_external_url_confirmation(u64 view_id, u64 question, URL::URL, URL::Origin, String program) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("outside {} {} {}", id, question, escaped(program)); });
    }
    virtual void external_url_resolve_handler(u64 request, URL::URL url) override
    {
        entry_ref program;
        if (be_roster->FindApp(program_for(url).characters(), &program) == B_OK)
            async_external_url_handler_resolved(request, s_handler, String::from_utf8_with_replacement_character({ program.name, strlen(program.name) }), false);
        else
            async_external_url_handler_resolved(request, Optional<u64> {}, String {}, false);
    }
    virtual void external_url_launch(u64, u64 request, URL::URL url) override
    {
        auto address = url.serialize().to_byte_string();
        char* arguments[] = { const_cast<char*>(address.characters()) };
        auto status = be_roster->Launch(program_for(url).characters(), 1, arguments);
        async_external_url_launched(request, status == B_OK || status == B_ALREADY_RUNNING);
    }
    static ByteString program_for(URL::URL const& url) { return ByteString::formatted("application/x-vnd.Be.URL.{}", url.scheme()); }
    virtual void view_request_permission(u64 view_id, u64 question, WebView::PermissionPromptRequest request) override
    {
        if (request.kind != WebView::PermissionPromptKind::Question) {
            async_view_answer_permission_request(view_id, question, Web::Permissions::PromptOutcome::Dismissed);
            return;
        }
        with_tab(view_id, [&](i64 id, Tab&) {
            say("permission {} {} {} {}", id, question, Web::Permissions::to_string(request.name), escaped(request.top_level_origin.serialize()));
        });
    }
    virtual void notification_show(u64 number, u64, Optional<u64>, Web::NotificationsAPI::NotificationData data, String site, Optional<Gfx::ShareableBitmap>) override
    {
        say("notice {} {}\t{}\t{}", number, escaped(data.title), escaped(data.body), escaped(site));
        async_notification_shown(number);
    }
    // FIXME: No page can have one sign in with a key yet.
    virtual void view_request_passkey_choice(u64 view_id, u64 question, WebView::PasskeyChoiceKind, String, Vector<Utf16String>) override
    {
        async_view_answer_passkey_choice(view_id, question, {});
    }
    virtual void view_request_security_key_prompt(u64 view_id, u64 question, WebView::SecurityKeyPromptKind, String, ByteBuffer) override
    {
        async_view_answer(view_id, question, false);
    }
    virtual void view_request_pin(u64 view_id, u64 question, WebView::PinPromptReason, String) override
    {
        async_view_answer_pin(view_id, question, {});
    }
    virtual void view_request_paste_confirmation(u64 view_id, u64 question) override
    {
        async_view_answer(view_id, question, true);
    }
    // FIXME: No date or colour can be picked yet: the picker closes at once.
    virtual void view_request_date_picker(u64 view_id, Utf16String, Utf16String, Utf16String, Utf16String) override
    {
        async_view_date_picker_closed(view_id, {});
    }
    virtual void view_request_color_picker(u64 view_id, Color) override
    {
        async_view_color_picker_update(view_id, {}, Web::HTML::ColorPickerUpdateState::Closed);
    }
    virtual void view_request_select_dropdown(u64 view_id, u64 list, Gfx::IntPoint, i32, float, Vector<Web::HTML::SelectItem> items) override
    {
        StringBuilder line;
        auto option = [&](Web::HTML::SelectItemOption const& item) {
            if (!item.disabled)
                line.appendff("\t{} {} {}", item.id, item.selected ? 1 : 0, escaped(item.label));
        };
        for (auto const& item : items) {
            item.visit(
                [&](Web::HTML::SelectItemOption const& item) { option(item); },
                [&](Web::HTML::SelectItemOptionGroup const& group) {
                    line.append("\t-"sv);
                    for (auto const& item : group.items)
                        option(item);
                    line.append("\t-"sv);
                },
                [&](Web::HTML::SelectItemSeparator const&) { line.append("\t-"sv); });
        }
        auto text = line.to_byte_string();
        with_tab(view_id, [&](i64 id, Tab&) { say("choose {} {} {}", id, list, text.is_empty() ? ""sv : text.substring_view(1)); });
    }
    virtual void view_request_context_menu(u64 view_id, WebView::ContextMenuRequest request) override
    {
        auto address = [](auto const& navigation) { return navigation.has_value() ? escaped(navigation->url) : ByteString {}; };
        auto link = address(request.link_navigation);
        auto image = ByteString {};
        if (request.kind == WebView::ContextMenuKind::Link && link.is_empty())
            link = address(request.navigation);
        if (request.kind == WebView::ContextMenuKind::Image)
            image = address(request.navigation);
        auto selection = request.selected_text.has_value() ? escaped(*request.selected_text) : ByteString {};
        with_tab(view_id, [&](i64 id, Tab&) { say("menu {} {} {}\t{}\t{}", id, request.is_editable ? 1 : 0, link, image, selection); });
    }
    virtual void view_request_file_picker(u64 view_id, Web::HTML::FileFilter, Web::HTML::AllowMultipleFiles multiple) override
    {
        with_tab(view_id, [&](i64 id, Tab&) { say("files {} {}", id, multiple == Web::HTML::AllowMultipleFiles::Yes ? 1 : 0); });
    }
    virtual void app_ask_user_for_download_path(u64 question, ByteString file) override
    {
        say("where {} {}", question, escaped(LexicalPath { file }.basename()));
    }
    void tell(Hub::DownloadState const& download)
    {
        using enum WebView::FileDownloader::DownloadStatus;
        auto status = download.status == InProgress ? "going"sv
            : download.status == Paused            ? "paused"sv
            : download.status == Completed         ? "done"sv
            : download.status == Canceled          ? "stopped"sv
                                                   : "failed"sv;
        say("download {} {} {} {} {} {} {} {}", download.id, status, download.downloaded_size, download.total_size.value_or(0),
            download.bytes_per_second.value_or(0), download.can_resume ? 1 : 0, download.can_retry ? 1 : 0, escaped(download.destination));
    }
    virtual void download_added(Hub::DownloadState download) override { tell(download); }
    virtual void download_updated(Hub::DownloadState download) override { tell(download); }
    virtual void download_removed(u64 id, WebView::IsPrivate) override { say("forgotten {}", id); }
    virtual void app_display_error_dialog(String text) override { say("trouble {}", escaped(text)); }
    virtual void app_set_clipboard_text(String text, WebView::Application::ClipboardType type) override
    {
        if (type != WebView::Application::ClipboardType::Text)
            return;
        auto bytes = text.bytes_as_string_view();
        write({ { "text/plain", { bytes.characters_without_null_termination(), bytes.length() } } });
    }
    virtual void app_insert_clipboard_item(Web::Clipboard::SystemClipboardItem item) override
    {
        Forms forms;
        for (auto const& form : item.system_clipboard_representations) {
            auto const* bytes = form.data.get_pointer<ByteString>();
            auto type = Web::MimeSniff::MimeType::parse(form.name);
            if (bytes && type.has_value())
                forms.emplace_back(std::string { type->essence().to_byte_string().characters() }, std::string { bytes->characters(), bytes->length() });
        }
        write(forms);
    }
    static void write(Forms const& forms)
    {
        if (!write_clipboard(forms))
            say("trouble {}", "The clipboard could not be written."sv);
    }
    virtual void app_read_clipboard_text(u64 request, WebView::Application::ClipboardType type) override
    {
        Utf16String text;
        if (type == WebView::Application::ClipboardType::Text) {
            for (auto const& [name, bytes] : read_clipboard()) {
                if (name == "text/plain")
                    text = Utf16String::from_utf8_with_replacement_character({ bytes.data(), bytes.size() });
            }
        }
        async_answer_clipboard_text(request, move(text));
    }
    virtual void app_read_clipboard_item(u64 request) override
    {
        Web::Clipboard::SystemClipboardItem item;
        for (auto const& [name, bytes] : read_clipboard()) {
            item.system_clipboard_representations.empend(
                String::from_utf8_with_replacement_character({ name.data(), name.size() }),
                ByteString { bytes.data(), bytes.size() });
        }
        async_answer_clipboard_item(request, move(item));
    }
    virtual void app_open_url_in_new_tab(URL::URL url, Web::HTML::ActivateTab, Optional<u64> source, WebView::IsPrivate) override
    {
        i64 from = 0;
        if (source.has_value())
            with_tab(*source, [&](i64 id, Tab&) { from = id; });
        say("wants {} {}", from, url);
    }
    virtual void app_open_navigation_in_new_tab(Web::HTML::PreparedNavigationDescriptor navigation, Web::HTML::ActivateTab activate, Optional<u64> source, WebView::IsPrivate is_private) override
    {
        open_in_new_tab(move(navigation), source, is_private, activate == Web::HTML::ActivateTab::Yes);
    }
    virtual void app_open_navigation_in_new_window(Web::HTML::PreparedNavigationDescriptor navigation, WebView::IsPrivate is_private) override
    {
        open_in_new_tab(move(navigation), {}, is_private, true);
    }
    virtual void app_open_url_in_new_window(URL::URL url, WebView::IsPrivate) override { say("wants 0 {}", url); }

    // The one number every program for another scheme has: the address names it.
    static constexpr u64 s_handler = 1;
    // And the one number the window has.
    static constexpr u64 s_window = 1;

    HashMap<i64, NonnullOwnPtr<Tab>> m_tabs;
    i64 m_opened { 0 };
    Gfx::IntSize m_size { 800, 600 };
    double m_scale { 1 };
    u64 m_input_id { 0 };
    ByteString m_icons;
    Vector<Hub::ExtensionAction> m_buttons;
    HashTable<ByteString> m_pictures;
    ByteString m_search { "DuckDuckGo"sv };
    u64 m_settings_change { 0 };

public:
    Core::AnonymousBuffer m_theme;
};

ErrorOr<int> ladybird_main(Main::Arguments arguments)
{
    TRY(Core::System::signal(SIGPIPE, SIG_IGN));
    Core::EventLoop event_loop;
    WebView::platform_init();

    Hub::UIInfo info {};
    info.preferred_languages = { "en"_string };
    info.supports_private_browsing_windows = true;
    IPC::MessageBuffer encoded;
    IPC::Encoder encoder { encoded };
    TRY(encoder.encode(info));

    Vector<ByteString> hub_arguments;
    for (auto argument : arguments.strings.slice(1))
        hub_arguments.append(argument);
    hub_arguments.append(ByteString::formatted("--ui-info={}", encode_hex(encoded.data().span())));
    hub_arguments.append(ByteString::formatted("--ui-pid={}", Core::System::getpid()));

    // The engine refuses a download at once if the folder it offers does not exist, and Haiku has no Downloads.
    char desktop[B_PATH_NAME_LENGTH];
    if (find_directory(B_DESKTOP_DIRECTORY, -1, true, desktop, sizeof(desktop)) == B_OK)
        TRY(Core::Environment::set("XDG_DOWNLOAD_DIR"sv, StringView { desktop, strlen(desktop) }, Core::Environment::Overwrite::No));

    auto hub_paths = TRY(WebView::get_paths_for_helper_process("ladybird-hub"sv));
    auto sockets = TRY(Core::System::socketpair(AF_LOCAL, SOCK_STREAM | SOCK_CLOEXEC, 0));
    Core::ProcessSpawnOptions options {
        .name = "ladybird-hub"sv,
        .executable = hub_paths.first(),
        .arguments = hub_arguments,
    };
    options.inherited_handles.append({ "ipc"sv, sockets[1] });
    auto hub = TRY(Core::Process::spawn(options));
    sockets[1].close();

    auto engine = adopt_ref(*new Engine(TRY(IPC::Transport::adopt_socket(move(sockets[0])))));
    engine->m_theme = TRY(Gfx::load_system_theme(ByteString::formatted("{}/themes/Default.ini", WebView::s_ladybird_resource_root)));
    (void)engine->initialize();
    engine->async_ui_did_start();
    say("ready");

    ByteBuffer unread;
    auto commands = Core::Notifier::construct(STDIN_FILENO, Core::Notifier::Type::Read);
    commands->on_activation = [&] {
        u8 bytes[4096];
        auto count = read(STDIN_FILENO, bytes, sizeof(bytes));
        if (count <= 0) {
            event_loop.quit(0);
            return;
        }
        unread.append(bytes, static_cast<size_t>(count));
        while (true) {
            auto end = StringView { unread }.find('\n');
            if (!end.has_value())
                break;
            auto line = ByteString { StringView { unread }.substring_view(0, *end) };
            unread = MUST(unread.slice(*end + 1, unread.size() - *end - 1));
            engine->obey(line);
        }
    };
    return event_loop.exec();
}
