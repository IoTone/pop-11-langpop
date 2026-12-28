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

;;; ------------------------------------------------------ round 2
;;; Things in a shop, a bar and a hotel.  本 and 杯 change three ways:
;;; ぽん after っ, ぼん after ん, ほん elsewhere; but よんほん, よんはい.
lp_counter("ko",       '個',    'こ',    'こ',    'こ',
    {['いっこ'] ['にこ'] ['さんこ'] ['よんこ'] ['ごこ']
     ['ろっこ'] ['ななこ'] ['はっこ' 'はちこ'] ['きゅうこ']
     ['じゅっこ' 'じっこ']},
    [], 1, 9999, [1 10]);

lp_counter("hon",      '本',    'ほん',  'ぽん',  'ぼん',
    {['いっぽん'] ['にほん'] ['さんぼん'] ['よんほん'] ['ごほん']
     ['ろっぽん'] ['ななほん'] ['はっぽん' 'はちほん'] ['きゅうほん']
     ['じゅっぽん' 'じっぽん']},
    [], 1, 9999, [1 10]);

lp_counter("hai",      '杯',    'はい',  'ぱい',  'ばい',
    {['いっぱい'] ['にはい'] ['さんばい'] ['よんはい'] ['ごはい']
     ['ろっぱい'] ['ななはい'] ['はっぱい' 'はちはい'] ['きゅうはい']
     ['じゅっぱい' 'じっぱい']},
    [], 1, 9999, [1 10]);

;;; Floors.  さんがい is taught; さんかい is heard too.
lp_counter("floor",    '階',    'かい',  'かい',  'かい',
    {['いっかい'] ['にかい'] ['さんがい' 'さんかい'] ['よんかい'] ['ごかい']
     ['ろっかい'] ['ななかい'] ['はっかい' 'はちかい'] ['きゅうかい']
     ['じゅっかい' 'じっかい']},
    [], 1, 99, [1 10]);

;;; Nights.  さんぱく, and four is よんはく or よんぱく.
lp_counter("haku",     '泊',    'はく',  'ぱく',  'ぱく',
    {['いっぱく'] ['にはく'] ['さんぱく'] ['よんはく' 'よんぱく'] ['ごはく']
     ['ろっぱく'] ['ななはく'] ['はっぱく' 'はちはく'] ['きゅうはく']
     ['じゅっぱく' 'じっぱく']},
    [], 1, 99, [1 10]);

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

;;; ------------------------------------------------- asking: one reading
;;; The engine's questions are worked out again whenever they are asked
;;; for -- lp_drillable calls lp_question only to see whether it can --
;;; so a question is chosen by a SEED (how often the item has been asked,
;;; and its salt), never by random.  The same seed is the same question.
vars lp_count_trickies = newproperty([], 32, false, "perm");

define lp_count_tricky_list(c) -> l;
    lvars c, l = lp_count_trickies(c), lo, hi, k;
    unless l then
        lp_count_practice(c) -> (lo, hi);
        [% for k from lo to hi do if lp_count_tricky(k, c) then k endif endfor %]
            ->> l -> lp_count_trickies(c);
    endunless;
enddefine;

;;; Even seeds take a number the rule changes, odd ones any number in
;;; the practice range: about half and half, as the plan says.
;;; A PRICE IS ROUND, and what goes wrong in one is the number, not 円:
;;; さんびゃく, ろっぴゃく, はっぴゃく, さんぜん, はっせん.  So a price is
;;; tens under a thousand and hundreds above it, and half of them have a
;;; 3, 6 or 8 where it changes the reading.
define lp_count_price(seed) -> n;
    lvars seed, n, h = (seed div 2) mod 10, t = (seed div 20) mod 20;
    if seed mod 2 == 0 then
        {3 6 8}((seed div 2) mod 3 + 1) -> h;
        if t mod 2 == 0 then {0 3 8}((seed div 6) mod 3 + 1) -> t endif;
    endif;
    if t == 0 then
        h * 100 + ((seed div 7) mod 10) * 10 -> n;
        if n < 100 then n + 100 -> n endif;
    else
        t * 1000 + h * 100 -> n;
    endif;
enddefine;

