;;; tests/test_langpop_count.p -- suite for count.p.
;;;
;;;     cd tests && poplog basepop11 test_langpop_count.p </dev/null
;;;
;;; Two kinds of check.  The REFERENCE TABLE below is typed out reading
;;; by reading, not computed, so it is a second statement of the facts
;;; the rules in count.p are meant to produce: where they disagree, one
;;; of them is wrong, and a native speaker settles which.  The RANGE
;;; checks then run every number each counter allows and assert what
;;; must hold of all of them (kana only, nothing empty, the same answer
;;; twice), one check per counter so a failure names the numbers.

uses poptest;
uses utf8;

lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../count.p');

;;; ----------------------------------------------------- the reference
;;; The taught reading first, then every other one accepted, in order.
define ref(c, n, want);
    lvars c, n, want;
    check(lp_count_show(n, c) sys_>< ' (' sys_>< c sys_>< ')',
          lp_count_readings(n, c), want);
enddefine;

;;; 分: ぷん after 1, 3, 4, 6, 8, 10 and 百.
ref("fun", 1,  ['いっぷん']);
ref("fun", 2,  ['にふん']);
ref("fun", 3,  ['さんぷん']);
ref("fun", 4,  ['よんぷん']);
ref("fun", 5,  ['ごふん']);
ref("fun", 6,  ['ろっぷん']);
ref("fun", 7,  ['ななふん']);
ref("fun", 8,  ['はっぷん' 'はちふん']);
ref("fun", 9,  ['きゅうふん']);
ref("fun", 10, ['じゅっぷん' 'じっぷん']);
ref("fun", 11, ['じゅういっぷん']);
ref("fun", 15, ['じゅうごふん']);
ref("fun", 20, ['にじゅっぷん' 'にじっぷん']);
ref("fun", 30, ['さんじゅっぷん' 'さんじっぷん']);
ref("fun", 45, ['よんじゅうごふん']);
ref("fun", 46, ['よんじゅうろっぷん']);
ref("fun", 59, ['ごじゅうきゅうふん']);
ref("fun", 90, ['きゅうじゅっぷん' 'きゅうじっぷん']);
ref("fun", 100, ['ひゃっぷん']);

;;; Round 2: things in a shop, a bar and a hotel.
ref("ko", 1, ['いっこ']);
ref("ko", 2, ['にこ']);
ref("ko", 3, ['さんこ']);
ref("ko", 4, ['よんこ']);
ref("ko", 5, ['ごこ']);
ref("ko", 6, ['ろっこ']);
ref("ko", 7, ['ななこ']);
ref("ko", 8, ['はっこ' 'はちこ']);
ref("ko", 9, ['きゅうこ']);
ref("ko", 10, ['じゅっこ' 'じっこ']);
ref("hon", 1, ['いっぽん']);
ref("hon", 2, ['にほん']);
ref("hon", 3, ['さんぼん']);
ref("hon", 4, ['よんほん']);
ref("hon", 5, ['ごほん']);
ref("hon", 6, ['ろっぽん']);
ref("hon", 7, ['ななほん']);
ref("hon", 8, ['はっぽん' 'はちほん']);
ref("hon", 9, ['きゅうほん']);
ref("hon", 10, ['じゅっぽん' 'じっぽん']);
ref("hai", 1, ['いっぱい']);
ref("hai", 2, ['にはい']);
ref("hai", 3, ['さんばい']);
ref("hai", 4, ['よんはい']);
ref("hai", 5, ['ごはい']);
ref("hai", 6, ['ろっぱい']);
ref("hai", 7, ['ななはい']);
ref("hai", 8, ['はっぱい' 'はちはい']);
ref("hai", 9, ['きゅうはい']);
ref("hai", 10, ['じゅっぱい' 'じっぱい']);
ref("floor", 1, ['いっかい']);
ref("floor", 2, ['にかい']);
ref("floor", 3, ['さんがい' 'さんかい']);
ref("floor", 4, ['よんかい']);
ref("floor", 5, ['ごかい']);
ref("floor", 6, ['ろっかい']);
ref("floor", 7, ['ななかい']);
ref("floor", 8, ['はっかい' 'はちかい']);
ref("floor", 9, ['きゅうかい']);
ref("floor", 10, ['じゅっかい' 'じっかい']);
ref("haku", 1, ['いっぱく']);
ref("haku", 2, ['にはく']);
ref("haku", 3, ['さんぱく']);
ref("haku", 4, ['よんはく' 'よんぱく']);
ref("haku", 5, ['ごはく']);
ref("haku", 6, ['ろっぱく']);
ref("haku", 7, ['ななはく']);
ref("haku", 8, ['はっぱく' 'はちはく']);
ref("haku", 9, ['きゅうはく']);
ref("haku", 10, ['じゅっぱく' 'じっぱく']);
ref("hon", 13,   ['じゅうさんぼん']);
ref("hon", 100,  ['ひゃっぽん']);
ref("hon", 300,  ['さんびゃっぽん']);
ref("hon", 1000, ['せんぼん']);
ref("floor", 13, ['じゅうさんがい' 'じゅうさんかい']);
check_true('さんぽん is offered as the mistake it is', member('さんぽん', lp_count_wrong(3, "hon")) and true);
check_false('さんかい is not: it is said', member('さんかい', lp_count_wrong(3, "floor")));

