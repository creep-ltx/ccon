-> edargtest.e - harness for the 1.2.8b2 editor batch (the KingCON
-> everyday-keys mail): Ctrl+P's argument finder and the two word
-> jumps.
->
-> Claims under test:
->   1. edlastarg() finds the last ARGUMENT before the cursor the way
->      the shell would split it - a quoted run is one argument,
->      spaces and all, and *" inside quotes does not close it.
->      KingCON's Ctrl+P walks back to the last space and never looks
->      at quotes: `"my string here` repeats just `here`.
->   2. edrepeat() inserts that argument at the cursor whole-or-
->      nothing, with the separator the line needs: nothing after a
->      space, a space after a closed argument, and `" ` after an
->      argument whose quote is still open - the original gets closed,
->      the copy stays open for typing on.
->   3. edjumpl/edjumpr: Alt jumps by space-separated word, Ctrl by
->      path component (space, '/' and ':' all separate) - KingCON's
->      lbC003C84/lbC003CE6 vs lbC003D1E/lbC003D9E pair.
->
->   4. (1.3.3b1) argq/tcunq/tcwordat/tcbuild: what Tab completion,
->      a dropped icon and the file requester write into the line is
->      quoted the way the shell reads it back - Hexaae's report, a
->      completed name with a blank in it.
->
-> edlastarg, edsep, edjumpl, edjumpr, argq, tcunq, tcwordat and
-> tcbuild are VERBATIM from ccon-handler.e; edrepeat has curcon.ebuf/cpos/edcap() swapped for
-> the globals below and DisplayBeep for a counter.
->
-> Build: ecompile edargtest.e edargtest
-> Run:   vamos edargtest

DEF ebuf[404]:STRING, cpos, cap, beeps, fails

PROC edlastarg(s:PTR TO CHAR, cpos)
  DEF i, st, en, open, inq, c, go
  st := -1
  en := -1
  open := FALSE
  i := 0
  WHILE i < cpos
    WHILE (i < cpos) AND (s[i] = 32)
      i++
    ENDWHILE
    IF i < cpos
      st := i
      inq := FALSE
      go := TRUE
      WHILE go AND (i < cpos)
        c := s[i]
        IF inq
          IF (c = "*") AND ((i + 1) < cpos)
            i++                   -> the escaped character rides along
          ELSEIF c = 34
            inq := FALSE
          ENDIF
          i++
        ELSEIF c = 32
          go := FALSE
        ELSE
          IF c = 34 THEN inq := TRUE
          i++
        ENDIF
      ENDWHILE
      en := i
      open := inq
    ENDIF
  ENDWHILE
ENDPROC st, en, open

PROC edrepeat()
  DEF s:PTR TO CHAR, l, st, en, open, n, sepn, tot, j
  s := ebuf
  l := StrLen(ebuf)
  st, en, open := edlastarg(s, cpos)
  IF st < 0 THEN RETURN FALSE
  n := en - st
  -> Audit8 J20: an open quote whose last character is a lone `*`
  -> (an odd run of them) - the closing quote added below would be
  -> escaped by it and close nothing. Whole or nothing: beep.
  IF open
    j := 0
    WHILE ((cpos - 1 - j) > st) AND (s[cpos - 1 - j] = "*") DO j++
    IF j AND 1
      beeps++
      RETURN FALSE
    ENDIF
  ENDIF
  sepn := 0
  IF open
    sepn := 2
  ELSEIF s[cpos - 1] <> 32
    sepn := 1
  ENDIF
  tot := n + sepn
  IF (l + tot) > cap
    beeps++
    RETURN FALSE
  ENDIF
  FOR j := l - 1 TO cpos STEP -1
    s[j + tot] := s[j]
  ENDFOR
  j := cpos
  IF open
    s[j] := 34
    j++
  ENDIF
  IF sepn > 0
    s[j] := 32
    j++
  ENDIF
  CopyMem(s + st, s + j, n)
  SetStr(ebuf, l + tot)
  s[l + tot] := 0
  cpos := cpos + tot
ENDPROC TRUE

PROC edsep(c, path)
  IF c = 32 THEN RETURN TRUE
  IF path = FALSE THEN RETURN FALSE
