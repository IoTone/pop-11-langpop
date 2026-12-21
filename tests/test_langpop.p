;;; tests/test_langpop.p -- suite for langpop (Proposal A).
;;;
;;;     poplog basepop11 tests/test_langpop.p </dev/null
;;;
;;; Three things are worth testing here and the rest follows from them:
;;; the graph is sound, the prerequisite order is actually enforced, and
;;; the evidence tiers mean what the design says they mean.

uses poptest;
uses utf8;

vars langpop_lib = true;                ;;; no session, just the procedures
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../langpop.p');

find_dir() -> langpop_dir;
lp_load();
lp_index();

"student" -> lp_user;
"ja" -> lp_lang;
"preschool" -> lp_level;

;;; ------------------------------------------------------------- the graph
check_true('graph loaded', length(lp_items) > 150);
check('kana are graphemes', lp_kind("hi_a"), "grapheme");
check('kana are pre-school', lp_ilevel("hi_ka"), "preschool");
check('starter words are words', lp_kind("w_neko"), "word");
check('patterns are patterns', lp_kind("p_ni_ikimasu"), "pattern");
check('traps are English', lp_ilang("t_mansion"), "en");
check('contrasts are sounds', lp_kind("s_r_l"), "sound");

;;; THE A1 LIST, AND THE ONE THING A LEARNER CANNOT RECOVER FROM.  A
;;; question about an English word offers its English gloss against its
;;; Japanese one, so two items whose JAPANESE gloss is the same word are
;;; two items a learner has been given no way to tell apart -- and it is
;;; the kind of thing that only appears when a hundred-word list becomes
;;; a five-hundred-word one.  Three collided when it did: 店 for `shop`
;;; and `store`, 時間 for `time` and `hour`, 高い for `expensive` and
;;; `high`.  Not a graph violation, because two Japanese words may
;;; share an English gloss; a claim about this file, checked
;;; here because graph/en/a1.pl makes it.
lvars enja = newproperty([], 1024, false, "perm"), clash = [], ii, gg;
for ii in lp_items do
    nextunless(lp_ilang(ii) == "en" and lp_kind(ii) == "word");
    lp_gloss_of(ii, "ja") -> gg;
    nextunless(gg);
    if enja(gg) then clash <> [^gg] -> clash else ii -> enja(gg) endif;
endfor;
check('no two English words share a Japanese gloss', clash, []);

;;; AND NOT THE SAME SPELLING EITHER, which is the same error one field
;;; over and was not checked.  'service' and 'excited' were written into
;;; graph/en/a2.pl as vocabulary while graph/en/items.pl already held
;;; both as katakana traps -- two items of one kind presenting one
;;; English word, which no question could tell apart.  Only `excited`
;;; tripped the check above, and only because the two Japanese glosses
;;; happened to agree; `service` went through clean.
;;;
;;; SAME KIND, because across kinds it is deliberate: m_rice drills
;;; rice/lice as a written confusion and e_rice teaches the word, and
;;; eight pairs do that on purpose.
lvars enform = newproperty([], 2048, false, "perm"), fclash = [], ff;
for ii in lp_items do
    nextunless(lp_ilang(ii) == "en");
    lp_form_of(ii, "latin") -> ff;
    nextunless(ff);
    ;;; sys_>< first: lp_form_of hands back a WORD, and <> on a word is
    ;;; ILLEGAL ARGUMENTS FOR <>, which is this project's oldest trap.
    ;;;
    ;;; And consword at the end, which is the trap one layer down.  A
    ;;; property made by newproperty compares its keys with == , so two
    ;;; equal STRINGS are two different keys: this test built a fresh
    ;;; string every iteration, every lookup missed, and the check could
    ;;; not have failed if every English word in the graph had been
    ;;; spelled `service`.  Words are interned, so equal words are the
    ;;; same word -- import.p learned this about its own lookup tables
    ;;; and the lesson did not reach here.
    consword((ff sys_>< '') <> '/' <> (lp_kind(ii) sys_>< '')) -> ff;
    if enform(ff) then fclash <> [^ff] -> fclash else ii -> enform(ff) endif;
endfor;
check('no two English items of one kind share a spelling', fclash, []);

;;; AND THE CHECK ABOVE CAN FAIL, which is not a tautology: the version
;;; of it that stood here for two weeks could not.  One lookup of a key
;;; the loop has certainly stored is the whole fixture.
check('a spelling already stored is found again, so that check could '
      <> 'have failed',
      enform(consword('people/word')), "e_people");

check('ja ladder', lp_levels("ja"), [preschool n5 n4 n3 n2 n1]);
check('en ladder', lp_levels("en"), [preschool a1 a2 b1 b2 c1]);

;;; Forms are derived from one table, so the glyph exists exactly once.
check('hiragana form', lp_form_of("hi_a", "hiragana") sys_>< '', 'あ');
check('katakana form', lp_form_of("ka_a", "katakana") sys_>< '', 'ア');
check('romaji form', lp_form_of("hi_shi", "romaji"), "shi");
check('one character, three bytes',
      utf8_length(lp_form_of("hi_a", "hiragana") sys_>< ''), 1);
check('kanji-free starter word',
      lp_form_of("w_gakkou", "hiragana") sys_>< '', 'がっこう');

;;; Confusables are stated once and read both ways.
check_true('confusable forwards',
           member("hi_o", [% lvars p; for p in lp_confs("hi_a") do hd(p) endfor %]));
check_true('confusable backwards',
           member("hi_a", [% lvars p; for p in lp_confs("hi_o") do hd(p) endfor %]));
check('diagnoses the usual mistake', lp_mistook("hi_a", 'o'), "hi_o");
check_false('does not invent a mistake', lp_mistook("hi_a", 'zzz'));


;;; --------------------------------------------------- the voiced kana
;;; These exist because --audit found that skill(dakuten) could not be
;;; met: it required one item, hi_ka, and the table held base kana only,
;;; so passing it demonstrated reading か -- which says nothing whatever
;;; about か/が.  The criterion named a contrast the graph did not hold.

;;; Generated from the base codepoint, so a glyph cannot be subtly wrong:
;;; dakuten is +1 and handakuten is +2.
check('dakuten is the base plus one',
      lp_form_of("hi_ga", "hiragana") sys_>< '', 'が');
check('handakuten is the base plus two',
      lp_form_of("hi_pa", "hiragana") sys_>< '', 'ぱ');
check('and katakana is still plus 0x60',
      lp_form_of("ka_ga", "katakana") sys_>< '', 'ガ');
check('ふ voices to ぶ, not to ふ゛',
      lp_form_of("hi_bu", "hiragana") sys_>< '', 'ぶ');
check('one character, three bytes',
      utf8_length(lp_form_of("hi_pe", "hiragana") sys_>< ''), 1);

;;; 23 per script: the 20 dakuten less ぢ and づ, plus 5 handakuten, so
;;; 46 base hiragana become 69.  Counted off the glyphs rather than the
;;; ids, because the ids are what the generator could get wrong.
check('69 hiragana, one glyph each',
      length([% lvars i; for i in lp_items do
                  ;;; by the id, because a kanji has a hiragana READING
                  ;;; and 28 of the imported ones are a single character
                  ;;; -- 日 is ひ, which is not a kana item
                  if issubstring('hi_', i sys_>< '') == 1
                  and utf8_length(lp_form_of(i, "hiragana") sys_>< '') == 1
                  then i endif endfor %]), 69);
check_true('every one of the 23 voiced hiragana is there',
           [% lvars r; for r in [ga gi gu ge go za ji zu ze zo da de do
                                 ba bi bu be bo pa pi pu pe po] do
                  unless lp_kind(consword('hi_' <> (r sys_>< '')))
                  then r endunless endfor %] == []);

;;; ぢ and づ are deliberately absent: they are not a third and fourth
;;; sound but alternative spellings of じ and ず, and Hepburn spells each
;;; pair identically BECAUSE they are the same sound.  Had they been
;;; included, the katakana-after-hiragana rule -- which joins on the
;;; romaji -- would have made ジ require ぢ.
check_false('there is no separate di', lp_kind("hi_di"));
check_false('nor du', lp_kind("hi_du"));
check('so the romaji ji belongs to exactly one kana',
      length([% lvars i; for i in lp_items do
                  if lp_form_of(i, "hiragana")
                  and lp_form_of(i, "romaji") == "ji" then i endif
              endfor %]), 1);

;;; が after か, and nothing else new.  One mark is one thing to notice.
check_true('a voiced kana requires its base',
           member("hi_ka", lp_edges_of("hi_ga")));
check_true('and ぱ requires は', member("hi_ha", lp_edges_of("hi_pa")));
check_true('katakana still requires its hiragana',
           member("hi_ga", lp_edges_of("ka_ga")));
check_true('and its own base, in its own script',
           member("ka_ka", lp_edges_of("ka_ga")));

;;; The pair is confusable, because one mark apart is exactly how a
;;; beginner misreads it: か for が is the mark going unseen, not a guess.
;;; So it is diagnosed as `near` rather than `wrong`.
check('typing ka for が is the declared confusion',
      lp_mistook("hi_ga", 'ka'), "hi_ka");
check('and the other way round', lp_mistook("hi_ka", 'ga'), "hi_ga");
check('は is confused with ぱ as well as ば',
      lp_mistook("hi_pa", 'ha'), "hi_ha");
check_true('the mark is named in the reason',
           [% lvars p; for p in lp_confs("hi_ga") do
                  if hd(p) == "hi_ka" then lp_term_str(hd(tl(p))) endif
              endfor %] = ['mark(dakuten)']);

;;; And it can be asked, which is the whole point.
lvars (vsh, vpr, vans, vopt) = lp_question("hi_ga", lp_primary("hi_ga"));
check('が can be asked by typing', vsh, "type");
check('the prompt is the glyph', vpr sys_>< '', 'が');
check_true('and ga is accepted', member('ga', vans));

;;; The aggregates fan out by rule, so the voiced kana joined them with
;;; no edit.  Which matters: がっこう needs が, and until now the starter
;;; words required a hiragana_all that did not contain it.
check_true('hiragana_all now covers が',
           member("hi_ga", lp_edges_of("hiragana_all")));
check_true('and katakana_all covers ガ',
           member("ka_ga", lp_edges_of("katakana_all")));

;;; --------------------------------------------------- prerequisite order
;;; Nothing is ready except the five vowels, because every other hiragana
;;; requires all five and every katakana requires its hiragana.
check('only the vowels are ready at the start',
      sort([% lvars i; for i in lp_plan() do i endfor %]),
      [hi_a hi_e hi_i hi_o hi_u]);

define mark_known(item);
    MASTERY -> lp_beliefs(lp_bkey(lp_user, item, lp_primary(item)));
enddefine;

mark_known("hi_a"); mark_known("hi_i"); mark_known("hi_u");
mark_known("hi_e"); mark_known("hi_o");

lvars plan2 = lp_plan();
check_true('katakana vowels unlock with their hiragana', member("ka_a", plan2));
check_true('consonant hiragana unlock after the vowel row', member("hi_ka", plan2));
check_false('a word does not unlock before the whole syllabary',
            member("w_neko", plan2));
check_false('katakana ka waits for hiragana ka', member("ka_ka", plan2));

;;; ------------------------------------------------------------ roll-ups
;;; hiragana_all has no probe, so no answer can ever raise its own
;;; belief to MASTERY and no indirect tier reaches that high by design.
;;; Its gloss is "reads every hiragana at speed", so that, literally, is
;;; what mastering it means: it is mastered exactly when everything it
;;; requires is.  Before this rule existed the first long oracle run
;;; showed the consequence: every kana mastered, hiragana_all still
;;; unknown, and all 50 starter words locked for ever.
"rollup" -> lp_user;

check_true('hiragana_all is a roll-up: a skill with no probe',
           lp_kind("hiragana_all") == "skill"
           and not(lp_probe_of("hiragana_all")));
check_false('unmastered while its kana are', lp_mastered("hiragana_all"));

lvars ri;
for ri in lp_edges_of("hiragana_all") do mark_known(ri) endfor;
check_true('mastered through its parts, with its own belief untouched',
           lp_mastered("hiragana_all"));
check('whose own belief IS untouched',
      lp_bel("hiragana_all", lp_primary("hiragana_all")), 0.0);
check_false('katakana_all stays shut on the same evidence',
            lp_mastered("katakana_all"));

;;; PHRASES FOR A TRIP are in the plan of a student whose goal is travel
;;; and of nobody else, and at the front of it.  Here, where the whole
;;; graph is loaded and every hiragana has just been read.
lvars ph_i, ph_plan;
lp_goals_reset();
[% for ph_i in lp_plan() do if lp_kind(ph_i) == "phrase" then ph_i endif endfor %]
    -> ph_plan;
check('an exam student is offered no phrase', ph_plan, []);
check_true('and has the words',
           member("w_neko", [% for ph_i in lp_plan() do ph_i endfor %]));
lp_goal_set("conversation").erase;
check('nor is a talker',
      [% for ph_i in lp_plan() do if lp_kind(ph_i) == "phrase" then ph_i endif endfor %],
      []);
lp_goal_set("travel").erase;
lp_plan() -> ph_plan;
check('a traveller is, first', lp_kind(hd(ph_plan)), "phrase");
check('the sixty-two that need no katakana',
      length([% for ph_i in ph_plan do
                    if lp_kind(ph_i) == "phrase" then ph_i endif endfor %]), 62);
check_false('a loanword waits for it', member("t_toire", ph_plan));
check_true('with the words after', member("w_neko", ph_plan));
check('the first thing asked is a phrase', lp_kind(lp_choose(ph_plan)), "phrase");
lp_goals_reset();

;;; COUNTERS (graph/ja/counting.pl, count.p): at N5, for every goal, once
;;; the hiragana are read -- which they are here.  A length waits for the
;;; point in time it counts in: 3時間 after 3時.
"n5" -> lp_level;
lvars cn_plan = lp_plan(), cn_i, cn_sh, cn_p, cn_a, cn_o;
check_true('the counters are in an N5 plan', member("c_fun", cn_plan) and member("c_ji", cn_plan));
check_false('hours, how long, wait for the hour', member("c_jikan", cn_plan));
check_false('and the date sum for the dates', member("c_calendar", cn_plan));
lp_goal_set("travel").erase;
check_true('a traveller has them too', member("c_en", lp_plan()) and true);
lp_goals_reset();
check('a counter is read', lp_channels("c_fun"), [read]);
check('it is fun in count.p', lp_counts("c_fun"), "fun");

;;; Four readings, one of them the reading of the number shown.
define cn_number(prompt) -> n;
    lvars prompt, n = 0, i, ch;
    for i from 1 to datalength(prompt) do
        prompt(i) -> ch;
        if ch >= `0` and ch <= `9` then n * 10 + ch - `0` -> n endif;
    endfor;
enddefine;
for cn_i in [c_fun c_ji c_nichi c_nichi_days c_tsu c_nin c_en c_gatsu c_shuukan] do
    lp_question(cn_i, "read") -> (cn_sh, cn_p, cn_a, cn_o);
    check(cn_i sys_>< ' is a choice of four', [% cn_sh, length(cn_o) %], [pick 4]);
    check(cn_i sys_>< ': the key is its reading',
          cn_o(strnumber(hd(cn_a))), lp_count_read(cn_number(cn_p), lp_counts(cn_i)));
    check(cn_i sys_>< ': the others are wrong',
          [% lvars o; for o in cn_o do
                 if lp_count_ok(cn_number(cn_p), lp_counts(cn_i), o) then o endif
             endfor %],
          [% cn_o(strnumber(hd(cn_a))) %]);
endfor;
lp_question("c_fun", "read") -> (cn_sh, cn_p, , );
check('worked out twice, the same question', [% lp_question("c_fun", "read") %](2), cn_p);
lp_question("c_nichi", "read") -> (, cn_p, , );
check_true('a date says it is a date', isstartstring('📅', cn_p));
lp_question("c_nichi_days", "read") -> (, cn_p, , );
check_true('a length says it is a length', isstartstring('⏳', cn_p));
check('the task line says what to do',
      lp_task_line("c_fun", "read", "pick", '3分'),
      'READING.  How is this said?  Type its number.');

lp_question("c_calendar", "read") -> (cn_sh, cn_p, cn_a, cn_o);
check('the date sum is typed', cn_sh, "type");
check_true('it says what today is', isstartstring('きょう：', cn_p));
check_true('and takes the day as digits', isnumber(strnumber(hd(cn_a))));
check_true('or in kana', member(lp_count_read(strnumber(hd(cn_a)), "nichi"), cn_a));
check('its task line', lp_task_line("c_calendar", "read", "type", cn_p),
      'DATES.  Work out the date.  Type the day of the month as a number.');
check('a counter has as many questions as numbers', lp_probe_breadth("c_fun"), 59);
check('after a date sum, the day is said in kana',
      lp_count_said("c_calendar", cn_sh, cn_a, cn_o, cn_p),
      lp_count_read(strnumber(hd(cn_a)), "nichi"));
lp_question("c_fun", "read") -> (cn_sh, cn_p, cn_a, cn_o);
check('after a reading, the right reading is said',
      lp_count_said("c_fun", cn_sh, cn_a, cn_o, cn_p), lp_count_read(cn_number(cn_p), "fun"));
check_false('anything else has its own audio', lp_count_said("hi_a", "type", ['a'], [], 'あ'));
"preschool" -> lp_level;

;;; A probe-carrying skill is NOT a roll-up: mora_count must still be
;;; answered, not aggregated -- its requires are teaching order.
for ri in lp_edges_of("mora_count") do mark_known(ri) endfor;
check_false('a skill with a probe is not mastered through its parts',
            lp_mastered("mora_count"));

;;; And the door the roll-up was holding opens: with every hiragana
;;; mastered the starter words become ready.
check_true('the starter words unlock', member("w_neko", lp_plan()));

;;; A query inside a query: lp_rollup_mastered builds its caches with
;;; lp_ask while plan/3 is mid-collection, so lp_ask must keep each
;;; query's basket separate or the outer answers are thrown away.
false -> lp_edges_ready;
false -> lp_probes_ready;
check_true('the plan survives a nested query building the caches',
           member("w_neko", lp_plan()));

;;; -------------------------------------------- the spelling the corpus uses
;;; starter_kanji/2: 行く for w_iku.  Three claims, in rising order of
;;; consequence: the spelling is NOT a form (nothing that shows forms may
;;; show it), the kana question stands while any character is unmet, and
;;; the prompt becomes the spelling exactly when the student has mastered
;;; every character in it -- the conjunction, asked per student.
"skanji" -> lp_user;

check('the spelling is declared', lp_skanjis("w_iku") sys_>< '', '行く');
check_false('but it is not a form', lp_form_of("w_iku", "kanji"));
check_false('so the word face is still the kana',
            lp_any_form("w_iku") sys_>< '' = '行く');

lvars (ksh, kpr, kans, ) = lp_question("w_iku", lp_primary("w_iku"));
check('a fresh student is asked the kana', kpr sys_>< '', 'いく');

if lp_ilang("k_884c") then
    mark_known("k_884c");
    lp_question("w_iku", lp_primary("w_iku")) -> (ksh, kpr, kans, );
    check('with 行 mastered the prompt is the spelling', kpr sys_>< '', '行く');
    check_true('the kana answer it', member('いく', kans));
    check_true('and so does the romaji', member('iku', kans));

    ;;; Two characters is a conjunction, not a first match.
    mark_known("k_5b66");            ;;; 学, but not yet 校
    lp_question("w_gakkou", lp_primary("w_gakkou")) -> (ksh, kpr, kans, );
    check('half of 学校 mastered is still the kana', kpr sys_>< '', 'がっこう');
    mark_known("k_6821");
    lp_question("w_gakkou", lp_primary("w_gakkou")) -> (ksh, kpr, kans, );
    check('all of it mastered is the spelling', kpr sys_>< '', '学校');
else
    printf(';;; imported content not built -- the spelling upgrade not checked\n');
endif;

;;; ---------------------------------------------------- tier 5: a machine
;;; A verdict from a model: the student spoke, something measured it, and
;;; nobody listened.  Above an inference, because what was observed IS
;;; the item; below a human check, because a confident model is still a
;;; model.
"machine" -> lp_user;
check_true('MACHINE_CAP sits between INFERRED_CAP and TIER2_CAP',
           INFERRED_CAP < MACHINE_CAP and MACHINE_CAP < TIER2_CAP);
check_true('and so below mastery, leaving one check to tip it over',
           MACHINE_CAP < MASTERY);

lvars k;
for k from 1 to 12 do
    lp_record("w_neko", "speak", 5, "right", 900);
endfor;
check_true('twelve machine verdicts do not reach mastery',
           not(lp_mastered_on("w_neko", "speak")));
check_true('and stop at the cap', lp_bel("w_neko", "speak") <= MACHINE_CAP);

;;; `near` from a scorer is not a near miss on spelling -- it is the
;;; confidence floor, the verdict that says `I could not tell`, and it
;;; must move the belief in neither direction.
lvars held = lp_bel("w_neko", "speak");
lp_record("w_neko", "speak", 5, "near", 900);
check('I could not tell moves nothing', lp_bel("w_neko", "speak"), held);
lp_record("w_neko", "speak", 5, "wrong", 900);
check_true('a wrong one does', lp_bel("w_neko", "speak") < held);

;;; And one human check on top of a capped belief is what tips it over,
;;; which is the whole argument for the cap.
"machine2" -> lp_user;
for k from 1 to 12 do
    lp_record("w_neko", "speak", 5, "right", 900);
endfor;
lp_record("w_neko", "speak", 1, "right", 900);
check_true('a teacher\'s ear certifies what the model could not',
           lp_mastered_on("w_neko", "speak"));

;;; ------------------------------------------------------- evidence tiers
"drill" -> lp_user;                      ;;; a clean overlay for the arithmetic

lp_record("hi_ka", "read", 1, "right", 500);
lp_record("hi_ka", "read", 1, "right", 500);
check_false('two verified answers are not enough', lp_mastered("hi_ka"));
lp_record("hi_ka", "read", 1, "right", 500);
check_true('three verified answers master an item', lp_mastered("hi_ka"));

check_true('a wrong answer costs more than a right one gains',
           lp_bel("hi_ka", "read") > 0.8
           and (lp_record("hi_ka", "read", 1, "wrong", 500),
                lp_bel("hi_ka", "read") < 0.4));

;;; Tier 3 is compliance: "I did it".  Twenty of them must not add up to
;;; knowing something, and this is the test that says so.
"tier3" -> lp_user;
lvars n;
for n from 1 to 20 do lp_record("s_r_l", "hear", 3, "right", 0) endfor;
check_true('compliance stays below its cap', lp_bel("s_r_l", "hear") <= 0.50);
check_false('compliance never reaches mastery', lp_mastered("s_r_l"));

;;; Tier 2 is a reported result.  It may carry an item to just below
;;; mastery, so one verified check is always what settles it.
"tier2" -> lp_user;
for n from 1 to 20 do lp_record("s_r_l", "hear", 2, "right", 0) endfor;
check_true('a reported result gets close', lp_bel("s_r_l", "hear") > 0.70);
check_false('but not to mastery on its own', lp_mastered("s_r_l"));
check_true('one verified answer then settles it',
           (lp_record("s_r_l", "hear", 1, "right", 500),
            lp_mastered("s_r_l")));

;;; ----------------------------------------------------------- outcomes
;;; A boolean threw away the most useful thing a wrong answer carries.
;;; Freezing is not the same as guessing wrong, and guessing the partner
;;; of a declared confusable pair is not the same as either.
"outcomes" -> lp_user;

lp_record("hi_ya", "read", 1, "right", 400);
lvars b_right = lp_bel("hi_ya", "read");
lp_record("hi_yu", "read", 1, "near", 400);
lvars b_near = lp_bel("hi_yu", "read");
lp_record("hi_yo", "read", 1, "wrong", 400);
lvars b_wrong = lp_bel("hi_yo", "read");
lp_record("hi_ra", "read", 1, "skip", 400);
lvars b_skip = lp_bel("hi_ra", "read");

check_true('right raises the belief', b_right > 0.0);
check('a near miss on an unknown item cannot raise it either', b_near, 0.0);

;;; From a belief that is already up, the four separate properly.
lvars x;
for x in [hi_re hi_ro hi_wa] do
    lp_record(x, "read", 1, "right", 400);
    lp_record(x, "read", 1, "right", 400);
    lp_record(x, "read", 1, "right", 400);
endfor;
lvars before = lp_bel("hi_re", "read");
lp_record("hi_re", "read", 1, "near", 400);
lp_record("hi_ro", "read", 1, "wrong", 400);
lp_record("hi_wa", "read", 1, "skip", 400);
check_true('a near miss costs least of the three',
           lp_bel("hi_re", "read") > lp_bel("hi_ro", "read"));
check_true('and a freeze costs most',
           lp_bel("hi_ro", "read") > lp_bel("hi_wa", "read"));
check_true('all three cost something', lp_bel("hi_re", "read") < before);

;;; Only "right" counts toward a criterion, and a skip still counts in
;;; the denominator -- otherwise a student could raise their accuracy by
;;; answering only what they knew.
;;; lp_journal is global, not per student, so a block that measures has
;;; to start from an empty one or it counts whatever ran before it.
"measure2" -> lp_user;
[] -> lp_journal;
lp_record("hi_a", "read", 1, "right", 1000);
lp_record("hi_i", "read", 1, "skip", 1000);
lvars (acc2, fast2, cnt2) = lp_measure([hi_a hi_i], 2000);
check('a skip is measured', cnt2, 2);
check('and is not right', acc2, 0.5);