;;; 時: よじ, しちじ, くじ.
ref("ji", 0,  ['れいじ']);
ref("ji", 1,  ['いちじ']);
ref("ji", 4,  ['よじ']);
ref("ji", 7,  ['しちじ' 'ななじ']);
ref("ji", 9,  ['くじ']);
ref("ji", 10, ['じゅうじ']);
ref("ji", 12, ['じゅうにじ']);
ref("ji", 14, ['じゅうよじ']);
ref("ji", 19, ['じゅうくじ']);
ref("ji", 24, ['にじゅうよじ']);

ref("jikan", 1,  ['いちじかん']);
ref("jikan", 4,  ['よじかん']);
ref("jikan", 7,  ['しちじかん' 'ななじかん']);
ref("jikan", 9,  ['くじかん']);
ref("jikan", 24, ['にじゅうよじかん']);
ref("jikan", 48, ['よんじゅうはちじかん']);

;;; 日, the date.
ref("nichi", 1,  ['ついたち']);
ref("nichi", 2,  ['ふつか']);
ref("nichi", 3,  ['みっか']);
ref("nichi", 4,  ['よっか']);
ref("nichi", 5,  ['いつか']);
ref("nichi", 6,  ['むいか']);
ref("nichi", 7,  ['なのか' 'なぬか']);
ref("nichi", 8,  ['ようか']);
ref("nichi", 9,  ['ここのか']);
ref("nichi", 10, ['とおか']);
ref("nichi", 11, ['じゅういちにち']);
ref("nichi", 12, ['じゅうににち']);
ref("nichi", 14, ['じゅうよっか']);
ref("nichi", 17, ['じゅうしちにち' 'じゅうななにち']);
ref("nichi", 19, ['じゅうくにち' 'じゅうきゅうにち']);
ref("nichi", 20, ['はつか']);
ref("nichi", 21, ['にじゅういちにち']);
ref("nichi", 24, ['にじゅうよっか']);
ref("nichi", 30, ['さんじゅうにち']);
ref("nichi", 31, ['さんじゅういちにち']);

;;; 日, a number of days: one day is not the 1st.
ref("nichi_days", 1,  ['いちにち']);
ref("nichi_days", 2,  ['ふつか']);
ref("nichi_days", 10, ['とおか']);
ref("nichi_days", 14, ['じゅうよっか']);
ref("nichi_days", 100, ['ひゃくにち']);
ref("nichikan", 2,  ['ふつかかん']);
ref("nichikan", 3,  ['みっかかん']);
ref("nichikan", 7,  ['なのかかん' 'なぬかかん']);
ref("nichikan", 14, ['じゅうよっかかん']);
ref("nichikan", 15, ['じゅうごにちかん']);