ENDPROC (c = "/") OR (c = ":")

PROC edjumpl(s:PTR TO CHAR, p, path)
  WHILE (p > 0) AND edsep(s[p - 1], path)
    p--
  ENDWHILE
  WHILE (p > 0) AND (edsep(s[p - 1], path) = FALSE)
    p--
  ENDWHILE
ENDPROC p

PROC edjumpr(s:PTR TO CHAR, p, l, path)
  WHILE (p < l) AND (edsep(s[p], path) = FALSE)
    p++
  ENDWHILE
  WHILE (p < l) AND edsep(s[p], path)
    p++
  ENDWHILE
ENDPROC p

PROC edkillto(s:PTR TO CHAR, l, from, upto)
  DEF k
  FOR k := upto TO l - 1
    s[k - (upto - from)] := s[k]
  ENDFOR
ENDPROC l - (upto - from)

-> Ctrl/Alt+Backspace (back=TRUE) and Ctrl/Alt+Del, as dovanilla runs them
PROC kill(name:PTR TO CHAR, line:PTR TO CHAR, at, back, path, want:PTR TO CHAR, wantpos)
  DEF j
  StrCopy(ebuf, line)
  cpos := at
  IF back
    IF cpos > 0
      j := edjumpl(ebuf, cpos, path)
      SetStr(ebuf, edkillto(ebuf, StrLen(ebuf), j, cpos))
      cpos := j
    ENDIF
  ELSEIF cpos < StrLen(ebuf)
    j := edjumpr(ebuf, cpos, StrLen(ebuf), path)
    SetStr(ebuf, edkillto(ebuf, StrLen(ebuf), cpos, j))
  ENDIF
  IF StrCmp(ebuf, want) AND (cpos = wantpos)
    WriteF('ok   \s\n', name)
  ELSE
    WriteF('FAIL \s\n     got  [\s] cpos=\d\n     want [\s] cpos=\d\n',
           name, ebuf, cpos, want, wantpos)
    fails++
  ENDIF
ENDPROC

-> ---------- the checks ----------

PROC rep(name:PTR TO CHAR, line:PTR TO CHAR, at, want:PTR TO CHAR, wantpos)
  StrCopy(ebuf, line)
  cpos := IF at < 0 THEN StrLen(ebuf) ELSE at
  edrepeat()
  IF StrCmp(ebuf, want) AND (cpos = wantpos)
    WriteF('ok   \s\n', name)
  ELSE
    WriteF('FAIL \s\n     got  [\s] cpos=\d\n     want [\s] cpos=\d\n',
           name, ebuf, cpos, want, wantpos)
    fails++
  ENDIF
ENDPROC

PROC jmp(name:PTR TO CHAR, got, want)
  IF got = want
    WriteF('ok   \s\n', name)
  ELSE
    WriteF('FAIL \s  got \d want \d\n', name, got, want)
    fails++
  ENDIF
ENDPROC

PROC argq(src:PTR TO CHAR, n, out:PTR TO CHAR, cap, force, close)
  DEF i, p, needq, c
  needq := force
  FOR i := 0 TO n - 1
    c := src[i]
    IF (c = 32) OR (c = "=") OR (c = 34) THEN needq := TRUE
  ENDFOR
  p := 0
  IF needq
    out[p] := 34
    p++
  ENDIF
  FOR i := 0 TO n - 1
    IF (p + 5) > cap THEN RETURN 0
    c := src[i]
    IF needq
      IF (c = 34) OR (c = "*")
        out[p] := "*"
        p++
      ENDIF
    ENDIF
    out[p] := c
    p++
  ENDFOR
  IF (p + 3) > cap THEN RETURN 0
  IF needq
    IF close AND 1
      out[p] := 34
      p++
    ENDIF
  ENDIF
  IF close AND 2
    out[p] := 32
    p++
  ENDIF
  out[p] := 0
ENDPROC p

