/* count.p -- how Japanese reads a number with a counter.

   3分 is さんぷん, 6分 ろっぷん, 4時 よじ, 9月 くがつ, the 1st ついたち
   and one day いちにち.  The words are in the graph already (いち to
   まん, 分, 月曜日); what a learner gets wrong is how they combine, and
   that is a rule with exceptions, not a list.  See
   docs/langpop-business-and-counting.md, Part 1.

   HOW A READING IS MADE.  A number is read as terms, largest first:
   万, 千, 百, 十, and the ones digit.  The counter joins to the LAST
   term, and only the last term changes: 21分 is にじゅう + いっぷん,
   30分 さん + じゅっぷん, 300分 さんびゃっぷん.  So a counter is
   described by:

     ones     what each ones digit 1-9 becomes with it, and what じゅう
              becomes when 十 is the last term (slot 10).  This is the
              table a reviewer reads.
     gem      after 百, whether く becomes っ and what follows it
              (ひゃっぷん, ひゃっかい), or false (ひゃくさい).
     after_n  what follows 千 or 万, which end in ん (せんえん).
     whole    readings for one number as a whole, which override
              everything: ついたち, ひとり, はたち, ひとつ.

   Every reading a native speaker uses is accepted, and the first one is
   the one taught and the one recorded: はっぷん before はちふん, じゅっぷん
   before じっぷん.

   ONLY THE STANDARD READING IS USED BEFORE THE LAST TERM.  40 is よんじゅう,
   70 ななじゅう, 90 きゅうじゅう, which is how they are said.  The し,
   しち and く readings appear only where a counter asks for them, in its
   ones table (しがつ, しちじ, くじ).

   Pure: nothing here reads the graph or a profile, so the tests run in
   a second.  Loaded by langpop.p when the counting questions arrive;
   tools/count-table.p prints the table for review.
*/

uses utf8;

;;; ------------------------------------------------------- plain numbers
lconstant
    DIGIT    = {'いち' 'に' 'さん' 'よん' 'ご' 'ろく' 'なな' 'はち' 'きゅう'},
    HUNDRED  = {'ひゃく' 'にひゃく' 'さんびゃく' 'よんひゃく' 'ごひゃく'
                'ろっぴゃく' 'ななひゃく' 'はっぴゃく' 'きゅうひゃく'},
    THOUSAND = {'せん' 'にせん' 'さんぜん' 'よんせん' 'ごせん'
                'ろくせん' 'ななせん' 'はっせん' 'きゅうせん'},
    ;;; A plain number ending in 4, 7 or 9 may be read either way.
    ONES_ALSO = {[] [] [] ['し'] [] [] ['しち'] [] ['く']},
    COUNT_MAX = 99999999;

;;; 0-9999 in standard readings; '' for 0.
define lp_count_below(n) -> s;
    lvars n, s = '',
          t = n div 1000, h = (n div 100) mod 10,
          j = (n div 10) mod 10, o = n mod 10;
    if t > 0 then s <> THOUSAND(t) -> s endif;
    if h > 0 then s <> HUNDRED(h) -> s endif;
    if j > 0 then
        s <> (if j == 1 then '' else DIGIT(j) endif) <> 'じゅう' -> s
    endif;
    if o > 0 then s <> DIGIT(o) -> s endif;
enddefine;

;;; The number split at its last term.  head is everything said before
;;; it; last is how the last term is said on its own; kind is one of
;;; "one" "ten" "hundred" "thousand" "man"; d is that term's digit.
define lp_count_split(n) -> (head, last, kind, d);
    lvars n, head = '', last, kind, d, g, r, t, h, j, o;
    unless isinteger(n) and n >= 1 and n <= COUNT_MAX then
        mishap('lp_count_split: not a number from 1 to ' sys_>< COUNT_MAX, [^n])
    endunless;
    n div 10000 -> g; n mod 10000 -> r;
    if g > 0 then
        ;;; 千 before 万 is いっせん: 10,000,000 is いっせんまん.
        lp_count_below(g) -> head;
        if g >= 1000 and g div 1000 == 1 then 'いっ' <> head -> head endif;
        if r == 0 then
            if g == 1 then 'いち' -> head endif;
            'まん' -> last; "man" -> kind; 1 -> d;
            return;
        endif;
        head <> 'まん' -> head;
    endif;
    r div 1000 -> t; (r div 100) mod 10 -> h; (r div 10) mod 10 -> j; r mod 10 -> o;
    if o > 0 then
        head <> lp_count_below(r - o), DIGIT(o), "one", o
    elseif j > 0 then
        head <> lp_count_below(r - 10 * j)
             <> (if j == 1 then '' else DIGIT(j) endif),
        'じゅう', "ten", j
    elseif h > 0 then
        head <> lp_count_below(r - 100 * h), HUNDRED(h), "hundred", h
    else
        head, THOUSAND(t), "thousand", t
    endif -> (head, last, kind, d);
