# CCON changelog

CCON — an LTX console handler for AmigaOS: a mounted DOS handler
speaking the packet protocol, hosting any client, with the one feature
stock V47 `CON:` cannot do — **output scrollback**. It can also be
mounted as the system `CON:`/`RAW:`.

Beta build numbers (e.g. 1.2b16) are in parentheses as references.
Dates are release/build dates. 1.0, 1.1, 1.2, 1.2.1, 1.2.2, 1.2.3,
1.2.4, 1.2.5, 1.2.6, 1.2.7, 1.3.0, 1.3.1 and 1.3.2 are released and tagged.

---

## [1.3.3b1] — 2026-12-29 (beta)

Five requests, all reported by Hexaae. Checked on Workbench 3.2.1 in
FS-UAE; not yet on a real Amiga.

- **Alt+Return keeps the line without running it.** The line goes
  into the history and the prompt is empty again; cursor Up brings it
  back. As in KingCON.
- **Tab completion quotes a name that needs it.** `type Work:AC<Tab>`
  now gives `type "Work:AC-file memo.pdf" ` instead of a name the
  shell splits at the blank. The quote goes around the whole path. A
  completed drawer leaves the quote open, and Tab completes inside an
  open quote. Names with `=`, `"` or `*` are handled too. The menu,
  NOTABMENU/TABFIRST, Esc and Alt+Tab work as before.
- **Tab completion on DEFER and PATH assigns**, which used to beep,
  and on a device whose handler is not started yet. The first Tab
  binds the DEFER assign or starts the device, as running the command
  would. A multi-directory assign (`Assign ADD`) now lists every
  directory, not only the first.
- **A Ctrl drop adds no blank after the drawer**, so a file name can
  be typed straight on. If the drawer needs quotes, the quote stays
  open for the name.