define lp_count_pick_seed(c, seed) -> n;
    lvars c, seed, n, lo, hi, t;
    returnif(c == "en")(lp_count_price(seed) -> n);
    lp_count_tricky_list(c) -> t;
    lp_count_practice(c) -> (lo, hi);
    if seed mod 2 == 0 and t /== [] then
        t(((seed div 2) mod length(t)) + 1) -> n
    else
        lo + ((seed div 2) mod (hi - lo + 1)) -> n
    endif;
enddefine;

;;; Wrong readings a learner would choose, the likeliest first, none of
;;; them accepted: the plain number plus the counter; the number's other
;;; readings (よん, し, よ); the same with っ or the counter's changed
;;; sound where Japanese does not put them; the date where a length was
;;; asked and the other way round; and last, the numbers next to it.
;;; The number's own mistakes, made in the taught reading: whoever says
;;; さんひゃく for 300 says it with any counter after it.
lconstant NUMBER_SLIPS = [['さんびゃく' 'さんひゃく'] ['ろっぴゃく' 'ろくひゃく']
                          ['はっぴゃく' 'はちひゃく'] ['さんぜん' 'さんせん']
                          ['はっせん' 'はちせん'] ['いっせんまん' 'せんまん']];

define lp_count_swap(s, old, new) -> out;
    lvars s, old, new, out = false, at = issubstring(old, s);
    if at then
        substring(1, at - 1, s) <> new
            <> substring(at + datalength(old), datalength(s) - at - datalength(old) + 1, s)
            -> out
    endif;
enddefine;

lconstant GEM_BEFORE = ['か' 'き' 'く' 'け' 'こ' 'さ' 'し' 'す' 'せ' 'そ'
                        'た' 'ち' 'つ' 'て' 'と' 'ぱ' 'ぴ' 'ぷ' 'ぺ' 'ぽ'];

define lp_count_wrong(n, c) -> out;
    lvars n, c, out, ok = lp_count_readings(n, c), v = lp_count_info(c),
          head, last, kind, d, nums, gems, bases, a, b, m, lo, hi,
          stride = if n >= 1000 then 100 else 10 endif;
    lp_count_range(c) -> (lo, hi);
    lp_count_split(n) -> (head, last, kind, d);
    [% head <> last,
       if kind == "one" then
           if d == 4 then head <> 'し', head <> 'よ'
           elseif d == 7 then head <> 'しち'
           elseif d == 9 then head <> 'く'
           endif
       endif %] -> nums;
    ;;; ち, く and う become っ: いっ, ろっ, はっ, じゅっ, ひゃっ.
    [% if isendstring('ち', last) or isendstring('く', last)
       or isendstring('う', last) then
           head <> substring(1, datalength(last) - 3, last) <> 'っ'
       endif %] -> gems;
    lp_count_uniq([% v(C_BASE), if v(C_GEM) then v(C_GEM) endif, v(C_AFTER_N) %])
        -> bases;
    lp_count_uniq([%
        lp_count_naive(n, c),
        for a in NUMBER_SLIPS do
            lp_count_swap(lp_count_read(n, c), a(1), a(2)) -> b;
            if b then b endif
        endfor,
        if c == "nichi" then
            dl(lp_count_readings(n, "nichi_days"))
        elseif c == "nichi_days" and n <= 31 then
            dl(lp_count_readings(n, "nichi"))
        endif,
        for a in nums do for b in bases do a <> b endfor endfor,
        for a in gems do
            for b in bases do
                if member(substring(1, 3, b), GEM_BEFORE) then a <> b endif
            endfor
        endfor,
        ;;; A price's neighbours are prices: a step of 10 or 100 away, or
        ;;; ten times as much, which is the 万 mistake (ごせん, ごまん).
        for m in if c == "en" then
                     [% n * 10, n + stride, n - stride, if n mod 100 == 0 then n div 10 endif %]
                 else [% n + 1, n - 1, n + 2, n - 2 %]
                 endif do
            if m >= lo and m <= hi and m >= 1 then lp_count_read(m, c) endif
        endfor
    %]) -> out;
    [% for a in out do unless member(a, ok) then a endunless endfor %] -> out;
enddefine;

