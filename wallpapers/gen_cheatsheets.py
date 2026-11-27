#!/usr/bin/env python3
"""Generate the cheat-sheet wallpapers (one per monitor) for hyprpaper.

    python3 ~/.config/hypr/wallpapers/gen_cheatsheets.py

Content lives in the SHEETS table below: edit it and rerun. Each sheet is laid
out as cards in a masonry grid; the font size is picked automatically as the
largest that fits the screen. SVGs are rendered to PNG with rsvg-convert.
Keymaps were checked against the installed LazyVim (lazy/LazyVim) plus the
custom maps in ~/.config/nvim/lua/config/keymaps.lua and plugins/python.lua.
"""

import pathlib
import subprocess
import sys
from xml.sax.saxutils import escape

OUT_DIR = pathlib.Path(__file__).resolve().parent
FONT = "CaskaydiaMono Nerd Font Mono"  # Cascadia without ligatures (>> stays >>)
CHAR_W = 0.60  # advance width of the mono font, in em
TOP_RESERVED = 30  # waybar height

# Gotham (README.md). The names are kept from the old tokyonight palette so the
# card colours below still read naturally: RED is crimson, YELLOW bat-gold, etc.
BG, BG_DARK, CARD, BORDER = "#0b0b0d", "#050506", "#141317", "#2a2328"
FG, FG_DARK, COMMENT = "#e6dfd3", "#b9b2a8", "#6b6268"
BLUE, CYAN, GREEN, MAGENTA = "#7a8fa6", "#9fb8c4", "#8a9a5b", "#8e5ea2"
ORANGE, YELLOW, RED, TEAL = "#d9622b", "#e8b923", "#c41e3a", "#5f8f86"

# --------------------------------------------------------------------------
# Content. A row is (keys, description); keys == "" makes a full-width note.
# --------------------------------------------------------------------------

VIM_CARDS = [
    ("Modes", GREEN, [
        ("i  a", "insert before / after"),
        ("v  V", "visual char / line"),
        ("<C-v>", "visual block"),
        ("R", "replace mode"),
        (":", "command line"),
        ("<Esc>", "back to normal"),
    ]),
    ("Motions", BLUE, [
        ("h j k l", "left down up right"),
        ("w  b", "next / prev word"),
        ("e  ge", "end of word / prev end"),
        ("W B E", "same, WORD (by spaces)"),
        ("0  ^  $", "start / 1st char / end"),
        ("gg  G", "first / last line"),
        ("42G", "go to line 42"),
        ("f{c}  t{c}", "to / till char {c}"),
        ("F{c}  T{c}", "same, backwards"),
        (";  ,", "repeat f/t  fwd / back"),
        ("%", "matching bracket"),
        ("{  }", "prev / next paragraph"),
        ("H  M  L", "screen top / mid / bot"),
        ("<C-d> <C-u>", "half page down / up"),
        ("zz", "center cursor line"),
    ]),
    ("Editing", MAGENTA, [
        ("I  A", "insert at start / end"),
        ("o  O", "new line below / above"),
        ("x", "delete char"),
        ("r{c}", "replace char with {c}"),
        ("J", "join line below"),
        ("~", "toggle case"),
        (".", "repeat last change"),
        ("u  <C-r>", "undo / redo"),
        (">>  <<", "indent / outdent"),
        ("=  ==", "auto-indent / line"),
        ("<C-a> <C-x>", "number +1 / -1"),
    ]),
    ("Operators", ORANGE, [
        ("d  c  y", "delete / change / yank"),
        ("p  P", "paste after / before"),
        ("dd cc yy", "whole line"),
        ("D  C", "to end of line"),
        ("gU  gu", "upper / lower case"),
        ("gcc  gc", "comment line / motion"),
        ("", "operator + count + motion:  d3w  c$  yG"),
    ]),
    ("Text objects", YELLOW, [
        ("iw  aw", "word (inner / around)"),
        ('i"  a"', "in / around quotes"),
        ("i(  a(", "in / around parens"),
        ("i{  a{", "in / around braces"),
        ("it  at", "in / around HTML tag"),
        ("ip  ap", "paragraph"),
        ("if  af", "function"),
        ("ic  ac", "class"),
        ("ia  aa", "argument"),
        ("", 'e.g.  ciw  di"  yap  da(  cit  vaf'),
    ]),
    ("Search & replace", CYAN, [
        ("/pat  ?pat", "search fwd / back"),
        ("n  N", "next / prev match"),
        ("*  #", "word under cursor"),
        (":%s/a/b/g", "replace all a -> b"),
        (":%s/a/b/gc", "... with confirm"),
        ("<Esc>", "clear highlight"),
    ]),
    ("Visual mode", GREEN, [
        ("o", "jump to other end"),
        ("gv", "reselect last"),
        (">  <", "indent selection"),
        ("I  A", "block insert / append"),
        ("J  K", "move selection down / up"),
    ]),
    ("Registers & macros", RED, [
        ('"ay  "ap', "yank / paste register a"),
        ('"+y  "+p', "system clipboard"),
        ('"0p', "paste last yank"),
        (":reg", "list registers"),
        ("qa ... q", "record macro a"),
        ("@a  @@", "play a / replay last"),
        ("5@a", "play 5 times"),
    ]),
    ("Marks & jumps", TEAL, [
        ("ma", "set mark a"),
        ("'a  `a", "to mark line / exact"),
        ("<C-o> <C-i>", "jump back / forward"),
        ("g;  g,", "older / newer change"),
        ("gi", "resume last insert"),
    ]),
    ("Files & folds", BLUE, [
        (":w  :q", "write / quit"),
        (":wq  :q!", "write+quit / discard"),
        (":wa  :qa", "all buffers"),
        (":e file", "open file"),
        ("za", "toggle fold"),
        ("zR  zM", "open / close all folds"),
    ]),
]