PROC tcunq(src:PTR TO CHAR, n, out:PTR TO CHAR, cap)
  DEF i, p, inq, c, esc
  i := 0
  p := 0
  inq := FALSE
  WHILE i < n
    c := src[i]
    esc := FALSE
    IF inq
      IF (c = "*") AND ((i + 1) < n) THEN esc := TRUE
    ENDIF
    IF esc
      i++
      c := src[i]
    ENDIF
    IF (c = 34) AND (esc = FALSE)
      inq := (inq = FALSE)
    ELSE
      IF p >= cap THEN RETURN -1
      out[p] := c
      p++
    ENDIF
    i++
  ENDWHILE
  out[p] := 0
ENDPROC p

PROC tcwordat(s:PTR TO CHAR, cpos)
  DEF st, en, open
  st, en, open := edlastarg(s, cpos)
  IF st < 0 THEN RETURN cpos, FALSE
  IF en < cpos THEN RETURN cpos, FALSE
ENDPROC st, open

PROC tcbuild(stem:PTR TO CHAR, sl, name:PTR TO CHAR, nl, sfx, close,
             out:PTR TO CHAR, cap)
  DEF lg[420]:ARRAY OF CHAR, n, i, cut, force
  n := tcunq(stem, sl, lg, 300)
  IF n < 0 THEN RETURN 0
  cut := 0
  FOR i := 0 TO n - 1
    IF (lg[i] = "/") OR (lg[i] = ":") THEN cut := i + 1
  ENDFOR
  IF (cut + nl) > 416 THEN RETURN 0
  FOR i := 0 TO nl - 1
    lg[cut + i] := name[i]
  ENDFOR
  n := cut + nl
  IF sfx
    lg[n] := sfx
    n++
  ENDIF
  force := FALSE
  IF sl > 0
    IF stem[0] = 34 THEN force := TRUE
  ENDIF
ENDPROC argq(lg, n, out, cap, force, close)

-> ---------- 1.3.3b1: quoting for Tab completion and drops ----------

-> argq: src as it IS -> out as TYPED
PROC aq(name:PTR TO CHAR, src:PTR TO CHAR, force, close, cp, want:PTR TO CHAR)
  DEF out[200]:ARRAY OF CHAR, n
  n := argq(src, StrLen(src), out, cp, force, close)
  IF n = 0 THEN out[0] := 0     -> no fit: what is in out does not count
  IF (n = StrLen(want)) AND StrCmp(out, want)
    WriteF('ok   \s\n', name)
  ELSE
    WriteF('FAIL \s\n     got  [\s] n=\d\n     want [\s]\n', name, out, n, want)
    fails++
  ENDIF
ENDPROC

PROC unq(name:PTR TO CHAR, src:PTR TO CHAR, want:PTR TO CHAR)
  DEF out[200]:ARRAY OF CHAR, n
  n := tcunq(src, StrLen(src), out, 190)
  IF (n = StrLen(want)) AND StrCmp(out, want)
    WriteF('ok   \s\n', name)
  ELSE
    WriteF('FAIL \s\n     got  [\s] n=\d\n     want [\s]\n', name, out, n, want)
    fails++
  ENDIF
ENDPROC

-> Tab as dotab runs it for ONE candidate: find the word at the end of
-> `line`, rewrite it around `name` (dir = a drawer: '/' and the quote
-> stays open; a file: quote closed, blank)
PROC tab1(tname:PTR TO CHAR, line:PTR TO CHAR, name:PTR TO CHAR, dir, want:PTR TO CHAR)
  DEF out[420]:ARRAY OF CHAR, res[500]:STRING, ws, open, n, l
  l := StrLen(line)
  ws, open := tcwordat(line, l)
  n := tcbuild(line + ws, l - ws, name, StrLen(name), IF dir THEN "/" ELSE 0,
               IF dir THEN 0 ELSE 3, out, 414)
  StrCopy(res, line, ws)
  StrAdd(res, out)
  IF (n > 0) AND StrCmp(res, want)
    WriteF('ok   \s\n', tname)
  ELSE
    WriteF('FAIL \s\n     got  [\s] n=\d\n     want [\s]\n', tname, res, n, want)
    fails++
  ENDIF
ENDPROC

