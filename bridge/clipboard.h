#pragma once

#include <string>
#include <utility>
#include <vector>

// The system's clipboard: what is on it, each form with its MIME type.
using Forms = std::vector<std::pair<std::string, std::string>>;

Forms read_clipboard();
bool write_clipboard(Forms const&);