LAZYVIM_CARDS = [
    ("General", GREEN, [
        ("SPC", "leader key (Space), wait for menu"),
        ("SPC e", "Neo-tree: focus, close if inside"),
        ("<C-s>", "save file"),
        ("SPC qq", "quit all"),
        ("SPC qs", "restore session"),
        ("SPC l", "Lazy (plugins)"),
        ("SPC cm", "Mason (LSP / tools)"),
        ("SPC fn", "new file"),
        ("SPC sk", "search keymaps"),
    ]),
    ("Find  (Snacks picker)", BLUE, [
        ("SPC SPC", "find files (root)"),
        ("SPC ff  fF", "find files root / cwd"),
        ("SPC fr", "recent files"),
        ("SPC ,", "switch buffer"),
        ("SPC /", "grep (root)"),
        ("SPC sw", "grep word / selection"),
        ("SPC fc", "find config file"),
        ("SPC sh", "help pages"),
        ("SPC sr", "search & replace (grug-far)"),
        ("SPC sR", "resume last picker"),
    ]),
    ("Navigate", CYAN, [
        ("s", "flash jump (type 2 chars)"),
        ("S", "flash treesitter select"),
        ("<C-h/j/k/l>", "go to left/down/up/right win"),
        ("H  L", "prev / next buffer"),
        ("[b  ]b", "prev / next buffer"),
        ("<A-j>  <A-k>", "move line down / up"),
        ("[q  ]q", "prev / next quickfix"),
        ("<C-Arrows>", "resize window"),
    ]),
    ("Buffers & windows", MAGENTA, [
        ("SPC bd", "delete buffer"),
        ("SPC bo", "delete other buffers"),
        ("SPC bb", "alternate buffer"),
        ("SPC -", "split below"),
        ("SPC |", "split right"),
        ("SPC wd", "close window"),
        ("SPC wm", "zoom window"),
        ("SPC TAB TAB", "new tab"),
    ]),
    ("LSP / code", ORANGE, [
        ("gd", "go to definition"),
        ("gr", "references"),
        ("gI  gy", "implementation / type def"),
        ("gD", "declaration"),
        ("K  gK", "hover docs / signature"),
        ("SPC ca", "code action"),
        ("SPC cr", "rename symbol"),
        ("SPC cf", "format (autoformat is off)"),
        ("SPC cd", "line diagnostics"),
        ("]d [d  ]e [e", "next / prev diag / error"),
        ("SPC ss", "document symbols"),
        ("SPC xx", "Trouble diagnostics"),
    ]),
    ("Completion  (blink)", TEAL, [
        ("<CR>", "accept"),
        ("<C-n>  <C-p>", "next / prev item"),
        ("<C-Space>", "open menu / docs"),
        ("<C-e>", "close menu"),
        ("<Tab> <S-Tab>", "jump in snippet"),
        ("gco  gcO", "add comment below / above"),
    ]),
    ("Git", RED, [
        ("SPC gg", "lazygit"),
        ("SPC gs", "status picker"),
        ("SPC gl", "log"),
        ("SPC gf", "current file history"),
        ("SPC gb", "blame line"),
        ("SPC gB", "open in browser"),
        ("]h  [h", "next / prev hunk"),
        ("SPC ghs  ghr", "stage / reset hunk"),
        ("SPC ghp", "preview hunk"),
        ("SPC ghd", "diff this file"),
    ]),
    ("Python  (custom)", YELLOW, [
        ("SPC rr", "run file"),
        ("SPC ra", "run file with args"),
        ("SPC rp", "Python REPL"),
        ("SPC cv", "select venv"),
        ("SPC dPt", "debug test method"),
        ("SPC dPc", "debug test class"),
    ]),
    ("Debug  (DAP)", RED, [
        ("SPC db", "toggle breakpoint"),
        ("SPC dB", "conditional breakpoint"),
        ("SPC dc", "start / continue"),
        ("SPC dO", "step over"),
        ("SPC di  do", "step into / out"),
        ("SPC dC", "run to cursor"),
        ("SPC de", "eval expression"),
        ("SPC du", "toggle DAP UI"),
        ("SPC dt", "terminate"),
    ]),
    ("Test  (neotest)", GREEN, [
        ("SPC tt", "run file"),
        ("SPC tr", "run nearest"),
        ("SPC tT", "run all test files"),
        ("SPC tl", "run last"),
        ("SPC td", "debug nearest"),
        ("SPC ts", "summary panel"),
        ("SPC to", "show output"),
        ("SPC tw", "watch file"),
    ]),
    ("Toggles & UI", BLUE, [
        ("SPC uf", "autoformat on save"),
        ("SPC ul  uL", "line / relative numbers"),
        ("SPC uw", "word wrap"),
        ("SPC ud", "diagnostics"),
        ("SPC uh", "inlay hints"),
        ("SPC us", "spelling"),
        ("SPC un", "dismiss notifications"),
        ("<C-/>", "floating terminal"),
    ]),
]

