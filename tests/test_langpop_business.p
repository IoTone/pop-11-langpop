/* tests/test_langpop_business.p -- the business goal and its phrases.
 *
 * Two loads of the graph.  As a student has it: a draft is nothing at
 * all.  Then with LANGPOP_DRAFTS, as the reviewer tries it.
 */
uses poptest;
uses utf8;
vars langpop_lib = true;
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../langpop.p');
find_dir() -> langpop_dir;

define load_with(drafts);
    lvars drafts;
    drafts -> systranslate('LANGPOP_DRAFTS');
    lp_load(); lp_index();
    "ja" -> lp_lang; "preschool" -> lp_level; "tester" -> lp_user;
enddefine;
define business() -> l;
    lvars i, l;
    [% for i in lp_items do if lp_phrase_goals(i) == "business" then i endif endfor %] -> l;
enddefine;

;;; ------------------------------------------------ as a student has it
;;; Every line passed is an item and no draft is.  Read off the file, so
;;; it stays true as the reviewer's marks come in.
lvars src, i = 1, j, nok = 0;
load_with('0');
lp_read_file(langpop_dir <> 'graph/ja/business.pl') -> src;
while issubstring('\', ok).', i, src) ->> j do nok + 1 -> nok; j + 1 -> i endwhile;
check('what is passed is in the graph, and nothing else', length(business()), nok);
check('the goal is offered when there is enough to ask',
      member("business", lp_goal_names()) and true, nok >= 4);
if nok < 4 then
    check_false('so it cannot be chosen', lp_goal_set("business"));
    check('work is still the exam', lp_goal_parse('work'), "exam");
    "business" -> lp_goals("ja");
    check('and one left on file reads as the exam', lp_goal(), "exam");
    lp_goals_reset();
    check_false('no situation of it is listed', member("cards", lp_phrase_situations()));
endif;

;;; --------------------------------------------------- with the drafts
load_with('1');
check_true('the drafts are phrases', length(business()) >= 20);
check('six situations of work', length([% for i in lp_phrase_situations() do
      if lp_situation_goal(i) == "business" then i endif endfor %]), 6);
check('the hotel is still a trip\'s', lp_situation_goal("hotel"), "travel");
check('five goals', length(lp_goal_names()), 5);
check('work is work', lp_goal_parse('Work'), "business");
check('and so is 5', lp_goal_parse('5'), "business");
"en" -> lp_lang;
check('not in English', length(lp_goal_names()), 4);
check('where work is still the exam', lp_goal_parse('work'), "exam");
check_false('and it cannot be chosen', lp_goal_set("business"));
"ja" -> lp_lang;

check_true('chosen', lp_goal_set("business"));
check('half as long again', lp_goal_ms(4000), 6000);
check('nothing set aside', lp_goal_channels("business"), false);
check_false('no end short of the ladder', lp_goal_far("business"));
check_true('and it says what it does',
           issubstring('work', lp_goal_means("business")) and true);
lvars total;
lp_phrase_counts() -> ( , , total);
check('the count is work\'s phrases only', total, length(business()));

;;; The plan: work's phrases for work, a trip's for a trip, neither for
;;; anybody else.  The kana first, or no phrase is ready.
for i in lp_items do
    if lp_ilang(i) == "ja" and lp_kind(i) == "grapheme" or i == "hiragana_all" then
        1.0 -> lp_beliefs(lp_bkey(lp_user, i, "read"))
    endif
endfor;
define plan_goals() -> l;
    lvars i, l;
    lp_count_uniq([% for i in lp_plan() do
        if lp_kind(i) == "phrase" then lp_phrase_goals(i) endif endfor %]) -> l;
enddefine;
check('for work, work\'s phrases', plan_goals(), [business]);
check('and they come first', lp_kind(hd(lp_plan())), "phrase");
lp_goal_set("travel").erase;
check('for a trip, a trip\'s', plan_goals(), [travel]);
lp_goal_set("exam").erase;
check('for an exam, none', plan_goals(), []);

;;; The questions: every phrase can be asked both ways, and no option
;;; comes from the other goal, where a second right answer would be.
define goal_of_text(t) -> g;
    lvars t, g = false, i;
    for i in lp_items do
        if lp_kind(i) == "phrase" and lp_ilang(i) == "ja"
        and (lp_any_form(i) sys_>< '' = t or lp_gloss_of(i, "en") sys_>< '' = t) then
            lp_phrase_goals(i) -> g; returnif(g == "business") endif
    endfor;
enddefine;
lvars sh, pr, an, op, o, way, bad = [];
for way in [^false ^true] do
    way -> lp_phrase_say;
    for i in business() do
        lp_question(i, "read") -> (sh, pr, an, op);
        unless sh == "pick" and length(op) == 4 and length(lp_count_uniq(op)) == 4
        then i :: bad -> bad endunless;
        for o in op do
            for j in lp_nears(i) do
                if lp_any_form(j) sys_>< '' = o or lp_gloss_of(j, "en") sys_>< '' = o
                then {% i, o %} :: bad -> bad endif
            endfor;
            unless goal_of_text(o) == "business" then {% i, o %} :: bad -> bad endunless
        endfor
    endfor
endfor;
false -> lp_phrase_say;
check('every phrase is a question both ways, among its own', bad, []);

;;; The sheet the reviewer marks and the file are the same phrases.
lvars sheet = lp_read_file(langpop_dir <> 'docs/business-phrases-review.md'), off = [];
if sheet then
    for i in business() do
        unless issubstring('| ' <> (lp_any_form(i) sys_>< '') <> ' |', sheet) then i :: off -> off endunless;
    endfor;
    if nok == 0 then check('the sheet lists every draft', off, []) endif;
endif;
check('as it is usually written', lp_writtens("b_choudai"), '名刺を頂戴いたします');
check_false('and nothing where that is the same', lp_writtens("b_kashikomari"));
check('the graph still checks', lp_check(), []);

false -> systranslate('LANGPOP_DRAFTS');
test_summary();
