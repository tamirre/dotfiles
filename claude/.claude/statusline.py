#!/usr/bin/env python3
"""Claude Code status line:
user@host  dir │ model │ ctx bar 4% 39.3k/1.00M │ 5h bar 66% reset 14:00 │ 7d bar 43% reset Fri 10:00
Icons are Nerd Font Octicons (needs a Nerd Font in the terminal).
"""
import getpass, json, os, socket, sys, time

try:
    data = json.load(sys.stdin)
except Exception:
    data = {}

def rgb(h):
    h = h.lstrip("#")
    return "\033[38;2;%d;%d;%dm" % tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

# gruvbox dark palette (matches ~/.config/nvim/after/plugin/colors.lua)
RESET, BOLD = "\033[0m", "\033[1m"
DIM = rgb("#928374")      # gray
CYAN = rgb("#8ec07c")     # aqua
BLUE = rgb("#83a598")     # blue
MAGENTA = rgb("#d3869b")  # purple
GREEN = rgb("#b8bb26")
YELLOW = rgb("#fabd2f")
RED = rgb("#fb4934")
EMPTY = rgb("#504945")    # bg2, unfilled bar segments

def c(color, text):
    return f"{color}{text}{RESET}"

# Nerd Font Octicons: thin, monochrome
I_USER, I_DIR, I_MODEL, I_CTX = "\uf418", "\uf413", "\uf4bc", "\uf434"
I_5H, I_7D, I_RESET = "\uf43a", "\uf455", "\uf46a"

def ic(glyph):
    """Minimal monochrome icon, dimmed so it does not compete with the values."""
    return c(DIM, glyph)

def level(pct):
    """Green under 50%, yellow under 80%, red above."""
    return GREEN if pct < 50 else YELLOW if pct < 80 else RED

def bar(pct, width=8):
    filled = max(0, min(width, round(pct * width / 100)))
    return c(level(pct), "▰" * filled) + c(EMPTY, "▱" * (width - filled))

def k(n):
    return f"{n/1_000_000:.2f}M" if n >= 1_000_000 else f"{n/1000:.1f}k"

sep = c(DIM, " │ ")
parts = []

cwd = (data.get("workspace") or {}).get("current_dir") or data.get("cwd") or os.getcwd()
user = f"{getpass.getuser()}@{socket.gethostname().split('.')[0]}"
parts.append(f"{ic(I_USER)} {c(CYAN, user)}  {ic(I_DIR)} {c(BOLD + BLUE, os.path.basename(cwd))}")

model = (data.get("model") or {}).get("display_name")
if model:
    parts.append(f"{ic(I_MODEL)} {c(MAGENTA, model)}")

# Context window
cw = data.get("context_window") or {}
size = cw.get("context_window_size") or 200_000
cur = cw.get("current_usage")
if isinstance(cur, dict):
    used = sum(cur.get(x) or 0 for x in (
        "input_tokens", "cache_read_input_tokens", "cache_creation_input_tokens"))
    pct = used * 100 / size
    parts.append(f"{ic(I_CTX)} {bar(pct)} {c(level(pct), f'{pct:.0f}%')} {c(DIM, f'{k(used)}/{k(size)}')}")
else:
    parts.append(f"{ic(I_CTX)} {c(DIM, '--')}")

# Plan usage limits
rl = data.get("rate_limits") or {}
for key, icon, label, fmt in (("five_hour", I_5H, "5h", "%H:%M"),
                              ("seven_day", I_7D, "7d", "%a %H:%M")):
    r = rl.get(key)
    if not isinstance(r, dict) or r.get("used_percentage") is None:
        continue
    pct = r["used_percentage"]
    s = f"{ic(icon)} {c(DIM, label)} {bar(pct)} {c(level(pct), f'{pct:.0f}%')}"
    if r.get("resets_at"):
        s += c(DIM, f" {I_RESET} " + time.strftime(fmt, time.localtime(r["resets_at"])))
    parts.append(s)

print(sep.join(parts))