GIT_CARDS = [
    ("Inspect", BLUE, [
        ("status -sb", "short status + branch"),
        ("log --oneline --graph --all", "history graph"),
        ("log -p <file>", "history of a file"),
        ("diff", "unstaged changes"),
        ("diff --staged", "staged changes"),
        ("show <sha>", "show a commit"),
        ("blame <file>", "who changed each line"),
    ]),
    ("Stage & commit", GREEN, [
        ("add <file>", "stage a file"),
        ("add -p", "stage hunk by hunk"),
        ("add -A", "stage everything"),
        ("restore --staged <f>", "unstage"),
        ('commit -m "msg"', "commit staged"),
        ('commit -am "msg"', "stage tracked + commit"),
        ("commit --amend --no-edit", "add to last commit"),
        ('commit --amend -m "msg"', "reword last commit"),
    ]),
    ("Branches", MAGENTA, [
        ("branch -vv", "list + upstream"),
        ("switch <name>", "change branch"),
        ("switch -c <name>", "create + switch"),
        ("switch -", "previous branch"),
        ("branch -m <new>", "rename current"),
        ("branch -d <name>", "delete (merged)"),
        ("branch -D <name>", "force delete"),
        ("push origin -d <name>", "delete remote branch"),
    ]),
    ("Remote & sync", CYAN, [
        ("clone <url>", "copy a repo"),
        ("remote -v", "list remotes"),
        ("fetch -p", "fetch + prune"),
        ("pull --rebase", "pull, linear history"),
        ("push", "push current branch"),
        ("push -u origin HEAD", "first push, set upstream"),
        ("push --force-with-lease", "safe force push"),
    ]),
    ("Merge & rebase", ORANGE, [
        ("merge <branch>", "merge into current"),
        ("rebase master", "replay onto master"),
        ("rebase -i HEAD~3", "squash / reorder / edit"),
        ("rebase --continue", "after fixing conflicts"),
        ("merge|rebase --abort", "give up, back to before"),
        ("checkout --theirs <f>", "take their side (--ours)"),
        ("cherry-pick <sha>", "copy a commit here"),
    ]),
    ("Undo", RED, [
        ("restore <file>", "discard file changes"),
        ("reset --soft HEAD~1", "undo commit, keep staged"),
        ("reset HEAD~1", "undo commit, keep changes"),
        ("reset --hard HEAD~1", "drop commit + changes (!)"),
        ("revert <sha>", "new commit that undoes"),
        ("reflog", "find 'lost' commits"),
        ("clean -fdn / -fd", "preview / delete untracked"),
    ]),
    ("Stash", YELLOW, [
        ("stash -u", "save WIP incl. untracked"),
        ("stash list", "list stashes"),
        ("stash pop", "apply + drop latest"),
        ("stash apply stash@{1}", "apply, keep it"),
        ("stash show -p", "view latest stash"),
        ("stash drop", "delete latest"),
    ]),
    ("Tags & search", TEAL, [
        ('tag -a v1.0 -m "msg"', "annotated tag"),
        ("push --tags", "push tags"),
        ('log -S "text"', "commits adding/removing text"),
        ('log --since="2 weeks"', "recent commits"),
        ("bisect start/good/bad", "find the bad commit"),
    ]),
    ("GitHub CLI", GREEN, [
        ("gh repo clone o/r", "clone from GitHub"),
        ("gh pr create", "open a pull request"),
        ("gh pr list / status", "PRs in this repo"),
        ("gh pr checkout <n>", "check out PR #n"),
        ("gh pr view --web", "open PR in browser"),
        ("gh run watch", "follow CI run"),
    ]),
]