-> a menu pick or the common prefix: close = 1 (a picked file) or 0
PROC tabp(tname:PTR TO CHAR, stem:PTR TO CHAR, name:PTR TO CHAR, nl, sfx, close, want:PTR TO CHAR)
  DEF out[420]:ARRAY OF CHAR, n
  n := tcbuild(stem, StrLen(stem), name, nl, sfx, close, out, 414)
  IF (n = StrLen(want)) AND StrCmp(out, want)
    WriteF('ok   \s\n', tname)
  ELSE
    WriteF('FAIL \s\n     got  [\s] n=\d\n     want [\s]\n', tname, out, n, want)
    fails++
  ENDIF
ENDPROC

PROC quoting()
  DEF ws, open, big[300]:ARRAY OF CHAR, out[420]:ARRAY OF CHAR, i
  WriteF('--- 1.3.3b1: argq ---\n')
  aq('plain name: bare, blank after', 'Work:dir/file', FALSE, 3, 190, 'Work:dir/file ')
  aq('a blank quotes it', 'Work:My Files/a', FALSE, 3, 190, '"Work:My Files/a" ')
  aq('an = quotes it', 'RAM:a=b', FALSE, 3, 190, '"RAM:a=b" ')
  aq('open: no closing quote, no blank (Ctrl drop)', 'Work:My Files/', FALSE, 0, 190, '"Work:My Files/')
  aq('open and plain: nothing added', 'Work:dir/', FALSE, 0, 190, 'Work:dir/')
  aq('closed, no blank (a menu pick)', 'a b', FALSE, 1, 190, '"a b"')
  aq('a quote in the name: quoted, escaped', 'say"hi', FALSE, 3, 190, '"say*"hi" ')
  aq('a star stays bare outside quotes', 'a*b', FALSE, 3, 190, 'a*b ')
  aq('a star is doubled inside quotes', 'a* b', FALSE, 3, 190, '"a** b" ')
  aq('forced: the user began with a quote', 'file', TRUE, 3, 190, '"file" ')
  aq('empty and forced, open', '', TRUE, 0, 190, '"')
  aq('no room: nothing, not a cut name', 'abcdefghij', FALSE, 3, 10, '')
  aq('just fits', 'abcdefgh', FALSE, 3, 13, 'abcdefgh ')
  WriteF('--- 1.3.3b1: tcunq ---\n')
  unq('bare word', 'dh0:work/x', 'dh0:work/x')
  unq('open quote', '"My Dra', 'My Dra')
  unq('closed quote', '"My Drawer/"', 'My Drawer/')
  unq('quote glued to a prefix', 'dh0:"my dir"/x', 'dh0:my dir/x')
  unq('*" is a quote in the name', '"say*"hi', 'say"hi')
  unq('** is one star', '"a** b', 'a* b')
  unq('a star outside quotes is itself', 'a*b', 'a*b')
  unq('a lone star at the end stays', '"a*', 'a*')
  unq('empty', '', '')
  WriteF('--- 1.3.3b1: tcwordat ---\n')
  ws, open := tcwordat('type foo', 8)
  jmp('plain word starts after the blank', ws, 5)
  jmp('... not open', open, FALSE)
  ws, open := tcwordat('type "My Dra', 12)
  jmp('open quote: the word starts AT the quote', ws, 5)
  jmp('... open', open, TRUE)
  ws, open := tcwordat('type "My Drawer/"', 17)
  jmp('closed quote ending at the cursor is the word', ws, 5)
  jmp('... not open', open, FALSE)
  ws, open := tcwordat('type "a b" ', 11)
  jmp('after a blank outside quotes: an empty word', ws, 11)
  ws, open := tcwordat('', 0)
  jmp('empty line: an empty word', ws, 0)
  ws, open := tcwordat('copy "a b" c', 12)
  jmp('a quoted word earlier does not matter', ws, 11)
  ws, open := tcwordat('type "My Dra" more', 12)
  jmp('mid-line, inside the quote', ws, 5)
  jmp('... open at the cursor', open, TRUE)
  WriteF('--- 1.3.3b1: the completed word ---\n')
  tab1('Hexaae''s case: the file has a blank', 'type DOWNLOAD:AC', 'AC-file memo.pdf', FALSE,
       'type "DOWNLOAD:AC-file memo.pdf" ')
  tab1('no blank: nothing changes from 1.3.2', 'type DOWNLOAD:AC', 'AC-file.pdf', FALSE,
       'type DOWNLOAD:AC-file.pdf ')
  tab1('a drawer with a blank: quote left open', 'cd Work:My', 'My Files', TRUE,
       'cd "Work:My Files/')
  tab1('... and Tab again inside it, a file', 'cd "Work:My Files/Re', 'Read me', FALSE,
       'cd "Work:My Files/Read me" ')
  tab1('... or a plain file inside it: still quoted', 'cd "Work:My Files/no', 'notes', FALSE,
       'cd "Work:My Files/notes" ')
  tab1('... or a deeper drawer: still open', 'cd "Work:My Files/Su', 'Sub', TRUE,
       'cd "Work:My Files/Sub/')
  tab1('a closed quoted word completes again', 'type "My Files/Read me"', 'Read me', FALSE,
       'type "My Files/Read me" ')
  tab1('the user''s own quote is kept', 'type "fo', 'foo', FALSE, 'type "foo" ')
  tab1('first word, no path', 'my', 'my tool', FALSE, '"my tool" ')
  tab1('an = in the name', 'type a', 'a=b', FALSE, 'type "a=b" ')
  tab1('a quote in the name', 'type sa', 'say"hi', FALSE, 'type "say*"hi" ')
  tab1('a star and a blank', 'type a', 'a* b', FALSE, 'type "a** b" ')
  tab1('typed escapes survive the rewrite', 'type "a**', 'a* b', FALSE, 'type "a** b" ')
  tab1('an empty word', 'type ', 'x y', FALSE, 'type "x y" ')
  tab1('the candidate replaces the typed case', 'type ram:FOO', 'foobar', FALSE, 'type ram:foobar ')
  tab1('an earlier quoted argument is left alone', 'copy "a b" c', 'c d', FALSE, 'copy "a b" "c d" ')
  tabp('menu pick, file: closed, no blank', 'Work:AC', 'AC memo', 7, 0, 1, '"Work:AC memo"')
  tabp('menu pick, plain file: bare', 'Work:AC', 'ACfile', 6, 0, 1, 'Work:ACfile')
  tabp('menu pick, drawer: open', 'Work:AC', 'AC dir', 6, "/", 0, '"Work:AC dir/')
  tabp('menu pick, device', 'DO', 'DOWNLOAD', 8, ":", 0, 'DOWNLOAD:')
  tabp('common prefix with a blank: open', 'Work:AC', 'AC-file memo.pdf', 8, 0, 0, '"Work:AC-file ')
  tabp('common prefix without: bare', 'Work:AC', 'AC-file memo.pdf', 7, 0, 0, 'Work:AC-file')
  tabp('a pick from a quoted stem keeps its drawer', '"Work:My Files/Re', 'Read me', 7, 0, 1,
       '"Work:My Files/Read me"')
  tabp('a pick after a pick: the stem decides, not the line', '"Work:AC-file ', 'AC-file other.pdf', 17, 0, 1,
       '"Work:AC-file other.pdf"')
  -> too long for the buffers: 0, never a cut word
  FOR i := 0 TO 289 DO big[i] := "x"
  big[289] := ":"               -> all of it is the drawer part
  big[290] := 0
  jmp('a 290-char drawer part still builds', tcbuild(big, 290, 'y', 1, 0, 3, out, 414), 292)
  jmp('... but not into a small buffer', tcbuild(big, 290, 'y', 1, 0, 3, out, 100), 0)
  FOR i := 0 TO 298 DO big[i] := "x"
  big[1] := ":"
  big[299] := 0
  jmp('a drawer part past 300 is refused', tcunq(big, 299, out, 290), -1)
