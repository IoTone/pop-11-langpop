% graph/ja/counting.pl -- counters, and working out a date.
%
% A COUNTER IS AN ITEM AND A NUMBER IS NOT.  3分 and 6分 are one thing to
% learn -- how 分 joins a number -- asked with a different number each
% time.  The readings are not here: count.p makes them from a rule and a
% table of exceptions, and tests every number in each counter's range.
% This file says which counters a student learns, at which rung, and in
% what order.  See docs/langpop-business-and-counting.md, Part 1.
%
% Kind `counter`, asked on `read` for now: 3分 shown, four readings to
% choose from.  Hearing a number and typing it is the plan's step 3, and
% waits for the recordings.
%
% N5, for every goal: the N5 exam asks times and dates, and a trip is
% prices, platforms and nights.  Travel's ladder stops at N5, so a
% traveller meets them.
%
% The hiragana form is the counter on its own (ふん), which is what a
% card shows; the item is never spoken as it, because it is never said
% alone.
%
% NOT REVIEWED by a native speaker at the time of writing: the table is
% what tools/count-table.p prints.

item(Id, counter, ja, n5, own(counting)) :- counts(Id, _, _, _).
counter(Id, Name) :- counts(Id, Name, _, _).
form(Id, hiragana, Kana) :- counts(Id, _, Kana, _).
gloss(Id, en, En) :- counts(Id, _, _, En).
requires(Id, hiragana_all) :- counts(Id, _, _, _).

% counts(Id, Counter in count.p, Kana, GlossEn).
counts(c_tsu,        tsu,        'つ',        'counting things: ひとつ, ふたつ').
counts(c_nin,        nin,        'にん',      'counting people: 人').
counts(c_mai,        mai,        'まい',      'counting tickets and sheets: 枚').
counts(c_en,         en,         'えん',      'prices in yen: 円').
counts(c_ji,         ji,         'じ',        'the hour: 時').
counts(c_fun,        fun,        'ふん',      'minutes: 分').
counts(c_nichi,      nichi,      'にち',      'the date: 日').
counts(c_gatsu,      gatsu,      'がつ',      'the month: 月').
counts(c_jikan,      jikan,      'じかん',    'hours, how long: 時間').
counts(c_nichi_days, nichi_days, 'にち',      'days, how long: 日').
counts(c_nichikan,   nichikan,   'にちかん',  'days, how long: 日間').
counts(c_shuukan,    shuukan,    'しゅうかん', 'weeks: 週間').
counts(c_kagetsu,    kagetsu,    'かげつ',    'months, how long: か月').
counts(c_nen,        nen,        'ねん',      'years: 年').
counts(c_sai,        sai,        'さい',      'age: 歳').
counts(c_kai,        kai,        'かい',      'how many times: 回').
counts(c_bansen,     bansen,     'ばんせん',  'train platforms: 番線').
counts(c_ko,         ko,         'こ',        'counting small things: 個').
counts(c_hon,        hon,        'ほん',      'bottles and long things: 本').
counts(c_hai,        hai,        'はい',      'cups and glasses: 杯').
counts(c_floor,      floor,      'かい',      'floors of a building: 階').
counts(c_haku,       haku,       'はく',      'nights at a hotel: 泊').

% A length is learned after the point in time it is counted in: 3時間
% after 3時, three days after the 3rd, months after the month.
requires(c_jikan, c_ji).
requires(c_ko, c_tsu).
requires(c_haku, c_nichi_days).
requires(c_nichi_days, c_nichi).
requires(c_nichikan, c_nichi_days).
requires(c_kagetsu, c_gatsu).

% WORKING OUT A DATE.  "Today is Tuesday the 14th; what is the Friday
% after next?"  The words for time relative to today -- あした,
% らいしゅう, さらいしゅう, みっかご, にしゅうかんご -- asked as a sum
% whose answer is typed as a number.  After the dates, the days and the
% weeks, because its questions use all three.
item(c_calendar, counter, ja, n5, own(counting)).
counter(c_calendar, calendar).
form(c_calendar, hiragana, 'なんにち').
gloss(c_calendar, en, 'working out a date: next Friday, in three days').
requires(c_calendar, c_nichi).
requires(c_calendar, c_nichi_days).
requires(c_calendar, c_shuukan).

% HEARING A NUMBER.  A number is played and typed: in digits, as a time
% (9:30) or as a date (4/20).  Four items, one per part, and each is the
% whole of one requirement on the N5 rung (ladder.pl, counting/1): a
% student cannot finish N5 without catching numbers, times, dates and
% lengths of time by ear, whatever their goal -- the owner's decision,
% 2026-12-20.  What each one says is written out in count.p, and the
% deploy records it all (--audio n5).
%
% Heard only, so they come after the counters they draw on are read:
% the ear is asked about what the eye already knows.
item(Id, counter, ja, n5, own(counting)) :- hears(Id, _, _, _).
counter(Id, Name) :- hears(Id, Name, _, _).
form(Id, hiragana, Kana) :- hears(Id, _, Kana, _).
gloss(Id, en, En) :- hears(Id, _, _, En).

% hears(Id, Counter, Kana, GlossEn)
hears(c_hear_numbers, hear_numbers, 'かず',     'hearing numbers and prices').
hears(c_hear_times,   hear_times,   'じこく',   'hearing the time').
hears(c_hear_dates,   hear_dates,   'ひづけ',   'hearing a date').
hears(c_hear_lengths, hear_lengths, 'きかん',   'hearing how long').

requires(c_hear_numbers, c_en).
requires(c_hear_numbers, c_nin).
requires(c_hear_numbers, c_tsu).
requires(c_hear_times,   c_ji).
requires(c_hear_times,   c_fun).
requires(c_hear_dates,   c_gatsu).
requires(c_hear_dates,   c_nichi).
requires(c_hear_lengths, c_jikan).
requires(c_hear_lengths, c_nichi_days).
requires(c_hear_lengths, c_shuukan).

criterion_item(counting(numbers), c_hear_numbers).
criterion_item(counting(times),   c_hear_times).
criterion_item(counting(dates),   c_hear_dates).
criterion_item(counting(lengths), c_hear_lengths).