GIT_FLOW = {
    "boxes": [("Working dir", FG_DARK), ("Staging", GREEN), ("Local repo", BLUE), ("Remote", MAGENTA)],
    "fwd": ["add", "commit", "push"],
    "back": ["restore --staged", "reset --soft HEAD~1", "fetch / pull"],
}

SHEETS = [
    dict(name="nvim-vertical", w=1080, h=1920, cols=2, title="vim", accent=GREEN,
         subtitle="core motions & editing  ·  count + operator + motion",
         cards=VIM_CARDS, flow=None),
    dict(name="nvim-acer", w=2560, h=1440, cols=4, title="LazyVim", accent=BLUE,
         subtitle="SPC = <leader> = Space  ·  press SPC and wait for the which-key menu  ·  SPC sk searches all keymaps",
         cards=LAZYVIM_CARDS, flow=None),
    dict(name="git-aoc", w=1920, h=1080, cols=3, title="git", accent=ORANGE,
         subtitle="commands below start with  git  unless shown otherwise",
         cards=GIT_CARDS, flow=GIT_FLOW),
]

# --------------------------------------------------------------------------
# Layout
# --------------------------------------------------------------------------


def text_w(s, fs):
    return len(s) * fs * CHAR_W


def metrics(fs):
    return dict(
        lh=fs * 1.5,  # row line height
        pad=fs * 0.9,  # card inner padding
        title_h=fs * 1.9,  # card title block
        gap_kd=fs * 1.4,  # gap between keys and description
        card_gap=fs * 0.9,  # vertical gap between cards
    )


def card_height(rows, m):
    return m["pad"] + m["title_h"] + len(rows) * m["lh"] + m["pad"] * 0.6