ref("gatsu", 1,  ['いちがつ']);
ref("gatsu", 4,  ['しがつ']);
ref("gatsu", 6,  ['ろくがつ']);
ref("gatsu", 7,  ['しちがつ']);
ref("gatsu", 9,  ['くがつ']);
ref("gatsu", 10, ['じゅうがつ']);
ref("gatsu", 11, ['じゅういちがつ']);
ref("gatsu", 12, ['じゅうにがつ']);

ref("kagetsu", 1,  ['いっかげつ']);
ref("kagetsu", 3,  ['さんかげつ']);
ref("kagetsu", 6,  ['ろっかげつ']);
ref("kagetsu", 8,  ['はっかげつ' 'はちかげつ']);
ref("kagetsu", 10, ['じゅっかげつ' 'じっかげつ']);
ref("kagetsu", 11, ['じゅういっかげつ']);

ref("shuukan", 1,  ['いっしゅうかん']);
ref("shuukan", 2,  ['にしゅうかん']);
ref("shuukan", 6,  ['ろくしゅうかん']);
ref("shuukan", 8,  ['はっしゅうかん' 'はちしゅうかん']);
ref("shuukan", 10, ['じゅっしゅうかん' 'じっしゅうかん']);

ref("nen", 4,  ['よねん']);
ref("nen", 9,  ['きゅうねん' 'くねん']);
ref("nen", 2026, ['にせんにじゅうろくねん']);

ref("sai", 1,  ['いっさい']);
ref("sai", 6,  ['ろくさい']);
ref("sai", 8,  ['はっさい']);
ref("sai", 10, ['じゅっさい' 'じっさい']);
ref("sai", 20, ['はたち' 'にじゅっさい' 'にじっさい']);
ref("sai", 21, ['にじゅういっさい']);
ref("sai", 100, ['ひゃくさい']);

ref("kai", 1,  ['いっかい']);
ref("kai", 3,  ['さんかい']);
ref("kai", 6,  ['ろっかい']);
ref("kai", 10, ['じゅっかい' 'じっかい']);
ref("kai", 100, ['ひゃっかい']);

ref("nin", 1,  ['ひとり']);
ref("nin", 2,  ['ふたり']);
ref("nin", 3,  ['さんにん']);
ref("nin", 4,  ['よにん']);
ref("nin", 7,  ['しちにん' 'ななにん']);
ref("nin", 9,  ['きゅうにん' 'くにん']);
ref("nin", 11, ['じゅういちにん']);
ref("nin", 12, ['じゅうににん']);
ref("nin", 14, ['じゅうよにん']);

ref("mai", 1,  ['いちまい']);
ref("mai", 4,  ['よんまい']);
ref("mai", 7,  ['ななまい']);

ref("en", 4,    ['よえん']);
ref("en", 10,   ['じゅうえん']);
ref("en", 100,  ['ひゃくえん']);
ref("en", 300,  ['さんびゃくえん']);
ref("en", 600,  ['ろっぴゃくえん']);
ref("en", 800,  ['はっぴゃくえん']);
ref("en", 1000, ['せんえん']);
ref("en", 1500, ['せんごひゃくえん']);
ref("en", 3000, ['さんぜんえん']);
ref("en", 8000, ['はっせんえん']);
ref("en", 10000, ['いちまんえん']);
ref("en", 14800, ['いちまんよんせんはっぴゃくえん']);
ref("en", 100000, ['じゅうまんえん']);
ref("en", 10000000, ['いっせんまんえん']);

ref("tsu", 1,  ['ひとつ']);
ref("tsu", 4,  ['よっつ']);
ref("tsu", 8,  ['やっつ']);
ref("tsu", 9,  ['ここのつ']);
ref("tsu", 10, ['とお']);

ref("bansen", 3, ['さんばんせん']);
ref("bansen", 4, ['よんばんせん']);