;;; ------------------------------------------------- asking: which day
;;; "Today is Tuesday the 14th of April.  What date is the Friday after
;;; next?"  The base date is in numbers, so the question is about the
;;; words for time -- らいしゅう, さらいしゅう, みっかご -- and not about
;;; reading the date.  The answer is the day of the month, typed.
;;;
;;; NO SUNDAYS.  A Japanese calendar may start the week on Sunday or on
;;; Monday, and the two agree about which week every other day is in, so
;;; neither today nor the day asked about is ever a Sunday and the
;;; question has one answer whichever calendar the student grew up with.
lconstant
    WEEKDAYS = {'げつようび' 'かようび' 'すいようび' 'もくようび'
                'きんようび' 'どようび' 'にちようび'},
    ;;; How Japanese writes the day on a calendar: 月 火 水 木 金 土 日.
    WEEKDAY_MARK = {'月' '火' '水' '木' '金' '土' '日'},
    FULL_DIGITS = {'０' '１' '２' '３' '４' '５' '６' '７' '８' '９'};

define lp_count_full_digits(n) -> s;
    lvars n, s = '', t = n sys_>< '', i;
    for i from 1 to datalength(t) do
        s <> FULL_DIGITS(t(i) - `0` + 1) -> s
    endfor;
enddefine;

;;; (words, offset): what is asked, and how many days from today it is.
;;; bw is today's weekday, 1 = Monday.  Every week-relative day is one of
;;; Monday to Saturday.
define lp_count_relation(seed, bw) -> (words, off);
    lvars seed, bw, words, off, r = seed mod 10, w, k;
    ;;; A weekday other than Sunday, and other than today for この週.
    ((seed div 10) mod 6) + 1 -> w;
    if r == 7 and w == bw then (w mod 6) + 1 -> w endif;
    ((seed div 60) mod 9) + 2 -> k;              ;;; 2-10 days
    if     r == 0 then ('あした', 1)
    elseif r == 1 then ('あさって', 2)
    elseif r == 2 then ('きのう', -1)
    elseif r == 3 then ('おととい', -2)
    elseif r == 4 then (lp_count_read(k, "nichi_days") <> 'ご', k)
    elseif r == 5 then ('らいしゅうの ' <> WEEKDAYS(w), 7 - bw + w)
    elseif r == 6 then ('さらいしゅうの ' <> WEEKDAYS(w), 14 - bw + w)
    elseif r == 7 then ('こんしゅうの ' <> WEEKDAYS(w), w - bw)
    elseif r == 8 then
        ((k mod 3) + 1) -> k;                     ;;; 1-3 weeks
        (lp_count_read(k, "shuukan") <> 'ご', 7 * k)
    else ('せんしゅうの ' <> WEEKDAYS(w), w - bw - 7)
    endif -> (words, off);
enddefine;

;;; The parts of a date question: month, today's day and weekday, the
;;; words asked, and how many days on.  Kept apart from the prompt so the
;;; tests can check the sum without repeating it.
define lp_count_calendar_parts(seed) -> (mo, d, bw, words, off);
    lvars seed, mo = ((seed div 7) mod 12) + 1, len, bw = (seed mod 6) + 1,
          words, off, d, tries = 0;
    lp_count_month_days(mo) -> len;
    if mo == 2 then 28 -> len endif;
    lp_count_relation(seed div 6, bw) -> (words, off);
    ;;; Today: the first day from a seeded start that keeps the answer in
    ;;; the same month.
    ((seed div 3) mod len) + 1 -> d;
    until (d + off >= 1 and d + off <= len) or tries > len do
        (d mod len) + 1 -> d; tries + 1 -> tries;
    enduntil;
enddefine;

;;; (prompt, answers, day).  The prompt is two lines: today, and what is
;;; asked.  Accepted: the day in digits, half- or full-width, with or
;;; without 日, or its reading.
define lp_count_calendar(seed) -> (prompt, answers, day);
    lvars seed, prompt, answers, day, mo, d, bw, words, off;
    lp_count_calendar_parts(seed) -> (mo, d, bw, words, off);
    d + off -> day;
    'きょう：' <> (mo sys_>< '') <> '月' <> (d sys_>< '') <> '日（'
        <> WEEKDAY_MARK(bw) <> '）\n' <> words <> 'は なんにち？' -> prompt;
    [% day sys_>< '', (day sys_>< '') <> '日',
       lp_count_full_digits(day), lp_count_full_digits(day) <> '日',
       dl(lp_count_readings(day, "nichi")) %] -> answers;
enddefine;

define lp_count_weekday_names() -> v; lvars v = WEEKDAYS; enddefine;

