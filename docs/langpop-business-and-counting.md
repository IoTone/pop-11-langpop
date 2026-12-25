# Business Japanese, and counting

**Plan, 2026-12-20. Steps 1–3 built 2026-12-21.** Decided 2026-12-20: business is a
fifth goal; Japanese only; the tester who tried conversation reviews the
counter table and the business phrases; hearing a number covers plain
numbers, times and dates, and all of them must be mastered.

**Background.** Two pieces of work, raised after a
native speaker tested the conversation goal: a goal for business
conversation, and the number system that every goal needs (counting,
dates, days of the week, lengths of time, "three weeks from now").
They are separate pieces of work and either can go first. Counting
helps more people, because it serves all five goals.

Every Japanese line below is a draft. As with `graph/ja/travel.pl`, none
of it ships until a native speaker has marked it.

---

## Part 1. Counting, dates and time

### What is missing

The words are already in `graph/ja/picks/n5.pl`: いち to まん, the seven
曜日, 分, 秒, 来月, 毎週. What is missing is how they combine, and that
is where learners go wrong:

| written | wrong guess | right | why |
|---|---|---|---|
| 3分 | さんふん | さんぷん | ふん becomes ぷん after 1, 3, 4, 6, 8, 10 |
| 6分 | ろくふん | ろっぷん | small っ |
| 4時 | よんじ | よじ | 4 is よ here |
| 9時 | きゅうじ | くじ | 9 is く here |
| 4月 / 7月 / 9月 | よんがつ… | しがつ / しちがつ / くがつ | |
| 1日 (the 1st) | いちにち | ついたち | dates 1–10, 14, 20 and 24 are old readings |
| 1日 (one day) | ついたち | いちにち | **a duration is not a date** |
| 20日 | にじゅうにち | はつか | |
| 2日間 | ににちかん | ふつかかん | |
| 4人 | よんにん | よにん | ひとり and ふたり are irregular too |
| 3階 | さんかい | さんがい | |
| 300 / 600 / 800 | さんひゃく… | さんびゃく / ろっぴゃく / はっぴゃく | prices |
| 3000 / 8000 | さんせん… | さんぜん / はっせん | prices |
| 10000 | じゅうせん | いちまん | numbers group by 万 |

The 1st (ついたち) against one day (いちにち) is a good exam question,
and at a hotel desk it matters.

### It is generated, not listed

A phrase list holds forty sentences, which is fine. A list of every date,
time and price is not. The plan:

- **A counter is an item; a number is not.** `counter(c_fun, '分', ...)`
  is learned and gets a mastery score. Each question about it picks a
  number.
- **The readings come from a rule plus a table of exceptions.** A Pop-11
  procedure, `lp_count_read(N, Counter)`, returns the reading or
  readings. Accept every common one: はっぷん and はちふん, しちにん and
  ななにん, じゅっぷん and じっぷん.
- **Numbers are chosen with the exceptions in mind.** About half the
  questions use a number the counter changes (3, 6, 8, 10 for 分; 1–10,
  14, 20 and 24 for dates). A number the student got wrong comes back,
  as a missed word does now.
- **The table can be tested in full.** Every (number, counter) pair up to
  the limit is checked against a reference table. The native reviewer
  checks the table, not a list of sentences.

### Counters, in two rounds

**Round 1, needed by travel, conversation and the N5 exam:**
つ (things), 人, 枚 (tickets), 円, 時, 分, 日 as a date, 日/日間 as a
length of time, 曜日 (and 月火水木金土日 alone, as on a sign: 定休日 水),
月 as the month, か月, 週間, 時間, 歳, 回, 番線.

**Round 2, mostly for travel:** 泊 (いっぱく, にはく, さんぱく: hotel
nights), 階, 本, 杯, 個, plus ごぜん/ごご, はん, and 〜から〜まで.

### Four kinds of question

1. **See it, choose the reading.** 3分 → さんぷん / さんふん / みっつふん.
   Kana choices, like the kana rung. Asks `read`.
2. **Hear it, type the number.** The voice says じゅうよっか; the student
   types 14. A price (せんごひゃくえん → 1500), a platform, a time
   (くじはん → 9:30). Answers in digits check the ear and nothing else,
   and are easy to mark. Asks `hear`. This one matters most: on a trip,
   the number you have to understand is the one somebody says.