;;; ------------------------------------------------- plain numbers
check('0', lp_count_number(0), ['ゼロ' 'れい']);
check('4', lp_count_number(4), ['よん' 'し']);
check('7', lp_count_number(7), ['なな' 'しち']);
check('9', lp_count_number(9), ['きゅう' 'く']);
check('14', lp_count_number(14), ['じゅうよん' 'じゅうし']);
check('40', lp_count_number(40), ['よんじゅう']);
check('300', lp_count_number(300), ['さんびゃく']);
check('3000', lp_count_number(3000), ['さんぜん']);
check('10000', lp_count_number(10000), ['いちまん']);
check('12345', lp_count_number(12345), ['いちまんにせんさんびゃくよんじゅうご']);
check('99999999', lp_count_number(99999999),
      ['きゅうせんきゅうひゃくきゅうじゅうきゅうまんきゅうせんきゅうひゃくきゅうじゅうきゅう'
       'きゅうせんきゅうひゃくきゅうじゅうきゅうまんきゅうせんきゅうひゃくきゅうじゅうく']);

;;; ------------------------------------------------- times and dates
check('9:30', lp_count_time(9, 30, false),
      ['くじはん' 'くじさんじゅっぷん' 'くじさんじっぷん']);
check('4:00', lp_count_time(4, 0, false), ['よじ']);
check('7:08', lp_count_time(7, 8, false),
      ['しちじはっぷん' 'しちじはちふん' 'ななじはっぷん' 'ななじはちふん']);
check('3:15 pm', lp_count_time(3, 15, "pm"), ['ごごさんじじゅうごふん']);
check('10:00 am', lp_count_time(10, 0, "am"), ['ごぜんじゅうじ']);
check('4/20', lp_count_date(4, 20), ['しがつはつか']);
check('1/1', lp_count_date(1, 1), ['いちがつついたち']);
check('9/14', lp_count_date(9, 14), ['くがつじゅうよっか']);
check_mishaps('13 pm is not a time', procedure; lp_count_time(13, 0, "pm") endprocedure);
check_mishaps('the 32nd is not a date', procedure; lp_count_date(1, 32) endprocedure);
check_mishaps('11つ has no reading', procedure; lp_count_readings(11, "tsu") endprocedure);

;;; ------------------------------------------------- answers
check_true('ろっぷん', lp_count_ok(6, "fun", 'ろっぷん'));
check_true('spaces do not count', lp_count_ok(6, "fun", ' ろっ ぷん　'));
check_true('はちふん is accepted', lp_count_ok(8, "fun", 'はちふん'));
check_false('ろくふん is not', lp_count_ok(6, "fun", 'ろくふん'));
check_false('いちにち is not the 1st', lp_count_ok(1, "nichi", 'いちにち'));
check_false('ついたち is not one day', lp_count_ok(1, "nichi_days", 'ついたち'));

;;; ------------------------------------------------- tricky
check_true('3分 is tricky', lp_count_tricky(3, "fun"));
check_false('2分 is not', lp_count_tricky(2, "fun"));
check_true('4時 is tricky', lp_count_tricky(4, "ji"));
check_false('5時 is not', lp_count_tricky(5, "ji"));
check_true('8分 is, though はちふん is accepted', lp_count_tricky(8, "fun"));
check_true('7時 is: しちじ is taught', lp_count_tricky(7, "ji"));
check_true('14日 is tricky', lp_count_tricky(14, "nichi"));
check_false('15日 is not', lp_count_tricky(15, "nichi"));
check_true('4月 is tricky', lp_count_tricky(4, "gatsu"));
;;; さんびゃく is the number itself, so 300円 is learned with the numbers;
;;; the counter changes nothing there.  4円 is where 円 does.
check_true('4円 is tricky', lp_count_tricky(4, "en"));
check_false('300円 is not, for the counter', lp_count_tricky(300, "en"));