def card_width_needed(card, fs, m):
    _, _, rows = card
    keys = [k for k, _ in rows if k]
    kmax = max((text_w(k, fs) for k in keys), default=0)
    widest = 0
    for k, d in rows:
        if k:
            widest = max(widest, kmax + m["gap_kd"] + text_w(d, fs))
        else:
            widest = max(widest, text_w(d, fs * 0.92))
    widest = max(widest, text_w(card[0].upper(), fs * 1.05) + fs)
    return 2 * m["pad"] + fs * 0.35 + widest, kmax


def masonry(cards, cols, m):
    heights = [0.0] * cols
    placed = []
    for card in cards:
        c = min(range(cols), key=lambda i: heights[i])
        h = card_height(card[2], m)
        placed.append((c, heights[c], h, card))
        heights[c] += h + m["card_gap"]
    return placed, max(heights) - m["card_gap"]


def geometry(sheet):
    W, H = sheet["w"], sheet["h"]
    margin = round(W * 0.028)
    col_gap = round(W * 0.016)
    title_fs = round(min(W, H) * 0.06)
    header_top = TOP_RESERVED + margin * 0.9
    header_h = title_fs * 1.55
    flow_h = H * 0.13 if sheet["flow"] else 0
    body_top = header_top + header_h + flow_h
    body_h = H - body_top - margin * 0.9 - 18  # 18: footer line
    col_w = (W - 2 * margin - (sheet["cols"] - 1) * col_gap) / sheet["cols"]
    return dict(margin=margin, col_gap=col_gap, title_fs=title_fs, header_top=header_top,
                header_h=header_h, flow_h=flow_h, body_top=body_top, body_h=body_h, col_w=col_w)


def fit_font(sheet, g):
    fs = 34.0
    while fs > 10:
        m = metrics(fs)
        _, used = masonry(sheet["cards"], sheet["cols"], m)
        wide = max(card_width_needed(c, fs, m)[0] for c in sheet["cards"])
        if used <= g["body_h"] and wide <= g["col_w"]:
            return fs, m, used
        fs -= 0.25
    sys.exit(f"{sheet['name']}: content does not fit")


# --------------------------------------------------------------------------
# SVG
# --------------------------------------------------------------------------


def t(x, y, s, fs, fill, weight="normal", anchor="start", extra=""):
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{fs:.2f}" fill="{fill}" '
            f'font-weight="{weight}" text-anchor="{anchor}" {extra}>{escape(s)}</text>')


def render_flow(flow, x0, y0, width, height, fs):
    out = []
    n = len(flow["boxes"])
    box_w = width * 0.15
    box_h = height * 0.42
    step = (width - box_w) / (n - 1)
    cy = y0 + height * 0.45
    for i, (label, color) in enumerate(flow["boxes"]):
        bx = x0 + i * step
        out.append(f'<rect x="{bx:.1f}" y="{cy - box_h / 2:.1f}" width="{box_w:.1f}" height="{box_h:.1f}" '
                   f'rx="10" fill="{CARD}" stroke="{color}" stroke-width="2"/>')
        out.append(t(bx + box_w / 2, cy + fs * 0.35, label, fs * 1.05, color, "bold", "middle"))
    for i in range(n - 1):
        x1 = x0 + i * step + box_w + 10
        x2 = x0 + (i + 1) * step - 10
        mid = (x1 + x2) / 2
        ya = cy - box_h * 0.18
        yb = cy + box_h * 0.18
        out.append(f'<line x1="{x1:.1f}" y1="{ya:.1f}" x2="{x2 - 4:.1f}" y2="{ya:.1f}" stroke="{FG_DARK}" '
                   f'stroke-width="2" marker-end="url(#arrow)"/>')
        out.append(t(mid, ya - fs * 0.45, flow["fwd"][i], fs * 0.95, FG, anchor="middle"))
        out.append(f'<line x1="{x2:.1f}" y1="{yb:.1f}" x2="{x1 + 4:.1f}" y2="{yb:.1f}" stroke="{COMMENT}" '
                   f'stroke-width="2" marker-end="url(#arrow-dim)"/>')
        out.append(t(mid, yb + fs * 1.15, flow["back"][i], fs * 0.85, COMMENT, anchor="middle"))
    return out