;;; ------------------------------------------------- hearing a number
;;; HEAR IT, TYPE IT.  The plan's step 3: a number is played and the
;;; student types it -- in digits, as a time (9:30) or as a date (4/20)
;;; -- because on a trip the number you have to understand is the one
;;; somebody says.  Four parts, each one requirement on the ladder:
;;;
;;;   numbers   counts and prices: 3人, 1500円, 9つ, 3番線
;;;   times     the clock, with ごぜん and ごご: 9:30, 3:15 pm
;;;   dates     month and day: 4/20
;;;   lengths   how long: 3時間, 15分, 2週間, 6か月
;;;
;;; Each part is a fixed SET of things to say, written out here once:
;;; the deploy records every one (lp_count_hear_texts) and a question
;;; picks one whose recording is on disk.  The same list for both, so a
;;; question can never ask for a recording nobody made.
;;;
;;; The answers are generous about form and strict about the number:
;;; 1500, 1,500, 1500円; 9:30, 09:30, 9時30分, 9時半; 4/20, 04/20,
;;; 4月20日.  A pm time is also accepted on the 24-hour clock.
lconstant
;;; Floors are read only: いっかい is the first floor and once.
    HEAR_NUMBERS = [en nin mai tsu sai kai bansen ko hon hai],
    HEAR_LENGTHS = [jikan fun nichi_days nichikan shuukan kagetsu nen haku],
    TIME_MINUTES = [0 5 10 15 20 30 40 45 50 3 6 8];

define lp_count_parts() -> l; lvars l = [numbers times dates lengths]; enddefine;

define lp_count_two(n) -> s;
    lvars n, s = (if n < 10 then '0' else '' endif) <> (n sys_>< '');
enddefine;

;;; 1500 -> '1,500'
define lp_count_commas(n) -> s;
    lvars n, s = n sys_>< '', out = '', i, k = 0;
    for i from datalength(s) by -1 to 1 do
        if k > 0 and k mod 3 == 0 then ',' <> out -> out endif;
        consstring(s(i), 1) <> out -> out;
        k + 1 -> k;
    endfor;
    out -> s;
enddefine;

define lp_count_digit_answers(n, written) -> l;
    lvars n, written, l, d = n sys_>< '';
    ;;; first as it is shown after a wrong answer: 1,500円, 7つ, 3時間
    lp_count_uniq([% lp_count_commas(n) <> written, d, d <> written,
                     lp_count_commas(n) %]) -> l;
enddefine;

;;; Every way a time is written, for h and m as the clock shows them.
define lp_count_time_answers(h, m, ampm) -> l;
    lvars h, m, ampm, l, mm = lp_count_two(m), kanji, h24 = h;
    if ampm == "pm" and h < 12 then h + 12 -> h24 endif;
    if ampm == "am" and h == 12 then 0 -> h24 endif;
    (h sys_>< '') <> '時' <> (if m == 0 then '' else (m sys_>< '') <> '分' endif) -> kanji;
    lp_count_uniq([%
        (h sys_>< '') <> ':' <> mm,
        lp_count_two(h) <> ':' <> mm,
        kanji,
        if m == 30 then (h sys_>< '') <> '時半' endif,
        if m == 0 then (h sys_>< ''), (h sys_>< '') <> '時' endif,
        if ampm then
            (h24 sys_>< '') <> ':' <> mm,
            lp_count_two(h24) <> ':' <> mm,
            (if ampm == "pm" then '午後' else '午前' endif) <> kanji,
            (h sys_>< '') <> ':' <> mm <> (if ampm == "pm" then 'pm' else 'am' endif),
        endif %]) -> l;
enddefine;

define lp_count_date_answers(mo, d) -> l;
    lvars mo, d, l;
    lp_count_uniq([% (mo sys_>< '') <> '/' <> (d sys_>< ''),
                     lp_count_two(mo) <> '/' <> lp_count_two(d),
                     (mo sys_>< '') <> '月' <> (d sys_>< '') <> '日' %]) -> l;
enddefine;

;;; Every price a question can ask: lp_count_price over a whole cycle
;;; of its seed.
define lp_count_prices() -> l;
    lvars l = [], s, p;
    for s from 0 to 839 do
        lp_count_price(s) -> p;
        unless member(p, l) then p :: l -> l endunless;
    endfor;
    syssort(l, nonop <) -> l;
enddefine;