enddefine;

;;; Each string once, first place kept.
define lp_count_uniq(l) -> out;
    lvars l, out = [], s;
    for s in l do
        unless member(s, out) then out <> [^s] -> out endunless
    endfor;
enddefine;

;;; A number said on its own, as a price or a phone number is: standard
;;; reading first.  0 is ゼロ or れい.
define lp_count_number(n) -> rs;
    lvars n, rs, head, last, kind, d, a;
    if n == 0 then ['ゼロ' 'れい'] -> rs; return endif;
    lp_count_split(n) -> (head, last, kind, d);
    [% head <> last,
       if kind == "one" then for a in ONES_ALSO(d) do head <> a endfor endif
    %] -> rs;
enddefine;

;;; ------------------------------------------------------------ counters
;;; name -> {written base gem after_n ones whole lo hi practice}
lconstant (C_WRITTEN, C_BASE, C_GEM, C_AFTER_N, C_ONES, C_WHOLE,
           C_LO, C_HI, C_PRACTICE) = (1, 2, 3, 4, 5, 6, 7, 8, 9);

vars lp_counters = newproperty([], 32, false, "perm"),
     lp_counter_order = [];

;;; practice: the numbers a question picks from, a list [lo hi].
define lp_counter(name, written, base, gem, after_n, ones, whole, lo, hi, practice);
    lvars name, written, base, gem, after_n, ones, whole, lo, hi, practice;
    unless datalength(ones) == 10 then
        mishap('lp_counter: ones needs ten slots', [^name])
    endunless;
    {^written ^base ^gem ^after_n ^ones ^whole ^lo ^hi ^practice}
        -> lp_counters(name);
    unless member(name, lp_counter_order) then
        lp_counter_order <> [^name] -> lp_counter_order
    endunless;
enddefine;

define lp_count_counters() -> l; lvars l = lp_counter_order; enddefine;

define lp_count_known(c) -> yes; lvars c, yes = lp_counters(c) /== false; enddefine;

define lp_count_info(c) -> v;
    lvars c, v = lp_counters(c);
    unless v then mishap('lp_count: no such counter', [^c]) endunless;
enddefine;

define lp_count_written(c) -> s; lvars c, s = lp_count_info(c)(C_WRITTEN); enddefine;
define lp_count_range(c) -> (lo, hi);
    lvars c, v = lp_count_info(c), lo = v(C_LO), hi = v(C_HI);
enddefine;
define lp_count_practice(c) -> (lo, hi);
    lvars c, p = lp_count_info(c)(C_PRACTICE), lo = p(1), hi = p(2);
enddefine;

;;; How it is written: 3分, 20日, 1500円.
define lp_count_show(n, c) -> s;
    lvars n, c, s = (n sys_>< '') <> lp_count_written(c);
enddefine;

;;; Every accepted reading of n with counter c, the taught one first.
define lp_count_readings(n, c) -> rs;
    lvars n, c, rs, v = lp_count_info(c), w, head, last, kind, d, r;
    unless isinteger(n) and n >= v(C_LO) and n <= v(C_HI) then
        mishap('lp_count: out of range for this counter', [^n ^c])
    endunless;
    for w in v(C_WHOLE) do
        if hd(w) == n then tl(w) -> rs; return endif
    endfor;
    lp_count_split(n) -> (head, last, kind, d);
    if kind == "one" then
        [% for r in v(C_ONES)(d) do head <> r endfor %]
    elseif kind == "ten" then
        [% for r in v(C_ONES)(10) do head <> r endfor %]
    elseif kind == "hundred" then
        if v(C_GEM) then
            ;;; ひゃく -> ひゃっ: drop the last kana (three bytes).
            [% head <> substring(1, datalength(last) - 3, last) <> 'っ' <> v(C_GEM) %]
        else
            [% head <> last <> v(C_BASE) %]
        endif
    else
        [% head <> last <> v(C_AFTER_N) %]
    endif -> rs;
    lp_count_uniq(rs) -> rs;