;;; A boolean still works, because older call sites and older profiles
;;; hold one.
"legacy" -> lp_user;
lp_record("hi_ka", "read", 1, true, 500);
check('true still means right', lp_journal(1)(4), "right");
lp_record("hi_ki", "read", 1, false, 500);
check('and false still means wrong', lp_journal(1)(4), "wrong");

;;; The partner of a confusable pair, typed in any of its forms.  Romaji
;;; was enough while the answer space was romaji; a student who types お
;;; for あ has made exactly the confusion the pair records.
check('the partner typed as romaji', lp_mistook("hi_a", 'o'), "hi_o");
check('the partner typed as the glyph itself', lp_mistook("hi_a", 'お'), "hi_o");
check('and something unrelated is not a confusion',
      lp_mistook("hi_a", 'zzz'), false);

;;; ----------------------------------------------------------- channels
;;; A word you can only READ is the vocabulary-book pathology, and it used
;;; to be the engine's definition of knowing a word: one channel decided.
;;; Now an item is judged on a list, and the gate is only its head.
"channels" -> lp_user;

check('a katakana is read, and can be said', lp_channels("ka_a"), [read speak]);
check('a hiragana is heard as well (kana by ear)', lp_channels("hi_a"), [read hear speak]);
check('a word is read, heard AND said',
      lp_channels("w_neko"), [read hear speak]);
check('a sound contrast is heard and said', lp_channels("s_r_l"), [hear speak]);
;;; `produce` is composing a sentence, which a keyboard can answer;
;;; `speak` is making the sound.  Two different things English calls
;;; production, and a pattern asks for the one this build can check.
check('a pattern is produced, which is not the same as spoken',
      lp_channels("p_kore_wa_desu"), [produce]);
check('the gate is the head of the list', lp_primary("w_neko"), "read");
;;; Adding a channel must not move a door.  speak is appended for every
;;; kind, so every gate channel is what it was.
check('and adding speak did not move it', lp_primary("hi_a"), "read");
check('nor for a contrast', lp_primary("s_r_l"), "hear");

;;; The split that matters: reading a word is not hearing it.
lp_record("w_neko", "read", 1, "right", 500);
lp_record("w_neko", "read", 1, "right", 500);
lp_record("w_neko", "read", 1, "right", 500);
lp_record("w_neko", "read", 1, "right", 500);
check_true('four verified reads master it on read', lp_mastered_on("w_neko", "read"));
check_false('and not on hear', lp_mastered_on("w_neko", "hear"));
check_true('the gate opens, because reading unlocks reading',
           lp_mastered("w_neko"));
check('so it counts toward the reading criterion',
      lp_count_mastered("word", "read"), 1);
check('and not toward the listening one',
      lp_count_mastered("word", "hear"), 0);

;;; Unlocking and passing are different questions and must not be merged.
;;; If the gate demanded every channel then, with no way to check `hear`,
;;; nothing would ever unlock and the ladder could not be climbed.
check_true('read can be checked here', lp_verifiable("read"));
check_false('hear cannot -- there is no audio', lp_verifiable("hear"));

;;; A self-report cannot buy a listening score either: tier 2 is capped
;;; below MASTERY by arithmetic, so an unverifiable channel stays
;;; unverified however much the student claims.
lp_record("w_mizu", "hear", 2, "right", 0);
lp_record("w_mizu", "hear", 2, "right", 0);
lp_record("w_mizu", "hear", 2, "right", 0);
lp_record("w_mizu", "hear", 2, "right", 0);
lp_record("w_mizu", "hear", 2, "right", 0);
check_true('a self-report moves the listening belief',
           lp_bel("w_mizu", "hear") > 0.5);
check_false('but cannot reach mastery on it',
            lp_mastered_on("w_mizu", "hear"));

;;; Only verified evidence is measured against an exit criterion: a
;;; self-report moves a belief but must not move the level's score.
"measure" -> lp_user;
[] -> lp_journal;
lp_record("hi_a", "read", 1, "right", 1000);
lp_record("hi_i", "read", 1, "wrong", 1000);
lp_record("hi_u", "read", 3, "right", 0);
lvars (acc, fast, cnt) = lp_measure([hi_a hi_i hi_u], 2000);
check('accuracy over verified answers only', cnt, 2);
check('half right', acc, 0.5);
check('both inside the latency window', fast, 0.5);

;;; ------------------------------------------------- periods and reviews
;;; Mastery schedules an item rather than retiring it, and the criteria
;;; read the reviews.  Time is faked by rewriting a due time into the
;;; past, which is what a day passing amounts to here -- the suite is
;;; not going to sleep for one.

define t_master(item);
    lvars item;
    lp_record(item, "read", 1, "right", 100);
    lp_record(item, "read", 1, "right", 100);
    lp_record(item, "read", 1, "right", 100);
enddefine;

define t_rev(item) -> r;
    lvars item, r = lp_review_of(item, "read");
enddefine;

define t_due_now(item);
    lvars item, k = lp_bkey(lp_user, item, "read"), r = lp_reviews(k);
    {% r(1), lp_now_ms() - 1 %} -> lp_reviews(k);
enddefine;

"reviews" -> lp_user;
[] -> lp_journal;
clearproperty(lp_reviews);
false -> lp_period_start; 1 -> lp_period_n;

check('nothing is scheduled before mastery', t_rev("hi_a"), false);
lp_record("hi_a", "read", 1, "right", 100);
check('one right is not mastery either', t_rev("hi_a"), false);
t_master("hi_a");
check_true('mastered', lp_mastered_on("hi_a", "read"));
check('and now on the ladder', t_rev("hi_a")(1), 1);
check_true('due a day out, not now', t_rev("hi_a")(2) > lp_now_ms());
check('so nothing is owed yet', lp_review_due(), []);
;;; WHEN TO COME BACK.  Nothing owed today is not the same as nothing
;;; left to do, and a tutor whose queue is empty should say which day
;;; the next review falls on rather than "nothing here can be checked by
;;; typing", which reads as a tool that has run out.
check_true('the next one is a day out',
           lp_review_soonest() > 0
           and lp_review_soonest() =< lp_day_ms);

;;; A day later.
t_due_now("hi_a");
check('one review owed', length(lp_review_due()), 1);
check('and it is the right one', hd(lp_review_due())(1), "hi_a");
check('on the channel it was learned on', hd(lp_review_due())(2), "read");

;;; OWED IN JAPANESE IS NOT OWED IN ENGLISH.  The schedule is the
;;; student's, so a Japanese learner who sat down with --lang en was
;;; asked す, つ and ツ by Mr Hill, ahead of anything English.
lvars rv_lang = lp_lang;
"en" -> lp_lang;
check('a sitting in the other language is owed nothing', lp_review_due(), []);
check('and is not told to come back for it', lp_review_soonest(), false);
rv_lang -> lp_lang;
check('the debt is still there in its own', length(lp_review_due()), 1);

;;; A review answered right climbs a rung and goes quiet again.
lp_record_phase("review", "hi_a", "read", 1, "right", 100);
check('up a rung', t_rev("hi_a")(1), 2);
check('and quiet again', lp_review_due(), []);
check('the answer is marked as a review', lp_jphase(lp_journal(1)), "review");

;;; Four rungs and it is burned: scheduled no more.
t_due_now("hi_a"); lp_record_phase("review", "hi_a", "read", 1, "right", 100);
t_due_now("hi_a"); lp_record_phase("review", "hi_a", "read", 1, "right", 100);
t_due_now("hi_a"); lp_record_phase("review", "hi_a", "read", 1, "right", 100);
check_true('burned', lp_burned("hi_a", "read"));
check('with no next time', t_rev("hi_a")(2), false);
check('and never owed again', lp_review_due(), []);
check_true('still mastered', lp_mastered_on("hi_a", "read"));
check('and nothing is coming round for it', lp_review_soonest(), false);

;;; A review that goes wrong needs no special arithmetic: the ordinary
;;; update takes the belief under MASTERY, and the item walks back into
;;; the plan with the ladder forgotten.
t_master("hi_i");
check('on the ladder', t_rev("hi_i")(1), 1);
t_due_now("hi_i");
lp_record_phase("review", "hi_i", "read", 1, "wrong", 100);
check_true('no longer mastered', not(lp_mastered_on("hi_i", "read")));
check('off the ladder', t_rev("hi_i"), false);
check_true('and back in the plan', member("hi_i", lp_plan()) and true);

;;; A skipped review is the same case -- 0.20 is a steeper fall than a
;;; wrong answer, as it should be: the student did not even reach for it.
t_master("hi_u");
t_due_now("hi_u");
lp_record_phase("review", "hi_u", "read", 1, "skip", 100);
check('a skipped review drops it too', t_rev("hi_u"), false);

;;; AND BACK IN THE PLAN FROM A RUNG ABOVE, which is the half of "back
;;; in the plan" that was not true.  ready/4 asked for the student's
;;; level exactly, and lp_review_note takes an item off the ladder the
;;; moment it falls under MASTERY -- so an item forgotten after moving
;;; up sat in neither the plan nor the review queue, and only setting
;;; the level back by hand could find it again.  Every other count in
;;; the design is cumulative, including the criterion that was still
;;; counting the forgotten item against the student.
"n5" -> lp_level;
check_true('a forgotten pre-school item is in an n5 plan',
           member("hi_u", lp_plan()) and true);
check_false('while one still known is not',
            member("hi_a", lp_plan()));
"preschool" -> lp_level;

;;; WHAT THE CRITERIA READ.  Learning answers are not evidence of
;;; knowing: every one of them was given while the item was unknown.
"window" -> lp_user;
[] -> lp_journal;
clearproperty(lp_reviews);
false -> lp_period_start; 1 -> lp_period_n;
lp_record("hi_a", "read", 1, "wrong", 100);
lp_record("hi_a", "read", 1, "wrong", 100);
t_master("hi_a");
lvars (lacc, , lcnt) = lp_measure([hi_a], 2000);
check('lifetime counts the learning', lcnt, 5);
;;; `=` and a tolerance, not `check` on a float literal: 0.6 computed
;;; and 0.6 written are not the same object, which is the same trap
;;; lp_choose documents.
check_true('at three fifths', lacc > 0.599 and lacc < 0.601);
lvars (racc, , rcnt) =
    lp_measure_in([hi_a], 2000, lp_period_start, "review");
check('the criterion sees no reviews yet', rcnt, 0);
t_due_now("hi_a");
lp_record_phase("review", "hi_a", "read", 1, "right", 100);
lp_measure_in([hi_a], 2000, lp_period_start, "review") -> (racc, , rcnt);
check('and now sees exactly the review', rcnt, 1);
check('which went well', racc, 1.0);