;;; part -> list of GROUPS, each a list of {text answers}.  Numbers and
;;; lengths have a group per counter, so a question rotates through the
;;; counters instead of being mostly prices; times and dates are one.
vars lp_count_hear_sets = newproperty([], 8, false, "perm");

define lp_count_hear_set(part) -> groups;
    lvars part, groups = lp_count_hear_sets(part), c, n, lo, hi, h, m, a, mo, d;
    returnif(groups);
    if part == "numbers" or part == "lengths" then
        [% for c in (if part == "numbers" then HEAR_NUMBERS else HEAR_LENGTHS endif) do
               lp_count_practice(c) -> (lo, hi);
               [% for n in (if c == "en" then lp_count_prices()
                            else [% for n from lo to hi do n endfor %] endif) do
                      {% lp_count_read(n, c),
                         lp_count_digit_answers(n, lp_count_written(c)) %}
                  endfor %]
           endfor %] -> groups;
    elseif part == "times" then
        [[% for h from 1 to 12 do
                for m in TIME_MINUTES do
                    {% hd(lp_count_time(h, m, false)), lp_count_time_answers(h, m, false) %}
                endfor;
                for a in [am pm] do
                    for m in [0 30] do
                        {% hd(lp_count_time(h, m, a)), lp_count_time_answers(h, m, a) %}
                    endfor
                endfor
            endfor %]] -> groups;
    elseif part == "dates" then
        [[% for mo from 1 to 12 do
                for d from 1 to lp_count_month_days(mo) do
                    {% hd(lp_count_date(mo, d)), lp_count_date_answers(mo, d) %}
                endfor
            endfor %]] -> groups;
    else
        mishap('lp_count_hear_set: no such part', [^part]);
    endif;
    groups -> lp_count_hear_sets(part);
enddefine;

;;; The seed's choice from a list of groups: {text answers}.
define lp_count_hear_from(groups, seed) -> entry;
    lvars groups, seed, entry, g, ng = length(groups);
    groups((seed mod ng) + 1) -> g;
    ;;; Spread: consecutive seeds land far apart, not on 1:00, 1:05, 1:10.
    g((((seed div ng) * 7919 + 13) mod length(g)) + 1) -> entry;
enddefine;

;;; The seed's choice from a part.
define lp_count_hear_pick(part, seed) -> entry;
    lvars part, seed, entry = lp_count_hear_from(lp_count_hear_set(part), seed);
enddefine;

;;; ------------------------------------------------- practice by topic
;;; COUNTING WITHOUT THE COURSE.  Somebody who moves to Japan next month
;;; needs prices and times before they have finished the kana, so the
;;; same questions can be had by topic, at any level, unscored: the
;;; numbers round of server.p.  Six topics, each with
;;;
;;;     the counters it reads, the listening groups it plays, and a CHART
;;;
;;; The chart is there because nobody can be asked for ひとつ who has
;;; never seen it.  Working out a date is read only.
define lp_count_topics() -> l;
    lvars l = [things prices times dates lengths calendar];
enddefine;

define lp_count_topic_reads(topic) -> l;
    lvars topic, l;
    if     topic == "things"   then [tsu ko nin mai hon hai sai kai floor bansen]
    elseif topic == "prices"   then [en]
    elseif topic == "times"    then [ji fun]
    elseif topic == "dates"    then [nichi gatsu]
    elseif topic == "lengths"  then [jikan nichi_days haku shuukan kagetsu nichikan nen]
    elseif topic == "calendar" then [calendar]
    else [] endif -> l;
enddefine;

;;; (part, groups), or (false, []) for a topic with nothing to hear.
;;; Prices are the first group of the numbers and things are the rest.
define lp_count_topic_hears(topic) -> (part, groups);
    lvars topic, part = false, groups = [];
    if     topic == "things"  then "numbers" -> part; tl(lp_count_hear_set(part)) -> groups
    elseif topic == "prices"  then "numbers" -> part; [% hd(lp_count_hear_set(part)) %] -> groups
    elseif topic == "times" or topic == "dates" or topic == "lengths" then
        topic -> part; lp_count_hear_set(part) -> groups
    endif;
enddefine;