;;; ------------------------------------------------- every number
;;; Hiragana only: U+3041-U+309F, which in UTF-8 is E3 81 81 to E3 82 9F.
define kana_only(s) -> yes;
    lvars s, yes = false, i = 1, n = datalength(s), b2;
    returnif(n == 0 or n mod 3 /== 0);
    while i <= n do
        returnunless(s(i) == 16:E3);
        s(i + 1) -> b2;
        returnunless(b2 == 16:81 or b2 == 16:82);
        if b2 == 16:81 then returnif(s(i + 2) < 16:81) endif;
        if b2 == 16:82 then returnif(s(i + 2) > 16:9F) endif;
        i + 3 -> i;
    endwhile;
    true -> yes;
enddefine;

define every(l, p) -> yes;
    lvars l, p, x, yes = false;
    for x in l do returnunless(p(x)) endfor;
    true -> yes;
enddefine;

;;; A counter whose range is large is run to 2000 and then at the
;;; shapes a price has; every number is cheap, but 99,999,999 of them
;;; is not.
define upto(c) -> l;
    lvars c, l, lo, hi, k;
    lp_count_range(c) -> (lo, hi);
    [% for k from lo to min(hi, 2000) do k endfor,
       if hi > 2000 then
           for k in [2026 3000 8000 9999 10000 10001 11000 14800 20000
                     100000 1000000 10000000 11000000 99999999] do
               if k <= hi then k endif
           endfor
       endif %] -> l;
enddefine;

lvars c, n, bad, rs;
for c in lp_count_counters() do
    [] -> bad;
    for n in upto(c) do
        lp_count_readings(n, c) -> rs;
        unless rs /== [] and listlength(rs) == listlength(lp_count_uniq(rs))
               and every(rs, kana_only)
               and lp_count_readings(n, c) = rs
               and lp_count_ok(n, c, hd(rs)) do
            bad <> [^n] -> bad
        endunless;
    endfor;
    check('every ' sys_>< c sys_>< ' reading is kana, once each', bad, []);
endfor;

;;; Every number picked is in the counter's practice range.
for c in lp_count_counters() do
    lvars lo, hi;
    lp_count_practice(c) -> (lo, hi);
    [% repeat 200 times lp_count_pick(c) endrepeat %] -> rs;
    check('picks for ' sys_>< c sys_>< ' stay in range',
          [% for n in rs do unless n >= lo and n <= hi then n endunless endfor %], []);
endfor;

;;; Every date that exists has a reading.
[] -> bad;
for n from 1 to 12 do
    lvars d;
    for d from 1 to lp_count_month_days(n) do
        unless every(lp_count_date(n, d), kana_only) then bad <> [{^n ^d}] -> bad endunless
    endfor
endfor;
check('every date reads', bad, []);

;;; Every clock time does too, both ways.
[] -> bad;
for n from 0 to 23 do
    lvars m;
    for m from 0 to 59 do
        unless every(lp_count_time(n, m, false), kana_only)
               and (n < 1 or n > 12 or every(lp_count_time(n, m, "pm"), kana_only)) then
            bad <> [{^n ^m}] -> bad
        endunless
    endfor
endfor;
check('every time reads', bad, []);

;;; ------------------------------------------------- asking
;;; Every wrong choice, for every number a counter is asked with, is
;;; really wrong: a choice that is also accepted would mark a right
;;; answer wrong.  And there is always at least one.
for c in lp_count_counters() do
    lvars lo, hi, w;
    lp_count_practice(c) -> (lo, hi);
    [] -> bad;
    for n from lo to min(hi, 400) do
        lp_count_wrong(n, c) -> w;
        if w == [] then bad <> [^n] -> bad endif;
        for rs in w do
            if lp_count_ok(n, c, rs) or not(kana_only(rs)) then bad <> [^n] -> bad endif
        endfor;
    endfor;
    check('every wrong choice for ' sys_>< c sys_>< ' is wrong', bad, []);
endfor;