3. **Work out the day.** "Today is Tuesday the 14th. さらいしゅうの
   きんようび is…" → 24. Also みっかご, にしゅうかんご, らいげつの
   ついたち. This covers dates in the future.
   It covers plain numbers and prices, times (9:30, ごご3じ) and dates
   (4/20), and lengths of time (3週間). **All of it must be mastered:**
   see Mastery below.
4. **Say it** (later, with the microphone): show 4月20日, the student
   says しがつはつか.

### Mastery

Hearing numbers is hard for every learner, so it is a requirement, not
an extra. Counting gets its own criterion on the ladder, with one part
for each kind of number: plain numbers and prices, times, dates, and
lengths of time. Each part must pass to finish the level, for every
goal, because no goal can do without numbers. It is measured on the
"hear it, type the number" questions, with a time limit like the other
criteria (the goal's extra time applies). A student who gets dates
right but not times still sees the times part as unfinished on
Progress, under its own name.

The first rung that needs it is N5; travel stops at N5, so a traveller
needs it too.

### Recordings

Kind 2 needs audio for numbers nobody wrote down. The set is limited
(every date, the hours at twelve minutes with and without ごぜん/ごご,
237 sample prices, the practice range for each counter): 1,109
recordings. Make them at deploy with Kokoro, as now, and don't commit
them. `audio.say` with `cached_only` already covers playback. If a
recording is missing, that question is left out; it does not fall back
to the browser voice.

### Which goals use it

All of them, unlike phrases: exam (N5 listening is full of times and
dates), travel (prices, platforms, nights, people), conversation (ages,
days, how long), business (appointments: らいしゅうのかようびの
さんじ). No goal hides counter items.

---

## Part 2. A business goal

### A fifth goal, not a phrase pack

`GOALS` becomes `[exam travel conversation reading business]`. What it
changes:

- **Which skills must pass:** both channels. Business cards and email are
  read; meetings and the phone are heard.
- **Time to answer:** 1.5×, as for conversation.
- **Its own phrase list,** `graph/ja/business.pl`, built like
  travel.pl. That means making the "phrase is for a trip" rule
  (`langpop.p` around line 1111) general: a phrase list says which goal
  it belongs to, and `lp_plan` keeps the phrases for the student's goal.
- **Register questions,** below. These are what make it more than a
  longer phrase list.

Japanese only. English business conversation needs no separate
culture of its own, and TOEIC already covers much of the language.

### Situations and draft phrases

Kana is the form the student is asked; the kanji form is shown beside it,
because a business learner will meet 申します and 頂戴 written down.

**名刺交換 — exchanging business cards**
- めいしをちょうだいいたします — 名刺を頂戴いたします — Thank you for your card (said when you take it)
- さくらしょうじのやまだともうします — さくら商事の山田と申します — I am Yamada, from Sakura Trading
- もうしわけありません、めいしをきらしておりまして — 申し訳ありません、名刺を切らしておりまして — I'm sorry, I've run out of cards
- おなまえはなんとおよみすればよろしいでしょうか — お名前は何とお読みすればよろしいでしょうか — How should I read your name?

**紹介 — introductions**
- はじめまして — How do you do
- よろしくおねがいいたします — 宜しくお願いいたします — I look forward to working with you
- こちらはぶちょうのたなかです — こちらは部長の田中です — This is Tanaka, our department head
- ほんじつはおじかんをいただき、ありがとうございます — 本日はお時間をいただき、ありがとうございます — Thank you for your time today

**挨拶 — greetings**
- いつもおせわになっております — いつもお世話になっております — Thank you for your continued support (how a call or email to a client opens)
- おつかれさまです — お疲れ様です — the greeting between colleagues
- しつれいします — 失礼します — said going into a room
- いらっしゃいませ — heard, not said: Welcome (to a customer)

**お客様と — with a customer**
- かしこまりました — Certainly
- しょうしょうおまちください — 少々お待ちください — One moment, please
- おまたせいたしました — お待たせいたしました — Sorry to keep you waiting
- おそれいりますが — 恐れ入りますが — I'm sorry to trouble you, but…
- もういちどおっしゃっていただけますか — もう一度おっしゃっていただけますか — Could you say that again?
- たなかはただいませきをはずしております — 田中はただいま席を外しております — Tanaka is away from his desk (on the phone)
- のちほどおりかえしおでんわいたします — 後ほど折り返しお電話いたします — I'll call you back shortly

**お礼 — thanks**
- まことにありがとうございます — 誠にありがとうございます — Thank you very much indeed
- せんじつはありがとうございました — 先日はありがとうございました — Thank you for the other day
- おいそがしいところありがとうございます — お忙しいところありがとうございます — Thank you for making time when you're busy
- たすかりました — 助かりました — That was a great help

**お別れ — leaving**
- しつれいいたします — 失礼いたします — Goodbye (formal; also how a phone call ends)
- おさきにしつれいします — お先に失礼します — I'm leaving before you (when leaving the office)
- おつかれさまでした — お疲れ様でした — the reply to the line above
- こんごともよろしくおねがいいたします — 今後ともよろしくお願いいたします — I look forward to continuing to work with you

About 30 phrases. Apologies (もうしわけございません) are already listed
under customers; they could be their own situation if the reviewer
wants.

### Register: what makes it business

Remembering the phrases is half of it. The other half is choosing the
right politeness for the person you're talking to. Two kinds of
question:

**Same meaning, three levels.** The prompt says who you're talking to
(a friend, a colleague, a customer) and gives three choices:

| meaning | casual | polite | business |
|---|---|---|---|
| thanks | ありがとう | ありがとうございます | まことにありがとうございます |
| sorry | ごめん | すみません | もうしわけございません |
| understood | わかった | わかりました | かしこまりました / しょうちいたしました |
| wait | ちょっとまって | すこしまってください | しょうしょうおまちください |
| I am X | X だよ | X です | X ともうします |

**About me, or about them.** Business Japanese uses humble verbs for
your own actions and respectful verbs for the customer's. Mixing them
up is the classic mistake:

| plain verb | about me (humble) | about the customer (respectful) |
|---|---|---|
| いる | おります | いらっしゃいます |
| いく / くる | まいります | いらっしゃいます |
| いう | もうします | おっしゃいます |
| する | いたします | なさいます |
| みる | はいけんします | ごらんになります |
| たべる | いただきます | めしあがります |
| しっている | ぞんじております | ごぞんじです |

Question: "To a customer, about yourself: I'll go tomorrow →
あしたまいります / あしたいらっしゃいます".

**Insiders and outsiders.** Speaking to a customer, your own boss gets
no さん: たなかはせきをはずしております, not たなかさんは. One
question, asked in both directions; it's a common mistake for people
new to business Japanese.

Data: `register(Id, Meaning, Level)` and `keigo(Id, Verb, humble|respectful)`
in business.pl. A register question requires the phrases it compares, so
it comes once they have been seen.

### Card etiquette is a note, not a question

Exchanging cards involves more than words: two hands, the card turned
so they can read it, read it before putting it away, keep it on the
table during the meeting, never write on it. This is shown as a short
note with the 名刺交換 situation (on Phrases and in the zine) and never
marked. Nobody should lose a level for not knowing which way to hold a
card.

---

## Order of work

1. **Counting engine:** `lp_count_read`, the exceptions table,
   exhaustive tests. No UI. *Reviewer: checks the table.*
   **Built 2026-12-20:** `count.p`, `tests/test_langpop_count.p` (207
   checks: a hand-typed reference table, then every number in each
   counter's range), and `tools/count-table.p`, which prints the table
   for review (`poplog basepop11 tools/count-table.p < /dev/null >
   count-table.md`). 16 counters: the plan's round 1, plus 年 and 日間.
   Not yet loaded by langpop.p; step 2 does that.
2. **Counting questions** 1 and 3 (see and choose, work out the day),
   on Learn. Round 1 counters.
   **Built 2026-12-21:** `graph/ja/counting.pl` makes each counter an
   item of kind `counter` at N5 (a length after its point in time: 時間
   after 時, 日間 after 日), plus `c_calendar` for the date sum, after
   the dates, days and weeks. A counter question shows 3分 and four
   readings; the three wrong ones are the mistakes `lp_count_wrong`
   expects (the plain number plus the counter, よん/し/よ, a misplaced
   っ or ぷ, the date for the length, and for prices さんひゃく, はちせん
   and the 万 slip). 📅 and ⏳ say whether a 日 is a date or a length.
   Prices are round. The date sum gives today in numbers and the day in
   words, and takes the answer in digits, full-width digits or kana; it
   is checked against calendar weeks for 3,001 seeds. After an answer
   the reading is said with the device's voice (`say` on the answer
   reply), since counters have no recordings yet. Progress shows
   nothing new: counters get a criterion in step 3, and Progress
   names criteria.
3. **Number recordings at deploy**, then question 2 (hear and type:
   numbers, times, dates, lengths of time) and the counting criterion
   on the ladder. The server needs an answer box that takes digits, a
   time and a date.
   **Built 2026-12-21:** four items heard and never read,
   `c_hear_numbers`, `c_hear_times`, `c_hear_dates` and `c_hear_lengths`,
   each after the counters it draws on, and each the whole of one N5
   requirement, `counting(numbers)` and so on (six seconds, not four:
   a time takes longer to type than a word). Progress shows them as
   "hearing numbers and prices", "hearing the time", "hearing a date"
   and "hearing how long something takes". No goal sets them aside: a
   reading goal still gets the listening slot, holding these four
   only. What is said is a fixed list in `count.p`, 1,109 things: the
   practice range for each count and length, 237 round prices, every
   hour at twelve minutes plus ごぜん/ごご, and every date of a leap
   year. `--audio n5` records the list (named `count`, keyed by text) and
   the cleaner keeps it. A question takes one whose recording is on disk
   and otherwise is not asked. Answers: 1500, 1,500, 1500円; 9:30,
   09:30, 9時30分, 9時半, and a pm time on the 24-hour clock; 4/20,
   04/20, 4月20日. Full-width digits, colon, slash and comma count as
   their ASCII selves, and a wrong number is never a typing slip. After
   the answer the reading is shown, taken from the recording's sidecar
   so it is never sent with the question. The server's answer box
   already takes all of these; Learn gained one line, "What was said:".
   **Added 2026-12-22, practice by topic at any level.** Counting starts
   in the course at N5, after hiragana, which is too late for somebody
   moving to Japan. "Choose a situation" on Phrases now offers six topics
   (things and people, prices, times, dates, lengths, weekdays and date
   sums). Each has a chart (kana, romaji, ★ where the rule bends, a
   recording) and unscored rounds of ten, by ear or by eye. Listening
   needs no kana; reading shows romaji beside the kana. Protocol:
   `langpop/numbers`, `numbers.chart`, `numbers.start`, then
   `phrases.next`. The charts add 47 recordings: 1,156 in all.
4. **Business goal:** the fifth goal, phrase lists tied to a goal, and
   business.pl. *Reviewer: checks the phrases.*
   **Built 2026-12-23, hidden:** `graph/ja/business.pl` holds the 27
   phrases, each marked `draft` or `ok`. A draft is not in the graph at
   all. Marking a line `ok` makes it a phrase, and the goal is offered to
   learners of Japanese once four are. `LANGPOP_DRAFTS=1` loads the
   drafts, for reviewing. `phrase_goal/2` ties a phrase to its goal, and
   wrong answers come from the same goal; `near_phrase/2` keeps two
   phrases that could both be right out of one question. The usual kanji
   is shown after the answer. The server's part (goal picker, an "At
   work" group on Phrases, ja/es text) is built with it.
5. **Register, keigo and insider/outsider questions**; the card note.
   **Built 2026-12-26, hidden:** a new kind of item, `manner`, in
   `graph/ja/business.pl`: 14 items and 33 questions in three sets
   (`politeness`, `humble`, `insiders`), each marked `draft` or `ok`.
   Every question and its wrong answers are written out, in place of the
   `register/3` and `keigo/3` tables planned above, so the reviewer reads
   what a learner will see (`docs/business-phrases-review.md`, P1 to
   P33). They are asked in rounds on Phrases and, for the business goal,
   in the course after the phrases. The reason is shown after the answer.
   The card note is on Phrases, and is page 6 of the zine
   for the business goal.
6. **Server:** the goal picker, Phrases situations, Progress names,
   gettext ja/es, the zine pages.
7. Round 2 counters.
   **Built 2026-12-26:** 個, 本, 杯, 階 and 泊, at N5 like the others, on
   Learn and in the topics. 階 is read only, because いっかい is also
   "once". 41 more recordings: 1,197 in all. *Reviewer: checks them with
   the counter table.*

Steps 1–3 and 4–5 don't depend on each other.

## Decided

1. Business is a fifth goal.
2. Japanese only.
3. The tester who tried conversation reviews both the counter table and
   the business phrases.
4. Hearing a number covers plain numbers, times and dates, and must be
   mastered (see Mastery).