lconstant CHART_WORDS =
    [{'あした' 'tomorrow'} {'あさって' 'the day after tomorrow'}
     {'きのう' 'yesterday'} {'おととい' 'the day before yesterday'}
     {'みっかご' 'in three days'} {'こんしゅう' 'this week'}
     {'らいしゅう' 'next week'} {'さらいしゅう' 'the week after next'}
     {'せんしゅう' 'last week'} {'にしゅうかんご' 'in two weeks'}],
    CHART_DAYS = ['Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday'
                  'Saturday' 'Sunday'];

;;; A topic's chart: a list of {name rows}, name a counter, or number,
;;; weekday or words; a row is {shown kana changed}, `changed` true where
;;; the rule bends (さんびゃく, よじ, ついたち).
define lp_count_chart(topic) -> groups;
    lvars topic, groups, c, n, i, lo, hi, ns, w;
    define lconstant rows(c, ns) -> l;
        lvars c, ns, l, n;
        [% for n in ns do
               {% lp_count_show(n, c), lp_count_read(n, c),
                  if c == "en" then member(n, [300 600 800 3000 8000]) /== false
                  else lp_count_tricky(n, c) and true endif %}
           endfor %] -> l;
    enddefine;
    if topic == "calendar" then
        [% {% "weekday", [% for i from 1 to 7 do
                  {% CHART_DAYS(i), lp_count_weekday_names()(i), false %} endfor %] %},
           {% "words", [% for w in CHART_WORDS do {% w(2), w(1), false %} endfor %] %}
        %] -> groups;
        return;
    endif;
    [% if topic == "things" then
           {% "number", [% for n in [1 2 3 4 5 6 7 8 9 10 100 1000 10000] do
                 {% n sys_>< '', hd(lp_count_number(n)), false %} endfor %] %}
       endif;
       for c in lp_count_topic_reads(topic) do
           if c == "en" then [100 200 300 400 500 600 700 800 900 1000 2000 3000
                              4000 5000 6000 7000 8000 9000 10000]
           elseif c == "fun" then [1 2 3 4 5 6 7 8 9 10 15 20 30 45]
           else
               lp_count_practice(c) -> (lo, hi);
               unless c == "ji" or c == "gatsu" or c == "nichi" then
                   min(hi, 10) -> hi
               endunless;
               [% for i from max(lo, 1) to hi do i endfor %]
           endif -> ns;
           {% c, rows(c, ns) %}
       endfor %] -> groups;
enddefine;

;;; Everything any part or chart says, once: what the deploy records.
define lp_count_hear_texts() -> l;
    lvars l = [], p, g, e, seen = newproperty([], 2048, false, "perm");
    ;;; the charts first: they are what a beginner meets
    for p in lp_count_topics() do
        for g in lp_count_chart(p) do
            for e in g(2) do
                unless seen(consword(e(2))) then
                    true -> seen(consword(e(2)));
                    e(2) :: l -> l
                endunless
            endfor
        endfor
    endfor;
    for p in lp_count_parts() do
        for g in lp_count_hear_set(p) do
            for e in g do
                unless seen(consword(e(1))) then
                    true -> seen(consword(e(1)));
                    e(1) :: l -> l
                endunless
            endfor
        endfor
    endfor;
    rev(l) -> l;
enddefine;

;;; Full-width digits, colon, slash and comma as their ASCII selves, so １５：３０
;;; typed with a Japanese input method is 15:30.  Nothing else changes.
define lp_count_fold(s) -> out;
    lvars s, out, i = 1, n = datalength(s), b3;
    returnunless(issubstring('\(16:EF)', s))(s -> out);
    consstring(#|
        while i <= n do
            if s(i) == 16:EF and i + 2 <= n and s(i + 1) == 16:BC
            and s(i + 2) >= 16:90 and s(i + 2) <= 16:9A then
                ;;; ０-９ are EF BC 90-99, ： is EF BC 9A
                if s(i + 2) == 16:9A then `:` else s(i + 2) - 16:90 + `0` endif;
                i + 3 -> i;
            elseif s(i) == 16:EF and i + 2 <= n and s(i + 1) == 16:BC
            and s(i + 2) == 16:8F then
                `/`; i + 3 -> i;                 ;;; ／
            elseif s(i) == 16:EF and i + 2 <= n and s(i + 1) == 16:BC
            and s(i + 2) == 16:8C then
                `,`; i + 3 -> i;                 ;;; ，
            else
                s(i); i + 1 -> i;
            endif
        endwhile |#) -> out;
enddefine;