check('6分: the plain reading is a choice', member('ろくふん', lp_count_wrong(6, "fun")), true);
check('the 1st: one day is a choice', member('いちにち', lp_count_wrong(1, "nichi")), true);
check('one day: the 1st is a choice', member('ついたち', lp_count_wrong(1, "nichi_days")), true);
check('300円: さんひゃく is a choice', member('さんひゃくえん', lp_count_wrong(300, "en")), true);
check('5000円: ごまん is a choice', member('ごまんえん', lp_count_wrong(5000, "en")), true);

;;; Prices are round, and half have a 3, 6 or 8 where it changes things.
[] -> bad;
lvars hard = 0;
for n from 0 to 999 do
    lvars p = lp_count_pick_seed("en", n);
    unless p >= 100 and p <= 20000 and p mod 10 == 0
           and (p < 1000 or p mod 100 == 0) then bad <> [^p] -> bad endunless;
    if issubstring('びゃく', lp_count_read(p, "en")) or issubstring('ぴゃく', lp_count_read(p, "en"))
    or issubstring('ぜん', lp_count_read(p, "en")) or issubstring('っせん', lp_count_read(p, "en")) then
        hard + 1 -> hard
    endif;
endfor;
check('every price is round and in range', bad, []);
check_true('at least a third of prices change the number', hard >= 333);

;;; The same seed, the same question.
check('a seed picks the same number twice',
      lp_count_pick_seed("fun", 41), lp_count_pick_seed("fun", 41));
check_true('half the seeds pick a number the rule changes',
      lp_count_tricky(lp_count_pick_seed("fun", 40), "fun"));

;;; ------------------------------------------------- which day
;;; Checked by calendar weeks, not by the sum the generator does: the
;;; Monday of today's week and the Monday of the answer's week are
;;; 0, 1, 2 or -1 weeks apart, and the weekday is the one named.
define named_day(words) -> found;
    lvars words, found = false, j, names = lp_count_weekday_names();
    for j from 1 to 7 do
        if issubstring(names(j), words) then j -> found endif
    endfor;
enddefine;
define weeks_said(words) -> k;
    lvars words, k = false;
    if isstartstring('こんしゅう', words) then 0
    elseif isstartstring('らいしゅう', words) then 1
    elseif isstartstring('さらいしゅう', words) then 2
    elseif isstartstring('せんしゅう', words) then -1
    else false
    endif -> k;
enddefine;
define days_said(words) -> k;
    lvars words, k = false, n;
    if words = 'あした' then 1 elseif words = 'あさって' then 2
    elseif words = 'きのう' then -1 elseif words = 'おととい' then -2
    else
        for n from 1 to 10 do
            if words = lp_count_read(n, "nichi_days") <> 'ご' then n -> k endif;
            if words = lp_count_read(n, "shuukan") <> 'ご' then 7 * n -> k endif;
        endfor;
        k
    endif -> k;
enddefine;

[] -> bad;
lvars kinds_seen = [];
for n from 0 to 3000 do
    lvars mo, d, bw, words, off, day, ans, tw, wks, ds, len, prompt;
    lp_count_calendar_parts(n) -> (mo, d, bw, words, off);
    lp_count_calendar(n) -> (prompt, ans, day);
    if mo == 2 then 28 else lp_count_month_days(mo) endif -> len;
    named_day(words) -> tw; weeks_said(words) -> wks; days_said(words) -> ds;
    unless member(words, kinds_seen) then words :: kinds_seen -> kinds_seen endunless;
    unless day >= 1 and day <= len and d >= 1 and d <= len
           and bw >= 1 and bw <= 6 and hd(ans) = (day sys_>< '')
           and member(lp_count_read(day, "nichi"), ans) do
        bad <> [^n] -> bad
    endunless;
    if wks then
        ;;; the weekday named, never Sunday, in the week said
        unless tw and tw <= 6 and ((bw - 1 + day - d) mod 7 + 7) mod 7 + 1 == tw
               and ((day - (tw - 1)) - (d - (bw - 1))) == 7 * wks do
            bad <> [^n] -> bad
        endunless;
    elseif ds then
        unless day - d == ds do bad <> [^n] -> bad endunless;
    else
        bad <> [^n] -> bad;
    endif;