enddefine;

define lp_count_read(n, c) -> s;
    lvars n, c, s = hd(lp_count_readings(n, c));
enddefine;

;;; What a learner says who knows the numbers and the counter and not
;;; the rule: the plain number, then the counter as it is on its own.
define lp_count_naive(n, c) -> s;
    lvars n, c, s = hd(lp_count_number(n)) <> lp_count_info(c)(C_BASE);
enddefine;

;;; The numbers worth asking: the taught reading is not the naive one.
;;; 8分 counts, though はちふん is accepted, because はっぷん is what is
;;; taught and what the voice says.
define lp_count_tricky(n, c) -> yes;
    lvars n, c, yes = lp_count_naive(n, c) /= lp_count_read(n, c);
enddefine;

;;; Spaces, the full-width space and the Japanese comma are not part of
;;; an answer.
define lp_count_clean(s) -> out;
    lvars s, out, i = 1, n = datalength(s), skip, three;
    consstring(#|
        while i <= n do
            false -> skip;
            if s(i) == `\s` or s(i) == `\t` then 1 -> skip
            elseif i + 2 <= n then
                substring(i, 3, s) -> three;
                if three = '　' or three = '、' then 3 -> skip endif
            endif;
            if skip then i + skip -> i else s(i); i + 1 -> i endif
        endwhile |#) -> out;
enddefine;

define lp_count_ok(n, c, answer) -> yes;
    lvars n, c, answer,
          yes = member(lp_count_clean(answer), lp_count_readings(n, c));
enddefine;

;;; A number to ask, from the practice range: half the time one the
;;; rule changes, if the range has any.
define lp_count_pick(c) -> n;
    lvars c, n, lo, hi, tricky, k;
    lp_count_practice(c) -> (lo, hi);
    if random(2) == 1 then
        [% for k from lo to hi do if lp_count_tricky(k, c) then k endif endfor %]
            -> tricky;
        unless tricky == [] then oneof(tricky) -> n; return endunless;
    endif;
    lo + random(hi - lo + 1) - 1 -> n;
enddefine;

;;; ------------------------------------------------------ the table
;;; Round 1, from the plan.  ones: digits 1-9, then じゅう as the last
;;; term.  Each slot lists the taught reading first.

;;;          name      written  base     gem      after_n
lp_counter("fun",      '分',    'ふん',  'ぷん',  'ぷん',
    {['いっぷん'] ['にふん'] ['さんぷん'] ['よんぷん'] ['ごふん']
     ['ろっぷん'] ['ななふん'] ['はっぷん' 'はちふん'] ['きゅうふん']
     ['じゅっぷん' 'じっぷん']},
    [], 1, 9999, [1 59]);

;;; The hour on a clock.  4 is よ, 7 しち, 9 く; 0 is れいじ.
lp_counter("ji",       '時',    'じ',    false,   'じ',
    {['いちじ'] ['にじ'] ['さんじ'] ['よじ'] ['ごじ']
     ['ろくじ'] ['しちじ' 'ななじ'] ['はちじ'] ['くじ'] ['じゅうじ']},
    [[0 'れいじ']], 0, 24, [1 12]);

;;; A length of time in hours.  The hour's readings, and じかん.
lp_counter("jikan",    '時間',  'じかん', false,  'じかん',
    {['いちじかん'] ['にじかん'] ['さんじかん'] ['よじかん'] ['ごじかん']
     ['ろくじかん'] ['しちじかん' 'ななじかん'] ['はちじかん'] ['くじかん']
     ['じゅうじかん']},
    [], 1, 9999, [1 24]);

;;; The day of the month.  1-10 and 20 are the old readings, and so are
;;; 14 and 24 through the ones table (じゅうよっか).
lconstant DATE_OLD =
    [[1 'ついたち'] [2 'ふつか'] [3 'みっか'] [4 'よっか'] [5 'いつか']
     [6 'むいか'] [7 'なのか' 'なぬか'] [8 'ようか'] [9 'ここのか']
     [10 'とおか'] [20 'はつか']],
    DATE_ONES =
    {['いちにち'] ['ににち'] ['さんにち'] ['よっか'] ['ごにち']
     ['ろくにち'] ['しちにち' 'ななにち'] ['はちにち'] ['くにち' 'きゅうにち']
     ['じゅうにち']};

lp_counter("nichi",    '日',    'にち',  false,   'にち',
    DATE_ONES, DATE_OLD, 1, 31, [1 31]);

;;; A number of days.  The same, except one day is いちにち: the 1st is
;;; a date and いちにち is a length.  Written 日 as well, so a question
;;; must say which it means.
lp_counter("nichi_days", '日',  'にち',  false,   'にち',
    DATE_ONES, [[1 'いちにち'] ^^(tl(DATE_OLD))], 1, 9999, [1 31]);

;;; 日間: the same with かん (ふつかかん, みっかかん).
define lp_count_with_kan(l) -> out;
    lvars l, out = [% lvars s; for s in l do s <> 'かん' endfor %];
enddefine;
lp_counter("nichikan", '日間',  'にちかん', false, 'にちかん',
    {% lvars k; for k from 1 to 10 do lp_count_with_kan(DATE_ONES(k)) endfor %},
    [% lvars w; for w in [[1 'いちにち'] ^^(tl(DATE_OLD))] do
           [% hd(w), dl(lp_count_with_kan(tl(w))) %]
       endfor %],
    1, 9999, [2 14]);

;;; The month.  4 し, 7 しち, 9 く, and nothing else.
lp_counter("gatsu",    '月',    'がつ',  false,   'がつ',
    {['いちがつ'] ['にがつ'] ['さんがつ'] ['しがつ'] ['ごがつ']
     ['ろくがつ'] ['しちがつ'] ['はちがつ'] ['くがつ'] ['じゅうがつ']},
    [], 1, 12, [1 12]);

lp_counter("kagetsu",  'か月',  'かげつ', 'かげつ', 'かげつ',
    {['いっかげつ'] ['にかげつ'] ['さんかげつ'] ['よんかげつ'] ['ごかげつ']
     ['ろっかげつ'] ['ななかげつ'] ['はっかげつ' 'はちかげつ'] ['きゅうかげつ']
     ['じゅっかげつ' 'じっかげつ']},
    [], 1, 999, [1 12]);

lp_counter("shuukan",  '週間',  'しゅうかん', false, 'しゅうかん',
    {['いっしゅうかん'] ['にしゅうかん'] ['さんしゅうかん'] ['よんしゅうかん']
     ['ごしゅうかん'] ['ろくしゅうかん'] ['ななしゅうかん']
     ['はっしゅうかん' 'はちしゅうかん'] ['きゅうしゅうかん']
     ['じゅっしゅうかん' 'じっしゅうかん']},
    [], 1, 999, [1 10]);

;;; Years, and the year itself: 2026年 is にせんにじゅうろくねん.
lp_counter("nen",      '年',    'ねん',  false,   'ねん',
    {['いちねん'] ['にねん'] ['さんねん'] ['よねん'] ['ごねん']
     ['ろくねん'] ['ななねん' 'しちねん'] ['はちねん'] ['きゅうねん' 'くねん']
     ['じゅうねん']},
    [], 1, 9999, [1 10]);

lp_counter("sai",      '歳',    'さい',  false,   'さい',
    {['いっさい'] ['にさい'] ['さんさい'] ['よんさい'] ['ごさい']
     ['ろくさい'] ['ななさい'] ['はっさい'] ['きゅうさい']
     ['じゅっさい' 'じっさい']},
    [[20 'はたち' 'にじゅっさい' 'にじっさい']], 1, 150, [1 100]);

lp_counter("kai",      '回',    'かい',  'かい',  'かい',
    {['いっかい'] ['にかい'] ['さんかい'] ['よんかい'] ['ごかい']
     ['ろっかい'] ['ななかい'] ['はっかい' 'はちかい'] ['きゅうかい']
     ['じゅっかい' 'じっかい']},
    [], 1, 9999, [1 10]);

;;; People.  One and two are ひとり and ふたり; 11 and 12 are not.
lp_counter("nin",      '人',    'にん',  false,   'にん',
    {['いちにん'] ['ににん'] ['さんにん'] ['よにん'] ['ごにん']
     ['ろくにん'] ['しちにん' 'ななにん'] ['はちにん'] ['きゅうにん' 'くにん']
     ['じゅうにん']},
    [[1 'ひとり'] [2 'ふたり']], 1, 99999, [1 10]);

;;; Flat things: tickets, sheets, plates.  No changes.
lp_counter("mai",      '枚',    'まい',  false,   'まい',
    {['いちまい'] ['にまい'] ['さんまい'] ['よんまい'] ['ごまい']
     ['ろくまい'] ['ななまい'] ['はちまい'] ['きゅうまい'] ['じゅうまい']},
    [], 1, 9999, [1 10]);

;;; Yen.  4 is よえん.
lp_counter("en",       '円',    'えん',  false,   'えん',
    {['いちえん'] ['にえん'] ['さんえん'] ['よえん'] ['ごえん']
     ['ろくえん'] ['ななえん'] ['はちえん'] ['きゅうえん'] ['じゅうえん']},
    [], 1, COUNT_MAX, [100 20000]);

;;; Things, the native way: 1-10 only.  Past ten Japanese uses the plain
;;; number or 個, so 11つ has no reading.
lp_counter("tsu",      'つ',    'つ',    false,   'つ',
    {['ひとつ'] ['ふたつ'] ['みっつ'] ['よっつ'] ['いつつ']
     ['むっつ'] ['ななつ'] ['やっつ'] ['ここのつ'] ['とお']},
    [], 1, 10, [1 10]);

lp_counter("bansen",   '番線',  'ばんせん', false, 'ばんせん',
    {['いちばんせん'] ['にばんせん'] ['さんばんせん'] ['よんばんせん']
     ['ごばんせん'] ['ろくばんせん'] ['ななばんせん'] ['はちばんせん']
     ['きゅうばんせん'] ['じゅうばんせん']},
    [], 1, 99, [1 15]);

;;; ------------------------------------------------- times and dates
;;; Every reading of each part joined to every reading of the other, the
;;; taught ones first.
define lp_count_join(as, bs) -> out;
    lvars as, bs, out, a, b;
    lp_count_uniq([% for a in as do for b in bs do a <> b endfor endfor %]) -> out;
enddefine;

;;; A clock time.  ampm is false for the 24-hour clock (h 0-24), or
;;; "am" / "pm" (h 1-12), which puts ごぜん or ごご in front.  m 0-59.
;;; On the half hour はん comes first and さんじゅっぷん is accepted.
define lp_count_time(h, m, ampm) -> rs;
    lvars h, m, ampm, rs, mins;
    unless isinteger(m) and m >= 0 and m <= 59 then
        mishap('lp_count_time: minutes 0-59', [^m])
    endunless;
    if ampm and not(h >= 1 and h <= 12) then
        mishap('lp_count_time: hours 1-12 with am/pm', [^h])
    endif;
    if m == 0 then [''] elseif m == 30 then ['はん' ^^(lp_count_readings(30, "fun"))]
    else lp_count_readings(m, "fun") endif -> mins;
    lp_count_join(lp_count_readings(h, "ji"), mins) -> rs;
    if ampm == "am" then lp_count_join(['ごぜん'], rs) -> rs
    elseif ampm == "pm" then lp_count_join(['ごご'], rs) -> rs
    endif;
enddefine;

;;; 4月20日: しがつはつか.
define lp_count_date(mo, d) -> rs;
    lvars mo, d, rs;
    lp_count_join(lp_count_readings(mo, "gatsu"), lp_count_readings(d, "nichi")) -> rs;
enddefine;

;;; Days in each month, leap Februaries allowed: a date question needs a
;;; date that exists.
define lp_count_month_days(mo) -> n;
    lvars mo, n = {31 29 31 30 31 30 31 31 30 31 30 31}(mo);
enddefine;