def render(sheet):
    W, H = sheet["w"], sheet["h"]
    g = geometry(sheet)
    fs, m, used = fit_font(sheet, g)
    placed, _ = masonry(sheet["cards"], sheet["cols"], m)
    # Center the grid vertically in the leftover space.
    body_top = g["body_top"] + max(0, (g["body_h"] - used) / 2)

    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" '
         f'font-family="{FONT}" xml:space="preserve">',
         "<defs>",
         f'<radialGradient id="bg" cx="0.5" cy="0.35" r="0.9"><stop offset="0" stop-color="{BG}"/>'
         f'<stop offset="1" stop-color="{BG_DARK}"/></radialGradient>',
         f'<marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
         f'<path d="M0,0 L10,5 L0,10 z" fill="{FG_DARK}"/></marker>',
         f'<marker id="arrow-dim" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
         f'<path d="M0,0 L10,5 L0,10 z" fill="{COMMENT}"/></marker>',
         "</defs>",
         f'<rect width="{W}" height="{H}" fill="url(#bg)"/>']

    # Header: title, accent underline, subtitle.
    mx, tfs = g["margin"], g["title_fs"]
    base = g["header_top"] + tfs * 0.85
    o.append(t(mx, base, sheet["title"], tfs, sheet["accent"], "bold"))
    sub_x = mx + text_w(sheet["title"], tfs) + tfs * 0.6
    o.append(f'<rect x="{sub_x - tfs * 0.3:.1f}" y="{base - tfs * 0.62:.1f}" width="3" '
             f'height="{tfs * 0.66:.1f}" fill="{BORDER}"/>')
    sub_fs = min(tfs * 0.42, (W - sub_x - mx) / max(1, len(sheet["subtitle"])) / CHAR_W)
    o.append(t(sub_x, base - tfs * 0.12, sheet["subtitle"], sub_fs, COMMENT))

    if sheet["flow"]:
        o += render_flow(sheet["flow"], mx, g["header_top"] + g["header_h"], W - 2 * mx, g["flow_h"], fs)

    for col, y, h, card in placed:
        title, color, rows = card
        x = mx + col * (g["col_w"] + g["col_gap"])
        y += body_top
        w = g["col_w"]
        _, kmax = card_width_needed(card, fs, m)
        o.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{fs * 0.55:.1f}" '
                 f'fill="{CARD}" fill-opacity="0.92" stroke="{BORDER}" stroke-width="1.5"/>')
        o.append(f'<rect x="{x:.1f}" y="{y + fs * 0.6:.1f}" width="{fs * 0.22:.1f}" '
                 f'height="{h - fs * 1.2:.1f}" rx="{fs * 0.1:.1f}" fill="{color}"/>')
        ix = x + m["pad"] + fs * 0.35
        o.append(t(ix, y + m["pad"] + fs * 0.95, title.upper(), fs * 1.05, color, "bold",
                   extra='letter-spacing="1"'))
        ry = y + m["pad"] + m["title_h"]
        for k, d in rows:
            base_y = ry + m["lh"] * 0.72
            if k:
                o.append(t(ix, base_y, k, fs, FG, "bold"))
                o.append(t(ix + kmax + m["gap_kd"], base_y, d, fs, FG_DARK))
            else:
                o.append(t(ix, base_y, d, fs * 0.92, COMMENT, extra='font-style="italic"'))
            ry += m["lh"]

    o.append(t(W - mx, H - mx * 0.6, f"regenerate: python3 ~/.config/hypr/wallpapers/{pathlib.Path(__file__).name}",
               13, BORDER, anchor="end"))
    o.append("</svg>")
    return "\n".join(o), fs


def main():
    for sheet in SHEETS:
        svg, fs = render(sheet)
        svg_path = OUT_DIR / f"{sheet['name']}.svg"
        png_path = OUT_DIR / f"{sheet['name']}.png"
        svg_path.write_text(svg)
        subprocess.run(["rsvg-convert", "-w", str(sheet["w"]), "-h", str(sheet["h"]),
                        "-o", str(png_path), str(svg_path)], check=True)
        print(f"{png_path}  {sheet['w']}x{sheet['h']}  font {fs:.2f}px")


if __name__ == "__main__":
    main()