endfor;
check('every date sum is right, by the calendar', bad, []);
check_true('and many different things are asked', length(kinds_seen) >= 30);


;;; ------------------------------------------------------- hearing
check('four parts, one requirement each', lp_count_parts(),
      [numbers times dates lengths]);
check('a number by digits, with its counter, with commas',
      lp_count_digit_answers(1500, '円'), ['1,500円' '1500' '1500円' '1,500']);
check('shown with its counter, so a wrong answer reads 7つ',
      hd(lp_count_digit_answers(7, 'つ')), '7つ');
check('a time on the clock and in kanji',
      lp_count_time_answers(9, 30, false), ['9:30' '09:30' '9時30分' '9時半']);
check_true('a pm time also on the 24-hour clock',
           member('15:00', lp_count_time_answers(3, 0, "pm")) /== false);
check_true('and 12 am is 0:00',
           member('0:00', lp_count_time_answers(12, 0, "am")) /== false);
check('a date as month/day', lp_count_date_answers(4, 20),
      ['4/20' '04/20' '4月20日']);
check('every day of a leap year is a date to hear',
      length(hd(lp_count_hear_set("dates"))), 366);
check('a group per counter for numbers', length(lp_count_hear_set("numbers")), 10);
check('and for lengths', length(lp_count_hear_set("lengths")), 8);
lvars hs, hseen = [], he;
for hs from 0 to 6 do
    lp_count_hear_pick("numbers", hs) -> he;
    hseen <> [% he(1) %] -> hseen;
endfor;
check('seven seeds in a row, seven different things said',
      length(lp_count_uniq(hseen)), 7);
lvars ht, hbad = [];
for ht in lp_count_hear_texts() do
    unless isstring(ht) and datalength(ht) > 0 and ht(1) == 16:E3 then
        hbad <> [^ht] -> hbad
    endunless;
endfor;
check('everything said is kana', hbad, []);
;;; By topic, for practice without the course.
lvars tp, tg, tr, tbad = [];
for tp in lp_count_topics() do
    if lp_count_topic_reads(tp) == [] then tp :: tbad -> tbad endif;
    if lp_count_chart(tp) == [] then tp :: tbad -> tbad endif;
    for tg in lp_count_chart(tp) do
        for tr in tg(2) do
            unless isstring(tr(1)) and isstring(tr(2)) and tr(2)(1) == 16:E3
            and member(tr(2), lp_count_hear_texts()) and isboolean(tr(3)) then
                tr :: tbad -> tbad
            endunless
        endfor
    endfor
endfor;
check('every topic has questions and a chart, all of it recorded', tbad, []);
define chart_row(topic, shown) -> r;
    lvars topic, shown, r = false, g, x;
    for g in lp_count_chart(topic) do
        for x in g(2) do if x(1) = shown then x -> r; return endif endfor
    endfor;
enddefine;
check('300円 is marked as changed', chart_row("prices", '300円'),
      {'300円' 'さんびゃくえん' ^true});
check('200円 is not', chart_row("prices", '200円')(3), false);
check('4時 is よじ, and changed', chart_row("times", '4時'), {'4時' 'よじ' ^true});
check('the days of the week are on the date chart',
      chart_row("calendar", 'Friday')(2), 'きんようび');
lvars tpart, tgroups;
lp_count_topic_hears("prices") -> (tpart, tgroups);
check('listening to prices is prices and nothing else',
      {% tpart, length(tgroups), hd(hd(hd(tgroups)(1)(2) :: [])) /== [] %},
      {numbers 1 ^true});
lp_count_topic_hears("calendar") -> (tpart, );
check('working out a date is not heard', tpart, false);

check('full-width digits are digits', lp_count_fold('１，５００円'), '1,500円');
check('and a full-width time and date', lp_count_fold('９：３０ ４／２０'), '9:30 4/20');
check('kana is left alone', lp_count_fold('くじ'), 'くじ');

test_summary();
