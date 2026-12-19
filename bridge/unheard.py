#!/usr/bin/env python3
"""Writes a connection to the Hub that does nothing with every message the Hub
sends, so that the bridge names only those it hears: unheard.py IPC HEADER."""

import re
import sys


def types(arguments):
    """The arguments' types alone: a name left unused would be a warning."""
    parts, depth, start = [], 0, 0
    for i, c in enumerate(arguments + ","):
        depth += (c == "<") - (c == ">")
        if c == "," and depth == 0:
            parts.append(arguments[start:i].strip())
            start = i + 1
    return ", ".join(part.rsplit(" ", 1)[0] for part in parts if part)


source = open(sys.argv[1]).read()
endpoint = source[source.index("\nendpoint HubClient"):]
with open(sys.argv[2], "w") as header:
    header.write("// Written by bridge/unheard.py.\n#pragma once\n#include <Hub/HubClientEndpoint.h>\n"
                 "#include <Hub/HubServerEndpoint.h>\n#include <LibIPC/ConnectionToServer.h>\n\n"
                 "class Unheard : public IPC::ConnectionToServer<HubClientEndpoint, HubServerEndpoint> {\n"
                 "public:\n    using ConnectionToServer::ConnectionToServer;\n")
    for name, arguments in re.findall(r"^    (\w+)\((.*)\) =\|", endpoint, re.M):
        header.write(f"    virtual void {name}({types(arguments)}) override {{ }}\n")
    header.write("};\n")