ENDPROC

PROC main()
  DEF p:PTR TO CHAR
  cap := 400
  rep('plain word, cursor on it', 'rename foo', -1, 'rename foo foo', 14)
  rep('plain word, after a space', 'rename foo ', -1, 'rename foo foo', 14)
  rep('several trailing spaces', 'rename foo   ', -1, 'rename foo   foo', 16)
  rep('closed quote is one argument', 'rename "my string here"', -1,
      'rename "my string here" "my string here"', 40)
  rep('closed quote, after a space', 'rename "my string here" ', -1,
      'rename "my string here" "my string here"', 40)
  rep('OPEN quote - the mail''s case', 'rename "my string here', -1,
      'rename "my string here" "my string here', 39)
  rep('*" does not close the quote', 'echo "a*" b"', -1,
      'echo "a*" b" "a*" b"', 20)
  rep('quote glued to a prefix', 'copy dh0:"my dir"/x', -1,
      'copy dh0:"my dir"/x dh0:"my dir"/x', 34)
  rep('mid-line: the tail survives', 'rename foo bar', 10,
      'rename foo foo bar', 14)
  rep('mid-word: the word so far', 'rename foobar', 10,
      'rename foo foobar', 14)
  beeps := 0
  rep('open quote ending in a lone * beeps (J20)', 'copy "a*', -1, 'copy "a*', 8)
  jmp('... and it beeped', beeps, 1)
  rep('open quote ending in ** is fine (J20)', 'copy "a**', -1,
      'copy "a**" "a**', 15)
  rep('open quote ending in *** beeps (J20)', 'copy "a***', -1, 'copy "a***', 10)
  rep('empty line does nothing', '', -1, '', 0)
  rep('only spaces does nothing', '   ', -1, '   ', 3)
  rep('cursor at 0 does nothing', 'dir', 0, 'dir', 0)
  cap := 12
  beeps := 0
  rep('no room: whole or nothing', 'rename foo', -1, 'rename foo', 10)
  jmp('... and it beeped', beeps, 1)
  cap := 14
  rep('exactly fits', 'rename foo', -1, 'rename foo foo', 14)

  p := 'copy dh0:work/my file.txt ram:'
  ->    0    5    10   15   20   25
  jmp('alt-left  from end', edjumpl(p, 30, FALSE), 26)
  jmp('alt-left  again', edjumpl(p, 26, FALSE), 17)
  jmp('alt-left  at 0 stays', edjumpl(p, 0, FALSE), 0)
  jmp('ctrl-left from end (skips the colon)', edjumpl(p, 30, TRUE), 26)
  jmp('ctrl-left inside the path', edjumpl(p, 17, TRUE), 14)
  jmp('ctrl-left to after dh0:', edjumpl(p, 14, TRUE), 9)
  jmp('ctrl-left over dh0:', edjumpl(p, 9, TRUE), 5)
  jmp('alt-right from 0', edjumpr(p, 0, 30, FALSE), 5)
  jmp('alt-right over the path', edjumpr(p, 5, 30, FALSE), 17)
  jmp('ctrl-right stops after dh0:', edjumpr(p, 5, 30, TRUE), 9)
  jmp('ctrl-right stops after work/', edjumpr(p, 9, 30, TRUE), 14)
  jmp('ctrl-right at end stays', edjumpr(p, 30, 30, TRUE), 30)
  kill('alt-bs: last word', 'copy dh0:a b', 12, TRUE, FALSE, 'copy dh0:a ', 11)
  kill('alt-bs: over trailing space', 'copy dh0:a ', 11, TRUE, FALSE, 'copy ', 5)
  kill('ctrl-bs: one path component', 'copy dh0:work/x', 15, TRUE, TRUE, 'copy dh0:work/', 14)
  kill('ctrl-bs: through the slash', 'copy dh0:work/', 14, TRUE, TRUE, 'copy dh0:', 9)
  kill('bs at 0: nothing', 'dir', 0, TRUE, FALSE, 'dir', 0)
  kill('alt-bs mid-line keeps tail', 'aa bb cc', 5, TRUE, FALSE, 'aa  cc', 3)
  kill('alt-del: word + space', 'aa bb cc', 3, FALSE, FALSE, 'aa cc', 3)
  kill('ctrl-del: path component', 'copy dh0:work/x', 5, FALSE, TRUE, 'copy work/x', 5)
  kill('del at end: nothing', 'dir', 3, FALSE, FALSE, 'dir', 3)
  kill('alt-del last word', 'aa bb', 3, FALSE, FALSE, 'aa ', 3)
  quoting()
  WriteF('\n\d failure(s)\n', fails)
ENDPROC