;;; EACH ITEM ONCE, BY ITS LATEST REVIEW -- lp_measure_latest.
lvars lacc2, lfast2, ln2, lmiss;
lp_measure_latest([hi_a hi_i], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('one item reviewed of two is one, whatever else', ln2, 1);
t_due_now("hi_a");
lp_record_phase("review", "hi_a", "read", 1, "right", 100);
lp_measure_latest([hi_a hi_i], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('two reviews of the same kana still cover one item, not two', ln2, 1);
t_due_now("hi_a");
lp_record_phase("review", "hi_a", "read", 1, "right", 4000);
lp_measure_latest([hi_a], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('the latest review is the one that counts: right', lacc2, 1.0);
check('but slow, so not within the time', lfast2, 0.0);
check('and it is named as the thing to work on', lmiss(1)(1), "hi_a");
t_due_now("hi_a");
lp_record_phase("review", "hi_a", "read", 1, "wrong", 900);
lp_measure_latest([hi_a], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('a wrong latest review holds it', lacc2, 0.0);
check('named with what went wrong', lmiss(1)(2), "wrong");
t_master("hi_i"); t_due_now("hi_i");
lp_record_phase("review", "hi_i", "read", 1, "right", 4000);
t_due_now("hi_i");
lp_record_phase("review", "hi_i", "read", 1, "right", 900);
lp_measure_latest([hi_i], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('a fast review after a slow one replaces it -- a slow start is not for good',
      lfast2, 1.0);
check('and nothing is left to name', lmiss, []);
lp_record("hi_a", "read", 1, "right", 900);
lp_measure_latest([hi_a], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('a learning answer is not a review and does not replace it',
      lacc2, 0.0);

;;; :drill -- PRACTICE COUNTS FOR NOTHING, and is written down anyway.
t_due_now("hi_i");
lp_record_phase("review", "hi_i", "read", 1, "right", 4000);
lvars pit = lp_practice_items(), pj = length(lp_journal),
      pbel = lp_bel("hi_i", "read"), prev = t_rev("hi_i"), pn;
check_true('the kana whose latest review was slow is what there is to drill',
           pit /== [] and member("hi_i", maplist(pit, procedure(o); lvars o; o(1) endprocedure)));
lvars po; for po in pit do
    if po(1) == "hi_i" then
        check('at the limit its criterion holds it to', po(2), 2000);
    endif;
endfor;
lp_measure([hi_i], 2000) -> (, , pn);
lp_record_phase("practice", "hi_i", "read", 1, "wrong", 500);
lp_record_phase("practice", "hi_i", "read", 1, "right", 500);
check('practice answers are journalled', length(lp_journal), pj + 2);
check('as practice', lp_jphase(hd(lp_journal)), "practice");
check('a wrong one moves no belief, and neither does a right one',
      lp_bel("hi_i", "read"), pbel);
check('nor the review that is owed', t_rev("hi_i"), prev);
lp_measure_latest([hi_i], 2000, lp_period_start)
    -> (lacc2, lfast2, ln2, lmiss);
check('a fast practice answer does not stand in for the review', lfast2, 0.0);
lvars pn2; lp_measure([hi_i], 2000) -> (, , pn2);
check('and the lifetime measure leaves practice out', pn2, pn);
;;; The command itself, with the keyboard stood in for.
lvars realread2 = lp_readline, ptyped = ['i' 'zzz' 'zzz' 'zzz' 'zzz' 'zzz'];
procedure() -> l; lvars l;
    if ptyped == [] then termin -> l
    else hd(ptyped) -> l; tl(ptyped) -> ptyped endif;
endprocedure -> lp_readline;
length(lp_journal) -> pj;
lp_practice(1);
realread2 -> lp_readline;
check(':drill 1 asks one item and records one practice answer',
      length(lp_journal), pj + 1);
check('about the slow kana', hd(lp_journal)(1), hd(pit)(1));
check('still as practice, with the phase put back after',
      {% lp_jphase(hd(lp_journal)), lp_phase %}, {practice learn});

;;; The period is a lower bound on the journal and nothing is deleted.
lvars before = lp_period_start;
lp_now_ms() + 1 -> lp_period_start;     ;;; as though the period had rolled
lp_measure_in([hi_a], 2000, lp_period_start, "review") -> (, , rcnt);
check('last period does not count against this one', rcnt, 0);
check_true('but the journal still holds it', length(lp_journal) >= 6);
before -> lp_period_start;

;;; Crossing a boundary advances the period, and three boundaries
;;; advance it three times rather than once.
1 -> lp_day_ms;                         ;;; a one-millisecond day
lp_now_ms() - (4 * lp_period_span()) -> lp_period_start;
1 -> lp_period_n;
lp_period_roll();
check('four short periods, four rolls', lp_period_n, 5);
check_true('and the start caught up',
           lp_period_start + lp_period_span() > lp_now_ms());
86400000 -> lp_day_ms;

;;; Undo puts the rung back.  Without this, :oops after a mistyped
;;; review is a way to burn an item by accident.
"undone" -> lp_user;
[] -> lp_journal;
clearproperty(lp_reviews);
t_master("hi_a");
check('at the first rung', t_rev("hi_a")(1), 1);
t_due_now("hi_a");
lp_undo_start("hi_a");
lp_record_phase("review", "hi_a", "read", 1, "right", 100);
lp_undo_stop();
check('the review climbed', t_rev("hi_a")(1), 2);
lp_undo_last().erase;
check('and the undo put it back', t_rev("hi_a")(1), 1);

;;; ------------------------------------------------------ keeping it up
;;; The suggestion is drawn from what the student has already managed,
;;; so these tests build a history by hand: a journal entry is
;;; {item ch tier outcome latency when phase}, and `when` is the whole
;;; point.

define t_hist(days);
    ;;; one answer on each of these days of the period, plus the minute
    ;;; after it, so that a day has a sitting in it with a length
    lvars days, d;
    [] -> lp_journal;
    for d in days do
        conspair({% "hi_a", "read", 1, "right", 100,
                    lp_period_start + (d * lp_day_ms), "learn" %},
                 lp_journal) -> lp_journal;
        conspair({% "hi_a", "read", 1, "right", 100,
                    lp_period_start + (d * lp_day_ms) + 60000, "learn" %},
                 lp_journal) -> lp_journal;
    endfor;
enddefine;

"keeper" -> lp_user;
86400000 -> lp_day_ms;
lp_now_ms() - (10 * lp_day_ms) -> lp_period_start;

;;; Ten days in, studied on eight of them: nothing to say.
t_hist([0 1 2 3 4 5 6 7]);
lvars advice, (wk, el) = lp_period_worked();
check('eight days worked', wk, 8);
check('on the eleventh day of the period', el, 11);
check('a student keeping up is offered nothing', lp_schedule_advice(), false);

;;; Two answers a day, a minute apart, is one sitting a day.
lvars (sn, smin) = lp_period_sessions();
check('one sitting a day', sn, 8);
check('a minute each', smin, 8);

;;; Studied twice in ten days: that is a weekly learner, and the offer is
;;; the rhythm they have rather than the rhythm they have not.
t_hist([0 7]);
lp_schedule_advice() -> advice;
check_true('something is offered', advice and true);
check('and it is weekly', advice(1), "weekly");
check('once a week', advice(2), 1);
check('for the five minutes they manage', advice(3), 5);

;;; Nothing at all: the smallest ask, not a schedule invented out
;;; of no evidence.
[] -> lp_journal;
lp_schedule_advice() -> advice;
check('nothing studied gets the floor', advice(1), "daily");
check('ten minutes a day', advice(3), 10);

;;; Too early to judge.  A tutor with an opinion on day two is a tutor
;;; nobody listens to on day ten.
lp_now_ms() - (2 * lp_day_ms) -> lp_period_start;
check('three days in, no opinion', lp_schedule_advice(), false);

;;; A sitting is a run of answers, and half an hour of silence ends it.
lp_now_ms() - (10 * lp_day_ms) -> lp_period_start;
[] -> lp_journal;
lvars t = lp_period_start + lp_day_ms;
conspair({% "hi_a", "read", 1, "right", 100, t, "learn" %}, lp_journal)
    -> lp_journal;
conspair({% "hi_a", "read", 1, "right", 100, t + 600000, "learn" %}, lp_journal)
    -> lp_journal;                          ;;; ten minutes later: same sitting
conspair({% "hi_a", "read", 1, "right", 100, t + 4000000, "learn" %},
         lp_journal) -> lp_journal;         ;;; an hour later: another
lp_period_sessions() -> (sn, smin);
check('two sittings', sn, 2);
;;; Ten minutes of clock between the first two answers, and five of it
;;; credited: SESSION_CAP is what one gap can be worth.  Two answers ten
;;; minutes apart are not ten minutes of study, and this suite said they
;;; were until somebody pointed out what that pays for.
check('one capped gap between them all', smin, 5);

;;; --------------------------------------------- what may be a username
;;; It becomes a file name.  Enter at `Username?` used to make a profile
;;; called "" -- ~/.langpop/.json, hidden from ls and from the roll.
check_true('empty is refused', lp_username_why('') and true);
check_true('a leading dot is refused', lp_username_why('.x') and true);
check_true('so is the way out of the home', lp_username_why('../x') and true);
check_true('a slash is refused', lp_username_why('a/b') and true);
check_true('a space is refused', lp_username_why('bob smith') and true);
check_true('a backslash is refused', lp_username_why('a\\b') and true);
check_true('too long is refused',
           lp_username_why(consstring(#| repeat 65 times `a` endrepeat |#))
               and true);
check('a plain one will do', lp_username_why('dkords'), false);
check('so will - _ . and digits', lp_username_why('d.k-ords_2'), false);
check('and kana, which is UTF-8', lp_username_why('ひろし'), false);

;;; ------------------------------------------- the television loophole
;;; Start, go and watch television, come back before the half hour is up
;;; and answer one more.  The sitting never ends, and the clock between
;;; the first answer and the last was the whole evening -- so an hour of
;;; television bought an hour of study, as often as a student cared to
;;; repeat it.  This is the record :status reads and the consistency
;;; method publishes, so the inflation came back as advice: a schedule
;;; built on sittings nobody ever sat.
[] -> lp_journal;
lvars tv;
for tv from 0 to 8 do
    conspair({% "hi_a", "read", 1, "right", 100,
                t + (tv * 1700000), "learn" %}, lp_journal) -> lp_journal;
endfor;
lp_period_sessions() -> (sn, smin);
check('an evening of it is still one sitting', sn, 1);
;;; Nine answers, eight gaps of twenty-eight minutes: three and three
;;; quarter hours of clock, forty minutes of credit.
check('and it is worth five minutes an answer, not thirty', smin, 40);

;;; The same nine answers actually worked through, a minute apart.
[] -> lp_journal;
for tv from 0 to 8 do
    conspair({% "hi_a", "read", 1, "right", 100,
                t + (tv * 60000), "learn" %}, lp_journal) -> lp_journal;
endfor;
lp_period_sessions() -> (sn, smin);
check('a real sitting is unchanged', smin, 8);
;;; And the thing the cap must not do is punish reading.  Four minutes
;;; between answers is a student working out why the last one was wrong.
[] -> lp_journal;
for tv from 0 to 8 do
    conspair({% "hi_a", "read", 1, "right", 100,
                t + (tv * 240000), "learn" %}, lp_journal) -> lp_journal;
endfor;
lp_period_sessions() -> (sn, smin);
check('four minutes a question is work, and counts in full', smin, 32);

;;; ------------------------------------------------------ passing a rung
;;; The criteria were measured and printed and nothing read the answer.
;;; These tests are about the reading: what counts as met, what is
;;; excused and why, and that a student moves exactly once.

define t_row(kind, a, b, c, d, e, f, g);
    ;;; a status row as lp_status_rows builds it:
    ;;;   {crit kind  ...  need settled}
    lvars kind, a, b, c, d, e, f, g;
    {% 'test', kind, a, b, c, d, e, f, g %};
enddefine;

;;; A procedure and not an inline [% ... %]: the list brackets would
;;; return a LIST holding the answer, and a non-empty list is true
;;; whatever is in it -- so every one of these checks passed before this
;;; was written as a procedure, including the ones that should not have.
define t_met(r) -> m;
    lvars r, m, x;
    lp_criterion_met(r) -> (m, x);
    m and true -> m;
enddefine;

define t_excused(r) -> x;
    lvars r, m, x;
    lp_criterion_met(r) -> (m, x);
    x and true -> x;
enddefine;

;;; measured: {kind acc% fast% ms answers th% need settled}
check('both halves over the floor is met',
      t_met(t_row("measured", 95, 92, 3000, 70, 90, 69, 0)), true);
check('accuracy alone is not enough -- speed is the other half',
      t_met(t_row("measured", 95, 80, 3000, 70, 90, 69, 0)), false);
check('and neither is a percentage over too small a sample',
      t_met(t_row("measured", 100, 100, 3000, 3, 90, 69, 0)), false);

;;; A SETTLED ITEM COUNTS TOWARDS THE FLOOR.  Otherwise burning the whole
;;; set would make the criterion permanently unreadable: nothing comes
;;; back, so nothing can be counted, so the rung could never be passed
;;; again by the student who knows it best.
check('reviews plus settled clear the floor',
      t_met(t_row("measured", 95, 92, 3000, 10, 90, 69, 60)), true);

;;; counted: {kind have want in_graph kind}
check('a count is met when it is reached',
      t_met(t_row("counted", 50, 50, 50, "word", false, false, false)), true);
check('and unmet when it is not',
      t_met(t_row("counted", 12, 50, 50, "word", false, false, false)), false);

;;; EXCUSED IS NOT A KINDNESS.  A criterion nothing on this machine can
;;; measure is reporting the TOOL'S limit, and holding the door shut on
;;; it would mean a student with no voice configured could never leave
;;; pre-school however well they read.  Same argument as lp_ungateable.
check('audio nobody can check is excused, not failed',
      t_excused(t_row("audio", 0, 800, 50, "word", false, false, false)), true);
check('and so is a criterion whose content is not built',
      t_excused(t_row("unbuilt", 0, 0, 0, false, false, false, false)), true);
check('an excused criterion is not also counted as met',
      t_met(t_row("audio", 0, 800, 50, "word", false, false, false)), false);

;;; BOTH HALVES OF A COUNT, COUNTED THE SAME WAY.  A criterion is
;;; cumulative -- vocabulary(1000) at A2 is every word through A2 -- and
;;; the two numbers on one printed line were counted three different
;;; ways: mastered over every level, the graph's total over exactly the
;;; current one.  English A2 made it absurd rather than merely wrong,
;;; because A2 declares no words of its own: a student with 499 of them
;;; read "499 of 1000 (graph holds 0)".
"en" -> lp_lang;
"a1" -> lp_level;
lvars a1words = lp_count_items("word");
"a2" -> lp_level;
check_true('a rung that declares no words of its own still holds them',
           lp_count_items("word") >= a1words and a1words > 500);
"preschool" -> lp_level;
check_true('and a lower rung holds fewer', lp_count_items("word") < a1words);
"ja" -> lp_lang;
"preschool" -> lp_level;

;;; A MEASURED SET WHERE NOT ONE MEMBER CAN BE ASKED.  Reached from the
;;; other side than the vocabulary criterion above, and it was the live
;;; one: sound_contrasts is measured over contrasts that live on `hear`
;;; alone, so with no voice installed it scored 0% over 0 reviews for
;;; ever and held the English pre-school rung shut -- a tutor reporting
;;; its own missing speaker as a student's failure.
check_false('a contrast cannot be asked here', lp_askable_here("s_r_l"));
check_true('while a written confusion can', lp_askable_here("m_rice"));
"en" -> lp_lang;
lvars erows = lp_status_rows(), er, esc = false, ewc = false;
for er in erows do
    if er(1) = 'sound_contrasts' then er -> esc endif;
    if er(1) = 'written_confusions' then er -> ewc endif;
endfor;
check('the contrasts are reported as needing audio', esc(2), "audio");
check_true('and so excused', t_excused(esc));
check('the confusions are measured, not excused', ewc(2), "measured");
check('over all twelve of them', ewc(8), 12);
"ja" -> lp_lang;

;;; The ladder, and the top of it.
"ja" -> lp_lang;
"preschool" -> lp_level;
check('preschool is followed by n5', lp_level_next(), "n5");
"n1" -> lp_level;
check('and n1 by nothing', lp_level_next(), false);
"preschool" -> lp_level;

;;; A level with no criteria at all is not passed, it is unmeasured --
;;; advancing through it would walk a student up the whole ladder on the
;;; strength of criteria nobody has written yet.
"climber" -> lp_user;
[] -> lp_journal;
clearproperty(lp_reviews);
[] -> lp_passed;
lvars saved_exits = lp_exits;
[] -> lp_exits;
lvars npassed, nmet, nunmet, nexc;
lp_level_state() -> (npassed, nmet, nunmet, nexc);
check('nothing declared, nothing met', nmet, []);
check('and nothing unmet', nunmet, []);
check('so the rung is not passed', npassed and true, false);
check('and nobody moves', lp_advance(), false);
check('the level is where it was', lp_level, "preschool");

;;; One criterion, met: the student moves, once, and it is recorded.
[[% "ja", "preschool", "unmeasurable", 0.9, 3000 %]] -> lp_exits;
check('the rung now has one criterion', length(lp_status_rows()), 1);
lp_level_state() -> (npassed, nmet, nunmet, nexc);
;;; A MEASURED CRITERION WITH NO ITEMS is excused rather than failed:
;;; nothing measures it, so it says what the curation has got to and not
;;; what the student has.  Left as unmet it would wedge the rung shut
;;; for good, silently, on content nobody has written yet.
check('a criterion with nothing to ask is excused', nexc, ['unmeasurable']);
check('and so not counted against the student', nunmet, []);
;;; Excused is the only thing there is, so the rung is unmeasured and
;;; nobody moves on it: `passed` needs something actually met.
check('an entirely excused rung does not pass', npassed and true, false);
saved_exits -> lp_exits;

;;; --------------------------------------------------------- the questions
check('a grapheme is typed',
      [% lvars sh; lp_question("hi_a", lp_primary("hi_a")) -> (sh, , , ); sh %], [type]);
check('a loanword trap is a choice',
      [% lvars sh; lp_question("t_mansion", lp_primary("t_mansion")) -> (sh, , , ); sh %], [pick]);
check('a sound cannot be checked by typing',
      [% lvars sh; lp_question("s_r_l", lp_primary("s_r_l")) -> (sh, , , ); sh %], [none]);
check_false('and so it is not drillable', lp_drillable("s_r_l"));
check_true('while a word is', lp_drillable("w_neko"));

;;; The two options of a trap are its right meaning and the false
;;; friend's, in the language the student reads.  They used to be its
;;; two glosses, which are BOTH right -- 客への奉仕 is what `service`
;;; means -- and only the English one was marked so.
lvars (sh2, pr2, ans2, opts2) = lp_question("t_service", lp_primary("t_service"));
check('prompt is the English word', pr2, 'service');
check('two options', length(opts2), 2);
lvars (tp_r, tp_w) = lp_trap_pick("t_service", lp_learner_lang());
check('the answer points at the right meaning',
      opts2(strnumber(hd(ans2))) sys_>< '', tp_r);
check('and the other is the false friend', 
      opts2(if hd(ans2) = '1' then 2 else 1 endif) sys_>< '', tp_w);
;;; Every trap has both, in both reader languages: a missing one would
;;; make lp_question return none and the trap silently unaskable.
lvars tp_i, tp_missing = [];
for tp_i in lp_items do
    nextunless(lp_term_str(lp_isrc(tp_i)) = 'own(loanword_trap)');
    lvars tp_l;
    for tp_l in [ja en] do
        lvars (a1, a2) = lp_trap_pick(tp_i, tp_l);
        unless a1 and a2 and a1 /= a2 then tp_missing <> [^tp_i] -> tp_missing endunless;
    endfor;
endfor;
check('every trap has a right and a wrong meaning for both readers', tp_missing, []);

;;; ---------------------------------------- the confusions, on paper
;;; The reading half of a merge.  A learner whose ears do not separate
;;; /r/ from /l/ does not separate `rice` from `lice` in writing either,
;;; and that half needs no speaker, no microphone and no audio cache --
;;; which is what the English pre-school rung was missing: two of its
;;; three criteria could not be asked at all, so the level could not be
;;; left however well its student read.
check('a written confusion is its own kind', lp_kind("m_rice"), "confusion");
check('read first, heard second', lp_channels("m_rice"), [read hear]);
check('so reading is what gates it', lp_primary("m_rice"), "read");
check_true('and it is askable here', lp_drillable("m_rice"));

;;; Asked of a Japanese reader studying English, which is who meets it:
;;; whose language the prompt is in follows from that, and is the point.
lvars mx_lang = lp_lang, mx_l1 = lp_l1;
"en" -> lp_lang; false -> lp_l1;
lvars (sh3, pr3, ans3, opts3) = lp_question("m_rice", "read");
check('asked as a choice', sh3, "pick");
check('between the two spellings', length(opts3), 2);
lvars o3a = opts3(1) sys_>< '', o3b = opts3(2) sys_>< '';
check_true('which are the pair, in some order',
           (o3a = 'rice' and o3b = 'lice')
           or (o3a = 'lice' and o3b = 'rice'));
;;; The prompt is the Japanese sense of whichever side is being asked.
;;; A pre-school learner cannot be asked to read an English definition
;;; in order to prove they can read an English word.
lvars (aen, aja) = lp_sense_of("m_rice", opts3(strnumber(hd(ans3))));
check('and the prompt is that word, in Japanese', pr3, aja sys_>< '');
check('with the English kept for the card', aen sys_>< '',
      'the grain you eat');

;;; AND IN ENGLISH, for a student who said they read English.  --l1 en
;;; changed every other question and left this one printing 米 -- the
;;; first thing the English pre-school rung asks, at somebody who cannot
;;; read it.
"en" -> lp_l1;
lvars (, pr3e, ans3e, opts3e) = lp_question("m_rice", "read");
lvars (aen2, ) = lp_sense_of("m_rice", opts3e(strnumber(hd(ans3e))));
check('an English reader gets the English meaning', pr3e, aen2 sys_>< '');
false -> lp_l1;

;;; EITHER SIDE, in turn.  Two questions and not one: which word means
;;; 米, and which means シラミ, are different questions to a learner who
;;; knows only one of the two words.
check('two questions, not one', lp_probe_breadth("m_rice"), 2);
[] -> lp_journal;
lvars (, p4, , ) = lp_question("m_rice", "read");
conspair({% "m_rice", "read", 1, "right", 100, lp_now_ms(), "learn" %},
         lp_journal) -> lp_journal;
lvars (, p5, , ) = lp_question("m_rice", "read");
check_true('the side turns over', p4 /= p5);
[] -> lp_journal;
mx_lang -> lp_lang; mx_l1 -> lp_l1;

;;; The cause is recorded and is NOT a prerequisite edge.  Gating the
;;; reading on hearing the contrast would put the harder task first, and
;;; on a machine with no voice it would be a door that cannot open.
check_false('no edge to the contrast it comes from',
            member("s_r_l", lp_edges_of("m_rice")));
;;; And the item's gloss is the contrast's, which is why the fourth
;;; argument of mix/4 is an id and not prose.
check('the gloss explains the merge', lp_gloss_of("m_rice", "ja"),
      lp_gloss_of("s_r_l", "ja"));

;;; ------------------------------------------------ kana into romaji
;;; This exists because every imported Japanese item was UNASKABLE.
;;; lp_question could only build a probe for an item carrying a romaji
;;; form, and the importer emits kanji, hiragana and katakana forms and
;;; no romaji -- so 251 of 521 items returned shape "none" and the tutor
;;; said nothing could be checked by typing.  It failed silently: no
;;; violation, because nothing checked that an item could be answered.

check('a base kana', lp_romaji('やま'), 'yama');
check('a voiced kana, which the graph does not carry', lp_romaji('みず'), 'mizu');
check('a small tsu doubles the next consonant', lp_romaji('がっこう'), 'gakkou');
check('the moraic n', lp_romaji('せんせい'), 'sensei');
check('a katakana long mark lengthens the vowel', lp_romaji('コーヒー'), 'koohii');

;;; The youon row, which is where a one-line rule gets it wrong.  Dropping
;;; the trailing i and adding the small kana's vowel gives ko for きょ; the
;;; stem needs y unless it already palatalises.
check('ki plus small yo is kyo', lp_romaji('きょう'), 'kyou');
check('shi plus small ya is sha, not shya', lp_romaji('しゃしん'), 'shashin');
check('chi plus small ya is cha', lp_romaji('ちゃ'), 'cha');
check('ji plus small ya is ja', lp_romaji('じゃ'), 'ja');
;;; and the one that separates sh/ch from the h of hi
check('hi plus small ya is hya, not ha', lp_romaji('ひゃく'), 'hyaku');
check('ni plus small ya is nya', lp_romaji('にゃ'), 'nya');

check('a reading with no kana at all gives nothing', lp_romaji('山'), false);

check('katakana folds to hiragana', lp_kata_to_hira('イチ'), 'いち');
check('and a long mark is left alone', lp_kata_to_hira('コーヒー'), 'こーひー');

;;; ------------------------------------------- okurigana in brackets
;;; 会's kun reading arrives from KANJIDIC as あ.う and is stored as
;;; あ(う).  The first import CUT at the dot instead, and the tutor
;;; then said "It is あ" -- a single mora that is not a reading anyone
;;; can learn from; about sixteen of the 103 n5 kanji had the failure.
;;; The bracketed notation keeps what the kanji says and what the word
;;; adds on one card, and the answer set takes both, typed either way.
lvars kw, ks;
lp_kun_parts('あ(う)') -> (kw, ks);
check('the whole reading', kw, 'あう');
check('and the stem', ks, 'あ');
lp_kun_parts('みぎ') -> (kw, ks);
check_false('a plain reading has no parts', kw);
check('plain stays plain', lp_plain_form('みぎ'), 'みぎ');
check('bracketed flattens', lp_plain_form('やす(い)'), 'やすい');

lvars oku = lp_take_reading([], 'あ(う)');
check('the tutor says the bracketed form', hd(oku), 'あ(う)');
check_true('the whole is accepted', member('あう', oku));
check_true('and its romaji', member('au', oku));
check_true('the stem is accepted', member('あ', oku));
check_true('and its romaji', member('a', oku));

;;; The spellings a learner might type.  Generous on purpose: the probe
;;; asks whether they know the reading, not whether they can spell
;;; Hepburn.
check_true('a long vowel may be written once',
           member('gakko', lp_romaji_variants('がっこう')));
check_true('Kunrei is accepted, because a Japanese school teaches it',
           member('tukue', lp_romaji_variants('つくえ')));
check_true('including the youon rows -- densya for でんしゃ',
           member('densya', lp_romaji_variants('でんしゃ')));
check_true('and Hepburn remains the canonical spelling',
           hd(lp_romaji_variants('でんしゃ')) = 'densha');



;;; ------------------------------------------------------ typing slips
;;; A Japanese learner is typing romaji, or fighting an input method
;;; they do not know well.  A slip of the fingers recorded as "wrong"
;;; costs them 0.70 of a belief and teaches the tutor something false --
;;; the probe ends up measuring typing rather than reading.

;;; Proportional, and with NO FLOOR, which is the opposite of the
;;; tolerance used for names.  For a two-character answer any edit is a
;;; different answer.
check('a two-letter answer gets no tolerance at all', lp_typo_tol(2), 0);
check('nor does a three-letter one', lp_typo_tol(3), 0);
check('four letters allow one slip', lp_typo_tol(4), 1);
check('and eleven allow two', lp_typo_tol(11), 2);

check_true('a dropped letter is a slip', lp_slip('yma', ['yama']));
check_true('a doubled one is too', lp_slip('yamma', ['yama']));
check_true('and a transposition', lp_slip('ginkuo', ['ginkou']));
check_false('but a different short answer is a mistake, not a slip',
            lp_slip('ke', ['ka']));
check_false('which is what keeps ke from being told it was close',
            lp_slip('ko', ['ka']));
check_false('and nonsense is a mistake', lp_slip('zzz', ['yama']));
check_false('an empty answer is a skip, not a slip', lp_slip('', ['yama']));

;;; ---------------------------------------------------------- undo
;;; One answer deep and only within the session, for what the slip
;;; detector cannot catch: an input method that ate the line, or enter
;;; hit a word early.  It has to restore every belief the answer moved,
;;; which is more than one -- a correct check also credits whatever it
;;; contained.
if lp_ilang("k_65e5") then
    "undoer" -> lp_user; [] -> lp_journal;
    lp_undo_start("w_tanjoubi");
    lp_record("w_tanjoubi", "read", 1, "right", 900);
    lp_undo_stop();
    check_true('the answer moved the word', lp_bel("w_tanjoubi", "read") > 0.0);
    check_true('and what it contains', lp_bel("k_65e5", "read") > 0.0);
    check('three journal entries, one answer and two inferences',
          length(lp_journal), 3);

    check('undo names the item to ask again', lp_undo_last(), "w_tanjoubi");
    check('the belief is back', lp_bel("w_tanjoubi", "read"), 0.0);
    check('including the inferred one', lp_bel("k_65e5", "read"), 0.0);
    check('and so is the journal', length(lp_journal), 0);
    check('a second undo is refused', lp_undo_last(), false);
else
    printf(';;; imported content not built -- undo not checked\n');
endif;


;;; ------------------------------------------------- putting it off
;;; A question put off, or taken back, has to come BACK -- and not
;;; immediately.  :oops is used after the tutor has already said what the
;;; answer was, so re-asking at once would be a free correct answer for
;;; anything got wrong.
lp_queue_reset();
check('the queue starts empty', length(lp_pending), 0);
check_false('and nothing is due', lp_due());

lp_requeue("hi_a");
check('one waiting', length(lp_pending), 1);
check_false('but not yet -- the gap has not elapsed', lp_due());

;;; The gap is counted in questions ANSWERED, not prompts printed.
lp_answered("hi_i"); lp_answered("hi_u");
check_false('two is not enough', lp_due());
lp_answered("hi_e");
check('three questions later it comes round', lp_due(), "hi_a");

;;; Still due until it is actually answered: reading the queue does not
;;; empty it, or a dropped connection would lose what was owed.
check('and stays due until it is answered', lp_due(), "hi_a");
lp_answered("hi_a");
check_false('answered, so no longer waiting', lp_due());
check('and gone from the queue', length(lp_pending), 0);

;;; Requeued twice is still one item, at the later gap.
lp_queue_reset();
lp_requeue("hi_a"); lp_answered("hi_i"); lp_requeue("hi_a");
check('requeuing twice leaves one copy', length(lp_pending), 1);
lp_answered("hi_u"); lp_answered("hi_e");
check_false('and the second gap is the one that counts', lp_due());
lp_answered("hi_o");
check('now', lp_due(), "hi_a");

;;; Twice, and then it has to be answered.  Without a limit "later" is a
;;; way never to be wrong about anything.
lp_queue_reset();
check_true('a question can be put off', lp_can_later("hi_a"));
lp_later("hi_a");
check_true('and again', lp_can_later("hi_a"));
lp_later("hi_a");
check_false('but not a third time', lp_can_later("hi_a"));
check('two deferrals counted', lp_later_n, 2);
check_true('a different item is unaffected', lp_can_later("hi_i"));

;;; Placement does not offer it at all: a freeze is the signal the
;;; descent runs on, so a student who could defer every hard question
;;; would never be placed.
lp_queue_reset();
false -> lp_allow_later;
check_false('not during a placement', lp_can_later("hi_a"));
true -> lp_allow_later;
check_true('offered again afterwards', lp_can_later("hi_a"));

;;; ------------------------------------------------------- the aids
;;; Each can be switched off, which is for the student rather than the
;;; tutor: an aid that cannot be refused is indistinguishable from a
;;; lower standard.
lp_aids_reset();
check('five of them', length(lp_aid_names()), 5);
check_true('all on to begin with',
           lp_aid("slip") and lp_aid("oops") and lp_aid("later")
           and lp_aid("glyph"));
check('nothing logged yet', length(lp_aid_log), 0);

check_true('later goes off', lp_aid_set("later", false));
check_false('and is off', lp_aid("later"));
check('the change is logged', length(lp_aid_log), 1);
check('with the aid it was', hd(lp_aid_log)(1), "later");
check_false('and what it was set to', hd(lp_aid_log)(2));
check_true('and when', hd(lp_aid_log)(3) > 0);

;;; Setting it to what it already is is not a change, so the log stays a
;;; log of decisions rather than of keystrokes.
lp_aid_set("later", false).erase;
check('setting it twice logs once', length(lp_aid_log), 1);
lp_aid_set("later", true).erase;
check('and switching back logs again', length(lp_aid_log), 2);

check_false('there is no such aid as cheat', lp_aid_set("cheat", true));
check('and nothing was logged for it', length(lp_aid_log), 2);

;;; Switched off, the aid is not merely hidden -- lp_can_later says no,
;;; which is what the drill loop and the server both read.
lp_aid_set("later", false).erase;
lp_queue_reset();
check_false('off means off, not hidden', lp_can_later("hi_a"));
lp_aids_reset();

;;; ------------------------------------------------- the big glyph
;;; A terminal cell gives a kanji about twenty pixels of height for all
;;; of its strokes, so the detailed ones are drawn as a picture the
;;; first time they are met.  WHICH ONES IS DECIDED FROM THE GRAPH:
;;; kanjidic2's stroke count is already imported, so nothing new is
;;; hand-picked to answer the question.
lvars glyphuser = lp_user, glyphjournal = lp_journal;
"glypher" -> lp_user; [] -> lp_journal;

check('a kana has no strokes at all', lp_strokes("hi_a"), 0);
check_false('and is never drawn big', lp_glyph_wanted("hi_a"));

if lp_ilang("k_56fd") then
    check('a kanji carries its own stroke count', lp_strokes("k_56fd"), 8);
    check('a simple one is simple', lp_strokes("k_65e5"), 4);

    ;;; A WORD HAS NO STROKE COUNT OF ITS OWN, so it takes the worst of
    ;;; the characters written inside it -- the hardest glyph on the card
    ;;; is what decides whether the card is legible.
    check('a word takes the worst character in it', lp_strokes("w_denwa"), 13);

    check_true('a detailed kanji is worth drawing', lp_glyph_wanted("k_56fd"));
    check_false('a simple one is not', lp_glyph_wanted("k_65e5"));

    ;;; FIRST MEETING ONLY.  Reading 聞 at terminal size is itself a
    ;;; skill, and a tutor that draws it big every time is one the
    ;;; student never has to learn it from.
    lp_journal <> [[% "k_56fd", "read", 1, "wrong", 900, lp_now_ms() %]]
        -> lp_journal;
    check_false('but only the first time it is met', lp_glyph_wanted("k_56fd"));
    [] -> lp_journal;
    check_true('met again on a clean journal', lp_glyph_wanted("k_56fd"));

    ;;; It is an aid, which means it can be refused.
    lp_aid_set("glyph", false).erase;
    check_false('and the student can turn it off', lp_glyph_wanted("k_56fd"));
    lp_aids_reset();
    check_true('and back on', lp_glyph_wanted("k_56fd"));
else
    printf(';;; imported content not built -- the big glyph not checked\n');
endif;

glyphuser -> lp_user; glyphjournal -> lp_journal;

;;; ------------------------------------------------------- placement
;;; "Go ahead and introduce yourself."  A beginner freezes; one who
;;; answers gets another question, harder, until they stop.  The point
;;; is that the teacher starts ABOVE where they expect and lets failure
;;; locate the student -- per axis, because a learner who knows 500
;;; kanji and forgets katakana is not "at" any single level.
"placer" -> lp_user; "ja" -> lp_lang; [] -> lp_journal;

lvars axes = lp_place_axes(), ax, nm;
define ax_named(nm) -> a;
    lvars nm, a = false, x;
    for x in lp_place_axes() do if x(1) = nm then x -> a; return endif endfor;
enddefine;

check_true('the exit criteria give the axes', length(axes) > 3);
check_true('recognise is one', ax_named('recognise katakana') /== false);
check_true('and so is the kanji count', ax_named('kanji') /== false);
check_false('a coverage criterion is not -- there is nothing to probe',
            ax_named('coverage') /== false);

;;; The order is the teacher's: hardest first.
;;; An axis with nothing askable anywhere sorts last and has no level
;;; at all, so compare the two that do.
lvars withlv = [% for ax in axes do
                      if lp_place_levels(ax) /== [] then ax endif endfor %];
check_true('the hardest axis comes first',
           lp_level_index(hd(lp_place_levels(hd(withlv))))
           >= lp_level_index(hd(lp_place_levels(last(withlv)))));

;;; recognise(hiragana) means the KANA, not everything carrying a
;;; hiragana form.  An imported kanji has one -- its kun reading -- so a
;;; form scan pulled all 103 into the syllabary axis.  The schema
;;; already answers this through criterion_item/2, which is why the axis
;;; asks it rather than guessing.
if lp_ilang("k_65e5") then
    lvars hira = lp_place_items(ax_named('recognise hiragana'), "preschool");
    check_false('a kanji is not a hiragana probe', member("k_65e5", hira));
    check_true('but the kana are', member("hi_a", hira));
    check('and the syllabary axis lives only at pre-school',
          lp_place_levels(ax_named('recognise hiragana')), [preschool]);
    ;;; The vocabulary axis is searched at whichever levels have a word
    ;;; worth asking about, hardest first.  WHICH levels those are is a
    ;;; fact about how much content is built -- it read [n5 preschool]
    ;;; until N4's 749 words arrived and will read [n3 n4 n5 preschool]
    ;;; the day N3 does -- so what is pinned here is the ORDER, which is
    ;;; the thing placement depends on: start hard and come down, or a
    ;;; test of twelve questions spends them all below the student.
    lvars vlv = lp_place_levels(ax_named('vocabulary')), vi, vdesc = true;
    check_true('vocabulary is searched at more than one level',
               length(vlv) > 1);
    for vi from 1 to length(vlv) - 1 do
        unless lp_level_index(vlv(vi)) > lp_level_index(vlv(vi + 1)) then
            false -> vdesc;
        endunless;
    endfor;
    check_true('while vocabulary is searched from the top down', vdesc);
    check('and comes down as far as pre-school', last(vlv), "preschool");

    ;;; Sampling spreads across a real difficulty scale where there is
    ;;; one -- four probes along a frequency rank instead of 103.
    lvars ks = lp_place_sample(lp_place_items(ax_named('kanji'), "n5"), 4);
    check('four probes, not a hundred and three', length(ks), 4);
    check_true('spread across the scale rather than bunched',
               lp_rank_of(last(ks), "freq") - lp_rank_of(hd(ks), "freq") > 200);
else
    printf(';;; imported content not built -- kanji axis not checked\n');
endif;

;;; Where there is no scale, the confusable ones come first.  A katakana
;;; test made of ア and ヲ certifies everybody.
lvars kat = lp_place_sample(lp_place_items(ax_named('recognise katakana'),
                                           "preschool"), 4), k;
check('four katakana probes', length(kat), 4);
lvars allconf = true;
for k in kat do unless lp_confs(k) /== [] then false -> allconf endunless endfor;
check_true('every one of them is half of a confusable pair', allconf);

;;; An axis settles once the sample is in -- or once everything there is
;;; has been asked.  skill(mora_count) has exactly one askable item, and
;;; a driver looping on lp_place_next would otherwise ask about it
;;; forever.
lvars small = ax_named('skill mora_count');
if small and lp_place_items(small, "preschool") /== [] then
    lvars i;
    for i in lp_place_items(small, "preschool") do
        lp_record(i, lp_primary(i), 1, "right", 500);
    endfor;
    lvars (st0, , , ) = lp_place_state(small, "preschool");
    check('an axis smaller than the sample still settles', st0, "passed");
endif;

;;; A freeze ends an axis, which is the behaviour the whole thing is
;;; modelled on.
"placer2" -> lp_user; [] -> lp_journal;
lvars kats = lp_place_items(ax_named('recognise katakana'), "preschool");
lp_record(hd(kats), "read", 1, "skip", 900);
lvars (st1, , , f1) = lp_place_state(ax_named('recognise katakana'), "preschool");
check('one freeze is not yet a verdict', st1, "untested");
lp_record(hd(tl(kats)), "read", 1, "skip", 900);
lvars (st2, , , f2) = lp_place_state(ax_named('recognise katakana'), "preschool");
check('two freezes end it', st2, "failed");
check('and it is the freezes that did it', f2, 2);

;;; The descent, and the thing that makes it cheap: passing high means
;;; nothing below gets asked.
if lp_ilang("k_65e5") then
    "placer3" -> lp_user; [] -> lp_journal;
    lvars vs = lp_place_sample(lp_place_items(ax_named('vocabulary'), "n5"), 4);
    for k in vs do lp_record(k, lp_primary(k), 1, "right", 800) endfor;
    lvars (stv, , , ) = lp_place_state(ax_named('vocabulary'), "n5");
    check('passing at the top settles the axis', stv, "passed");
    lvars r, found = false;
    for r in lp_place_report() do
        if r(1) = 'vocabulary' then r -> found endif;
    endfor;
    check('and it is placed there', found(2), "n5");
endif;

;;; lp_place_next never offers the same item twice: sampling the whole
;;; set each time returns the same head every time.
"placer4" -> lp_user; [] -> lp_journal;
lvars seen = [], a2, l2, its2, n2;
for n2 from 1 to 6 do
    lp_place_next() -> (a2, l2, its2);
    quitunless(a2);
    quitif(its2 == []);
    check_false('an item is never offered twice', member(hd(its2), seen));
    seen <> [% hd(its2) %] -> seen;
    lp_record(hd(its2), lp_primary(hd(its2)), 1, "right", 700);
endfor;

;;; And the level is DERIVED: the lowest rung with something unsettled.
check_true('a fresh student is placed at the bottom',
           lp_place_level() == "preschool" or lp_place_level() == false);

;;; With no rank and no confusable partner, the sample is SPREAD: the
;;; English words have neither, and four from the front of the file was
;;; people, family, father, mother.
procedure();
    dlocal lp_lang = "en";
    lvars a, pool = [], smp, i, far = 0;
    for a in lp_place_axes() do
        if a(1) = 'vocabulary' then lp_place_items(a, "a1") -> pool endif;
    endfor;
    if length(pool) > 40 then
        lp_place_sample(pool, 4) -> smp;
        check('four are asked', length(smp), 4);
        for i in smp do
            unless member(i, [% pool(1), pool(2), pool(3), pool(4),
                                pool(5), pool(6), pool(7), pool(8) %])
            then far + 1 -> far endunless;
        endfor;
        check_true('and not the first four in the file', far >= 3);
    endif;
endprocedure();

;;; A PASS COUNTS DOWNWARD, and is taken to mean something.  The student
;;; who knows everything up to a rung and nothing past it: every question
;;; at or below it right, a freeze above.
define sit_interview(knows) -> asked;
    lvars knows, asked = 0, a, l, its, i;
    repeat
        lp_place_next() -> (a, l, its);
        quitunless(a);
        quitif(its == []);
        hd(its) -> i;
        lp_record(i, lp_primary(i), 1,
                  if lp_level_index(lp_ilevel(i)) <= lp_level_index(knows)
                  then "right" else "skip" endif, 800);
        asked + 1 -> asked;
        quitif(asked > 80);
    endrepeat;
enddefine;

"placer5" -> lp_user; [] -> lp_journal;
lvars p5 = sit_interview("preschool"), p5top = false, p5l, p5a, p5took, p5e,
      p5clean = true, p5i, p5r;
check_true('the interview ends', p5 < 80);
for p5l in lp_levels(lp_lang) do
    for p5a in lp_place_axes() do
        if lp_place_items(p5a, p5l) /== []
        and lp_level_index(p5l) > lp_level_index("preschool")
        and not(p5top) then p5l -> p5top endif;
    endfor;
endfor;
;;; the rung above pre-school if the graph has one, or pre-school if not
check('whoever knows pre-school is placed just above it',
      lp_place_level(), p5top or "preschool");
lp_place_credit() -> p5took;
check_true('and pre-school is taken as known', p5took > 60);
check_true('a kana never asked about is known', lp_mastered("hi_a") or lp_asked("hi_a") > 0);
check_true('so the hiragana roll-up opens', lp_mastered("hiragana_all"));
for p5e in lp_journal do
    if p5e(4) /== "right" and lp_mastered(p5e(1)) then false -> p5clean endif;
endfor;
check_true('nothing missed in the interview is taken on trust', p5clean);
false -> p5i;
for p5a in lp_items do
    if not(p5i) and lp_ilang(p5a) == lp_lang and lp_asked(p5a) == 0
    and lp_review_of(p5a, lp_primary(p5a)) then p5a -> p5i endif;
endfor;
lp_review_of(p5i, lp_primary(p5i)) -> p5r;
check('what is on trust goes on the review ladder, late', p5r(1), 3);
check_true('to be checked on a later day', p5r(2) > lp_now_ms());
check_true('and is counted as on trust', lp_place_on_trust() > 0);
if member("hear", lp_channels(p5i)) then
    check('by ear it is one answer short, not mastered',
          lp_bel(p5i, "hear"), INFERRED_CAP);
endif;
check('crediting twice credits nothing', lp_place_credit(), 0);

;;; and the one who knows nothing is still placed at the bottom
"placer6" -> lp_user; [] -> lp_journal;
sit_interview(false).erase;
check('a beginner is placed at the bottom', lp_place_level(), "preschool");
check('and nothing is taken on trust', lp_place_credit(), 0);

;;; ------------------------------------------------- inferred evidence
;;; Reading 誕生日 says something about 日 without the student ever being
;;; asked about 日.  The DAG is what makes that free -- and the cap is
;;; what keeps it in check, because the inference is sometimes false:
;;; 大人 is おとな and decomposes into neither 大 nor 人.

;;; Which edges carry an inference at all.  requires/2 does not
;;; distinguish its three uses, so containment is decided from the forms.
if lp_ilang("k_65e5") then
    check_true('a kanji written inside a word is contained',
               lp_contains("w_tanjoubi", "k_65e5"));
    check_false('an antonym is not contained',
                lp_contains("w_mijikai", "w_nagai"));
    check_false('and neither is a skill with no written form',
                lp_contains("w_tanjoubi", "hiragana_all"));

    "inferrer" -> lp_user;
    [] -> lp_journal;
    lp_record("w_tanjoubi", "read", 1, "right", 900);
    check_true('reading the word moves the kanji it contains',
               lp_bel("k_65e5", "read") > 0.0);
    check('by as much as a check would',
          lp_bel("k_65e5", "read"), lp_bel("w_tanjoubi", "read"));
    check('but not the roll-up it also requires',
          lp_bel("hiragana_all", "read"), 0.0);
    check('and it is recorded as inferred, not as a check',
          lp_journal(1)(3), 4);

    ;;; It never reaches mastery, so the item is confirmed once on
    ;;; contact rather than taught from scratch.  That is exactly what a
    ;;; learner who already knows 500 kanji needs.
    lvars n;
    for n from 1 to 8 do lp_record("w_tanjoubi", "read", 1, "right", 900) endfor;
    check_true('the word itself masters', lp_mastered("w_tanjoubi"));
    check('the inferred kanji stops at the cap',
          lp_bel("k_65e5", "read"), INFERRED_CAP);
    check_false('so it is never treated as known', lp_mastered("k_65e5"));

    ;;; One level only: inferring transitively would compound an
    ;;; inference that is already sometimes wrong.
    check('an inference does not infer again',
          lp_bel("hiragana_all", "read"), 0.0);

    ;;; And only a CHECK infers.  A self-report must not propagate.
    "inferrer2" -> lp_user;
    lp_record("w_tanjoubi", "read", 2, "right", 0);
    check('a reported result infers nothing', lp_bel("k_65e5", "read"), 0.0);

    ;;; Nor does a wrong answer, in either direction.
    "inferrer3" -> lp_user;
    lp_record("w_tanjoubi", "read", 1, "wrong", 900);
    check('a wrong answer infers nothing', lp_bel("k_65e5", "read"), 0.0);
else
    printf(';;; imported content not built -- inference not checked\n');
endif;

;;; A CAP IS A CEILING, NOT A LEVEL IT DRAGS A BELIEF TO.  Every capped
;;; tier was a plain min(), so positive evidence about an item that was
;;; already better known than the cap DEMOTED it: an inference took a
;;; mastered item to 0.75 and "I did the homework" took it to 0.50.
;;; Found by the review ladder, which schedules on mastery and so saw
;;; items being reviewed at exactly the two caps.
"capped" -> lp_user;
[] -> lp_journal;
lvars i;
for i from 1 to 8 do lp_record("hi_a", "read", 1, "right", 100) endfor;
lvars high = lp_bel("hi_a", "read");
check_true('a checked item is well above every cap', high > TIER2_CAP);
lp_record("hi_a", "read", 4, "right", 0);
check('an inference does not demote it', lp_bel("hi_a", "read"), high);
lp_record("hi_a", "read", 2, "right", 0);
check('nor does a reported score', lp_bel("hi_a", "read"), high);
lp_record("hi_a", "read", 3, "right", 0);
check('nor does saying the homework was done', lp_bel("hi_a", "read"), high);
lp_record("hi_a", "read", 5, "right", 0);
check('nor does a machine verdict', lp_bel("hi_a", "read"), high);
check_true('and it is still mastered', lp_mastered_on("hi_a", "read"));

;;; The ceiling still holds in the direction it was written for: an item
;;; BELOW a cap cannot be carried past it, so one verified check is
;;; always what tips it over.
"capped2" -> lp_user;
for i from 1 to 12 do lp_record("hi_i", "read", 3, "right", 0) endfor;
check_true('compliance cannot pass its cap',
           lp_bel("hi_i", "read") <= TIER3_CAP);
for i from 1 to 12 do lp_record("hi_u", "read", 2, "right", 0) endfor;
check_true('a reported score cannot pass its cap',
           lp_bel("hi_u", "read") <= TIER2_CAP);
check_false('and so cannot master on its own', lp_mastered_on("hi_u", "read"));

;;; A wrong answer at a capped tier still costs, which is the asymmetry
;;; the tiers are for: weak positive evidence, ordinary negative.
"capped3" -> lp_user;
for i from 1 to 8 do lp_record("hi_e", "read", 1, "right", 100) endfor;
lvars high3 = lp_bel("hi_e", "read");
lp_record("hi_e", "read", 5, "wrong", 0);
check_true('a machine saying no still costs',
           lp_bel("hi_e", "read") < high3);

;;; The caps are the evidence policy and belong in one place.
check_true('inferred evidence cannot reach mastery', INFERRED_CAP < MASTERY);
check_true('and outranks a self-reported result', INFERRED_CAP < MASTERY
           and TIER2_CAP < MASTERY);

;;; ----------------------------------------------------- difficulty
;;; rank/3 is an ordinal difficulty proxy on a named scale.  Placement is
;;; what wants it: probing 103 kanji one at a time to find out whether
;;; somebody reads kanji is absurd, and four probes spread along a
;;; frequency rank locate them.
check('an item with no rank says so', lp_rank_of("hi_a", "freq"), false);
check('and so does an unknown scale', lp_rank_of("hi_a", "nonesuch"), false);

if lp_ilang("k_65e5") then
    check('KANJIDIC ranks 日 the commonest character',
          lp_rank_of("k_65e5", "freq"), 1);
    check('and puts it in the first school grade',
          lp_rank_of("k_65e5", "grade"), 1);
    check('with its stroke count', lp_rank_of("k_65e5", "strokes"), 4);
    check_true('a rarer character ranks higher',
               lp_rank_of("k_8033", "freq") > lp_rank_of("k_65e5", "freq"));
    ;;; the whole point: the scale orders the level
    lvars i, lo = false, hi = false;
    for i in lp_items do
        nextunless(lp_kind(i) == "grapheme" and lp_ilevel(i) == "n5");
        lvars r = lp_rank_of(i, "freq");
        nextunless(r);
        unless lo and lp_rank_of(lo, "freq") <= r then i -> lo endunless;
        unless hi and lp_rank_of(hi, "freq") >= r then i -> hi endunless;
    endfor;
    check_true('the level spans a wide range of the scale',
               lp_rank_of(hi, "freq") - lp_rank_of(lo, "freq") > 1000);
else
    printf(';;; imported content not built -- ranks not checked\n');
endif;

;;; -------------------------------------------------- probing the import
;;; The imported content is a build product, so a fresh checkout has no
;;; kanji items at all.  These run when it is there and say so when it is
;;; not; the invariant at the end of this section holds either way, and
;;; it is the one that would have caught the original bug.
if lp_ilang("k_65e5") then
    lvars (ksh, kpr, kans, kopt) = lp_question("k_65e5", lp_primary("k_65e5"));
    check('an imported kanji can be asked', ksh, "type");
    check('the prompt is the character', kpr, '日');
    check_true('its kun reading answers', member('ひ', kans));
    check_true('and so does the romaji of it', member('hi', kans));
    check_true('and its on reading, folded to hiragana', member('にち', kans));
    check_true('and the romaji of that', member('nichi', kans));

    lvars (wsh, wpr, wans, wopt) = lp_question("w_tanjoubi", lp_primary("w_tanjoubi"));
    check('an imported word can be asked', wsh, "type");
    check('the prompt is the kanji, not the kana', wpr, '誕生日');
    check('the canonical answer is the kana', hd(wans), 'たんじょうび');
    check_true('romaji answers too', member('tanjoubi', wans));
    check_true('and so does the shorter spelling', member('tanjobi', wans));
else
    printf(';;; imported content not built -- import probes not checked\n');
endif;

;;; WHAT THE RULE PROMISED, at N3 and at every rung built the same way.
;;; A reading question holds one form up and asks for another, so a word
;;; needs two.  At N5 a word may properly have one -- はい is written
;;; はい -- but every N3 and N2 pick was chosen BY a rule that said its
;;; headword is kanji the student already has, so a word at those rungs
;;; with no kanji form is a pick that did not do what it claimed.  Four were: JMdict tags 味方, 無茶, 心地 and 日和 as
;;; ateji, import.p will not teach a tagged spelling (rightly -- it is
;;; the rule that keeps 珈琲 off a beginner's card), and the pool's
;;; filter for those same tags compared JMdict's short codes against the
;;; expanded entity text and so matched nothing.  They arrived as
;;; kana-only words, the allowance above let them through as such, and
;;; nothing anywhere said that a kana-only N3 word is a contradiction.
lvars n3n = 0, n2n = 0, n3bad = [], i3, lv3;
for i3 in lp_items do
    nextunless(lp_ilang(i3) == "ja" and lp_kind(i3) == "word");
    lp_ilevel(i3) -> lv3;
    nextunless(lv3 == "n3" or lv3 == "n2");
    if lv3 == "n3" then n3n fi_+ 1 -> n3n else n2n fi_+ 1 -> n2n endif;
    unless lp_form_of(i3, "kanji") and lp_form_of(i3, "hiragana") then
        n3bad <> [^i3] -> n3bad
    endunless;
endfor;
if n3n > 0 then
    check_true('the N3 words are built', n3n > 2000);
    check_true('and the N2 words', n2n > 2000);
    check('and every one has a kanji form and a reading', n3bad, []);
else
    printf(';;; imported content not built -- N3/N2 forms not checked\n');
endif;

;;; AND THE INVARIANT THE WHOLE POOL EXISTS TO PROTECT.  Two items
;;; presenting one spelling are two sets of beliefs about one word: a
;;; student who has answered 人間 correctly is asked it again tomorrow
;;; as a word they have never seen.  import.p refuses a pick whose form
;;; the graph already holds and draft-picks.py refuses to offer one;
;;; this says the refusals worked, for every pair at once, in one pass
;;; rather than four thousand squared comparisons.
lvars kform = newproperty([], 8192, false, "perm"), kclash = [], kf, i4;
for i4 in lp_items do
    nextunless(lp_ilang(i4) == "ja" and lp_kind(i4) == "word");
    lp_form_of(i4, "kanji") -> kf;
    nextunless(kf);
    if kform(kf) then kclash <> [^kf] -> kclash else i4 -> kform(kf) endif;
endfor;
check('no two Japanese words share a kanji spelling', kclash, []);

;;; Same fixture, same reason.  Without the imported content there is no
;;; Japanese word with a kanji form at all, and then the check above has
;;; nothing to say rather than something false.
if lp_form_of("w_ningen", "kanji") then
    check('a kanji spelling already stored is found again',
          kform(lp_form_of("w_ningen", "kanji")), "w_ningen")
else
    printf(';;; imported content not built -- kanji clash fixture skipped\n')
endif;

;;; Two skills, two strictnesses, and the difference is deliberate: がっこう
;;; at pre-school is a reading-the-kana exercise so the う counts, while
;;; 学校 at N5 is a reading-the-kanji exercise where it does not.
lvars (psh, ppr, pans, popt) = lp_question("w_gakkou", lp_primary("w_gakkou"));
check('a starter word is prompted as kana', ppr, 'がっこう');
check('and accepts exactly one spelling', length(pans), 1);
check_false('so a skipped vowel is wrong there', member('gakko', pans));

;;; THE INVARIANT THE BUG BROKE.  Anything a student is expected to type
;;; must be askable; what is left over must be left over for a reason --
;;; a skill is a roll-up, a pattern is produced, a sound contrast needs
;;; audio.  A count would have gone stale; this says which kinds.
;;;
;;; AND ONE MORE REASON, from the N5 word list: a word written only in
;;; kana.  A reading question holds one form up and asks for another, so
;;; it needs two, and はい has one.  The katakana loanwords are the same
;;; shape and are asked anyway, because reading コーヒー is an exercise a
;;; learner gets wrong -- so the allowance here is narrow, and the test
;;; asserts the narrowness: no kanji, no katakana, no hand-written
;;; romaji, and a hiragana form it does have.  The 251-item bug this
;;; invariant was written for had kanji AND kana on every item, so it
;;; would still be caught.
define kana_only_word(i);
    lvars i;
    lp_kind(i) == "word" and lp_ilang(i) == "ja"
    and not(lp_form_of(i, "kanji")) and not(lp_form_of(i, "katakana"))
    and not(lp_form_of(i, "romaji")) and lp_form_of(i, "hiragana")
enddefine;

lvars i, wrong = [], kanaonly = [], sh0;
for i in lp_items do
    lp_question(i, lp_primary(i)) -> (sh0, , , );
    nextunless(sh0 == "none");
    if member(lp_kind(i), [skill pattern sound]) then
    ;;; a number heard, which like a sound has no reading question and
    ;;; is asked only where a voice has recorded it
    elseif lp_kind(i) == "counter" and lp_count_hear_part(i) then
    elseif kana_only_word(i) then kanaonly <> [^i] -> kanaonly
    else wrong <> [^i] -> wrong
    endif;
endfor;
check('every item that cannot be typed is a skill, a pattern, a sound '
      <> 'or a word written only in kana', wrong, []);

;;; And the loanwords are on the other side of that line, which is the
;;; whole reason the allowance could be kept narrow.
if lp_form_of("w_terebi", "katakana") then
    lvars (tsh, tpr, tans, ) = lp_question("w_terebi",
                                           lp_primary("w_terebi"));
    check_true('a katakana loanword is asked', tsh == "type");
    check('prompted as the katakana', tpr, 'テレビ');
    check_true('and answered in romaji', member('terebi', tans));
    check('which is also what the tutor says back, because the hiragana '
          <> 'folding of a loanword spells nothing', hd(tans), 'terebi');
    check_false('never by copying the prompt back',
                member('テレビ', tans));
    check_true('while a kana-only word has no question at all',
               member("w_hai", kanaonly) or not(lp_form_of("w_hai", "hiragana")));
else
    printf(';;; imported content not built -- loanword probe not checked\n');
endif;

;;; -------------------------------------------------------- the catalogue
lvars r = lp_resource_for("s_r_l");
check_true('the catalogue points at a resource', r and hd(r) == "r_minimal_rl");
check('and records when it was last checked',
      hd(tl(tl(tl(tl(tl(r)))))) sys_>< '', '2026-10-19');




;;; --------------------------------- characters that are not syllables
;;; kana/5 holds the kana that stand for a mora ON THEIR OWN.  It does
;;; not hold っ, ゃ, ゅ, ょ, the small vowels or ー -- and
;;; recognise(hiragana) is measured over kana/5, so a criterion named
;;; "recognise hiragana" has in fact been measuring "recognise the
;;; syllabary" since the file was written.
;;;
;;; They do not belong in the table: a gojuon grid has no cell for them,
;;; they have no reading of their own, and `type the romaji` cannot ask
;;; about ゃ because ゃ and や are both `ya`.  What was missing is the
;;; declaration -- and now the check.
check('ゃ is declared, and says which skill covers it',
      lp_modifier_of('ゃ'), "youon");
check('ょ too', lp_modifier_of('ょ'), "youon");
check('and the katakana twins', lp_modifier_of('ョ'), "youon");
check('っ is a beat of silence, so mora_sokuon covers it',
      lp_modifier_of('っ'), "mora_sokuon");
check('ー is a beat of the vowel before it',
      lp_modifier_of('ー'), "mora_long_vowel");

;;; Declared although nothing uses one yet, because the first katakana
;;; loanword with a ファ in it should not be the thing that breaks the
;;; check.
check('the small vowels are declared ahead of need',
      lp_modifier_of('ァ'), "youon");

;;; A full-size kana is not a modifier -- it is in the table.
check_false('や is not a modifier', lp_modifier_of('や'));
check_false('nor is あ', lp_modifier_of('あ'));
check_false('and neither is something that is not kana at all',
            lp_modifier_of('Z'));

;;; Not a character of the script at all: the blank in a sentence
;;; pattern.  form(p_kore_wa_desu, hiragana, 'これは___です') -- a
;;; pattern's form is a TEMPLATE and not a word, and the check reported
;;; its underscores as unknown kana, which is how this one was found.
check('the comma is declared, for the phrases that ask two things',
      lp_modifier_of('、') /== false, true);
check('the pattern placeholder is declared', lp_modifier_of('_'),
      "placeholder");

;;; Every character of every written form is either a kana the graph
;;; holds or a modifier it declares.
check('the graph is clean', lp_undeclared_kana(), []);

;;; And the check FIRES.  A test that only ever sees a clean graph is a
;;; test of nothing -- so put a character in a form that nothing teaches
;;; and nothing checks, and watch it come back.
;;; Prepended, not appended: lp_form_of returns the FIRST pair with a
;;; matching script, so a second hiragana form on the end is a form
;;; nothing ever reads -- which is how the first version of this test
;;; managed to inject a bad character and still see a clean graph.
[[% "hiragana", 'ゐねこ' %]] <> lp_forms("w_neko") -> lp_forms("w_neko");
lvars dirty = lp_undeclared_kana();
check('an undeclared kana is reported', length(dirty), 1);
check_true('and the report names the character',
           issubstring('ゐ', hd(dirty)) /== false);
check_true('and the item it is in',
           issubstring('w_neko', hd(dirty)) /== false);
lp_index();                             ;;; put the graph back
check('clean again', lp_undeclared_kana(), []);

;;; lp_check returns both: check(graph) proves the SHAPE of the graph and
;;; this proves the CONTENT of its forms.
check('and lp_check carries both', lp_check(), []);

;;; ------------------------------------------------------------ morae
;;; A mora is a unit of TIME, and --audit called skill(mora_count) and
;;; skill(mora_sokuon) `thin` over a set of one item -- あ -- which
;;; cannot demonstrate beat counting whatever a student does with it.
;;; The obvious reading was "timing needs audio".  It does not:
;;; PRODUCING correct timing needs a microphone, but KNOWING how many
;;; beats a word has is a reading question with a number for an answer.

;;; The two rules that make the question worth asking.  きょう looks like
;;; three characters and is two beats; きって looks like three and is
;;; three.  A student who gets both right has the thing the criterion is
;;; named for.
check('きょう is two beats, not three', lp_morae('きょう'), 2);
check('きって is three, not two', lp_morae('きって'), 3);
check('がっこう is four', lp_morae('がっこう'), 4);
check('ちょっと is three', lp_morae('ちょっと'), 3);
check('ほん is two, because ん is its own beat', lp_morae('ほん'), 2);
check('コーヒー is four, because ー is a beat', lp_morae('コーヒー'), 4);
check('みず is two', lp_morae('みず'), 2);
check('a single kana is one', lp_morae('あ'), 1);
check('and nothing is none', lp_morae(''), 0);

;;; Small ゃゅょ join the kana before them and add no beat.  Small っ is
;;; NOT one of them -- it is a beat, of silence, and that is the whole of
;;; skill(mora_sokuon).
check_true('small ゃ combines', lp_small_kana(16:3083));
check_true('and small ぃ', lp_small_kana(16:3043));
check_true('and their katakana twins', lp_small_kana(16:30E3));
check_false('small っ does not -- it is a beat', lp_small_kana(16:3063));
check_false('nor does a full-size や', lp_small_kana(16:3084));

;;; ---------------------------------------------- what exercises what
check_true('がっこう has a sokuon', lp_kana_feature('がっこう', "sokuon"));
check_false('みず does not', lp_kana_feature('みず', "sokuon"));
check_true('きょう has a youon', lp_kana_feature('きょう', "youon"));
check_false('きって does not', lp_kana_feature('きって', "youon"));
check_true('ほん has a moraic n', lp_kana_feature('ほん', "moraic_n"));
check_false('ひと does not', lp_kana_feature('ひと', "moraic_n"));

;;; The long-vowel test is the one that went wrong.  いえ is `ie`: two
;;; vowels, and two DIFFERENT ones -- い then え, two beats of two
;;; sounds, no length anywhere.  The first version took any adjacent
;;; pair and duly offered いえ as a long-vowel exercise.
check_false('いえ is not a long vowel', lp_kana_feature('いえ', "long_vowel"));
check_true('おおきい is', lp_kana_feature('おおきい', "long_vowel"));
check_true('and がっこう, spelled おう', lp_kana_feature('がっこう', "long_vowel"));
check_true('and せんせい, spelled えい', lp_kana_feature('せんせい', "long_vowel"));
check_true('and コーヒー, spelled with ー', lp_kana_feature('コーヒー', "long_vowel"));

;;; `any` is two beats or more, because "how many beats" asked of a
;;; one-beat word is not a question.
check_true('ひと is material', lp_kana_feature('ひと', "any"));
check_false('あ is not', lp_kana_feature('あ', "any"));

;;; -------------------------------------------------- the question
;;; A skill with a probe is measured over ITSELF: the answers accumulate
;;; against the skill and the material varies every time.  A skill
;;; without one is measured over what it rolls up over.
check_true('mora_count carries a probe', lp_probe_of("mora_count"));
check_false('dakuten does not -- reading the voiced kana IS the evidence',
            lp_probe_of("dakuten"));
;;; The criterion as a TERM, off the ladder.  lp_ask takes a Prolog
;;; term and not the word that prints like one, which is a distinction
;;; this suite has tripped over twice now.
define crit_named(name) -> c;
    lvars name, e, c = false;
    for e in lp_exits do
        if lp_term_str(hd(tl(tl(e)))) = name then
            hd(tl(tl(e))) -> c; return
        endif;
    endfor;
enddefine;

check('so mora_count is measured over itself',
      lp_ask(crit_named('skill(mora_count)'), "criterion_items", 1),
      [mora_count]);
check_true('while dakuten is measured over the voiced kana',
           length(lp_ask(crit_named('skill(dakuten)'),
                         "criterion_items", 1)) >= 46);

lvars (msh, mpr, man, mop) = lp_question("mora_count", lp_primary("mora_count"));
check('it can be asked', msh, "count");
check_true('with a word for a prompt', length(mpr) > 0);
check('and a number for an answer', length(man), 1);
check_true('which is the beats of that word',
           hd(man) = (lp_morae(mpr) sys_>< ''));
check_true('and the skill is drillable, which it never was before',
           lp_drillable("mora_count"));

;;; The material is drawn from the graph, so a content build that adds a
;;; thousand words adds a thousand questions.
check_true('there is material', length(lp_mora_material("mora_count")) > 20);
check_true('sokuon material is narrower',
           length(lp_mora_material("mora_sokuon"))
           < length(lp_mora_material("mora_count")));
check_true('and every piece of it has a sokuon in it',
           [% lvars i; for i in lp_mora_material("mora_sokuon") do
                  unless lp_kana_feature(lp_form_of(i, "hiragana"), "sokuon")
                  then i endunless endfor %] == []);

;;; At this level or below.  The question is about beats and not about
;;; meaning, but it is still asked in kana, and showing a pre-school
;;; student an N5 word is showing them characters they have not met.
check_true('nothing above the level is used as material',
           [% lvars i; for i in lp_mora_material("mora_count") do
                  unless lp_level_index(lp_ilevel(i)) <= 0 then i endunless;
              endfor %] == []);

;;; Rotated by how often the SKILL has been asked, so a student meets a
;;; different word each time and the tutor remembers nothing -- the
;;; journal already knows.
"morauser" -> lp_user; [] -> lp_journal;
lvars first = lp_mora_item("mora_count");
lp_record("mora_count", "read", 1, "right", 900);
check_true('the next asking uses different material',
           lp_mora_item("mora_count") /== first);

;;; ------------------------------------------------- what it unblocked
;;; One item, many questions.  Counting the item would call the
;;; criterion thin when it is not -- and the reverse matters more: when
;;; the material runs to one word, the criterion IS thin.
check('a kana is one question', lp_probe_breadth("hi_a"), 1);
check_true('a probed skill is as many as there is material',
           lp_probe_breadth("mora_count") > 20);


;;; ------------------------------------------------------- syllables
;;; The English half of the mora idea, and the same mistake underneath.
;;; A Japanese speaker says ドッグ for `dog` -- three beats where English
;;; has one syllable -- because Japanese cannot end a syllable in a
;;; consonant and puts a vowel there instead.
"en" -> lp_lang; "preschool" -> lp_level;

;;; One per vowel nucleus.  The five diphthongs are two symbols and one
;;; nucleus: counting SYMBOLS makes `child` two syllables.
check('child is one syllable, not two', lp_syllables('/tʃaɪld/'), 1);
check('friend is one', lp_syllables('/frɛnd/'), 1);
check('people is two', lp_syllables('/pˈipəl/'), 2);
check('family is three', lp_syllables('/fˈæməli/'), 3);
check('part-time is two, across the diphthong',
      lp_syllables('/pˈɑrttˈaɪm/'), 2);
check('excited is three', lp_syllables('/ɪksˈaɪtəd/'), 3);
check('outlet is two, and aʊ is one nucleus',
      lp_syllables('/ˈaʊtlˌɛt/'), 2);
check('complaint is two, and eɪ is one', lp_syllables('/kəmplˈeɪnt/'), 2);
check('a vowel hiatus is NOT a diphthong',
      lp_syllables('/aɪdˈiə/'), 3);
check('and nothing is none', lp_syllables('//'), 0);

;;; final_consonants carries a probe, so it is measured over itself.  It
;;; used to be measured over s_final -- a `hear` item -- so --audit
;;; called it needs_audio and two of this rung's three criteria were
;;; unreachable.
check_true('final_consonants carries a probe',
           lp_probe_of("final_consonants"));
check('and it is a syllable question, not a mora one',
      lp_probe_kind("final_consonants"), "syllables");

;;; The material is an item with BOTH pronunciations where the katakana
;;; takes more beats.  An item where the two agree would be a question
;;; with nothing in it.
;;;
;;; The IPA comes from CMUdict, so these need the content build -- which
;;; is the correct state of the criterion too: without the import,
;;; final_consonants has no material and --audit says so.
if lp_form_of("t_mansion", "ipa") then
    lvars enm = lp_probe_material("final_consonants");
    check_true('there is material', enm /== []);
    check_true('every piece of it has a katakana that takes longer',
               [% lvars i; for i in enm do
                      unless lp_morae(lp_form_of(i, "katakana"))
                             > lp_syllables(lp_form_of(i, "ipa"))
                      then i endunless endfor %] == []);

    ;;; The question is the English word, and the answer its syllables.
    lvars (esh, epr, ean, eop) = lp_question("final_consonants", lp_primary("final_consonants"));
    check('it can be asked', esh, "count");
    check_true('with an English word for a prompt', length(epr) > 0);
    check('and one number for an answer', length(ean), 1);

    ;;; THE WRONG ANSWER WORTH NAMING.  A Japanese speaker asked how
    ;;; many syllables `slim` has will answer four, because スマート has
    ;;; four beats -- and that is not a guess, it is the katakana box
    ;;; answered correctly.  So it is a near miss, and the tutor says
    ;;; which count they gave: a verdict that only says `no` teaches
    ;;; nothing, because they already know they got it wrong and not why.
    lvars first = lp_mora_item("final_consonants"),
          fk = lp_form_of(first, "katakana");
    check_true('the katakana count is diagnosed',
               lp_count_near("final_consonants",
                             lp_morae(fk) sys_>< '') /== false);
    check('and names the katakana they counted',
          lp_count_near("final_consonants", lp_morae(fk) sys_>< '') sys_>< '',
          fk sys_>< '');
    check_false('a number that is neither is just wrong',
                lp_count_near("final_consonants", '99'));
    check_false('and a Japanese mora question is not diagnosed this way',
                lp_count_near("mora_count", '3'));
else
    printf(';;; cmudict not built -- the syllable probe not checked\n');
endif;

;;; ------------------------------------- a gate nothing can open
;;; lp_mastered reads the GATE channel, and for a sound the gate is
;;; `hear` -- outside VERIFIABLE, so a sound can never be mastered, so
;;; anything requiring one was locked for ever.  All twelve English
;;; contrasts are sounds.  The symptom was not a bad measurement: the
;;; English pre-school rung had NOTHING READY, ever.
check_false('a sound cannot be mastered, by construction',
            lp_verifiable(lp_primary("s_final")));
;;; lp_unverifiable/1 is a Prolog predicate and not a Pop-11 procedure,
;;; so it is tested by what it does rather than by calling it: the rung
;;; it unlocked.
check_true('while a word can be, so a word still gates',
           lp_verifiable(lp_primary("t_mansion")));

"gatekeeper" -> lp_user;
check_true('and the English rung now has something ready',
           length(lp_plan()) > 0);
check_true('including the skill whose prerequisite is a sound',
           member("final_consonants", lp_plan()));

;;; What it does NOT do is let anybody pass anything.  The criterion is
;;; still measured, the sound is still unmastered, and sound_contrasts
;;; is still unreachable.
check_false('the sound is still not known', lp_mastered("s_final"));

"ja" -> lp_lang; "preschool" -> lp_level;


;;; ------------------------------------------------------- coverage
;;; Nation's measure, and the thing three English rungs were held closed
;;; by: coverage(reading, 0.95) means "the words you know account for
;;; 95% of the words on the page".  It was `unmeasured` for as long as
;;; the graph had no frequency data, and inventing a number to fill the
;;; gap would have produced one that looked like the others and was not.
"en" -> lp_lang; "a1" -> lp_level;

;;; `reading` is the read channel and `listening` the hear one, which is
;;; the whole reason the ladder carries two of them.
check('reading is read', lp_cov_channel("reading"), "read");
check('listening is hear', lp_cov_channel("listening"), "hear");

if lp_freq_count() > 0 then
    ;;; A rank says WHERE a word sits; a frequency says how much of the
    ;;; text it is.  `the` and the fifty-thousandth word are one rank
    ;;; apart from their neighbours and four orders of magnitude apart
    ;;; in how much text they cover, which is why rank/3 could not do
    ;;; this job.
    check_true('a common word carries a big count',
               lp_freqs("e_water") > 1000);
    check_true('and a rank as well',
               lp_rank_of("e_water", "opensubtitles_en") > 0);

    lvars (cf, cn, cs) = lp_coverage("read", true);
    check('the scale names the corpus, because the corpus is the meaning',
          cs, "opensubtitles_en");
    check_true('and some text is covered', cf > 0.0);
    check_true('over the words that carry a frequency', cn > 0);

    ;;; The DENOMINATOR is the whole corpus and not the words we happen
    ;;; to teach.  Dividing by our own vocabulary would give a figure
    ;;; that only ever goes up and would read as progress, not coverage.
    ;;;
    ;;; A THRESHOLD CANNOT SAY THAT, which took two tries to learn here:
    ;;; this asked for under 20% because 519 content words carried 13.57%,
    ;;; and the line above asked for under 50% for the same reason.  33
    ;;; function words took the figure to 55% in an afternoon -- that is
    ;;; the tranche working, and both checks called it a failure.
    ;;;
    ;;; What the divisor claim actually implies is that the figure is a
    ;;; proper fraction of something larger than the graph: the corpus has
    ;;; 50,000 entries and the graph teaches a thousand-odd words, so
    ;;; coverage cannot be all of it however much curation happens.  A
    ;;; self-referential denominator would read 1.0 the moment the last
    ;;; taught word was mastered.
    check_true('a fraction of the corpus, and not of our own word list',
               cf > 0.0 and cf < 1.0);

    ;;; A student who has mastered nothing covers nothing, however much
    ;;; the graph holds.
    "nobodyatall" -> lp_user;
    lvars (mf, mn, ms) = lp_coverage("read", false);
    check('a student who knows nothing covers nothing', round(mf * 100), 0);
    check('and knows no words', mn, 0);
    check_true('although the scale is still known', ms /== false);

    ;;; Master them all and the student reaches what the content allows,
    ;;; which is the number --audit reports as reachable.
    lvars i;
    for i in lp_items do
        if lp_ilang(i) == "en" and lp_freqs(i) > 0 then
            MASTERY -> lp_beliefs(lp_bkey(lp_user, i, "read"));
        endif;
    endfor;
    lvars (af, an, as) = lp_coverage("read", false);
    check('mastering everything reaches what the content allows',
          round(af * 100), round(cf * 100));
    check_true('over every word that carries a frequency', an == cn);

    ;;; :status says it in words, from the same numbers.
    "b1" -> lp_level;
    lvars crow = false, r;
    for r in lp_status_rows() do
        if issubstring('coverage', r(1)) == 1 then r -> crow endif;
    endfor;
    check_true('a coverage criterion reaches :status', crow);
    check('and is measured rather than deferred', crow(2), "covered");
    check_true('the wording carries the corpus',
               issubstring('opensubtitles_en', lp_status_text(crow)) /== false);
    check_true('and the target', issubstring('95', lp_status_text(crow)) /== false);
else
    printf(';;; frequency not built -- coverage not checked\n');
endif;

"ja" -> lp_lang; "preschool" -> lp_level;

;;; ------------------------------------------------------- the audit
;;; --check proves the graph is CONSISTENT; it says nothing about
;;; whether the ladder can be climbed.  exit(ja, n1, kanji(2230, read))
;;; is perfectly consistent against 103 kanji and simply unreachable.
lvars arows = lp_audit();
check('one row per exit criterion', length(arows), length(lp_exits));

define arow(lang, level, name) -> r;
    lvars lang, level, name, e;
    false -> r;
    for e in arows do
        if e(1) == lang and e(2) == level
        and lp_term_str(e(3)) = name then e -> r; return endif;
    endfor;
enddefine;

;;; Every hiragana is askable, so the criterion over them is real.  The
;;; count is taken from the graph rather than written here: it was 46
;;; until the voiced kana arrived, and a literal would have made that a
;;; test failure rather than a fact.
lvars ah = arow("ja", "preschool", 'recognise(hiragana)');
check_true('hiragana is a criterion that exists', ah);
check('every hiragana in the set can be asked', ah(6), ah(5));
check_true('which is more than the 46 base kana', ah(5) > 46);
check('so it is reachable', ah(4), "ok");

;;; A skill is measured over WHAT IT ROLLS UP OVER, not over itself.
;;; Answering with the skill item gave a set of one unaskable thing, so
;;; three of the five Japanese pre-school criteria reported 0% over 0
;;; answers for ever and could not be met.  No row may say no_probe.
lvars ad = arow("ja", "preschool", 'skill(dakuten)');
check_true('the dakuten skill expands to something askable', ad(6) > 0);
check_false('and is no longer a criterion with no probe', ad(4) == "no_probe");

;;; mora_sokuon requires mora_count, which is itself a skill -- so one
;;; level of expansion would swap one unaskable item for another.
lvars asok = arow("ja", "preschool", 'skill(mora_sokuon)');
check_true('a skill of a skill expands all the way down', asok(6) > 0);

;;; With the content built, nothing anywhere is a criterion with no
;;; probe.  WITHOUT it, final_consonants is one -- its material is the
;;; loanword traps and their pronunciations come from CMUdict -- and
;;; that is the verdict's documented second meaning: "a bug, OR an
;;; unbuilt import".  So the assertion is guarded on the thing it
;;; depends on rather than weakened to cover both.
if lp_form_of("t_mansion", "ipa") then
    check_false('nothing anywhere is a criterion with no probe',
                [% lvars e; for e in arows do
                       if e(4) == "no_probe" then lp_term_str(e(3)) endif
                   endfor %] /== []);
else
    printf(';;; cmudict not built -- final_consonants is rightly no_probe\n');
endif;

;;; The dakuten skill is now measured over every voiced kana rather than
;;; over か, which could not demonstrate the contrast it is named for.
check('dakuten is reachable', ad(4), "ok");
check_true('over every voiced pair, both scripts', ad(6) >= 46);

;;; Thin is not a bug and not an ok: it is a percentage over so few
;;; DISTINCT QUESTIONS that passing says very little.  skill(mora_count)
;;; was thin, over a set of one item -- あ -- that could not demonstrate
;;; beat counting at all; it now carries a generated probe and is asked
;;; about every word in the graph with two beats or more.
lvars amc = arow("ja", "preschool", 'skill(mora_count)');
check('a skill with a probe is one item', amc(5), 1);
check_true('and many questions', amc(6) > 20);
check('so it is reachable', amc(4), "ok");

;;; Which is the whole of what `thin` now counts: questions, not items.
;;; The reverse is what matters -- when the material runs to one word the
;;; criterion IS thin, and nothing else would say so.
check_true('a thin verdict needs few QUESTIONS, not few items',
           [% lvars e; for e in arows do
                  if e(4) == "thin" and e(6) >= AUDIT_THIN then e endif;
              endfor %] == []);

;;; A count criterion reports the shortfall rather than a percentage of
;;; a student who has never been shown the content.
;;;
;;; WHICHEVER COUNT IS SHORT, and not a named one.  This asked about
;;; kanji(2230, read) at N1 for as long as N1's kanji were unimported,
;;; which is the shelf life of naming a criterion for being empty: the
;;; whole kanji column reads ok now and the row it chose went with it.
;;; What is checked is the shape of a short verdict, which is a promise
;;; about the report and not about how much curation has happened.
lvars ashort = false, aok = false, ae;
for ae in arows do
    nextunless(ae(7));                      ;;; a count criterion, so it has one
    if ae(4) == "short" and ashort == false then ae -> ashort endif;
    if ae(4) == "ok" and aok == false then ae -> aok endif;
endfor;
check_true('some count criterion is short, or this check is spent',
           ashort /== false);
check_true('and what it wants is the number the criterion names',
           ashort /== false and ashort(7) > 0);
check_true('and it holds fewer than that, which is what short means',
           ashort /== false and ashort(6) < ashort(7));

;;; The other verdict, on the same field: a criterion that is met is met
;;; BY the count, so what it holds is at least what it wanted.  Between
;;; them these two say the comparison runs the right way round, which a
;;; single row cannot.
check_true('and a count that is ok holds at least what it wanted',
           aok == false or aok(6) >= aok(7));

;;; Counts are cumulative: kanji(2230) at N1 means every kanji through
;;; N1, so the pool is this level and below rather than this level only.
lvars a50 = arow("ja", "preschool", 'vocabulary(50, read)'),
      a800 = arow("ja", "n5", 'vocabulary(800, read)');
check_true('the N5 word pool includes the pre-school words',
           a800(6) >= a50(6));

;;; A listening criterion is not a failing reading criterion.  lp_question
;;; asks on the gate channel only, so a word's `hear` belief can never be
;;; moved by a probe -- which is the limit of the build, not of the
;;; student.
lvars ahear = arow("ja", "preschool", 'vocabulary(50, hear)');
check('a hear criterion needs audio', ahear(4), "needs_audio");
check('nothing on it can be asked', ahear(6), 0);
check_true('although the words are there', ahear(5) > 0);
check_true('probeable agrees', lp_probeable("w_neko", "read"));
check_false('and refuses the channel nothing can check',
            lp_probeable("w_neko", "hear"));

;;; The sound contrasts are not a missing probe either -- the probe is
;;; not missing, the microphone is.  Reported as a bug the first time
;;; this ran, which was wrong.
;;;
;;; Thirteen since s_ts was added for `presents` against `presence`; it
;;; was twelve, and the number is checked rather than the shape because
;;; a contrast that stopped being counted without anyone noticing is the
;;; failure this guards against.
lvars asc = arow("en", "preschool", 'sound_contrasts');
check('sound contrasts need audio', asc(4), "needs_audio");
check('all thirteen are in the graph', asc(5), 13);

;;; coverage/2 held three English rungs closed for as long as nothing
;;; measured it.  With the frequency import it is arithmetic: what the
;;; mastered words account for, over what the corpus accounts for.
;;; Without it, `unmeasured` is still the correct answer.
lvars acov = arow("en", "b1", 'coverage(reading, 0.95)');
"en" -> lp_lang;
if lp_freq_count() > 0 then
    check('coverage is measured, and short', acov(4), "short");
    check_true('over the words that carry a frequency', acov(5) > 0);
    check('and the target is a percentage', acov(7), 95);
    check_true('a percentage nobody is near yet', acov(6) < 95);
else
    check('coverage is unmeasured without the frequency build',
          acov(4), "unmeasured");
    check('with no item set', acov(5), 0);
endif;
"ja" -> lp_lang;

;;; Every verdict is one of the seven, so a client can switch on it.
check_false('no verdict is outside the set',
            [% lvars e; for e in arows do
                   unless member(e(4), [ok thin short unrendered no_probe
                                        needs_audio unmeasured])
                   then e(4) endunless
               endfor %] /== []);

;;; --------------------------------------------------- rung by rung
;;; A criterion at a time is not enough.  --audit walks lp_exits, so a
;;; rung that declares NO criterion produces no rows and is invisible --
;;; which is how en/a1 came to be a room with no door and had to be
;;; found by hand, and how en/c1 still was.
lvars rungs = lp_audit_rungs();
check('one row per rung of every ladder', length(rungs), length(lp_ladders));
check_true('and every rung declares at least one exit criterion',
           [% lvars r; for r in rungs do
                  if r(3) == 0 then r(2) endif endfor %] == []);
check_true('which check(graph) now refuses to let slide',
           [% lvars v; for v in lp_check() do
                  if issubstring('level_without_exit', lp_term_str(v)) /== false
                  then v endif endfor %] == []);

;;; A rung is left by meeting EVERY criterion on it, so one criterion
;;; nothing can measure closes it as surely as having none.
define rung(lang, level) -> r;
    lvars lang, level, e;
    false -> r;
    for e in rungs do
        if e(1) == lang and e(2) == level then e -> r; return endif;
    endfor;
enddefine;

;;; Japanese pre-school is reachable on everything that can be typed and
;;; is held open by one listening criterion -- which is the documented
;;; state of this build, not a defect in the ladder.
check('ja preschool is blocked only by audio',
      rung("ja", "preschool")(4), "needs_audio");

;;; And so is English pre-school, now that it has a criterion a learner
;;; can finish without a voice.  Blocked only by audio is NOT the same
;;; as blocked: the engine excuses a criterion nothing here can measure
;;; and moves the student up, so --audit saying `not yet` of this rung
;;; contradicted it.  It now reports both answers -- the rung can be
;;; left, and part of it will not have been measured when it is.
check('which is four criteria, not three', rung("en", "preschool")(3), 4);
;;; Only by audio WHEN THE PRONUNCIATIONS ARE BUILT.  final_consonants
;;; counts the syllables of a katakana form against the English one,
;;; and the English one is an IPA form the cmudict import attaches -- so
;;; without graph/en/generated/ that criterion has no probe at all, and
;;; the rung says so rather than blaming the microphone.  Both answers
;;; are right about the build they are measuring, which is why the
;;; guard is on the form and not on a flag.
if lp_form_of("t_mansion", "ipa") then
    check('en preschool is blocked only by audio too',
          rung("en", "preschool")(4), "needs_audio");
else
    check('without the pronunciations it is the probe that is missing',
          rung("en", "preschool")(4), "no_probe");
endif;

;;; B1 declared one criterion, coverage(reading, 0.95), and nothing
;;; measures coverage -- the same missing door A1 had, differently
;;; disguised.  It has counts now, between A2's 1000 and B2's 5000.
check_true('b1 has more than its coverage criterion',
           rung("en", "b1")(3) > 1);
check('and c1 has an exit at all', rung("en", "c1")(3) > 0, true);

;;; The audit must not disturb the globals it borrows: it walks every
;;; language and level, and a student is bound to one.
"ja" -> lp_lang; "preschool" -> lp_level;
lp_audit().erase;
check('the language survives the audit', lp_lang, "ja");
check('and the level', lp_level, "preschool");

;;; ---------------------------------------------------------- integrity
;;; The real graph first.
check('the shipped graph has no violations', lp_check(), []);


;;; Then a graph that is wrong in eight ways, so the checks above are
;;; known not to be vacuous.  This replaces item/5, form/3 and requires/2.
;;;
;;; It proves one more thing since check(graph) got its own tables: that
;;; those tables are built FRESH.  Three of the eight violations below
;;; are now found by asking an index rather than the clause store, and
;;; the index for the graph this file replaces knows nothing of b_en or
;;; b_cycle1 -- so if check(graph) read a cache instead of building one,
;;; requires_crosses_language, requires_from_above and cycle would all
;;; go quiet here.
prolog_compile(discin(langpop_dir <> 'tests/bad.pl'));
lvars bad = lp_check(), kinds = [], v, f;
for v in bad do
    prolog_functor(v) -> f;
    unless member(f, kinds) then conspair(f, kinds) -> kinds endunless;
endfor;
check('every integrity check fires on a broken graph',
      sort(kinds),
      [counter_not_an_item counter_unknown cycle item_without_form
       item_without_source level_not_on_ladder reply_not_a_phrase
       requires_crosses_language requires_from_above requires_unknown_item]);

;;; ------------------------------------------------------- persistence
;;; Assignments are the one thing that MUST outlive a session: the work
;;; is done between sessions and reported next time.  They were being
;;; written to the profile and never read back, so ":report 1" answered
;;; "No assignment 1." the following day.
lvars tmpdir = '/tmp/langpop-test-' sys_>< sys_real_time() sys_>< '/';
tmpdir -> lp_home_dir;

;;; The switches survive the profile, and so does the log.  A setting a
;;; student had to remember to set again every session would be the one
;;; they stopped bothering with.
"switcher" -> lp_user;
[] -> lp_journal;
lp_aid_set("slip", false).erase;
lp_aid_set("oops", false).erase;
lp_save();
lp_aids_reset();
check_true('reset turns them back on', lp_aid("slip"));
check_true('loading the profile finds them', lp_load_profile("switcher"));
check_false('slip is still off', lp_aid("slip"));
check_false('and oops', lp_aid("oops"));
check_true('later was never touched', lp_aid("later"));
check('both changes came back', length(lp_aid_log), 2);

;;; The listening rate is the same kind of setting and survives the same
;;; way.  It is held in lp_rate_want rather than audio.p's lp_rate
;;; because audio.p is loaded on demand: a rate read out of the profile
;;; at login would otherwise be overwritten by the `vars lp_rate =
;;; RATE_DEFAULT` of the load that was supposed to honour it.
"slow" -> lp_rate_want;
lp_save();
false -> lp_rate_want;
check_true('the profile loads', lp_load_profile("switcher"));
check('the listening rate came back', lp_rate_want, "slow");

;;; AND A RATE THAT WAS ASKED FOR beats the stored one, for the reason
;;; --lang does: `--rate slow` is something a student typed this
;;; morning, a stored rate is what they chose some other day.  This was
;;; the same bug as the language, one file down -- the flag was set in
;;; lp_main before the profile was read and the profile put its own
;;; value back over it, so a student who had ever chosen a rate could
;;; not ask for a different one from the command line.
"fast" -> lp_rate_want;
lp_save();
"slow" -> lp_rate_want; true -> lp_rate_asked;
check_true('it loads with a rate asked for', lp_load_profile("switcher"));
check('which is the one that stands', lp_rate_want, "slow");
false -> lp_rate_asked;
check_true('and loads again with none asked for',
           lp_load_profile("switcher"));
check('where the stored rate is the one that stands', lp_rate_want, "fast");
"slow" -> lp_rate_want;
lp_save();

;;; :audio off is a setting of the same kind and sticks the same way: the
;;; library or the sleeping household is still there tomorrow.
check_true('sound starts on', lp_sound);
false -> lp_sound;
lp_save();
check_true('the off switch is written down',
           issubstring('"audio":"off"', lp_read_file(lp_profile_path("switcher"))));
true -> lp_sound;
check_true('the profile loads with sound off', lp_load_profile("switcher"));
check_false('and sound is still off', lp_sound);
lp_show_audio('on');
check_true(':audio on turns it back on', lp_sound);
lp_save();
check_false('and on is not written at all -- absent is the default',
           issubstring('"audio"', lp_read_file(lp_profile_path("switcher"))));
false -> lp_sound;
check_true('loading a profile that says nothing', lp_load_profile("switcher"));
check_true('means sound on, not the last student\'s switch', lp_sound);
lp_show_audio('off');
check_false(':audio off turns it off', lp_sound);
lp_show_audio('loud');
check_false('and a word it does not know changes nothing', lp_sound);
true -> lp_sound;
lp_save();

;;; THE TUI SAVES EVERY QUESTION, so writes are moved into place rather
;;; than written over it, and nothing is left beside the profile.
check_false('no scratch file is left by a save',
            sys_file_exists(lp_profile_path("switcher") <> '.new'));
check_true('and the profile is whole', lp_load_profile("switcher"));

;;; And saving after every answer means :oops can come AFTER the save
;;; that wrote the answer down.  The file is then one answer longer than
;;; the truth, and the next save has to put it right -- or the answer
;;; that was taken back would count anyway, read back next sitting.
[] -> lp_journal; [] -> lp_journal_mark;
lp_record("hi_a", "read", 1, "right", 900);
lp_save();
lp_undo_start("hi_i");
lp_record("hi_i", "read", 1, "wrong", 900);
lp_undo_stop();
lp_save();
check('two answers saved', length(lp_journal_read("switcher")), 2);
lp_undo_last().erase;
lp_save();
check('and one after an :oops past the save',
      length(lp_journal_read("switcher")), 1);
check('which is the one that was kept',
      lp_journal_read("switcher")(1)(1), "hi_a");
lp_record("hi_u", "read", 1, "right", 900);
lp_save();
check('and appending carries on from there',
      length(lp_journal_read("switcher")), 2);

;;; And a profile that never named one does not invent a rate, so the
;;; engine's own default stands.
lvars withrate = lp_read_file(lp_profile_path("switcher"));
lp_write_file(lp_profile_path("switcher"),
    '{"user":"switcher","display":"Switcher","lang":"ja","level":"preschool"}');
false -> lp_rate_want;
lp_load_profile("switcher").erase;
check_true('a profile with no rate leaves it unset', lp_rate_want == false);
lp_write_file(lp_profile_path("switcher"), withrate);
lp_load_profile("switcher").erase;

;;; A profile written before any of this existed has no aids_off field,
;;; and an absent field must not read as "all off" -- which is why the
;;; names are stored rather than a map of booleans.
lvars prof = lp_read_file(lp_profile_path("switcher"));
lp_write_file(lp_profile_path("switcher"),
    '{"user":"switcher","display":"Switcher","lang":"ja","level":"preschool"}');
check_true('an old profile loads', lp_load_profile("switcher"));
check_true('with every aid on', lp_aid("slip") and lp_aid("oops"));
check('and no change log', length(lp_aid_log), 0);
lp_write_file(lp_profile_path("switcher"), prof);

;;; Loading a student empties the queue: "it comes back in the same
;;; session" cannot mean the session before last.
lp_requeue("hi_a"); lp_later("hi_i");
lp_load_profile("switcher").erase;
check('a new student starts with an empty queue', length(lp_pending), 0);
check('and nothing put off', lp_later_n, 0);
lp_aids_reset();


"saver" -> lp_user;
'Saver' -> lp_display;
"en" -> lp_lang;
[] -> lp_journal;
[{% 1, "s_r_l", "r_minimal_rl", 1700000000000, 'open' %}] -> lp_assigns;
lp_record("s_r_l", "hear", 3, "right", 0);
lp_save();

[] -> lp_assigns;
[] -> lp_journal;
false -> lp_display;
check_true('a profile reloads', lp_load_profile("saver"));
check('display name survives', lp_display, 'Saver');
check('one assignment survives', length(lp_assigns), 1);
check('its item survives as a word', lp_assigns(1)(2), "s_r_l");
check('its resource survives', lp_assigns(1)(3), "r_minimal_rl");
check('its status survives', lp_assigns(1)(5), 'open');
check_true('and it can be found by id', lp_find_assign(1) and true);
check('the journal survives', length(lp_journal), 1);
check('tier survives the round trip', lp_journal(1)(3), 3);

;;; ------------------------------------------- one assignment per item
;;; `assign` used to hand back the first assignable item in the plan
;;; every time it was asked, and append a row for it.  A reported result
;;; caps an item below MASTERY on purpose, so the item stays in the plan
;;; for ever: the same piece of homework came back for ever, lp_assigns
;;; grew by a row per call, and a student who had done that work had no
;;; way to be given the next one.  lp_assign_pick is the fix, and the
;;; TUI and the protocol share it now rather than having a loop each.
;;;
;;; The situation is BUILT here rather than looked for, because how many
;;; items are assignable depends on the student, on how much content is
;;; built, and -- for the English contrasts -- on whether a voice can ask
;;; them, none of which this is about.  Two outstanding assignments are
;;; seeded with old timestamps, then everything the plan will give is
;;; taken with newer ones, so which row is the oldest open one is known
;;; either way.
;;;
;;; No comma between the two rows: a Pop-11 list literal is
;;; space-separated and a stray `,` is an ELEMENT, which
;;; lp_assigned_for duly subscripted.
"ja" -> lp_lang; "preschool" -> lp_level;
lvars apick, ar, aagain, an = 0, aseen = [], aa, ae;
[{% 7, "s_r_l", "r_minimal_rl", 1700000000500, 'open' %}
 {% 8, "s_th_v", "r_tatoeba_en", 1700000000100, 'open' %}] -> lp_assigns;
repeat 60 times
    lp_assign_pick() -> (apick, ar, aagain);
    quitunless(apick);
    quitif(aagain);
    check_false('no item is offered twice', member(apick, aseen));
    [^apick ^^aseen] -> aseen;
    {% length(lp_assigns) + 1, apick, hd(ar), 1700000001000 + an,
       'open' %} -> aa;
    lp_assigns <> [^aa] -> lp_assigns;
    an fi_+ 1 -> an;
endrepeat;
check('every one of them was a different item', length(aseen), an);

;;; Now there is nothing new to give, so the OLDEST open row comes back
;;; as itself -- outstanding work is the answer to "what should I
;;; do away from the keyboard" -- and nothing is appended for it.
lvars abefore = length(lp_assigns);
lp_assign_pick() -> (apick, ar, aagain);
check_true('an outstanding assignment comes back', aagain and true);
check('the oldest open one, not the first in the list',
      aagain and aagain(1), 8);
check('and the item it was about', apick, "s_th_v");
check('with nothing appended for the re-offer', length(lp_assigns), abefore);

;;; Reported is not outstanding: it is work already handed back, and
;;; offering it again is the bug this exists to prevent.
[% for ae in lp_assigns do
       {% ae(1), ae(2), ae(3), ae(4), 'reported' %}
   endfor %] -> lp_assigns;
lp_assign_pick() -> (apick, ar, aagain);
check_false('with everything reported there is nothing to assign', apick);
check_false('and no assignment to point at', aagain);
[] -> lp_assigns;

;;; The ladder and the period are state the journal cannot reconstruct:
;;; where this student's own month started, and when each mastered item
;;; is next owed.  Both have to come back, or every reload is an amnesty.
"ladder_saver" -> lp_user;
[] -> lp_journal; [] -> lp_assigns;
clearproperty(lp_reviews);
"ja" -> lp_lang;
lp_record("hi_a", "read", 1, "right", 100);
lp_record("hi_a", "read", 1, "right", 100);
lp_record("hi_a", "read", 1, "right", 100);
lp_record_phase("review", "hi_ka", "read", 1, "right", 100);
lvars saved_due = lp_review_of("hi_a", "read")(2),
      saved_start = lp_period_start, saved_n = lp_period_n;
lp_save();
clearproperty(lp_reviews);
[] -> lp_journal;
check_true('the profile reloads', lp_load_profile("ladder_saver"));
check('the rung survives', lp_review_of("hi_a", "read")(1), 1);
check('and so does the day it is owed',
      lp_review_of("hi_a", "read")(2), saved_due);
check('the period start survives', lp_period_start, saved_start);
check('the period number survives', lp_period_n, saved_n);
check('a review is still a review after a reload',
      lp_jphase(lp_journal(1)), "review");

;;; A profile written before any of this existed still loads, and its
;;; answers read as what they were: learning, with nothing scheduled.
lvars oldp = lp_profile_path("ladder_saver");
lp_write_file(oldp, '{"user":"ladder_saver","lang":"ja","level":"preschool",'
                    <> '"journal":[["hi_a","read",1,"right",100,1700000000000]]}');
clearproperty(lp_reviews);
check_true('an old profile loads', lp_load_profile("ladder_saver"));
check('its answers are learning', lp_jphase(lp_journal(1)), "learn");
check('and nothing is scheduled', lp_review_of("hi_a", "read"), false);
check('with the period not yet started', lp_period_start, false);
sysdelete(oldp).erase;

;;; --------------------------------------------- the journal of its own
;;; The answers are a log, so they are appended to a file of their own
;;; instead of being rewritten inside the profile on every answer.  What
;;; these check is that the append really is an append: the writing a
;;; save does must not grow with the number of answers already saved,
;;; which is the defect that exhausted the heap at 7,600 of them.

;;; Lines in a file, which here is answers in a journal.
define jlines(s) -> n;
    lvars s, c, n = 0;
    returnunless(s)(0);
    for c in_string s do if c == `\n` then n + 1 -> n endif endfor;
enddefine;

"logger" -> lp_user;
'Logger' -> lp_display;
"ja" -> lp_lang;
[] -> lp_journal; [] -> lp_journal_mark; [] -> lp_assigns;
clearproperty(lp_reviews);
lvars jpath = lp_journal_path("logger");
if sys_file_exists(jpath) then sysdelete(jpath).erase endif;
lp_record("hi_a", "read", 1, "right", 100);
lp_save();
check_true('the answers are in a file of their own', sys_file_exists(jpath));
check('one answer, one line', jlines(lp_read_file(jpath)), 1);
check_false('and not in the profile',
            json_parse(lp_read_file(lp_profile_path("logger")))('journal'));

;;; Two more answers and two more lines -- and the first line is still
;;; the bytes it already was, which is what tells an append from a
;;; rewrite that happens to produce the same thing.
lvars firstline = lp_read_file(jpath);
lp_record("hi_i", "read", 1, "near", 200);
lp_save();
lp_record("hi_u", "read", 1, "wrong", 300);
lp_save();
check('three answers, three lines', jlines(lp_read_file(jpath)), 3);
check('the first line was never rewritten',
      issubstring(firstline, lp_read_file(jpath)), 1);

;;; And back again, newest first, because that is the order lp_journal
;;; is in and the file is the other way round.
lvars had = lp_journal;
[] -> lp_journal;
check_true('the profile reloads', lp_load_profile("logger"));
check('every answer came back', length(lp_journal), 3);
check('newest first', lp_journal(1)(1), "hi_u");
check('oldest last', lp_journal(3)(1), "hi_a");
check('the outcome survives the round trip', lp_journal(2)(4), "near");
check('so does the tier', lp_journal(2)(3), 1);
check('and the latency', lp_journal(2)(5), 200);
check('and the time it was answered', lp_journal(3)(6), had(3)(6));

;;; An undone answer has to come OFF the file, and an append cannot take
;;; anything off.  That is why the mark is a pair and not a count: after
;;; ":oops" the marked pair is not in the list any more, and the file is
;;; written whole.
lp_undo_start("hi_o");
lp_record("hi_o", "read", 1, "wrong", 400);
lp_undo_stop();
lp_save();
check('the undone answer was written first', jlines(lp_read_file(jpath)), 4);
check('and undoing it is allowed', lp_undo_last(), "hi_o");
lp_save();
check('the file is short again', jlines(lp_read_file(jpath)), 3);
[] -> lp_journal;
lp_load_profile("logger").erase;
check('and the answer is gone for good', length(lp_journal), 3);
check('with the right one at the front', lp_journal(1)(1), "hi_u");

;;; A profile written before the journal was a file of its own holds the
;;; answers itself.  Those are the record -- the version that wrote them
;;; there is the one that wrote last -- so a file beside it is ignored,
;;; and the first save moves them in and drops the field.
lp_write_file(lp_profile_path("logger"),
    '{"user":"logger","lang":"ja","level":"preschool","journal":'
    <> '[["hi_ka","read",1,"right",100,1700000000000,"review"],'
    <> '["hi_ki","read",1,"wrong",100,1700000000001]]}');
check_true('an old profile loads', lp_load_profile("logger"));
check('its answers are the ones in it', length(lp_journal), 2);
check('the file beside it was ignored', lp_journal(1)(1), "hi_ki");
lp_save();
check('and the save moved them into the file',
      jlines(lp_read_file(jpath)), 2);
check_false('with nothing left in the profile',
            json_parse(lp_read_file(lp_profile_path("logger")))('journal'));
[] -> lp_journal;
lp_load_profile("logger").erase;
check('which reads back the same', length(lp_journal), 2);
check('phase and all', lp_jphase(lp_journal(2)), "review");
check('and an entry with no phase still reads as learning',
      lp_jphase(lp_journal(1)), "learn");

;;; A log can end in the middle of a line, because the process writing
;;; it can stop in the middle of a line.  The answers that are whole are
;;; kept and the part of one is not.
lp_write_file(jpath, lp_journal_line(lp_journal(2)) <> 'hi_ku\tread\t1');
[] -> lp_journal;
lp_load_profile("logger").erase;
check('a half-written last line is dropped', length(lp_journal), 1);
check('and the whole ones are not', lp_journal(1)(1), "hi_ka");
sysdelete(jpath).erase;
[] -> lp_journal; [] -> lp_journal_mark;

;;; ------------------------------------------------------- recognition
;;; The teacher is allowed to MISremember.  Offering the nearest name and
;;; being corrected is how a person recognises somebody, and the
;;; correction is kept so the same wrong guess is never made twice.

check('an exact match is no distance at all', lp_edit('cat', 'cat'), 0);
check('a substitution is one', lp_edit('cat', 'cot'), 1);
check('an insertion is one', lp_edit('dkords', 'dkordss'), 1);
check('a deletion is one', lp_edit('dkords', 'dkord'), 1);
check('the textbook case', lp_edit('kitten', 'sitting'), 3);
check('an empty string costs the whole of the other', lp_edit('', 'ab'), 2);

;;; A transposition is ONE typo.  Plain Levenshtein charges two, which put
;;; the commonest slip a returning student makes outside the tolerance for
;;; any short name -- so this is essential, not a nicety.
check('a transposition is one edit, not two', lp_edit('bsmith', 'bsmiht'), 1);
check('even at the start', lp_edit('ab', 'ba'), 1);
check_true('and the tolerance for a six-letter name admits exactly one',
           lp_edit('bsmith', 'bsmiht') <= lp_edit_tol(6));

check('tolerance is proportional', lp_edit_tol(11), 2);
check('but never zero', lp_edit_tol(2), 1);

;;; A NAME is not a string.  "Bob Smith" against "Bob White" is three
;;; edits apart and so outside any sane tolerance -- yet it is the exact
;;; confusion a person makes, because the two share a given name.
check('a shared given name is close', lp_name_dist('bob smith', 'bob white'), 1);
check('two unrelated names are not',
      lp_name_dist('bob smith', 'robert jones'), 5);
;;; Strings, not words.  They print identically, which is the third time
;;; that distinction has cost something in this tree.
check('a name splits on whitespace',
      lp_split_name('bob smith'), ['bob' 'smith']);

;;; The guess itself, against a roll on disk.
'Bob Smith' -> lp_display;
lp_roll_add("bsmith", 'Bob Smith');
lp_roll_add("yuki", 'Yuki Tanaka');
[] -> lp_corrections;

lvars (g1, d1, w1) = lp_roll_guess_full("bwhite", 'Bob White');
check('a new person is offered the near name', g1, "bsmith");
check('with the name it would call them', d1, 'Bob Smith');
check('and says what it matched on', w1, 'the name');

lvars (g2, d2, w2) = lp_roll_guess_full("bsmiht", false);
check('a typo in a username is recognised', g2, "bsmith");
check('on the username this time', w2, 'the username');

lvars (g3, d3, w3) = lp_roll_guess_full("carlos", 'Carlos Ruiz');
check('somebody unrelated is not guessed at', g3, false);

;;; Once refused, never offered again -- which is the difference between
;;; remembering somebody and guessing at them.
'Bob White' -> lp_display;
lp_refuse_guess('Bob Smith');
lvars (g4, d4, w4) = lp_roll_guess_full("bwhite", 'Bob White');
check('a refused guess is not repeated', g4, false);

;;; The same keystrokes must produce the same guess.  The old matcher kept
;;; whichever candidate a property walk happened to reach first, so with
;;; two students on the roll it guessed by hash order -- a teacher who
;;; asks "Bob Smith?" on Monday and "Yuki Tanaka?" on Tuesday from the
;;; same input is not remembering, it is rolling dice.
[] -> lp_corrections;
lp_roll_add("bsmitx", 'Bob Smithx');
lvars i, first = false, stable = true;
for i from 1 to 8 do
    lvars (ga, da, wa) = lp_roll_guess_full("bsmit", false);
    unless first then ga -> first endunless;
    unless ga == first then false -> stable endunless;
endfor;
check_true('the same input gives the same guess every time', stable);

;;; A failed load must leave nothing of the last student behind.  In the
;;; one-shot TUI that never showed; the server is long-lived and serves
;;; whoever asks, so binding to a student who does not exist used to
;;; leave the previous one's journal and refusals in the globals.
"someone" -> lp_user;
[{% 1, "s_r_l", "r_minimal_rl", 1700000000000, 'open' %}] -> lp_assigns;
lp_refuse_guess('Somebody');
check_false('loading a student who does not exist fails',
            lp_load_profile("nobody_at_all"));
check('and leaves no assignments behind', length(lp_assigns), 0);
check('nor any refused guesses', length(lp_corrections), 0);

;;; -------------------------------------------- the language on the command
;;; THE FLAG BEATS THE FILE.  `--lang en` on a student who has been
;;; studying Japanese used to load the English teacher and then let the
;;; profile put the Japanese curriculum back underneath him: Mr Hill
;;; asking for hiragana.  The persona was chosen from the flag and the
;;; content from the file, and nothing reconciled them.
"switcher2" -> lp_user;
[] -> lp_journal;
"ja" -> lp_lang; "n5" -> lp_level;
false -> lp_lang_asked;
lp_save();

;;; No flag: the profile's language stands, which is the whole point of
;;; storing it.
"en" -> lp_lang; "a2" -> lp_level;
false -> lp_lang_asked;
check_true('the profile loads', lp_load_profile("switcher2"));
check('with no flag the stored language wins', lp_lang, "ja");
check('and the stored rung with it', lp_level, "n5");

;;; A flag: it wins, and the level comes from the ladder being climbed
;;; rather than from the one that was stored.  n5 is not a rung of the
;;; English ladder, and starting an English session "at n5" is the kind
;;; of nonsense that only shows up three questions later.
"en" -> lp_lang; true -> lp_lang_asked;
check_true('the profile loads again', lp_load_profile("switcher2"));
check('an asked-for language beats the stored one', lp_lang, "en");
check_true('and the level is one of that language\'s',
           member(lp_level, lp_levels("en")) /== false);
check('which is the bottom of it, this student never having been there',
      lp_level, hd(lp_levels("en")));
check('while the other language\'s rung is kept, not dropped',
      lp_levels_at("ja"), "n5");

;;; And saved per language, so that an evening of English does not cost
;;; a student where they had got to in Japanese.
"a2" -> lp_level;
lp_save();
false -> lp_lang_asked;
check_true('it loads once more', lp_load_profile("switcher2"));
check('the language asked for last time is the one on file now',
      lp_lang, "en");
check('at the rung it was left at', lp_level, "a2");
check('and Japanese is still where it was', lp_levels_at("ja"), "n5");

;;; Back again, explicitly: each language resumes at its own rung.
"ja" -> lp_lang; true -> lp_lang_asked;
check_true('and again', lp_load_profile("switcher2"));
check('going back is going back to n5', lp_level, "n5");
check('with English kept this time', lp_levels_at("en"), "a2");
false -> lp_lang_asked;

;;; A STORED RUNG THAT DOES NOT EXIST is a profile written by a build
;;; with a different ladder, or by hand.  It starts at the bottom rather
;;; than binding a student to a level nothing can be asked at.
lp_write_file(lp_profile_path("ghost"),
              '{"user":"ghost","display":"G","lang":"ja","level":"n9"}');
check_true('a profile naming a rung that does not exist still loads',
           lp_load_profile("ghost"));
check('and starts at the bottom of the ladder', lp_level,
      hd(lp_levels("ja")));

;;; ------------------------------------------- the grammar a gloss cannot do
;;; The four A2 patterns the function-word tranche owed: the article
;;; contrast, `do` as a question-former and `have` as a perfect-former.
;;; Each was kept out of A1 because it is a grammatical JOB rather than a
;;; translation -- see docs/langpop-function-words.md, "What was decided".
;;;
;;; What is checked is the SHAPE of that decision, which is the part a
;;; reader cannot see by reading the rows: that a pattern is gated behind
;;; the words that fill it, and that none of it is counted as vocabulary.
;;; `pp` and not `pi`: pi is a Pop-11 constant -- 3.14159... -- and
;;; lvars pi is ILLEGAL DECLARATION OF WORD, which is a clearer error
;;; than most but says nothing about trigonometry.
lvars pats = [p_article_known p_article_any p_do_question p_have_perfect],
      pp, pbad = [];
for pp in pats do
    unless lp_kind(pp) == "pattern" then pbad <> [^pp] -> pbad endunless;
endfor;
check('all four are patterns and not words', pbad, []);
check('and they are English', lp_ilang("p_do_question"), "en");
check('at A2, where the decision put them', lp_ilevel("p_do_question"), "a2");

;;; A pattern is PRODUCE and nothing else, which is why none of this
;;; moved a coverage figure: coverage counts what can be read.
check('a pattern is produced and not read', lp_channels("p_do_question"),
      [produce]);

;;; Gated behind the word it teaches the job of.  A pattern a learner
;;; could meet before the word in its blank would be asking them to
;;; produce something they have never seen.
check_true('the question pattern needs `do`',
           member("e_do", lp_edges_of("p_do_question")));
check_true('the perfect needs `have`',
           member("e_have", lp_edges_of("p_have_perfect")));
check_true('and the articles need theirs',
           member("e_the", lp_edges_of("p_article_known"))
           and member("e_a", lp_edges_of("p_article_any")));

;;; And behind the content words of the frame, not just the function
;;; word: `I ___ seen it` is unaskable without `see`.
check_true('the frame words are prerequisites too',
           member("e_see", lp_edges_of("p_have_perfect"))
           and member("e_book", lp_edges_of("p_article_any")));

;;; The article pair is TWO items on purpose.  A learner who can fill
;;; either blank alone has not learned the distinction, so the two must
;;; be separate items -- and they must not require each other, because
;;; neither is a prerequisite for the other.
check_true('the two article frames are different items',
           "p_article_known" /== "p_article_any");
check_false('and neither waits on the other',
            member("p_article_any", lp_edges_of("p_article_known"))
            or member("p_article_known", lp_edges_of("p_article_any")));

;;; NOT COUNTED AS VOCABULARY.  exit(en, a2, vocabulary(1000, read))
;;; counts words, and four patterns are not four words -- if they were,
;;; a rung could be finished by writing grammar frames, which is the one
;;; thing a count of vocabulary must not permit.
lvars pcount = 0, pw;
for pw in lp_items do
    if lp_ilang(pw) == "en" and lp_kind(pw) == "pattern" then
        pcount + 1 -> pcount;
    endif;
endfor;
check_true('the English patterns exist', pcount >= 4);
lvars pword = false;
for pp in pats do
    if lp_kind(pp) == "word" then true -> pword endif;
endfor;
check_false('and none of them is a word', pword);

;;; ------------------------------------------------------ the sitting clock
;;; The clock the student can see, which is not the clock that scores an
;;; answer -- that one is lp_record's and is pinned down above.  What is
;;; checked here is the arithmetic: a duration rendered as 9:5 is wrong
;;; in a way nothing else in this suite would notice.
check('a minute and a bit', lp_sit_clock(63000), '1:03');
check('the pad is where a reader needs it', lp_sit_clock(545000), '9:05');
check('and is not there when it is not', lp_sit_clock(730000), '12:10');
check('a sitting that has only just started', lp_sit_clock(400), '0:00');
check('a round ten minutes', lp_sit_clock(600000), '10:00');

;;; An hour in, "how long is this sitting" has stopped being the
;;; question, so the shape changes.
check('past the hour it reads as hours', lp_sit_clock(3600000), '1h00m');
check('and keeps the minutes', lp_sit_clock(3600000 + 305000), '1h05m');
check('two and a half hours', lp_sit_clock(9000000), '2h30m');

;;; No sitting open: nought, and not the milliseconds since 1970, which
;;; is what reading an unset lp_sit_t0 as a number would give.
false -> lp_sit_t0;
check('an unopened sitting has run for no time', lp_sit_ms(), 0);
lp_now_ms() - 250000 -> lp_sit_t0;
check_true('an open one is measured from its start',
           lp_sit_ms() >= 250000 and lp_sit_ms() < 260000);

;;; THE NUDGE, which fires only where there is a sitting length to fire
;;; on.  lp_sit_goal reads lp_schedule_advice, and that says nothing
;;; about a student who is keeping up -- so with no advice there is
;;; nothing to announce, however long the sitting has run.
vars sit_buf = [];

define sit_say(proc) -> s;
    lvars proc, s;
    dlocal cucharout = procedure(c); lvars c;
        conspair(c, sit_buf) -> sit_buf endprocedure;
    [] -> sit_buf;
    proc();
    consstring(destlist(rev(sit_buf))) -> s;
enddefine;

false -> lp_period_start;            ;;; no period, so no advice
false -> lp_sit_said;
lp_now_ms() - 3600000 -> lp_sit_t0;  ;;; an hour in
check('a student nobody is worried about is not interrupted',
      sit_say(lp_sit_check), '');
check_true('and the nudge is still unfired', lp_sit_said == false);

;;; A period with nothing in it: lp_schedule_advice asks for ten minutes
;;; a day, which is the smallest thing it offers.
lp_now_ms() - (10 * lp_day_ms) -> lp_period_start;
check('ten minutes a day is what it asks of an empty period',
      lp_sit_goal(), 10);
lvars nudge = sit_say(lp_sit_check);
check_true('an hour is past ten minutes, so it is said',
           issubstring('10 minutes', nudge) /== false);
check_true('with the permission that is the point of saying it',
           issubstring('Stopping here is fine', nudge) /== false);
check('and said once', sit_say(lp_sit_check), '');

;;; :time itself.  lp_asked_n is the engine's own count of questions
;;; recorded, so the clock borrows it rather than keeping a second one.
lp_now_ms() - 600000 -> lp_sit_t0;   ;;; ten minutes
40 -> lp_asked_n; 0 -> lp_later_n;
lvars tt = sit_say(lp_sit_show);
check_true('the sitting is reported', issubstring('10:0', tt) /== false);
check_true('with the questions in it', issubstring('40 question', tt) /== false);
check_true('and a pace, which is 600 seconds over 40',
           issubstring('about 15 seconds', tt) /== false);

;;; A pace over the first few seconds is not a pace, and "about 1
;;; seconds a question" reads like a broken clock rather than a fast
;;; student.  So there is a floor, and it is the half minute.
lp_now_ms() - 4000 -> lp_sit_t0; 1 -> lp_asked_n;
check_true('a sitting four seconds old quotes no pace',
           issubstring('a question\n', sit_say(lp_sit_show)) == false);

;;; What was put off is the other half of what the sitting did, and is
;;; mentioned only when there is some.
8 -> lp_later_n;
check_true('questions put off are counted too',
           issubstring('8 put off', sit_say(lp_sit_show)) /== false);
0 -> lp_later_n;
check_true('and not mentioned when there are none',
           issubstring('put off', sit_say(lp_sit_show)) == false);

false -> lp_sit_t0;
check_true('with no sitting open it says so',
           issubstring('No sitting open', sit_say(lp_sit_show)) /== false);

;;; ------------------------------------------------------ the see channel
;;; A photograph is a stimulus, and the shape of the question is the
;;; thing worth pinning down: four options, exactly one true, and the
;;; answer is a POSITION so it never leaves.
check('a photograph is a photo', lp_kind("ph_dog_walk"), "photo");
check_true('and it is looked at and nothing else',
           lp_channels("ph_dog_walk") = [see]);
check_true('photographs were indexed at all', lp_photos_ready);
check_true('the path resolves through find_dir, not the cwd',
           sys_file_exists(lp_photo_file("ph_dog_walk")));

;;; lp_asked counts journal entries, so the rotation is driven by
;;; standing in for them.
vars saved_journal = lp_journal;
define see_q(n) -> (shape, prompt, answer, options);
    lvars n, shape, prompt, answer, options;
    [% repeat n times [ph_dog_walk] endrepeat %] -> lp_journal;
    lp_question("ph_dog_walk", "see") -> (shape, prompt, answer, options);
enddefine;

vars see_sh, see_pr, see_an, see_op;
see_q(0) -> (see_sh, see_pr, see_an, see_op);
check('a photograph is picked, not typed', see_sh, "look_pick");
check_true('the stimulus is the file', issubstring('.jpg', see_pr) /== false);
check_true('four options, which is what Part 1 IS', length(see_op) == 4);
check_true('exactly one of them is true of the picture',
           length([% lvars o; for o in see_op do
                       if member(o, [% lvars d;
                           for d in lp_depicts("ph_dog_walk") do
                               if d(1) == "yes" then d(2) endif endfor %])
                       then o endif endfor %]) == 1);
check_true('and the key is where the answer says it is',
           see_op(strnumber(hd(see_an)))
           = 'A woman is walking two dogs.');

;;; THE POSITION TURNS OVER, and this is not decoration.  Without it the
;;; answer is always 1 and a student learns the position instead of the
;;; language -- the defect lp_pair_question argues at length, which would
;;; have walked straight into this channel.
vars see_seen = [], see_i;
for see_i from 0 to 3 do
    see_q(see_i) -> (see_sh, see_pr, see_an, see_op);
    see_seen <> [% hd(see_an) %] -> see_seen;
endfor;
check_true('the key does not sit in the same place twice running',
           length(see_seen) == 4 and see_seen(1) /= see_seen(2)
           and see_seen(2) /= see_seen(3) and see_seen(3) /= see_seen(4));
check_true('and over four asks it has been everywhere',
           member('1', see_seen) and member('2', see_seen)
           and member('3', see_seen) and member('4', see_seen));

;;; A client with no screen gets no photographs, however many are on
;;; this disk -- the `play` argument, one capability over.
{% true, [], false, false %} -> lp_client_caps;
check_true('a client that cannot show is not asked to look',
           not(lp_can_see()));
check_true('and see stops being verifiable for it',
           not(lp_verifiable("see")));
see_q(0) -> (see_sh, see_pr, see_an, see_op);
check('so there is no question to ask', see_sh, "none");
check_true('but reading is untouched by any of it',
           lp_verifiable("read"));
false -> lp_client_caps;
check_true('and no claim at all still means yes', lp_can_see());

;;; An absent `show` must not be read as a claim of nothing: every
;;; caller written before the field existed sends a 3-slot vector.
{% true, [], false %} -> lp_client_caps;
check_true('a capability vector from before `show` existed still sees',
           lp_cap_show());
false -> lp_client_caps;
saved_journal -> lp_journal;

;;; --------------------------------------------- does the language have a script
;;; `:chart hiragana` inside `--lang en` used to write a kana chart and
;;; print its path.  The menu offered it, nothing refused it, and the
;;; student learning English got a picture of a syllabary they are not
;;; studying.  Asked of the graph rather than of a list of language
;;; names, so a language that arrives with a syllabary gets the chart
;;; back without this test changing.
lvars syl_lang = lp_lang, syl_level = lp_level;

"ja" -> lp_lang;
check_true('japanese is written in a syllabary', lp_has_syllabary());

"en" -> lp_lang;
check_true('english is not', not(lp_has_syllabary()));

;;; The aid is the same shape of claim: a big glyph needs a glyph.
check_true('so the big-glyph aid is not offered in english',
           not(lp_has_syllabary()));
"ja" -> lp_lang;
check_true('and it is in japanese', lp_has_syllabary());

;;; It is about the language being LEARNT, not the one read: the English
;;; track has a student who reads Japanese, and still has no kana chart coming.
"en" -> lp_lang;
check('the english student reads japanese', lp_learner_lang(), "ja");
check_true('and still has no syllabary to chart', not(lp_has_syllabary()));

syl_lang -> lp_lang; syl_level -> lp_level;

;;; ------------------------------------------- what an english word means
;;; This branch used to put an item's OWN two glosses up as the two
;;; options, with the English one always the key:
;;;
;;;     people
;;;       1) persons, in general    <- keyed correct
;;;       2) 人々                    <- keyed wrong
;;;
;;; 人々 is what `people` means.  Two correct answers, one of them marked
;;; wrong, and the key always the option not in the student's own script
;;; -- so a Japanese reader scored 100% over 1,105 words without reading
;;; any English, which is what vocabulary(500, read) was measuring.
lvars wq_lang = lp_lang, wq_lvl = lp_level, wq_l1 = lp_l1,
      wq_j = lp_journal;

define wq(item, l1, n) -> (shape, prompt, answer, options);
    lvars item, l1, n, shape, prompt, answer, options;
    l1 -> lp_l1;
    [% repeat n times [^item] endrepeat %] -> lp_journal;
    lp_question(item, lp_primary(item)) -> (shape, prompt, answer, options);
enddefine;

;;; Any byte outside ASCII.
;;;
;;; NOT a codepoint test, which is what this tried first.  A Pop-11
;;; string here is 8-bit, so s(i) yields UTF-8 BYTES and never exceeds
;;; 255 -- a test for `> 12288` is false of 人々 and of コンセント alike,
;;; and the check passed for the wrong reason in one direction and
;;; failed in the other.  Every English definition in the graph is plain
;;; ASCII and every Japanese gloss is not, so one byte over 127 settles
;;; it.  (`16r3000` is also not how Pop-11 spells a radix literal; it is
;;; `16:3000`, and the mishap reads MISPLACED EXPRESSION ITEM.)
define wq_has_kana(strs) -> yes;
    lvars strs, s, i, yes = false;
    for s in strs do
        for i from 1 to datalength(s) do
            if s(i) > 127 then true -> yes; return endif;
        endfor;
    endfor;
enddefine;

"en" -> lp_lang; "a1" -> lp_level;

vars wq_sh, wq_pr, wq_an, wq_op;

;;; A JAPANESE READER gets the Japanese gloss as the key, and the other
;;; options are other words' Japanese glosses -- not this word's English
;;; definition, which is also true of it.
wq("e_people", "ja", 0) -> (wq_sh, wq_pr, wq_an, wq_op);
check('an english word is picked', wq_sh, "pick");
check('and the word itself is the prompt', wq_pr, 'people');
check_true('four options, not two', length(wq_op) == 4);
check_true('the key is where the answer says it is',
           wq_op(strnumber(hd(wq_an))) = '人々');
check_true('every option is in the language the student reads',
           wq_has_kana(wq_op) and length([% lvars o;
               for o in wq_op do if wq_has_kana([^o]) then o endif endfor %])
               == 4);
check_true('and the english definition is not among them',
           not(member('persons, in general', wq_op)));

;;; AN ENGLISH READER gets the English definition as the key, and no kana
;;; anywhere.  This is the whole of --l1.
wq("e_people", "en", 0) -> (wq_sh, wq_pr, wq_an, wq_op);
check_true('with --l1 en the key is the english definition',
           wq_op(strnumber(hd(wq_an))) = 'persons, in general');
check_true('and not one option carries kana', not(wq_has_kana(wq_op)));
check_true('nor is the japanese gloss smuggled in as a distractor',
           not(member('人々', wq_op)));

;;; The distractors are OTHER WORDS, so they are distinct and none of
;;; them is the key.
check_true('the four options are four different things',
           length(wq_op) == 4
           and wq_op(1) /= wq_op(2) and wq_op(1) /= wq_op(3)
           and wq_op(1) /= wq_op(4) and wq_op(2) /= wq_op(3)
           and wq_op(2) /= wq_op(4) and wq_op(3) /= wq_op(4));

;;; And the key moves, or the student learns the position instead of the
;;; word -- the argument lp_pair_question makes and lp_see_question
;;; repeats.
lvars wq_seen = [], wq_i;
for wq_i from 0 to 3 do
    wq("e_people", "en", wq_i) -> (wq_sh, wq_pr, wq_an, wq_op);
    wq_seen <> [% hd(wq_an) %] -> wq_seen;
endfor;
check_true('the key reaches all four positions over four asks',
           member('1', wq_seen) and member('2', wq_seen)
           and member('3', wq_seen) and member('4', wq_seen));

;;; A LOANWORD TRAP keeps its two-way shape: the right meaning against
;;; the false friend's, so `outlet` is a socket and not agreement.
wq("t_consent", "en", 0) -> (wq_sh, wq_pr, wq_an, wq_op);
check('a trap is still a pick', wq_sh, "pick");
check_true('with two options, not four', length(wq_op) == 2);
check_true('and the socket is the key',
           issubstring('socket', wq_op(strnumber(hd(wq_an)))) /== false);
check('while the false friend is the distractor',
      wq_op(if hd(wq_an) = '1' then 2 else 1 endif), 'agreement');
;;; and for a Japanese reader, the same question in Japanese
wq("t_consent", "ja", 0) -> (wq_sh, wq_pr, wq_an, wq_op);
check_true('a Japanese reader is asked in Japanese',
           issubstring('差込口', wq_op(strnumber(hd(wq_an)))) /== false);
check('with the false friend in Japanese too',
      wq_op(if hd(wq_an) = '1' then 2 else 1 endif), '同意');

;;; The default is the flip it has always been, so nothing that worked
;;; before this moves.
false -> lp_l1;
"en" -> lp_lang;
check('a student of english reads japanese by default',
      lp_learner_lang(), "ja");
"ja" -> lp_lang;
check('and a student of japanese reads english', lp_learner_lang(), "en");
"en" -> lp_l1;
check('--l1 overrides the flip', lp_learner_lang(), "en");

wq_lang -> lp_lang; wq_lvl -> lp_level; wq_l1 -> lp_l1;
wq_j -> lp_journal;

;;; ------------------------------------------------ what the flags may say
;;; `./langpop --lang jp` printed the greeting, asked for a username, and
;;; then died on hd(lp_levels("jp")) inside lp_load_profile -- an empty
;;; ladder, so no level to start at.  From the outside that is "it will
;;; not start", with a Pop-11 stack trace for an explanation.  And every
;;; value-taking flag read hd(tl(args)) with nothing in front of it, so
;;; leaving the value off did the same thing one procedure earlier.
check_true('the languages are read off the ladders',
           member("ja", lp_langs()) and member("en", lp_langs()));
check_true('and jp is not one of them', not(member("jp", lp_langs())));
check('two of them, and no duplicates', length(lp_langs()), 2);

check_true('a flag with its value is fine',
           lp_args_ok(['--lang' 'ja' '--user' 'x']));
check_true('and so is a flag that takes none',
           lp_args_ok(['--audit']));
check_true('a value-taking flag at the end of the line is not',
           not(lp_args_ok(['--lang'])));
check_true('nor is one followed by another flag',
           not(lp_args_ok(['--lang' '--user' 'x'])));
check_true('--l1 is held to the same rule',
           not(lp_args_ok(['--lang' 'en' '--l1'])));
;;; --voicetest's item is optional, and it looks before it
;;; takes -- so it must NOT be held to the rule.
check_true('--voicetest alone is allowed', lp_args_ok(['--voicetest']));
check_true('and with an item too',
           lp_args_ok(['--voicetest' 'w_gakkou']));

;;; ------------------------------------------ the clock that counted lunch
;;; "1h26m at the keyboard, 2 question(s) answered" -- which is not a
;;; long sitting, it is a student who was interrupted and came back.  The
;;; clock was wall clock, so it counted the doorbell.
;;;
;;; Timed by hand rather than by waiting: lp_idle_note takes the moment
;;; the wait began, so a fabricated t0 is a fabricated silence, and the
;;; suite does not have to sit still for a minute to find out.
0 -> lp_idle_ms;
lp_idle_note(lp_now_ms() - 30000);
check('half a minute of silence is thinking, and counts', lp_idle_ms, 0);
lp_idle_note(lp_now_ms() - 59000);
check('and so is fifty-nine seconds', lp_idle_ms, 0);

0 -> lp_idle_ms;
lp_idle_note(lp_now_ms() - 300000);
;;; Five minutes away, less the minute of grace.  Within a second: the
;;; two lp_now_ms calls straddle a real clock.
check_true('five minutes away costs four',
           lp_idle_ms >= 239000 and lp_idle_ms <= 241000);
lp_idle_note(lp_now_ms() - 180000);
check_true('and a second interruption adds to the first',
           lp_idle_ms >= 358000 and lp_idle_ms <= 362000);

;;; The clock itself, with both halves fabricated.
lp_now_ms() - 600000 -> lp_sit_t0;
0 -> lp_idle_ms;
check_true('ten minutes at the keyboard reads as ten',
           lp_sit_ms() >= 599000 and lp_sit_ms() <= 601000);
420000 -> lp_idle_ms;
check_true('seven of them away leaves three',
           lp_sit_ms() >= 179000 and lp_sit_ms() <= 181000);
check('and the display agrees', lp_sit_clock(lp_sit_ms()), '3:00');
;;; A clock counting backwards is the kind of thing a student reports
;;; and nobody can reproduce.
900000 -> lp_idle_ms;
check('more idle than sitting is zero, not negative', lp_sit_ms(), 0);

;;; THE SAME MINUTES MUST NOT BE RECORDED AS LATENCY.  The sitting clock
;;; is written nowhere; an answer latency decides a rung's speed
;;; criterion and goes to the journal for good.
0 -> lp_idle_ms;
check_true('an answer with no interruption is timed as it happened',
           lp_answer_ms(lp_now_ms() - 8000, 0) >= 7500
           and lp_answer_ms(lp_now_ms() - 8000, 0) <= 8500);
600000 -> lp_idle_ms;
check_true('idle accrued BEFORE the question does not touch it',
           lp_answer_ms(lp_now_ms() - 8000, 600000) <= 8500);
check_true('idle accrued during it comes off',
           lp_answer_ms(lp_now_ms() - 620000, 20000) <= 41000);
false -> lp_sit_t0;
0 -> lp_idle_ms;

;;; ------------------------------------------------- not straight back
;;; A miss lowers the belief and weakest-first picks the lowest belief
;;; there is: the item just missed.  ち ten times running on one profile,
;;; ほん twenty-five times on another.  Three answers' gap, as `later`.
"loopy" -> lp_user;
lp_queue_reset();
lvars lp4 = [hi_a hi_i hi_u hi_e];
lp_record("hi_i", "read", 1, "right", 100);
lp_record("hi_u", "read", 1, "right", 100);
lp_record("hi_e", "read", 1, "right", 100);
lp_queue_reset();
check('the weakest is chosen first', lp_choose(lp4), "hi_a");
lp_record("hi_a", "read", 1, "skip", 0); lp_answered("hi_a");
check_true('still the weakest after the miss',
           lp_bel("hi_a", "read") < lp_bel("hi_i", "read"));
check_false('and not asked again straight away', lp_choose(lp4) == "hi_a");
lvars lp4n;
lp_choose(lp4) -> lp4n; lp_answered(lp4n);
check_false('nor the next time', lp_choose(lp4) == "hi_a");
lp_choose(lp4) -> lp4n; lp_answered(lp4n);
check_false('nor the time after', lp_choose(lp4) == "hi_a");
lp_choose(lp4) -> lp4n; lp_answered(lp4n);
check('three answers later it is back', lp_choose(lp4), "hi_a");
;;; Stepping aside is not refusing.  Nothing else ready, and it is asked:
;;; an empty sitting is the worse answer.
lp_queue_reset(); lp_answered("hi_a");
check('alone, it is asked anyway', lp_choose([hi_a]), "hi_a");
check('the memory is three long', (lp_answered("hi_i"), lp_answered("hi_u"),
      lp_answered("hi_e"), length(lp_recent)), 3);
check_false('and the oldest is the one let go', lp_just_asked("hi_a"));
lp_queue_reset();
check('a new sitting remembers nothing', lp_recent, []);

;;; ---------------------------------------------------- kana by ear
;;; A kana has one sound and is the sound, so hear it and type ka is a
;;; question.  Hiragana only: あ and ア are one recording.  Not を, which
;;; is said as お and keyed wo.
check('a hiragana is heard', lp_channels("hi_ka"), [read hear speak]);
check('and still gated on reading', lp_primary("hi_ka"), "read");
check('a katakana is not: the same sound twice', lp_channels("ka_ka"),
      [read speak]);
check('を is not, because it is said as お', lp_channels("hi_wo"),
      [read speak]);
check('dakuten too', lp_channels("hi_ga"), [read hear speak]);
lvars kj, kjn = 0;
for kj in lp_items do
    if lp_kind(kj) == "grapheme" and lp_form_of(kj, "kanji")
    and member("hear", lp_channels(kj)) then kjn + 1 -> kjn endif;
endfor;
check('and no kanji, which carries a hiragana reading', kjn, 0);

;;; THE MODE IS SAID BEFORE EVERY QUESTION.  "聞いてください。What did
;;; you hear?" above a listening kana was read as the thing to listen
;;; for.  The instruction now names the mode and what to type.
lvars tk = lp_task_line("hi_u", "hear", "listen", '/x/hi_u.wav');
check_true('a listening kana says LISTENING', issubstring('LISTENING.', tk));
check_true('and that one kana is coming', issubstring('one kana', tk));
check_true('and to answer in romaji', issubstring('romaji', tk));
check_false('and not, to an English reader, in Japanese',
            issubstring('聞き取り', tk));
lp_task_line("hi_a", "read", "type", lp_form_of("hi_a", "hiragana") sys_>< '') -> tk;
check_true('a kana to read says READING', issubstring('READING.', tk));
check_true('and asks how it is said', issubstring('this kana said', tk));
check_true('a count says COUNTING',
           issubstring('COUNTING.', lp_task_line("w_neko", "read", "count", 'ねこ')));
check_true('a word heard is a word, not a kana',
           issubstring('one word', lp_task_line("w_neko", "hear", "listen", '/x')));
lvars tl1 = lp_l1; "ja" -> lp_l1;
lp_task_line("hi_u", "hear", "listen", '/x') -> tk;
check_true('a Japanese reader gets it in Japanese', issubstring('聞き取り', tk));
check_true('with the same sentence in English', issubstring('LISTENING.', tk));
tl1 -> lp_l1;
check('a question with no shape has no instruction',
      lp_task_line("hi_a", "read", "none", ''), false);

;;; LENGTH BY EAR.  The mora skills are counted on paper; these are the
;;; same three features as sound contrasts, asked the way /r/ - /l/ is.
check('small っ is a Japanese sound contrast', lp_kind("l_sokuon"), "sound");
check('and heard, not said', lp_channels("l_sokuon"), [hear]);
check('while an English contrast is still both', lp_channels("s_r_l"),
      [hear speak]);
check('it has four pairs to ask', length(lp_pairs_of("l_sokuon")), 4);
check('so does the long vowel', length(lp_pairs_of("l_long")), 4);
check('and ん', length(lp_pairs_of("l_moraic_n")), 4);
check_true('a pair is two different words',
           hd(hd(lp_pairs_of("l_sokuon"))) /= hd(tl(hd(lp_pairs_of("l_sokuon")))));
check('a Japanese pair word is said in Japanese', lp_pair_lang('きって'), "ja");
check('and an English one in English', lp_pair_lang('light'), "en");
check('a word in no pair defaults to English', lp_pair_lang('zzz'), "en");
check('it is on the pre-school rung', lp_ilevel("l_sokuon"), "preschool");
check_true('its instruction says one of two words is coming',
           issubstring('ONE of these two words',
                       lp_task_line("l_sokuon", "hear", "listen_pick", '/x')));

;;; :PROGRESS, from a journal made up to say known things.  Today: three
;;; answers a minute apart, two right.  Three days ago: one wrong.  The
;;; rest of the four weeks: nothing.
lvars pj_lang = lp_lang, pj_j = lp_journal, pnow = lp_now_ms();
"ja" -> lp_lang;
[% {hi_a read 1 right 1000 ^(pnow - 60000) learn},
   {hi_i read 1 right 3000 ^(pnow - 120000) learn},
   {hi_u read 1 wrong 2000 ^(pnow - 180000) learn},
   {hi_e read 1 wrong 2000 ^(pnow - 3 * lp_day_ms - 1000) learn},
   ;;; Not counted: a tier-2 answer, and an English item.
   {hi_o read 2 right 1000 ^(pnow - 1000) learn},
   {s_r_l hear 1 right 1000 ^(pnow - 2000) learn} %] -> lp_journal;
lvars pdays = lp_progress_days(28);
check('four weeks is 28 days', datalength(pdays), 28);
check('today has the three tier-1 Japanese answers', pdays(28)(1), 3);
check('two of them right', pdays(28)(2), 2);
check('and two minutes between the first and the last', pdays(28)(3), 2);
check('the typical right answer is the median of the rights (the lower of two)',
      pdays(28)(4), 1000);
check('three days ago has the one wrong answer', pdays(25)(1), 1);
check('with no right answer, so no typical time', pdays(25)(4), false);
check('a day with nothing in it is empty', pdays(1)(1), 0);
lvars pa, pm, pn;
lp_progress_window(pdays, 22, 28) -> (pa, pm, pn);
check('this week: four answers', pn, 4);
check('half of them right', pa, 1/2);
check('a sparkline marks an empty day with a dot',
      lp_spark([% false, 0, 1 %], 0, 1, false), '·▁█');
check('and turned over, small is tall', lp_spark([% 1000, 6000 %], 1000, 6000, true), '█▁');
check_true('better accuracy is up', isstartstring('↑', lp_trend_acc(0.9, 0.8)));
check_true('worse is down', isstartstring('↓', lp_trend_acc(0.7, 0.8)));
check_true('a point either way is about the same', isstartstring('→', lp_trend_acc(0.81, 0.8)));
check_true('faster is up', isstartstring('↑', lp_trend_ms(1500, 2000)));
check_true('slower is down', isstartstring('↓', lp_trend_ms(2500, 2000)));
check('a time is said in seconds', lp_secs(1530), '1.5');
pj_lang -> lp_lang; pj_j -> lp_journal;

;;; THE LISTENING POOL ASKS ABOUT PREREQUISITES ITSELF, for what cannot
;;; be read: a length pair came in by that door alone, and the oracle
;;; was offered small っ by ear before the beat it is had been taught.
"gatekeeper" -> lp_user; [] -> lp_journal;
check_false('small っ by ear waits for small っ as a beat',
            lp_prereqs_ok("l_sokuon"));
repeat 3 times lp_record("mora_sokuon", lp_primary("mora_sokuon"), 1, "right", 100) endrepeat;
check_true('and is ready once that is known', lp_prereqs_ok("l_sokuon"));
check_true('an item that requires nothing is always ready', lp_prereqs_ok("hi_a"));

;;; ------------------------------------------------------------ --deps
;;; What the tutor reaches for outside itself, read from where it will
;;; reach.  The home is still the scratch one, so there is no voice.
check_true('a program at a path that exists is found', lp_which('/bin/sh'));
check_false('and one that does not is not', lp_which('/no/such/program'));
check_true('a bare name is asked of the shell', lp_which('sh'));
check_false('which does not know this one', lp_which('langpop-no-such-tool'));
check_false('and is never handed anything but a plain name',
            lp_which('sh; echo'));
check('a command runs its first word', lp_cmd_program('rec -S -r 16000 %o'), 'rec');
check('quoted words stay whole, without their quotes',
      lp_cmd_words('/usr/bin/say -v \'Kyoko (Enhanced)\' -r %r'),
      ['/usr/bin/say' '-v' 'Kyoko (Enhanced)' '-r' '%r']);
check('a script named by a path that is gone is noticed',
      lp_cmd_lost_script('python3 -I /nowhere/tools/score.py --out %v'),
      '/nowhere/tools/score.py');
check('one that is there is not',
      lp_cmd_lost_script('python3 -I ' <> langpop_dir <> 'tools/score-morae.py'),
      false);
check('and a command with no script has none to lose',
      lp_cmd_lost_script('rec -S %o'), false);
check('a voice is only looked up for say', lp_cmd_lost_voice('kokoro -v jf_alpha'), false);
lvars drows = lp_deps(), dr, dreq = 0, dvoice = false;
for dr in drows do
    if dr(1) == "required" and dr(3) /== "ok" then dreq + 1 -> dreq endif;
    if dr(2) = 'voice config' then dr(3) -> dvoice endif;
endfor;
check_true('there is a row for each thing', length(drows) >= 12);
check('nothing required is missing, or this would not be running', dreq, 0);
check('no voice config is OFF, not missing -- nothing depends on it',
      dvoice, "off");

;;; A REVIEW TAKEN BACK WAITS OUT ITS GAP.  :oops undoes the review, so
;;; it is owed again and is the oldest there is; it used to be the very
;;; next question, straight after being told it would not be.
lvars o_user = lp_user, o_journal = lp_journal, o_lang = lp_lang,
      o_level = lp_level, o_asked = lp_asked_n, o_pending = lp_pending,
      oi, och;
"oopsrev" -> lp_user; [] -> lp_journal; "ja" -> lp_lang; "preschool" -> lp_level;
lp_queue_reset(); clearproperty(lp_reviews);
0.95 -> lp_beliefs(lp_bkey(lp_user, "hi_a", "read")); 0.95 -> lp_beliefs(lp_bkey(lp_user, "hi_i", "read"));
{% 1, lp_now_ms() - 2000 %} -> lp_reviews(lp_bkey(lp_user, "hi_a", "read"));
{% 1, lp_now_ms() - 1000 %} -> lp_reviews(lp_bkey(lp_user, "hi_i", "read"));
lp_review_next() -> (oi, och);
check('the oldest review is first', oi, "hi_a");
lp_requeue("hi_a");                     ;;; what :oops does after undoing
lp_review_next() -> (oi, och);
check('taken back, it is not the next one', oi, "hi_i");
check('nor served as something new', lp_due(), false);
lp_asked_n + 3 -> lp_asked_n;
check('after three answers it is still not new', lp_due(), false);
lp_review_next() -> (oi, och);
check('it comes round as the review it was', oi, "hi_a");
clearproperty(lp_reviews); lp_queue_reset();
o_user -> lp_user; o_journal -> lp_journal; o_lang -> lp_lang;
o_level -> lp_level; o_asked -> lp_asked_n; o_pending -> lp_pending;

;;; ---------------------------------------------------------- the goal
;;; What the student is learning for.  It moves which criteria hold a
;;; rung and how strict the clock is, and nothing else.
lvars g_lang = lp_lang, g_level = lp_level, g_user = lp_user,
      g_journal = lp_journal, gr, gms = false, gaside;
"goaler" -> lp_user; [] -> lp_journal;
"ja" -> lp_lang; "preschool" -> lp_level;
lp_goals_reset();
check('never asked reads as a test', lp_goal(), "exam");
check('and is known to be unasked', lp_goal_set_for(), false);
check('a digit is an answer', lp_goal_parse('2'), "travel");
check('so is the word a person would use', lp_goal_parse('Trip'), "travel");
check('talking is not a trip', lp_goal_parse('speak'), "conversation");
check('the old name is conversation', lp_goal_parse('everyday'), "conversation");
check('and so it is in an old profile', lp_goal_named("everyday"), "conversation");
check('four is reading now', lp_goal_parse('4'), "reading");
check('and the name of the test', lp_goal_parse('toeic'), "exam");
check('reading by either word', lp_goal_parse('write'), "reading");
check('and nonsense is not', lp_goal_parse('sideways'), false);
check('a goal nobody defined is refused', lp_goal_set("sideways"), false);
check('a test keeps the ladder\'s clock', lp_goal_ms(2000), 2000);
check('and sets nothing aside', lp_goal_aside(), []);
for gr in lp_status_rows() do
    if gr(1) = 'recognise(hiragana)' then gr(5) -> gms endif;
endfor;
check('hiragana at the test\'s pace', gms, 2000);
check('everyday is not a goal any more', lp_goal_set("everyday"), false);
check('a trip is', lp_goal_set("travel"), true);
check('and is now on file', lp_goal_set_for(), "travel");
check('with twice as long', lp_goal_ms(2000), 4000);
for gr in lp_status_rows() do
    if gr(1) = 'recognise(hiragana)' then gr(5) -> gms endif;
endfor;
check('which the criterion is measured at', gms, 4000);
check('and nothing aside', lp_goal_aside(), []);
check('listening still takes its slot', lp_goal_outside_hear(), false);
;;; every second question: the phrases by ear are all a traveller
;;; who cannot read kana yet has of the trip
check('and every second question, for the phrases', lp_hear_every_words(), 2);
check('a trip ends at N5', lp_goal_far("travel"), "n5");
check_true('and says so', issubstring('nothing past N5', lp_goal_means("travel")) /== false);
check('nothing else ends early', lp_goal_far("conversation"), false);
;;; Conversation: the mirror of reading.
lp_goal_set("conversation").erase;
check('half as long again', lp_goal_ms(2000), 3000);
lp_goal_aside() -> gaside;
check_true('reading the kana does not hold a talker', member('recognise(hiragana)', gaside));
check_true('nor reading the words', member('vocabulary(50, read)', gaside));
check_false('the words by ear do', member('vocabulary(50, hear)', gaside));
check('and come twice as often', lp_hear_every_words(), 2);
check('anything else by ear keeps its rate', lp_hear_every_any(), 4);
check('listening takes its slot', lp_goal_outside_hear(), false);
lp_goal_set("reading").erase;
lp_goal_aside() -> gaside;
check('a reader is not held by the words by ear', gaside, ['vocabulary(50, hear)']);
lvars gp, gm, gu, gx;
lp_level_state() -> (gp, gm, gu, gx);
check_true('so it is excused', member('vocabulary(50, hear)', gx));
check_false('and not unmet', member('vocabulary(50, hear)', gu));
check_true('while reading the words still is', member('vocabulary(50, read)', gu));
check('and the words by ear do not jump the reviews', lp_goal_outside_hear(), true);
check('three changes, all logged', length(lp_goal_log), 3);
;;; Per language, as the level is.
"en" -> lp_lang;
check('the other language was never asked', lp_goal_set_for(), false);
lp_goal_set("reading").erase;
lp_goal_aside() -> gaside;
check_true('the sound contrasts are listening', member('sound_contrasts', gaside));
check_false('the written confusions are not', member('written_confusions', gaside));
lp_goal_set("exam").erase;
"ja" -> lp_lang;
check('and Japanese kept its own', lp_goal(), "reading");
;;; Saved, and read back.
lp_save();
lp_goals_reset();
check('cleared', lp_goal_set_for(), false);
check('the profile is found', lp_load_profile("goaler"), true);
"ja" -> lp_lang;
check('the goal comes back', lp_goal(), "reading");
"en" -> lp_lang;
check('for each language', lp_goal(), "exam");
check('with the log of changes', length(lp_goal_log), 5);

;;; ---------------------------------------------------- phrases for a trip
;;; A sentence asked whole and answered by meaning, and offered only to
;;; a student whose goal is travel.
"goaler" -> lp_user; "ja" -> lp_lang; "preschool" -> lp_level;
lvars ph_shape, ph_prompt, ph_answer, ph_opts, ph_r, ph_h, ph_t;
check('a phrase is its own kind', lp_kind("t_ikura"), "phrase");
check('read and heard', lp_channels("t_ikura"), [read hear]);
check('it waits for the kana', lp_prereqs_ok("t_ikura"), false);
lp_question("t_ikura", "read") -> (ph_shape, ph_prompt, ph_answer, ph_opts);
check('asked by meaning', ph_shape, "pick");
check('the sentence is the prompt', ph_prompt, 'いくらですか');
check('four to choose from', length(ph_opts), 4);
check('and the key is where the answer says',
      ph_opts(strnumber(hd(ph_answer))), 'How much is it?');
;;; NOT ALWAYS FIRST.  The position turned on the ask count alone, so
;;; the key of anything asked for the first time was option 1.
lvars ph_pos = [], ph_a;
for ph_i in [t_sumimasen t_arigatou t_onegai t_wakarimasen t_eigo
             t_mouichido t_yukkuri t_toire] do
    lp_question(ph_i, "read") -> (, , ph_a, );
    unless member(hd(ph_a), ph_pos) then ph_pos <> [% hd(ph_a) %] -> ph_pos endunless;
endfor;
check_true('the key of a new phrase moves about', length(ph_pos) >= 3);
check('no option twice', length(ph_opts),
      length([% for ph_i in ph_opts do
                    if length([% lvars z; for z in ph_opts do
                                     if z = ph_i then z endif endfor %]) == 1
                    then ph_i endif
                endfor %]));
lp_goal_set("travel").erase;
lp_phrase_counts() -> (ph_r, ph_h, ph_t);
check('none known yet, of 73', [% ph_r, ph_h, ph_t %], [0 0 73]);
mark_known("t_ikura");
lp_phrase_counts() -> (ph_r, ph_h, ph_t);
check('one read', ph_r, 1);
;;; and in English, for somebody who reads Japanese
"en" -> lp_lang; "a1" -> lp_level;
lp_question("et_bathroom", "read") -> (ph_shape, ph_prompt, ph_answer, ph_opts);
check('the English sentence is shown', ph_prompt, 'Where is the bathroom?');
check('and answered in Japanese',
      ph_opts(strnumber(hd(ph_answer))), 'トイレはどこですか');
lp_goals_reset();

;;; A level is named to the student in words, and in the words of the
;;; language being studied: both ladders have a `preschool`.
"en" -> lp_lang;
check('a2 has a name', lp_level_title("a2"), 'A2');
check('and says what it is',
      not(not(isstartstring('elementary English', lp_level_means("a2")))), true);
check('the English pre-school is sounds',
      not(not(isstartstring('the sounds of English', lp_level_means("preschool")))), true);
"ja" -> lp_lang;
check('the Japanese pre-school is kana',
      not(not(isstartstring('hiragana', lp_level_means("preschool")))), true);
check('every Japanese rung is described',
      [% lvars lv_l; for lv_l in lp_levels("ja") do
             unless lp_level_means(lv_l) then lv_l endunless endfor %], []);
check('a passed axis is said with the name',
      lp_place_says([vocabulary n5 askable]), 'known up to N5');
define all_in_situation(items, sit);
    lvars items, sit, i;
    for i in items do unless lp_situs(i) == sit then return(false) endunless endfor;
    true
enddefine;

define all_practice(j);
    lvars j, e;
    for e in j do unless lp_jphase(e) == "practice" then return(false) endunless endfor;
    true
enddefine;

;;; ------------------------------------- phrases by scenario, and the clock
;;; A phrase round is the ladder's questions with the ladder taken away,
;;; and the time attack is those with a deadline.  What is worth pinning:
;;; the scenarios are what the files say they are, saying a phrase is the
;;; question turned round, a clock is a limit that cannot be bought with
;;; a right answer, and none of it touches what the ladder believes.
"en" -> lp_lang; "a1" -> lp_level; "pq" -> lp_user; [] -> lp_journal;

check_true('English has the trip scenarios',
           member("train", lp_phrase_situations()) and member("hotel", lp_phrase_situations()));
check('a phrase knows its scenario', lp_situs("et_platform"), "train");
check_true('and a scenario holds only its own',
           all_in_situation(lp_phrase_items("train"), "train"));
check_true('while no scenario means every phrase',
           length(lp_phrase_items(false)) > length(lp_phrase_items("train")));
"ja" -> lp_lang;
check_true('Japanese has them too', member("train", lp_phrase_situations()));
"en" -> lp_lang;

;;; Saying it is the same question turned round.
lvars sh, pr, an, op, ok, secs, sit, say;
false -> lp_phrase_say;
lp_phrase_question("et_platform") -> (sh, pr, an, op);
check('understanding shows the sentence', pr, 'Which platform is it?');
check('and offers meanings', op(strnumber(hd(an))) sys_>< '', '何番線ですか');
true -> lp_phrase_say;
lp_phrase_question("et_platform") -> (sh, pr, an, op);
check('saying shows the meaning', pr, '何番線ですか');
check('and offers sentences', op(strnumber(hd(an))) sys_>< '', 'Which platform is it?');
check('four of them', length(op), 4);
false -> lp_phrase_say;

;;; Replying: what is said to you is shown, and what you say back is
;;; picked.  The one thing that must never happen is a second right
;;; answer among the wrong ones.
define no_other_reply(item) -> ok;
    lvars item, ok = true, sh, pr, an, op, cue, r, o, n = 0, tries;
    for tries from 1 to length(lp_cues(item)) * 4 do
        lp_phrase_question(item) -> (sh, pr, an, op);
        unless sh == "pick" then false -> ok; return endunless;
        lp_reply_cue(item) -> cue;
        unless pr = lp_any_form(cue) sys_>< '' then false -> ok; return endunless;
        0 -> n;
        for o in op do
            for r in lp_replies(cue) do
                if o = lp_any_form(r) sys_>< '' then n + 1 -> n endif;
            endfor;
        endfor;
        unless n == 1 and op(strnumber(hd(an))) = lp_any_form(item) sys_>< '' then
            false -> ok; return;
        endunless;
        lp_answered(item);
    endfor;
enddefine;

"reply" -> lp_phrase_say;
lp_phrase_question("er_cardplease") -> (sh, pr, an, op);
check('replying shows what was said to you', pr, 'Cash or card?');
check('and offers what to say back', op(strnumber(hd(an))) sys_>< '', 'Card, please.');
check('among four', length(op), 4);
check('a phrase that answers nothing cannot be asked so',
      lp_drillable_on("et_platform", "read"), false);
check_true('only the shop phrases that answer something are in a shop round',
           length(lp_phrase_items("shop")) == 3
           and member("er_nobag", lp_phrase_items("shop")));
check('a scenario with no exchange has no reply round', lp_phrase_items("street"), []);
check('a cue may have two answers', length(lp_replies("ec_allright")), 2);
check('and an answer two cues', length(lp_cues("er_sick")), 2);
lvars rp_i, rp_bad = [];
for rp_i in lp_phrase_items(false) do
    unless no_other_reply(rp_i) then rp_bad <> [^rp_i] -> rp_bad endunless;
endfor;
check('no reply question offers a second right answer, whichever cue is its turn',
      rp_bad, []);

;;; And for somebody learning Japanese: the same drill, from the pairs
;;; in graph/ja/travel.pl, with the same rule.
"ja" -> lp_lang;
lp_phrase_question("tr_cardde") -> (sh, pr, an, op);
check('a Japanese reply shows what was said', pr, 'おしはらいはげんきんですか、カードですか');
check('and offers what to say back', op(strnumber(hd(an))) sys_>< '', 'カードでおねがいします');
check_true('every Japanese scenario but the street has replies',
           [% for sit in lp_phrase_situations() do
                  if lp_phrase_items(sit) == [] then sit endif endfor %] = [street]);
check('a phrase from the older list can be a reply', lp_cues("t_futari"), [tc_nanmei]);
[] -> rp_bad;
for rp_i in lp_phrase_items(false) do
    unless no_other_reply(rp_i) then rp_bad <> [^rp_i] -> rp_bad endunless;
endfor;
check('no Japanese reply question offers a second right answer', rp_bad, []);
"en" -> lp_lang;
check_true('the task line says it is a reply',
           issubstring('REPLY', lp_task_line("er_cardplease", "read", "pick", 'Cash or card?')));
false -> lp_phrase_say;
check('the count of replies does not leave the direction set',
      {% lp_phrase_replies("shop"), lp_phrase_say %}, {3 ^false});
lp_phrase_args('reply shop', false) -> (ok, secs, sit, say);
check('reply is a way to ask', {% ok, sit, say %}, {^true shop reply});

;;; Arguments, in any order; and a word that is none of them is refused.
lp_phrase_args('5 train', true) -> (ok, secs, sit, say);
check('seconds and a scenario', {% ok, secs, sit %}, {^true 5 train});
check('English learners are asked to say it by default', say, true);
lp_phrase_args('train understand 4', true) -> (ok, secs, sit, say);
check('in any order', {% ok, secs, sit, say %}, {^true 4 train ^false});
lp_phrase_args('', true) -> (ok, secs, sit, say);
check('the default clock', secs, 8);
lp_phrase_args('tran', true) -> (ok, secs, sit, say);
check('a misspelt scenario is refused, not widened to all', ok, false);
lp_phrase_args('1', true) -> (ok, secs, sit, say);
check('a clock of one second is refused', ok, false);
lp_phrase_args('Train SAY', true) -> (ok, secs, sit, say);
check('capitals are accepted', {% ok, sit, say %}, {^true train ^true});
lp_phrase_args('train', false) -> (ok, secs, sit, say);
check('an untimed round has no clock', secs, false);

5000 -> lp_limit_ms;
check('the clock line shows whole seconds and a bar',
      lp_clock_text(3200), '  4 s  ####.');
check('and an empty bar at zero', lp_clock_text(0), '  0 s  .....');
false -> lp_limit_ms;

;;; THE CLOCK.  The keyboard is stood in for, slowly.
lvars realread3 = lp_readline, typed_ans = false, slow_ms = 0, ph_before;
procedure() -> l; lvars l;
    if slow_ms > 0 then syssleep(slow_ms div 10) endif;
    typed_ans -> l;
endprocedure -> lp_readline;
lvars it = "et_platform", rs, rp, ra, ro, bel0 = lp_bel("et_platform", "read");

;;; The position of the key turns over with the ask count, so the answer
;;; is asked for again before each question and not remembered.
define right_now(item); lvars item, a; lp_question(item, "read") -> (, , a, ); hd(a) enddefine;
"practice" -> lp_phase;     ;;; as the round puts it

right_now(it) -> typed_ans; 0 -> slow_ms; 4000 -> lp_limit_ms;
length(lp_journal) -> ph_before;
lp_drill(it, "read").erase;
check('a right answer inside the limit is right', lp_last_outcome, "right");

right_now(it) -> typed_ans; 300 -> slow_ms; 100 -> lp_limit_ms;
lp_drill(it, "read").erase;
check('a RIGHT answer after the deadline is late', lp_last_outcome, "late");
check('and costs the whole limit and no less', lp_last_ms, 100);
check('and is journalled as wrong, not as a skip', hd(lp_journal)(4), "wrong");
check('with the limit as its time, so it cannot look fast', hd(lp_journal)(5), 100);

false -> lp_limit_ms; 0 -> slow_ms;
right_now(it) -> typed_ans;
lp_drill(it, "read").erase;
check('with no clock the same answer is right', lp_last_outcome, "right");
'' -> typed_ans;
lp_drill(it, "read").erase;
check('and enter is still "I do not know"', lp_last_outcome, "skip");
realread3 -> lp_readline;
"learn" -> lp_phase;

;;; Nothing in a round is the ladder's business.
lvars pj3;
check('practice answers do not move the belief', lp_bel("et_platform", "read"), bel0);
check_true('every answer so far was journalled as practice',
           all_practice(lp_journal));
check('and a phrase is not in the review ladder',
      lp_reviews(lp_bkey(lp_user, "et_platform", "read")), false);

;;; A whole round, every answer wrong.
procedure() -> l; lvars l; 'x' -> l; endprocedure -> lp_readline;
length(lp_journal) -> pj3;
lp_phrase_round(false, "train", false);
check('a round asks its scenario, all of it', length(lp_journal) - pj3,
      length(lp_phrase_items("train")));
check_true('and the clock and direction are put back', not(lp_limit_ms) and not(lp_phrase_say));
check('as practice, with the phase put back', lp_phase, "learn");
lp_record_phase("practice", "et_platform", "read", 1, "right", 900);
lvars picked = lp_phrase_pick(lp_phrase_items("train"), 100);
check('every phrase is offered', length(picked), length(lp_phrase_items("train")));
check('and what was got right comes last, after what was missed',
      last(picked), "et_platform");
;;; A round cut short by the end of the input still stops cleanly.
procedure() -> l; lvars l; termin -> l; endprocedure -> lp_readline;
length(lp_journal) -> pj3;
lp_phrase_round(5, "train", true);
check('end of input ends the round and records nothing', length(lp_journal), pj3);
realread3 -> lp_readline;

"student" -> lp_user;
g_lang -> lp_lang; g_level -> lp_level; g_user -> lp_user; g_journal -> lp_journal;

sysobey('rm -rf ' <> tmpdir);
false -> lp_home_dir;

test_summary();
