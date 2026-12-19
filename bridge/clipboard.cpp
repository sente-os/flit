// Apart from main.cpp, whose engine has names of its own that Haiku's headers use.

#include "clipboard.h"

#include <Clipboard.h>
#include <Message.h>
#include <string.h>

// be_clipboard is there only in a program with a BApplication, which this is not.
static BClipboard& system_clipboard()
{
    static BClipboard clipboard("system");
    return clipboard;
}

Forms read_clipboard()
{
    auto& clipboard = system_clipboard();
    Forms forms;
    if (!clipboard.Lock())
        return forms;
    auto* data = clipboard.Data();
    char* name;
    type_code type;
    for (int32 i = 0; data != nullptr && data->GetInfo(B_MIME_TYPE, i, &name, &type) == B_OK; ++i) {
        void const* bytes;
        ssize_t size;
        if (strchr(name, '/') != nullptr && data->FindData(name, B_MIME_TYPE, &bytes, &size) == B_OK)
            forms.emplace_back(name, std::string(static_cast<char const*>(bytes), size));
    }
    clipboard.Unlock();
    return forms;
}

bool write_clipboard(Forms const& forms)
{
    auto& clipboard = system_clipboard();
    if (!clipboard.Lock())
        return false;
    clipboard.Clear();
    auto* data = clipboard.Data();
    bool written = data != nullptr;
    for (auto const& [type, bytes] : forms)
        written = written && data->AddData(type.c_str(), B_MIME_TYPE, bytes.data(), bytes.size()) == B_OK;
    written = written && clipboard.Commit() == B_OK;
    clipboard.Unlock();
    return written;
}