- **A menu on console windows**: Project (Iconify, Close), Edit (Copy,
  Paste, Paste and Run), Prompt (the line editor's keys) and View
  (scrollback). Each item shows its key and does what the key does.
  The menu is there in cooked mode; Ed and other fullscreen programs
  get the window without it and show their own menus as before. Not at
  csh's prompt, which edits in raw mode. `NOMENU` in the open string
  or in L:ccon.cfg turns it off.
- Dropped icons and the file requester's pick with a `"` or `*` in the
  name are now quoted correctly (`*"`, `**`).

---

## [1.3.2] — 2026-11-27 (tag `ccon-1.3.2`)

The 1.3.2b1 fix below, with the beta suffix dropped.

---

## [1.3.2b1] — 2026-11-27 (beta)

- **A drop activates the console window.** After an icon was dragged
  onto a CCON window, the path went in but Workbench's window stayed
  active, so the next keystroke went nowhere until a click. The stock
  3.2.3 Shell activates its window after a drop; CCON now does the
  same (GitHub issues ccon #1 and AmigaTools #11, reported by
  Dafama2k7). Checked on Workbench 3.2.1 in FS-UAE: 1.3.1 leaves
  Workbench active, 1.3.2b1 activates the Shell and a typed key lands
  after the dropped path.

---

## [1.3.1] — 2026-11-03 (tag `ccon-1.3.1`; Aminet util/shell/ltx-ccon.lha)

The fix release after 1.3.0: the betas 1.3.1b1 to b6 below, with the
beta suffix dropped. In short:

- **Programs that patch `Text()` see every line again** - AAText,
  font replacers and translators missed the first prompt of every new
  window since 1.3.0 (b6, GitHub issue #10).
- **Ctrl+C is safe and goes where it should**: never to a program that
  has ended, and to the program a shell names with
  `ACTION_CHANGE_SIGNAL` (b1, b2).
- **Ctrl+Z for csh's pipes** (b3).
- **Faster than the stock `CON:` in all 24 conbench rows** (b4).
- **The ninth source audit (Audit9), every finding closed** (b2).
- **The open string's size beats `L:ccon.cfg`'s RIGHT/BOTTOM** (b5).

---

## [1.3.1b6] — 2026-11-03 (beta)

### Fixed
- **Programs that patch `Text()` see every line again**
  ([AmigaTools issue #10](https://github.com/creep-ltx/AmigaTools/issues/10)).
  Since 1.3.0 the first prompt of every new window was written
  straight into the screen (direct drawing) and never went through
  graphics.library `Text()`, so AAText and other font, antialiasing or
  translation patches missed it - and, once a window's measuring picked
  direct drawing, every line after it. CCON now draws directly only
  while `Text()` is the system's own (the Kickstart ROM, a loaded
  graphics.library, or the RTG system: rtg.library, Picasso96,
  CyberGraphX, a .card driver). With any other patch in place, every
  line goes through `Text()` as in 1.2.7; a patch started or removed
  later is noticed at the next screen update.

### Tested
- FS-UAE, 3.2.1, AGA, with `tests/tlog.e` (logs every string sent
  to `Text()`): 1.3.1b5 logged only the title and the cursor for a new
  Shell window, 1.3.1b6 the prompt too - the reporter's log exactly.

---

## [1.3.1b5] — 2026-10-26 (beta)

### Fixed
- **A size in the open string beats `L:ccon.cfg`'s RIGHT/BOTTOM.**
  With `RIGHT=1040` in the file, `NewShell CCON:0/20/640/256/x` opened
  1040 wide, against the file's own rule that the open string always
  wins. Width and height given there now cancel the file's edges for
  that window.

### Measured on a real A1200 (PiStorm, 68040 under Emu68, RTG 1280x960)
- Same 640x256 window, conbench 0.4: insdel-line 185435 vs stock
  124364 B/s, query-cursor 1403 vs 1136/s, mode-switch 7921 vs 7422/s.
  (A PiStorm, not a stock Amiga.)

---

## [1.3.1b4] — 2026-10-25 (beta)

### Faster
- **CCON now beats the stock CON: in all 24 conbench rows.** conbench 0.4
  found three where stock was ahead (FS-UAE, 3.2.1, 68020, 640x256x2):
  - **mode-switch** 275 → 1038 a second (stock 1002). A switch to raw
    mode no longer draws the cursor and the edit line at once; both are
    drawn when the console comes to rest, or by the next read, so a
    program that flips raw on and off never pays for the drawing.
  - **query-cursor** 125 → 214 a second (stock 156). The C engine answers
    `CSI 6n` itself, a READ with input already waiting is answered
    without going through E, and a WAIT_CHAR with input queued is
    answered at once.
  - **insdel-line** ~6550 → ~9700 B/s (stock ~9340). Inserting or
    deleting a line moves only the cells a row really holds, an empty
    row costs one test, a row already marked for repainting is not
    marked again, and the painter fills a row's empty end with one
    RectFill instead of drawing spaces.
- The window's wait mask is rebuilt only when a window or a port comes
  or goes, not after every packet (~80 µs a read or WAIT_CHAR on a stock
  68020).

---

## [1.3.1b3] — 2026-10-25 (beta)

### Added
- **Ctrl+Z for csh's pipes.** A client can name a signal with
  `ESC ] 7728 ; N BEL` (16-31; an empty N turns it off); Ctrl+Z typed
  in line mode then sends that signal to the reader. csh 0.1b15 uses it
  while a pipe runs: Ctrl+Z gives the prompt back and the pipe goes on
  as a job (the Amiga cannot stop a program safely). DISK_INFO marks
  the support (`id_NumSoftErrors` = 7728), so csh never sends it to a
  console that would show it.

---

## [1.3.1b2] — 2026-10-24 (beta)

### Fixed
- **Ctrl+C never signals a program that has ended.** After `Run List`
  finished, Ctrl+C at the prompt could signal the freed task and corrupt
  memory. CCON now remembers the last reader and the last writer, as the
  stock console does, forgets each when it closes its handle, checks
  that a task still exists before signalling it, and falls back to the
  task whose read is waiting (Audit9 K1).
- **A shell's `ACTION_CHANGE_SIGNAL` target is kept** until the next
  read; a later write no longer takes it over, and both the target and
  the writer get the break (Audit9 K2). The packet's handle argument is
  used when given (K11), and the answer is always a message port, never
  a bare task (K12).
- **Ctrl+C stops a pending paste**, as on stock.
- **Iconify never leaves a program pointing at a closed window.**
  Over a fullscreen program (Ed with its menus, More on its own page)
  Right-Amiga+I and the iconify gadget now beep instead: they keep the
  window's address for menus and title. A raw-mode line editor such as
  csh's iconifies as before. Programs that put DOS requesters on the window get them on
  the restored window (K4).
- **Keys pressed just as a window iconifies** no longer draw into the
  closed window (K3).
- **A paste larger than the input queue** no longer glues the next
  command onto half a line: a line goes in whole or not at all, with a
  beep, in the line editor and in raw mode (K5).
- **Curly quotes in UTF-8 text** (`”`, bytes E2 80 9D) no longer hide
  the rest of the output in the window title: the 8-bit $9D title
  introducer is gone (stock has none); `ESC ]` still works (K6). Only
  title commands 0, 1 and 2 retitle the window now (K15).
- **Shrinking a window with a long typed line** no longer writes the
  line into old scrollback (K7); the Tab menu stays inside the window
  and long names are cut at the column (K8).
- **No hangs when a window cannot open or come back:** an AUTO window
  that failed to open fails its reads (K9); a window that cannot be
  restored becomes an icon to try again, and if even that fails its
  waiting programs are answered (K10).
- Smaller: a second `CSI ?47h` keeps the real scrollback (K13); a
  title in the open string starting with "Screen" or "Font" stays a
  title (K16); an iconified WAIT window survives its last close (K18);
  scrollback search never scrolls past the history (K19); packets
  after the handler agreed to shut down are answered (K21); the font
  helper cannot run code that was unloaded (K22); screens with an
  empty bitplane or obscured parts never get direct drawing (K25,
  K26); control bytes in L:ccon-history are dropped on load and
  32-bit screens no longer confuse the pen checks (K27).
- **The Shell pointing Ctrl+C back at itself works:** a process's own
  message port has node type 0 on 3.2, and 1.3.1b1 ignored such a
  `CHANGE_SIGNAL`; everything that is not a task is now taken as a port.
- **Colour codes with more than four numbers** work (up to 16, as
  `ESC[0;1;4;7;31m`); 256-colour and RGB codes (`38;5;n`, `38;2;r;g;b`)
  are skipped instead of setting red or resetting the colours (K27).
- **Escape sequences:** ESC, CAN or SUB inside a CSI abort it, and an
  ESC inside a title sequence no longer eats the byte after it; a Tab at
  the last column stays put; the cursor report never says one column
  past the edge (K27).
- **Pasting with Shift+Right-Amiga+V or PASTEEXEC:** Tabs become spaces,
  CR from CRLF files is dropped, and other control bytes no longer act on
  the line editor (K27).
- Smaller: the transcript under More or Ed is re-coloured after a
  Workbench mode change too (K14); only the program that opened the
  fullscreen page restores the transcript when it closes (K17); Tab
  completion uses the Shell's directory only while the Shell waits for
  input (K20); the handler refuses to shut down while screennotify
  still lists it (K23); a restore with an unchanged grid no longer
  redraws a fullscreen program's page (K24); WAIT_CHAR answers with the
  number of waiting lines (K27); an old icon message can no longer
  restore another window (K27).

---

## [1.3.1b1] — 2026-10-14 (beta)

### Fixed
- **Ctrl+C reaches the program it should after `ACTION_CHANGE_SIGNAL`.**
  The packet names a message port (on 3.2 the process's `pr_MsgPort`),
  and CCON stored it as a task and signalled it: the break went nowhere
  (into the port's message list) and could disturb that process. A shell
  that hands Ctrl+C to a helper - csh while a pipe runs - could not be
  stopped. CCON now takes the port's task (a task given directly still
  works) and answers with the port given before. Found from CTerm,
  which had the same bug.

---

## [1.3.0] — 2026-10-07 (tag `ccon-1.3.0`; Aminet util/shell/ltx-ccon.lha)

Its betas ran as 1.2.8b1 to 1.2.8b17 before the release was renamed
1.3.0 (6.10.26); the beta numbers carry on (1.3.0b18, ...).


### Added
- **`JUMP=n`, jump scroll.** At the bottom margin a newline scrolls
  `n` rows in one blit and the next `n-1` newlines scroll nothing.
  (1.2.8b1; automatic by default since b8, below)
- **Ctrl+P repeats the argument before the cursor** — `rename
  longname ` and one key gives the second name to edit. Arguments
  are found the way the shell splits them, so a quoted name is
  repeated whole, spaces and all; if its quote is still open the
  original is closed and the copy left open to type on. A repeat
  that does not fit beeps and leaves the line alone. (1.2.8b2)
- **Alt+Tab completes a command**: the word is matched against
  resident commands, `C:` and every directory on the shell's Path
  instead of the current directory, so `ca<Alt+Tab>` reaches `C:`
  from anywhere. Same menu, same keys. Plain Tab is unchanged.
  (1.2.8b2; b3: resident commands and shell built-ins actually
  show - b2's list walk found none)
- **Alt+Left/Right jump by word.** (1.2.8b2)
- **`NOINFO`** keeps `.info` files out of Tab completion until you
  type into the suffix yourself (`foo.<Tab>`); `SHOWINFO` undoes it.
  The default is unchanged: icons complete, greyed. (1.2.8b2)
- **Jump scroll is automatic.** Long output scrolls a quarter of the
  window per blitter pass once half a window has gone by without a
  pause; when it stops, the text slides back so the last line sits on
  the bottom row again. Short answers never jump. `JUMP0` turns it
  off, `JUMPn` fixes the step (no slide back), `JUMP=AUTO` restores
  the default. (1.2.8b8)
- **Direct drawing.** Text rows can be written straight into the
  screen's bitmap - bitplanes on a native screen, display memory on a
  Picasso96 screen - instead of through `Text()` and `ScrollRaster()`,
  wherever the result is pixel-for-pixel the same (an uncovered window,
  a fixed font up to 8 pixels wide). Each window times both ways on
  your machine while it is new and keeps the faster. `NODIRECT` turns
  it off. (1.2.8b8)

- **Bold** (`ESC[1m`, ended by `ESC[22m` or `ESC[0m`) draws bold
  letters, the way console.device does. The brighter-colour behaviour
  on screens that have it is unchanged. Bold survives scrollback,
  selection and repaint like the other styles. (1.2.8b9)
- **screennotify.library**: when the Workbench screen closes - a
  screen mode change, for example - CCON's windows on it close with
  it and come back when it reopens, where they were, with their
  scrollback and edit line. A program that writes meanwhile waits and
  its output appears when the window returns. Without the library
  nothing changes. (1.2.8b9)

- **Word delete**: Alt+Backspace / Alt+Del delete the word before /
  after the cursor, Ctrl+Backspace / Ctrl+Del the path component -
  the same two splits as the Alt/Ctrl+Arrow jumps. (1.2.8b7)
- **Drop modifiers**: hold Ctrl while dropping an icon on the window
  to insert only its drawer's path, Alt to insert only its name (a
  drawer keeps its trailing `/`). Applies to the whole drop; a plain
  drop is unchanged. (1.2.8b7)
- **`SCROLLBAR`**: a scrollbar in the window's right border - a
  knob sized to the history, a track that pages, and an arrow pair
  that repeats and accelerates while held. It follows the view
  whichever way it moves (keys, wheel, search) and costs nothing
  while output streams: the knob is synced once per handler pass,
  and only when it would visibly change. Off by default;
  `NOSCROLLBAR` undoes it. Not in `NOBORDER` or borrowed windows.
  (1.2.8b5)
- **`TABREQ`**: Tab on an empty word opens an ASL file requester
  in the shell's current directory instead of listing it; the pick
  is inserted at the cursor, quoted when it needs to be. The
  requester runs beside the handler, not inside it: the window -
  and every other CCON: window - stays live while it is up. Off by
  default; `NOTABREQ` undoes it. (1.2.8b6)
- **`NOTABMENU` and `TABFIRST`**, two independent completion
  switches. `NOTABMENU` never opens the menu: Tab and Shift+Tab
  cycle the matches in the line itself, Esc takes the match back.
  `TABFIRST` makes the first Tab insert the first match instead of
  stopping at the common prefix - with the menu on, it opens with
  that entry picked. Both together are KingCON's Tab. Defaults
  unchanged (`TABMENU`, `NOTABFIRST`). (1.2.8b4)

### Fixed
- **Underline** (`ESC[4m`) did not show with some fonts: on the 3.2
  Workbench's 8x8 screen font the system offers no underline style at
  all, and with a font whose baseline is its last line
  (MicroKnight7/7) the system's underline lands on the next row and
  is painted over. CCON now draws the underline itself in every font.
  (1.2.8b9)
- **Colour codes split across two writes** could be printed as text,
  and the console then misread the output after them (a stray scroll
  or erase, a cursor report that never came). Seen when a program
  writes its escape sequences in pieces. (1.2.8b13, Audit8 J1)
- **The empty-Tab requester (TABREQ)** never inserted the file you
  picked, and the handler could not be unloaded afterwards. (b13, J2)
- **WaitForChar timeouts** lost everything under a second: a half
  second wait came back after a few milliseconds. Present since the
  first CCON. (b13, J4)
- **Ctrl+H** is backspace again; Ctrl+Backspace keeps deleting a path
  part. (b13, J15)
- **Windows on a custom public screen** no longer close when the
  Workbench closes. (b13, J16)
- **Tab while scrolled back** returns to the live view first instead
  of drawing over the old text; **the scrollbar** no longer snaps back
  when output is still arriving. (b13, J12, J18)
- **Parked output** of a hidden window (iconified, or while the
  Workbench is closed) could be thrown away by a key pressed at that
  moment. (b13, J11)
- **A window that comes back at a different size** - after a
  Workbench screen-mode change, or restored from its icon onto a
  changed screen - keeps its history, rewrapped to the new width, and
  its prompt inside the window. It used to come back empty, and slower
  for the rest of its life. Windows that no longer fit are fitted to
  the screen instead of failing to reopen, and only the window that
  was active is activated again. (1.2.8b14, Audit8 J9, J23)
- **Two windows in different fonts** no longer share one set of
  letter shapes in the fast painter: each window's own font is used.
  (1.2.8b15, Audit8 J3)
- **Shrinking a window while output streams** no longer paints text
  over its border and size gadget, and a window moved at the moment
  output is drawn no longer gets the text at its old place: the fast
  painter steps aside to the system's clipped drawing then. (b15, J6,
  J17)
- **Alt+Tab** finds commands in every directory of a multi-directory
  C: (`Assign C: Work:C ADD`), and stops reading directories once its
  list is full - a big or network Path no longer holds up every
  window. (1.2.8b16, Audit8 J21)
- **Ctrl+P** beeps instead of producing a broken line when an open
  quote ends in a lone `*` (which would escape the closing quote).
  (b16, J20)
- **Jump scroll** slides back after output that ends with a harmless
  sequence (cursor on/off, a status request), waits while the Tab menu
  is open, and leaves a Ctrl+L clear alone. (b16, J22)
- **PACE=FAST** no longer slows the updates of other windows. (b16,
  J25)
- Robustness (b16): completion no longer follows a background program
  that has already ended (J13); WaitForChar with a reader waiting draws
  its cursor at once (J26).
- **Hidden entries in the Tab menu** (h-bit and .info) now take the
  screen's own shine colour - white on a stock Workbench - instead of
  a grey picked from the palette, which on some palettes and depths
  came out barely different from the background. A screen whose
  shine colour is too close to the background or the text still gets
  a scanned shade; `HIDDEN=n` pins any pen. (1.3.0b18)
- **Coloured output after a screen depth or palette change** keeps
  its colours: the `ls`-style colours a window printed are translated
  again for the new screen when the window comes back. (b18, Audit8
  J23)
- Housekeeping (b17, Audit8 batch 5): the documentation and the
  example config describe 1.2.8 (automatic jump scroll, the memory
  limit on history, DIRECT/NODIRECT, the Workbench closing, bold,
  200 history entries, what needs a 68020 or an optional library);
  the build refuses an engine that disagrees with the handler; the
  test harnesses are checked against the handler's code; the unused
  `drain` routine is gone from the C engine.
- Robustness (b14): the fast painter forgets the old screen when a
  window closes or changes size, so it can never draw into memory the
  old screen gave back (J8); shutdown no longer frees a port the screen
  notifier may still use (J24).
- Robustness (b13): a Tab menu left open when the window goes away
  (J7); a jump step larger than a resized window (J5); the raw-mode
  block cursor that sometimes was not erased (J10); a write length
  that could overflow (J14); a library base used before it was set
  (J19).

### Changed
- **Faster again** (1.2.8b11-b12), conbench SYNC SCALE 1 on a stock
  A1200 under FS-UAE: 28.8 s to 26.1 s; real A1200 with a PiStorm
  (SCALE 10): 8.4 s to 8.3 s. Rows remember how far they were written
  (scrolls, erases and insert/delete touch only the used cells), the
  text path and the painter read and write the screen model in fewer
  passes, and the handler's main loop does less work per write.
- **PACE=FAST** (new option): screen updates during a flood of output
  come less often and carry more - 26.1 s to 25.1 s on a stock A1200.
  PACE=NORMAL, the default, keeps the earlier behaviour. (1.2.8b12)
- **Faster output on every Amiga** (1.2.8b8), conbench with SYNC:
  stock A1200 under FS-UAE, an accelerated A1200 under FS-UAE (030,
  JIT) and a real A1200 with a PiStorm and a 32-bit Workbench. On
  the 030: 39.6 s to 10.4 s for the whole run. On the PiStorm: 41.1 s
  to 18.4 s with jump scroll off.
- **Scrollback that does not fit is made smaller instead of switched
  off.** A window whose `LINES` would take more than half of the free
  memory gets fewer lines. Before, a stock 2 MB A1200 with
  `LINES=2000` ran without scrollback AND without the fast output
  engine, several times slower. (1.2.8b8)
- Blank output (empty lines on an empty window) no longer repaints
  the empty window, about three times faster on a stock A1200. (1.2.8b8)

- **Ctrl+Left/Right now jump by path component** — spaces, `/` and
  `:` all separate — so a long path is walked a directory at a time.
  The old space-only jump moved to Alt+Left/Right. Ctrl+W still
  deletes a whole space-separated word. (1.2.8b2)

---

## [1.2.7] — 2026-08-11 (tag `ccon-1.2.7`)

The configuration release. CCON: gains a defaults file, so the
options you always want no longer have to be retyped on every open
string — and, along the way, the completion menu learned to reach
device names and to be walked with the arrow keys. Thirteen beta
builds (1.2.7b4–b16), every one boot-verified before the next, with
a seventh source audit over the campaign before release.

### Added
- **A defaults file, `L:ccon.cfg`.** Optional — a missing file is
  not an error and changes nothing. Every option that works on an
  open string works in it, under one rule: **built-in default <
  `L:ccon.cfg` < the open string**, so the file sets what you
  usually want and any single window can still say otherwise. It
  ships with every key in it and every key commented out, so
  copying it in changes nothing until you uncomment a line.
  Comments with `;` or `#`, `KEY=value` a line, unknown keys
  ignored so an older handler can read a newer file. Read once per
  window as it opens, so edits take effect on the next window with
  no reboot. (1.2.7b8)
- **Named sections.** `[DEFAULT]` is what every window gets;
  `[name]` sections state only their differences and are selected
  per window with `CONFIG=name`, or skipped entirely with
  `DEFAULTS` for a script that cannot know what is in somebody
  else's config. Anything written before the first `[name]` belongs
  to `[DEFAULT]`, so a flat file with no sections is perfectly
  valid. (1.2.7b8, selectable in b14)
- **The window's edges as options** — `LEFT` `TOP` `RIGHT` `BOTTOM`,
  where the number *is* the edge rather than a size, and `-1` fills
  to the screen. (1.2.7b9)
- **Colour roles you can pin** — `TEXT` (a clearer name for `PEN`),
  and `DIRS`, `HIDDEN` and `GHOST` for the completion menu and the
  grey ghost. Left unset they are still derived from your screen's
  own palette, which is nearly always the better answer. (1.2.7b9)
- **`TITLE=` and `ICON=`**, config-file only, because their values
  contain spaces and slashes an open string cannot carry. `ICON=`
  gives an iconified window your own AppIcon instead of the one
  built into the handler; it is read on the first iconify only, and
  a path that cannot be loaded falls back to the built-in icon in
  silence. (1.2.7b14, b15)
- **Tab completes device names.** `du<Tab>` reaches `DUMP:`.
  Devices, volumes and assigns all appear, complete with their
  colon and no trailing space, and are merged with what the current
  directory offers rather than replacing it. (1.2.7b10)
- **The completion menu walks.** Left and Right by one entry, Up
  and Down by a row, wrapping within the column. Esc now **aborts**:
  the word goes back to what it was when the menu opened, so
  walking a long menu costs nothing. Ctrl and Shift arrows keep
  their usual scrollback meanings. (1.2.7b12, b13)
- **Every switch can be spoken both ways** — `BORDER`, `DRAG`,
  `DEPTH`, `SIZE`, `NOBACKDROP`, `ACTIVE`, `NOWAIT`, `NOAUTO`,
  `NOPASTEEXEC`, `NOWBPENS`, `NOSCREEN`, `NOFONT`. Without them a
  setting made for every window in the config file could not be
  taken back by one window's open string, and the precedence rule
  would have been a claim rather than a fact. (1.2.7b8)

### Fixed
- **Menu colours that survive your palette** (1.2.7b4–b7) — fixed
  pens looked wrong on a CyberGraphX screen, wrong again on a dark
  terminal palette, and wrong a third time on the boot shell.
  Directory and hidden-entry colours are now taken from the screen:
  the fill-pen role from its DrawInfo, and a palette scan for a pen
  that stays readable against the background while still reading as
  dimmer than the text. A colormap quirk fell out of it — a 2-plane
  screen still carries 32 colour entries, the ones past the visible
  depth holding sprite colours, pointer red among them — so the
  scan is clamped to the pens the screen can actually display.
- **Resizing with the completion menu open no longer wrecks the
  window frame** (1.2.7b11). Closing the menu repaints the rows it
  covered, and that repaint ran at the OLD grid into an
  already-resized window, throwing menu pixels across the new
  border and sizing gadget where the final redraw never reaches.
- **`PEN=` and `SCREEN=` were being dropped in silence** (1.2.7b8).
  Both lacked the `=` handling `LINES` and `FONT` always had. It
  had never shown, because a shell eats an unquoted `=` from a
  command line anyway — the config file is the first place the
  spelling is reachable at all.
- **The seventh audit** (1.2.7b16): a window whose *title* was
  `DEFAULTS`, or began `CONFIG`, lost its title and set nothing —
  the two grounding keywords were being consumed in the field that
  holds the title. Titles were legal there before and are again.
  Plus one defensive fix keeping the menu's arrow walk from
  out-ranking a live Ctrl+R content search.

### Notes
- Beta ladder 1.2.7b4–b16, boot-verified per build; the audit trail
  (Audit7) lives in `audit.md`.
- `tests/cfgtest.e` is new: 153 checks over nineteen procs copied
  verbatim from the handler and diffed against it, covering the
  config parser, the geometry arithmetic, the menu walk and the
  completion flags.

---

## [1.2.6] — 2026-07-28 (tag `ccon-1.2.6`)

The wishlist release. All three features a reader of amiga-news.de
asked for after 1.2.5, plus the deepest hardening pass the handler
has had: a fifth source audit before the features shipped and — a
first for this project — a sixth audit of the fixes themselves
before the release. Nine beta builds (1.2.6b1–b9), every one
boot-verified before the next.

### Added
- **A real iconify gadget.** The title bar now carries the native
  V47.4+ iconify gadget, next to the depth gadget, on every owned
  CCON window — click it and the window parks to the CCON AppIcon
  on the Workbench, exactly like RightAmiga+I always did;
  double-click the icon and the session returns, transcript,
  history and pending output intact. Works over a fullscreen
  program (Ed) too. On earlier OS versions the gadget simply does
  not appear and RightAmiga+I still works. (1.2.6b1)
- **The cursor dresses like the ROM's.** The block cursor and the
  line-editor blip are now drawn in complement mode — the exact
  mechanism console.device and KingCON use — instead of
  inverse-video white, so the cursor takes its colour from
  whatever sits under it on any screen depth. An inactive CCON
  window now shows the stock **checkerboard ghost cursor**, kept
  live even while iconified or borrowed, so a parked Ed session
  ghosts its cursor like any shell. (1.2.6b2)
- **Drag and drop.** Drop any Workbench icon on a CCON window and
  its full path lands at the cursor as if typed — `Volume:dir/file`
  for a file, a trailing `/` for a drawer, `Volume:` for a disk,
  quoted whenever the shell would mangle it bare, one trailing
  blank each so several icons line up as arguments. Cooked mode
  inserts into the edit line under paste rules; a raw fullscreen
  client (Ed) receives it as typed input. A drop that cannot fit
  is refused whole with a beep — never a silently truncated
  argument list. (1.2.6b3, hardened in b8)

### Fixed
- **The fifth audit, all findings closed** (builds b4–b8, one day,
  each batch boot-verified): the new iconify gadget deferred its
  window-close past the event drain it used to run inside — the
  one latent crash the features had shipped, and the release
  blocker until it fell; a malformed `Info()` packet with a NIL
  buffer can no longer zero low memory; a drop during a Ctrl+R
  scrollback search no longer vanishes (the accept-time reset
  bundle is one shared proc now, so the next input path cannot
  forget it); a failed parent-directory hop during drop
  resolution now inserts *nothing* instead of a wrong shorter
  path; resizing away a standing selection no longer paints
  outside the new window; and a swept set of smaller guards —
  the close-gadget report beeps when a wedged client's queue
  refuses it, fullscreen exit tidying survives form feeds and
  tabs, borrowed-window area patterns are restored rather than
  reset.
- **The sixth audit — the fixes audited before release** (b9):
  two independent review passes over the fix campaign itself
  verified every fix landed as prescribed, and surfaced one
  pre-existing accounting gap in the fullscreen-snapshot
  machinery (scrolls by a cooked alternate-screen client — a
  client shape no shipped program has — went uncounted and could
  mis-join the oldest scrollback row on restore). Closed, plus
  the campaign's own comment rot repaired the day it was written.

### Notes
- Beta ladder 1.2.6b1–b9, boot-verified in FS-UAE per build; the
  audit trail (audit5 consolidated + audit6 after-pass) lives in
  `audit.md`.
- A benchmark side-mystery closed honestly: a suspected rendering
  slowdown bisected to *the Workbench screen being set to 256
  colours* during ghost-text testing — eight bitplanes against
  the baseline's four, no code involved. Control-probe the old
  baseline before bisecting builds.

## [1.2.5] — 2026-07-24 (tag `ccon-1.2.5`)

The Ed release, and the deep-screen release. A fourth source audit
opened it; an evening of testing against Ed on the real machine
closed it. Every fix was root-caused by reading the actual bytes —
Ed's own binary gave up its console protocol requests and its exact
exit sequence, and a throwaway telemetry build logged the handler's
packet stream to settle what no amount of staring could.

### Added
- **Ghost text and menu colours on deep screens.** fish-style
  autosuggestions and the completion menu's grey and blue now appear
  on 32+ colour and RTG screens — previously they silently vanished
  above 16 colours, because every best-match pen on a deep screen
  comes back above the scrollback model's 16-pen cap. The ghost and
  the menu are pixels-only and never enter the model, so they now
  use their own uncapped pens. (`ls` colours on such screens still
  fall back to the default pen — that one *is* a model constraint,
  and lifting it is 1.3-scale work.)
- **Shift+Backspace and Shift+Del** delete to line start and line
  end — the Amiga-native spellings of Ctrl+U and Ctrl+K, both of
  which still work.

### Fixed
- **Clicking Ed's close gadget no longer wrecks the session.** The
  gadget used to send end-of-file to whatever was reading — correct
  for a shell, wrong for Ed, which abandoned the session: screen
  wiped, menus dead, keyboard dead. The close gadget now speaks the
  full V47 console protocol three ways: a raw-mode program that
  requested close-gadget reports (Ed does — it asks for menus,
  close and resize alike) receives the report and decides for
  itself, so Ed now runs its own quit flow; a shell still gets
  end-of-file (the click still ends it, as on stock); and a raw
  program that never asked gets what stock gives it — nothing.
- **No more empty line after quitting Ed.** Ed ends every session
  with a tidy newline, meant for consoles that cannot restore the
  screen behind it. CCON restores the transcript exactly, so that
  newline only pushed the new prompt one row down. It is dropped
  now — exactly one newline, only immediately after a successful
  restore, never from any later output. (Stock V47 still shows the
  blank line; this is CCON being deliberately nicer.)
- **Resizing the window while Ed runs is safe now.** It used to
  re-wrap Ed's on-screen page as if it were shell output and file
  pieces of it into the scrollback — surfacing later as "the file I
  was editing is in my history". Now the real transcript is put
  back before the resize re-wraps anything, and the fullscreen
  session is re-snapshotted at the new size. Two bonuses: quitting
  Ed after a mid-session resize now restores your transcript
  (re-wrapped to the new width) where it used to be lost entirely,
  and the window border no longer vanishes during the dance.
- **Hardening from the fourth audit**: a malformed write with a
  negative length could take down the machine (a 1.2.2 regression,
  never seen in the wild — the guard now matches the rest of the
  file); the blank-screen scroll optimization could skip a real
  scroll at three line-editor seams, visible only when typing on a
  provably blank page; and the render engine's dirty-row marks ran
  their first packets after mount against uninitialized memory
  (cosmetic at worst).

### Notes
- Built as beta ladder 1.2.5b1–b8, every step boot-verified in
  FS-UAE before the next, the audit fixes and the final build
  confirmed on a real A1200 (PiStorm).

## [1.2.4] — 2026-07-23 (tag `ccon-1.2.4`)

The tuning release. 1.2.2/1.2.3 made CCON fast in emulation; 1.2.4
made it fast on the machine people actually run. On a real A1200 with
a PiStorm accelerator — a fast CPU driving the genuine AGA chipset —
1.2.3 had quietly *lost* to stock `CON:` overall, by a hair, on one
test: scrolling a blank screen, where CCON asked the blitter to move
nothing and stock did not bother. Five more render changes (builds
1.2.4b1–b6), each proven by a Linux-side harness before it booted,
turn that around completely: on the same real hardware CCON now runs
the whole benchmark suite in **2.54 seconds against stock's 12.98** —
five times faster, and faster on essentially every individual test.

### Changed
- **Blank scrolls cost nothing.** CCON now knows when the visible
  screen is empty and skips the scroll blit entirely — scrolling
  blank rows moves no pixels, so there is nothing to do. This is the
  single change that flipped the real-hardware result; a bare-newline
  flood went from the slowest thing CCON did to one of the fastest.
- **The full-screen editing sequences render with everything else.**
  Insert/delete line and character, erase-to-end, scroll-region — the
  operations Ed and More lean on — no longer each force an immediate
  redraw. They join the same one-blit-per-write batch as ordinary
  output, so an editor scrolling a document is dramatically lighter,
  and edits that cancel out within a frame cost nothing to draw.
- **Faster everywhere the CPU was the limit.** Blank rows are filled,
  not typed as spaces; colour and style runs are stamped in bulk; the
  output parser checks the common case first; internal bookkeeping
  that scaled with window height no longer does. Together these lift
  the plain-output, colour, and clear-screen paths on slower machines.
- **Snappier interaction.** A program waiting for a keystroke now sees
  its output drawn at once rather than on the batch timer, so Ed feels
  immediate; bulk producers (`dir`, `type`) keep batching for speed.

### Numbers
Real A1200 + PiStorm, 82×53 window, render barriers on (`SYNC`):
CCON **2.54 s** total against stock `CON:` **12.98 s** and, for the
same suite in emulation, unchanged correctness. CCON wins outright on
13 of the 15 tests, ties one, and the only nominal loss is stock's
own deferral reading zero on a test that is already near-zero for
both. In everyday use the result is simpler to state: command output
is there before you see it draw, and Ed scrolls like butter.

### Notes
- The one place stock's hand-tuned assembler can still edge ahead is
  very heavy colour-escape parsing on a genuinely stock (unaccel-
  erated) 14MHz machine — a CPU-bound corner, not felt in normal use.
- All rendering changes are pure Amiga E; no assembler was added and
  the handler stayed a single source file.

## [1.2.3] — 2026-07-23 (tag `ccon-1.2.3`)

The masking release, shipped the same day as 1.2.2. After the speed
release, one measured gap to stock CON: remained: the raw scroll
blit, ~34ms per full-window ScrollRaster against stock's ~17 per
rendered line under barriers. The answer was read out of the 3.2
ROM itself — console.device pokes a used-planes byte into the
rastport's write mask before scrolling, so the blitter skips
bitplanes the text never touched. CCON now does the same, and the
last row flipped.

### Changed
- **Plane-masked rendering** (b1/b2). CCON tracks which pens the
  transcript has actually drawn with and masks its rendering down to
  the bitplanes those pens can occupy — plain shell text on a
  16-colour screen moves one plane in four instead of all of them.
  The mask follows stock's own tier scheme (pen 1 / pens 0-3 /
  everything), widens the moment a new pen appears, and narrows
  again at the natural boundaries: a form feed, a resize, leaving a
  fullscreen program, an iconify restore. Colour-heavy windows
  simply run at full depth — exactly the 1.2.2 behaviour. Editor
  overlays (the ghost, the completion menu, the search banner)
  always render at full depth and never affect the mask. RTG-style
  non-planar screens are never masked.

### Numbers
Same machine, same 77x29 window, render barriers on (`SYNC`):
sync-line — the one row stock still won after 1.2.2 — went from
6.70s to **1.78s** against stock CON:'s 3.40; the full-suite total
from 18.46s to **6.28s** against stock's 74.16 and ViNCEd's 111.68.
On a second configuration at authentic stock-A1200 timing (14MHz
68EC020, no fast RAM, FS-UAE at its most accurate — emulation, not
proven real iron), the totals read CCON 124.5s, stock CON: 177.7s,
ViNCEd 282.5s: fastest overall, 2.6-5.6x ahead on ordinary output.

### Notes
- Honesty, as measured: at authentic CPU speed the ROM's hand-tuned
  assembler still wins several escape-heavy corners (bare-newline
  floods, insert/delete ops, full-screen frame repaints) — per-row
  results are 5 wins of 15 there, with the totals ours because the
  wins carry the heavy traffic. Those rows are the named target of a
  future release.
- conbench (this collection) is the measuring stick; real-hardware
  results are welcome and would outrank every number above.

## [1.2.2] — 2026-07-23 (tag `ccon-1.2.2`)

The speed release. It opened with a benchmark reading CCON at 11.6x
slower than stock CON: and closed, the same day, with CCON 4x FASTER
than stock under render barriers — and the only console tested whose
barrier numbers match its unbarriered ones. Three engine changes,
each proven by a Linux-side harness before it touched the machine,
each boot-verified after (builds 1.2.2b1–b4). The benchmark written
to measure it, conbench, grew into its own tool in this collection.

### Changed
- **Rendering is model-first now** (b1). A write's bytes land in the
  scrollback model, and the screen catches up with at most ONE
  scroll blit per write — or none at all when a whole screenful (or
  a form feed) went past, in which case the grid is rebuilt from the
  model and the form feed's full-window clear is simply gone. 1.2.1
  paid one full-window blit per scrolled ROW, at ~34ms each on the
  measured target; a 4K burst paid fifty-one of them, now it pays
  zero.
- **The prompt no longer taxes every write** (b2). Erasing the
  editor's cursor blip used to repaint the whole prompt row under
  each arriving write; when the input line is empty it now repaints
  exactly the one cell the blip occupies. The per-write overhead
  dropped from 1.85ms to 0.55ms — More's keystroke echo territory.
- **Writes are answered ahead of the pixels** (b3/b4). A write's
  bytes are copied and the writer released at once; rendering
  follows within a frame (20ms), and bursts pool so many lines share
  one blit. This is the bargain stock CON: and ViNCEd have always
  made, made here with the ordering kept honest: reads (More's
  cursor-position handshake included), mode switches, keystrokes,
  selection, paste, resize, iconify and close all settle pending
  output first. Writes over 4K, and consoles mounted with no
  scrollback model, keep the fully synchronous path. Output still
  freezes while you drag a selection.

### Numbers
On the same A1200/030, same 640x246 window, same day: the original
nine-test conbench suite took 1.2.1 288.68 seconds and takes 1.2.2
2.42. With full render barriers — the measure no write-behind buffer
can hide from — the extended suite reads CCON 18.46s, stock CON:
74.16s, ViNCEd 111.68s.

### Notes
- Unbarriered benchmark numbers are now optimistic for CCON exactly
  as they always were for stock and ViNCEd; conbench's SYNC mode is
  the honest comparison.
- The measured remaining gap to stock is a single number: one
  full-window ScrollRaster costs ~34ms against stock's ~17ms
  per-line render under barriers. Invisible in use (bursts batch),
  and a candidate for a future look at the scroll primitive itself.

## [1.2.1] — 2026-07-23 (tag `ccon-1.2.1`)

A point release with no new features: the findings of a third read of
the source (`audit3.md`, worked per `audit3-roadmap.md`), applied. Two
of them could corrupt memory.

### Fixed
- **An iconified window came back at the wrong size, and could corrupt
  its own scrollback doing it.** Restoring rebuilt the window from the
  size in the original open string rather than the size it actually had,
  so a window you had resized returned to its first shape — and the
  transcript, which is stored at the old width, was then read at the new
  one. Restore now returns the window exactly as you left it, position
  and all.
- **A tall window with a small `LINESn` could write past its own
  scrollback buffer.** The ring is now always kept larger than the
  window is tall; a `LINESn` too small for the window is quietly raised
  to fit. Growing a window beyond its ring leaves the extra rows blank
  rather than showing recycled text.
- **Clicking an AppIcon whose console had just closed** could touch
  freed memory. The console is validated first, as it already was
  everywhere else.
- **A malformed clipboard could send the paste parser off the end of
  its buffer.** Chunk sizes are now bounded in both directions, not just
  against negatives.
- **Pasting more than about 2000 bytes into a raw fullscreen program**
  (Ed) silently lost the tail. It still stops there, but the window now
  beeps instead of dropping it in silence — see the manual, section 17.
- **A failed window restore left a console with no window and no icon**,
  unreachable. The icon goes back up so you can try again.
- **Output arriving during a scrollback search** left the search half
  on, so the next keypress jumped the view back to the match.
- **`diskfont.library` was opened and never closed** by any handler that
  had loaded a `FONT`, so it could never be flushed from memory.
- A one-row window could hang the line editor in a loop.

### Changed
- **Faster output.** The render loop no longer re-reads the window
  geometry through a global for every character, and sets its pens once
  per run instead of once per screen row — the same treatment three
  drawing routines already had.

### Internal
- New test harness `tests/sbmaxtest.e`, which reproduced the scrollback
  overrun as a computed index and corrected the fix's own reasoning
  about where the boundary lies.

---

## [1.2] — 2026-07-23 (tag `ccon-1.2`)

### Added
- **Iconify.** `RightAmiga+I` sends a window to the Workbench as an
  AppIcon — the window vanishes while its console keeps running (output
  that arrives while iconified pauses until you restore). Double-click
  the icon to bring the window back exactly as it was: scrollback,
  a half-typed command line, cursor, colours and all. Works in a raw
  full-screen client (Ed) too. The icon is built into the handler, so
  there is nothing to install.
- **Full-screen paging like `CON:`.** Form feed (`^L`) now clears the
  screen and homes the cursor, so More — and any full-screen program
  that repaints — replaces the page instead of scrolling it. A Cursor
  Position Report responder (`CSI 6n` → `CSI row;col R`) keeps a client
  that probes the cursor on its first page in step.
- **`CON:`/`RAW:` labels reflect the real mount name.** When CCON is
  mounted as the system `CON:`/`RAW:`, the input-handler node name and
  the default window title read the device's `dol_Name` instead of a
  hardcoded "CCON". (1.2b18)

### Changed
- Raw-mode arrow and function keys use the 8-bit `$9B` CSI introducer
  (what stock `CON:` sends), so **Ed's cursor navigation works**. 1.1
  had switched these to the 7-bit `ESC[` form for More's paging, but Ed
  reads that leading `ESC` as its command line (stray "blue" command
  text) — the same way `ESC[` broke `ls`. Both Ed and More page and
  navigate correctly on `$9B`.
- The window-bounds report uses the 8-bit CSI (`$9B`), fixing a phantom
  `1` command turning up after every `ls`/`dir`. (1.2b1)
- History stores each command once, moving a repeat to the newest
  position (zsh `HIST_IGNORE_ALL_DUPS`). (1.2b14)

### Fixed
- **Resizing a fullscreen program's window (Ed)** now repaints and
  sends the size report, so the client re-measures and redraws instead
  of leaving a stale frame — the resize event was previously never even
  seen for a raw-mode client (B8). (Ed doesn't re-wrap text to a
  narrower window, the same as under `CON:` — that's the editor's own
  behaviour.)

### Fixed — first audit (a full static read of the handler)
- Edit-line erase no longer leaves a stale paint extent at a
  margin-parked anchor (B1). (1.2b3–b6)
- Growing a window pulls scrollback history down instead of exposing
  recycled ring rows (B2). (1.2b7)
- CSI / event reports enqueue whole-or-nothing, so a full input queue
  can't truncate a report and desync a client's parser (B3). (1.2b8)
- A failed AUTO window open stops retrying on every packet (B4). (1.2b7)
- `ACTION_DIE` teardown — the handler unmounts cleanly (development-time
  remount; refuses while a window is open) (B5). (1.2b13)
- `DISK_INFO` fails rather than handing a caller a stranger's window
  (B6). (1.2b12)
- A width change now **re-wraps** the transcript (`CON:` parity) instead
  of destroying every character past the new column count (B7).
  (1.2b9–b10a)
- The per-keystroke history walk drops a division-per-entry and stops at
  the first match (P3). (1.2b16)
- History persists by appending one line per commit instead of
  rewriting the whole ring on every Enter (P5). (1.2b11)
- Hot-path micro-optimizations and hardening: per-run attribute hoist,
  power-of-two queue masking, paint-loop locals, shadowed-port rename,
  named constants (P1/P2/P4/H1/H2/H5). (1.2b2)

### Fixed — second audit
- `openwin` no longer leaks a `textattr` on every window open (B9).
  (1.2b15)
- `selcopy`'s inter-row LF is bounded — no clipboard-buffer overflow at
  extreme window geometry (B10). (1.2b17)
- `dopaste` refuses a malformed (negative-size) IFF chunk, so a bad
  clipboard can't wedge the handler (B11). (1.2b17)
- `condispose` frees the model planes on its own terms (H3); stray
  non-ASCII bytes scrubbed from a comment (H6). (1.2b15)
- A runaway-client machine freeze was traced to the `ls` tool (it
  looped forever on empty-named directory entries), **not** CCON —
  proved console-independent and closed as misattributed (B12).

---

## [1.1] — 2026-07-20 (tag `ccon-1.1`, released on Aminet)

### Added — Theme A (per-window display)
- **FONT option** — a per-window disk font, loaded through a throwaway
  helper process to respect the no-DOS rule; a bare open uses the
  user's Font Prefs "System Default Text" font.
- **Soft styles** — italic (SGR 3/23), underline (4/24) and inverse
  (7/27), the styles stock `CON:` renders and 1.0 dropped.
- **Alternate screen** — the xterm `CSI ?47h`/`?47l` contract that
  More and Ed bracket their sessions with; content viewed there does
  not enter scrollback.
- **LINES=n** — per-window scrollback depth.
- SGR bright/bold pens, OSC window titles, `ESC D`/`M`/`E` and
  `CSI S`/`T` scroll primitives.

### Added — Theme B (input tier)
- **Shared, persistent, filtered command history** across every window
  (`L:ccon-history`), prefix-filtered on Up/Down (fish/zsh style).
- **Bracketed-paste safety** — a multi-line paste drips one line per
  real Enter with a visible grey hint row; nothing from a paste ever
  auto-runs.
- **Scrollback search** — Ctrl+R searches the transcript, contextual on
  the view offset.

### Added — the `CON:`/`RAW:` takeover
- CCON can be mounted as the system `CON:`/`RAW:` — one mountlist with
  four stanzas (`CCON:`/`CRAW:`/`CON:`/`RAW:`). (1.1b46)
- `WIDTH`/`HEIGHT` = `-1` fills the remaining screen.

### Fixed
- More's special-key encoding switched from the bare 8-bit C1 byte to
  the 7-bit `ESC[` form, fixing arrow-key paging under CCON (found by
  disassembling More and running it under stock `CON:` for comparison).
- Ed's plain-arrow scrolling (`CSI S`/`T` and `ESC D`/`M`).
- Window geometry matches stock `CON:`; a kinder default scrollback
  depth.

---

## [1.0] — 2026-07-19 (tag `ccon-1.0`)

First release: a complete one-process / many-windows console handler
(the AROS shape, not KingCON's fork-per-window).

### Added
- **Output scrollback** — the feature that justifies CCON, a fixed-size
  ring model the whole display reads from (redraws, selection, menu
  restore, the prompt-banner restore).
- Full-screen client support: `CSI` cursor moves, `H`/`f` position,
  insert/delete line and char, erase, SGR colours — what More and Ed
  actually speak.
- A readline-tier line editor: Ctrl+U/K/W kills, word motion, and
  insert-at-cursor rather than append-only.
- fish-style autosuggestions (ghosts) from history, accepted with
  Right / Shift+Right / Ctrl+Right.
- zsh-style Tab completion, driven by hand-rolled filesystem packets on
  a private reply port (the no-DOS-rule escape hatch).
- Drag-select copy to the clipboard, with word / line click escalation
  (xterm manners, `DoubleClick` timing) and the mouse wheel.
- The input.device chain hookup — keys are taken upstream like stock
  `console.device`, so a client like Ed can commandeer the window and
  its menus reach it as `IECLASS_MENULIST`.
- Stock `CON:` open/close semantics, borrowed windows (`WINDOW0x`),
  public-screen selection (`SCREENname`), and the `CRAW:` raw variant.
- A full handbook (`ccon.doc`).

---

## 0.x — development milestones

- **M1** — proof of life: an E binary running as a mounted DOS handler
  (the `wbmessage` capture, the no-DOS rule).
- **M2 / M3** — the line editor moves in, then a real shell is hosted.
- **M4** — raw mode, real `WAIT_CHAR` timeouts via `timer.device`, the
  window-bounds report; two ROM secrets (the V47 shell probe, the menu
  route). (0.11)
- **M5 / M5b / M5c** — scrollback (the point of it all), zsh Tab
  completion, and stock open/close semantics.
- **0.12** — SGR colours and input.device chain input — and Ed works.
- **0.17** — copy & paste (M7); the edit line wraps.
- **0.19** — window resize (M8); the ANSI and Workbench colour worlds
  part ways.
- **0.20** — the stock option set; `CRAW:` joins the family.
- **0.21 → 1.0** — the per-console object (M10 step A), then a window
  per open — the console handler complete.
