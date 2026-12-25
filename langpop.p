/* langpop.p -- langpop, Proposal A: one heap, three languages.

   The language graph is Prolog, the learner overlay is Pop-11, and the
   session is the process.  Nothing is serialised, no server is started
   and no model is consulted: when A is wrong about something, it is
   wrong in one address space, which is the only reason to build it first.

       ./langpop            # Japanese
       ./langpop --lang en  # English

   The division of labour is the design:

     Prolog owns what does not change -- items, forms, prerequisites,
       ladders, exit criteria, the catalogue.  It is loaded from the
       files under graph/ and never asserted into at run time.

     Pop-11 owns what changes every turn -- who the student is, what they
       are believed to know, and the evidence for it.  Three Pop-11
       procedures (lp_known/2, lp_known_now/1, lp_take/1) are PROLOG
       PREDICATES, so a rule in schema.pl can consult the overlay without
       knowing it is not a table.  That is the whole boundary.
*/

;;; LOADED QUIETLY.  This Poplog compiles its Prolog from source when it
;;; is first asked for, and says so: a banner, a LOADING line for each of
;;; forty files and a garbage-collection trace between them -- about 210
;;; lines, on every start, ahead of a greeting that is two lines long.
;;; A student opening a language tutor was shown a compiler.
;;;
;;; So the screen is pointed elsewhere while it loads, both the character
;;; consumers and the devices under them (the loader flushes the devices
;;; directly).  An ERROR must still be seen, or a broken install would
;;; exit in silence: the mishap printer puts the screen back before it
;;; prints.  LANGPOP_VERBOSE=1 shows everything, as before.
define lp_quietly(src);
    lvars src, out = cucharout, err = cucharerr,
          outdev = pop_charout_device, errdev = pop_charerr_device,
          nowhere, was = prmishap,
          loud = systranslate('LANGPOP_VERBOSE');
    if loud and loud /= '' and loud /= '0' then
        pop11_compile(stringin(src)); return;
    endif;
    sysopen('/dev/null', 1, false) -> nowhere;
    unless nowhere then pop11_compile(stringin(src)); return endunless;
    dlocal cucharout = erase, cucharerr = erase,
           pop_charout_device = nowhere, pop_charerr_device = nowhere;
    dlocal prmishap = procedure(m, l); lvars m, l;
        outdev -> pop_charout_device; errdev -> pop_charerr_device;
        out -> cucharout; err -> cucharerr;
        was(m, l);
    endprocedure;
    pop11_compile(stringin(src));
enddefine;
lp_quietly('uses prolog; uses define_prolog;');
uses utf8;

;;; ------------------------------------------------------------- the heap
;;; Poplog's default popmemlim is 1,500,000 words, about 12MB, which is
;;; not enough for this program.  The graph is resident -- 1,635 items
;;; once the imported content is built, with their forms, glosses and
;;; edges -- and loading it puts the heap above three and a half million
;;; words before a student has answered anything.
;;;
;;; 24,000,000 words is about 190MB: generous for a tutor, and still a
;;; guard rather than no limit at all.
;;;
;;; It used to be covering a second fault as well.  lp_save wrote the
;;; whole profile on every answer, and the profile held every answer, so
;;; the saving a session did was the square of its length; at about 7,600
;;; entries a save exhausted even this limit.  The journal is a file of
;;; its own now (see lp_journal_flush), and a save is flat: measured over
;;; 25,000 answers, the profile stays at 127KB and the save at 4.8ms,
;;; while the journal costs one appended line.  What still grows is
;;; lp_journal in memory, which is one vector per answer and is what this
;;; limit is now the headroom for.
24000000 -> popmemlim;

;;; ------------------------------------------------------------- locating
;;; The directory this file is in, read from the compiler WHILE it is
;;; reading this file.  popfilename is only right now, at compile time;
;;; from inside a procedure it would name whatever file was compiling
;;; when the procedure ran.  A relative invocation gives a relative
;;; path, which stays right as long as nobody changes directory, and no
;;; invocation in the tree does.
vars langpop_dir;
sys_fname_path(popfilename) -> langpop_dir;

;;; How a number reads with a counter (3分 さんぷん).  Pure and small, so
;;; it is always loaded: the counter items in graph/ja/counting.pl are
;;; asked through it.
pop11_compile(langpop_dir <> 'count.p');

;;; Fail with a sentence, not a mishap.  Two of the libraries this
;;; program leans on are younger than most installed Poplogs: lib/json
;;; grew json_object on 2026-10-01, and lib/jsonrpc (which server.p
;;; checks) landed on 2026-10-20.  A Poplog without them is not broken,
;;; it is old, and LIBRARY NOT FOUND names the symptom when what the
;;; reader needs is the release to fetch.
define lp_need_lib(lib, marker);
    lvars lib, marker;
    returnif(isdefined(marker));
    ;;; popuseslist, explicitly: the one-argument form searches the
    ;;; AUTOLOAD list, which does not include pop/lib/lib, so it answers
    ;;; false for a library that `uses` would have found.
    returnif(syslibcompile(lib, popuseslist) and isdefined(marker));
    printf('langpop: this Poplog has no usable lib/%p (nothing defines %p).\n',
           [% lib, marker %]);
    printf('langpop: it needs a Poplog from 2026-10-20 or later -- see README.\n');
    sysexit();
enddefine;
lp_need_lib("json", "json_object");

;;; ------------------------------------------------------ declared forward
;;; NAMES USED BEFORE THE LINE THAT DEFINES THEM.  Some are further down
;;; this file; most are in audio.p, card.p and sheet.p, which are loaded
;;; only when something asks for sound, a card or a sheet -- so that a
;;; machine with no voice never compiles the audio code at all.  Pop-11
;;; allows the reference and says so every time: fifty-one DECLARING
;;; VARIABLE notices, 385 lines on the screen before the greeting, on
;;; every start.  A notice that always appears is one nobody reads, and
;;; it hid whichever one day would be a misspelt name.
;;;
;;; Declared here, the compiler has nothing to remark on, and a notice
;;; that does appear is a real one.  A name belongs in this list only
;;; if it is DEFINED somewhere; a typo must not be added to silence it.
vars
    lp_audio_loaded, lp_kanji_map_ready, lp_passed,
    lp_rate, lp_rate_want, lp_rate_asked, lp_vt_only;
vars procedure (
    ;;; later in this file
    lp_lower, lp_edit, lp_level_index, lp_asked, lp_learner_lang,
    lp_question, lp_place_seen, lp_place_levels, lp_renderable,
    lp_probeable, lp_askable_here, lp_secs, lp_load_audio, lp_show_sheet,
    lp_langs, lp_drillable_on, lp_count_hear_part, lp_item_salt,
    ;;; audio.p
    lp_audio_ready, lp_audio_slug, lp_audio_path_of, lp_audio_path,
    lp_audio_play_bg, lp_audio_play, lp_audio_text, lp_recorder,
    lp_audio_capture, lp_mic_meter, lp_can_speak, lp_sokuon_detectable,
    lp_pronounced, lp_audio_rates, lp_audio_make, lp_audio_rate_of,
    lp_audio_timing, lp_voice, lp_audio_player, lp_scorer, lp_meter,
    lp_audio_clean, lp_audio_show, lp_voice_test,
    ;;; card.p and sheet.p
    lp_card_render, lp_card_inline, lp_card_open, lp_sheet_render,
);

define find_dir() -> d;
    lvars c;
    ;;; langpop_dir first: it came from the path this file was compiled
    ;;; by, which is right wherever the process was started.  The rest
    ;;; are the old guesses, kept for a caller who assigned langpop_dir
    ;;; something else and wants the walk.
    for c in [% langpop_dir, '', './', '../', 'langpop/' %] do
        if sys_file_exists(c <> 'graph/schema.pl') then c -> d; return endif;
    endfor;
    langpop_dir -> d;
enddefine;

;;; ------------------------------------------------- the overlay, in Pop-11
;;; Keys are words, not strings, because a word is interned and property
;;; lookup is identity: two strings spelled alike are different keys.

vars
    lp_photos_ready = false,                            ;;; any photo indexed
    lp_taken    = [],                                   ;;; capture buffer
    lp_kind     = newproperty([], 512, false, "perm"),
    lp_ilang    = newproperty([], 512, false, "perm"),
    lp_ilevel   = newproperty([], 512, false, "perm"),
    lp_isrc     = newproperty([], 512, false, "perm"),
    lp_forms    = newproperty([], 512, [], "perm"),     ;;; item -> [[script text] ...]
    lp_photos   = newproperty([], 32, false, "perm"),   ;;; item -> file path
    lp_depicts  = newproperty([], 32, [], "perm"),      ;;; item -> [[yes text] ...]
    lp_gl       = newproperty([], 512, [], "perm"),     ;;; item -> [[lang text] ...]
    ;;; (rung, language, l1) -> [gloss ...], the distractor pool for
    ;;; lp_word_question.  Declared up here with the properties the
    ;;; reload block clears -- it is derived from lp_gl, so it empties
    ;;; when lp_gl does -- and why it exists at all is explained where
    ;;; it is filled, at lp_gloss_pool.
    lp_glosspool = newproperty([], 16, false, "perm"),
    lp_confs    = newproperty([], 256, [], "perm"),     ;;; item -> [[other why] ...]
    lp_skanjis  = newproperty([], 64, false, "perm"),   ;;; word -> kanji spelling
    lp_situs    = newproperty([], 64, false, "perm"),   ;;; phrase -> its situation
    lp_writtens = newproperty([], 64, false, "perm"),   ;;; phrase -> as written, with kanji
    lp_phrase_goals = newproperty([], 64, "travel", "perm"), ;;; phrase -> the goal it is for
    lp_manner_whys = newproperty([], 32, false, "perm"), ;;; manner -> why
    lp_manner_asks = newproperty([], 32, [], "perm"),    ;;; -> [{ask right wrongs} ...]
    lp_nears = newproperty([], 64, [], "perm"), ;;; phrase -> ones too close to it
    lp_goals_open = false,                  ;;; lang -> may learn for business, or not yet known
    lp_counts   = newproperty([], 32, false, "perm"),   ;;; counter item -> count.p name
    lp_cues     = newproperty([], 64, [], "perm"),      ;;; reply -> what it answers
    lp_replies  = newproperty([], 64, [], "perm"),      ;;; cue -> what answers it
    lp_beliefs  = newproperty([], 1024, 0.0, "perm"),
    ;;; bkey -> {stage due}, the review ladder.  Up here with the other
    ;;; student state because the undo path, which is above the ladder
    ;;; itself, has to be able to put a rung back.
    lp_reviews  = newproperty([], 512, false, "perm"),
    lp_items    = [],
    lp_ladders  = [],                                   ;;; [[lang n level] ...]
    lp_exits    = [],                                   ;;; [[lang level crit th ms] ...]
    lp_rsrc     = [],                                   ;;; [[id lang kind target url checked] ...]
    lp_gens     = [],                                   ;;; [[source lang level n date] ...]
    lp_ranks    = newproperty([], 512, false, "perm"),  ;;; item|scale -> n
    ;;; Two maps are read out of the graph on first use rather than at
    ;;; index time, because they go through procedures defined further
    ;;; down this file.  The flags live up here so lp_index can clear
    ;;; them without a forward reference.
    lp_edges_ready = false,
    lp_crit_cache = newproperty([], 64, false, "perm"), ;;; see lp_criterion_items
    lp_place_cache = newproperty([], 64, false, "perm"), ;;; see lp_place_items
    lp_kana_rom_ready = false,
    lp_journal  = [],
    lp_assigns  = [],
    lp_user     = false,
    lp_display  = false,
    lp_lang     = "ja",
    lp_level    = "preschool",
    lp_corrections = [],
    ;;; WAS THE LANGUAGE ASKED FOR, or is it just the default?  The
    ;;; difference decides who wins when a stored profile disagrees.
    ;;; `--lang en` on a student who has been studying Japanese used to
    ;;; load the English teacher and then let the profile put the
    ;;; Japanese curriculum back underneath him -- Mr Hill asking for
    ;;; hiragana -- because the persona was chosen from the flag and the
    ;;; content from the file.  An explicit request wins; the stored
    ;;; language is a default for when none was made.
    lp_lang_asked = false,
;

;;; Belief thresholds.  These three numbers are the evidence policy, and
;;; they are deliberately in one place:
;;;
;;;   MASTERY   what "known" means, and so what unlocks the next item
;;;   TIER2_CAP a self-reported RESULT ("18 out of 20") can carry an item
;;;             to just below mastery and no further, so one verified
;;;             check is always what tips it over
;;;   TIER3_CAP a self-reported COMPLIANCE ("I did it") cannot reach
;;;             mastery at all, by arithmetic rather than by good
;;;             intentions
constant MASTERY = 0.80, TIER2_CAP = 0.78, TIER3_CAP = 0.50,
;;; INFERRED is evidence the student never gave directly: they read
;;; 誕生日, so they can probably read 日.  Strong -- better than a
;;; self-reported score, because something was actually observed -- and
;;; capped below MASTERY anyway, because the inference is sometimes
;;; simply false.  Japanese is full of compounds whose reading does not
;;; decompose: 大人 is おとな, which tells you nothing about 大 or 人.
;;; So an inferred item is never TAUGHT as new and always CONFIRMED once
;;; on contact, which is exactly the behaviour wanted for a learner who
;;; arrives already knowing 500 kanji.
         INFERRED_CAP = 0.75,
;;; MACHINE is a verdict from a model: the student spoke, something
;;; measured it, and nobody listened.  Stronger than an inference,
;;; because what was observed IS the item -- and capped below a human
;;; check for the reason the audio plan gives: a confident model is
;;; still a model.  It sits strictly between INFERRED_CAP and TIER2_CAP,
;;; and the ordering is the part that matters: above inference because
;;; something was actually heard, below a self-reported score because a
;;; student who reports 18 out of 20 was marked by a person.
;;;
;;; 0.77 leaves room for exactly one check to tip an item over MASTERY,
;;; which is the property TIER2_CAP was chosen for, and the same
;;; argument applies: however good the model gets, a teacher's ear is
;;; what certifies pronunciation.
         MACHINE_CAP = 0.77;

;;; The tier numbers are identifiers, not an ordering -- 4 was added
;;; after 1, 2 and 3 existed and sits second in strength:
;;;
;;;   1  a check: watched them do it                    -> MASTERY
;;;   5  a machine verdict: a model measured them       -> MACHINE_CAP
;;;   4  inferred: watched them do something requiring it -> INFERRED_CAP
;;;   2  a reported result: "18 out of 20"              -> TIER2_CAP
;;;   3  compliance: "I did it"                         -> TIER3_CAP

define lp_bkey(user, item, ch) -> k;
    lvars user, item, ch;
    consword((user sys_>< '') <> '|' <> (item sys_>< '') <> '|' <> (ch sys_>< '')) -> k;
enddefine;

;;; CHANNELS, and why a word has more than one.
;;;
;;; A word you can only READ is the whole pathology of vocabulary-book
;;; study: the count is the one axis that enumerates, so it is the one
;;; that gets ground, and listening rots while the number goes up.  The
;;; belief store has always been per item per channel -- what was wrong
;;; was that one channel decided whether a word was known, which made
;;; "can read it" the engine's definition of knowing a word.
;;;
;;; So an item is judged on a LIST of channels, gate first:
;;;
;;;   grapheme  [read]            a character is read
;;;             [read hear]       but a hiragana is heard as well: see
;;;                               lp_kana_heard
;;;   word      [read hear]       and a word is both
;;;   sound     [hear]            a contrast is heard or it is nothing
;;;   photo     [see]             a picture is looked at
;;;   pattern   [produce]         a pattern is produced
;;;   phrase    [read hear]       a sentence for a trip, by meaning
;;;   counter   [read]            how a number reads with it (count.p)
;;;   skill     [read]            a roll-up over whatever it requires
;;; `speak` is SAYING it, and it is not `produce`.  produce is composing
;;; a sentence, which a pattern item asks for and a keyboard can answer;
;;; speak is making the sound, which wants a microphone.  Two different
;;; things that English calls production, kept apart because the ladder
;;; measures them separately and one of them this build can check by
;;; typing.
;;;
;;; The primary channel is unchanged in every case -- it is hd(chs), and
;;; speak is appended -- because lp_primary is the GATE and adding a
;;; channel must not move a door.
;;; KANA BY EAR.  The rule above -- a character is read, its READING is
;;; heard, and that is the word's channel -- is right for a kanji, which
;;; has several readings and is heard only inside a word.  A kana has one
;;; sound and is the sound: か IS ka.  Hear it and type ka is the first
;;; listening exercise there is, and without it a Japanese student heard
;;; nothing until a whole word had been read to mastery -- 528 answers
;;; on one profile, 126 kana known, and not one question by ear.
;;;
;;; HIRAGANA ONLY.  あ and ア are one sound, and hearing "a" cannot say
;;; which script it was written in, so giving katakana the channel too
;;; would ask the identical recording twice and call it two facts.
;;; Katakana keeps [read speak].  And not を: Kyoko says it as お, but its
;;; key is wo, so a student who heard it exactly right would be marked
;;; wrong -- a question that punishes a good ear is worse than none.
;;;
;;; Read off lp_forms directly rather than through lp_form_of, which is
;;; defined six hundred lines further down.
define lp_kana_heard(item);
    lvars item, p, hira = false, kanji = false;
    returnunless(lp_ilang(item) == "ja" and item /== "hi_wo")(false);
    for p in lp_forms(item) do
        if hd(p) == "hiragana" then true -> hira
        elseif hd(p) == "kanji" then true -> kanji
        endif;
    endfor;
    ;;; An imported kanji carries a hiragana form too -- its kun reading
    ;;; -- which is why the kanji form has to be absent, not only the
    ;;; hiragana one present.  lp_place_axes learned that the hard way.
    hira and not(kanji)
enddefine;

define lp_channels(item) -> chs;
    lvars item, k = lp_kind(item);
    ;;; A Japanese length contrast is heard and not said: the speech
    ;;; scorer times a held beat on a word the student is shown, which
    ;;; is :speak, and a pair has no single word to show.
    if     k == "sound" and lp_ilang(item) == "ja" then [hear]
    elseif k == "sound"    then [hear speak]
    ;;; A written confusion reads first and is heard second, and the
    ;;; order is the whole point: it is the half of a merge that can be
    ;;; asked with no voice installed, so `read` is its gate.
    elseif k == "confusion" then [read hear]
    ;;; A photograph is looked at and nothing else.  There is no
    ;;; reading version of "which statement describes this picture",
    ;;; because the picture is the whole stimulus -- take it away and
    ;;; there is no question left, only four sentences.
    elseif k == "photo"    then [see]
    elseif k == "pattern"  then [produce]
    elseif k == "phrase"   then [read hear]
    ;;; Read for now: 3分 shown, its reading chosen.  Heard comes with
    ;;; the number recordings (docs/langpop-business-and-counting.md).
    elseif k == "counter"  then
        if lp_count_hear_part(item) then [hear] else [read] endif
    elseif k == "word"     then [read hear speak]
    elseif k == "grapheme" then
        if lp_kana_heard(item) then [read hear speak] else [read speak] endif
    else                        [read]
    endif -> chs;
enddefine;

;;; The GATE channel: the one that decides whether the prerequisite graph
;;; opens.  Deliberately not the same question as whether the level has
;;; been passed, and the two must not be merged.
;;;
;;; Unlocking asks "may I proceed to something built on this?", and for
;;; reading something built on reading, reading is enough -- if the gate
;;; demanded every channel, then with no way to verify `hear` nothing
;;; would ever unlock and the ladder could not be climbed at all.
;;; Passing a level asks "have you actually learned this?", and that is
;;; what the exit criteria are for; they now name their channel, so a
;;; reading vocabulary of 5000 beside a listening vocabulary of 1500 is
;;; reported as two numbers instead of being averaged into a comfortable
;;; one.
define lp_primary(item) -> ch;
    lvars item;
    hd(lp_channels(item)) -> ch;
enddefine;

;;; Which channels this build can actually check.
;;;
;;; `hear` WAS absent, on the grounds that there is no audio anywhere in
;;; langpop.  Those grounds expired when Stage 0 shipped, and the mistake
;;; underneath them is worth keeping on the record: `hear` and `produce`
;;; were parked together as "audio", when hearing needs a SPEAKER and
;;; only producing needs a microphone.  A listening question -- play the
;;; word, the student types what they heard -- is a typed answer graded
;;; by exact match, exactly as a reading question is.  Nothing in it is
;;; machine-judged, so it needs no new evidence tier: the only machine
;;; involved is the one that spoke.
;;;
;;; It is conditional rather than constant because it is a fact about the
;;; INSTALLATION.  A machine with no voice configured cannot ask a
;;; listening question and must go on saying `needs_audio`, rather than
;;; reporting a listening vocabulary of zero -- which would read as a
;;; student who failed instead of a tutor that cannot ask.
;;;
;;; `produce` stays unverifiable by typing, for the harder reason: it
;;; wants a microphone, which is Stage 1 and Stage 2 of
;;; docs/langpop-audio.md.  The self-report path stays too -- a
;;; criterion can still be driven by an assignment at tier 2, capped
;;; below MASTERY -- so "your reading is at N2 and I cannot certify your
;;; production" remains sayable, and true.
lconstant VERIFIABLE = [read produce];
lconstant VERIFIABLE_HEARD = [hear];

;;; `see` is kept apart from VERIFIABLE for exactly the reason `hear` is,
;;; and the reason is the same sentence with one word changed: it is a
;;; fact about the INSTALLATION and about the client, not about the
;;; student.  A machine whose photographs have not been fetched, or a
;;; client that cannot put a picture on a screen, must go on saying it
;;; cannot ask rather than reporting a score of zero -- which would read
;;; as a student who failed instead of a tutor that cannot ask.
;;;
;;; It is NOT lumped in with VERIFIABLE_HEARD, though the shape is
;;; identical, because the two can be true separately: a terminal client
;;; with a speaker and no pixels can hear and cannot see, and a silent
;;; browser is the other way round.  One list could not say that.
lconstant VERIFIABLE_SEEN = [see];

;;; ------------------------------------------------- the client's claim
;;; WHO CAN MAKE THE SOUND stops being a fact about this machine as soon
;;; as the client is somewhere else.  audio.conf names a SHELL COMMAND --
;;; `say -v Kyoko -f %i -o %o` -- and a phone, a browser and a Windows
;;; application have no shell to run it in and no %o to write it to.  So
;;; a voice cannot go on being something the server reads off its own
;;; disk: it has to be something the client DECLARES, which is what
;;; session.open's `capabilities` is for.
;;;
;;; false means NO CLAIM WAS MADE, and that is deliberately not the same
;;; as a claim of nothing.  The TUI, the oracle and every caller written
;;; before this field existed say nothing at all, and must go on behaving
;;; exactly as they did -- which means falling back to this
;;; installation's own voice.  A client that sends
;;; `{"audio": {"play": []}}` is saying something quite different: I am
;;; here, I have no speaker, do not ask me to listen.  One `false`
;;; cannot carry both meanings, so absence and emptiness are kept apart.
;;;
;;; {play, tts, record, show}: can it play sound handed to it, which
;;; languages can it speak for itself, can it record, can it display an
;;; image handed to it.
;;;
;;; `show` arrived with the `see` channel and takes the same shape as
;;; `play` for the same reason -- a photograph, like a wav, is bytes the
;;; server hands over and the client renders -- but it is a SEPARATE
;;; claim, because a terminal with a speaker is not a browser with a
;;; canvas and the two capabilities have never travelled together.
vars lp_client_caps = false;

define lp_cap_play() -> yes;
    lvars yes = (not(lp_client_caps) or lp_client_caps(1)) and true;
enddefine;

;;; The languages the CLIENT can synthesise for itself.  Carried now and
;;; NOT YET TRUSTED for askability, which is the cautious half of this
;;; change: lp_hear_question refuses to ask a word until a wav for it is
;;; cached at the normal rate, and that cache is on the server.  So a
;;; browser that says 日本語 perfectly well still gets no listening
;;; question here until that precondition is lifted -- and lifting it
;;; also means giving `timing_sensitive` teeth, because the mora scorer
;;; was calibrated against one render and a geminate judged against a
;;; voice nobody has heard is a measurement of nothing.  Both belong
;;; with the askability change; neither belongs with carrying the claim.
define lp_cap_tts() -> langs;
    lvars langs = if lp_client_caps then lp_client_caps(2) else [] endif;
enddefine;

;;; Recording is the microphone half, and it is unavoidably the client's:
;;; a browser and a phone can record and this process cannot reach their
;;; hardware.  Read by nothing yet, for the same reason as lp_cap_tts.
define lp_cap_record() -> yes;
    lvars yes = (not(lp_client_caps) or lp_client_caps(3)) and true;
enddefine;

;;; Can the client put a picture in front of the student.  Absent is a
;;; claim of nothing in particular and means "behave as before", which
;;; for `see` is the same default `play` takes: assume it can, because
;;; every caller that predates the field is a caller we must not break.
;;; A client that says `{"image": {"show": []}}` is saying something
;;; else -- I am here and I have no screen for this.
define lp_cap_show() -> yes;
    lvars yes = (not(lp_client_caps)
                 or datalength(lp_client_caps) < 4
                 or lp_client_caps(4)) and true;
enddefine;

;;; audio.p is loaded on demand, so this asks "is there a voice in this
;;; session", and the `and` short-circuits before naming anything
;;; audio.p defines.

;;; THE STUDENT'S OWN SWITCH, `:audio off`.  A library, a train, a
;;; sleeping household: the machine can speak and the student does not
;;; want it to.  Off means no sound at all -- no listening questions are
;;; chosen, and :say declines -- and it sticks, in the profile, because
;;; the reason for it usually outlasts the sitting.  Read here, so the
;;; one place that decides whether a listening question is possible
;;; decides this too.
vars lp_sound = true;
vars procedure lp_muted;

;;; CANNOT, AND NOT NOW, ARE DIFFERENT ANSWERS, and they were one.
;;;
;;; lp_hear_able: is there a voice here, and a client that can play it.
;;; A fact about the machine.  When it is false, nothing that needs an
;;; ear can ever be asked here, and a criterion on `hear` is EXCUSED --
;;; the lp_ungateable argument, a tool's limit is not a student's.
;;;
;;; lp_can_hear: that, and the student has not said `:audio off`, and
;;; the speaker is not muted.  A fact about this minute.  When only this
;;; one is false, listening questions are not chosen and what needs an
;;; ear WAITS.
;;;
;;; lp_verifiable read the second where it meant the first, so `:audio
;;; off` made vocabulary(50, hear) "not checkable here", which excused
;;; it, which let a rung be passed with its listening half never asked:
;;; turn the sound off and half the criteria go away.  Nobody did it; the
;;; status line said it in so many words -- "not holding you up".
define lp_hear_able() -> yes;
    lvars yes = (lp_audio_loaded and lp_audio_ready(lp_lang)) and true;
    ;;; A client that said it cannot play is a machine that cannot.
    if yes and not(lp_cap_play()) then false -> yes endif;
enddefine;

define lp_can_hear() -> yes;
    lvars yes = (lp_audio_loaded and lp_audio_ready(lp_lang)) and true;
    if yes and not(lp_sound) then false -> yes endif;
    if yes and lp_muted() then false -> yes endif;
    ;;; AND A CLIENT THAT SAID IT CANNOT PLAY GETS NO LISTENING
    ;;; QUESTIONS, however well this machine can speak.  Until now the
    ;;; server asked whether IT could hear and sent the answer to a
    ;;; client that could not: client.p has no audio branch at all, so a
    ;;; listening question fell through to its `else` arm and printed
    ;;; `prompt`, which is null for a hear question BY DESIGN -- there is
    ;;; nothing to read, that being the whole point.  The student would
    ;;; have been shown nothing, typed something, and been marked wrong.
    ;;; It has never happened, because lp_hear_plan asks only about words
    ;;; already mastered by eye and the one client that cannot play has
    ;;; no such student; but it was waiting, and the claim removes it
    ;;; rather than relying on every future client to remember.
    if yes and not(lp_cap_play()) then false -> yes endif;
enddefine;

;;; Whether a photograph can be put in front of this student.
;;;
;;; Two halves, and only the second is new.  There must be photographs in
;;; the graph at all -- `lp_photos_ready` -- which is the `see` analogue
;;; of "is there a voice in this session", and it is false in any
;;; checkout whose graph/*/photos.pl is absent.  And the client must be
;;; able to show one.
;;;
;;; Note what is NOT asked here: whether a particular file is on disk.
;;; That is per item and belongs in lp_see_question, exactly as the
;;; cached-wav precondition belongs in lp_hear_question.  A missing file
;;; makes one question unaskable; it does not mean the tutor is blind.
;;; photo/2 records a path relative to the repository root, like every
;;; other path in the graph.  Resolving it through find_dir() rather
;;; than trusting the working directory is what lets the server be
;;; started from anywhere -- the same fix c9a72f0 made for the graph
;;; files themselves, which this would otherwise have undone.
define lp_photo_file(item) -> path;
    lvars item, rel = lp_photos(item);
    ;;; A quoted atom comes back from Prolog as a WORD, not a string, and
    ;;; <> wants two strings.
    if rel then find_dir() <> (rel sys_>< '') else false endif -> path;
enddefine;

define lp_can_see() -> yes;
    lvars yes = lp_photos_ready and lp_cap_show();
enddefine;

define lp_verifiable(ch);
    lvars ch;
    member(ch, VERIFIABLE)
    or (member(ch, VERIFIABLE_HEARD) and lp_hear_able())
    or (member(ch, VERIFIABLE_SEEN) and lp_can_see())
enddefine;

;;; ------------------------------------------------- files, as bytes
;;; Generic I/O, and deliberately not in audio.p where both of these
;;; were first written.  A stimulus the client cannot reach by path has
;;; to travel down the line it is already on, and that is as true of a
;;; photograph as of a wav -- so the encoder belongs to neither channel
;;; and sits under both.

;;; Byte-exact, which discin and lp_read_file are not promised to be: org
;;; `true` is Poplog's raw mode (REF * SYSIO), so a 0x8b in the middle of
;;; a wav arrives as 139 and not as whatever a text device would make of
;;; it.
define lp_read_bytes(path) -> s;
    lvars path, dev, buf = inits(8192), got, n = 0, i;
    false -> s;
    returnunless(sys_file_exists(path));
    sysopen(path, 0, true, `A`) -> dev;
    returnunless(dev);
    repeat
        sysread(dev, buf, 8192) -> got;
        quitif(got == 0);
        for i from 1 to got do buf(i); n + 1 -> n endfor;
    endrepeat;
    sysclose(dev);
    consstring(n) -> s;
enddefine;

;;; RFC 4648, no line breaks -- the 72-column wrapping LIB * MIMENCODE
;;; does is for mail bodies, and this goes in a JSON string where a
;;; newline is an escape sequence somebody has to pay for twice.
;;;
;;; Written here rather than taken from LIB * MIMENCODE for two reasons:
;;; that library writes to a consumer or a file and this wants a string,
;;; and it reads its input through discin, which is the text device this
;;; whole section exists to avoid.
;;;
;;; `fi_` is NOT used on the shifts.  There is no fi_>> in Pop-11 --
;;; mimencode.p mixes `>>` with `fi_<<` for exactly that reason -- and a
;;; non-existent operator is a compile error inside a procedure nothing
;;; had called yet, which is a slow way to find out.  Verified against
;;; /usr/bin/base64: identical output for the empty string, one, two and
;;; three byte inputs, RFC 4648's own `any carnal pleasure.` vectors, and
;;; five real wavs out of the cache totalling 77,897 characters.
lconstant B64 =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

define lp_base64(s) -> b;
    lvars s, len = datalength(s), i = 1, n = 0, a, bb, c;
    until i > len do
        s(i) -> a;
        if i + 1 =< len then s(i + 1) else false endif -> bb;
        if i + 2 =< len then s(i + 2) else false endif -> c;
        B64((a >> 2) + 1);
        B64((((a && 2:11) << 4) || (if bb then bb >> 4 else 0 endif)) + 1);
        ;;; A missing third byte is two output characters and one pad; a
        ;;; missing second is one and two.  Both are the tail, so the
        ;;; loop ends either way.
        if bb then
            B64((((bb && 2:1111) << 2) || (if c then c >> 6 else 0 endif)) + 1)
        else `=` endif;
        if c then B64((c && 2:111111) + 1) else `=` endif;
        n + 4 -> n; i + 3 -> i;
    enduntil;
    consstring(n) -> b;
enddefine;

define lp_bel(item, ch) -> b;
    lvars item, ch;
    lp_beliefs(lp_bkey(lp_user, item, ch)) -> b;
enddefine;

define lp_mastered_on(item, ch);
    lvars item, ch;
    lp_bel(item, ch) >= MASTERY
enddefine;

;;; Mastered FOR THE PURPOSE OF UNLOCKING -- see lp_primary above.
;;; A roll-up is the one kind of item whose mastery is not its own
;;; belief -- see lp_rollup_mastered, defined after the machinery it
;;; reads from the graph.
vars procedure lp_rollup_mastered;

define lp_mastered(item);
    lvars item;
    lp_bel(item, lp_primary(item)) >= MASTERY
    or lp_rollup_mastered(item)
enddefine;

;;; -------------------------------------- Pop-11 procedures AS predicates
;;; lp_known/2 is the join: schema.pl's ready/4 calls it as if it were a
;;; table of facts, and it is a property lookup over evidence recorded
;;; this minute.  Succeeding means calling the continuation; not calling
;;; it is failure.  No binding, so no prolog_unifyc here.

define :prolog lp_known/2(s, i, contn);
    lvars s, i, contn;
    if lp_mastered(prolog_deref(i)) then chain(contn) endif;
enddefine;

define :prolog lp_known_now/1(i, contn);
    lvars i, contn;
    if lp_mastered(prolog_deref(i)) then chain(contn) endif;
enddefine;

;;; A prerequisite nothing can check does not hold the door shut.
;;;
;;; lp_mastered reads the GATE channel, and for a sound item the gate is
;;; `hear` -- which is outside VERIFIABLE, so a sound can never be
;;; mastered, so anything requiring one is locked for ever.  All twelve
;;; English contrasts are sounds.  The consequence was not that the
;;; English pre-school rung measured badly: it was that the rung had
;;; NOTHING READY, ever, and the tutor said "nothing here can be checked
;;; by typing" to every student who ever opened it.
;;;
;;; The channels note already makes this argument one level down -- "if
;;; the gate demanded every channel, then with no way to verify hear
;;; nothing would ever unlock and the ladder could not be climbed at
;;; all" -- and this is the same argument about prerequisites.  The edge
;;; is still true and still teaches order; it simply cannot be a
;;; condition, because the tutor has no way to satisfy it.
;;;
;;; What it does NOT do is let the student pass anything.  s_final is
;;; still unmastered, sound_contrasts is still unreachable, and --audit
;;; still says needs_audio.  It unlocks the teaching, not the criterion.
;;; REFINED when `hear` became verifiable, and the refinement is the
;;; point.  This used to ask "is the gate channel outside VERIFIABLE?",
;;; which exempted every sound item because `hear` was unverifiable
;;; wholesale.  Install a voice and that exemption vanishes -- so the
;;; twelve English contrasts, which are sound items that no listening
;;; question can yet ask (a contrast wants a minimal PAIR, not a word),
;;; would have gone straight back to locking the whole English ladder.
;;; That is the defect 570849c fixed, re-entering by the back door.
;;;
;;; The right test was never about the channel in the abstract: it is
;;; whether THIS ITEM can be asked about at all.  A prerequisite nothing
;;; can check does not hold the door shut, and it makes no difference
;;; whether the reason is a missing microphone or a missing probe.
;;; Can nothing ever move this item's gate belief?
;;;
;;; For `read` and `produce` the answer is the channel alone, exactly as
;;; it was before listening existed -- and deliberately NOT drillability,
;;; which was the first attempt and was wrong.  hiragana_all has no probe
;;; and is not drillable, but it is mastered THROUGH its 46 kana -- see
;;; lp_rollup_mastered -- so it is perfectly checkable and must go on
;;; holding the door shut.  Treating undrillable as uncheckable made
;;; every aggregate a free pass and declared all 50 starter words ready
;;; at the first question.
;;;
;;; For `hear` the channel became verifiable only because a voice is
;;; installed, so there it means precisely "a listening question can be
;;; asked" -- and where one cannot be, nothing has changed from the state
;;; before the voice arrived.  That is the case this clause exists for:
;;; the twelve English contrasts are sound items, their gate is `hear`,
;;; and no listening question can ask them (a contrast wants a minimal
;;; PAIR, not a word).  Without it, installing a voice would re-lock the
;;; entire English ladder -- the defect 570849c fixed, coming back in
;;; through the door Stage 0 opened.
define lp_ungateable(item) -> yes;
    lvars item, ch = lp_primary(item);
    if not(lp_verifiable(ch)) then true
    elseif member(ch, VERIFIABLE_HEARD) then not(lp_drillable_on(item, ch))
    ;;; Same clause, same reason: a photograph whose file is not on this
    ;;; disk cannot be asked about, and a prerequisite nothing can check
    ;;; does not hold the door shut.
    elseif member(ch, VERIFIABLE_SEEN) then not(lp_drillable_on(item, ch))
    else false
    endif -> yes;
enddefine;

define :prolog lp_unverifiable/1(i, contn);
    lvars i, contn;
    if lp_ungateable(prolog_deref(i)) then chain(contn) endif;
enddefine;

define :prolog lp_take/1(x, contn);
    lvars x, contn;
    conspair(prolog_full_deref(x), lp_taken) -> lp_taken;
    chain(contn);
enddefine;

define :prolog lp_item/5(i, k, l, lv, s, contn);
    lvars i, k, l, lv, s, contn, id = prolog_deref(i);
    prolog_deref(k) -> lp_kind(id);
    prolog_deref(l) -> lp_ilang(id);
    prolog_deref(lv) -> lp_ilevel(id);
    prolog_full_deref(s) -> lp_isrc(id);
    conspair(id, lp_items) -> lp_items;
    chain(contn);
enddefine;

define :prolog lp_form/3(i, sc, t, contn);
    lvars i, sc, t, contn, id = prolog_deref(i);
    lp_forms(id) <> [[% prolog_deref(sc), prolog_deref(t) %]] -> lp_forms(id);
    chain(contn);
enddefine;

define :prolog lp_gloss/3(i, lg, t, contn);
    lvars i, lg, t, contn, id = prolog_deref(i);
    lp_gl(id) <> [[% prolog_deref(lg), prolog_deref(t) %]] -> lp_gl(id);
    chain(contn);
enddefine;

;;; starter_kanji/2: the spelling the corpus uses for a kana-level word.
;;; Not a form -- see the facts' comment in graph/ja/items.pl -- so it
;;; gets its own table, and the (none, none) guard row is dropped here.
;;; photo/2 and depicts/2 + misdepicts/2 from graph/*/photos.pl.  The
;;; path is relative to the repository root, which is where every other
;;; graph path is anchored.
define :prolog lp_photo/2(i, p, contn);
    lvars i, p, contn, id = prolog_deref(i);
    prolog_deref(p) -> lp_photos(id);
    true -> lp_photos_ready;
    chain(contn);
enddefine;

;;; tv is `yes` for a statement true of the photograph and `no` for one
;;; plainly false of it.  Both are kept, and both are content: a
;;; distractor that has been checked against the picture is as much a
;;; hand-picked fact as the key is.
define :prolog lp_depict/3(i, tv, t, contn);
    lvars i, tv, t, contn, id = prolog_deref(i);
    ;;; The statement is stored as a STRING.  A quoted atom derefs to a
    ;;; word, and a word is interned -- fine for an item id, wrong for a
    ;;; sentence that goes on the wire and is compared with `=`.
    lp_depicts(id) <> [[% prolog_deref(tv), prolog_deref(t) sys_>< '' %]]
        -> lp_depicts(id);
    chain(contn);
enddefine;

define :prolog lp_skanji/2(i, k, contn);
    lvars i, k, contn, id = prolog_deref(i);
    unless id == "none" then prolog_deref(k) -> lp_skanjis(id) endunless;
    chain(contn);
enddefine;

;;; situation/2 from graph/*/travel.pl: where a phrase is used.  What
;;; lets a student ask for the trains and nothing else.
define :prolog lp_situ/2(i, sit, contn);
    lvars i, sit, contn, id = prolog_deref(i);
    unless id == "none" then prolog_deref(sit) -> lp_situs(id) endunless;
    chain(contn);
enddefine;

;;; written/2 and phrase_goal/2 from graph/ja/business.pl.
define :prolog lp_written_as/2(i, w, contn);
    lvars i, w, contn, id = prolog_deref(i);
    unless id == "none" then prolog_full_deref(w) sys_>< '' -> lp_writtens(id) endunless;
    chain(contn);
enddefine;

define :prolog lp_manner_why_is/2(i, w, contn);
    lvars i, w, contn, id = prolog_deref(i);
    unless id == "none" then
        prolog_full_deref(w) sys_>< '' -> lp_manner_whys(id)
    endunless;
    chain(contn);
enddefine;

define :prolog lp_manner_ask_is/6(i, a, r, x, y, z, contn);
    lvars i, a, r, x, y, z, contn, id = prolog_deref(i), w;
    unless id == "none" then
        lp_manner_asks(id) <> [% {% prolog_full_deref(a) sys_>< '',
            prolog_full_deref(r) sys_>< '',
            [% for w in [% x, y, z %] do
                   prolog_full_deref(w) sys_>< '' -> w;
                   if w /= '' then w endif
               endfor %] %} %] -> lp_manner_asks(id);
    endunless;
    chain(contn);
enddefine;

define :prolog lp_near_phrase/2(a, b, contn);
    lvars a, b, contn;
    prolog_deref(a) -> a; prolog_deref(b) -> b;
    unless a == "none" then
        b :: lp_nears(a) -> lp_nears(a);
        a :: lp_nears(b) -> lp_nears(b);
    endunless;
    chain(contn);
enddefine;

define :prolog lp_phrase_goal_is/2(i, g, contn);
    lvars i, g, contn, id = prolog_deref(i);
    unless id == "none" then prolog_deref(g) -> lp_phrase_goals(id) endunless;
    chain(contn);
enddefine;

;;; counter/2 from graph/ja/counting.pl: which of count.p's counters an
;;; item is, or `calendar` for working out a date.
define :prolog lp_counter_item/2(i, name, contn);
    lvars i, name, contn, id = prolog_deref(i);
    unless id == "none" then prolog_deref(name) -> lp_counts(id) endunless;
    chain(contn);
enddefine;

;;; For check(graph): does count.p know this counter?
define :prolog lp_count_is/1(name, contn);
    lvars name, contn, n = prolog_deref(name);
    if lp_count_known(n)
    or member(n, [hear_numbers hear_times hear_dates hear_lengths]) then
        chain(contn)
    endif;
enddefine;

;;; reply/2 from the same lists: `cue` is said to the traveller and
;;; `reply` is something they can say back.  Kept both ways round -- the
;;; drill needs a reply's cues to ask it and a cue's replies to keep
;;; every one of them out of the wrong options.
define :prolog lp_reply/2(c, r, contn);
    lvars c, r, contn, cue = prolog_deref(c), ans = prolog_deref(r);
    unless cue == "none" then
        lp_cues(ans) <> [^cue] -> lp_cues(ans);
        lp_replies(cue) <> [^ans] -> lp_replies(cue);
    endunless;
    chain(contn);
enddefine;

define :prolog lp_conf/3(a, b, w, contn);
    lvars a, b, w, contn, x = prolog_deref(a), y = prolog_deref(b),
          why = prolog_full_deref(w);
    lp_confs(x) <> [[% y, why %]] -> lp_confs(x);
    lp_confs(y) <> [[% x, why %]] -> lp_confs(y);
    chain(contn);
enddefine;

define :prolog lp_ladder/3(l, n, lv, contn);
    lvars l, n, lv, contn;
    lp_ladders <> [[% prolog_deref(l), prolog_deref(n), prolog_deref(lv) %]]
        -> lp_ladders;
    chain(contn);
enddefine;

define :prolog lp_exit/5(l, lv, c, th, ms, contn);
    lvars l, lv, c, th, ms, contn;
    lp_exits <> [[% prolog_deref(l), prolog_deref(lv), prolog_full_deref(c),
                    prolog_deref(th), prolog_deref(ms) %]] -> lp_exits;
    chain(contn);
enddefine;

;;; An item's place on a named difficulty scale.  Keyed by item AND scale
;;; in one word, because an item sits on several at once.
define :prolog lp_rank/3(i, sc, n, contn);
    lvars i, sc, n, contn;
    prolog_deref(n) -> lp_ranks(consword((prolog_deref(i) sys_>< '') <> '|'
                                         <> (prolog_deref(sc) sys_>< '')));
    chain(contn);
enddefine;

define lp_rank_of(item, scale) -> n;
    lvars item, scale;
    lp_ranks(consword((item sys_>< '') <> '|' <> (scale sys_>< ''))) -> n;
enddefine;

define :prolog lp_generated/5(sc, l, lv, n, d, contn);
    lvars sc, l, lv, n, d, contn;
    lp_gens <> [[% prolog_deref(sc), prolog_deref(l), prolog_deref(lv),
                   prolog_deref(n), prolog_deref(d) %]] -> lp_gens;
    chain(contn);
enddefine;

define :prolog lp_resource/6(r, l, k, t, u, c, contn);
    lvars r, l, k, t, u, c, contn;
    lp_rsrc <> [[% prolog_deref(r), prolog_deref(l), prolog_deref(k),
                   prolog_deref(t), prolog_deref(u), prolog_deref(c) %]] -> lp_rsrc;
    chain(contn);
enddefine;

;;; ------------------------------------------------------ plain files
define lp_read_file(path) -> s;
    lvars path, dev = false, c, n = 0;
    false -> s;
    returnunless(sys_file_exists(path));
    discin(path) -> dev;
    repeat
        dev() -> c;
        quitif(c == termin);
        c; n + 1 -> n;
    endrepeat;
    consstring(n) -> s;
enddefine;

;;; WRITTEN BESIDE AND MOVED INTO PLACE.  The TUI saves after every
;;; question, so a sitting closed with Ctrl-C or by shutting the window
;;; keeps its answers; that makes a kill DURING a write a thing that
;;; happens, and discout writes in place, so it would leave half a
;;; profile.  A rename is all or nothing.  The move keeps the one back
;;; version (`name-`) the plain discout used to; the scratch file keeps
;;; none, or every save would leave a `name.new-` behind as well.
define lp_write_file(path, s);
    lvars path, s, tmp = path <> '.new', dev, c, was = pop_file_versions;
    dlocal pop_file_versions = false;
    discout(tmp) -> dev;
    for c in_string s do dev(c) endfor;
    dev(termin);
    was -> pop_file_versions;
    sys_file_move(tmp, path);
enddefine;

;;; ----------------------------------------------------- loading the graph
;;; One compile, not seven.  Poplog Prolog's prolog_compile has RECONSULT
;;; semantics per predicate: a second file that defines item/5 silently
;;; replaces the clauses the first one gave it, and `:- dynamic` does not
;;; change that.  So the graph is concatenated and compiled once.  The
;;; files stay separate on disk, because a per-language file is the unit
;;; a human curates, and the manifest below is the load order.
lconstant GRAPH_FILES = ['graph/schema.pl' 'graph/resources.pl'
                         'graph/ja/ladder.pl' 'graph/ja/kana.pl'
                         'graph/ja/items.pl' 'graph/ja/travel.pl'
                         'graph/ja/counting.pl'
                         'graph/ja/business.pl'
                         'graph/en/ladder.pl' 'graph/en/items.pl'
                         'graph/en/a1.pl' 'graph/en/a2.pl'
                         'graph/en/b1.pl'
                         'graph/en/travel.pl'
                         'graph/en/photos.pl'];

;;; The imported levels.  Each of these is a BUILD PRODUCT written by
;;; import.p out of upstream reference data; none is committed, and the
;;; one difference from GRAPH_FILES above is that a MISSING one is not an
;;; error -- it is a level whose content has not been built, which is a
;;; thing the graph can say (schema.pl's content_built/2) and the tutor
;;; can pass on.
;;;
;;; A declared list and not a directory scan, for two reasons.  The small
;;; one is that sys_file_match has a known defect on macOS.  The real one
;;; is that a curator who adds an import should have to say so here: a
;;; graph that grew a level because a file appeared in a build directory
;;; is not a graph anybody can reason about.
;;; The build products the engine will load if they are there.  Hand
;;; listed rather than globbed, which is the right trade -- a directory
;;; scan would load whatever happened to be lying in it -- but it means a
;;; new import level has to be declared here, and nothing used to say so:
;;; `--source cmudict --level preschool` wrote preschool-sounds.pl, the
;;; engine never read it, and imp_verify duly reported all 23 facts as
;;; LOST.  The verifier was right and the message was baffling, so the
;;; importer now refuses the write instead (see lp_generated_files).
lconstant GRAPH_GENERATED = ['graph/ja/generated/n5-kanji.pl'
                             'graph/ja/generated/n5-words.pl'
                             'graph/ja/generated/n4-kanji.pl'
                             'graph/ja/generated/n4-words.pl'
                             'graph/ja/generated/n3-kanji.pl'
                             'graph/ja/generated/n3-words.pl'
                             'graph/ja/generated/n2-words.pl'
                             'graph/ja/generated/n2-kanji.pl'
                             'graph/ja/generated/n1-kanji.pl'
                             'graph/en/generated/a1-sounds.pl'
                             'graph/en/generated/preschool-sounds.pl'
                             'graph/en/generated/a1-inflections.pl'
                             'graph/en/generated/a1-frequency.pl'
                             'graph/en/generated/a2-sounds.pl'
                             'graph/en/generated/a2-inflections.pl'
                             'graph/en/generated/a2-frequency.pl'
                             'graph/en/generated/b1-sounds.pl'
                             'graph/en/generated/b1-inflections.pl'
                             'graph/en/generated/b1-frequency.pl'];

define lp_generated_files() -> l; lvars l = GRAPH_GENERATED; enddefine;

;;; WITHOUT THE IMPORTED CONTENT, and without moving a single file.
;;;
;;; The suites and --check are both required to pass on a tree where
;;; nothing has been imported, because that is what a fresh clone is, and
;;; it is the case that catches an assumption about content that happens
;;; to be built.  The way to run it used to be to move
;;; graph/*/generated/*.pl aside and back by hand, and that is a shell
;;; dance with a hole in it: a restore that puts the English files in the
;;; Japanese directory leaves a tree that still loads, still passes
;;; --check with the same item count, and drops 28 checks without a word,
;;; because a generated file that is not where the manifest says is
;;; indistinguishable from one that was never built.  It happened here,
;;; and the `ls | wc -l` that was meant to confirm the restore is what
;;; hid it -- five files in one directory counts as five.
;;;
;;; So it is a switch now, and the files stay where they are.
define lp_no_content() -> yes;
    lvars v = systranslate('LANGPOP_NO_CONTENT'), yes;
    (v and v /= '' and v /= '0' and true) -> yes;
enddefine;

;;; THE DRAFTS, for trying phrases no native speaker has passed yet
;;; (graph/ja/business.pl).  Off unless asked for: never for students.
define lp_drafts_on() -> yes;
    lvars v = systranslate('LANGPOP_DRAFTS'), yes;
    (v and v /= '' and v /= '0' and true) -> yes;
enddefine;

;;; Load the graph, optionally holding one generated file back.  The
;;; importer is why that argument exists: it reads the graph to check that
;;; an id is not already taken, and its own previous output would
;;; otherwise answer yes to every id it is about to write again.
define lp_load_except(skip);
    lvars skip, f, src = '', s;
    for f in GRAPH_FILES do
        lp_read_file(langpop_dir <> f) -> s;
        unless s then mishap(langpop_dir <> f, 1, 'langpop: graph file missing') endunless;
        src <> '\n% ==== ' <> f <> '\n' <> s -> src;
    endfor;
    if lp_drafts_on() then src <> '\ndrafts(on).\n' -> src endif;
    for f in GRAPH_GENERATED do
        nextif(lp_no_content());
        nextif(skip and f = skip);
        lp_read_file(langpop_dir <> f) -> s;
        nextunless(s);                  ;;; not built: see above
        src <> '\n% ==== ' <> f <> '\n' <> s -> src;
    endfor;
    prolog_compile(stringin(src));
enddefine;

define lp_load();
    lp_load_except(false);
enddefine;

;;; Run a goal and collect whatever it handed to lp_take/1.  Every query
;;; in this file goes through here, which is why there is no string
;;; building: the goal is a term, made in Pop-11.
define lp_ask(/* args */ name, arity) -> answers;
    lvars name, arity, answers;
    ;;; Dynamically local, so a query may run INSIDE another query's
    ;;; continuation without emptying its basket: lp_known now reaches
    ;;; lp_rollup_mastered, whose first call builds the edge and probe
    ;;; caches with queries of their own, in the middle of plan/3.
    dlocal lp_taken;
    [] -> lp_taken;
    erase(prolog_invoke(prolog_maketerm(/* args */ name, arity)));
    rev(lp_taken) -> answers;
enddefine;

;;; Worded from the graph, cached, and dropped whenever it is reloaded.
vars lp_crit_words = false, lp_crit_words_for = false, lp_trap_picks = false;

define lp_index();
    ;;; The properties are cleared and not merely overwritten.  index/0
    ;;; only ever ASSIGNS, so a second load left every item of the first
    ;;; one still answering lp_ilang -- which the importer found the hard
    ;;; way: it loads the graph twice on purpose, and the second pass
    ;;; reported all 120 of its own previous ids as already taken.
    clearproperty(lp_kind); clearproperty(lp_ilang);
    clearproperty(lp_ilevel); clearproperty(lp_isrc);
    clearproperty(lp_forms); clearproperty(lp_gl); clearproperty(lp_confs);
    clearproperty(lp_photos); clearproperty(lp_depicts);
    clearproperty(lp_glosspool);
    false -> lp_photos_ready;
    clearproperty(lp_skanjis);
    clearproperty(lp_situs);
    clearproperty(lp_writtens); clearproperty(lp_phrase_goals);
    clearproperty(lp_nears);
    clearproperty(lp_manner_whys); clearproperty(lp_manner_asks);
    false -> lp_goals_open;
    clearproperty(lp_counts);
    clearproperty(lp_cues);
    clearproperty(lp_replies);
    clearproperty(lp_ranks);
    [] -> lp_items; [] -> lp_ladders; [] -> lp_exits; [] -> lp_rsrc;
    [] -> lp_gens;
    false -> lp_edges_ready;
    clearproperty(lp_crit_cache);
    clearproperty(lp_place_cache);
    false -> lp_crit_words; false -> lp_trap_picks;
    false -> lp_kanji_map_ready;
    lp_ask("index", 0).erase;
    rev(lp_items) -> lp_items;
    ;;; The kana-to-romaji map is built on first use rather than here --
    ;;; it reads the graph through lp_form_of, which is defined further
    ;;; down this file, and a call to it from up here would compile
    ;;; against an undefined variable.
    false -> lp_kana_rom_ready;
enddefine;

;;; ------------------------------------------------------- reading the graph
define lp_form_of(item, script) -> t;
    lvars item, script, p;
    false -> t;
    for p in lp_forms(item) do
        if hd(p) == script then hd(tl(p)) -> t; return endif;
    endfor;
enddefine;

;;; The face of an item: what to show when one form has to stand for it.
;;;
;;; Per language, because the face of an item is the form in the language
;;; it belongs to.  Two stale orders were fixed here in turn.  A flat
;;; hiragana-first list was right while every item was a kana or a
;;; kana-only starter word, and made :why k_4e00 head itself ひと rather
;;; than 一 once the import brought in characters -- the reading standing
;;; in for the character it is a reading OF.  Putting kanji first then
;;; did the same thing to English: a loanword trap headed itself マンション
;;; while `mansion`, the English word the item exists to teach, appeared
;;; nowhere on it.
define lp_any_form(item) -> t;
    lvars item, script, order;
    if lp_ilang(item) == "en" then [latin ipa katakana hiragana kanji romaji]
    else                           [kanji hiragana katakana latin ipa romaji]
    endif -> order;
    for script in order do
        lp_form_of(item, script) -> t;
        returnif(t);
    endfor;
    item -> t;
enddefine;

define lp_gloss_of(item, lang) -> t;
    lvars item, lang, p;
    false -> t;
    for p in lp_gl(item) do
        if hd(p) == lang then hd(tl(p)) -> t; return endif;
    endfor;
enddefine;

define lp_levels(lang) -> ls;
    lvars lang, l;
    [] -> ls;
    for l in lp_ladders do
        if hd(l) == lang then conspair(hd(tl(tl(l))), ls) -> ls endif;
    endfor;
    rev(ls) -> ls;
enddefine;

;;; What the student may be taught next, out of ready/4 -- and then the
;;; one thing ready/4 cannot know, which is what they are learning FOR.
;;;
;;; A PHRASE IS FOR A TRIP (graph/ja/travel.pl) OR FOR WORK
;;; (graph/ja/business.pl), and under any goal but its own it is left
;;; out, so the exam student's plan is what it was before there were
;;; phrases.  Under its own goal the phrases go to the FRONT:
;;; lp_choose breaks a tie in plan order, and a traveller with eight
;;; hundred N5 words ready and a flight on Friday wants "which platform"
;;; before the eight hundredth noun.
vars procedure (lp_goal, lp_kind);

;;; Is this phrase one the student's goal is for?
define lp_phrase_wanted(i) -> yes;
    lvars i, yes = lp_phrase_goals(i) == lp_goal();
enddefine;

define lp_plan() -> items;
    lvars items, i, ph, rest;
    lp_ask(lp_user, lp_lang, lp_level, "plan", 3) -> items;
    ;;; built in one pass each: appending item by item is quadratic, and
    ;;; an N5 plan is eight hundred items long, asked for every question
    [% for i in items do
           if lp_kind(i) == "phrase" and lp_phrase_wanted(i) then i endif
       endfor,
       ;;; the politeness of them once the phrases themselves are listed
       for i in items do
           if lp_kind(i) == "manner" and lp_phrase_wanted(i) then i endif
       endfor %] -> ph;
    [% for i in items do
           unless lp_kind(i) == "phrase" or lp_kind(i) == "manner" then i endunless
       endfor %] -> rest;
    ph <> rest -> items;
enddefine;

;;; A term printed the way Prolog wrote it, without pulling in the
;;; Prolog writer: enough for why/1's known(X) and missing(X).
define lp_term_str(t) -> s;
    lvars t, i, n;
    if prolog_complexterm(t) then
        (prolog_functor(t) sys_>< '') <> '(' -> s;
        prolog_arity(t) -> n;
        for i from 1 to n do
            s <> lp_term_str(prolog_full_deref(prolog_arg(i, t))) -> s;
            if i < n then s <> ', ' -> s endif;
        endfor;
        s <> ')' -> s;
    else
        t sys_>< '' -> s;
    endif;
enddefine;

;;; ------------------------------------------------------------- evidence
;;; Latency is essential here -- every pre-school exit criterion has a
;;; millisecond budget -- so it needs a REAL clock and not a CPU one.
;;; systime() is CPU time and barely moves while we wait for a human to
;;; type; sys_microtime() is microseconds of wall clock since the epoch
;;; (REF * TIMES, and now HELP * CLOCK, which did not mention it -- which
;;; is why this first shipped measuring whole seconds).  Measured at
;;; 354,849us across a 350ms sleep, with systime() at 0 over the same wait.
define lp_now_ms() -> ms;
    lvars ms;
    sys_microtime() div 1000 -> ms;
enddefine;

;;; -------------------------------------------------------------- muted
;;; A LISTENING QUESTION PLAYED INTO A MUTED SPEAKER is asked of a
;;; student who heard nothing, and the answer -- a guess, or "I do not
;;; know" -- is filed against them.  lp_drill already refuses to
;;; mark a question it could not PLAY; a muted machine plays perfectly,
;;; to nobody.  The first report of "the audio is broken" on this tutor
;;; was a muted laptop.
;;;
;;; So the machine is asked.  macOS answers through osascript; anywhere
;;; else there is nobody to ask and the answer is "not that I know",
;;; which is what it was before.  Volume at nought is muted by another
;;; name.  Nothing is ever CHANGED: the student muted it for a reason
;;; the tutor does not know, and is told, not overruled.
;;;
;;; Only where this process is the one playing: lp_mute_watch is set by
;;; the TUI's session.  The server's own speaker says nothing about a
;;; client's, and a test must not depend on the volume of the machine it
;;; runs on.
;;;
;;; Asking costs about 160 ms, so the answer is kept for MUTE_TTL and
;;; asked again fresh at the one moment it matters -- just before a
;;; listening question plays, and before its clock starts.
lconstant MUTE_TTL = 5000;
vars lp_mute_watch = false,
     lp_mute_state = false, lp_mute_at = false,
     lp_mute_said = false;

;;; A procedure VARIABLE, so a test can stand in for the machine.
define vars lp_mute_probe() -> yes;
    lvars yes = false;
    returnunless(sys_file_exists('/usr/bin/osascript'));
    sysobey('[ "$(/usr/bin/osascript -e \'set v to get volume settings\''
            <> ' -e \'set m to false\' -e \'try\''
            <> ' -e \'if (output muted of v) is true then set m to true\''
            <> ' -e \'if (output volume of v) is 0 then set m to true\''
            <> ' -e \'end try\' -e \'m\' 2>/dev/null)" = true ]');
    pop_status == 0 -> yes;
enddefine;

;;; Asked now, whatever was last heard.
define lp_muted_now() -> yes;
    lvars yes = false;
    returnunless(lp_mute_watch);
    lp_mute_probe() -> yes;
    yes -> lp_mute_state; lp_now_ms() -> lp_mute_at;
enddefine;

define lp_muted() -> yes;
    lvars yes = false;
    returnunless(lp_mute_watch);
    if lp_mute_at and lp_now_ms() - lp_mute_at < MUTE_TTL then
        lp_mute_state -> yes
    else lp_muted_now() -> yes
    endif;
enddefine;

;;; SAID ONCE, when it becomes true, and once when it stops being: the
;;; sitting goes on with reading meanwhile, and a line on every question
;;; would be nagging about a choice that may be deliberate.
define lp_mute_note();
    returnunless(lp_mute_watch and lp_sound and lp_hear_able());
    if lp_muted() then
        unless lp_mute_said then
            true -> lp_mute_said;
            printf('  Your sound is muted, or turned right down, so I will not ask\n');
            printf('  listening questions -- you would be marked on what you could\n');
            printf('  not hear.  Turn it up and they come back.  Reading goes on.\n');
        endunless;
    elseif lp_mute_said then
        false -> lp_mute_said;
        printf('  Sound is back, so listening questions are too.\n');
    endif;
enddefine;

;;; OUTCOMES, and why there are four of them rather than two.
;;;
;;; A boolean threw away the most useful thing a wrong answer carries.
;;; A learner who freezes has told you something quite different from one
;;; who answers wrongly, and a learner who answers シ for ツ has told you
;;; something different again -- they knew it was a kana and knew roughly
;;; which, which is most of the way there.  The graph already states which
;;; pairs are confused (confusable/3), so the distinction is available
;;; for free and was simply being discarded.
;;;
;;;   "right"   answered correctly
;;;   "near"    wrong, but confused with a DECLARED confusable partner
;;;   "wrong"   wrong, with no recognisable confusion behind it
;;;   "skip"    no answer offered at all
;;;
;;; The beliefs differ accordingly: a near miss is nearly knowing, a
;;; freeze is the absence of a claim, and a wild guess sits between them.
;;; Only "right" counts toward an exit criterion, and only "skip" stops a
;;; placement descent -- which is the whole reason the four exist.
lconstant OUTCOMES = [right near wrong skip];

;;; lconstant is file-local, and audio.p has to check a verdict that came
;;; from somebody else's program against this list before handing it to
;;; lp_record -- which mishaps on an outcome it does not know, and a
;;; tutor crashing because a model said something unexpected is not an
;;; acceptable way to find out.
define lp_outcomes() -> l;
    lvars l = OUTCOMES;
enddefine;

define lp_outcome_ok(o); lvars o; o == "right" enddefine;

;;; The prerequisite edges, which index/0 deliberately does not collect
;;; -- the tutor only needs ready/4's one-level check, so the overlay
;;; would otherwise carry 800 pairs nothing reads.  Built on first use,
;;; the same way the kana map is, and for the same reason: it reads the
;;; graph through procedures defined further down this file.
vars lp_edges = newproperty([], 512, [], "perm");

;;; Declared, not left to the compiler to guess at.  lp_record infers
;;; from a check and lp_infer records what it inferred, so the two refer
;;; to each other and one of them must be forward.
vars procedure lp_record;

;;; THE ITEMS A CRITERION IS MEASURED OVER, asked of the graph once.
;;; The graph does not change while the program runs, and the answer was
;;; being asked for again after every answer a student gave: 60 ms a time
;;; for skill(dakuten), whose items are found by walking every requires/2
;;; fact, in a check that runs for every criterion of the rung.  Keyed by
;;; the criterion as text, because a Prolog term is a fresh structure
;;; each time it is read and a property compares by identity.  Emptied
;;; when the graph is loaded again.  The list is shared: do not update it.
define lp_criterion_items(c) -> items;
    lvars c, k = consword(lp_term_str(c)), items = lp_crit_cache(k);
    unless items then
        lp_ask(c, "criterion_items", 1) -> items;
        ;;; [] is a real answer and false is "not asked yet"
        if items == [] then "none" else items endif -> lp_crit_cache(k);
    endunless;
    if items == "none" then [] -> items endif;
enddefine;

define lp_build_edges();
    lvars t, a, b;
    returnif(lp_edges_ready);
    true -> lp_edges_ready;
    clearproperty(lp_edges);
    for t in lp_ask("edges", 0) do
        prolog_full_deref(prolog_arg(1, t)) -> a;
        prolog_full_deref(prolog_arg(2, t)) -> b;
        lp_edges(a) <> [^b] -> lp_edges(a);
    endfor;
enddefine;

define lp_edges_of(item) -> es;
    lvars item, es;
    lp_build_edges();
    lp_edges(item) -> es;
enddefine;

;;; EVERY PREREQUISITE OF AN ITEM IN PLACE, which is ready/4's last goal
;;; and was the slowest thing a student ever waited for.
;;;
;;; It used to be all_hold(requires(I, Pre), gate_ok(S, Pre)) in
;;; schema.pl, and Poplog's Prolog does not index clause heads: with I
;;; bound, requires(I, Pre) still walks all 12,505 requires facts, once
;;; per item, on every call.  ready/4 considers every item in the
;;; language, so one plan cost 9,741 x 12,505 unifications -- 2.8 seconds
;;; at N2, where it had been 0.03 at N5, and the engine asks for a plan
;;; once per QUESTION.  Measured per rung: 0.02, 0.03, 0.11, 1.01, 2.79.
;;;
;;; The edge table is the same one lp_why and lp_infer already read, and
;;; the walk is over an item's own two or three prerequisites.  What the
;;; two clauses of gate_ok/2 say is said here instead, in the same order:
;;; mastered, or else nothing can check it.
define :prolog lp_gates_ok/2(s, i, contn);
    lvars s, i, contn, pre;
    for pre in lp_edges_of(prolog_deref(i)) do
        returnunless(lp_mastered(pre) or lp_ungateable(pre));
    endfor;
    chain(contn);
enddefine;

;;; The same question for a Pop-11 caller, which the listening pool is.
define lp_prereqs_ok(i) -> yes;
    lvars i, yes = true, pre;
    for pre in lp_edges_of(i) do
        unless lp_mastered(pre) or lp_ungateable(pre) then
            false -> yes; return;
        endunless;
    endfor;
enddefine;

;;; Is the prerequisite WRITTEN INSIDE the item?
;;;
;;; This is what decides whether a correct answer says anything about a
;;; prerequisite, and it has to be decided here because requires/2 does
;;; not distinguish its three uses:
;;;
;;;   requires(w_tanjoubi, k_65e5)      containment -- 日 is in 誕生日
;;;   requires(w_mijikai, w_nagai)      teaching order -- 短い after 長い
;;;   requires(w_mijikai, hiragana_all) a roll-up over 46 kana
;;;
;;; Only the first carries an inference.  Knowing 短い says nothing about
;;; 長い, and reading one word exercises two kana out of forty-six.  Both
;;; fall out of this test for free: an antonym is not a substring, and a
;;; skill has no written form at all.
;;;
;;; Byte-wise substring, which is safe for UTF-8 rather than lucky: no
;;; character's encoding can appear inside another's at a non-boundary,
;;; because every continuation byte is distinguishable from every
;;; leading one.
;;; A kun reading that carries okurigana is stored as あ(う): the part
;;; the kanji says, then the part the word around it adds, rendered by
;;; the importer from KANJIDIC's dot notation.  The brackets are ASCII
;;; in an otherwise-kana string, so the two procedures that need the
;;; semantics can parse them and everything that just prints the form
;;; is correct for free.
define lp_kun_parts(g) -> (whole, stem);
    lvars g, i, c, whole = false, stem = false;
    g sys_>< '' -> g;
    issubstring('(', g) -> i;
    returnunless(i);
    substring(1, i - 1, g) -> stem;
    consstring(#| for c in_string g do
                      nextif(c == `(` or c == `)`); c
                  endfor |#) -> whole;
enddefine;

define lp_plain_form(g) -> g;
    lvars g, whole, stem;
    lp_kun_parts(g) -> (whole, stem);
    if whole then whole -> g else g sys_>< '' -> g endif;
enddefine;

define lp_contains(item, pre) -> yes;
    lvars item, pre, sc, a, b, yes = false;
    for sc in [kanji hiragana katakana latin] do
        lp_form_of(item, sc) -> a;
        lp_form_of(pre, sc) -> b;
        nextunless(a and b);
        ;;; brackets out first, or 会's あ(う) could never be found
        ;;; inside 会う's あう
        lp_plain_form(a) -> a; lp_plain_form(b) -> b;
        nextif(a = b);                      ;;; identity is not containment
        if issubstring(b, a) then true -> yes; return endif;
    endfor;
enddefine;

;;; Evidence the student never gave directly.  One level only: inferring
;;; transitively would compound an inference that is already sometimes
;;; wrong.
define lp_infer(item);
    lvars item, pre;
    for pre in lp_edges_of(item) do
        nextunless(lp_contains(item, pre));
        lp_record(pre, lp_primary(pre), 4, "right", 0);
    endfor;
enddefine;


;;; ------------------------------------------------- does it have a script
;;; Whether the language being learnt is written in a syllabary this
;;; build can draw a chart of.
;;;
;;; ASKED OF THE GRAPH, not written as `lp_lang == "ja"`.  A chart is a
;;; picture of a set of grapheme items, so the right question is
;;; whether this language HAS any -- which is the same move
;;; lp_place_axes makes when it derives the placement axes from the
;;; declared exit criteria rather than from a list of scripts.  A
;;; language that later arrives with a syllabary gets its chart, the
;;; big-glyph aid and both menu lines for free, and English stops
;;; being offered three things it cannot do.
;;;
;;; This was a real defect and not a cosmetic one: `:chart hiragana`
;;; inside `--lang en` wrote a kana chart and reported the path,
;;; cheerfully, because nothing anywhere asked whether the student was
;;; learning a language that has kana.
define lp_has_syllabary() -> yes;
    lvars i, yes = false;
    for i in lp_items do
        if lp_kind(i) == "grapheme" and lp_ilang(i) == lp_lang then
            true -> yes; return;
        endif;
    endfor;
enddefine;

;;; ---------------------------------------------------------- the aids
;;; Four things in here help a student who has not made a mistake of
;;; knowledge: the slip detector, ":oops", ":later", and the big glyph.
;;; Each can be
;;; turned off, and that switch is not a convenience for the tutor -- it
;;; is for the student.  An aid that cannot be refused is
;;; indistinguishable from a lower standard, and a learner who suspects
;;; they are leaning on one has no way to find out except to take it
;;; away.  Spaced-repetition services that offer these (WaniKani's
;;; "I typed it wrong" and its skip are the pattern) make them optional
;;; for exactly this reason, and they are right to.
;;;
;;; They are RECORDED rather than policed.  Turning one off and on again
;;; around a hard item would otherwise be invisible.  Instead every
;;; change is logged with the time; every journal entry already carries a
;;; time; so what was available at any given answer is reconstructible
;;; exactly -- at the cost of one record per change, rather than a wider
;;; field on every answer.
;;; `glyph` is the odd one of the four and belongs here anyway.  The
;;; other three forgive something; this one makes the question legible --
;;; a fourteen-stroke kanji in a terminal cell has strokes thinner than
;;; a pixel, so a wrong answer may be the renderer's and not the
;;; student's.  It is an aid by the test this list applies: a student who
;;; suspects they are leaning on it must be able to take it away, and
;;; reading 聞 small is itself a skill they may want to practise.
;;; `say` is the other one that forgives nothing.  It says the item
;;; aloud once the answer is in, so a sitting spent reading is also a
;;; sitting spent hearing.  An aid by the same test: it costs a second
;;; per answer, and a student going for speed may want it gone.
lconstant AIDS = [slip oops later glyph say];

;;; `true` has to be lifted in with ^, because `true` inside a list
;;; literal is the WORD true, which is not the boolean and is not false
;;; either -- so an unlifted default would read as on and never go off.
vars lp_aids = newproperty([[slip ^true] [oops ^true] [later ^true]
                            [glyph ^true] [say ^true]],
                           8, false, "perm"),
     lp_aid_log = [];                   ;;; [{aid on? when_ms} ...]

define lp_aid_names() -> l; lvars l = AIDS; enddefine;

;;; Declared forward: the queue lives next to lp_drill because lp_due
;;; needs lp_drillable, and lp_load_profile above here has to be able to
;;; empty it when the student changes.
vars procedure lp_queue_reset;

define lp_aid(a); lvars a; lp_aids(a) enddefine;

;;; `on` cannot be the parameter name: it is a Pop-11 syntax word, as
;;; `from`, `to`, `step` and `back` are, and it reads as the `for x on
;;; list` form inside the header.
define lp_aid_set(a, val) -> ok;
    lvars a, val, ok = false;
    returnunless(member(a, AIDS));
    true -> ok;
    returnif(lp_aid(a) == val);         ;;; no change is not a change
    val -> lp_aids(a);
    lp_aid_log <> [{% a, val, lp_now_ms() %}] -> lp_aid_log;
enddefine;

define lp_aids_reset();
    lvars a;
    for a in AIDS do true -> lp_aids(a) endfor;
    [] -> lp_aid_log;
enddefine;

define lp_aid_why(a) -> s;
    lvars a, s;
    if     a == "slip"  then 'one more go when a typed answer looks mistyped'
    elseif a == "oops"  then ':oops takes back the answer you just gave'
    elseif a == "glyph" then 'a complicated character is drawn big first'
    elseif a == "say"   then 'after you answer, I say it aloud'
    else                     'puts a question off until later today -- type it'
                             <> ' at a question'
    endif -> s;
enddefine;

define lp_aids_show();
    lvars a, n = length(lp_aid_log), nm;
    printf('\n');
    for a in AIDS do
        ;;; The big glyph is not offered to a student whose language has
        ;;; no graphemes: an aid you cannot use is not a choice.
        nextunless(a /== "glyph" or lp_has_syllabary());
        ;;; Padded by hand.  Poplog's printf has no field width for %p,
        ;;; and a ragged column of three is still a ragged column.
        a sys_>< '' -> nm;
        until length(nm) >= 6 do nm <> ' ' -> nm enduntil;
        printf('    %p %p %p\n',
               [% if lp_aid(a) then 'on ' else 'off' endif, nm, lp_aid_why(a) %]);
    endfor;
    printf('\n  :aids <name> on|off.  Changes are logged with the time');
    if n > 0 then printf(' (%p so far)', [^n]) endif;
    printf(',\n  so what was switched on at any answer stays recoverable.\n');
enddefine;

;;; ---------------------------------------------------------- the goal
;;; WHAT THE STUDENT IS LEARNING FOR.  A ladder of exam bands assumes
;;; everybody on it wants the exam, and a reader of the TOEIC book this
;;; track was drawn from said otherwise: somebody retired who wants
;;; English for a holiday is not levelling up a score, and somebody who
;;; wants to read is not either.  The graph is the same for all three --
;;; what a word requires does not depend on why it is wanted -- so the
;;; goal lives with the student, and moves two things only:
;;;
;;;   WHICH CRITERIA HOLD THE RUNG SHUT.  A reader is not kept at a
;;;   level by its listening counts.  They are still measured and still
;;;   printed, by name, as outside the goal: set aside is not hidden.
;;;
;;;   HOW STRICT THE CLOCK IS.  The latency on a criterion is fluency,
;;;   and everybody needs some; an exam needs it at the exam's pace,
;;;   which is the figure the ladder declares.  Outside an exam the
;;;   limit is half as long again.  1.5 is a judgement, not a
;;;   measurement, and it is one number in one place so that it can be
;;;   argued with.
;;;
;;; Per language, as the level is: JLPT in the evening and English for
;;; a trip is one student.  Never asked reads as `exam`, which is what
;;; every profile written before this meant.
;;;
;;; FOUR, NOT THREE.  `everyday` was one goal for "fun, travel, talking
;;; to people", and a native speaker who was asked said those are two
;;; people.  TRAVEL is a low bar and a short road: the bathroom, the
;;; hotel desk, the platform -- signs read slowly and a short answer
;;; understood.  Both channels, twice the time, and a rung past which
;;; the trip needs nothing more.  CONVERSATION is the mirror of reading:
;;; the criteria by ear hold the rung and the written ones are set
;;; aside, and the words come by ear on every second question instead
;;; of every fourth.  A profile that says `everyday` reads as
;;; conversation, which is the word she chose.
;;;
;;; AND BUSINESS, the fifth: a trip's shape and a job's phrases.  Both
;;; channels, conversation's time, no end short of the ladder's.  In
;;; Japanese only, and offered only once there are phrases enough to ask
;;; about: one question needs four, and until a native speaker has
;;; passed them there are none.
lconstant GOALS = [exam travel conversation reading],
          BUSINESS_NEEDS = 4,
          GOAL_SLACK = 1.5,
          TRAVEL_SLACK = 2;

vars lp_goals = newproperty([], 4, false, "perm"),   ;;; lang -> goal
     lp_goal_log = [];                  ;;; [{lang goal when_ms} ...]

define lp_goal_names() -> l;
    lvars l = GOALS, i, n, ln;
    unless lp_goals_open then
        ;;; asked for every item of a plan, so counted once a load
        newproperty([], 4, 0, "perm") -> lp_goals_open;
        for i in lp_items do
            if lp_kind(i) == "phrase" and lp_phrase_goals(i) == "business" then
                lp_ilang(i) -> ln;
                lp_goals_open(ln) + 1 -> lp_goals_open(ln);
            endif
        endfor;
    endunless;
    if lp_goals_open(lp_lang) >= BUSINESS_NEEDS then l <> [business] -> l endif;
enddefine;

;;; The one on file for this language, or false: never asked.
define lp_goal_set_for() -> g; lvars g = lp_goals(lp_lang); enddefine;

define lp_goal() -> g;
    lvars g = lp_goals(lp_lang) or "exam";
    ;;; on file from when it was offered, and no longer
    if g == "business" and not(member(g, lp_goal_names())) then "exam" -> g endif;
enddefine;

define lp_goal_channels(g) -> chs;
    lvars g, chs;
    if     g == "reading"      then [read]
    elseif g == "conversation" then [hear]
    else false endif -> chs;                                 ;;; false: all
enddefine;

define lp_goal_outside_hear() -> yes;
    lvars chs = lp_goal_channels(lp_goal()),
          yes = chs and not(member("hear", chs));
enddefine;

define lp_goal_slack(g) -> f;
    lvars g, f = if     g == "exam"   then 1
                 elseif g == "travel" then TRAVEL_SLACK
                 else GOAL_SLACK endif;
enddefine;

;;; The rung past which a trip needs nothing more, or false: the goal
;;; has no end short of the ladder's.  Said, not enforced -- nobody is
;;; stopped from going on.
define lp_goal_far(g) -> lev;
    lvars g, lev = false;
    returnunless(g == "travel");
    if lp_lang == "ja" then "n5" elseif lp_lang == "en" then "a2"
    else false endif -> lev;
enddefine;

;;; The old name, in a profile or from a client that still sends it.
define lp_goal_named(w) -> g;
    lvars w, g = if w == "everyday" then "conversation" else w endif;
enddefine;

;;; A criterion's limit as this student is held to it.
define lp_goal_ms(ms) -> out;
    lvars ms, out = ms;
    if ms then round(ms * lp_goal_slack(lp_goal())) -> out endif;
enddefine;

define lp_goal_why(g) -> s;
    lvars g, s;
    if     g == "exam" then
        if lp_lang == "ja" then 'a test (JLPT)' else 'a test (TOEIC)' endif
    elseif g == "travel"       then 'a trip: signs, tickets, simple questions'
    elseif g == "conversation" then 'talking with people'
    elseif g == "business"     then 'work: customers, business cards, introductions'
    else                            'reading: books, mail, the web'
    endif -> s;
enddefine;

;;; What the choice does, in a sentence a student can act on.
define lp_goal_means(g) -> s;
    lvars g, s;
    if     g == "exam" then
        'To finish a level you need every skill, reading and listening, '
        <> 'at the speed the test expects.'
    elseif g == "travel" then
        'To finish a level you need every skill, reading and listening, '
        <> 'but you get twice as long to answer.'
        <> if lp_goal_far(g) then
               '  A trip needs nothing past ' <> lowertoupper(lp_goal_far(g) sys_>< '')
               <> '.'
           else '' endif
    elseif g == "conversation" then
        'To finish a level you need the listening skills only, and words '
        <> 'come by ear twice as often.  Reading is still asked and still '
        <> 'shown, and you get half as long again to answer.'
    elseif g == "business" then
        'To finish a level you need every skill, reading and listening, '
        <> 'and you get half as long again to answer.  The phrases of work '
        <> 'come first.'
    else
        'To finish a level you need the reading skills only.  Listening is '
        <> 'still asked and still shown, and you get half as long again to answer.'
    endif -> s;
enddefine;

;;; What a person types, which is not the name on file.
define lp_goal_parse(s) -> g;
    lvars s, g = false;
    returnunless(isstring(s) and s /= '');
    ;;; Strings, compared with =.  A list of words would hold the
    ;;; INTEGER 1 where consword('1') is a word, and never match it.
    uppertolower(s) -> s;
    ;;; `work` meant the TOEIC while there was no goal for work, and still
    ;;; does wherever this one is not offered.
    if member(s, ['business' 'work' 'job' 'office' '5' 'e'])
    and member("business", lp_goal_names()) then "business"
    elseif member(s, ['exam' 'test' 'toeic' 'jlpt' 'eiken' 'work' 'job'
                      'score' '1' 'a']) then "exam"
    elseif member(s, ['travel' 'trip' 'holiday' 'vacation' 'tourist'
                      '2' 'b']) then "travel"
    elseif member(s, ['conversation' 'talk' 'talking' 'speak' 'speaking'
                      'chat' 'friends' 'fun' 'hobby' 'everyday' '3' 'c'])
    then "conversation"
    elseif member(s, ['reading' 'read' 'write' 'writing' 'books' '4' 'd'])
    then "reading"
    else false endif -> g;
enddefine;

define lp_goal_set(g) -> ok;
    lvars g, ok = false;
    returnunless(member(g, lp_goal_names()));
    true -> ok;
    returnif(lp_goals(lp_lang) == g);
    g -> lp_goals(lp_lang);
    lp_goal_log <> [{% lp_lang, g, lp_now_ms() %}] -> lp_goal_log;
enddefine;

define lp_goals_reset();
    clearproperty(lp_goals); [] -> lp_goal_log;
enddefine;

;;; Wrapped at a word, so the sentence is one string for a client and
;;; two lines on a terminal.
define lp_goal_say_means(g);
    lvars g, s = lp_goal_means(g), i, cut;
    while length(s) > 70 do
        false -> cut;
        for i from 70 by -1 to 1 do
            if s(i) == ` ` then i -> cut; quitloop endif;
        endfor;
        quitunless(cut);
        printf('  %p\n', [% substring(1, cut - 1, s) %]);
        allbutfirst(cut, s) -> s;
        while s /= '' and s(1) == ` ` do allbutfirst(1, s) -> s endwhile;
    endwhile;
    printf('  %p\n', [^s]);
enddefine;

define lp_goal_show();
    lvars g, nm;
    printf('\n  You are learning for: %p -- %p%p\n',
           [% lp_goal(), lp_goal_why(lp_goal()),
              if lp_goal_set_for() then ''
              else '\n  (my assumption: you have not told me)' endif %]);
    lp_goal_say_means(lp_goal());
    printf('\n  The choices:\n');
    for g in lp_goal_names() do
        g sys_>< '' -> nm;
        until length(nm) >= 12 do nm <> ' ' -> nm enduntil;
        printf('    :goal %p %p\n', [% nm, lp_goal_why(g) %]);
    endfor;
enddefine;

;;; After a change: what it was, what it is, and what that does.  The
;;; list on its own did not say whether anything had happened.
define lp_goal_changed(was);
    lvars was;
    printf('\n  Now learning for: %p -- %p (it was %p).\n',
           [% lp_goal(), lp_goal_why(lp_goal()), was %]);
    lp_goal_say_means(lp_goal());
enddefine;

;;; Asked once, of a new student, after the name.  Enter is an answer:
;;; it leaves the question open, and :goal is there for later.
vars procedure (lp_readline, lp_trim);
define lp_goal_ask();
    lvars line, g;
    printf('\nWhat are you learning %p for?\n',
           [% if lp_lang == "ja" then 'Japanese' elseif lp_lang == "en" then 'English'
              else lp_lang endif %]);
    printf('  1  a test%p\n', [% if lp_lang == "ja" then ' (JLPT)'
                                  elseif lp_lang == "en" then ' (TOEIC)' else '' endif %]);
    printf('  2  a trip: signs, tickets, simple questions\n');
    printf('  3  talking with people\n');
    printf('  4  to read: books, mail, the web\n');
    printf('(1, 2, 3 or 4 -- or enter to decide later)  ');
    sysflush(popdevout);
    lp_readline() -> line;
    returnif(line == termin);
    lp_goal_parse(lp_trim(line)) -> g;
    if g then
        lp_goal_set(g).erase;
        printf('  %p, then.  :goal changes it whenever you like.\n', [^g]);
        lp_goal_say_means(g);
    else
        printf('  Later, then -- :goal when you know.\n');
    endif;
enddefine;

;;; HAVE YOU DONE THIS BEFORE.  :place existed and nobody was told: a
;;; new student was asked their goal and started at the first kana, and
;;; one who was not a beginner had to know a command to say so.  Asked
;;; once, of a new student; the interview itself runs when the session
;;; opens, because it asks questions and those belong to a sitting.
vars lp_place_wanted = false;

define lp_before_ask();
    lvars line;
    printf('\nHave you studied %p before?\n',
           [% if lp_lang == "ja" then 'Japanese' elseif lp_lang == "en" then 'English'
              else lp_lang endif %]);
    printf('  1  no -- start at the beginning\n');
    printf('  2  yes -- ask me a few questions and find where I am\n');
    printf('(1 or 2 -- enter for 1; :place does this any time)  ');
    sysflush(popdevout);
    lp_readline() -> line;
    returnif(line == termin);
    lp_trim(line) -> line;
    if line = '2' or (line /= '' and (line(1) == `y` or line(1) == `Y`)) then
        true -> lp_place_wanted;
        printf('  Good.  A few questions first, then.\n');
    else
        printf('  From the beginning, then.  :place if that turns out too easy.\n');
    endif;
enddefine;

;;; ------------------------------------------------------ typing slips
;;; A Japanese learner is typing romaji, or fighting an input method they
;;; do not know well, and a slip of the fingers is not a gap in their
;;; knowledge.  Recorded as "wrong" it costs them 0.70 of a belief and
;;; teaches the tutor something false -- the probe ends up measuring
;;; typing rather than reading, which is the same validity problem as
;;; asking about grammar in vocabulary the student does not have.

;;; How far off a typed answer may be and still be a slip.
;;;
;;; PROPORTIONAL, and with no floor, which is the opposite of
;;; lp_edit_tol: a name may always be one letter out, an answer may not.
;;; For a two-character answer any edit is a DIFFERENT answer -- ke is
;;; not a slip for ka, it is the wrong kana -- so short answers get no
;;; tolerance at all, and with it no hint that they were close.
define lp_typo_tol(n) -> t;
    lvars n, t = n div 4;
enddefine;

;;; Does this look like a slip rather than a mistake?
define lp_slip(typed, answers) -> yes;
    lvars typed, answers, a, t, yes = false;
    returnif(typed = '' or not(typed)) (false -> yes);
    ;;; A NUMBER IS NOT A TYPO.  9:31 for 9:30 and 14 for 15 are one key
    ;;; away and are the mistake the question is there to find.
    for a in answers do
        a sys_>< '' -> a;
        returnif(datalength(a) > 0 and a(1) >= `0` and a(1) <= `9`);
    endfor;
    for a in answers do
        a sys_>< '' -> a;
        lp_typo_tol(max(length(typed), length(a))) -> t;
        nextif(t == 0);
        if lp_edit(typed, lp_lower(a)) <= t then true -> yes; return endif;
    endfor;
enddefine;

;;; ------------------------------------------------------------- undo
;;; One answer deep, and only within the session.  ":oops" is for what
;;; the slip detector cannot catch -- an input method that ate the line,
;;; or enter hit a word early -- and it restores every belief the answer
;;; moved, which is more than one: a correct check also credits whatever
;;; it contained, so undoing it has to undo those too.
vars lp_undo = false,                   ;;; [[key before] ...] or false
    lp_undo_item = false,
    lp_undo_journal = false,
    ;;; The ladder moves on a recorded answer too, so an undone answer
    ;;; that burned an item has to put the rung back -- otherwise :oops
    ;;; is a way to retire an item by mistyping.
    lp_undo_rev = [],
    lp_undo_watch = false;

define lp_undo_start(item);
    lvars item;
    [] -> lp_undo;
    [] -> lp_undo_rev;
    item -> lp_undo_item;
    lp_journal -> lp_undo_journal;
    true -> lp_undo_watch;
enddefine;

define lp_undo_stop();
    false -> lp_undo_watch;
enddefine;

define lp_undo_last() -> ok;
    lvars ok = false, p;
    returnunless(lp_undo and lp_undo_item);
    for p in lp_undo do hd(tl(p)) -> lp_beliefs(hd(p)) endfor;
    for p in lp_undo_rev do hd(tl(p)) -> lp_reviews(hd(p)) endfor;
    [] -> lp_undo_rev;
    lp_undo_journal -> lp_journal;
    lp_undo_item -> ok;
    false -> lp_undo; false -> lp_undo_item;
enddefine;

;;; ----------------------------------------------- periods and reviews
;;; WHY MASTERY IS NOT THE END OF AN ITEM.
;;;
;;; Mastery used to retire an item for good: ready/4 excludes what is
;;; known, so a kana answered right three times was never asked again.
;;; That is wrong twice over.  It is wrong about people, who forget --
;;; and it is wrong about the measurement, because it guarantees the
;;; journal holds nothing but the record of not yet knowing (see
;;; lp_measure_in).  A mastered item is therefore scheduled, not shelved.
;;;
;;; The ladder is the obvious one and the gaps are days, widening, with
;;; a last rung that ends it: an item that has come back right after
;;; four weeks is BURNED and stops being scheduled.  Burning is not a
;;; claim that it can never be forgotten.  It is a claim that individual
;;; drill has stopped earning its place in the hour -- and in Japanese
;;; it keeps being tested anyway, because a burned kanji is a building
;;; block of every later word that contains it.
;;;
;;; A review that goes wrong needs no special arithmetic.  The ordinary
;;; update already multiplies the belief by 0.30, which takes 0.83 to
;;; 0.25 -- under MASTERY, so the item walks back into the plan by
;;; itself and the ladder simply forgets where it had got to.
lconstant REVIEW_GAPS = [1 3 7 28];     ;;; days between reviews

;;; Declared forward: the ladder lives next to the evidence it is made
;;; of, and the drillability test lives next to the drill loop.
vars procedure lp_drillable_on;

;;; A day, so that a test can have a short one.  Reviews and periods are
;;; the first thing here measured in wall-clock time rather than in
;;; questions, and an oracle run lasts two seconds: without this knob
;;; nothing that waits a day could ever be exercised.  It scales time
;;; and nothing else -- no outcome, no threshold, no interval ORDER.
vars lp_day_ms = 86400000;

;;; THE PERIOD, and why it is not a calendar month.
;;;
;;; Scoring that counts forever cannot be recovered from: a month of
;;; ordinary beginner mistakes sits in the denominator of a 0.90 criterion
;;; for the rest of the student's life, and the only cure is grinding
;;; thousands of answers on material they already know.  So the reading
;;; resets -- the READING, not the record.  The journal stays exactly as
;;; it was, append-only and complete, and the period is a lower bound on
;;; what the criteria read from it.  Nothing is ever deleted to make a
;;; student look better.
;;;
;;; It runs on the student's own clock, from their first answer, in
;;; whole weeks.  A calendar month would put the boundary on the 1st for
;;; everybody, which both truncates whoever started on the 28th and
;;; makes a weekly rhythm land on a different weekday every period.
lconstant PERIOD_DAYS = 28;

vars lp_period_start = false,           ;;; ms, or false before the first answer
    lp_period_n = 1;

define lp_period_span() -> ms;
    lvars ms = PERIOD_DAYS * lp_day_ms;
enddefine;

;;; Rolled forward lazily, from whenever it last started.  WHILE, not
;;; IF: a student who comes back after three months has crossed three
;;; boundaries and is in period four, not period two.
define lp_period_roll();
    lvars now = lp_now_ms();
    unless lp_period_start then now -> lp_period_start; return endunless;
    while now >= lp_period_start + lp_period_span() do
        lp_period_start + lp_period_span() -> lp_period_start;
        lp_period_n + 1 -> lp_period_n;
    endwhile;
enddefine;

;;; The phase a journal entry was answered in.  Entries written before
;;; there were phases are learning, which is what they were.
define lp_jphase(e) -> ph;
    lvars e, ph = if length(e) >= 7 then e(7) else "learn" endif;
enddefine;

;;; What the question being answered right now is for.  A dlocal in the
;;; one place that asks a review, rather than an argument threaded
;;; through every caller of lp_record -- there are eleven of them and
;;; ten would pass "learn".
vars lp_phase = "learn";

define lp_review_of(item, ch) -> r;
    lvars item, ch, r = lp_reviews(lp_bkey(lp_user, item, ch));
enddefine;

define lp_burned(item, ch) -> yes;
    lvars item, ch, r = lp_review_of(item, ch),
          yes = r and r(1) > length(REVIEW_GAPS);
enddefine;

define lp_review_gap(stage) -> ms;
    lvars stage, ms;
    if stage > length(REVIEW_GAPS) then false
    else REVIEW_GAPS(stage) * lp_day_ms
    endif -> ms;
enddefine;

;;; Where an answer leaves the ladder.  Called for every recorded answer,
;;; so the three cases have to be exhaustive:
;;;
;;;   not mastered   off the ladder entirely, whether it just fell off
;;;                  or was never on
;;;   newly mastered on at the first rung
;;;   a review       one rung up if it went well, and burned past the top
;;;
;;; A review that did NOT go well is covered by the first case, because
;;; the belief update has already taken the item under MASTERY.
define lp_review_note(item, ch, tier, outcome);
    lvars item, ch, tier, outcome, k = lp_bkey(lp_user, item, ch), r, stage;
    if lp_undo_watch then
        lp_undo_rev <> [[% k, lp_reviews(k) %]] -> lp_undo_rev;
    endif;
    ;;; Falling off the ladder is checked for EVERY tier and not just
    ;;; for a check, because any record can in principle leave an item
    ;;; under mastery -- see lp_cap for the one that used to.
    unless lp_mastered_on(item, ch) then
        false -> lp_reviews(k);
        return;
    endunless;
    ;;; Only a check moves an item ALONG the ladder, though.  A
    ;;; self-report cannot advance a rung, for the same reason it cannot
    ;;; reach mastery.
    returnunless(tier == 1);
    lp_reviews(k) -> r;
    if not(r) then
        {% 1, lp_now_ms() + lp_review_gap(1) %} -> lp_reviews(k);
    elseif lp_phase == "review" and lp_outcome_ok(outcome) then
        r(1) + 1 -> stage;
        if lp_review_gap(stage) then
            {% stage, lp_now_ms() + lp_review_gap(stage) %}
        else
            {% stage, false %}                  ;;; burned
        endif -> lp_reviews(k);
    endif;
enddefine;

;;; Everything whose gap has elapsed, soonest first, so that a session
;;; clears the oldest debt before the freshest.
define lp_review_due() -> due;
    lvars due = [], item, ch, r;
    for item in lp_items do
        ;;; ONLY THE LANGUAGE BEING STUDIED.  The schedule is per student,
        ;;; not per ladder, so a Japanese learner who asked for --lang en
        ;;; was greeted by Mr Hill and then asked す, つ and ツ as "a
        ;;; review" -- the debt of the other language served first,
        ;;; ahead of anything English.  It is still owed, and is still
        ;;; there the next time they sit down in Japanese.
        nextunless(lp_ilang(item) == lp_lang);
        for ch in [% lp_primary(item), "hear" %] do
            lp_review_of(item, ch) -> r;
            nextunless(r and r(2) and r(2) <= lp_now_ms());
            ;;; A belt: only something still known is reviewed.  Anything
            ;;; that has fallen under mastery belongs in the plan, being
            ;;; taught, not in the review queue being tested.
            nextunless(lp_mastered_on(item, ch));
            nextunless(lp_drillable_on(item, ch));
            conspair({% item, ch, r(2) %}, due) -> due;
        endfor;
    endfor;
    ;;; syssort, and not the insertion sort this was while the list held
    ;;; "a day's reviews, not a lifetime's".  A placement puts a thousand
    ;;; items on the ladder at once, and a student back from a month away
    ;;; owes most of them: measured at 1.16s for 1,088 owed, on every
    ;;; question, and twice on the server.  Stable, so equal dates keep
    ;;; the graph's order as they always did.
    ncrev(due) -> due;
    syssort(due, false, procedure(p, q); lvars p, q; p(3) <= q(3) endprocedure)
        -> due;
enddefine;

;;; How many of a set are waiting, which is the number a student needs
;;; to see at the top of a session.
define lp_review_count() -> n;
    lvars n = length(lp_review_due());
enddefine;

;;; HOW LONG UNTIL THE NEXT ONE IS OWED, in milliseconds, or false when
;;; nothing is on the ladder at all.  Zero when something is owed now.
;;;
;;; A tutor with nothing left to ask today should say when to come back
;;; rather than "nothing here can be checked by typing", which reads as
;;; a tool that has run out rather than a student who is up to date.
define lp_review_soonest() -> ms;
    lvars ms = false, item, ch, r, now = lp_now_ms();
    for item in lp_items do
        nextunless(lp_ilang(item) == lp_lang);   ;;; as lp_review_due
        for ch in [% lp_primary(item), "hear" %] do
            lp_review_of(item, ch) -> r;
            nextunless(r and r(2));
            nextunless(lp_mastered_on(item, ch));
            nextunless(lp_drillable_on(item, ch));
            if r(2) <= now then 0 -> ms; return;
            elseif not(ms) or r(2) - now < ms then r(2) - now -> ms;
            endif;
        endfor;
    endfor;
enddefine;

;;; How many of a set are SETTLED: burned on their gate channel, which
;;; takes four successful reviews spread over four weeks.
;;;
;;; THE FLOOR AND THE BURN WOULD OTHERWISE FIGHT.  A criterion measured
;;; over this period's reviews needs enough of them to mean anything --
;;; but a burned item produces no more reviews, so a student who had
;;; settled the whole set would generate nothing to count and could
;;; never satisfy the floor again.  Burning is the stronger evidence of
;;; the two, so it counts towards the floor and not towards accuracy:
;;; four consecutive rights over four weeks is how an item gets burned
;;; in the first place.
;;; Accuracy over the reviews this period AND the items already settled.
;;;
;;; WHY THEY BLEND RATHER THAN BEING KEPT APART.  An item is burned by
;;; answering it right four times running over four weeks, so a settled
;;; item is stronger evidence than any single review -- counting it once
;;; as `right` understates it, and not counting it at all reads 0% for a
;;; student who has settled the entire set and so has nothing left to be
;;; asked.  That was the state the oracle reached on skill(mora_count),
;;; which has one item: settled, perfect, and scoring nought.
;;;
;;; It is also what makes the measurement survive one bad day.  A set of
;;; sixty-nine with sixty-eight settled and a single fluffed review
;;; reads 98.5% rather than 0%, which is the truth about the student.
;;; Both numbers stay visible in the row, so nothing is hidden in the
;;; average: `over N reviews and M settled of K`.
define lp_blend(acc, fast, n, settled) -> (acc2, fast2);
    lvars acc, fast, n, settled, acc2, fast2, tot = n + settled;
    if tot == 0 then (0.0, 0.0) -> (acc2, fast2); return endif;
    ((acc * n) + settled) / tot -> acc2;
    ;;; The speed half the same way: an item does not get burned by
    ;;; being right slowly four times, because a slow right never
    ;;; reached mastery to be scheduled from.
    ((fast * n) + settled) / tot -> fast2;
enddefine;

define lp_settled_count(items) -> n;
    lvars items, i, n = 0;
    for i in items do
        if lp_burned(i, lp_primary(i)) then n + 1 -> n endif;
    endfor;
enddefine;

;;; lp_record, in a named phase.  The server chooses the question in one
;;; method and records the answer in another, so it cannot hold the
;;; phase in a dlocal across the two the way the TUI does.
define lp_record_phase(phase, item, ch, tier, outcome, latency_ms);
    lvars phase, item, ch, tier, outcome, latency_ms;
    dlocal lp_phase = phase or "learn";
    lp_record(item, ch, tier, outcome, latency_ms);
enddefine;

;;; The review owed longest, as (item, channel).
;;;
;;; NOT ONE THAT IS WAITING OUT ITS GAP.  :oops on a review undoes it, so
;;; the review is owed again and is the oldest there is -- and it came
;;; back as the very next question, straight after "I will ask it again
;;; shortly -- not now, because you have just seen the answer".  A
;;; student whose sittings are all reviews saw that nearly every time.
;;; lp_choose has stepped round a deferred item since the gap was
;;; written; this did not.
vars procedure lp_deferred;
define lp_review_next() -> (item, ch);
    lvars d, item = false, ch = false;
    for d in lp_review_due() do
        nextif(lp_deferred(d(1)));
        d(1) -> item; d(2) -> ch; return;
    endfor;
enddefine;

;;; Is a review of this one owed now?
define lp_review_owed(item) -> yes;
    lvars item, d, yes = false;
    for d in lp_review_due() do
        if d(1) == item then true -> yes; return endif;
    endfor;
enddefine;

;;; A CAP IS A CEILING ON WHAT EVIDENCE CAN REACH, NOT A LEVEL IT DRAGS
;;; A BELIEF TO.  Written as a plain min(), every capped tier demoted an
;;; item that was already better known than the cap: a student with
;;; 誕生日 at 0.99 who then read it again had 日 inferred, and
;;; min(0.99 + ..., INFERRED_CAP) handed back 0.75 -- an item fell out
;;; of mastery because something POSITIVE was observed about it.  The
;;; self-report was worse: min(b + 0.05, TIER3_CAP) took a mastered item
;;; to 0.50 for saying "I did the homework".
;;;
;;; The oracle found this by way of the review ladder, which schedules
;;; on mastery and so noticed items being reviewed at exactly 0.75 and
;;; exactly 0.50 -- the two caps, named in the violation.
;;;
;;; The caps still do their job: an item BELOW the cap cannot be carried
;;; past it by inference, a machine or a self-report, so one verified
;;; check is always what tips it over.  Nothing above the cap moves.
define lp_cap(b, raised, cap) -> nb;
    lvars b, raised, cap, nb = max(b, min(raised, cap));
enddefine;

define lp_record(item, ch, tier, outcome, latency_ms);
    lvars item, ch, tier, outcome, latency_ms, b = lp_bel(item, ch), nb;
    ;;; A caller still passing a boolean is reading an older profile or an
    ;;; older call site; map it rather than storing something nothing
    ;;; downstream can interpret.
    if outcome == true then "right" -> outcome
    elseif outcome == false then "wrong" -> outcome
    endif;
    unless member(outcome, OUTCOMES) then
        mishap(outcome, 1, 'lp_record: outcome must be right, near, wrong or skip')
    endunless;
    if tier == 1 then
        if     outcome == "right" then b + (1.0 - b) * 0.45
        elseif outcome == "near"  then b * 0.45
        elseif outcome == "wrong" then b * 0.30
        else                           b * 0.20      ;;; skip
        endif
    elseif tier == 5 then
        ;;; A machine verdict.  Moves like a check, because what was
        ;;; observed is the item itself -- and stops short of mastery
        ;;; because the observer was a model.  `near` is a real outcome
        ;;; here and not a near-miss on spelling: it is the confidence
        ;;; floor, the verdict that says `I could not tell`, and it must
        ;;; move the belief in neither direction.
        if     outcome == "near"  then b
        elseif outcome == "right" then lp_cap(b, b + (1.0 - b) * 0.45, MACHINE_CAP)
        elseif outcome == "wrong" then b * 0.30
        else                           b * 0.20      ;;; skip
        endif
    elseif tier == 4 then
        ;;; moves like a check, because something was observed -- and
        ;;; stops short of mastery, because what was observed was a
        ;;; different item
        lp_cap(b, b + (1.0 - b) * 0.45, INFERRED_CAP)
    elseif tier == 2 then
        lp_cap(b, b + (1.0 - b) * 0.20
                    * (if outcome == "right" then 1.0 else 0.3 endif), TIER2_CAP)
    else
        lp_cap(b, b + 0.05, TIER3_CAP)
    endif -> nb;
    ;;; PRACTICE MOVES NOTHING -- see lp_practice.  The answer is written
    ;;; down, because the minutes were studied and :progress should say
    ;;; so, but the belief stays where the spaced evidence put it.
    if lp_phase == "practice" then b -> nb endif;
    if lp_undo_watch then
        ;;; every belief this answer moves, so the undo is complete
        lp_undo <> [[% lp_bkey(lp_user, item, ch), b %]] -> lp_undo;
    endif;
    nb -> lp_beliefs(lp_bkey(lp_user, item, ch));
    ;;; A WORD in memory and a string on disk, converted in lp_save and
    ;;; back in lp_load_profile.  Converting at one end only is how the
    ;;; first version of this both failed to measure anything (a string
    ;;; is never == to the word "right") and crashed json_generate on the
    ;;; next save, which has no idea what a Pop-11 word is.
    ;;; The seventh field is the PHASE.  An entry written before there
    ;;; were phases has six fields and reads back as learning, which is
    ;;; what every answer before the ladder existed was.
    lp_period_roll();
    conspair({% item, ch, tier, outcome, latency_ms, lp_now_ms(), lp_phase %},
             lp_journal) -> lp_journal;
    returnif(lp_phase == "practice");
    lp_review_note(item, ch, tier, outcome);
    ;;; Only a CHECK infers, and an inference records at tier 4, so this
    ;;; cannot run away: one level, once.
    if tier == 1 and outcome == "right" then lp_infer(item) endif;
enddefine;

;;; ------------------------------------------------------ keeping it up
;;; WHAT A PERIOD IS FOR, besides resetting the score.  A month with a
;;; boundary is a month a student can be behind in, and being behind is
;;; the one thing a tutor can actually help with: the reviews pile up
;;; whether or not anybody turns up for them.
;;;
;;; So the facts are counted here and the SUGGESTION is drawn from the
;;; student's own history rather than from an ideal.  A learner who has
;;; managed three sessions in three weeks will not start studying daily
;;; because a program told them to; they might well agree to three
;;; sessions a week, because they have already proved they can.  Telling
;;; somebody to do what they have just failed to do is not advice.
;;;
;;; Nothing here scolds, and nothing here is worded here either -- the
;;; numbers go out and the persona says it, for the reason lp_line
;;; gives.

;;; A session ends after half a day's forty-eighth of idleness -- half an
;;; hour of a real day, and it scales with lp_day_ms so that a test with
;;; a short day still has sessions in it.
lconstant SESSION_SLICE = 48;

;;; AND NO SINGLE GAP INSIDE A SITTING IS WORTH MORE THAN A DAY'S
;;; 288TH -- five minutes of a real day.  Without this, a sitting's
;;; length was the clock time from its first answer to its last, and
;;; "start, go and watch television, come back before the half hour is
;;; up, answer one more" bought the student twenty-nine free minutes of
;;; study, as often as they cared to repeat it.  This is the record that
;;; `:status` and the consistency method read, so that is not a cosmetic
;;; lie: an inflated history makes lp_schedule_advice ask for sittings
;;; the student has never actually done.
;;;
;;; Looser than the keyboard's one-minute grace on purpose, and the
;;; difference is what each one can see.  lp_readline watches every
;;; keystroke, so a silent minute there is evidence of an empty chair.
;;; Here there is nothing but the answer timestamps, and the minutes
;;; between two answers are often real work -- reading why the last one
;;; was wrong, a card, a sheet, a glyph looked up.  Five minutes pays
;;; for all of that and still charges an evening of television at five
;;; minutes an answer instead of thirty.
lconstant SESSION_CAP = 288;

;;; Tier-1 answers this period, oldest first.
define lp_period_answers() -> es;
    lvars e, es = [];
    ;;; NOT returnif(...)([]): `es` is the result, so a value pushed
    ;;; here as well is a second result, and it sat on the stack until
    ;;; lp_m_status built an object round it -- a student who had never
    ;;; answered anything could not ask the server for :status.
    returnunless(lp_period_start);
    for e in lp_journal do
        nextunless(e(3) == 1 and e(6) >= lp_period_start);
        conspair(e, es) -> es;              ;;; lp_journal is newest first
    endfor;
enddefine;

;;; How many distinct days of this period have any work in them, and how
;;; many days of it have gone by.  Days are counted from the period's
;;; own start, not from midnight: a student who studies at one in the
;;; morning has not studied twice.
define lp_period_worked() -> (worked, elapsed);
    lvars e, es = lp_period_answers(), seen = newproperty([], 32, false, "perm"),
          worked = 0, elapsed;
    for e in es do
        lvars d = (e(6) - lp_period_start) div lp_day_ms;
        unless seen(d) then true -> seen(d); worked + 1 -> worked endunless;
    endfor;
    ((lp_now_ms() - (lp_period_start or lp_now_ms())) div lp_day_ms) + 1
        -> elapsed;
enddefine;

;;; Sittings, and how long they lasted.  A session of one answer lasts no
;;; time at all, which is correct: the point of the number is how long
;;; this student can sit with it, and somebody who answered once and
;;; left could not sit with it.
;;;
;;; Summed gap by gap rather than first-answer-to-last, so SESSION_CAP
;;; can bound each one.  Time is bought by answering a question: a gap
;;; is credited because there is an answer at the end of it, and the
;;; most any single gap is worth is five minutes.
define lp_period_sessions() -> (n, minutes);
    lvars e, es = lp_period_answers(), n = 0, last = false,
          total = 0, minutes, cap = lp_day_ms div SESSION_CAP;
    for e in es do
        if not(last) or e(6) - last > lp_day_ms div SESSION_SLICE then
            n + 1 -> n;                     ;;; a new sitting, worth nothing yet
        else
            total + min(e(6) - last, cap) -> total;
        endif;
        e(6) -> last;
    endfor;
    total div 60000 -> minutes;
enddefine;

;;; The schedule to offer, or false when they are keeping it up.
;;;
;;;   {"daily" n minutes}    n days a week, that long
;;;   {"weekly" n minutes}   n sittings a week
;;;   {"monthly" n minutes}  n sittings a period
;;;
;;; Chosen by what their own record shows they sustain, and rounded to
;;; something sayable: "about twenty minutes" is advice, "19.4 minutes"
;;; is a measurement read out loud.
define lp_schedule_advice() -> advice;
    lvars worked, elapsed, n, minutes, perweek, each;
    false -> advice;
    returnunless(lp_period_start);
    lp_period_worked() -> (worked, elapsed);
    ;;; Too early to have an opinion.  Three days of a four-week period
    ;;; is not evidence of anything, and a tutor that offers a schedule
    ;;; on day one is a tutor nobody listens to on day ten.
    returnif(elapsed < 4);
    ;;; Half the days, or better, is keeping it up.  No advice is needed
    ;;; and offering it anyway would be the program talking for the sake
    ;;; of talking.
    returnif(worked * 2 >= elapsed);
    lp_period_sessions() -> (n, minutes);
    if n == 0 then
        ;;; Nothing at all this period: the smallest thing to ask
        ;;; for, rather than a schedule built out of no evidence.
        {% "daily", 1, 10 %} -> advice;
        return;
    endif;
    max(5, 5 * round((minutes / n) / 5)) -> each;
    ;;; Weeks, rounded up, so a period that is four days old asks about
    ;;; one week and not nought.
    max(1, (elapsed + 6) div 7) -> perweek;
    if n >= perweek and n >= 2 then
        ;;; They turn up about weekly.  Make that the plan rather than
        ;;; arguing with it.
        {% "weekly", max(1, round(n / perweek)), each %} -> advice;
    elseif worked >= 1 then
        ;;; Fewer sittings than weeks: a shorter, likelier habit.
        {% "daily", 1, min(each, 15) %} -> advice;
    else
        {% "monthly", max(1, n), each %} -> advice;
    endif;
enddefine;

;;; Accuracy and speed over the tier-1 evidence for one item set.  Speed
;;; is reported separately and never averaged into accuracy: a student
;;; who is right slowly has not learned to read, and one number would
;;; hide that.
;;;
;;; SINCE and PHASE are what make an exit criterion answerable at all.
;;; Measured over everything, forever, the number is not a reading of
;;; what the student can do -- it is a reading of what it cost them to
;;; learn.  Every item is asked only while it is unknown and leaves the
;;; plan the moment it is mastered, so the journal contains the mistakes
;;; of learning and no evidence whatsoever of settled knowledge.  A
;;; student with all 69 kana at mastery measured 0.569 over their
;;; lifetime and 0.645 over their last 200 answers, which is the same
;;; bias in a shorter window: the recent answers are the hard remainder.
;;;
;;; So the criteria read REVIEW evidence from the CURRENT PERIOD, and
;;; the reviews exist to produce it.  Placement still reads everything,
;;; because the answers it is weighing are the ones it just collected.
define lp_measure_in(items, latency_ms, since, phase) -> (acc, fast, n);
    lvars items, latency_ms, since, phase, e, right = 0, quick = 0, n = 0;
    for e in lp_journal do
        nextunless(e(3) == 1 and member(e(1), items));
        nextif(since and e(6) < since);
        nextif(phase and lp_jphase(e) /== phase);
        ;;; Practice is repetition on request, not evidence: it is in no
        ;;; measurement unless practice is what was asked about.
        nextif(lp_jphase(e) == "practice" and phase /== "practice");
        ;;; A skipped question counts in the denominator.  Declining to
        ;;; answer is evidence, and dropping it would let a student raise
        ;;; their accuracy by answering only what they knew.
        n + 1 -> n;
        if lp_outcome_ok(e(4)) then right + 1 -> right;
            if e(5) <= latency_ms then quick + 1 -> quick endif;
        endif;
    endfor;
    ;;; Floats, not Pop-11 ratios.  right / n on two integers is an exact
    ;;; rational here, which prints oddly, compares equal to the float it
    ;;; denotes (so a test does not notice), and cannot be serialised at
    ;;; all -- json_generate refuses it as an "unsupported item", which is
    ;;; how the server found this.
    if n == 0 then (0.0, 0.0, 0) -> (acc, fast, n)
    else ((right * 1.0) / n, (quick * 1.0) / n, n) -> (acc, fast, n)
    endif;
enddefine;

define lp_measure(items, latency_ms) -> (acc, fast, n);
    lvars items, latency_ms;
    lp_measure_in(items, latency_ms, false, false) -> (acc, fast, n);
enddefine;

;;; WHAT AN EXIT CRITERION READS: EACH ITEM ONCE, BY ITS LATEST REVIEW.
;;;
;;; lp_measure_in over this period's reviews was the first answer, and it
;;; was wrong twice over, both found on a real profile twelve days in.
;;;
;;; It counted REVIEWS against a floor of ITEMS.  83 hiragana reviews met
;;; the floor of 69 while nine of the 69 had not been reviewed at all --
;;; some kana are owed again inside a day and others not for a week, so
;;; the reviews pile onto the ones that come round fastest.  Dakuten
;;; "covered" its 46 with 46 reviews of 38 kana.
;;;
;;; And it averaged the period's whole history.  The same student stood
;;; at 64% within two seconds over those 83 and needed 95%: something
;;; over 500 fast reviews in a row to get there, from a set of 69 whose
;;; reviews are spaced over days, with sixteen days of the period left.
;;; The first, slow reviews of a fortnight ago were deciding a criterion
;;; that is meant to say whether the student can read NOW -- the same
;;; bias lp_measure_in's own comment finds in the lifetime number, in a
;;; window that was supposed to have fixed it.
;;;
;;; So each item in the set is read once: by its most recent review this
;;; period, or as settled if it is burned.  The floor is then a count of
;;; ITEMS, and every one of them has to have been shown, right and in
;;; time, at its latest asking.  Nothing is easier: a single slow or
;;; wrong latest review holds the item, and so the criterion, until the
;;; next one replaces it.  What goes is the arithmetic that made a slow
;;; start unforgivable for the rest of the month.  Reviews are only
;;; owed on items already at mastery and spaced a day and more apart, so
;;; a latest review is a retrieval after a gap, not a lucky repeat.
;;;
;;; n is the items READ THIS WAY, not counting settled ones, which
;;; lp_blend adds.  `misses` lists the items whose latest review was
;;; wrong or slow, newest first, as {item outcome latency}: what to work
;;; on, by name, which no percentage says.
define lp_measure_latest(items, latency_ms, since)
        -> (acc, fast, n, misses);
    lvars items, latency_ms, since, e, right = 0, quick = 0, n = 0,
          misses = [], i, left = 0,
          ;;; item -> "want" until it has been read, then true.  A table
          ;;; and not member(): this runs for every criterion after every
          ;;; answer, and a list search per journal entry made the check
          ;;; cost 112 ms at 1,500 answers and grow with the record.
          seen = newproperty([], 128, false, "perm");
    for i in items do
        if lp_burned(i, lp_primary(i)) then "settled" -> seen(i)
        else "want" -> seen(i); left + 1 -> left
        endif;
    endfor;
    ;;; lp_journal is newest first, so the first review met of an item is
    ;;; its latest -- and the walk can stop at the first entry older than
    ;;; the period, or once every item has been read.
    for e in lp_journal do
        quitif(left == 0);
        quitif(since and e(6) < since);
        nextunless(e(3) == 1 and lp_jphase(e) == "review");
        nextunless(seen(e(1)) == "want");
        true -> seen(e(1)); left - 1 -> left;
        n + 1 -> n;
        if lp_outcome_ok(e(4)) and e(5) <= latency_ms then
            right + 1 -> right; quick + 1 -> quick;
        else
            if lp_outcome_ok(e(4)) then right + 1 -> right endif;
            misses <> [% {% e(1), e(4), e(5) %} %] -> misses;
        endif;
    endfor;
    if n == 0 then (0.0, 0.0) -> (acc, fast)
    else ((right * 1.0) / n, (quick * 1.0) / n) -> (acc, fast)
    endif;
enddefine;

;;; --------------------------------------------------------- the persona
;;; A persona is a data file, not code.  What a teacher says is content,
;;; reviewed by a speaker of the language; the engine only cycles through
;;; the lines, which is Weizenbaum's reassembly rule and for once exactly
;;; the right mechanism.

vars lp_persona = false, lp_cycle = newproperty([], 32, 1, "perm");

define lp_load_persona(name);
    lvars name, s = lp_read_file(langpop_dir <> 'personas/' <> name <> '.json');
    if s then json_parse(s) -> lp_persona else false -> lp_persona endif;
enddefine;

;;; Round-robin, so the teacher does not say the same thing twice running.
define lp_line(key) -> s;
    lvars key, lines, i;
    '' -> s;
    returnunless(lp_persona);
    lp_persona(key) -> lines;
    returnunless(lines and isvector(lines) and length(lines) > 0);
    lp_cycle(key) -> i;
    if i > length(lines) then 1 -> i endif;
    lines(i) -> s;
    i + 1 -> lp_cycle(key);
enddefine;

define lp_teacher_name() -> n;
    lvars n = 'the teacher';
    if lp_persona and lp_persona('name') then lp_persona('name') -> n endif;
enddefine;

define lp_say(key);
    printf('%p\n', [% lp_line(key) %]);
enddefine;

;;; The introduction happens once, however the session was started.
vars lp_greeted = false;

define lp_greet();
    unless lp_greeted then true -> lp_greeted; lp_say('greeting') endunless;
enddefine;

;;; ----------------------------------------------------------- the profile
;;; Persistence is a file per student plus one roll, because the roll is
;;; what lets the teacher recognise somebody -- and misrecognise them.

;;; Where profiles live.  Overridable because two callers need it to be:
;;; the test suite, which must not write into a real person's home, and
;;; the server (server.p --data DIR), which may hold a different roll
;;; than the one the local TUI uses.
vars lp_home_dir = false;

define lp_home() -> d;
    lvars d;
    if lp_home_dir then
        lp_home_dir -> d;
        unless d /= '' and d(length(d)) == `/` then d <> '/' -> d endunless;
    else
        systranslate('HOME') -> d;
        unless d then '.' -> d endunless;
        d <> '/.langpop/' -> d;
    endif;
enddefine;

;;; Named here rather than in audio.p because lp_main has to ask whether
;;; a voice exists before it decides whether to load audio.p at all.
define lp_audio_conf_path() -> p;
    lvars p = lp_home() <> 'audio.conf';
enddefine;

;;; WHAT MAY BE A USERNAME.  The name a student types becomes a file
;;; name -- <home>/<user>.json and <user>.journal -- and nothing used to
;;; look at it first.  Enter at `Username?` made a profile called "",
;;; saved as ~/.langpop/.json, which `ls` does not show and the roll
;;; cannot greet.  And because the server takes the same name off the
;;; network, `../x` or `a/b` would have written a file outside the
;;; tutor's home altogether.
;;;
;;; An allowlist, not a list of what is wrong: ASCII letters and digits,
;;; - _ and ., and any byte from 128 up -- which is UTF-8, so ひろし is a
;;; username and needs no romaji.  No leading dot, which is a hidden
;;; file and the start of `..`.  Given the name as it will be used,
;;; already through lp_norm.  False when the name will do; otherwise a
;;; sentence to show whoever typed it.
lconstant USERNAME_MAX = 64;

define lp_username_why(u) -> why;
    lvars u, why = false, c, i;
    unless isstring(u) or isword(u) then
        'a username is a word, like dave or hiroshi' -> why; return
    endunless;
    u sys_>< '' -> u;
    if u = '' then 'a username cannot be empty' -> why; return endif;
    if datalength(u) > USERNAME_MAX then
        'a username is at most ' sys_>< USERNAME_MAX sys_>< ' characters'
            -> why;
        return;
    endif;
    if u(1) == `.` then 'a username cannot start with a dot' -> why; return
    endif;
    for i from 1 to datalength(u) do
        u(i) -> c;
        nextif(c >= 128 or isalphacode(c) or isnumbercode(c)
               or c == `-` or c == `_` or c == `.`);
        'letters, digits, - _ and . only in a username' -> why;
        return;
    endfor;
enddefine;

define lp_profile_path(user) -> p;
    lvars user, p = lp_home() <> (user sys_>< '') <> '.json';
enddefine;

define lp_ensure_home();
    unless sys_file_exists(lp_home()) then
        sysobey('mkdir -p ' <> lp_home());
    endunless;
enddefine;

define lp_roll() -> r;
    lvars s = lp_read_file(lp_home() <> 'roll.json'), r;
    if s then json_parse(s) -> r else newmapping([], 8, false, true) -> r endif;
enddefine;

define lp_roll_add(user, display);
    lvars user, display, r = lp_roll();
    display -> r(user sys_>< '');
    lp_ensure_home();
    lp_write_file(lp_home() <> 'roll.json', json_generate(r));
enddefine;

;;; --------------------------------------------- the journal of its own
;;; WHY THE ANSWERS ARE NOT IN THE PROFILE.
;;;
;;; lp_save writes the whole profile, and the profile used to hold every
;;; answer the student had ever given.  A save happens on every answer,
;;; so the cost of saving grew with the number of answers already saved:
;;; the writing a session did was the square of its length.  At about
;;; 7,600 entries the generated JSON is 450KB and the save exhausted the
;;; heap, which the server reported as an internal error in the middle
;;; of a lesson.
;;;
;;; The answers are a LOG -- entries are appended and never revised --
;;; so they belong in a file that is appended to.  What stays in the
;;; profile is the student's current state: the beliefs, the ladder, the
;;; period, the settings.  Every one of those is bounded by the size of
;;; the graph rather than by how long the student has been learning, so
;;; the profile write is a fixed cost and the journal write is one line.
;;;
;;; One line per answer, tab separated, in the order the answers were
;;; given.  Not JSON, because a log is read a line at a time and every
;;; field here is an identifier or a number, so there is nothing to
;;; quote.  A line with more fields than this version knows is read for
;;; the ones it knows, which is how the phase was added to an entry
;;; that had six.
define lp_journal_path(user) -> p;
    lvars user, p = lp_home() <> (user sys_>< '') <> '.journal';
enddefine;

;;; The journal PAIR that was last written, not a count of entries.
;;; lp_journal is newest first and every answer conses onto the front,
;;; so the entries added since the last write are exactly those in front
;;; of this pair, and finding it is how the flush below knows what is
;;; new.  A count could not tell an answer from an answer that was
;;; undone and replaced; the pair can, because ":oops" restores the
;;; older list and the pair that was marked is then not in it at all.
vars lp_journal_mark = [];

define lp_journal_line(e) -> s;
    lvars e, s;
    (e(1) sys_>< '') <> '\t' <> (e(2) sys_>< '') <> '\t' <> (e(3) sys_>< '')
        <> '\t' <> (e(4) sys_>< '') <> '\t' <> (e(5) sys_>< '')
        <> '\t' <> (e(6) sys_>< '') <> '\t' <> (lp_jphase(e) sys_>< '')
        <> '\n' -> s;
enddefine;

;;; One line back into an entry, or false if the line is not one.  A
;;; short line is not an error to report: a log can end mid-write if the
;;; process died there, and the right thing is to keep the answers that
;;; are whole.
define lp_journal_entry(line) -> e;
    lvars line, i, start = 1, len = length(line), f;
    false -> e;
    [% for i from 1 to len + 1 do
           if i > len or subscrs(i, line) == `\t` then
               substring(start, i - start, line); i + 1 -> start;
           endif;
       endfor %] -> f;
    returnunless(length(f) >= 6);
    {% consword(f(1)), consword(f(2)), strnumber(f(3)) or 0,
       consword(f(4)), strnumber(f(5)) or 0, strnumber(f(6)) or 0,
       if length(f) >= 7 and f(7) /= '' then consword(f(7))
       else "learn" endif %} -> e;
enddefine;

;;; The file into a newest-first list, because that is the order
;;; lp_journal is in.  The file itself is oldest first, which is what
;;; appending to it gives.
define lp_journal_read(user) -> j;
    lvars user, s = lp_read_file(lp_journal_path(user)), j = [],
          i, start = 1, len, e;
    returnunless(s);
    length(s) -> len;
    for i from 1 to len + 1 do
        if i > len or subscrs(i, s) == `\n` then
            lp_journal_entry(substring(start, i - start, s)) -> e;
            if e then conspair(e, j) -> j endif;
            i + 1 -> start;
        endif;
    endfor;
enddefine;

;;; Write what is not written yet.  Normally that is an append of the one
;;; entry the last answer added.  The file is written whole instead when
;;; the marked pair is not in the list -- after an ":oops", which makes
;;; the file one answer longer than the truth -- and when there is no
;;; mark, which is a new student, a profile that held its own answers, or
;;; a test that emptied the journal by hand.
define lp_journal_flush();
    lvars path, new = [], l = lp_journal, dev, e, c;
    returnunless(lp_user);
    lp_journal_path(lp_user) -> path;
    until l == [] or l == lp_journal_mark do
        conspair(hd(l), new) -> new;            ;;; new is oldest first
        tl(l) -> l;
    enduntil;
    lp_ensure_home();
    if l == lp_journal_mark and lp_journal_mark /== []
    and sys_file_exists(path) then
        returnif(new == []);
        discappend(path) -> dev;
    else
        [] -> new;
        for e in lp_journal do conspair(e, new) -> new endfor;
        discout(path) -> dev;
    endif;
    for e in new do
        for c in_string lp_journal_line(e) do dev(c) endfor;
    endfor;
    dev(termin);
    lp_journal -> lp_journal_mark;
enddefine;

;;; Where this student had got to in each language they have studied,
;;; {lang -> level}.  Cleared with the rest of the profile, because the
;;; server binds whoever asks and the last student's rung must not be
;;; owed by the next one.
vars lp_levels_at = newproperty([], 8, false, "perm");

define lp_save();
    lvars o = newmapping([], 16, false, true),
          b = newmapping([], 256, false, true),
          e, a;
    returnunless(lp_user);
    ;;; The answers first, and in their own file: if anything below
    ;;; fails, the work of the session is still on disk.
    lp_journal_flush();
    lp_user sys_>< '' -> o('user');
    lp_display -> o('display');
    lp_lang sys_>< '' -> o('lang');
    ;;; `level` stays, and is this session's: a profile written here has
    ;;; to stay readable by a build that knows only the one field.
    lp_level sys_>< '' -> o('level');
    ;;; And the levels of every language this student has studied, so
    ;;; that going to English for an evening does not forget where they
    ;;; had got to in Japanese.
    lp_level -> lp_levels_at(lp_lang);
    lvars lv = newmapping([], 8, false, true);
    appproperty(lp_levels_at,
        procedure(k, v); lvars k, v;
            if v then v sys_>< '' -> lv(k sys_>< '') endif;
        endprocedure);
    lv -> o('levels');
    appproperty(lp_beliefs,
        procedure(k, v); v -> b(k sys_>< '') endprocedure);
    b -> o('beliefs');
    ;;; The period is two numbers and the ladder is a map, and both are
    ;;; state the journal cannot reconstruct: where the student's own
    ;;; month started, and when each mastered item is next owed.
    if lp_period_start then lp_period_start -> o('period_start') endif;
    lp_period_n -> o('period_n');
    consvector(#| lvars pp; for pp in lp_passed do
                      {% hd(pp) sys_>< '', hd(tl(pp)) %}
                  endfor |#) -> o('passed');
    lvars rv = newmapping([], 32, false, true);
    appproperty(lp_reviews,
        procedure(k, v);
            if v then {% v(1), v(2) or 0 %} -> rv(k sys_>< '') endif;
        endprocedure);
    rv -> o('reviews');
    consvector(#| for a in lp_assigns do
                      {% a(1), a(2) sys_>< '', a(3) sys_>< '', a(4), a(5) %}
                  endfor |#) -> o('assignments');
    consvector(#| for a in lp_corrections do a endfor |#) -> o('corrections');
    ;;; The aids that are OFF, by name, rather than a map of booleans.
    ;;; An absent JSON field and a field set to false are the same thing
    ;;; on the way back in, so a map could not tell a profile written
    ;;; before an aid existed from one that switched it off -- and
    ;;; reading the first as the second would silently take an aid away.
    consvector(#| for a in lp_aid_names() do
                      unless lp_aid(a) then a sys_>< '' endunless
                  endfor |#) -> o('aids_off');
    consvector(#| for a in lp_aid_log do
                      {% a(1) sys_>< '', a(2), a(3) %}
                  endfor |#) -> o('aid_changes');
    ;;; The listening rate, if one was ever chosen.  Written from the
    ;;; HELD name rather than lp_rate, because a session that never
    ;;; loaded audio.p still has to save the choice it was started with.
    if lp_audio_loaded then lp_rate -> lp_rate_want endif;
    if lp_rate_want then lp_rate_want sys_>< '' -> o('rate') endif;
    ;;; Written only when off: an absent field is the default, so a
    ;;; profile from before the switch existed reads as sound on.
    unless lp_sound then 'off' -> o('audio') endunless;
    ;;; The goal, per language like the level, and absent when never
    ;;; asked -- which is not the same as having answered `exam`.
    lvars gm = newmapping([], 4, false, true), gany = false;
    appproperty(lp_goals,
        procedure(k, v); lvars k, v;
            if v then v sys_>< '' -> gm(k sys_>< ''); true -> gany endif;
        endprocedure);
    if gany then gm -> o('goals') endif;
    if lp_goal_log /== [] then
        consvector(#| for a in lp_goal_log do
                          {% a(1) sys_>< '', a(2) sys_>< '', a(3) %}
                      endfor |#) -> o('goal_changes');
    endif;
    lp_ensure_home();
    lp_write_file(lp_profile_path(lp_user), json_generate(o));
enddefine;

define lp_load_profile(user) -> found;
    lvars user, s = lp_read_file(lp_profile_path(user)), o, i, v, e;
    false -> found;
    ;;; Cleared BEFORE the early return, so that a failed load leaves
    ;;; nothing of the previous student behind.  In the one-shot TUI that
    ;;; made no difference; in the server, which is long-lived and serves
    ;;; whoever asks, binding to a student who does not exist used to
    ;;; leave the last one's journal, assignments and refused guesses
    ;;; sitting in the globals.  lp_beliefs is safe either way because
    ;;; lp_bkey puts the student in the key.
    [] -> lp_journal; [] -> lp_assigns; [] -> lp_corrections;
    ;;; Cleared with the journal: an unmarked journal is written whole,
    ;;; which is the safe thing to do when it is not known what the file
    ;;; holds.
    [] -> lp_journal_mark;
    ;;; Cleared with the journal and for the same reason: the server is
    ;;; long-lived, and another student's reviews must not be owed by
    ;;; whoever binds next.
    false -> lp_period_start; 1 -> lp_period_n;
    [] -> lp_passed;
    clearproperty(lp_reviews);
    lp_aids_reset(); lp_queue_reset(); lp_goals_reset();
    clearproperty(lp_levels_at);
    true -> lp_sound;
    returnunless(s);
    json_parse(s) -> o;
    true -> found;
    o('display') -> lp_display;
    lvars had = false;
    if o('lang') then consword(o('lang')) -> had endif;
    if had and not(lp_lang_asked) then had -> lp_lang endif;
    ;;; THE LEVEL IS PER LANGUAGE.  A student who has reached n5 in
    ;;; Japanese is not at n5 in English -- there is no such rung -- and
    ;;; one stored level cannot answer for two ladders.  Older profiles
    ;;; hold a bare `level`, which belongs to the language they also
    ;;; hold; anything else starts at the bottom of the ladder actually
    ;;; being climbed, and the figure for the other language is kept.
    lvars lvs = o('levels'), stored = false;
    if lvs and lvs(lp_lang sys_>< '') then
        consword(lvs(lp_lang sys_>< '')) -> stored;
    elseif o('level') and (had == false or had == lp_lang) then
        consword(o('level')) -> stored;
    endif;
    if stored and member(stored, lp_levels(lp_lang)) then
        stored -> lp_level;
    else
        hd(lp_levels(lp_lang)) -> lp_level;
    endif;
    ;;; Kept so lp_save can write back the level of a language this
    ;;; session is not studying, rather than dropping it.
    if lvs then
        appproperty(lvs, procedure(k, v); lvars k, v;
            consword(v) -> lp_levels_at(consword(k)) endprocedure);
    endif;
    if had and had /== lp_lang and o('level') then
        consword(o('level')) -> lp_levels_at(had);
    endif;
    if o('beliefs') then
        appproperty(o('beliefs'),
            procedure(k, v); v -> lp_beliefs(consword(k)) endprocedure);
    endif;
    ;;; The answers come out of the journal file, unless this profile is
    ;;; one that still holds them itself.  A profile with a journal field
    ;;; was written by a version that kept the answers there, so it is
    ;;; the later record of the two and any file beside it is stale by
    ;;; construction.  The mark is left empty either way, so the first
    ;;; save writes the file whole and the field is gone from then on.
    if o('journal') then
        for i from 1 to length(o('journal')) do
            o('journal')(i) -> e;
            ;;; e(4) is an outcome word.  A profile written before there
            ;;; were four of them holds a boolean there, so map it.
            conspair({% consword(e(1)), consword(e(2)), e(3),
                        if e(4) == true then "right"
                        elseif e(4) == false then "wrong"
                        else consword(e(4) sys_>< '') endif,
                        e(5), e(6),
                        if length(e) >= 7 then consword(e(7) sys_>< '')
                        else "learn" endif %}, lp_journal) -> lp_journal;
        endfor;
    else
        lp_journal_read(user) -> lp_journal;
        lp_journal -> lp_journal_mark;
    endif;
    ;;; Assignments outlive the session on purpose: the whole point of
    ;;; assigning work is that it is done BETWEEN sessions and reported
    ;;; next time.  Saving them without reading them back meant ":report 1"
    ;;; answered "No assignment 1." the following day.
    if o('assignments') then
        for i from 1 to length(o('assignments')) do
            o('assignments')(i) -> e;
            lp_assigns <> [{% e(1), consword(e(2)), consword(e(3)),
                              e(4), e(5) %}] -> lp_assigns;
        endfor;
    endif;
    if o('passed') then
        for i from 1 to length(o('passed')) do
            o('passed')(i) -> e;
            lp_passed <> [[% consword(e(1) sys_>< ''), e(2) %]] -> lp_passed;
        endfor;
    endif;
    if o('period_start') then o('period_start') -> lp_period_start endif;
    if o('period_n') then o('period_n') -> lp_period_n endif;
    if o('reviews') then
        appproperty(o('reviews'),
            procedure(k, v);
                {% v(1), if v(2) == 0 then false else v(2) endif %}
                    -> lp_reviews(consword(k));
            endprocedure);
    endif;
    if o('corrections') then
        for i from 1 to length(o('corrections')) do
            conspair(o('corrections')(i), lp_corrections) -> lp_corrections;
        endfor;
    endif;
    ;;; Into the held name, not lp_rate: the profile is read at login and
    ;;; audio.p is not loaded until something asks to hear a word.
    if o('rate') and not(lp_rate_asked) then
        consword(o('rate') sys_>< '') -> lp_rate_want;
    endif;
    if o('audio') = 'off' then false -> lp_sound endif;
    if o('aids_off') then
        for i from 1 to length(o('aids_off')) do
            false -> lp_aids(consword(o('aids_off')(i) sys_>< ''));
        endfor;
    endif;
    ;;; The log is loaded, not replayed: it is the audit of what the
    ;;; student chose, which outlives the session the choices were made
    ;;; in, and the state it ends at is the one above.
    if o('aid_changes') then
        for i from 1 to length(o('aid_changes')) do
            o('aid_changes')(i) -> e;
            lp_aid_log <> [{% consword(e(1) sys_>< ''), e(2), e(3) %}]
                -> lp_aid_log;
        endfor;
    endif;
    if o('goals') then
        lvars gl, gv;
        for gl in lp_langs() do
            o('goals')(gl sys_>< '') -> gv;
            if gv and member(lp_goal_named(consword(gv sys_>< '')), lp_goal_names()) then
                lp_goal_named(consword(gv sys_>< '')) -> lp_goals(gl);
            endif;
        endfor;
    endif;
    if o('goal_changes') then
        for i from 1 to length(o('goal_changes')) do
            o('goal_changes')(i) -> e;
            lp_goal_log <> [{% consword(e(1) sys_>< ''),
                               lp_goal_named(consword(e(2) sys_>< '')), e(3) %}]
                -> lp_goal_log;
        endfor;
    endif;
enddefine;

;;; -------------------------------------------------------- reading input

;;; A MINUTE WITH NOTHING TYPED IS NOT STUDY.  The sitting clock below
;;; is wall clock, and wall clock counts the doorbell, the phone and
;;; lunch -- "1h26m at the keyboard, 2 question(s) answered" is not a
;;; long sitting, it is a student who left and came back, and a clock
;;; that says otherwise is worse than no clock.
;;;
;;; So every wait for a character is timed, and a wait longer than the
;;; grace is deducted from the minute it passes the grace onwards.  The
;;; first minute of every silence still counts, deliberately: thinking
;;; about a question is the study, and a tutor that stops the clock the
;;; moment a student pauses to think is measuring typing speed.
;;;
;;; Here, and not in the clock, because this is the only place that
;;; knows: the engine spends its life blocked in charin, and the gap
;;; either side of one keystroke is the only evidence anywhere in the
;;; program about whether somebody is in the chair.  Per character
;;; rather than per line, because a student who walks away mid-answer
;;; walked away just the same.
vars lp_idle_ms = 0;              ;;; ms away from the keyboard, cumulative
lconstant LP_IDLE_GRACE = 60000;  ;;; a silence shorter than this is thinking

define lp_idle_note(t0);
    lvars t0, gap = lp_now_ms() - t0;
    if gap > LP_IDLE_GRACE then
        lp_idle_ms + (gap - LP_IDLE_GRACE) -> lp_idle_ms;
    endif;
enddefine;

;;; How long an answer took, given the clock and the idle total as they
;;; stood when the question went up.  The grace is the same minute, so a
;;; learner who thinks for fifty seconds is still recorded as having
;;; thought for fifty seconds -- which is what a speed criterion is for.
define lp_answer_ms(t0, i0) -> ms;
    lvars t0, i0, ms = max(0, (lp_now_ms() - t0) - (lp_idle_ms - i0));
enddefine;

define lp_readline() -> line;
    lvars c, t, n = 0;
    repeat
        lp_now_ms() -> t;
        charin() -> c;
        lp_idle_note(t);
        if c == termin then
            if n == 0 then termin -> line; return endif;
            quitloop;
        endif;
        quitif(c == `\n`);
        c; n + 1 -> n;
    endrepeat;
    consstring(n) -> line;
enddefine;

define lp_trim(s) -> t;
    lvars s, i = 1, j;
    if s == termin then '' -> t; return endif;
    length(s) -> j;
    while i <= j and s(i) == ` ` do i + 1 -> i endwhile;
    while j >= i and s(j) == ` ` do j - 1 -> j endwhile;
    if j < i then '' else substring(i, j - i + 1, s) endif -> t;
enddefine;

define lp_lower(s) -> t;
    lvars s, c, n = 0;
    for c in_string s do
        if c >= `A` and c <= `Z` then c + 32 else c endif; n + 1 -> n;
    endfor;
    consstring(n) -> t;
enddefine;

define lp_norm(s) -> t;
    ;;; Full-width digits fold to ASCII: １５：３０ is 15:30 (count.p).
    lp_lower(lp_trim(lp_count_fold(s))) -> t;
enddefine;

;;; ------------------------------------------------------------- questions
;;; Three question shapes, all judged exactly.  No model is involved and
;;; none is needed: at this level the right answer is a string, and
;;; pretending otherwise would only add a way to be wrong.

vars lp_flip = 0;                       ;;; deterministic option order, so tests repeat

;;; ------------------------------------------------- kana into romaji
;;; Why this exists: every imported Japanese item was UNASKABLE.
;;;
;;; lp_question could only build a probe for a ja item that had a romaji
;;; form, because the answer is typed and a learner has no reason to own
;;; a Japanese input method.  kana.pl and the starter list carry romaji;
;;; the importer emits kanji, hiragana and katakana forms and no romaji,
;;; so all 103 imported kanji and all 148 imported N5 words returned
;;; shape "none" and the tutor said "nothing here can be checked by
;;; typing".  251 of 521 items, and it failed silently -- no violation,
;;; because nothing checks that an item can be answered.
;;;
;;; The fix is not to emit romaji into the graph.  form(k_5c71, kanji,
;;; '山') together with form(k_5c71, hiragana, 'やま') already IS a probe:
;;; prompt one, answer the other.  What was missing is the ability to
;;; accept that answer typed in Latin letters, which is a fact about the
;;; writing system rather than about any item -- so it lives here, beside
;;; the answer checking, and not in the graph.

;;; The voiced and plosive kana, which kana.pl deliberately does not
;;; carry: it holds the 92 BASE kana, because a student who cannot read か
;;; cannot be taught が.  Hiragana only -- the katakana are the same block
;;; plus 0x60 and are derived below rather than typed, for the reason
;;; tools/mkkana.py gives: a glyph that is generated cannot be subtly
;;; wrong.
lconstant KANA_VOICED = [
    'が' 'ga'  'ぎ' 'gi'  'ぐ' 'gu'  'げ' 'ge'  'ご' 'go'
    'ざ' 'za'  'じ' 'ji'  'ず' 'zu'  'ぜ' 'ze'  'ぞ' 'zo'
    'だ' 'da'  'ぢ' 'ji'  'づ' 'zu'  'で' 'de'  'ど' 'do'
    'ば' 'ba'  'び' 'bi'  'ぶ' 'bu'  'べ' 'be'  'ぼ' 'bo'
    'ぱ' 'pa'  'ぴ' 'pi'  'ぷ' 'pu'  'ぺ' 'pe'  'ぽ' 'po'
];

;;; Keyed by WORD and not by string: a property compares its keys with
;;; == , so two equal strings are two different keys.  That has cost
;;; something three times in this tree already.
vars lp_kana_rom = newproperty([], 512, false, "perm");

define lp_kata_of(hira) -> kata;
    lvars hira, kata, c;
    consutf8(#| lvars c; for c in [% utf8_explode(hira) %] do c + 16:60 endfor |#)
        -> kata;
enddefine;

define lp_kata_to_hira(s) -> h;
    lvars s, c, h;
    ;;; Only the syllabary block shifts; ー and anything else is left as it
    ;;; is, which is why this is not a blanket subtraction.
    consutf8(#| lvars c;
                for c in [% utf8_explode(s) %] do
                    if c >= 16:30A1 and c <= 16:30F6 then c - 16:60 else c endif;
                endfor |#) -> h;
enddefine;

;;; Built from the graph where the graph has it, so the 92 base kana come
;;; from the table generated out of Unicode codepoints and cannot drift
;;; from it.  Called by lp_index.
define lp_build_kana_rom();
    lvars i, r, g, l;
    returnif(lp_kana_rom_ready);
    true -> lp_kana_rom_ready;
    clearproperty(lp_kana_rom);
    for i in lp_items do
        nextunless(lp_ilang(i) == "ja" and lp_kind(i) == "grapheme");
        lp_form_of(i, "romaji") -> r;
        nextunless(r);
        lp_form_of(i, "hiragana") -> g;
        if g then (r sys_>< '') -> lp_kana_rom(consword(g sys_>< '')) endif;
        lp_form_of(i, "katakana") -> g;
        if g then (r sys_>< '') -> lp_kana_rom(consword(g sys_>< '')) endif;
    endfor;
    KANA_VOICED -> l;
    until l == [] do
        hd(tl(l)) -> r;
        hd(l) -> g;
        r -> lp_kana_rom(consword(g));
        r -> lp_kana_rom(consword(lp_kata_of(g)));     ;;; the +0x60 twin
        tl(tl(l)) -> l;
    enduntil;
enddefine;

;;; The vowel a small ya/yu/yo contributes, or false.
define lp_youon(cp) -> v;
    lvars cp, v = false;
    if     cp == 16:3083 or cp == 16:30E3 then 'a' -> v
    elseif cp == 16:3085 or cp == 16:30E5 then 'u' -> v
    elseif cp == 16:3087 or cp == 16:30E7 then 'o' -> v
    endif;
enddefine;

define lp_sokuon(cp); lvars cp; cp == 16:3063 or cp == 16:30C3 enddefine;
define lp_longmark(cp); lvars cp; cp == 16:30FC enddefine;

define lp_is_vowel_c(c); lvars c;
    c == `a` or c == `i` or c == `u` or c == `e` or c == `o`
enddefine;

;;; Kana to Hepburn.  Not a general transliterator -- just enough for a
;;; reading, which is what the graph holds.
define lp_romaji(kana) -> out;
    lvars kana, codes, n, i = 1,
          out = '', cp, nxt, g, syl, v, dbl = false, last = false;
    lp_build_kana_rom();
    [% utf8_explode(kana sys_>< '') %] -> codes;
    length(codes) -> n;
    until i > n do
        codes(i) -> cp;
        if lp_sokuon(cp) then
            ;;; a small tsu doubles the consonant that follows it
            true -> dbl; i + 1 -> i; nextloop;
        endif;
        if lp_longmark(cp) then
            ;;; ー lengthens whatever vowel came before: コーヒー is koohii
            if last then out <> last -> out endif;
            i + 1 -> i; nextloop;
        endif;
        consutf8(#| cp |#) -> g;
        lp_kana_rom(consword(g)) -> syl;
        unless syl then
            ;;; something outside the syllabary -- a kanji in a mixed
            ;;; string, say.  Give up rather than guess: a half
            ;;; transliteration accepted as an answer would be worse than
            ;;; no romaji at all.
            false -> out; return;
        endunless;
        ;;; き + ゃ is kya; し + ゃ is sha, not shya.  Drop the trailing i
        ;;; for the stem, then: a stem that already palatalises (sh, ch,
        ;;; j) takes the bare vowel, and anything else takes y plus the
        ;;; vowel.  The length test is what separates sh and ch from the h
        ;;; of hi -- "ends in h" alone would turn ひゃ into ha instead of
        ;;; hya, which is how the first version of this got きょう wrong.
        if i < n and lp_youon(codes(i + 1)) ->> v then
            lvars stem = syl;
            if length(syl) > 1 and syl(length(syl)) == `i` then
                substring(1, length(syl) - 1, syl) -> stem;
            endif;
            if (length(stem) >= 2 and stem(length(stem)) == `h`)
            or stem = 'j' then
                stem <> v -> syl;
            else
                stem <> 'y' <> v -> syl;
            endif;
            i + 2 -> i;
        else
            i + 1 -> i;
        endif;
        if dbl then
            ;;; double the leading consonant: っこ is kko
            unless lp_is_vowel_c(syl(1)) then
                consstring(syl(1), 1) <> syl -> syl;
            endunless;
            false -> dbl;
        endif;
        out <> syl -> out;
        ;;; remember the last vowel, for a following ー
        lvars k;
        false -> last;
        for k from length(syl) by -1 to 1 do
            if lp_is_vowel_c(syl(k)) then
                consstring(syl(k), 1) -> last; quitloop
            endif;
        endfor;
    enduntil;
enddefine;

;;; Replace every occurrence of one substring with another.  The
;;; parameters are not called `from` and `to`: both are Pop-11 syntax
;;; words (`for i from 1 to n`), and using them in a header reports a
;;; missing closing bracket rather than a reserved word.
define lp_subst(s, pat, rep) -> r;
    lvars s, pat, rep, r = '', i = 1, j, lf = length(pat);
    until i > length(s) do
        ;;; startlim false, not i: with i there the match had to START at
        ;;; i, so this found nothing anywhere else and no variant was ever
        ;;; generated.  N is where to search FROM; startlim is a separate
        ;;; constraint (REF * STRINGS).
        issubstring_lim(pat, i, false, false, s) -> j;
        if j then
            r <> substring(i, j - i, s) <> rep -> r;
            j + lf -> i;
        else
            r <> allbutfirst(i - 1, s) -> r; return;
        endif;
    enduntil;
enddefine;

;;; The romaji spellings a learner might reasonably type for one reading.
;;;
;;; Generous on purpose.  The probe asks whether they know how the word
;;; is READ, not whether they can spell Hepburn: がっこう is gakkou, and a
;;; student who types gakko has answered the question.  Likewise Kunrei
;;; (si, ti, tu, hu, zi) is what a Japanese primary school teaches, so
;;; refusing it would fail the very learner this is for.
;;; Add to a list of strings unless it is there already or empty.
define lp_push_str(l, x) -> l;
    lvars l, x;
    unless x = '' or not(x) or member(x, l) then l <> [^x] -> l endunless;
enddefine;

define lp_romaji_variants(kana) -> l;
    lvars kana, base = lp_romaji(kana), l = [], v, x, add;
    returnif(not(base)) ([] -> l);
    lp_push_str(l, base) -> l;
    ;;; long vowels written once
    base -> v;
    for x in ['ou' 'oo' 'uu' 'ii' 'aa' 'ee'] do
        lp_subst(v, x, consstring(x(1), 1)) -> v;
    endfor;
    lp_push_str(l, v) -> l;
    ;;; Kunrei, on both the full and the collapsed spelling.  The youon
    ;;; rows are not optional: でんしゃ is densha in Hepburn and densya in
    ;;; Kunrei, and a table that only knew shi -> si rejected densya
    ;;; while accepting denshi-nothing -- the commonest row in the
    ;;; syllabary and the one a Japanese primary school teaches.
    lvars kun = ['sha' 'sya'  'shu' 'syu'  'sho' 'syo'  'shi' 'si'
                 'cha' 'tya'  'chu' 'tyu'  'cho' 'tyo'  'chi' 'ti'
                 'ja'  'zya'  'ju'  'zyu'  'jo'  'zyo'  'ji'  'zi'
                 'tsu' 'tu'   'fu'  'hu'], kl;
    for x in [^base ^v] do
        x -> add;
        kun -> kl;
        until kl == [] do
            lp_subst(add, hd(kl), hd(tl(kl))) -> add;
            tl(tl(kl)) -> kl;
        enduntil;
        lp_push_str(l, add) -> l;
    endfor;
enddefine;

;;; Everything that counts as reading this item correctly: the kana as
;;; written, the same in hiragana if it was katakana, and the romaji
;;; spellings of each.  A kanji has two readings in the graph (kun as
;;; hiragana, on as katakana) and either one answers "can you read it".
define lp_take_reading(l, g) -> l;
    lvars l, g, h, x, whole, stem;
    returnunless(g);
    lp_build_kana_rom();
    g sys_>< '' -> g;
    lp_push_str(l, g) -> l;
    ;;; A reading with okurigana -- あ(う) -- answers as the whole word
    ;;; (あう) or as the kanji's own part (あ), in kana or romaji; the
    ;;; bracketed string itself stays at the head of the list because
    ;;; hd(answer) is what the tutor SAYS, and saying "It is あ" for 会
    ;;; was the bug.
    lp_kun_parts(g) -> (whole, stem);
    if whole then
        lp_take_reading(l, whole) -> l;
        lp_take_reading(l, stem) -> l;
        return;
    endif;
    lp_kata_to_hira(g) -> h;
    lp_push_str(l, h) -> l;
    for x in lp_romaji_variants(g) do lp_push_str(l, x) -> l endfor;
enddefine;

define lp_readings(item) -> l;
    lvars item, l = [];
    lp_take_reading(l, lp_form_of(item, "hiragana")) -> l;
    lp_take_reading(l, lp_form_of(item, "katakana")) -> l;
enddefine;

;;; ANSWER IS A LIST, head first and canonical.  It used to be one
;;; string, which was fine while every probe had exactly one spelling --
;;; and the moment a probe accepted a reading in either kana or romaji it
;;; had to become a set.  hd(answer) is what the tutor says when the
;;; student is wrong, so it is the kana: "It is やま", not "It is yama".

;;; ------------------------------------------------------------ morae
;;; A mora is a unit of TIME, and it is the thing about Japanese that an
;;; English speaker gets wrong without noticing: きって is three beats,
;;; not two syllables, and がっこう is four.
;;;
;;; --audit reported skill(mora_count) and skill(mora_sokuon) as `thin`
;;; over a set of one item -- あ -- which cannot demonstrate beat
;;; counting whatever the student does with it.  The obvious reading of
;;; that was "timing needs audio".  It does not: PRODUCING correct timing
;;; needs a microphone, but KNOWING how many beats a word has is a
;;; reading question with a number for an answer, and the number is
;;; computable from the kana.
;;;
;;; The rules, and all four matter:
;;;
;;;   every kana        one beat
;;;   small ゃゅょ       no beat -- it joins the kana before it
;;;   small っ          one beat, of silence
;;;   ん                one beat, which is why it is `moraic`
;;;   ー                one beat
;;;
;;; The first two are what make this worth asking at all.  きょう looks
;;; like three characters and is two beats; きって looks like three and is
;;; three.  A student who gets both right has the thing the criterion is
;;; named for.

;;; The small kana that COMBINE with the one before, and so add no beat.
;;; Small っ is deliberately not among them -- it IS a beat, of silence,
;;; and that is the whole of skill(mora_sokuon).
define lp_small_kana(cp) -> yes;
    lvars cp, c, yes = false;
    for c in [% 16:3041, 16:3043, 16:3045, 16:3047, 16:3049,     ;;; ぁぃぅぇぉ
                 16:3083, 16:3085, 16:3087, 16:308E %] do        ;;; ゃゅょゎ
        if cp == c or cp == c + 16:60 then true -> yes; return endif;
    endfor;
enddefine;

define lp_morae(kana) -> n;
    lvars kana, cp, n = 0;
    for cp in [% utf8_explode(kana sys_>< '') %] do
        nextif(lp_small_kana(cp));
        n + 1 -> n;
    endfor;
enddefine;

;;; Does this kana string exercise the feature a probe asks about?
;;;
;;; `long_vowel` is the awkward one.  ー is explicit, but hiragana spells
;;; a long vowel by doubling: おおきい is お+お, こうこう is お+う.  So the
;;; test is a vowel-or-u following the kana whose vowel it lengthens,
;;; which is the same `last vowel` the romaji builder already computes --
;;; asked of lp_romaji rather than spelled a second time, because two
;;; spellings of one rule is how きょう came out as ko the first time.
define lp_kana_feature(kana, f) -> yes;
    lvars kana, f, cps, i, n, rom, yes = false;
    [% utf8_explode(kana sys_>< '') %] -> cps;
    length(cps) -> n;
    if f == "any" then
        return(lp_morae(kana) >= 2 -> yes);
    elseif f == "sokuon" then
        for i from 1 to n do
            if lp_sokuon(cps(i)) then true -> yes; return endif;
        endfor;
    elseif f == "moraic_n" then
        for i from 1 to n do
            if cps(i) == 16:3093 or cps(i) == 16:30F3 then
                true -> yes; return
            endif;
        endfor;
    elseif f == "youon" then
        for i from 1 to n do
            if lp_youon(cps(i)) then true -> yes; return endif;
        endfor;
    elseif f == "long_vowel" then
        for i from 1 to n do
            if lp_longmark(cps(i)) then true -> yes; return endif;
        endfor;
        ;;; Otherwise the romaji is where it shows -- but NOT simply as
        ;;; two vowels in a row.  いえ is `ie`, which is two vowels and
        ;;; two different ones: い then え, two beats of two sounds, no
        ;;; length anywhere.  The first version of this test took any
        ;;; adjacent pair and duly offered いえ as a long-vowel exercise.
        ;;;
        ;;; A long vowel is the SAME vowel twice, or one of the two
        ;;; spellings Japanese uses for a long one: おう and えい.
        lp_romaji(kana) -> rom;
        returnunless(rom);
        rom sys_>< '' -> rom;
        for i from 1 to length(rom) - 1 do
            nextunless(lp_is_vowel_c(rom(i)) and lp_is_vowel_c(rom(i + 1)));
            if rom(i) == rom(i + 1)
            or (rom(i) == `o` and rom(i + 1) == `u`)
            or (rom(i) == `e` and rom(i + 1) == `i`) then
                true -> yes; return
            endif;
        endfor;
    endif;
enddefine;

;;; --------------------------------------------------------- syllables
;;; The English half of the same idea, and the same mistake underneath.
;;;
;;; A Japanese speaker says ドッグ for `dog` -- three beats where English
;;; has one syllable -- because Japanese has no way to end a syllable in
;;; a consonant and puts a vowel there instead.  That is what
;;; skill(final_consonants) is named for: "ends a word without adding a
;;; vowel".  It was measured over s_final, a `hear` item, so it needed
;;; audio and the English pre-school rung could not be exited.
;;;
;;; But the knowledge half is countable, exactly as the mora half was:
;;; how many syllables does the English word have?  One per vowel
;;; nucleus, and the IPA CMUdict gives us is enough to count them.
;;;
;;; The five diphthongs are two symbols and one nucleus.  Counting
;;; vowel SYMBOLS makes `child` two syllables; counting nuclei makes it
;;; one.  The pairs are exactly the five ARPABET diphthongs the importer
;;; maps, so this is not a guess about English, it is the inverse of a
;;; table in import.p.
lconstant EN_VOWELS = 'ɑæʌɔɛɜəɪiʊueoɝɚa';
lconstant EN_DIPHTHONGS = ['aʊ' 'aɪ' 'eɪ' 'oʊ' 'ɔɪ'];

define lp_en_vowel(cp) -> yes;
    lvars cp, c, yes = false;
    for c in [% utf8_explode(EN_VOWELS) %] do
        if c == cp then true -> yes; return endif;
    endfor;
enddefine;

define lp_syllables(ipa) -> n;
    lvars ipa, cps, i, len, n = 0, pair;
    [% utf8_explode(ipa sys_>< '') %] -> cps;
    length(cps) -> len;
    1 -> i;
    until i > len do
        unless lp_en_vowel(cps(i)) then i + 1 -> i; nextloop endunless;
        n + 1 -> n;
        ;;; one nucleus, and the glide of a diphthong belongs to it
        if i < len and lp_en_vowel(cps(i + 1))
        and member(consutf8(#| cps(i), cps(i + 1) |#), EN_DIPHTHONGS) then
            i + 2 -> i
        else
            i + 1 -> i
        endif;
    enduntil;
enddefine;

;;; Which skills carry a generated question, from the graph.  Built on
;;; first use, the same way the kana map and the edges are, and for the
;;; same reason: the tutor does not need it until something asks.
vars lp_probes = newproperty([], 16, false, "perm"),
     lp_probes_ready = false;

define lp_probe_of(skill) -> f;
    lvars skill, t, f;
    unless lp_probes_ready then
        true -> lp_probes_ready;
        clearproperty(lp_probes);
        lvars p;
        for p in lp_ask("probes", 0) do
            prolog_full_deref(prolog_arg(2, p))
                -> lp_probes(prolog_deref(prolog_arg(1, p)));
        endfor;
    endunless;
    lp_probes(skill) -> f;
enddefine;

;;; A roll-up: a skill with no probe of its own, standing for its parts.
;;; hiragana_all's gloss is "reads every hiragana at speed" -- so that,
;;; literally, is what mastering it means, and the only place the truth
;;; of it can live is in the 46 beliefs underneath.  Its own belief
;;; cannot carry it: nothing can ask it a question (no probe), inference
;;; runs the other way (lp_infer credits what an answered item CONTAINS,
;;; and no kana contains a roll-up), and every indirect tier is capped
;;; below MASTERY by design.  The first long oracle run found the
;;; consequence empirically: every kana mastered, hiragana_all still
;;; unknown, all 50 starter words locked for ever, and the pre-school
;;; vocabulary criterion unreachable at 0 of 50.
;;;
;;; Recursive, because a roll-up may one day require a roll-up; the
;;; schema's integrity checks keep requires/2 acyclic, so this ends.
define lp_rollup_mastered(item);
    lvars item, pre, es;
    returnunless(lp_kind(item) == "skill")(false);
    returnif(lp_probe_of(item) and true)(false);
    lp_edges_of(item) -> es;
    returnif(es == [])(false);
    for pre in es do
        returnunless(lp_mastered(pre))(false);
    endfor;
    true;
enddefine;

;;; Which character is which item.  Built on first use, like the edges:
;;; every grapheme whose kanji form is one character claims its
;;; codepoint, which is how a spelling is decomposed back into the items
;;; the student has or has not met.
vars lp_kanji_map = newproperty([], 256, false, "perm"),
     lp_kanji_map_ready = false;

define lp_kanji_item(cp) -> i;
    lvars cp, i, f, cps;
    unless lp_kanji_map_ready then
        true -> lp_kanji_map_ready;
        clearproperty(lp_kanji_map);
        for i in lp_items do
            nextunless(lp_kind(i) == "grapheme");
            lp_form_of(i, "kanji") -> f;
            nextunless(f);
            [% utf8_explode(f sys_>< '') %] -> cps;
            nextunless(length(cps) == 1);
            i -> lp_kanji_map(hd(cps));
        endfor;
    endunless;
    lp_kanji_map(cp) -> i;
enddefine;

;;; Is every character in this spelling a mastered item?  The conjunction
;;; that lets 行く be asked of someone who has met both the word and the
;;; character: kana pass through (they are the okurigana), and a single
;;; unmet or unmastered kanji says no.  Without the imported content the
;;; characters are not items at all, so this is false and the kana
;;; question stands -- the same graceful degradation the suites lean on.
define lp_kanji_ready(k) -> yes;
    lvars k, cp, i, yes = false;
    for cp in [% utf8_explode(k sys_>< '') %] do
        nextif(cp < 16:4E00 or cp > 16:9FFF);
        lp_kanji_item(cp) -> i;
        returnunless(i);
        returnunless(lp_mastered(i));
    endfor;
    true -> yes;
enddefine;

;;; Which kind of question a skill's probe is: `morae` or `syllables`.
define lp_probe_kind(skill) -> k;
    lvars skill, f = lp_probe_of(skill), k = false;
    returnunless(f and prolog_complexterm(f));
    prolog_functor(f) -> k;
enddefine;

;;; The English material: an item with BOTH an English pronunciation and
;;; a katakana one, where the katakana takes more beats than the English
;;; takes syllables.  That difference is the lesson, and an item where
;;; the two agree would be a question with nothing in it.
;;;
;;; The twelve loanword traps are exactly this set, which is a happy
;;; accident of what they were picked for rather than a coincidence:
;;; they were chosen as words a Japanese speaker already half-knows in
;;; katakana.
define lp_syl_material(skill) -> items;
    lvars skill, i, ipa, kata, items = [], top = lp_level_index(lp_level);
    for i in lp_items do
        nextunless(lp_ilang(i) == "en");
        nextunless(lp_level_index(lp_ilevel(i)) >= 0
                   and lp_level_index(lp_ilevel(i)) <= top);
        lp_form_of(i, "ipa") -> ipa;
        lp_form_of(i, "katakana") -> kata;
        nextunless(ipa and kata);
        if lp_morae(kata) > lp_syllables(ipa) then
            items <> [^i] -> items
        endif;
    endfor;
enddefine;

;;; The material: every word or kanji in this language whose kana form
;;; has the feature, with at least two beats so the question is a real
;;; one.  Drawn from the graph rather than listed, so a content build
;;; that adds a thousand N5 words adds a thousand mora questions.
define lp_mora_material(skill) -> items;
    lvars skill, f = lp_probe_of(skill), i, k, items = [];
    returnunless(f and prolog_complexterm(f));
    prolog_deref(prolog_arg(1, f)) -> f;
    lvars top = lp_level_index(lp_level);
    for i in lp_items do
        nextunless(lp_ilang(i) == "ja");
        nextif(lp_kind(i) == "skill");
        ;;; At this level or below.  The question is about beats and not
        ;;; about meaning, but it is still asked in kana, and showing a
        ;;; pre-school student an N5 word is showing them characters they
        ;;; have not been taught.
        nextunless(lp_level_index(lp_ilevel(i)) >= 0
                   and lp_level_index(lp_ilevel(i)) <= top);
        lp_form_of(i, "hiragana") -> k;
        nextunless(k);
        nextunless(lp_morae(k) >= 2);
        if lp_kana_feature(k, f) then items <> [^i] -> items endif;
    endfor;
enddefine;

;;; Either kind, one procedure, so lp_question and --audit both ask the
;;; same question about a skill rather than each knowing the two cases.
define lp_probe_material(skill) -> items;
    lvars skill, k = lp_probe_kind(skill), items = [];
    if     k == "morae"     then lp_mora_material(skill) -> items
    elseif k == "syllables" then lp_syl_material(skill) -> items
    endif;
enddefine;

;;; Which piece of material to use this time.  Rotated by how often the
;;; SKILL has been asked, so a student meets a different word each time
;;; without the tutor having to remember anything -- the journal already
;;; knows.
define lp_mora_item(skill) -> i;
    lvars skill, items = lp_probe_material(skill), i = false;
    returnif(items == []);
    items(1 + (lp_asked(skill) mod length(items))) -> i;
enddefine;

;;; The prompt and the answer for one piece of material.
define lp_probe_ask(skill, m) -> (prompt, answer);
    lvars skill, m, k = lp_probe_kind(skill), f;
    (false, false) -> (prompt, answer);
    if k == "morae" then
        lp_form_of(m, "hiragana") -> f;
        if f then (f sys_>< '', lp_morae(f)) -> (prompt, answer) endif;
    elseif k == "syllables" then
        lp_form_of(m, "latin") -> f;
        if f then
            (f sys_>< '', lp_syllables(lp_form_of(m, "ipa"))) -> (prompt, answer)
        endif;
    endif;
enddefine;

;;; The wrong answer worth naming.
;;;
;;; A Japanese speaker asked how many syllables `slim` has will answer
;;; four, because スマート has four beats -- and that is not a guess, it
;;; is the katakana box, answered correctly.  So it is recorded as `near`
;;; rather than `wrong`, and the tutor says which count they gave.  A
;;; verdict that only says `no` to this teaches nothing: they already
;;; know they got it wrong, and not why.
define lp_count_near(item, typed) -> why;
    lvars item, typed, kata, why = false, n;
    returnunless(lp_probe_kind(item) == "syllables");
    lp_mora_item(item) -> item;
    returnunless(item);
    lp_form_of(item, "katakana") -> kata;
    returnunless(kata);
    strnumber(typed sys_>< '') -> n;
    returnunless(n and n == lp_morae(kata));
    (kata sys_>< '') -> why;
enddefine;

;;; -------------------------------------------------- confusion pairs
;;; pair(Contrast, A, B) from the graph: two real words the contrast
;;; keeps apart and a Japanese speaker is liable to merge.  See the
;;; comment on the facts in graph/en/items.pl for why they are not called
;;; minimal pairs.
vars lp_pairs = newproperty([], 16, [], "perm"), lp_pairs_ready = false;
;;; word -> the language of its contrast; see lp_pair_lang.
vars lp_pair_langs = newproperty([], 64, false, "perm");

define lp_pairs_of(contrast) -> ps;
    lvars contrast, ps, pr, c;
    unless lp_pairs_ready then
        true -> lp_pairs_ready;
        clearproperty(lp_pairs);
        for pr in lp_ask("pairs", 0) do
            prolog_deref(prolog_arg(1, pr)) -> c;
            lp_pairs(c) <> [[% prolog_full_deref(prolog_arg(2, pr)),
                               prolog_full_deref(prolog_arg(3, pr)) %]]
                -> lp_pairs(c);
            ;;; Keyed by WORD: a property compares keys by identity, and
            ;;; two equal strings are two keys.
            lp_ilang(c) or "en"
                ->> lp_pair_langs(consword(prolog_full_deref(prolog_arg(2, pr)) sys_>< ''))
                ->  lp_pair_langs(consword(prolog_full_deref(prolog_arg(3, pr)) sys_>< ''));
        endfor;
    endunless;
    lp_pairs(contrast) -> ps;
enddefine;

;;; Rotated by how often this contrast has been asked, exactly as the
;;; mora material is: four pairs is four questions, and a bigger graph
;;; is a bigger question bank for free.
define lp_pair_item(contrast) -> pr;
    lvars contrast, ps = lp_pairs_of(contrast), pr = false;
    returnif(ps == []);
    ps(1 + (lp_asked(contrast) mod length(ps))) -> pr;
enddefine;

;;; A pair word is drill material belonging to a contrast, not an item,
;;; so its audio is cached under a slug of the word itself.  Several
;;; contrasts share a word -- `berry` separates /r/-/l/ from belly and
;;; /v/-/b/ from very -- and one file serves both.
define lp_pair_word_name(word) -> n;
    lvars word, n = 'pair-' <> lp_audio_slug(word);
enddefine;

;;; The language of a pair word is the language of its contrast, not of
;;; the session: a Japanese speaker drilling /r/ against /l/ needs an
;;; English voice saying them, and きて against きって needs a Japanese
;;; one.  It used to be "en" literally, which was true while every
;;; contrast was English.
define lp_pair_lang(word) -> l;
    lvars word, l;
    lp_pairs_of("none").erase;          ;;; loads them, and lp_pair_langs
    lp_pair_langs(consword(word sys_>< '')) or "en" -> l;
enddefine;

define lp_pair_audio(word, rate) -> (path, why);
    lvars word, rate, path, why;
    lp_audio_path_of(lp_pair_word_name(word), word, lp_pair_lang(word), rate)
        -> (path, why);
enddefine;

;;; WHICH WORD DID YOU HEAR.  Discrimination, and it needs no microphone
;;; -- the answer is one of two words on the screen.  This is what makes
;;; a sound contrast askable at all: a contrast has no written form, so
;;; lp_question returned `none` for all twelve of them and --audit called
;;; the whole family needs_audio.  It was never the microphone that was
;;; missing; it was a pair.
;;;
;;; Deliberately shaped as listen_pick and NOT as a new shape.  The
;;; interaction is identical -- hear a sound, choose between two options
;;; -- so lp_drill, every client and the protocol need no new arm.  The
;;; difference is only what the options mean: two glosses for a trap,
;;; two words for a contrast.
;;;
;;; The one-in-two guess is real and is the same bargain the trap
;;; questions already strike.  There is no typing version of this
;;; question: a student who cannot hear /r/ from /l/ cannot type the
;;; difference either, and asking them to spell what they heard would be
;;; testing spelling.
define lp_pair_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, pr, said, other, path, why;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    lp_pair_item(item) -> pr;
    returnunless(pr);
    ;;; Which of the two is played, and in which position it is offered,
    ;;; both turn over -- otherwise the answer is always 1, or always the
    ;;; first word of the pair, and the student learns the pattern
    ;;; instead of the contrast.
    ;;;
    ;;; The side turns over per CYCLE and not per question, which is the
    ;;; difference between rotating and not.  lp_pair_item already picks
    ;;; the pair with `asked mod 4`, so a side chosen with `asked mod 2`
    ;;; gives pair 0 an even count every time: right/light would play
    ;;; `right` for ever and `light` never, and the student could learn
    ;;; the pair number instead of the contrast.  Dividing first means
    ;;; the first pass through the four pairs plays one side of each and
    ;;; the second pass plays the other.
    lvars ps = lp_pairs_of(item);
    lp_flip + 1 -> lp_flip;
    if (lp_asked(item) div length(ps)) mod 2 == 0 then (hd(pr), hd(tl(pr)))
    else (hd(tl(pr)), hd(pr)) endif -> (said, other);
    lp_pair_audio(said, "normal") -> (path, why);
    returnif(why);
    if lp_flip mod 2 == 1 then
        ("listen_pick", path, ['1'], [% said, other %])
    else
        ("listen_pick", path, ['2'], [% other, said %])
    endif -> (shape, prompt, answer, options);
enddefine;

;;; ---------------------------------------------- written confusions
;;; mix(Id, A, B, Why) and sense(Id, Word, En, Ja) from the graph: two
;;; spellings this learner merges, and what each of them means.  See the
;;; section in graph/en/items.pl for why this is an item of its own and
;;; not another channel of the contrast that causes it.
vars lp_mixes = newproperty([], 16, false, "perm"),
     lp_senses = newproperty([], 64, false, "perm"),
     lp_mixes_ready = false;

;;; The sense key is INTERNED, and consing a list here would have been
;;; the same bug the oracle's burn counter had: a property compares keys
;;; with ==, and two equal lists are never ==, so every lookup would
;;; have missed and every confusion would have read as senseless.
define lp_sense_key(item, word) -> k;
    lvars item, word, k = consword(item sys_>< '/' sys_>< word);
enddefine;

define lp_mixes_load();
    lvars m, sn;
    returnif(lp_mixes_ready);
    true -> lp_mixes_ready;
    clearproperty(lp_mixes); clearproperty(lp_senses);
    for m in lp_ask("mixes", 0) do
        {% prolog_full_deref(prolog_arg(2, m)),
           prolog_full_deref(prolog_arg(3, m)),
           prolog_deref(prolog_arg(4, m)) %}
            -> lp_mixes(prolog_deref(prolog_arg(1, m)));
    endfor;
    for sn in lp_ask("senses", 0) do
        {% prolog_full_deref(prolog_arg(3, sn)),
           prolog_full_deref(prolog_arg(4, sn)) %}
            -> lp_senses(lp_sense_key(prolog_deref(prolog_arg(1, sn)),
                                      prolog_full_deref(prolog_arg(2, sn))));
    endfor;
enddefine;

define lp_mix_of(item) -> mx;
    lvars item, mx;
    lp_mixes_load();
    lp_mixes(item) -> mx;
enddefine;

define lp_sense_of(item, word) -> (en, ja);
    lvars item, word, sn, en, ja;
    (false, false) -> (en, ja);
    lp_mixes_load();
    lp_senses(lp_sense_key(item, word)) -> sn;
    returnunless(sn);
    (sn(1), sn(2)) -> (en, ja);
enddefine;

;;; WHICH SPELLING MEANS THIS.  The reading half of a merge, and the one
;;; question on the English pre-school rung that needs no audio at all.
;;;
;;; Shaped as `pick` and not as `type`, deliberately, and for the
;;; opposite reason to the Japanese branch below: typing is the stronger
;;; probe in general, but a learner asked to WRITE the word for 米 is
;;; being asked to spell from memory, which is a different skill and one
;;; this item has no claim on.  The confusion is a choice between two
;;; words that both exist, so the question is that choice.
;;;
;;; Both turnovers are here for the reason lp_pair_question argues at
;;; length.  Which side is asked follows how often the item has been
;;; asked, and which position the answer sits in follows lp_flip, so
;;; neither the word nor the key can be learned instead of the contrast.
define lp_mix_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, mx, said, other, en, ja;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    lp_mix_of(item) -> mx;
    returnunless(mx);
    if lp_asked(item) mod 2 == 0 then (mx(1), mx(2)) else (mx(2), mx(1))
    endif -> (said, other);
    lp_sense_of(item, said) -> (en, ja);
    ;;; THE MEANING IN THE LANGUAGE THE STUDENT READS.  This used to be
    ;;; `ja or en` whoever was asking, so `--l1 en` changed every other
    ;;; question and left this one -- the first thing the English
    ;;; pre-school rung asks -- printing 米 at somebody who cannot read
    ;;; it.  Each sense carries both; the other is the fallback.
    lvars mean = if lp_learner_lang() == "en" then en or ja
                 else ja or en endif;
    returnunless(mean);
    lp_flip + 1 -> lp_flip;
    if lp_flip mod 2 == 1 then
        ("pick", mean sys_>< '', ['1'], [% said, other %])
    else
        ("pick", mean sys_>< '', ['2'], [% other, said %])
    endif -> (shape, prompt, answer, options);
enddefine;

;;; A LISTENING QUESTION IS THE SAME ANSWER KEY WITH A DIFFERENT
;;; STIMULUS.  The reading question shows あ and wants `a`; the listening
;;; question plays あ and wants `a`.  Only the prompt changes, so the
;;; grading, the slip tolerance, the confusable diagnosis and the whole
;;; of lp_drill below it are reused rather than reimplemented -- and
;;; `vocabulary(50, hear)` means exactly "can you recognise these fifty
;;; words by ear", which is what that substitution measures.
;;;
;;; The prompt is the PATH to the sound, not a glyph.  Printing the glyph
;;; would hand over the answer, so a listening question has nothing to
;;; read, and a client that cannot play audio gets a shape it does not
;;; know and should refuse rather than render.
;;;
;;; Two conditions, both checked here so no caller can forget them:
;;;   - the audio must ALREADY BE CACHED.  lp_audio_path never runs a
;;;     model, because a student waiting on a model load mid-question is
;;;     a tutor that feels broken (--audio <level> is how it gets there).
;;;   - at the NORMAL rate.  A slowed voice is an easier exposure, and
;;;     for the geminate words it is a rhythm the language does not have
;;;     -- so it is a fine way to study and not a way to be measured.
;;; ------------------------------------------------- a number heard
;;; The four listening items of graph/ja/counting.pl -- numbers, times,
;;; dates, lengths -- are heard and never read: a number is played and
;;; typed.  Which one is the seed's choice from the part's set in count.p,
;;; taken only if its recording is on disk; the next seeds are tried when
;;; it is not, so a deploy still recording is a smaller pool and not a
;;; broken question.
define lp_count_hear_part(item) -> part;
    lvars item, c = lp_counts(item), part = false;
    if     c == "hear_numbers" then "numbers"
    elseif c == "hear_times"   then "times"
    elseif c == "hear_dates"   then "dates"
    elseif c == "hear_lengths" then "lengths"
    else false endif -> part;
enddefine;

;;; Recordings of numbers are named `count`, not by item: the text is
;;; the key, and さんぷん is one file whichever question says it.
lconstant COUNT_AUDIO = 'count';

define lp_count_hear_at(groups, seed) -> (shape, prompt, answer, options);
    lvars groups, seed, shape, prompt, answer, options, k, e, path, why;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnif(groups == []);
    for k from 0 to 80 do
        lp_count_hear_from(groups, seed + k * 11) -> e;
        lp_audio_path_of(COUNT_AUDIO, e(1), "ja", "normal") -> (path, why);
        unless why then
            ("listen", path, e(2), []) -> (shape, prompt, answer, options);
            return;
        endunless;
    endfor;
enddefine;

define lp_count_hear_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, part = lp_count_hear_part(item);
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnunless(part);
    lp_count_hear_at(lp_count_hear_set(part), lp_asked(item) * 7 + lp_item_salt(item))
        -> (shape, prompt, answer, options);
enddefine;

define lp_hear_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, path, why;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnunless(lp_can_hear());
    returnunless(member("hear", lp_channels(item)));
    ;;; A sound contrast has no written form of its own -- it is not a
    ;;; word -- so there is no reading question to swap the stimulus of.
    ;;; It is asked through the two words it keeps apart.
    ;;; A confusion is asked through its pair too -- the same two words,
    ;;; played instead of shown -- which is what the derived pair/3 in
    ;;; graph/en/items.pl is for.
    if lp_kind(item) == "sound" or lp_kind(item) == "confusion" then
        lp_pair_question(item) -> (shape, prompt, answer, options);
        return;
    endif;
    if lp_kind(item) == "counter" then
        lp_count_hear_question(item) -> (shape, prompt, answer, options);
        return;
    endif;
    lp_audio_path(item, "normal") -> (path, why);
    returnif(why);
    lp_question(item, lp_primary(item)) -> (shape, prompt, answer, options);
    if shape == "type" then "listen" -> shape;
    elseif shape == "pick" then "listen_pick" -> shape;
    else
        ;;; A counting probe is not made into a listening question here.
        ;;; "How many beats in what you just heard" is a real and useful
        ;;; question -- it is perception, not production, so it needs no
        ;;; microphone either -- but it is a different probe with a
        ;;; different answer, not this one with the glyph taken away.
        ("none", '', [], []) -> (shape, prompt, answer, options); return;
    endif;
    path -> prompt;
enddefine;

;;; ------------------------------------------------- the `see` question
;;; TOEIC Part 1: here is a photograph, which of these statements
;;; describes it.  Four options, exactly one true, and the answer is a
;;; POSITION -- so the answer never leaves, which is the rule the whole
;;; protocol is built on.
;;;
;;; And unlike a listening question, the stimulus does not contain the
;;; answer.  That is worth saying plainly, because it is the difference
;;; that lets a photograph be handed to a client at all: a `hear`
;;; question asks what did you hear, so naming the sound names the key,
;;; which is why client-side TTS can never serve one.  A picture names
;;; nothing.  Four sentences about it are still four sentences.
;;;
;;; Two preconditions, both checked here so no caller can forget them --
;;; the same bargain lp_hear_question strikes:
;;;   - the FILE must be on this disk.  Nothing is drawn on demand; a
;;;     photograph is forty seconds of generation and a human review, so
;;;     it is committed content and not a cache (docs/langpop-photographs.md).
;;;   - there must be a key and at least three checked distractors.  A
;;;     three-option Part 1 question is a different question with a
;;;     different guess rate, not this one short of an option.
define lp_see_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, path, d,
          yes = [], no = [], a, i, key, picks = [], pos, out = [];
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnunless(lp_can_see());
    returnunless(lp_kind(item) == "photo");
    lp_photo_file(item) -> path;
    returnunless(path and sys_file_exists(path));
    for d in lp_depicts(item) do
        if d(1) == "yes" then yes <> [% d(2) %] -> yes
        else no <> [% d(2) %] -> no
        endif;
    endfor;
    returnunless(yes /== [] and length(no) >= 3);
    ;;; Which true statement is the key, which three distractors stand
    ;;; beside it, and where the key sits all turn over with the ask
    ;;; count -- the idiom lp_pair_question argues at length.  Without
    ;;; the last of those the answer is always 1 and the student learns
    ;;; the position instead of the language.
    lp_asked(item) -> a;
    yes((a mod length(yes)) + 1) -> key;
    for i from 0 to 2 do
        picks <> [% no(((a + i) mod length(no)) + 1) %] -> picks;
    endfor;
    (a mod 4) + 1 -> pos;
    for i from 1 to 4 do
        if i == pos then out <> [% key %] -> out
        else out <> [% hd(picks) %] -> out; tl(picks) -> picks
        endif;
    endfor;
    ("look_pick", path, [% pos sys_>< '' %], out)
        -> (shape, prompt, answer, options);
enddefine;

;;; --------------------------------------------------- the other language
;;; Which language the STUDENT can already read.  Not lp_lang, which is
;;; what they are learning and therefore the one thing they cannot be
;;; assumed to follow.
;;;
;;; card.p has had this rule since the cards were drawn -- a loanword
;;; trap carries a Japanese gloss because the person reading it reads
;;; Japanese -- but it was spelled inside lp_card_gloss and so could not
;;; be used anywhere else.  It is needed anywhere else the moment a page
;;; carries words of its own: a study booklet for a Japanese speaker
;;; learning English, whose every heading was in English, is the same
;;; defect as asking a beginner a grammar question in vocabulary they do
;;; not have.
;;;
;;; IT LIVES HERE now, and not down with the sheets, because the
;;; QUESTIONS need it.  An English vocabulary item carries two glosses
;;; -- an English definition and a Japanese one -- and which of them is
;;; the answer depends entirely on who is being asked.  That was the bug
;;; this moved for: see lp_word_question.
;;;
;;; --l1 SETS IT.  Until now it was a two-way flip, which is right for
;;; the only two languages the graph holds and wrong the moment somebody
;;; who does not read Japanese wants to try the English ladder.  The flip
;;; stays as the default, so nothing that worked before moves.
vars lp_l1 = false;                     ;;; --l1, or false for the flip

define lp_learner_lang() -> l;
    lvars l = lp_l1 or (if lp_lang == "ja" then "en" else "ja" endif);
enddefine;

;;; Every gloss at one rung in one language, built once and kept.
;;; Order follows lp_items, which is the graph's order, so the walk below
;;; is deterministic and the tests repeat.
;;; MEASURED, not precautionary.  lp_word_question first scanned
;;; lp_items on every call, with lp_gloss_of -- a Prolog goal -- in the
;;; loop.  The plan asks lp_drillable of every item, so one session
;;; walked 1,117 English words x 7,565 items x one goal each, and the
;;; test suite stopped finishing inside two minutes.  That is the
;;; mistake this file's own --check header names: a lookup written as a
;;; goal and run once per item.  One scan per rung, kept in
;;; lp_glosspool (declared with the graph properties, which the reload
;;; block clears together), costs 7,565 goals in total.
define lp_gloss_pool(level, lang, l1) -> pool;
    lvars level, lang, l1, key, pool, i, g;
    consword(level sys_>< '' <> '/' <> (lang sys_>< '')
             <> '/' <> (l1 sys_>< '')) -> key;
    lp_glosspool(key) -> pool;
    returnif(pool);
    [] -> pool;
    for i in lp_items do
        nextunless(lp_kind(i) == "word");
        nextunless(lp_ilang(i) == lang);
        nextunless(lp_ilevel(i) == level);
        lp_gloss_of(i, l1) -> g;
        ;;; AS A STRING.  lp_gloss_of hands back a WORD, because that is
        ;;; what a Prolog quoted atom derefs to, and a word is interned
        ;;; -- right for an item id, wrong for a sentence that goes out
        ;;; over JSON and gets compared with `=`.  lp_depict learned
        ;;; this the same way one tranche ago.
        if g then pool <> [% g sys_>< '' %] -> pool endif;
    endfor;
    pool -> lp_glosspool(key);
enddefine;

;;; ------------------------------------------------- an english word asked
;;; WHAT DOES THIS WORD MEAN, and the bug that was in it.
;;;
;;; An English item carries two glosses -- gloss(e_people, en, 'persons,
;;; in general') and gloss(e_people, ja, '人々') -- and this branch used
;;; to put both on the screen as the two options, with the English one
;;; always the key:
;;;
;;;     people
;;;       1) persons, in general          <- keyed correct
;;;       2) 人々                          <- keyed wrong
;;;
;;; 人々 is what `people` means.  The student was asked to choose between
;;; two correct answers and marked wrong for the Japanese one.  Worse,
;;; the key was always the option that was not in their own script, so a
;;; Japanese reader scored 100% over all 1,105 vocabulary words without
;;; reading a word of English -- which is what exit(en, a1,
;;; vocabulary(500, read), 0.80, _) was measuring.
;;;
;;; The shape was right for the twelve loanword traps it was written for,
;;; because there the katakana reading IS the error under test: `outlet`
;;; against コンセント is a real question with one right answer.  It was
;;; then inherited by eleven hundred words where that premise does not
;;; hold.  So the traps keep it, selected on their source, and everything
;;; else gets the question it should always have had: the gloss in the
;;; language the student reads, against the glosses of OTHER WORDS in
;;; that same language.
;;;
;;; Distractors come from the item's own rung, not the student's level.
;;; Pedagogically that is the right bound -- nobody should be made to
;;; rule out vocabulary they have not met -- and it also keeps the
;;; question stable under placement, which probes a level that is not
;;; lp_level.
;;; ------------------------------------------------------ a phrase asked
;;; HERE IS A SENTENCE; WHICH OF THESE DOES IT SAY.  The question a
;;; traveller is actually put: a sign, or a clerk, and four things it
;;; might mean.  Picked and not typed, because the answer is a meaning
;;; and there is no one spelling of a meaning.
;;;
;;; The distractors are the other phrases of the same language, all of
;;; them and not one rung's worth: there are forty, and a pool cut by
;;; situation would ask "which of these four things about a train".
;;; Position and distractors turn over with the ask count, as
;;; lp_word_question argues.
;;; A number that belongs to the item and to nothing else about the
;;; sitting.  The ask count alone starts every item at nought, and a
;;; position chosen by `count mod 4` then puts the key FIRST the first
;;; time anything is asked: a student who always typed 1 was right about
;;; every new word and every new phrase.  Found by sitting a travel
;;; session, not by a test.
define lp_item_salt(item) -> n;
    lvars item, n = 0, i, s = item sys_>< '';
    for i from 1 to length(s) do (n * 31 + s(i)) mod 9973 -> n endfor;
enddefine;

;;; WHICH WAY A PHRASE IS ASKED.  `understand` (false) shows the sentence
;;; and asks what it means: the clerk, the sign.  `say` (true) shows the
;;; meaning and asks for the sentence: what a traveller has to produce,
;;; and the half that Japanese speakers report freezing on -- they
;;; understand the sentence once it is in front of them and cannot find
;;; it when it is needed.  Set by the phrase round, never by the ladder,
;;; so the ladder's questions are what they always were.
;;;
;;; `reply` (the word "reply") is the third, and the nearest to the
;;; street: what somebody else says is shown, in their language and with
;;; no translation, and the student picks what to say back.  Nobody is
;;; handed the meaning of what they want to say before they say it; they
;;; are handed a clerk who has just asked 'Cash or card?' and is
;;; waiting.  Only a phrase the graph gives a cue to (reply/2) can be
;;; asked this way.
vars lp_phrase_say = false;

;;; What the phrase is asked as an answer TO, this time: its cues taken
;;; in turn with the ask count.  False if it answers nothing.
define lp_reply_cue(item) -> cue;
    lvars item, cue = false, cues = lp_cues(item);
    unless cues == [] then
        cues((lp_asked(item) mod length(cues)) + 1) -> cue;
    endunless;
enddefine;

;;; The replies that would be WRONG after `cue`: every reply of the
;;; language but the ones the graph declares for it.  All of the declared
;;; ones are left out and not only the key, or 'Card, please.' could be
;;; marked wrong beside 'Cash, please.'.
define lp_reply_pool(cue, lang) -> pool;
    lvars cue, lang, pool, i, t, fits = lp_replies(cue);
    [% for i in lp_items do
           nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lang
                      and lp_phrase_goals(i) == lp_phrase_goals(cue));
           nextif(lp_cues(i) == [] or member(i, fits));
           lp_any_form(i) -> t;
           if t and t /== i then t sys_>< '' endif;
       endfor %] -> pool;
enddefine;

;;; The sentences themselves, as the pool a `say` question draws its three
;;; wrong options from.  Keyed apart from the gloss pools.  One goal's
;;; phrases only: a trip's ありがとうございます and work's
;;; まことにありがとうございます are both a thank you, and side by side
;;; one of two right answers would be marked wrong.
define lp_phrase_text_pool(lang, goal) -> pool;
    lvars lang, goal, pool, i, t,
          key = consword('phrasetext/' <> (lang sys_>< '') <> '/' <> (goal sys_>< ''));
    lp_glosspool(key) -> pool;
    returnif(pool);
    [% for i in lp_items do
           nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lang
                      and lp_phrase_goals(i) == goal);
           lp_any_form(i) -> t;
           if t and t /== i then t sys_>< '' endif;
       endfor %] -> pool;
    pool -> lp_glosspool(key);
enddefine;

define lp_phrase_pool(lang, l1, goal) -> pool;
    lvars lang, l1, goal, pool, i, g,
          key = consword('phrase/' <> (lang sys_>< '') <> '/' <> (l1 sys_>< '')
                         <> '/' <> (goal sys_>< ''));
    lp_glosspool(key) -> pool;
    returnif(pool);
    [% for i in lp_items do
           nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lang
                      and lp_phrase_goals(i) == goal);
           lp_gloss_of(i, l1) -> g;
           if g then g sys_>< '' endif;
       endfor %] -> pool;
    pool -> lp_glosspool(key);
enddefine;

define lp_phrase_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, text, l1, key, g,
          pool, picks = [], a, at, pos, i, out = [], cue;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    lp_any_form(item) -> text;
    returnunless(text and text /== item);
    ;;; The language of the reader, taken from the ITEM: an English
    ;;; phrase is glossed for somebody who reads Japanese whatever
    ;;; lp_lang happens to be.  --l1 wins where the graph can pay for it.
    lp_l1 or (if lp_ilang(item) == "ja" then "en" else "ja" endif) -> l1;
    unless lp_gloss_of(item, l1) then
        if lp_ilang(item) == "ja" then "en" else "ja" endif -> l1;
    endunless;
    lp_gloss_of(item, l1) -> key;
    returnunless(key);
    key sys_>< '' -> key;
    ;;; Saying it: the meaning is what is shown, the sentence is the key,
    ;;; and the other sentences are the other options.
    if lp_phrase_say == "reply" then
        ;;; Answering: what was said is shown, the sentence is the key,
        ;;; and the other options are replies to something else.
        lp_reply_cue(item) -> cue;
        returnunless(cue and lp_any_form(cue) and lp_any_form(cue) /== cue);
        text sys_>< '' -> key;
        lp_any_form(cue) sys_>< '' -> text;
        lp_reply_pool(cue, lp_ilang(item)) -> pool;
    elseif lp_phrase_say then
        text sys_>< '' -> a;
        key -> text;
        a -> key;
        lp_phrase_text_pool(lp_ilang(item), lp_phrase_goals(item)) -> pool;
    else
        lp_phrase_pool(lp_ilang(item), l1, lp_phrase_goals(item)) -> pool;
    endif;
    ;;; nor one that would do as well: see near_phrase/2
    [% key, for i in lp_nears(item) do
           if lp_phrase_say then lp_any_form(i) else lp_gloss_of(i, l1) endif
               sys_>< ''
       endfor %] -> a;
    [% for g in pool do unless member(g, a) then g endunless endfor %] -> pool;
    returnif(length(pool) < 3);
    lp_asked(item) -> a;
    ;;; Salted by the item as well as the count, or every phrase asked
    ;;; for the first time would stand beside the same three others; and
    ;;; eleven apart, or the three would be neighbours in the file --
    ;;; three things about a hotel beside one about a train.
    (a * 7 + lp_item_salt(item)) mod length(pool) -> at;
    until length(picks) >= 3 do
        pool((at mod length(pool)) + 1) -> g;
        unless member(g, picks) then
            picks <> [^g] -> picks; at + 10 -> at;
        endunless;
        at + 1 -> at;
    enduntil;
    ((a + lp_item_salt(item)) mod 4) + 1 -> pos;
    for i from 1 to 4 do
        if i == pos then out <> [^key] -> out
        else out <> [% hd(picks) %] -> out; tl(picks) -> picks
        endif;
    endfor;
    ("pick", text sys_>< '', [% pos sys_>< '' %], out)
        -> (shape, prompt, answer, options);
enddefine;

;;; The right and wrong meaning of a trap for a reader of `lang`, or
;;; false and false if the graph has none in that language.
define lp_trap_pick(item, lang) -> (right, wrong);
    lvars item, lang, right = false, wrong = false, t, p;
    unless lp_trap_picks then
        newproperty([], 32, [], "perm") -> lp_trap_picks;
        for t in lp_ask("trap_picks", 0) do
            prolog_deref(prolog_arg(1, t)) -> p;
            [% prolog_deref(prolog_arg(2, t)),
               prolog_full_deref(prolog_arg(3, t)) sys_>< '',
               prolog_full_deref(prolog_arg(4, t)) sys_>< '' %]
                :: lp_trap_picks(p) -> lp_trap_picks(p);
        endfor;
    endunless;
    for t in lp_trap_picks(item) do
        if hd(t) == lang then t(2) -> right; t(3) -> wrong; return endif;
    endfor;
enddefine;

define lp_word_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, word, l1, key, en, ja,
          i, g, pool = [], picks = [], a, pos, out = [], want, at;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    lp_form_of(item, "latin") -> word;
    returnunless(word);
    word sys_>< '' -> word;

    ;;; A TRAP IS ITS RIGHT MEANING AGAINST THE FALSE FRIEND'S, both in
    ;;; the language the student reads (trap_pick/4 in graph/en/items.pl
    ;;; says why it is not its two glosses any more).  It keeps lp_flip,
    ;;; so the key is not always in the same place.
    if lp_term_str(lp_isrc(item)) = 'own(loanword_trap)' then
        lp_trap_pick(item, lp_learner_lang()) -> (en, ja);
        returnunless(en and ja);
        lp_flip + 1 -> lp_flip;
        if lp_flip mod 2 == 1 then
            ("pick", word, ['1'], [^en ^ja])
        else
            ("pick", word, ['2'], [^ja ^en])
        endif -> (shape, prompt, answer, options);
        return;
    endif;

    lp_learner_lang() -> l1;
    lp_gloss_of(item, l1) -> key;
    ;;; No gloss in the student's language is not a reason to ask a
    ;;; broken question: fall back to the item's own language, which is
    ;;; a harder question but not a broken one.
    unless key then lp_gloss_of(item, lp_ilang(item)) -> key endunless;
    returnunless(key);
    key sys_>< '' -> key;

    lp_gloss_pool(lp_ilevel(item), lp_ilang(item), l1) -> pool;
    ;;; The item's own gloss is in the pool -- it is a word at this rung
    ;;; like any other -- so it comes out here rather than the pool being
    ;;; rebuilt per item, which would put the scan back.
    [% for g in pool do unless g = key then g endunless endfor %] -> pool;
    returnif(pool == []);

    ;;; Three distractors where the rung can pay for them, fewer where it
    ;;; cannot -- a two-option question is a worse question than a
    ;;; four-option one, and both are better than none.  Walking forward
    ;;; from the ask count rather than striding by a constant is what
    ;;; keeps the three DISTINCT: a stride can land twice on the same
    ;;; gloss and make a four-option question a three.
    min(3, length(pool)) -> want;
    lp_asked(item) -> a;
    (a mod length(pool)) -> at;
    until length(picks) >= want do
        pool((at mod length(pool)) + 1) -> g;
        unless member(g, picks) then picks <> [^g] -> picks endunless;
        at + 1 -> at;
    enduntil;

    ((a + lp_item_salt(item)) mod (want + 1)) + 1 -> pos;   ;;; see lp_item_salt
    for i from 1 to want + 1 do
        if i == pos then out <> [^key] -> out
        else out <> [% hd(picks) %] -> out; tl(picks) -> picks
        endif;
    endfor;
    ("pick", word, [% pos sys_>< '' %], out)
        -> (shape, prompt, answer, options);
enddefine;

;;; ------------------------------------------------------ a counter asked
;;; 3分 is shown and its reading is one of four; the other three are the
;;; mistakes count.p expects (さんふん, the plain number plus the
;;; counter, the date for the length).  Which number is the seed's
;;; choice: the ask count and the item's salt, like a phrase, so the
;;; question is the same each time it is worked out until it is asked.
;;;
;;; THE DATE AND THE LENGTH ARE BOTH WRITTEN 日, and 1日 is ついたち as
;;; one and いちにち as the other.  So the prompt says which: 📅 for a
;;; date, ⏳ for a length.  A symbol, because the student reads it
;;; before any Japanese and in any language.
;;;
;;; The calendar item asks a date sum instead: today in numbers, a day
;;; in words (さらいしゅうの きんようび), the day of the month typed.
;;; THE RIGHT POLITENESS (graph/ja/business.pl).  Who is spoken to is
;;; said and the wording is chosen.  The n-th question of the item, with
;;; its key at a place the seed decides.
define lp_manner_question_at(item, n, seed) -> (shape, prompt, answer, options);
    lvars item, n, seed, shape, prompt, answer, options,
          asks = lp_manner_asks(item), q, wrong, pos, i, out = [];
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnif(asks == []);
    asks((n mod length(asks)) + 1) -> q;
    q(3) -> wrong;
    (seed mod (length(wrong) + 1)) + 1 -> pos;
    for i from 1 to length(wrong) + 1 do
        if i == pos then out <> [% q(2) %] -> out
        else out <> [% hd(wrong) %] -> out; tl(wrong) -> wrong
        endif;
    endfor;
    ("pick", q(1), [% pos sys_>< '' %], out)
        -> (shape, prompt, answer, options);
enddefine;

;;; Each of its questions in turn, and the key moved on by one more each
;;; time they have all been asked.
define lp_manner_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, a = lp_asked(item),
          n = max(1, length(lp_manner_asks(item)));
    lp_manner_question_at(item, a, a + a div n + lp_item_salt(item))
        -> (shape, prompt, answer, options);
enddefine;

;;; The sets there are, in file order, and how many questions each has.
define lp_manner_sets() -> sets;
    lvars sets = [], i;
    for i in lp_items do
        nextunless(lp_kind(i) == "manner" and lp_ilang(i) == lp_lang);
        unless member(lp_situs(i), sets) then
            sets <> [% lp_situs(i) %] -> sets
        endunless;
    endfor;
enddefine;

define lp_manner_size(set) -> n;
    lvars set, n = 0, i;
    for i in lp_items do
        if lp_kind(i) == "manner" and lp_situs(i) == set then
            n + length(lp_manner_asks(i)) -> n
        endif
    endfor;
enddefine;

;;; A round of one set, drawn without repeats: the questions of
;;; numbers by topic (lp_count_round), in the same shape.
define lp_manner_round(set, size, seed) -> out;
    lvars set, size, seed, out = [], all, i, n, q, shape, prompt, answer, options;
    [% for i in lp_items do
           nextunless(lp_kind(i) == "manner" and lp_situs(i) == set);
           for n from 0 to length(lp_manner_asks(i)) - 1 do {% i, n %} endfor;
       endfor %] -> all;
    until all == [] or length(out) >= size do
        (seed * 7919 + 104729) mod 1000003 -> seed;
        all((seed mod length(all)) + 1) -> q;
        delete(q, all, nonop ==) -> all;
        lp_manner_question_at(q(1), q(2), seed div 64)
            -> (shape, prompt, answer, options);
        out <> [% {% q(1), "read", shape, prompt, answer, options %} %] -> out;
    enduntil;
enddefine;

define lp_count_question_at(c, seed) -> (shape, prompt, answer, options);
    lvars c, seed, shape, prompt, answer, options,
          n, key, wrong, pos, i, out = [], want;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    if c == "calendar" then
        lvars ans;
        lp_count_calendar(seed) -> (prompt, ans, );
        ("type", prompt, ans, []) -> (shape, prompt, answer, options);
        return;
    endif;
    returnunless(lp_count_known(c));
    lp_count_pick_seed(c, seed) -> n;
    lp_count_read(n, c) -> key;
    lp_count_wrong(n, c) -> wrong;
    returnif(wrong == []);
    min(3, length(wrong)) -> want;
    ((seed div 2) mod (want + 1)) + 1 -> pos;
    for i from 1 to want + 1 do
        if i == pos then out <> [^key] -> out
        else out <> [% hd(wrong) %] -> out; tl(wrong) -> wrong
        endif;
    endfor;
    lp_count_show(n, c) -> prompt;
    if c == "nichi" then '📅 ' <> prompt -> prompt
    elseif c == "nichi_days" then '⏳ ' <> prompt -> prompt
    endif;
    ("pick", prompt, [% pos sys_>< '' %], out)
        -> (shape, prompt, answer, options);
enddefine;

define lp_count_question(item) -> (shape, prompt, answer, options);
    lvars item, shape, prompt, answer, options, c = lp_counts(item);
    ("none", '', [], []) -> (shape, prompt, answer, options);
    returnunless(c);
    lp_count_question_at(c, lp_asked(item) * 7 + lp_item_salt(item))
        -> (shape, prompt, answer, options);
enddefine;

;;; A number's reading in romaji, for somebody who cannot read kana yet.
;;; An apostrophe where ん meets a vowel: さんえん is san'en, not sa-nen.
define lp_count_romaji(kana) -> out;
    lvars kana, out = '', v, i, piece;
    returnunless(isstring(kana))(false -> out);
    for v in ['あ' 'い' 'う' 'え' 'お' 'や' 'ゆ' 'よ'] do
        lp_subst(kana, 'ん' <> v, 'ん|' <> v) -> kana
    endfor;
    until kana = '' do
        if locchar(`|`, 1, kana) ->> i then
            (substring(1, i - 1, kana), allbutfirst(i, kana)) -> (piece, kana)
        else (kana, '') -> (piece, kana) endif;
        lp_romaji(piece) -> piece;
        returnunless(piece)(false -> out);
        if out = '' then piece else out <> '\'' <> piece endif -> out;
    enduntil;
enddefine;

;;; A NUMBERS ROUND: up to n different questions on a topic, read or
;;; heard, as {item channel shape prompt answer options}.  Made all at
;;; once, so that no two are the same and asking again is the same
;;; question.  Fewer than n where fewer are recorded, [] where none is.
define lp_count_round(topic, hear, n, seed) -> out;
    lvars topic, hear, n, seed, out = [], seen = [], k, c, i, cs, item,
          part, groups, shape, prompt, answer, options;
    lp_count_topic_reads(topic) -> cs;
    lp_count_topic_hears(topic) -> (part, groups);
    returnif(cs == [] or (hear and not(part)));
    for k from 0 to n * 12 do
        quitif(length(out) >= n);
        if hear then
            lp_count_hear_at(groups, seed + k) -> (shape, prompt, answer, options);
            "hear_" <> part -> c;
        else
            cs((k mod length(cs)) + 1) -> c;
            lp_count_question_at(c, seed + k * 7 + k div length(cs))
                -> (shape, prompt, answer, options);
        endif;
        nextif(shape == "none" or member(prompt, seen));
        false -> item;
        for i in lp_items do
            if lp_counts(i) == c then i -> item; quitloop endif
        endfor;
        nextunless(item);
        prompt :: seen -> seen;
        out <> [% {% item, if hear then "hear" else "read" endif,
                     shape, prompt, answer, options %} %] -> out;
    endfor;
enddefine;

;;; The reading to say once a counter question is answered: the right
;;; choice, or for a date sum the day in kana (the first answer that is
;;; not digits).  false for anything that is not a counter.
;;; For a number HEARD the prompt is the recording, and what it said is
;;; in the sidecar written beside it (audio.p): shown after the answer,
;;; never sent with the question, where it would be the answer in kana.
define lp_count_said(item, shape, answer, options, prompt) -> s;
    lvars item, shape, answer, options, prompt, s = false, a, n, side;
    ;;; the wording that fitted: a manner item has several
    if lp_kind(item) == "manner" and shape == "pick" and answer /== [] then
        options(strnumber(hd(answer))) -> s; return
    endif;
    returnunless(lp_kind(item) == "counter" and answer /== []);
    if shape == "listen" then
        returnunless(isstring(prompt) and datalength(prompt) > 4);
        lp_read_file(substring(1, datalength(prompt) - 4, prompt) <> '.json')
            -> side;
        returnunless(side);
        json_parse(side) -> side;
        side('text') -> s;
        unless isstring(s) then false -> s endunless;
    elseif shape == "pick" then
        strnumber(hd(answer)) -> n;
        if n and n >= 1 and n <= length(options) then options(n) -> s endif;
    else
        for a in answer do
            if isstring(a) and not(strnumber(a)) and datalength(a) > 0
            and a(1) == 16:E3 and a(2) /== 16:80 and a(2) /== 16:BC then
                a -> s; return
            endif;
        endfor;
    endif;
enddefine;

define lp_question(item, ch) -> (shape, prompt, answer, options);
    lvars item, ch, k = lp_kind(item), r, en, ja, glyph, kanji, reads;
    ("none", '', [], []) -> (shape, prompt, answer, options);
    if ch == "hear" then
        lp_hear_question(item) -> (shape, prompt, answer, options);
        return;
    elseif ch == "see" then
        lp_see_question(item) -> (shape, prompt, answer, options);
        return;
    endif;
    lp_form_of(item, "romaji") -> r;
    lp_form_of(item, "kanji") -> kanji;
    if (k == "grapheme" or k == "word") and r then
        ;;; A base kana or a starter word: the glyph is the prompt and the
        ;;; hand-written romaji is the answer, exactly one spelling.
        ;;;
        ;;; Deliberately strict, and deliberately different from the
        ;;; branch below.  がっこう at pre-school is a reading-the-kana
        ;;; exercise, so "gakko" has skipped the う and is wrong; the same
        ;;; word met as 学校 at N5 is a reading-the-kanji exercise, where
        ;;; the length of the vowel is not what is being asked and gakko
        ;;; answers the question.  Two skills, two strictnesses.
        ;;;
        ;;; One upgrade, earned and not declared: a starter word may
        ;;; carry the spelling the corpus uses (starter_kanji/2 -- 行く
        ;;; for w_iku), and once every character in it is mastered the
        ;;; prompt becomes that spelling.  Reading 行く needs the word
        ;;; AND the character, which are two facts the graph holds
        ;;; separately, so the conjunction is asked here rather than a
        ;;; prerequisite edge bent (requires_from_above forbids it,
        ;;; correctly).  Until then -- and always, without the imported
        ;;; kanji -- the kana question stands, and nobody is asked to
        ;;; read a character they have not met.
        lvars sk = lp_skanjis(item), hira = lp_form_of(item, "hiragana");
        if k == "word" and sk and hira and lp_kanji_ready(sk) then
            ("type", sk sys_>< '',
             [% hira sys_>< '', lp_lower(r sys_>< '') %], [])
                -> (shape, prompt, answer, options);
        else
            lp_any_form(item) -> glyph;
            ("type", glyph sys_>< '', [% lp_lower(r sys_>< '') %], [])
                -> (shape, prompt, answer, options);
        endif;
    elseif (k == "grapheme" or k == "word") and lp_ilang(item) == "ja"
    and kanji then
        ;;; An imported kanji or N5 word.  form(_, kanji, '山') together
        ;;; with form(_, hiragana, 'やま') already IS a probe -- prompt one
        ;;; and answer the other -- and this branch is the whole of what
        ;;; was missing: without it all 251 imported Japanese items
        ;;; returned "none" and the tutor said nothing could be checked
        ;;; by typing.
        ;;;
        ;;; Not multiple choice, even though the confusable pairs would
        ;;; make good distractors: typing is a stronger probe than
        ;;; picking, there is no one-in-four guess in it, and accepting
        ;;; romaji means no Japanese input method is needed -- which is
        ;;; exactly the bargain the pre-school kana probe already strikes.
        lp_readings(item) -> reads;
        unless reads == [] then
            ("type", kanji sys_>< '', reads, [])
                -> (shape, prompt, answer, options);
        endunless;
    elseif k == "word" and lp_ilang(item) == "ja"
    and lp_form_of(item, "katakana") then
        ;;; A LOANWORD, written in katakana and in nothing else.  It has
        ;;; no kanji -- see import.p's imp_rare_kanji, which is why 珈琲
        ;;; is not offered as the spelling of コーヒー -- and no
        ;;; hand-written romaji, so neither branch above finds a probe,
        ;;; and 50 of the N5 words sat unaskable.
        ;;;
        ;;; The katakana IS the exercise.  Reading コーヒー as koohii is
        ;;; what the katakana half of pre-school teaches and what a
        ;;; learner has to do with a loanword they half-recognise: the
        ;;; long vowel, the ー and the small ッ are exactly where it goes
        ;;; wrong, and テレビ is not television until it is read.
        ;;;
        ;;; The answer is built here rather than taken from lp_readings,
        ;;; which would put the katakana itself at the head of the list --
        ;;; and a question whose answer is its own prompt asks nothing.
        ;;; So the romaji comes first and the kana folded to hiragana
        ;;; second.  The order matters because hd(answer) is what the
        ;;; tutor says when the student is wrong: こーひー is not a
        ;;; spelling of anything, though it is accepted, since a learner
        ;;; who types the reading in the other syllabary has read the
        ;;; word.
        lvars kata = lp_form_of(item, "katakana") sys_>< '', keep = [], x;
        for x in lp_romaji_variants(kata) do
            lp_push_str(keep, x) -> keep;
        endfor;
        lp_push_str(keep, lp_kata_to_hira(kata)) -> keep;
        unless keep == [] then
            ("type", kata, keep, []) -> (shape, prompt, answer, options);
        endunless;
    elseif k == "skill" and lp_probe_of(item) then
        ;;; "How many beats is this?", or "how many syllables?"  The
        ;;; material comes from the graph and the answer is counted from
        ;;; the forms, so neither is written down anywhere and a bigger
        ;;; graph is a bigger question bank for free.
        lvars m = lp_mora_item(item), mp, ma;
        if m then
            lp_probe_ask(item, m) -> (mp, ma);
            if mp then
                ("count", mp, [% ma sys_>< '' %], [])
                    -> (shape, prompt, answer, options);
            endif;
        endif;
    elseif k == "confusion" then
        lp_mix_question(item) -> (shape, prompt, answer, options);
    elseif k == "word" and lp_ilang(item) == "en" then
        lp_word_question(item) -> (shape, prompt, answer, options);
    elseif k == "phrase" then
        lp_phrase_question(item) -> (shape, prompt, answer, options);
    elseif k == "manner" then
        lp_manner_question(item) -> (shape, prompt, answer, options);
    elseif k == "counter" then
        lp_count_question(item) -> (shape, prompt, answer, options);
    endif;
enddefine;

define lp_drillable_on(item, ch);
    lvars item, ch, shape;
    lp_question(item, ch) -> (shape, , , );
    shape /== "none"
enddefine;

;;; On its GATE channel, which is what the plan and the gate ask about.
define lp_drillable(item);
    lvars item;
    lp_drillable_on(item, lp_primary(item))
enddefine;

;;; The confusable that the student probably meant.  This is why the
;;; graph records pairs: a wrong answer is diagnosable, not just wrong.
;;; Which confusable partner the student reached for, if any.
;;;
;;; Any of the partner's forms, not only its romaji.  The answer space is
;;; romaji at pre-school, so comparing romaji alone was enough there --
;;; but a student who types お for あ has made exactly the confusion the
;;; pair records, and got told "Not yet" as though they had typed
;;; nonsense.  It matters more above pre-school, where a reading may be
;;; answered in kana.
define lp_mistook(item, typed) -> other;
    lvars item, typed, p, sc, f;
    false -> other;
    for p in lp_confs(item) do
        for sc in [romaji hiragana katakana kanji latin] do
            lp_form_of(hd(p), sc) -> f;
            if f and lp_lower(f sys_>< '') = typed then
                hd(p) -> other; return
            endif;
        endfor;
    endfor;
enddefine;

;;; ------------------------------------------------------ putting it off
;;; A question a student does not want to answer now is not a question
;;; they got wrong, and it should come back.  Two routes lead here:
;;;
;;;   later    typed at a question -- they decline it, nothing is recorded
;;;   :oops    the last answer was an input accident -- it is undone
;;;
;;; and both end in the same place: the item goes back in the queue and
;;; is asked again THIS session, after other questions have intervened.
;;;
;;; The gap is the point, and it is what makes :oops count.  :oops is
;;; used after the tutor has already said what the answer was, so asking
;;; again immediately would measure the echo rather than the memory --
;;; it would hand a free correct answer to anything got wrong.  Three
;;; questions is not spaced repetition, but it is enough that the answer
;;; has to be recalled rather than read back off the screen.
;;;
;;; Distinct from the empty line, which is NOT this.  Pressing enter is
;;; "I do not know": a real answer, and the most informative one a
;;; beginner gives.  It is recorded, it counts in the denominator of
;;; every criterion, and it is what stops a placement descent.  A
;;; service with one pass button has to guess which of the two a student
;;; meant; langpop has four outcomes and can afford to keep them apart.
lconstant REQUEUE_GAP = 3, LATER_MAX = 2;

vars lp_pending = [],                   ;;; [{item not_before channel} ...]
     lp_asked_n = 0,                    ;;; questions actually recorded
     lp_later_n = 0,                    ;;; questions put off, this session
     lp_laters = newproperty([], 32, 0, "perm"),
     lp_recent = [];                    ;;; the last few items answered, newest first

;;; Placement does not offer it.  A freeze is the signal the descent runs
;;; on, so a student who could defer every hard question would never be
;;; placed -- and "press enter, that is an answer" is the right thing to
;;; say there anyway.
vars lp_allow_later = true;

define lp_queue_reset();
    [] -> lp_pending; 0 -> lp_asked_n; 0 -> lp_later_n; [] -> lp_recent;
    clearproperty(lp_laters);
enddefine;

;;; ------------------------------------------------------ the sitting clock
;;; HOW LONG HAVE I BEEN HERE, which is a different question from how
;;; long an answer took and is kept apart from it on purpose.  Answer
;;; latency is evidence: it is recorded against the item, it decides
;;; whether a rung's speed criterion is met, and lp_record is the only
;;; thing allowed to write it.  This measures the sitting, is written
;;; nowhere, and nobody is graded on it.
;;;
;;; It was in client.p first and only, because the request was for a
;;; timer in the client -- and `:time` typed into this front end came
;;; back "I do not know", which is where a student would meet it.  The
;;; two copies are deliberate in the other direction: client.p may know
;;; the protocol and nothing else about the tutor, so it cannot call
;;; lp_now_ms and carries its own clock, as it carries its own yes().
vars lp_sit_t0 = false,        ;;; when this sitting started, in ms
     lp_sit_said = false;      ;;; the sitting-length nudge, fired once

;;; Wall clock since the sitting opened, less the time nobody was at
;;; the keyboard.  Never below zero: the arithmetic cannot go there, but
;;; a displayed clock that counts backwards would be the kind of thing a
;;; student reports and nobody can reproduce.
define lp_sit_ms() -> ms;
    lvars ms;
    if lp_sit_t0 then max(0, lp_now_ms() - lp_sit_t0 - lp_idle_ms)
    else 0 endif -> ms;
enddefine;

;;; m:ss while a sitting is a sitting, h mm once it stops being one.
;;; The zero pad is not decoration: 9:5 reads as nine minutes five
;;; seconds to nobody.
define lp_sit_clock(ms) -> s;
    lvars ms, s, secs = ms div 1000, m, r;
    secs div 60 -> m; secs rem 60 -> r;
    if m >= 60 then
        sprintf('%ph%p%pm', [% m div 60,
                               if m rem 60 < 10 then '0' else '' endif,
                               m rem 60 %]) -> s;
    else
        sprintf('%p:%p%p', [% m, if r < 10 then '0' else '' endif, r %]) -> s;
    endif;
enddefine;

;;; The sitting length this student has been asked for, or false.  Read
;;; from lp_schedule_advice rather than remembered from :status -- the
;;; client has to wait to be told, this front end is the engine and can
;;; just ask.  No advice means the student is keeping up, and a tutor
;;; with nothing to say should say nothing.
define lp_sit_goal() -> mins;
    lvars mins = false, adv = lp_schedule_advice();
    if adv then adv(3) -> mins endif;
enddefine;

;;; Having asked somebody for twenty minutes, notice the twentieth.
;;; Once: a student told this on every answer afterwards is being
;;; nagged, and is being told something they were just told.
define lp_sit_check();
    lvars g;
    returnif(lp_sit_said or lp_sit_t0 == false);
    lp_sit_goal() -> g;
    returnunless(g and lp_sit_ms() >= g * 60000);
    true -> lp_sit_said;
    printf('\n  (%p minutes -- that is the sitting I asked you for.'
           <> '  Stopping here is fine; so is carrying on.)\n', [% g %]);
enddefine;

define lp_sit_show();
    lvars ms = lp_sit_ms(), g = lp_sit_goal();
    unless lp_sit_t0 then printf('  No sitting open.\n'); return endunless;
    printf('\n  %p at the keyboard, %p question(s) answered',
           [% lp_sit_clock(ms), lp_asked_n %]);
    if lp_later_n > 0 then
        printf(', %p put off', [% lp_later_n %]);
    endif;
    printf('\n');
    ;;; Said, rather than silently subtracted.  A clock that reads lower
    ;;; than the wall clock the student can see on their own wall needs
    ;;; to account for the difference, or it is just wrong.
    if lp_idle_ms >= 60000 then
        printf('    (%p of it away from the keyboard, not counted)\n',
               [% lp_sit_clock(lp_idle_ms) %]);
    endif;
    ;;; Seconds a question is not a score and goes nowhere; it is the
    ;;; number that tells a student the sitting went on reading the
    ;;; screen rather than answering it.  Half a minute before it says
    ;;; anything, because a pace over two questions is not a pace and
    ;;; "about 1 seconds" reads like a broken clock.
    if lp_asked_n > 0 and ms >= 30000 then
        printf('    about %p seconds a question\n',
               [% round(ms / (lp_asked_n * 1000)) %]);
    endif;
    if g then
        if ms >= g * 60000 then
            printf('    the sitting I asked for was %p minutes; done\n',
                   [% g %]);
        else
            printf('    %p minutes was the sitting I asked for; %p to go\n',
                   [% g, lp_sit_clock(g * 60000 - ms) %]);
        endif;
    endif;
enddefine;

define lp_unqueue(item);
    lvars item, p;
    [% for p in lp_pending do unless p(1) == item then p endunless endfor %]
        -> lp_pending;
enddefine;

;;; The queue remembers the CHANNEL, because a listening question put off
;;; must come back as a listening question.  Without it the deferred
;;; item returned as a reading question -- not wrong data, but the hear
;;; belief the student was being asked about would never move, so the
;;; criterion they were working on would stand still.
define lp_requeue_on(item, ch);
    lvars item, ch;
    lp_unqueue(item);                   ;;; one copy, the later gap wins
    lp_pending <> [{% item, lp_asked_n + REQUEUE_GAP, ch %}] -> lp_pending;
enddefine;

define lp_requeue(item);
    lvars item;
    lp_requeue_on(item, lp_primary(item));
enddefine;

;;; Which channel this one is waiting on.  Primary when it is not
;;; waiting at all, so a caller need not ask twice.
define lp_due_ch(item) -> ch;
    lvars item, p, ch = lp_primary(item);
    for p in lp_pending do
        if p(1) == item then p(3) -> ch; return endif;
    endfor;
enddefine;

;;; Is this one waiting, and not yet due?
;;;
;;; lp_choose has to know.  Without this the deferral achieved nothing:
;;; the item put off had the lowest belief of anything ready, which is
;;; exactly what lp_choose picks, so it came straight back as the very
;;; next question -- and so did one taken back with :oops, which is the
;;; free correct answer the gap exists to prevent.  Found by running it,
;;; which is the only way that one shows.
define lp_deferred(item) -> yes;
    lvars item, p, yes = false;
    for p in lp_pending do
        if p(1) == item then p(2) > lp_asked_n -> yes; return endif;
    endfor;
enddefine;

;;; The item that has waited longest among those whose gap has elapsed.
define lp_due() -> item;
    lvars p, item = false;
    for p in lp_pending do
        if p(2) <= lp_asked_n and lp_drillable_on(p(1), p(3)) then
            ;;; A review taken back comes round as the review it was,
            ;;; from lp_review_next, and not from here as something new.
            nextif(lp_review_owed(p(1)));
            p(1) -> item; return
        endif;
    endfor;
enddefine;

;;; Twice, and then it is asked for real.  Without a limit "later" is a
;;; way never to be wrong about anything, which is precisely the
;;; self-deception the switch in :aids exists to let a student refuse --
;;; and a limit is cheaper than asking them to be disciplined.
define lp_can_later(item) -> yes;
    lvars item, yes = lp_aid("later") and lp_allow_later
                      and lp_laters(item) < LATER_MAX;
enddefine;

;;; One recorded answer.  The item is no longer waiting to be asked, and
;;; the counter the requeue gap is measured in moves -- it counts
;;; QUESTIONS ANSWERED rather than prompts printed, so a slip retry and a
;;; deferral do not shorten the gap for anything else.
;;;
;;; A procedure rather than two lines inline, because langpop/answer
;;; records without going through the drill loop at all.
define lp_answered(item);
    lvars item, r, n = 1;
    lp_unqueue(item);
    lp_asked_n + 1 -> lp_asked_n;
    ;;; Remembered for lp_just_asked, and only the last REQUEUE_GAP.
    [% item, for r in lp_recent do
                 quitif(n >= REQUEUE_GAP); unless r == item then r; n + 1 -> n
                 endunless
             endfor %] -> lp_recent;
enddefine;

;;; ------------------------------------------------- not straight back
;;; THE SAME ITEM, AGAIN AND AGAIN.  A miss or an "I do not know" lowers
;;; the belief, weakest-first then picks the lowest belief there is, and
;;; that is the item just missed -- so a student who did not know it was
;;; asked it again, at once, and again.  ち ten times running on one
;;; profile; ほん, as a beat count, twenty-five times on another, with
;;; four kana ready beside it, and the words -- and so the listening --
;;; behind it never reached.  The gap `later` and :oops keep was
;;; missing for the one case that needs it most: the student who is
;;; stuck.
;;;
;;; The same gap, three answers, but kept as a memory of what was just
;;; asked and not as a promise in lp_pending.  A promise is served
;;; ahead of everything, and a struggling student's misses would come
;;; round every fourth question -- the very slot the listening question
;;; falls in.  This only steps aside: the item comes back when it is
;;; the weakest thing that was not just asked, and at once when there
;;; is nothing else at all, since an empty sitting is worse than a
;;; repeat.  Any answer counts, not only a miss: a right answer that
;;; leaves an item weakest is still no reason to ask it twice running.
define lp_just_asked(item);
    lvars item;
    member(item, lp_recent)
enddefine;

define lp_later_on(item, ch);
    lvars item, ch;
    lp_laters(item) + 1 -> lp_laters(item);
    lp_later_n + 1 -> lp_later_n;
    lp_requeue_on(item, ch);
enddefine;

define lp_later(item);
    lvars item;
    lp_later_on(item, lp_primary(item));
enddefine;

;;; `ch` is the channel the answer is RECORDED on, and for everything but
;;; a listening question it is the item's gate channel.  It is a
;;; parameter rather than lp_primary(item) inside, because the same item
;;; now carries two independent beliefs -- read it, and hear it -- and a
;;; listening answer credited to reading would be the comfortable
;;; averaging that channels were introduced to stop.
;;; Forward: the big glyph lives with the other card code, several
;;; hundred lines down, because it is card.p's business and not the
;;; drill's.  The drill only has to know when to ask for it.
vars procedure lp_show_glyph;

vars procedure lp_drill;

;;; An ordinary drill, recorded as a review.  A procedure rather than a
;;; dlocal at the call site, because dlocal is a declaration and the
;;; call site is inside a conditional.
define lp_drill_review(item, ch);
    lvars item, ch;
    dlocal lp_phase = "review";
    lp_drill(item, ch).erase;
enddefine;

;;; ------------------------------------------------- what kind of question
;;; THE MODE, SAID BEFORE THE QUESTION.  "聞いてください。What did you
;;; hear?" was printed above a listening question, and a student who
;;; reads Japanese took the Japanese for the stimulus: they listened for
;;; someone saying kiitekudasai and heard a single kana.  The English half
;;; did not say what was coming either.  Reading questions were worse --
;;; a bare め and an arrow, with nothing to say whether to type its sound,
;;; its meaning, or something else.  A sitting moves between reading,
;;; listening, meaning, counting and pictures every few questions, and
;;; every one of those switches has to be stated.
;;;
;;; So every question opens with one fixed line: the mode in capitals,
;;; what will be shown or played, and what to type.  It is fixed and not
;;; a persona line, because it is an instruction and must not vary for
;;; colour.  It is in the language the student reads.  A student whose
;;; own language is Japanese gets a Japanese line and the same sentence in
;;; English beneath it, so the two can never say different things.
define lp_task_pair(en, ja) -> s;
    lvars en, ja, s;
    if lp_learner_lang() == "ja" then ja <> '\n  ' <> en else en endif -> s;
enddefine;

define lp_task_line(item, ch, shape, prompt) -> s;
    lvars item, ch, shape, prompt, s = false, k = lp_kind(item),
          ja = lp_ilang(item) == "ja";
    if shape == "listen" and k == "counter" then
        lvars part = lp_count_hear_part(item);
        if part == "times" then
            lp_task_pair('LISTENING.  You will hear a time.  Type it, like 9:30.',
                         '聞き取り：時刻を言います。9:30 のように書いてください。')
        elseif part == "dates" then
            lp_task_pair('LISTENING.  You will hear a date.  Type it as month/day, like 4/20.',
                         '聞き取り：日付を言います。4/20 のように「月/日」で書いてください。')
        else
            lp_task_pair('LISTENING.  You will hear a number.  Type it in digits.',
                         '聞き取り：数を言います。数字で書いてください。')
        endif -> s;
    elseif shape == "listen" then
        if k == "grapheme" then
            lp_task_pair('LISTENING.  You will hear one kana.  Type it in romaji (a, ka, shi ...).',
                         '聞き取り：かなを一つ言います。ローマ字で書いてください。')
        else
            lp_task_pair('LISTENING.  You will hear one word.  Type it in romaji or kana.',
                         '聞き取り：単語を一つ言います。ローマ字かかなで書いてください。')
        endif -> s;
    elseif shape == "listen_pick" then
        if k == "sound" or k == "confusion" then
            lp_task_pair('LISTENING.  You will hear ONE of these two words.  Type the number of the one you heard.',
                         '聞き取り：下の二つの単語のうち、一つを言います。聞こえた方の番号を書いてください。')
        elseif k == "phrase" then
            lp_task_pair('LISTENING.  You will hear one sentence.  Type the number of what it means.',
                         '聞き取り：文を一つ言います。その意味の番号を書いてください。')
        else
            lp_task_pair('LISTENING.  You will hear one word.  Type the number of what it means.',
                         '聞き取り：単語を一つ言います。その意味の番号を書いてください。')
        endif -> s;
    elseif shape == "look_pick" then
        lp_task_pair('PICTURE.  Look at the picture.  Type the number of the sentence that describes it.',
                     '写真：写真を見てください。写真に合う文の番号を書いてください。') -> s;
    elseif shape == "count" then
        if lp_probe_kind(item) == "syllables" then
            lp_task_pair('COUNTING.  Count the syllables in this word, and type the number.',
                         '音節：この単語の音節を数えて、数字を書いてください。')
        else
            lp_task_pair('COUNTING.  Count the beats in this word, and type the number.',
                         '拍：この単語の拍を数えて、数字を書いてください。')
        endif -> s;
    elseif shape == "pick" and k == "manner" then
        lp_task_pair('POLITENESS.  Which wording fits?  Type its number.',
                     '敬語：どの言い方が合いますか。番号を書いてください。') -> s;
    elseif shape == "pick" and k == "counter" then
        lp_task_pair('READING.  How is this said?  Type its number.',
                     '読み：読み方はどれですか。番号を書いてください。') -> s;
    elseif shape == "type" and k == "counter" then
        lp_task_pair('DATES.  Work out the date.  Type the day of the month as a number.',
                     '日付：何日ですか。数字で書いてください。') -> s;
    elseif shape == "pick" then
        if lp_mix_of(item) then
            lp_task_pair('MEANING.  Which word means this?  Type its number.',
                         '意味：この意味の単語はどれですか。番号を書いてください。')
        elseif k == "phrase" and lp_phrase_say == "reply" then
            lp_task_pair('REPLY.  Someone says this to you.  What do you say back?  Type the number.',
                         '返事：こう言われました。なんと答えますか。番号を書いてください。')
        elseif k == "phrase" and lp_phrase_say then
            lp_task_pair('SAY IT.  What would you say?  Type the number.',
                         '話す：なんと言いますか。番号を書いてください。')
        elseif k == "phrase" then
            lp_task_pair('MEANING.  What does this say?  Type the number.',
                         '意味：この文の意味はどれですか。番号を書いてください。')
        else
            lp_task_pair('MEANING.  What does this word mean?  Type the number.',
                         '意味：この単語の意味はどれですか。番号を書いてください。')
        endif -> s;
    elseif shape == "type" then
        if ja and (prompt = lp_form_of(item, "hiragana") sys_>< ''
                   or prompt = lp_form_of(item, "katakana") sys_>< '') then
            if k == "grapheme" then
                lp_task_pair('READING.  How is this kana said?  Type it in romaji.',
                             '読み：このかなの読み方をローマ字で書いてください。')
            else
                lp_task_pair('READING.  How is this word said?  Type it in romaji.',
                             '読み：この単語の読み方をローマ字で書いてください。')
            endif -> s;
        elseif ja then
            lp_task_pair('READING.  How is this read?  Type it in kana or romaji.',
                         '読み：読み方をかなかローマ字で書いてください。') -> s;
        else
            lp_task_pair('READING.  Type what this says.',
                         '読み：書いてあることを入力してください。') -> s;
        endif;
    endif;
enddefine;

;;; SAID ALOUD ONCE THE ANSWER IS IN.  A student who reads ねこ a hundred
;;; times and never hears it arrives at the listening half of the rung
;;; -- vocabulary(50, hear) -- with the sound of nothing, and listening
;;; questions are only asked about words already known by eye, so the
;;; ear starts from zero exactly when it is tested.  Saying the item
;;; after every reading, counting and choice answer puts the sound
;;; beside the spelling the whole way up.
;;;
;;; AFTER the answer, never before: the clock has stopped and the answer
;;; is recorded, so hearing it is not a hint and costs no speed.  Only a
;;; clip already on disk at the normal rate -- the rule lp_hear_question
;;; keeps, a student must not wait on a voice mid-sitting -- and nothing
;;; at all after a listening question, which has just played it.
;;; Nothing is recorded: hearing a word is exposure, not evidence.
define lp_say_after(item, heard);
    lvars item, heard, path, why;
    returnif(heard);
    returnunless(lp_aid("say") and lp_can_hear());
    lp_audio_path(item, "normal") -> (path, why);
    returnif(why);
    ;;; Started and left -- see lp_audio_play_bg.  The next question does
    ;;; not wait for it.
    lp_audio_play_bg(path).erase;
enddefine;

;;; ------------------------------------------------------- the clock
;;; TIME ATTACK: A QUESTION WITH A DEADLINE.  The other half of freezing
;;; is not being wrong but being slow -- the words are known and are not
;;; ready when somebody is waiting for them.  Everything else in the
;;; tutor lets a student think for as long as they like (up to a minute,
;;; and the minute is excused as an interruption), which is the right
;;; thing to measure for fluency and the wrong thing to practise against.
;;;
;;; lp_limit_ms is false in ordinary use.  When it is a number, lp_drill
;;; gives that many milliseconds from the moment the question is on the
;;; screen; an answer that has not arrived is WRONG, and recorded as
;;; wrong with the limit as its latency, so a timeout cannot make an item
;;; look fast.  Late is late whether the answer was right or not.
;;;
;;; THE DEADLINE IS ENFORCED TWICE, because the two ways of enforcing it
;;; fail in opposite directions.  On a terminal Poplog can wake a blocked
;;; read once a second (pop_timeout_secs), which is what lets the clock
;;; run down on screen and end the question without waiting for Enter.
;;; Off a terminal -- a pipe, a test, a recording -- nothing wakes the
;;; read, so the answer's own latency is checked when it arrives.  Either
;;; alone would be a clock with a hole in it.
vars lp_limit_ms = false,
     lp_rd_t0 = 0,          ;;; when the question went up
     lp_rd_line = false,    ;;; what lp_read_by read; false = time ran out
     lp_last_outcome = false,   ;;; of the question just asked: right, wrong,
     lp_last_ms = 0;            ;;; skip, near, or late -- and how long it took

;;; One line, redrawn in place, directly above the prompt.  Cursor saved,
;;; moved up one line, line cleared, cursor restored -- so what the
;;; student has typed so far is never touched.  Only ever called from a
;;; terminal read, so it is only ever written to a terminal.
define lp_clock_text(left_ms) -> t;
    lvars left_ms, t, n = max(0, (left_ms + 999) div 1000), bar = '', i,
          total = max(1, (lp_limit_ms + 999) div 1000);
    for i from 1 to total do
        bar <> (if i <= n then '#' else '.' endif) -> bar;
    endfor;
    '  ' <> (n sys_>< '') <> ' s  ' <> bar -> t;
enddefine;

define lp_clock_draw(left_ms);
    lvars left_ms;
    ;;; ESC 7 saves the cursor and ESC 8 puts it back; ESC [1A goes up one
    ;;; line and ESC [2K clears it.  Pop-11 strings have no ESC escape.
    lvars e = consstring(27, 1);
    printf('%p7%p[1A\r%p[2K%p%p8',
           [% e, e, e, lp_clock_text(left_ms), e %]);
    sysflush(popdevout);
enddefine;

vars procedure lp_read_by;

define lp_clock_tick();
    lvars left = lp_limit_ms - (lp_now_ms() - lp_rd_t0);
    if left <= 0 then exitfrom(lp_read_by) endif;
    lp_clock_draw(left);
enddefine;

;;; Read one line against the clock.  The result is in lp_rd_line, and not
;;; returned: a procedure left by exitfrom does not run its exit sequence,
;;; so an output local is simply not there -- found with a five-line
;;; scratch program before it was found in the tutor.
define lp_read_by(limit_ms, t0);
    lvars limit_ms, t0;
    ;;; popprompt: Poplog prints its own ': ' every time a timed-out read
    ;;; is restarted, which here is once a second, into the middle of the line.
    dlocal pop_timeout_secs, pop_timeout, popprompt = '';
    false -> lp_rd_line;
    t0 -> lp_rd_t0;
    1 -> pop_timeout_secs;
    lp_clock_tick -> pop_timeout;
    lp_readline() -> lp_rd_line;
enddefine;

define lp_drill(item, ch) -> done;
    lvars item, ch, shape, prompt, answer, options, o, i = 0, t0, i0, line, typed,
          other, kslip = false, retried = false, heard = false, shown,
          late = false, cut = false;
    true -> done;
    false -> lp_last_outcome; 0 -> lp_last_ms;
    ;;; MUTED SINCE THIS QUESTION WAS CHOSEN.  Asked fresh, before the
    ;;; question is built and long before its clock starts: the choice
    ;;; was made on an answer up to MUTE_TTL old, and this is the last
    ;;; moment at which not asking costs the student nothing.  Here and
    ;;; not lower down, because lp_question would decline a muted
    ;;; listening question on its own and say nothing about why.
    if ch == "hear" and lp_muted_now() then
        lp_mute_note();
        false -> done; return;
    endif;
    lp_question(item, ch) -> (shape, prompt, answer, options);
    returnif(shape == "none")(false -> done);
    if shape == "listen" or shape == "listen_pick" then true -> heard endif;
    ;;; WHAT TO SAY IT WAS.  For a typed question the answer is the
    ;;; answer.  For a question answered by number the answer is a
    ;;; NUMBER, and "It is 2." tells a student nothing they can learn
    ;;; from -- the first contrast-pair session read
    ;;;
    ;;;     Not yet.  It is 2 -- /v/ - /b/.
    ;;;
    ;;; when what they needed was the word: it was `vote`, and the thing
    ;;; they missed was /v/ against /b/.  Also true of the trap
    ;;; questions, which have been revealing option numbers all along.
    if (shape == "pick" or shape == "listen_pick")
    and strnumber(hd(answer)) and strnumber(hd(answer)) <= length(options)
    then options(strnumber(hd(answer))) else hd(answer) endif -> shown;
    ;;; A sentence is quoted: "It is Do you speak English?." reads as
    ;;; the tutor losing its place.
    if lp_kind(item) == "phrase" then '"' <> (shown sys_>< '') <> '"' -> shown endif;
    ;;; A KANJI HAS TWO READINGS AND EITHER IS RIGHT.  Saying only the
    ;;; first said "権 ... It is おもり": the importer's kun reading,
    ;;; taken in kanjidic's order, is often the rare one, and the reading
    ;;; a student meets in every compound (ケン) went unsaid.
    if lp_kind(item) == "grapheme" and lp_form_of(item, "kanji")
    and shape == "type" and lp_form_of(item, "hiragana")
    and lp_form_of(item, "katakana") then
        (lp_form_of(item, "hiragana") sys_>< '') <> ' or '
            <> (lp_form_of(item, "katakana") sys_>< '') -> shown;
    endif;

    ;;; THE PICTURE GOES UP BEFORE THE CLOCK STARTS.  Rasterising an SVG
    ;;; and pushing 20KB of base64 at a terminal takes a fifth of a
    ;;; second on a good day, and every criterion in both ladders carries
    ;;; a response-time floor -- so timing from before the glyph is on
    ;;; screen would charge the student for the renderer, which is the
    ;;; same validity fault as counting a scorer's abstention against
    ;;; them.  Only the typed shapes: a listening question must not show
    ;;; the glyph at all, which the shape test gets for free.
    if shape == "type" then lp_show_glyph(item) endif;
    ;;; i0 alongside t0 for the reason the sitting clock has lp_idle_ms,
    ;;; and this one matters more.  The sitting clock is written nowhere;
    ;;; an answer latency IS evidence -- it decides whether a rung's
    ;;; speed criterion is met, and lp_record writes it to the journal
    ;;; for good.  A student who answers after a half-hour interruption
    ;;; was not slow on the item, and recording them as slow is a false
    ;;; measurement that no later right answer can take back.
    lp_now_ms() -> t0;
    lp_idle_ms -> i0;
    lvars task = lp_task_line(item, ch, shape, prompt);
    ;;; The question sits directly under its instruction, so the
    ;;; blank line goes above the instruction instead.
    lvars lead = '\n';
    if task then printf('\n  %p\n', [^task]); '' -> lead endif;
    repeat
        0 -> i;
        if heard then
            ;;; Nothing to read.  The sound is the whole prompt, so the
            ;;; glyph must not appear anywhere until the answer is in.
            ;;; The replay named every time, beside the question.  It was
            ;;; said once, in the help at the top of the sitting, and a
            ;;; student whose speaker swallowed the sound had no way to
            ;;; know a replay existed -- they reported it as missing.
            printf('  %p   (again = hear it again)\n',
                   [% lp_line('listen') %]);
            ;;; AND NOTHING IS RECORDED IF IT DID NOT PLAY.  Asking "what
            ;;; did you hear?" of a student who heard nothing, and then
            ;;; filing the answer, would be recording a failure of this
            ;;; machine as a failure of the learner.  The first version
            ;;; printed the path and carried on, because lp_audio_play
            ;;; only checked that a player BINARY existed -- and the
            ;;; session transcript duly showed afplay failing on every
            ;;; question while the questions kept coming.
            unless lp_audio_play(prompt) then
                printf('  I cannot play that here, so I will not mark it.\n');
                printf('  (%p)\n', [^prompt]);
                false -> done; lp_undo_stop(); return;
            endunless;
            if shape == "listen_pick" then
                for o in options do
                    i + 1 -> i; printf('    %p) %p\n', [% i, o %]);
                endfor;
            endif;
            printf('  -> ');
        elseif shape == "type" then
            printf(lead <> '  %p    -> ', [^prompt]);
        elseif shape == "count" then
            ;;; The word, then the question, because the question is the
            ;;; same every time and the word is not -- a student reading
            ;;; down the transcript should see what changed.
            ;;;
            ;;; Beats or syllables depending on which it is: asking a
            ;;; Japanese speaker how many BEATS `mansion` has is asking
            ;;; them for the katakana count, which is the one answer the
            ;;; question exists to catch.
            printf(lead <> '  %p\n', [^prompt]);
            printf('  %p  -> ',
                   [% lp_line(if lp_probe_kind(item) == "syllables"
                              then 'syllables' else 'beats' endif) %]);
        else
            printf(lead <> '  %p\n', [^prompt]);
            for o in options do i + 1 -> i; printf('    %p) %p\n', [% i, o %]) endfor;
            ;;; The line the clock is drawn on.  Printed whether or not
            ;;; this is a terminal, so that the screen has the same shape
            ;;; either way and the redraw has somewhere to land.
            if lp_limit_ms then printf('%p\n', [% lp_clock_text(lp_limit_ms) %]) endif;
            printf('  -> ');
        endif;
        sysflush(popdevout);
        if lp_limit_ms then
            lp_read_by(lp_limit_ms, t0);
            lp_rd_line -> line;
            ;;; false: the clock ran out with the read still waiting.
            if line == false then true -> late; true -> cut; '' -> typed; quitloop endif;
        else
            lp_readline() -> line;
        endif;
        if line == termin then false -> done; lp_undo_stop(); return endif;
        lp_norm(line) -> typed;
        ;;; An answer that arrived, but after the deadline.  Wall clock, as the
        ;;; terminal's clock is: lp_answer_ms excuses a minute's pause as an
        ;;; interruption, which would excuse a 60-second limit entirely.
        if lp_limit_ms and lp_now_ms() - t0 > lp_limit_ms then
            true -> late; quitloop
        endif;

        ;;; A replay is free and unlimited.  A listening question the
        ;;; student may only hear once is a memory test with a hearing
        ;;; test on top of it, and the belief would be measuring the
        ;;; wrong one of the two.  Nothing is recorded, and the clock
        ;;; deliberately keeps running: speed on a listening item is
        ;;; speed from the first playing, or a replay would be a way to
        ;;; stop the clock.
        if heard and (typed = 'again' or typed = ':again') then
            printf('  %p\n', [% lp_line('again') %]);
            nextloop;
        endif;

        ;;; "later" is not an answer, and nothing about it is recorded.
        ;;; It is deliberately a word rather than a blank line, because
        ;;; the blank line already means something quite different and
        ;;; more useful.
        if typed = 'later' or typed = ':later' then
            if not(lp_aid("later")) then
                printf('  "later" is off -- :aids later on puts it back.\n');
            elseif not(lp_allow_later) then
                printf('  Not during a placement.  Press enter if you do not\n');
                printf('  know it -- that is an answer, and it tells me more.\n');
            elseif not(lp_can_later(item)) then
                printf('  That is twice now.  Let us settle this one: press\n');
                printf('  enter if you do not know it.\n');
            else
                lp_later_on(item, ch);
                printf('  %p\n', [% lp_line('later') %]);
                return;
            endif;
            nextloop;
        endif;

        lp_mistook(item, typed) -> other;

        ;;; A slip gets ONE more go, and the first attempt is not
        ;;; recorded.  Offered rather than forgiven: "I will take that as
        ;;; やま" would credit an answer they did not actually produce,
        ;;; and the point is to let them fix it, not to score it for
        ;;; them.  Nothing is revealed -- short answers get no tolerance,
        ;;; so ke for ka never reaches here and never hints that it was
        ;;; close.
        ;;;
        ;;; An exact match wins first, and so does a confusable partner:
        ;;; typing the other half of a pair the graph records is a
        ;;; knowledge error, not a slip, however few letters apart they
        ;;; are.
        if lp_aid("slip") and not(retried) and not(lp_limit_ms)
        and not(member(typed, answer))
        and not(other)
        and typed /= '' and typed /= '?' and lp_slip(typed, answer) then
            true -> retried;
            printf('  %p\n', [% lp_line('slip') %]);
            nextloop;
        endif;
        quitloop;
    endrepeat;

    lp_undo_start(item);
    lp_answered(item);
    ;;; The clock runs from the FIRST attempt.  Resetting it on a retry
    ;;; would make a deliberate slip a way to buy time, and the speed
    ;;; half of every pre-school criterion is what tells reading from
    ;;; working it out.
    if late then
        ;;; Wrong, and recorded as wrong at the limit -- see lp_limit_ms.
        ;;; Not "skip": a skip says "I do not know", and the student may
        ;;; well have known.  What they did not have was time.
        lp_record(item, ch, 1, "wrong", lp_limit_ms);
        "late" -> lp_last_outcome; lp_limit_ms -> lp_last_ms;
        lvars tu = lp_line('timeup');
        if tu = '' then 'Time.' -> tu endif;
        printf('\n  %p  It is %p.\n', [% tu, shown %]);
        ;;; The read was abandoned with the student possibly part-way
        ;;; through typing, and what they typed is still waiting in the
        ;;; terminal.  Left alone it would become the answer to the NEXT
        ;;; question -- so take it, and make the next one start on enter.
        if cut then
            printf('  (enter for the next one)  ');
            sysflush(popdevout);
            lp_readline().erase;
        endif;
    elseif member(typed, answer) then
        lp_record(item, ch, 1, "right", lp_answer_ms(t0, i0));
        "right" -> lp_last_outcome; lp_answer_ms(t0, i0) -> lp_last_ms;
        printf('  %p%p\n',
               [% lp_line('praise'),
                  ;;; After a listening question, SHOW it: the student
                  ;;; has just recognised a sound and the written form is
                  ;;; the other half of the same item.
                  if heard then '  ' <> (lp_any_form(item) sys_>< '')
                  else '' endif %]);
    elseif typed = '' or typed = '?' then
        ;;; An empty line, or a question mark, is "I do not know" -- and
        ;;; saying so is worth more than a guess, both to the student and
        ;;; to the belief.  A tutor that forced a guess would be throwing
        ;;; the most informative answer away.
        lp_record(item, ch, 1, "skip", lp_answer_ms(t0, i0));
        "skip" -> lp_last_outcome; lp_answer_ms(t0, i0) -> lp_last_ms;
        printf('  %p  It is %p%p.\n',
               [% lp_line('skip'), shown,
                  if heard then ' -- ' <> (lp_any_form(item) sys_>< '')
                  else '' endif %]);
    else
        ;;; The wrong answer worth naming: a count that is the katakana's
        ;;; and not the English word's.  Computed BEFORE lp_record,
        ;;; because recording changes lp_asked and lp_asked is what
        ;;; chooses the material.
        if shape == "count" then lp_count_near(item, typed) -> kslip endif;
        lp_record(item, ch, 1,
                  if other or kslip then "near" else "wrong" endif,
                  lp_answer_ms(t0, i0));
        (if other or kslip then "near" else "wrong" endif) -> lp_last_outcome;
        lp_answer_ms(t0, i0) -> lp_last_ms;
        if other then
            printf('  %p  That is %p -- the two are confused constantly.\n',
                   [% lp_line('almost'), lp_any_form(other) %]);
        elseif kslip then
            printf('  %p  That is the beats in %p.  The English word has %p.\n',
                   [% lp_line('almost'), kslip, shown %]);
        else
            printf('  %p  It is %p%p.\n',
                   [% lp_line('wrong'), shown,
                      if heard then ' -- ' <> (lp_any_form(item) sys_>< '')
                      else '' endif %]);
        endif;
    endif;
    ;;; A trap's lesson is why the katakana misleads, which neither
    ;;; option says: said after every answer, right ones included.
    if not(late) and lp_term_str(lp_isrc(item)) = 'own(loanword_trap)'
    and lp_gloss_of(item, "en") then
        printf('  (%p: %p)\n', [% lp_any_form(item), lp_gloss_of(item, "en") %]);
    endif;
    lp_undo_stop();
    lp_say_after(item, heard);
enddefine;

;;; ----------------------------------------------------------- assignments
;;; What cannot be verified in the session is assigned and self-reported.
;;; A report carries a tier, and the tier is what keeps an accurate student
;;; and an optimistic one apart without calling either a liar.

define lp_resource_for(item) -> r;
    lvars item, e;
    false -> r;
    for e in lp_rsrc do
        if hd(tl(tl(tl(e)))) == item then e -> r; return endif;
    endfor;
    for e in lp_rsrc do
        if hd(tl(e)) == lp_lang and hd(tl(tl(tl(e)))) == lp_level then
            e -> r; return
        endif;
    endfor;
enddefine;

;;; Has this student been given this item already?  Open or reported --
;;; either way it has been handed over once.
define lp_assigned_for(item) -> a;
    lvars item, e;
    false -> a;
    for e in lp_assigns do if e(2) == item then e -> a; return endif endfor;
enddefine;

;;; WHICH ITEM TO ASSIGN NEXT, for the TUI and the protocol both -- they
;;; had a copy of this loop each, and the copies had the same bug.
;;;
;;; The plan in order, skipping what can be drilled here, what has no
;;; resource, and what this student has already been given.  That last
;;; clause is the fix.  A reported result caps an item at TIER2_CAP,
;;; which is below MASTERY deliberately, so the item stays unmastered and
;;; therefore stays in the plan -- and `assign` handed back the same
;;; first item for ever, appended another assignment for it on every ask,
;;; and a student who had done that piece of work had no way to be given
;;; the next one.  lp_assigns grew by a row per call.
;;;
;;; When everything assignable has been assigned, the oldest one still
;;; OPEN comes back, with its own id and without appending anything:
;;; outstanding work is the answer to "what should I do away from
;;; the keyboard". Only when nothing is open is the answer nothing.
define lp_assign_pick() -> (item, r, again);
    lvars item = false, r = false, again = false, i, rr, e, oldest = false;
    for i in lp_plan() do
        nextif(lp_drillable(i));
        nextif(lp_assigned_for(i));
        lp_resource_for(i) -> rr;
        nextunless(rr);
        i -> item; rr -> r;
        return;
    endfor;
    for e in lp_assigns do
        if e(5) = 'open' and (not(oldest) or e(4) < oldest(4)) then
            e -> oldest
        endif;
    endfor;
    returnunless(oldest);
    oldest -> again; oldest(2) -> item; lp_resource_for(item) -> r;
enddefine;

define lp_assign() -> a;
    lvars a = false, item, r, again;
    lp_assign_pick() -> (item, r, again);
    unless item then
        printf('  Nothing to assign: everything ready for you can be '
               <> 'checked here.\n');
        return;
    endunless;
    if again then
        again -> a;
        printf('\n  Assignment %p, still open: %p\n',
               [% a(1), lp_any_form(item) %]);
    else
        {% length(lp_assigns) + 1, item, hd(r), lp_now_ms(), 'open' %} -> a;
        lp_assigns <> [^a] -> lp_assigns;
        printf('\n  Assignment %p: %p\n', [% a(1), lp_any_form(item) %]);
    endif;
    if lp_gloss_of(item, "en") then
        printf('    %p\n', [% lp_gloss_of(item, "en") %]);
    endif;
    printf('    %p   (%p, checked %p)\n',
           [% hd(tl(tl(tl(tl(r))))), hd(tl(tl(r))), hd(tl(tl(tl(tl(tl(r)))))) %]);
    printf('  %p\n', [% lp_line('assign') %]);
enddefine;

define lp_find_assign(id) -> a;
    lvars id, e;
    false -> a;
    for e in lp_assigns do if e(1) == id then e -> a; return endif endfor;
enddefine;

;;; outcome is 'ok'/'done' (compliance, tier 3) or 'n/m' (a result, tier 2)
define lp_report(id, outcome) -> ok;
    lvars id, outcome, a = lp_find_assign(id), c, got, tot, frac, tier;
    false -> ok;
    unless a then printf('  No assignment %p.\n', [^id]); return endunless;
    locchar(`/`, 1, outcome) -> c;
    if c then
        strnumber(substring(1, c - 1, outcome)) -> got;
        strnumber(allbutfirst(c, outcome)) -> tot;
        unless got and tot and tot > 0 then
            printf('  Report it as "ok", or as a score like 17/20.\n'); return
        endunless;
        (got * 1.0) / tot -> frac;
        2 -> tier;
        lp_record(a(2), lp_primary(a(2)), 2,
                  if frac >= 0.7 then "right" else "wrong" endif, 0);
        printf('  Recorded: %p of %p, as reported evidence (tier 2).\n', [% got, tot %]);
        printf('  A reported score carries an item to just below mastery;\n');
        printf('  the next check here is what settles it.\n');
    else
        3 -> tier;
        lp_record(a(2), lp_primary(a(2)), 3, "right", 0);
        printf('  Recorded: done, as compliance (tier 3).\n');
        printf('  Compliance alone cannot reach mastery -- tell me a result\n');
        printf('  next time, or let me check you here.\n');
    endif;
    {% a(1), a(2), a(3), a(4), 'reported' %} -> a;
    [% lvars e; for e in lp_assigns do
           if e(1) == id then a else e endif endfor %] -> lp_assigns;
    true -> ok;
enddefine;

;;; ------------------------------------------------------------ placement
;;; "Go ahead and introduce yourself."  A true beginner freezes; one who
;;; answers gets "and what day is it today?", and so on until they stop
;;; -- which is how a teacher works out, in five minutes, which section
;;; somebody belongs in.  The point is not the questions.  It is that the
;;; teacher starts ABOVE where they expect and lets failure locate the
;;; student, and that a freeze ends the line of questioning.
;;;
;;; Placement is NOT a teaching mode.  It is a fast way to populate the
;;; belief overlay, and everything downstream already works off beliefs:
;;; lp_choose takes the lowest belief first, so a correctly placed
;;; student gets their weak spots immediately and skims what they know.
;;;
;;; So there is no placement state anywhere.  lp_place_next is a pure
;;; function of the beliefs already recorded -- "given what I know about
;;; you, what should I ask to locate you?" -- which means it can be
;;; called from the TUI in a loop, or over the wire by a client that
;;; answers through the ordinary langpop/answer, and nothing has to
;;; remember a session halfway through a test.
;;;
;;; ONE SCALAR WOULD BE THE WRONG ANSWER.  A learner who knows 500 kanji
;;; and keeps forgetting katakana is not "at" any single level, and
;;; placing them by one number would either drown them or bore them.  So
;;; the search runs per AXIS, and an axis is a kind of criterion rather
;;; than a level: the exit criteria already name them.

;;; How many answers settle an axis, and how well they have to go.
lconstant PLACE_SAMPLE = 4, PLACE_PASS = 0.75, PLACE_FREEZE = 2;

;;; The axes, as [name kind script] -- kind and script say which items
;;; probe it.  Derived from the exit criteria the language declares, so
;;; a ladder that adds a criterion gets an axis for free.
define lp_place_axes() -> axes;
    lvars e, c, f, axes = [], a;
    for e in lp_exits do
        nextunless(hd(e) == lp_lang);
        hd(tl(tl(e))) -> c;
        nextunless(prolog_complexterm(c));
        prolog_functor(c) -> f;
        ;;; {name  how  arg}, where `how` says which items probe it:
        ;;;   crit  ask the schema -- criterion_item/2 already answers
        ;;;         this for recognise and skill, and asking it here
        ;;;         rather than guessing from the forms is the whole
        ;;;         point.  A form scan looked right and was not: an
        ;;;         imported kanji carries a hiragana form (its kun
        ;;;         reading), so "every grapheme with a hiragana form"
        ;;;         pulled all 103 kanji into recognise(hiragana).
        ;;;   skill probe what the skill REQUIRES; a roll-up cannot be
        ;;;         typed, so the skill itself is not a question.
        ;;;   kind  scan by kind and script, for the counting criteria
        ;;;         that criterion_item/2 deliberately does not answer.
        if     f == "recognise" then
            {% 'recognise ' <> (prolog_deref(prolog_arg(1, c)) sys_>< ''),
               "crit", c %} -> a
        elseif f == "skill" then
            {% 'skill ' <> (prolog_deref(prolog_arg(1, c)) sys_>< ''),
               "skill", prolog_deref(prolog_arg(1, c)) %} -> a
        elseif f == "kanji" then
            ;;; a character is read, never heard: the reading is the
            ;;; word's channel, not the character's
            {% 'kanji', "kind", [grapheme kanji] %} -> a
        elseif f == "vocabulary" then
            nextunless(lp_verifiable(prolog_deref(prolog_arg(2, c))));
            {% 'vocabulary', "kind", [% "word", false %] %} -> a
        else
            nextloop                        ;;; coverage: nothing to probe
        endif;
        unless lp_place_seen(axes, a) then axes <> [^a] -> axes endunless;
    endfor;
    ;;; Hardest first, which is the teacher's move: open above where you
    ;;; expect them to be and let failure locate them.  An axis is as
    ;;; hard as the highest rung it reaches.  Every axis is still
    ;;; searched -- knowing 500 kanji says nothing about katakana, which
    ;;; is the whole reason this runs per axis -- so the order is about
    ;;; the shape of the conversation rather than the result.
    syssort(axes, false, procedure(x, y);
        lvars x, y, lx = lp_place_levels(x), ly = lp_place_levels(y);
        lp_level_index(if lx == [] then false else hd(lx) endif)
            > lp_level_index(if ly == [] then false else hd(ly) endif);
    endprocedure) -> axes;
enddefine;

;;; Where a level sits on its ladder, or -1 for none.
define lp_level_index(level) -> n;
    lvars level, l, n = -1;
    returnunless(level);
    for l in lp_ladders do
        if hd(l) == lp_lang and hd(tl(tl(l))) == level then
            hd(tl(l)) -> n; return
        endif;
    endfor;
enddefine;

;;; Two axes are the same if they have the same name.  Needed because a
;;; criterion is declared once per level and the axis is one thing.
define lp_place_seen(axes, a) -> yes;
    lvars axes, a, x, yes = false;
    for x in axes do
        if x(1) = a(1) then true -> yes; return endif;
    endfor;
enddefine;

;;; The items at one level that probe one axis, and that can be asked.
;;; An axis with nothing askable at a level is not searched there, which
;;; is how the empty rungs and the unprobeable roll-ups drop out.
;;; Remembered: this asks lp_question of every item in the graph, and the
;;; interview asked it of every axis at every rung before every question
;;; -- 0.8s a question, measured.  What can be asked about is a fact of
;;; the graph and the language, so it is worked out once.
define lp_place_items(axis, level) -> items;
    lvars axis, level, i, items = [], pool, sh, how = axis(2), arg = axis(3),
          ck = consword((lp_lang sys_>< '/') <> (axis(1) sys_>< '/')
                        <> (level sys_>< '')),
          hit = lp_place_cache(ck);
    if hit then
        if hit == "none" then [] else hit endif -> items;
        return;
    endif;
    if     how == "crit"  then lp_criterion_items(arg) -> pool
    elseif how == "skill" then lp_edges_of(arg) -> pool
    else                       lp_items -> pool
    endif;
    for i in pool do
        nextunless(lp_ilang(i) == lp_lang and lp_ilevel(i) == level);
        if how == "kind" then
            nextunless(lp_kind(i) == hd(arg));
            nextunless(not(hd(tl(arg))) or lp_form_of(i, hd(tl(arg))));
        endif;
        lp_question(i, lp_primary(i)) -> (sh, , , );
        nextif(sh == "none");
        conspair(i, items) -> items;
    endfor;
    ncrev(items) -> items;
    if items == [] then "none" else items endif -> lp_place_cache(ck);
enddefine;

;;; n items spread across the difficulty of the set, which is the whole
;;; reason rank/3 was imported: probing 103 kanji one at a time to find
;;; out whether somebody reads kanji is absurd, and four spread along a
;;; frequency rank locate them.
;;;
;;; Where there is no scale, confusable items come first -- a katakana
;;; test made of ア and ヲ certifies everybody, while シ against ツ and ソ
;;; against ン is where forgetting actually shows.  Only then does it
;;; fall back to an even spread of whatever order the graph gave.
define lp_place_sample(items, n) -> sample;
    lvars items, n, sample = [], ranked = [], ordered, i, stride, k, len;
    returnif(items == []) ([] -> sample);

    for i in items do
        if lp_rank_of(i, "freq") then ranked <> [^i] -> ranked endif;
    endfor;

    if length(ranked) >= n then
        ;;; A real difficulty scale: sort by it and take an EVEN SPREAD,
        ;;; which is what locates somebody in four questions rather than
        ;;; a hundred.  Taking the first four would only ever ask about
        ;;; the four commonest characters.
        syssort(ranked, false, procedure(a, b); lvars a, b;
            lp_rank_of(a, "freq") < lp_rank_of(b, "freq") endprocedure)
            -> ordered;
        length(ordered) -> len;
        returnif(len <= n) (ordered -> sample);
        max(1, len div n) -> stride;
        [% for k from 1 by stride to len do ordered(k) endfor %] -> sample;
    else
        ;;; No scale: put the confusable ones first and take them from
        ;;; the FRONT, because that ordering already is the difficulty
        ;;; ordering.  Spreading across it with a stride would reach
        ;;; past them into the easy tail -- and a katakana test made of
        ;;; ア and ヲ certifies everybody, while シ against ツ and ソ
        ;;; against ン is where forgetting actually shows.
        ;;;
        ;;; AND THE REST SPREAD, where the confusable ones run out.  With
        ;;; none at all -- the English words have neither a rank nor a
        ;;; partner -- "from the front" was the first four in the file:
        ;;; a student was placed at A1, and 567 words taken as known, on
        ;;; people, family, father and mother, which also share one set
        ;;; of four options and so answer each other.  Found by sitting
        ;;; it.
        lvars hard = [% for i in items do if lp_confs(i) /== [] then i endif endfor %],
              easy = [% for i in items do if lp_confs(i) == [] then i endif endfor %],
              want = n - length(hard);
        if want > 0 and length(easy) > want then
            length(easy) -> len;
            max(1, len div want) -> stride;
            [% for k from 1 + stride div 2 by stride to len do easy(k) endfor %]
                -> easy;
        endif;
        hard <> easy -> sample;
    endif;
    [% for k from 1 to min(n, length(sample)) do sample(k) endfor %] -> sample;
enddefine;

;;; How an axis stands at a level, from the evidence already recorded.
;;; No state: this is read back out of the journal every time.
define lp_place_state(axis, level) -> (state, acc, n, frozen);
    lvars axis, level, items = lp_place_items(axis, level), e, acc, fast, n,
          frozen = 0, state;
    "nothing" -> state; 0.0 -> acc; 0 -> n;
    returnif(items == []);
    lp_measure(items, 99999999) -> (acc, fast, n);
    for e in lp_journal do
        if e(3) == 1 and e(4) == "skip" and member(e(1), items) then
            frozen + 1 -> frozen
        endif;
    endfor;
    ;;; Settled once the sample is in -- OR once everything there is has
    ;;; been asked.  An axis with fewer probeable items than PLACE_SAMPLE
    ;;; would otherwise never settle, and a driver looping on
    ;;; lp_place_next would ask about it forever.  skill(mora_count) has
    ;;; exactly one askable item, so this is not hypothetical.
    if     frozen >= PLACE_FREEZE                     then "failed"
    elseif n < min(PLACE_SAMPLE, length(items))       then "untested"
    elseif n == 0                                     then "nothing"
    elseif acc >= PLACE_PASS                          then "passed"
    else                                                   "failed"
    endif -> state;
enddefine;

;;; The levels an axis can be searched at, highest first.
define lp_place_levels(axis) -> ls;
    lvars axis, l, ls = [];
    for l in lp_levels(lp_lang) do
        unless lp_place_items(axis, l) == [] then
            conspair(l, ls) -> ls              ;;; reversing as it goes
        endunless;
    endfor;
enddefine;

;;; What to ask next, or false when there is nothing left to settle.
;;;
;;; The descent, and it is the teacher's: start at the highest level the
;;; axis exists at.  Passed there -- nothing below needs asking, they are
;;; at least that good.  Failed or frozen -- drop one rung and ask again.
define lp_place_next() -> (axis, level, items);
    lvars axis, level, items, a, l, st, acc, n, frozen;
    (false, false, []) -> (axis, level, items);
    for a in lp_place_axes() do
        for l in lp_place_levels(a) do
            lp_place_state(a, l) -> (st, acc, n, frozen);
            ;;; Passed here: nothing below this rung needs asking, they
            ;;; are at least that good.  quitloop and not return -- this
            ;;; settles the AXIS, and the next one still has to be
            ;;; searched.  Returning here placed a student on the first
            ;;; axis they passed and never asked about anything else.
            quitif(st == "passed");
            if st == "untested" then
                ;;; Sampled from what has NOT been asked yet.  Sampling
                ;;; the whole set each time returns the same head every
                ;;; time, so a driver that asks one question and looks
                ;;; again asked ウ four times running.
                lvars pool = [% lvars i;
                                for i in lp_place_items(a, l) do
                                    if lp_asked(i) == 0 then i endif;
                                endfor %];
                quitif(pool == []);
                (a, l, lp_place_sample(pool, PLACE_SAMPLE - n))
                    -> (axis, level, items);
                return;
            endif;
            ;;; failed here: try the rung below
        endfor;
    endfor;
enddefine;

;;; Where the student has been placed, per axis.  The highest level each
;;; axis passed at, or below the ladder if it passed nowhere.
;;; Where the student has been placed, per axis: the highest level each
;;; one passed at.  `why` says why an axis has no placement, which is
;;; three different things and used to be reported as one --
;;;   "askable"  tested, and did not pass
;;;   "unasked"  there are questions for it, but it was not reached
;;;   "none"     there is nothing here that can be asked at all
define lp_place_report() -> rows;
    lvars rows = [], a, l, st, acc, n, frozen, placed, tested, any, why;
    for a in lp_place_axes() do
        false -> placed; false -> tested; false -> any;
        for l in lp_place_levels(a) do
            true -> any;
            lp_place_state(a, l) -> (st, acc, n, frozen);
            nextif(st == "nothing");
            unless st == "untested" then true -> tested endunless;
            if st == "passed" and not(placed) then l -> placed endif;
        endfor;
        if     placed      then "askable"
        elseif not(any)    then "none"
        elseif tested      then "askable"
        else                    "unasked"
        endif -> why;
        rows <> [[% a(1), placed, why %]] -> rows;
    endfor;
enddefine;


;;; Where teaching should START, derived rather than chosen: the lowest
;;; rung that still has an axis the student has not passed.
;;;
;;; This is why placement writes beliefs rather than a verdict.  The
;;; spiky learner above is put at pre-school to fix katakana, and the
;;; N5 kanji they proved they can read are already sitting near mastery
;;; in the overlay -- so lp_choose, which takes the lowest belief first,
;;; gives them their katakana immediately and skims the rest.
define lp_place_passed_at(axis) -> level;
    lvars axis, level = false, l, st, acc, n, frozen;
    for l in lp_place_levels(axis) do               ;;; highest first
        lp_place_state(axis, l) -> (st, acc, n, frozen);
        if st == "passed" then l -> level; return endif;
    endfor;
enddefine;

;;; A PASS COUNTS DOWNWARD.  The descent stops asking below a pass --
;;; "they are at least that good" -- and this used to read the rungs it
;;; had therefore never asked about as rungs not passed.  So the verdict
;;; was the bottom rung for everybody: the oracle answering every
;;; question right was placed at N2 for vocabulary, N1 for kanji, and
;;; told teaching starts at pre-school.
;;;
;;; With everything passed, the top rung that has anything on it: there
;;; is nowhere higher to send them.
define lp_place_level() -> level;
    lvars level = false, a, l, p, top = false,
          axes = lp_place_axes(),
          at = [% for a in axes do lp_place_passed_at(a) endfor %], rest;
    for l in lp_levels(lp_lang) do
        at -> rest;
        for a in axes do
            dest(rest) -> (p, rest);
            nextif(lp_place_items(a, l) == []);
            l -> top;
            unless p and lp_level_index(p) >= lp_level_index(l) then
                l -> level; return
            endunless;
        endfor;
    endfor;
    top -> level;
enddefine;

;;; WHAT A PASS IS TAKEN TO MEAN.  Placement used to credit the four
;;; items it asked and nothing else, so a student placed at N4 still had
;;; every kana and eight hundred N5 words at belief nought in front of
;;; them, behind their prerequisites: a fresh student set to N4 was
;;; offered あ い う え お.  A teacher who puts somebody in the N4 section
;;; does not then teach them hiragana.
;;;
;;; So everything on a passed axis, at the rung it passed and below, is
;;; taken as known -- and put ON THE REVIEW LADDER, late, a few a day,
;;; because four answers are not evidence about eight hundred words.
;;; Each comes back to be checked, and one missed falls out of mastery
;;; into the plan like anything else forgotten.  Taken on trust, then
;;; verified: the cap on inference (lp_cap) is kept in spirit, the debt
;;; is just collected afterwards instead of before.
;;;
;;; Never an item that was MISSED: that is real evidence, and a kana got
;;; wrong in the interview stays wrong and is taught.  One answered right
;;; is credited with the rest -- left at the 0.45 a single right answer
;;; earns, it sat under mastery and held the hiragana roll-up shut, so
;;; a student placed at N4 was locked out of every word for having
;;; answered the interview correctly.
lconstant PLACE_REVIEW_STAGE = 3, PLACE_PER_DAY = 15;

define lp_place_credit() -> n;
    lvars n = 0, a, p, l, i, k, todo = [], span, j = 0, e,
          missed = newproperty([], 256, false, "perm");
    ;;; anything ever got wrong or frozen on is not taken on trust
    for e in lp_journal do
        unless e(4) == "right" then true -> missed(e(1)) endunless;
    endfor;
    for a in lp_place_axes() do
        lp_place_passed_at(a) -> p;
        nextunless(p);
        for l in lp_levels(lp_lang) do
            quitif(lp_level_index(l) > lp_level_index(p));
            for i in lp_place_items(a, l) do
                nextif(lp_mastered_on(i, lp_primary(i)));
                nextif(missed(i));
                conspair(i, todo) -> todo;
            endfor;
        endfor;
    endfor;
    max(7, length(todo) div PLACE_PER_DAY + 1) -> span;
    for i in ncrev(todo) do
        lp_bkey(lp_user, i, lp_primary(i)) -> k;
        nextif(lp_beliefs(k) >= MASTERY);             ;;; on two axes
        MASTERY -> lp_beliefs(k);
        {% PLACE_REVIEW_STAGE,
           lp_now_ms() + (1 + j mod span) * lp_day_ms %} -> lp_reviews(k);
        j + 1 -> j;
        n + 1 -> n;
        ;;; BY EAR, HALFWAY.  The interview is read, not heard, so it says
        ;;; nothing certain about the ear -- but leaving the ear at nought
        ;;; gave an N4 reader every kana to hear three times over before
        ;;; a single word: 76 of the first 300 questions after placement.
        ;;; The cap on inference is what this is for: one right answer by
        ;;; ear tips it over, one wrong drops it to be taught, and a word
        ;;; newly read (nought by ear) is still asked before any of them.
        if member("hear", lp_channels(i)) and lp_primary(i) /== "hear" then
            lp_bkey(lp_user, i, "hear") -> k;
            if lp_beliefs(k) < INFERRED_CAP then
                INFERRED_CAP -> lp_beliefs(k);
            endif;
        endif;
    endfor;
enddefine;

;;; How many are still on trust: mastered, and never once asked.
define lp_place_on_trust() -> n;
    lvars n = 0, i, r, asked = newproperty([], 512, false, "perm"), e;
    for e in lp_journal do true -> asked(e(1)) endfor;
    for i in lp_items do
        nextunless(lp_ilang(i) == lp_lang);
        nextif(asked(i));
        lp_review_of(i, lp_primary(i)) -> r;
        if r and r(1) == PLACE_REVIEW_STAGE
        and lp_mastered_on(i, lp_primary(i)) then n + 1 -> n endif;
    endfor;
enddefine;

;;; How many questions a placement may take before it gives up.  A
;;; placement that outlasts the patience of the person taking it has
;;; failed whatever it concluded -- and the one thing a learner in this
;;; position has had plenty of is being tested.
lconstant PLACE_MAX = 40;

;;; What to tell the student about one axis.  Here rather than inside
;;; lp_place_show because the zine prints the same standing on paper,
;;; and two wordings of one verdict is one too many -- `askable` is what
;;; the report says and "below the ladder" is what it means.
;;; A LEVEL, SAID TO A PERSON.  `a2` is an identifier; "A2" is its name
;;; and "elementary English: ..." is what it is.  The verdict used to
;;; print the identifier and leave the student to know what it meant.
;;; Kept for ONE language at a time: both ladders have a `preschool`,
;;; and the first sitting told a student of Japanese that Pre-school
;;; was the sounds of English.
vars lp_level_words = false, lp_level_words_for = false;

define lp_level_load();
    lvars t;
    returnif(lp_level_words and lp_level_words_for == lp_lang);
    newproperty([], 16, false, "perm") -> lp_level_words;
    lp_lang -> lp_level_words_for;
    for t in lp_ask("level_says", 0) do
        nextunless(prolog_deref(prolog_arg(1, t)) == lp_lang);
        {% prolog_full_deref(prolog_arg(3, t)),
           prolog_full_deref(prolog_arg(4, t)) %}
            -> lp_level_words(prolog_deref(prolog_arg(2, t)));
    endfor;
enddefine;

define lp_level_title(l) -> s;
    lvars l, s;
    lp_level_load();
    if lp_level_words(l) then lp_level_words(l)(1) sys_>< ''
    else l sys_>< '' endif -> s;
enddefine;

define lp_level_means(l) -> s;
    lvars l, s;
    lp_level_load();
    lp_level_words(l) and (lp_level_words(l)(2) sys_>< '') -> s;
enddefine;

;;; A CRITERION BY NAME, FOR THE STUDENT.  :status printed the graph's
;;; own terms -- recognise(hiragana), skill(mora_sokuon), vocabulary(50,
;;; read) -- and a student cannot be expected to read Prolog to find out
;;; what is holding them.  The term stays the key everywhere (the lists
;;; lp_level_state returns, the protocol, the booklet); this is only what
;;; gets printed.  Named criteria come from criterion_means/3 in each
;;; ladder; counts are worded here from their own numbers, so a ladder
;;; that adds vocabulary(2500, read) is named without a new line.
define lp_crit_generic(c) -> s;
    lvars c, s = false, f, n, ch;
    returnunless(prolog_complexterm(c));
    prolog_functor(c) -> f;
    prolog_full_deref(prolog_arg(1, c)) -> n;
    if prolog_arity(c) > 1 then prolog_full_deref(prolog_arg(2, c)) else false endif -> ch;
    if f == "vocabulary" then
        (n sys_>< '') <> ' words ' <> (if ch == "hear" then '(listening)' else '(reading)' endif) -> s;
    elseif f == "kanji" then
        (n sys_>< '') <> ' kanji (reading)' -> s;
    elseif f == "coverage" then
        if n == "listening" then 'following real speech' else 'reading real text' endif
            <> ' (' <> (round(ch * 100) sys_>< '') <> '% of the words known)' -> s;
    endif;
enddefine;

define lp_crit_load();
    lvars t, e, c, s, named = [];
    returnif(lp_crit_words and lp_crit_words_for == lp_lang);
    for t in lp_ask("criterion_says", 0) do
        nextunless(prolog_deref(prolog_arg(1, t)) == lp_lang);
        named <> [[% lp_term_str(prolog_full_deref(prolog_arg(2, t))),
                     prolog_full_deref(prolog_arg(3, t)) sys_>< '' %]] -> named;
    endfor;
    [% for e in lp_exits do
           nextunless(hd(e) == lp_lang);
           hd(tl(tl(e))) -> c;
           lp_crit_generic(c) -> s;
           if s then [% lp_term_str(c), s %] endif;
       endfor %] <> named -> lp_crit_words;
    lp_lang -> lp_crit_words_for;
enddefine;

;;; By the term's printed form, which is what a status row carries.
;;; Anything unnamed is printed as it is rather than hidden.
define lp_crit_plain(k) -> s;
    lvars k, s = k, p;
    lp_crit_load();
    unless isstring(k) then lp_term_str(k) -> k; k -> s endunless;
    for p in lp_crit_words do
        if hd(p) = k then hd(tl(p)) -> s endif;   ;;; last wins: named over generic
    endfor;
enddefine;

;;; A list of them, as a sentence: "a, b and c".
define lp_crit_list(l) -> s;
    lvars l, s = '', i, n = length(l);
    for i from 1 to n do
        s <> lp_crit_plain(l(i)) -> s;
        if i == n - 1 then s <> ' and ' -> s
        elseif i < n then s <> ', ' -> s endif;
    endfor;
enddefine;

;;; A placement axis is named 'recognise katakana' or 'skill dakuten';
;;; the criterion it stands for has the plain name.
define lp_axis_plain(name) -> s;
    lvars name, s = name, i;
    if isstartstring('recognise ', s) or isstartstring('skill ', s) then
        locchar(`\s`, 1, s) -> i;
        lp_crit_plain(substring(1, i - 1, s) <> '('
                      <> allbutfirst(i, s) <> ')') -> s;
    endif;
enddefine;

define lp_place_says(r) -> s;
    lvars r, s;
    if     r(2)             then 'known up to ' <> lp_level_title(r(2))
    elseif r(3) == "none"   then 'no questions for this yet'
    elseif r(3) == "unasked" then 'not asked yet'
    else                         'still to learn'
    endif -> s;
enddefine;

define lp_place_show();
    lvars r, rows = lp_place_report(), lv;
    printf('\n  Here is what I found.\n');
    for r in rows do
        printf('    %p: %p\n', [% lp_axis_plain(r(1)), lp_place_says(r) %]);
    endfor;
    lp_place_level() -> lv;
    if lv then
        lvars took = lp_place_credit();
        lv -> lp_level;
        printf('\n  We will start at %p.\n', [% lp_level_title(lv) %]);
        if lp_level_means(lv) then
            printf('  %p is %p.\n', [% lp_level_title(lv), lp_level_means(lv) %]);
        endif;
        printf('  This is the right place for you to begin.\n');
        if took > 0 then
            printf('\n  I will treat the %p items below %p as known.  A few of them\n',
                   [% took, lp_level_title(lv) %]);
            printf('  will come back each day as a quick check, and I will teach\n');
            printf('  any that you miss.\n');
        endif;
        if lp_lang == "en" then
            printf('\n  We will also practise the sounds of English, at every level.\n');
            printf('  A vocabulary test cannot measure pronunciation.\n');
        endif;
        printf('\n  Let us get started.\n');
    else
        printf('\n  You passed everything I can ask about.\n');
    endif;
enddefine;

define lp_place_run();
    dlocal lp_allow_later = false;
    lvars ax, lv, its, asked = 0, last = false;
    printf('\n  I will ask a few questions to find your level.  If you do not\n');
    printf('  know an answer, just press enter.  Please do not guess.\n');
    repeat
        lp_place_next() -> (ax, lv, its);
        quitunless(ax);
        quitif(its == []);
        ;;; ONE question, then look again.  Asking a whole sample before
        ;;; re-reading the state meant a student could freeze twice and
        ;;; still be asked the rest of the batch -- and stopping on the
        ;;; freeze is the entire point of having one.  The axis header is
        ;;; printed only when it changes, so the conversation still reads
        ;;; as sections rather than as forty separate questions.
        unless last = (ax(1) sys_>< '') <> '/' <> (lv sys_>< '') then
            printf('\n  -- %p, %p level\n', [% lp_axis_plain(ax(1)), lp_level_title(lv) %]);
            (ax(1) sys_>< '') <> '/' <> (lv sys_>< '') -> last;
        endunless;
        quitunless(lp_drill(hd(its), lp_primary(hd(its))));
        asked + 1 -> asked;
        quitif(asked >= PLACE_MAX);
    endrepeat;
    printf('\n  That was %p questions.\n', [^asked]);
    lp_place_show();
enddefine;

;;; ---------------------------------------------------------- coverage
;;; What fraction of running text a student can read.
;;;
;;; Nation's measure, and the thing three English rungs were held closed
;;; by: coverage(reading, 0.95) means "the words you know account for
;;; 95% of the words on the page".  It was `unmeasured` for as long as
;;; the graph had no frequency data, and inventing a number to fill the
;;; gap would have produced one that looked like the others and was not.
;;;
;;; Now it is arithmetic.  Sum what the mastered words account for,
;;; divide by what the corpus accounts for.  No model, no interpolation,
;;; no published table -- the definition applied to the data.
;;;
;;; The DENOMINATOR is the whole corpus and not the words we happen to
;;; teach.  Dividing by our own vocabulary would give a figure that only
;;; ever goes up and would read as progress rather than as coverage.
vars lp_freqs = newproperty([], 512, 0, "perm"),
     lp_fscale = newproperty([], 512, false, "perm"),
     lp_corpora = newproperty([], 8, false, "perm"),
     lp_freqs_ready = false;

define lp_build_freqs();
    lvars t;
    returnif(lp_freqs_ready);
    true -> lp_freqs_ready;
    clearproperty(lp_freqs); clearproperty(lp_fscale);
    clearproperty(lp_corpora);
    for t in lp_ask("freqs", 0) do
        lvars id = prolog_deref(prolog_arg(1, t));
        prolog_deref(prolog_arg(2, t)) -> lp_fscale(id);
        prolog_full_deref(prolog_arg(3, t)) -> lp_freqs(id);
    endfor;
    for t in lp_ask("corpora", 0) do
        prolog_full_deref(prolog_arg(3, t))
            -> lp_corpora(prolog_deref(prolog_arg(1, t)));
    endfor;
enddefine;

;;; How many words in this language carry a frequency at all.  Separate
;;; from the coverage sum because a listening criterion filters every
;;; item out -- nothing is probeable on `hear` -- and reporting `0 words
;;; in the graph` beside `needs audio` would say the data was missing
;;; when it is the microphone that is.
define lp_freq_count() -> n;
    lvars i, n = 0;
    lp_build_freqs();
    for i in lp_items do
        if lp_ilang(i) == lp_lang and lp_freqs(i) > 0 then n + 1 -> n endif;
    endfor;
enddefine;

;;; The axis a coverage criterion names, as a channel.  `reading` is the
;;; read channel and `listening` the hear one, which is the whole reason
;;; the ladder carries two of them.
define lp_cov_channel(axis) -> ch;
    lvars axis, ch = if axis == "listening" then "hear" else "read" endif;
enddefine;

;;; `every` is the audit's question -- how far could a student get with
;;; the content that exists -- and `mastered` is the student's.  One
;;; procedure, because the difference between the two is one test and
;;; keeping them apart is how they drift.
define lp_coverage(ch, every) -> (frac, nwords, scale);
    lvars ch, every, i, sum = 0, n = 0, tot, scale = false;
    lp_build_freqs();
    (0.0, 0, false) -> (frac, nwords, scale);
    for i in lp_items do
        nextunless(lp_ilang(i) == lp_lang);
        nextunless(lp_freqs(i) > 0);
        lp_fscale(i) -> scale;
        ;;; THE WORD IS TESTED BEFORE THE TRUTH, and must be: a word
        ;;; is true in Pop-11, so `if every then` would swallow
        ;;; "renderable" and silently answer the probeable question.
        if every == "renderable" then
            nextunless(lp_renderable(i, ch))
        elseif every then
            nextunless(lp_probeable(i, ch))
        else
            nextunless(lp_mastered_on(i, ch))
        endif;
        sum + lp_freqs(i) -> sum;
        n + 1 -> n;
    endfor;
    returnunless(scale);
    lp_corpora(scale) -> tot;
    unless tot and tot > 0 then false -> scale; return endunless;
    ((sum * 1.0) / tot, n, scale) -> (frac, nwords, scale);
enddefine;

;;; ----------------------------------------------------------------- status
;;; CUMULATIVE, and bounded above by the student's own rung -- which is
;;; what the criteria mean: vocabulary(1000) at A2 is every word through
;;; A2 and not a thousand more of them, and the fifty pre-school words
;;; count towards it.
;;;
;;; The bound used to be absent on this side and level-exact on the
;;; other (lp_count_items), so the two halves of one printed line were
;;; counted three different ways.  A2 made it absurd rather than merely
;;; wrong: a student with 499 words read "499 of 1000 (graph holds 0)",
;;; because A2 declares no words of its own and inherits every one of
;;; them from the rung below.
define lp_count_mastered(kind, ch) -> n;
    lvars kind, ch, i, n = 0, top = lp_level_index(lp_level);
    for i in lp_items do
        if lp_kind(i) == kind and lp_ilang(i) == lp_lang
        and lp_level_index(lp_ilevel(i)) >= 0
        and lp_level_index(lp_ilevel(i)) <= top
        and lp_mastered_on(i, ch) then
            n + 1 -> n
        endif;
    endfor;
enddefine;

;;; The phrases of the student's goal, a trip's or work's: how many are known by eye, how many by ear,
;;; and how many there are.  Over the whole language and not up to the
;;; student's rung, because this is not a criterion -- no rung is held
;;; by it -- it is how far along the trip's own list they are.
define lp_phrase_counts() -> (nread, nheard, total);
    lvars i, nread = 0, nheard = 0, total = 0;
    for i in lp_items do
        nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lp_lang
                   and lp_phrase_wanted(i));
        total + 1 -> total;
        if lp_mastered_on(i, "read") then nread + 1 -> nread endif;
        if lp_mastered_on(i, "hear") then nheard + 1 -> nheard endif;
    endfor;
enddefine;

;;; The phrases this machine has a voice for and has not yet said, and
;;; the rung to hand --audio.  Nothing is synthesised inside a question
;;; (audio.p), so a phrase with no file is a phrase never asked by ear --
;;; and every cache made before the phrases were written has none.
define lp_phrase_unsaid() -> (n, level);
    lvars i, n = 0, level = false, path, why;
    returnunless(lp_audio_loaded and lp_audio_ready(lp_lang));
    for i in lp_items do
        nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lp_lang
                   and lp_phrase_wanted(i));
        lp_audio_path(i, "normal") -> (path, why);
        if why then
            n + 1 -> n;
            unless level then lp_ilevel(i) -> level endunless;
        endif;
    endfor;
enddefine;

;;; The kanji criterion.  NOT lp_count_mastered("grapheme"): the kana are
;;; graphemes too, and the 92 of them at pre-school would satisfy
;;; kanji(100) before the student had met a single character.  What counts
;;; is a grapheme with a kanji form, which is what the import makes.
;;;
;;; This arm exists because the import made the criterion measurable for
;;; the first time.  Until there were kanji in the graph, kanji(100) fell
;;; through to the measured branch, where criterion_item/2 has no clause
;;; for a count -- so it reported 0% over 0 answers, which reads like a
;;; student who has got everything wrong rather than a criterion nothing
;;; was counting.
define lp_count_mastered_kanji(ch) -> n;
    lvars ch, i, n = 0, top = lp_level_index(lp_level);
    for i in lp_items do
        if lp_kind(i) == "grapheme" and lp_ilang(i) == lp_lang
        and lp_level_index(lp_ilevel(i)) >= 0
        and lp_level_index(lp_ilevel(i)) <= top
        and lp_form_of(i, "kanji") and lp_mastered_on(i, ch) then
            n + 1 -> n
        endif;
    endfor;
enddefine;

;;; How many of a criterion's countable items the graph even holds, so the
;;; tutor can say "148 of the 800 are in the graph" rather than implying
;;; the student is short of 652 they have never been shown.
define lp_count_items(kind) -> n;
    lvars i, n = 0, top = lp_level_index(lp_level);
    for i in lp_items do
        if lp_ilang(i) == lp_lang
        and lp_level_index(lp_ilevel(i)) >= 0
        and lp_level_index(lp_ilevel(i)) <= top
        and (if kind == "kanji" then
                 lp_kind(i) == "grapheme" and lp_form_of(i, "kanji")
             else lp_kind(i) == kind endif) then
            n + 1 -> n
        endif;
    endfor;
enddefine;

;;; WHICH CHANNEL A CRITERION IS ABOUT, for the goal to read.  The
;;; counts and the coverage say so themselves.  The rest are sets of
;;; items, and such a set is a listening criterion exactly when none of
;;; it can be read -- the English sound contrasts -- and a reading one
;;; otherwise.
define lp_crit_channel(c) -> ch;
    lvars c, ch = "read", i, items;
    if prolog_complexterm(c)
    and member(prolog_functor(c), [vocabulary kanji]) then
        prolog_deref(prolog_arg(2, c)) -> ch;
    elseif prolog_complexterm(c) and prolog_functor(c) == "coverage" then
        lp_cov_channel(prolog_deref(prolog_arg(1, c))) -> ch;
    else
        lp_criterion_items(c) -> items;
        returnif(items == []);
        for i in items do
            returnif(member("read", lp_channels(i)));
        endfor;
        "hear" -> ch;
    endif;
enddefine;

;;; Outside what this student is learning for: measured, printed, and
;;; not holding the rung shut.
define lp_goal_outside(c) -> yes;
    lvars c, chs = lp_goal_channels(lp_goal()), yes = false;
    returnunless(chs);
    ;;; HEARING NUMBERS IS FOR EVERY GOAL.  A reader still has to catch a
    ;;; price, a platform and a time said aloud; the owner decided it
    ;;; must be mastered (docs/langpop-business-and-counting.md).
    returnif(prolog_complexterm(c) and prolog_functor(c) == "counting");
    not(member(lp_crit_channel(c), chs)) -> yes;
enddefine;

;;; One criterion, measured, as {criterion-text, what-it-says}.
;;;
;;; Pulled out of lp_status because the zine prints the same thing on
;;; paper, and two renderings of a number is one too many: the sheet
;;; would drift from the screen and nobody would notice which
;;; was right.  lp_status prints these; so does the booklet.
;;; One criterion, measured, as NUMBERS and not as a sentence:
;;;
;;;     {criterion-text, kind, a, b, c, d}
;;;
;;;   counted   a of b mastered, c in the graph
;;;   audio     c in the graph, and nothing here can check them
;;;   unbuilt   nothing measures it
;;;   measured  a% right, b% within c ms, over d answers
;;;
;;; The sentence used to be built here, which was fine until a second
;;; thing wanted to print it: the study booklet, whose reader may not
;;; read English.  Formatting it twice would be two renderings of one
;;; measurement -- paper drifting from screen -- so the NUMBERS are the
;;; shared thing and each caller words them.
define lp_status_rows() -> rows;
    lvars e, c, th, ms, items, acc, fast, n, want, ch, rows = [], row;
    for e in lp_exits do
        nextunless(hd(e) == lp_lang and hd(tl(e)) == lp_level);
        hd(tl(tl(e))) -> c; hd(tl(tl(tl(e)))) -> th; hd(tl(tl(tl(tl(e))))) -> ms;
        if prolog_complexterm(c) and prolog_functor(c) == "vocabulary" then
            prolog_full_deref(prolog_arg(1, c)) -> want;
            prolog_deref(prolog_arg(2, c)) -> ch;
            if lp_verifiable(ch) then
                {% "counted", lp_count_mastered("word", ch), want,
                   lp_count_items("word"), "word" %}
            else
                ;;; Said rather than scored.  Reporting 0 of 800 would
                ;;; read as a student who has learned nothing, when what
                ;;; is true is that nothing here can measure it.
                {% "audio", 0, want, lp_count_items("word"), "word" %}
            endif -> row;
        elseif prolog_complexterm(c) and prolog_functor(c) == "kanji" then
            prolog_full_deref(prolog_arg(1, c)) -> want;
            prolog_deref(prolog_arg(2, c)) -> ch;
            {% "counted", lp_count_mastered_kanji(ch), want,
               lp_count_items("kanji"), "kanji" %} -> row;
        elseif prolog_complexterm(c) and prolog_functor(c) == "coverage" then
            lvars axis = prolog_deref(prolog_arg(1, c)), frac, nw, scale;
            prolog_full_deref(prolog_arg(2, c)) -> want;
            lp_coverage(lp_cov_channel(axis), false) -> (frac, nw, scale);
            if scale then
                {% "covered", round(frac * 100), round(want * 100),
                   lp_freq_count(), scale %}
            else
                {% "unbuilt", 0, 0, 0, false %}
            endif -> row;
        else
            lp_criterion_items(c) -> items;
            ;;; NOT ONE OF THEM CAN BE ASKED HERE.  The same claim the
            ;;; vocabulary branch above makes with `audio`, reached from
            ;;; the other side: sound_contrasts is measured over thirteen
            ;;; contrasts that live on `hear` alone, so on a machine with
            ;;; no voice it was measured, scored 0% over 0 reviews, and
            ;;; held the English pre-school rung shut for ever -- which
            ;;; is a tutor reporting its own missing speaker as a
            ;;; student's failure.
            ;;;
            ;;; `audio` because every case of it in the graph today is a
            ;;; speaker or a microphone; what it means is that no channel
            ;;; this build can check is one the set can be asked on.
            lvars askable = 0, i2;
            for i2 in items do
                if lp_askable_here(i2) then askable + 1 -> askable endif;
            endfor;
            if items /== [] and askable == 0 then
                {% "audio", 0, length(items), length(items), "item" %} -> row;
                rows <> [{% lp_term_str(c), row(1), row(2), row(3), row(4),
                            row(5), false, false, false,
                            lp_goal_outside(c) %}] -> rows;
                nextloop;
            endif;
            ;;; Reviews, this period.  Not everything ever answered: see
            ;;; lp_measure_in for why that number cannot be passed.
            ;;; Each item once, by its latest review this period: see
            ;;; lp_measure_latest for why not every review.
            lp_goal_ms(ms) -> ms;
            lp_measure_latest(items, ms, lp_period_start)
                -> (acc, fast, n, );
            lvars settled = lp_settled_count(items);
            lp_blend(acc, fast, n, settled) -> (acc, fast);
            {% "measured", round(acc * 100), round(fast * 100), ms, n,
               round(th * 100), length(items), settled %}
                -> row;
        endif;
        rows <> [{% lp_term_str(c), row(1), row(2), row(3), row(4), row(5),
                    if length(row) > 5 then row(6) else false endif,
                    ;;; HOW MANY REVIEWS THE SET IS OWED.  Without it a
                    ;;; student who reviewed four kana out of sixty-nine
                    ;;; and got them all right reads as 100%, which is
                    ;;; the gaming the lifetime denominator was guarding
                    ;;; against.  The window only works with a floor.
                    if length(row) > 6 then row(7) else false endif,
                    ;;; and how many are settled for good, which counts
                    ;;; towards the floor -- see lp_settled_count
                    if length(row) > 7 then row(8) else false endif,
                    ;;; and whether the student's goal sets it aside
                    lp_goal_outside(c) %}]
            -> rows;
    endfor;
enddefine;

;;; The English wording, which is what the TUI prints.  The booklet has
;;; its own, in the language its reader can read.
define lp_secs(ms) -> s;
    lvars ms, s;
    if ms rem 1000 == 0 then ms div 1000 else ms / 1000.0 endif sys_>< '' -> s;
enddefine;

define lp_status_text(r) -> txt;
    lvars r, txt;
    if     r(2) == "counted" then
        sprintf('%p of %p %ps learned (%p available)',
                [% r(3), r(4), r(6), r(5) %])
    elseif r(2) == "audio" then
        sprintf('cannot be checked on this machine -- it needs sound (%p %ps)',
                [% r(5), r(6) %])
    elseif r(2) == "covered" then
        sprintf('%p%% of running text, over %p words (%p, need %p%%)',
                [% r(3), r(5), r(6), r(4) %])
    elseif r(2) == "unbuilt" then
        'not measured yet -- the material for it is not installed'
    elseif r(6) == 0 and r(9) == 0 then
        ;;; Nothing to read yet rather than nought per cent.  A student
        ;;; who has not been asked anything this period has not failed
        ;;; it, and 0% on screen says they have.
        sprintf('no reviews yet this month (%p to review)', [% r(8) %])
    elseif r(6) == 0 then
        sprintf('all %p known for good, nothing to do this month', [% r(9) %])
    else
        sprintf('%p%% right, %p%% within %p seconds; %p of %p reviewed this month, %p known for good (need %p%%)',
                [% r(3), r(4), lp_secs(r(5)), r(6), r(8), r(9), r(7) %])
    endif -> txt;
enddefine;

;;; ------------------------------------------------------ passing a rung
;;; WHAT THE CRITERIA WERE FOR.  Thirty-nine of them were declared,
;;; measured and printed, and nothing read the answer: a student could
;;; satisfy every criterion at a level and stay there, because the level
;;; was only ever set at login or by hand with :level.  This is the other
;;; half.
;;;
;;; A criterion is MET, UNMET, or EXCUSED, and the third one is not a
;;; kindness -- it is the lp_ungateable argument again.  A criterion that
;;; nothing on this machine can measure is reporting the TOOL'S limit,
;;; and holding the door shut on it would mean a student without a voice
;;; configured could never leave pre-school however well they read.  So
;;; an unmeasurable criterion is excused and SAID, by name, every time
;;; the level is reported: excusing something without saying so would be
;;; the comfortable averaging the whole tier system exists to prevent.

define lp_criterion_met(r) -> (met, excused);
    lvars r, met = false, excused = false;
    if     r(2) == "measured" and r(8) == 0 then
        ;;; A measured criterion with NO ITEMS IN THE GRAPH.  Nothing
        ;;; measures it, so it is the curation's state and not the
        ;;; student's -- the same argument as "unbuilt" below, reached
        ;;; by a different door.  Left as unmet it would wedge the rung
        ;;; shut for good, silently, on content nobody has written yet.
        true -> excused;
    elseif r(2) == "measured" then
        ;;; Both halves.  `within_latency` counts the answers that were
        ;;; right AND quick, so it already implies the accuracy, and
        ;;; asking for both says what the criterion means: a student who
        ;;; is right slowly has not learned to read.
        ;;;
        ;;; And the floor: enough of the set has to have been reviewed
        ;;; this period, or settled for good, before a percentage of it
        ;;; is a reading of anything.
        r(6) + r(9) >= r(8) and r(3) >= r(7) and r(4) >= r(7) -> met;
    elseif r(2) == "counted" or r(2) == "covered" then
        r(3) >= r(4) -> met;
    else
        ;;; "audio" -- nothing here can hear.
        ;;; "unbuilt" -- the content it would measure is not generated.
        ;;; Neither is a fact about the student.
        true -> excused;
    endif;
enddefine;

;;; The level as a whole: passed, and what each criterion said.
define lp_level_state() -> (passed, met, unmet, excused);
    lvars r, m, x, passed = true, met = [], unmet = [], excused = [];
    for r in lp_status_rows() do
        lp_criterion_met(r) -> (m, x);
        ;;; Set aside by the goal counts as excused here -- it does not
        ;;; hold the rung -- and lp_goal_aside names which those were,
        ;;; because "you chose not to" and "nothing here can check it"
        ;;; are different sentences.
        if length(r) > 9 and r(10) then true -> x endif;
        if     x then excused <> [% r(1) %] -> excused;
        elseif m then met <> [% r(1) %] -> met;
        else        unmet <> [% r(1) %] -> unmet; false -> passed;
        endif;
    endfor;
    ;;; A level with nothing declared is not passed, it is unmeasured.
    ;;; Advancing through it would walk a student up the whole ladder on
    ;;; the strength of criteria nobody has written yet.
    if met == [] and unmet == [] then false -> passed endif;
enddefine;

;;; The criteria of this rung the goal sets aside, by name.
define lp_goal_aside() -> names;
    lvars r, names = [% for r in lp_status_rows() do
                            if length(r) > 9 and r(10) then r(1) endif
                        endfor %];
enddefine;

;;; The next rung, or false at the top.
define lp_level_next() -> nxt;
    lvars nxt = false, ls = lp_levels(lp_lang), l, prev = false;
    for l in ls do
        if prev == lp_level then l -> nxt; return endif;
        l -> prev;
    endfor;
enddefine;

;;; Rungs passed, as [[level when] ...].  Kept because "when did they
;;; pass pre-school" is a question the journal cannot answer -- the
;;; journal holds answers, not verdicts -- and because a student should
;;; be able to see the thing they finished.
vars lp_passed = [];

define lp_passed_when(level) -> when;
    lvars level, p, when = false;
    for p in lp_passed do
        if hd(p) == level then hd(tl(p)) -> when; return endif;
    endfor;
enddefine;

;;; Up a rung, if the rung is finished and there is another.  Returns the
;;; level moved to, or false -- so a caller can SAY it, which both doors
;;; do rather than moving a student silently.
define lp_advance() -> moved;
    lvars moved = false, passed, nxt;
    lp_level_state() -> (passed, , , );
    returnunless(passed);
    lp_level_next() -> nxt;
    unless lp_passed_when(lp_level) then
        lp_passed <> [[% lp_level, lp_now_ms() %]] -> lp_passed;
    endunless;
    ;;; The top of the ladder is passed and stayed at.  There is nothing
    ;;; above n1, and a student who finishes it has not run out of
    ;;; language -- they have run out of rungs.
    returnunless(nxt);
    nxt -> lp_level;
    nxt -> moved;
enddefine;

;;; Said out loud, not just done, and said once.  A student who has
;;; just finished a rung should be told by the teacher, not discover it
;;; from a status screen three sessions later.
define lp_announce_advance();
    lvars was = lp_level, moved = lp_advance();
    returnunless(moved);
    printf('\n  That is %p finished.  We go on to %p.\n', [% was, moved %]);
enddefine;

;;; ------------------------------------------------------------ :progress
;;; HOW THE LAST FOUR WEEKS HAVE GONE, as pictures.  :status answers
;;; "what is left of this rung"; this answers "am I studying, and am I
;;; getting better", which is the question a student asks first and the
;;; one a column of percentages answers worst.  One character per day,
;;; today on the right, so a gap in the week is a gap you can see.
;;;
;;; Built from the journal and nothing else, by the same rules :status
;;; uses: tier-1 answers only, this language only, a sitting ends after
;;; SESSION_SLICE of quiet, and no gap inside one is worth more than
;;; SESSION_CAP.  So the minutes here are the minutes there.  Days are
;;; counted in whole days back from now, not from midnight -- the rule
;;; lp_period_worked gives.
lconstant PROGRESS_DAYS = 28, TREND_DAYS = 7, TREND_MIN = 20;
lconstant SPARKS = {'▁' '▂' '▃' '▄' '▅' '▆' '▇' '█'};

;;; One vector per day, oldest first:
;;;   {answers right minutes median_right_latency_ms latencies_of_rights}
define lp_progress_days(ndays) -> days;
    lvars ndays, days = {% repeat ndays times {% 0, 0, 0, false, [] %} endrepeat %},
          now = lp_now_ms(), e, d, last = false, lastd = false,
          cap = lp_day_ms div SESSION_CAP, slice = lp_day_ms div SESSION_SLICE,
          es = [], r;
    for e in lp_journal do                       ;;; newest first
        nextunless(e(3) == 1);
        nextunless(lp_kind(e(1)) and lp_ilang(e(1)) == lp_lang);
        quitif(e(6) < now - ndays * lp_day_ms);
        conspair(e, es) -> es;                   ;;; so es is oldest first
    endfor;
    for e in es do
        ;;; 1 is the oldest day, ndays is the one that ends now.
        ndays - ((now - e(6)) div lp_day_ms) -> d;
        nextunless(d >= 1 and d <= ndays);
        days(d) -> r;
        r(1) + 1 -> r(1);
        if e(4) == "right" then
            r(2) + 1 -> r(2);
            conspair(e(5), r(5)) -> r(5);
        endif;
        if last and lastd == d and e(6) - last <= slice then
            r(3) + min(e(6) - last, cap) -> r(3);
        endif;
        e(6) -> last; d -> lastd;
    endfor;
    for r in_vector days do
        r(3) div 60000 -> r(3);
        unless r(5) == [] then
            lvars l = syssort(r(5), nonop <);
            l((length(l) + 1) div 2) -> r(4);
        endunless;
    endfor;
enddefine;

;;; A sparkline: one block per value, scaled between lo and hi, `·` where
;;; there is nothing (false).  `invert` makes small values tall, for
;;; answer times, where shorter is better.
define lp_spark(vals, lo, hi, invert) -> s;
    lvars vals, lo, hi, invert, s = '', v, k, f;
    for v in vals do
        if v == false then s <> '·' -> s; nextloop endif;
        if hi <= lo then 1.0 else (v - lo) / (hi - lo) endif -> f;
        max(0.0, min(1.0, f)) -> f;
        if invert then 1.0 - f -> f endif;
        min(8, 1 + intof(f * 8)) -> k;
        s <> SPARKS(k) -> s;
    endfor;
enddefine;

;;; Accuracy and median right-answer time over days a..b (inclusive), and
;;; how many answers that was.
define lp_progress_window(days, a, b) -> (acc, med, n);
    lvars days, a, b, acc = false, med = false, n = 0, right = 0, lats = [], i;
    for i from max(1, a) to b do
        n + days(i)(1) -> n; right + days(i)(2) -> right;
        days(i)(5) <> lats -> lats;
    endfor;
    if n > 0 then right / n -> acc endif;
    unless lats == [] then
        lvars l = syssort(lats, nonop <);
        l((length(l) + 1) div 2) -> med;
    endunless;
enddefine;

;;; "↑ up 4 points on the week before", or false when there is too little
;;; in either week to say.  Better is up: more right, or faster.
define lp_trend_acc(now, before) -> s;
    lvars now, before, s, d = round((now - before) * 100);
    if d >= 2 then sprintf('↑ up %p points on the week before', [^d])
    elseif d <= -2 then sprintf('↓ down %p points on the week before', [% -d %])
    else '→ about the same as the week before'
    endif -> s;
enddefine;

define lp_trend_ms(now, before) -> s;
    lvars now, before, s, d = before - now;      ;;; positive is faster
    if d >= 150 then sprintf('↑ %p s faster than the week before', [% lp_secs(d) %])
    elseif d <= -150 then sprintf('↓ %p s slower than the week before', [% lp_secs(-d) %])
    else '→ about the same speed as the week before'
    endif -> s;
enddefine;

;;; 1530 -> '1.5'
define lp_secs(ms) -> s;
    lvars ms, s, t = round(ms / 100);
    (t div 10) sys_>< '.' sys_>< (t mod 10) -> s;
enddefine;

define lp_progress();
    lvars days = lp_progress_days(PROGRESS_DAYS), r, studied = 0,
          mins = 0, qs = 0, maxm = 1, maxq = 1, i,
          acc, med, n, acc0, med0, n0, accw, medw, nw;
    for r in_vector days do
        if r(1) > 0 then studied + 1 -> studied endif;
        mins + r(3) -> mins; qs + r(1) -> qs;
        max(maxm, r(3)) -> maxm; max(maxq, r(1)) -> maxq;
    endfor;
    printf('\n  %p, the last %p days   (one mark a day, today on the right)\n\n',
           [% lp_display or lp_user, PROGRESS_DAYS %]);
    if qs == 0 then
        printf('  Nothing answered in %p yet in these %p days.\n',
               [% lp_lang, PROGRESS_DAYS %]);
        return;
    endif;
    printf('  studied    %p   %p of %p days\n',
           [% lp_spark([% for r in_vector days do
                            if r(1) > 0 then 1 else false endif endfor %],
                       0, 1, false),
              studied, PROGRESS_DAYS %]);
    lvars each = round(mins / max(1, studied));
    printf('  minutes    %p   %p in all, %p a day you studied\n',
           [% lp_spark([% for r in_vector days do
                            if r(1) > 0 then r(3) else false endif endfor %],
                       0, maxm, false),
              mins, if each == 0 then 'under a minute'
                    else 'about ' sys_>< each endif %]);
    printf('  questions  %p   %p answered\n',
           [% lp_spark([% for r in_vector days do
                            if r(1) > 0 then r(1) else false endif endfor %],
                       0, maxq, false), qs %]);
    lp_progress_window(days, 1, PROGRESS_DAYS) -> (acc, med, n);
    lp_progress_window(days, PROGRESS_DAYS - TREND_DAYS + 1, PROGRESS_DAYS)
        -> (accw, medw, nw);
    lp_progress_window(days, PROGRESS_DAYS - 2 * TREND_DAYS + 1,
                       PROGRESS_DAYS - TREND_DAYS) -> (acc0, med0, n0);
    ;;; Right from half to all: below half a day is the bottom block, so
    ;;; the scale spends its eight steps where a student's days differ.
    printf('  right      %p   %p%%  %p\n',
           [% lp_spark([% for r in_vector days do
                            if r(1) > 0 then r(2) / r(1) else false endif endfor %],
                       0.5, 1.0, false),
              round(acc * 100),
              if nw >= TREND_MIN and n0 >= TREND_MIN then lp_trend_acc(accw, acc0)
              else '(a trend needs two weeks with some study in each)' endif %]);
    ;;; Taller is faster: one second is the top, six the bottom.
    if med then
        printf('  speed      %p   %p s typical right answer  %p\n',
               [% lp_spark([% for r in_vector days do r(4) endfor %],
                           1000, 6000, true),
                  lp_secs(med),
                  if medw and med0 and nw >= TREND_MIN and n0 >= TREND_MIN
                  then lp_trend_ms(medw, med0) else '' endif %]);
    endif;
    printf('\n  :status says what is left of %p.\n', [% lp_level %]);
enddefine;

;;; lconstant is file-local, and the server reports the same days.
define lp_progress_span() -> n;
    lvars n = PROGRESS_DAYS;
enddefine;

;;; What a procedure prints, as a string.  printf goes through cucharout,
;;; so that is where to intercept it.  For the server, which has to send
;;; a client the same lines the TUI shows rather than have every client
;;; word them.
define lp_printed(proc) -> s;
    lvars proc, s, buf = [];
    dlocal cucharout = procedure(c); lvars c; conspair(c, buf) -> buf endprocedure;
    proc();
    consstring(destlist(rev(buf))) -> s;
enddefine;

;;; ------------------------------------------------------------ :drill
;;; PRACTICE ON WHAT :status NAMES, TODAY.  A criterion is held by the
;;; items whose latest review was slow or wrong, and a review only comes
;;; round on its own day -- so a student told "は is slow" could do
;;; nothing about it until は was owed again, and would then be measured
;;; cold on the thing they had just been told they were bad at.
;;;
;;; :drill asks exactly those items, now, as often as wanted, and says
;;; the time of each answer against the limit it is held to, which no
;;; other question does and which is the whole point: speed cannot be
;;; practised blind.
;;;
;;; AND IT COUNTS FOR NOTHING.  The phase is "practice": lp_record moves
;;; no belief and no review date, lp_measure_in leaves it out, and the
;;; criteria read reviews only.  Ten fast repetitions in a minute are
;;; not a retrieval after a gap, and if they counted this would be the
;;; way round the spacing that the criteria exist to respect.  It also
;;; makes practice free to get wrong, or nobody would do it.  The answer
;;; is still journalled, so the sitting shows in :progress.
;;;
;;; What to ask, as {item limit_ms}: every item a measured criterion of
;;; this rung names as missed, once, at the tightest limit it is held
;;; to (ぜ is a hiragana at 2000 and a dakuten at 3000).
define lp_practice_items() -> out;
    lvars e, c, ms, items, acc, fast, rd, misses, m, o, out = [], found;
    for e in lp_exits do
        nextunless(hd(e) == lp_lang and hd(tl(e)) == lp_level);
        hd(tl(tl(e))) -> c; hd(tl(tl(tl(tl(e))))) -> ms;
        nextif(prolog_complexterm(c)
               and member(prolog_functor(c), [vocabulary kanji coverage]));
        lp_criterion_items(c) -> items;
        lp_goal_ms(ms) -> ms;
        lp_measure_latest(items, ms, lp_period_start)
            -> (acc, fast, rd, misses);
        for m in misses do
            nextunless(lp_drillable(m(1)));
            false -> found;
            for o in out do
                if o(1) == m(1) then
                    true -> found; min(o(2), ms) -> o(2);
                endif;
            endfor;
            unless found then out <> [% {% m(1), ms %} %] -> out endunless;
        endfor;
    endfor;
enddefine;

;;; ONE AT A TIME, for a caller that asks question by question -- the
;;; server, which has no loop to go round the list in.  The item
;;; practised least, in the list's order among equals, so that asking
;;; again and again goes round them all and no state has to be kept:
;;; the journal already says what has been practised.  Also how many
;;; there are, so a client can say what a round is.
define lp_practice_next() -> (item, limit, total);
    lvars item = false, limit = false, todo = lp_practice_items(),
          total = length(todo), o, e, n, best = false,
          done = newproperty([], 64, 0, "perm");
    returnif(todo == []);
    for e in lp_journal do
        if lp_jphase(e) == "practice" then done(e(1)) + 1 -> done(e(1)) endif;
    endfor;
    for o in todo do
        done(o(1)) -> n;
        if not(best) or n < best then
            n -> best; o(1) -> item; o(2) -> limit;
        endif;
    endfor;
enddefine;

define lp_practice(limit);
    lvars limit, todo = lp_practice_items(), o, n = 0, inside = 0, e,
          before, slow = [];
    dlocal lp_phase = "practice";
    if todo == [] then
        printf('  Nothing to drill: no latest review at %p was slow or\n',
               [% lp_level %]);
        printf('  missed.  :status says what is left.\n');
        return;
    endif;
    if limit and limit < length(todo) then
        [% for o in todo do quitif(n >= limit); n + 1 -> n; o endfor %] -> todo;
        0 -> n;
    endif;
    printf('\n  Practice: %p item(s) that were slow or missed at their latest\n',
           [% length(todo) %]);
    printf('  review.  Nothing here is scored -- it is for getting quicker.\n');
    for o in todo do
        lp_journal -> before;
        quitunless(lp_drill(o(1), lp_primary(o(1))));
        ;;; "later" records nothing; only an answer gets a time.
        nextif(lp_journal == before);
        hd(lp_journal) -> e;
        n + 1 -> n;
        if e(4) == "right" and e(5) <= o(2) then
            inside + 1 -> inside;
            printf('  %p s -- inside the %p s.\n', [% lp_secs(e(5)), lp_secs(o(2)) %]);
        elseif e(4) == "right" then
            slow <> [% lp_any_form(o(1)) %] -> slow;
            printf('  %p s -- the limit is %p s.\n', [% lp_secs(e(5)), lp_secs(o(2)) %]);
        else
            slow <> [% lp_any_form(o(1)) %] -> slow;
        endif;
    endfor;
    returnif(n == 0);
    printf('\n  %p of %p right and inside the time.', [% inside, n %]);
    if slow /== [] then
        printf('  Still to get quicker:\n   ');
        for o in slow do printf(' %p', [^o]) endfor;
        printf('\n  :drill again goes round them all once more.\n');
    else
        printf('\n  Their reviews are what count -- they come round on their own days.\n');
    endif;
enddefine;

;;; ------------------------------------------------- phrases by scenario
;;; PHRASES WITHOUT A CURRICULUM.  Some students do not want the ladder.
;;; They have a trip, an interview or a meeting coming, and want the
;;; sentences for it and not the hiragana, the vocabulary or the order
;;; that builds to them.  So a phrase round asks the phrases of one
;;; SCENARIO (the `situation` each phrase is already filed under), ignores
;;; the prerequisites and the level, and does not depend on the goal.
;;;
;;; It is unscored in the sense :drill is -- phase `practice`: every
;;; answer is journalled, none moves a belief or a review.  A student
;;; who failed a round at four seconds has learned something about
;;; four seconds, not that they no longer know where the station is.
;;;
;;; WITH A CLOCK it is the time attack.  Japanese speakers are well
;;; known to know far more English than they can produce on demand, and
;;; what is missing is not the word but the speed -- a long pause in
;;; front of a person who is waiting.  Practising only with unlimited time
;;; practises the part that was never the problem.

vars procedure lp_asked, lp_split2;

lconstant ROUND_SIZE = 10, ATTACK_SECS = 8, ATTACK_MIN = 2, ATTACK_MAX = 60;

;;; The round's numbers, for the other door (server.p): an lconstant
;;; stops at the end of this file.
define lp_phrase_defaults() -> (size, secs, lo, hi);
    lvars (size, secs, lo, hi) = (ROUND_SIZE, ATTACK_SECS, ATTACK_MIN, ATTACK_MAX);
enddefine;

;;; The situations this language has phrases for, in the order the file
;;; lists them.
;;; The goal a situation's phrases are for: a client lists the ones for
;;; work apart from the ones for a trip.
define lp_situation_goal(sit) -> g;
    lvars sit, g = "travel", i;
    for i in lp_items do
        if lp_situs(i) == sit then lp_phrase_goals(i) -> g; return endif
    endfor;
enddefine;

define lp_phrase_situations() -> sits;
    lvars sits = [], i, st;
    for i in lp_items do
        nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lp_lang);
        lp_situs(i) -> st;
        if st and not(member(st, sits)) then sits <> [^st] -> sits endif;
    endfor;
enddefine;

;;; The phrases of a situation (false: all of them), in file order.
define lp_phrase_items(sit) -> out;
    lvars sit, out, i;
    [% for i in lp_items do
           nextunless(lp_kind(i) == "phrase" and lp_ilang(i) == lp_lang);
           nextunless(not(sit) or lp_situs(i) == sit);
           nextunless(lp_drillable_on(i, "read"));
           i
       endfor %] -> out;
enddefine;

;;; WHICH N TO ASK.  What was missed the last time round first, then what
;;; has never been asked, then the rest by how seldom it has been asked.
;;; Nothing is kept for it: the journal already says what happened.
define lp_phrase_pick(items, n) -> out;
    lvars items, n, out = [], last = newproperty([], 64, false, "perm"),
          e, i, rank = newproperty([], 64, 0, "perm"),
          asked = newproperty([], 64, 0, "perm");
    for e in lp_journal do
        ;;; Newest first, so the first sighting is the latest answer.
        unless last(e(1)) then e(4) -> last(e(1)) endunless;
        asked(e(1)) + 1 -> asked(e(1));
    endfor;
    for i in items do
        if not(last(i)) then 1
        elseif lp_outcome_ok(last(i)) then 2
        else 0 endif -> rank(i);
    endfor;
    ;;; A stable selection: the lowest rank, then the least asked, then
    ;;; file order -- done n times over a list of at most fifty.
    until length(out) >= n or items == [] do
        lvars best = false, ba;
        for i in items do
            if not(best) or rank(i) < rank(best)
            or (rank(i) = rank(best) and asked(i) < ba) then
                i -> best; asked(i) -> ba;
            endif;
        endfor;
        quitunless(best);
        out <> [^best] -> out;
        [% for i in items do unless i == best then i endunless endfor %] -> items;
    enduntil;
enddefine;

;;; How many of a situation's phrases (false: of them all) can be asked
;;; as replies.
define lp_phrase_replies(sit) -> n;
    lvars sit, n;
    dlocal lp_phrase_say = "reply";
    length(lp_phrase_items(sit)) -> n;
enddefine;

define lp_phrase_listing();
    lvars st, n, r, t = lp_phrase_items(false), anyr = lp_phrase_replies(false) > 0;
    printf('\n  Scenarios (%p phrases in all):\n', [% length(t) %]);
    for st in lp_phrase_situations() do
        length(lp_phrase_items(st)) -> n;
        lp_phrase_replies(st) -> r;
        if r > 0 then
            printf('    %p  (%p, %p to reply with)\n', [% st, n, r %]);
        else
            printf('    %p  (%p)\n', [% st, n %]);
        endif;
    endfor;
    printf('\n  :phrases <scenario>           practise them, no clock\n');
    printf('  :attack [secs] <scenario>     the same against a clock: %p seconds each\n',
           [% ATTACK_SECS %]);
    if anyr then
        printf('  add  say,  understand  or  reply  to choose how they are asked\n');
        printf('  reply: you are shown what someone says to you, and pick your answer\n');
    else
        printf('  add  say  or  understand  to choose the direction\n');
    endif;
enddefine;


;;; Parse `[secs] [scenario] [say|understand]`, in any order.  Returns
;;; (ok, secs, scenario, say).  A word that is none of those is refused
;;; by name and not skipped: "tran" turning into "every scenario" is
;;; a round the student did not ask for.
define lp_phrase_args(arg, timed) -> (ok, secs, sit, say);
    lvars arg, timed, ok = true, secs = false, sit = false, w, rest = arg, a2, n,
          say = (lp_lang == "en");
    if timed then ATTACK_SECS -> secs endif;
    until rest = '' do
        lp_split2(rest) -> (w, a2);
        a2 -> rest;
        lp_lower(w) -> w;
        strnumber(w) -> n;
        if n and timed and isinteger(n) then
            if n < ATTACK_MIN or n > ATTACK_MAX then
                printf('  %p to %p seconds, please.\n', [% ATTACK_MIN, ATTACK_MAX %]);
                false -> ok; return;
            endif;
            n -> secs;
        elseif w = 'say' then true -> say;
        elseif w = 'reply' or w = 'answer' then "reply" -> say;
        elseif w = 'understand' or w = 'hear' then false -> say;
        elseif member(consword(w), lp_phrase_situations()) then consword(w) -> sit;
        else
            printf('  There is no "%p" here.\n', [^w]);
            false -> ok; return;
        endif;
    enduntil;
enddefine;

define lp_phrase_round(secs, sit, say);
    lvars secs, sit, say, items, item, n = 0, nright = 0,
          nlate = 0, nwrong = 0, nskip = 0, rights = [], missed = [], q, t, l;
    dlocal lp_phase = "practice", lp_allow_later = false,
           lp_phrase_say = say, lp_limit_ms = (secs and secs * 1000);
    ;;; After the direction is set: whether a phrase can be asked depends
    ;;; on which way, and a phrase that cannot would end the round.
    lp_phrase_items(sit) -> items;
    if items == [] then
        printf('  No %p to practise%p.\n',
               [% if say == "reply" then 'replies' else 'phrases' endif,
                  if sit then ' in ' <> (sit sys_>< '') else '' endif %]);
        return;
    endif;
    lp_phrase_pick(items, ROUND_SIZE) -> items;
    printf('\n  %p: %p phrase(s)%p, %p.\n',
           [% if secs then 'TIME ATTACK' else 'Phrase practice' endif,
              length(items),
              if sit then ' -- ' <> (sit sys_>< '') else '' endif,
              if say == "reply" then 'what do you say back'
              elseif say then 'say it' else 'what does it mean' endif %]);
    if secs then
        printf('  %p seconds for each.  No answer in time is wrong.\n', [% secs %]);
    endif;
    printf('  Nothing here changes your level or your reviews.\n');
    for item in items do
        quitunless(lp_drill(item, "read"));
        nextunless(lp_last_outcome);
        n + 1 -> n;
        lp_last_outcome -> q;
        if q == "right" then nright + 1 -> nright; rights <> [^lp_last_ms] -> rights
        elseif q == "late" then nlate + 1 -> nlate
        elseif q == "skip" then nskip + 1 -> nskip
        else nwrong + 1 -> nwrong endif;
        unless q == "right" then missed <> [^item] -> missed endunless;
    endfor;
    returnif(n == 0);
    printf('\n  %p of %p right', [% nright, n %]);
    if secs then
        printf(' inside %p s', [% secs %]);
        if nlate > 0 then printf(' -- %p out of time', [% nlate %]) endif;
        if rights /== [] then
            syssort(rights, nonop <) -> l;
            printf('.\n  Right answers took %p s at the quickest, %p s in the middle',
                   [% lp_secs(hd(l)), lp_secs(l(((length(l) + 1) div 2))) %]);
        endif;
    endif;
    printf('.\n');
    if missed /== [] then
        printf('\n  Again, these:\n');
        for item in missed do
            lp_any_form(item) -> t;
            if say == "reply" and lp_cues(item) /== [] then
                printf('    %p\n', [% lp_any_form(hd(lp_cues(item))) %]);
                printf('      -> %p   %p\n',
                       [% t, lp_gloss_of(item, if lp_ilang(item) == "ja" then "en" else "ja" endif) %]);
            else
                printf('    %p   %p\n',
                       [% t, lp_gloss_of(item, if lp_ilang(item) == "ja" then "en" else "ja" endif) %]);
            endif;
        endfor;
        printf('  Run it again: those come first.\n');
    elseif secs and secs > 3 then
        printf('  All in time.  Try :attack %p.\n', [% max(ATTACK_MIN, secs - 2) %]);
    endif;
enddefine;

define lp_phrase_command(arg, timed);
    lvars arg, timed, ok, secs, sit, say;
    if lp_phrase_items(false) == [] then
        printf('  There are no phrases for %p yet.\n', [^lp_lang]);
        return;
    endif;
    if arg = '' and not(timed) or arg = '?' or arg = 'list' then
        lp_phrase_listing(); return;
    endif;
    lp_phrase_args(arg, timed) -> (ok, secs, sit, say);
    unless ok then lp_phrase_listing(); return endunless;
    lp_phrase_round(secs, sit, say);
enddefine;

;;; WHAT TO WORK ON, BY NAME.  "64% within 2000ms" tells a student they
;;; are slow and not at what; the criterion is held by particular kana,
;;; and those are what the next sitting can do something about.  For
;;; each measured criterion of this rung: the items whose latest review
;;; was slow or wrong, and how many have not been reviewed this period.
;;; Nothing is printed for a criterion with nothing to name.
define lp_status_work();
    lvars e, c, ms, items, m, x, said = false, shown, n, rows = [];
    for e in lp_exits do
        nextunless(hd(e) == lp_lang and hd(tl(e)) == lp_level);
        hd(tl(tl(e))) -> c; hd(tl(tl(tl(tl(e))))) -> ms;
        nextif(prolog_complexterm(c)
               and member(prolog_functor(c), [vocabulary kanji coverage]));
        lp_criterion_items(c) -> items;
        nextif(items == []);
        lp_goal_ms(ms) -> ms;
        lvars acc, fast, rd, misses;
        lp_measure_latest(items, ms, lp_period_start)
            -> (acc, fast, rd, misses);
        length(items) - rd - lp_settled_count(items) -> n;
        nextif(misses == [] and n <= 0);
        ;;; Nothing reviewed yet is already what the line above says;
        ;;; repeating every criterion here buried the ones with a name.
        nextif(misses == [] and rd == 0);
        unless said then
            printf('\n    To work on (slow or missed last time) -- :drill practises them:\n');
            true -> said;
        endunless;
        ;;; A set of one is the criterion itself: naming the item again
        ;;; says nothing, so say only what went wrong with it.
        [% for m in misses do
               if m(2) == "right" then 'slow' else m(2) sys_>< '' endif
               -> x;
               if length(items) == 1 then x
               elseif m(2) == "right" then lp_any_form(m(1)) sys_>< ''
               else (lp_any_form(m(1)) sys_>< '') <> ' ' <> x
               endif
           endfor %] -> shown;
        printf('      %p: ', [% lp_crit_plain(c) %]);
        if shown /== [] then
            for x in shown do printf('%p  ', [^x]) endfor;
        endif;
        if n > 0 then
            printf('(%p not reviewed yet this month)', [^n]);
        endif;
        printf('\n');
    endfor;
enddefine;

define lp_status();
    lvars r;
    printf('\n  %p, learning %p -- %p level, month %p\n',
           [% lp_display or (lp_user sys_>< ''),
              if lp_lang == "ja" then 'Japanese' elseif lp_lang == "en" then 'English'
              else lp_lang endif,
              lp_level_title(lp_level), lp_period_n %]);
    printf('    learning for: %p%p\n',
           [% lp_goal(),
              if lp_goal_set_for() then ''
              else ' (a guess -- :goal tells me)' endif %]);
    printf('\n    To finish this level:\n');
    for r in lp_status_rows() do
        printf('    %p: %p\n', [% lp_crit_plain(r(1)), lp_status_text(r) %]);
    endfor;
    if lp_goal() == "travel" or lp_goal() == "business" then
        lvars pr, ph, pt;
        lp_phrase_counts() -> (pr, ph, pt);
        if pt > 0 then
            printf('    phrases for %p: %p of %p read, %p by ear\n',
                   [% if lp_goal() == "travel" then 'the trip' else 'work' endif,
                      pr, pt, ph %]);
            lvars un, ul;
            lp_phrase_unsaid() -> (un, ul);
            if un > 0 then
                printf('      %p of them have no sound yet, so they wait to be read:\n', [^un]);
                printf('      ./langpop --audio %p   makes it\n', [^ul]);
            endif;
        endif;
    endif;
    lvars trust = lp_place_on_trust();
    if trust > 0 then
        printf('    taken as known from your placement, still to be checked: %p\n',
               [^trust]);
    endif;
    lp_status_work();
    lvars lpassed, lmet, lunmet, lexcused, aside = lp_goal_aside(), q;
    lp_level_state() -> (lpassed, lmet, lunmet, lexcused);
    [% for q in lexcused do unless member(q, aside) then q endunless endfor %]
        -> lexcused;
    if aside /== [] then
        printf('    not needed for your goal (%p): %p\n',
               [% lp_goal(), lp_crit_list(aside) %]);
    endif;
    if lexcused /== [] then
        ;;; By name, every time.  Excusing something without saying so
        ;;; would be the comfortable averaging the tiers exist to prevent.
        printf('    not checked on this machine, so not holding you back: %p\n',
               [% lp_crit_list(lexcused) %]);
    endif;
    ;;; Able to, and not doing it: said, so that "0 of 50 by ear" is not
    ;;; read as fifty words nobody has learned.
    if lp_hear_able() and not(lp_can_hear()) then
        printf('    listening is waiting: %p\n',
               [% if not(lp_sound) then 'sound is off -- :audio on brings it back'
                  else 'your sound is muted or turned right down' endif %]);
    endif;
    if lpassed then
        printf('    %p is finished%p\n',
               [% lp_level_title(lp_level),
                  if lp_level_next() then
                      ' -- ' sys_>< lp_level_title(lp_level_next()) sys_>< ' is next'
                  else ' -- and it is the top of the ladder' endif %]);
    elseif lunmet /== [] and lmet /== [] then
        ;;; Only when some are done: with none met, it is the table again.
        printf('    still to do before %p is finished: %p\n',
               [% lp_level_title(lp_level), lp_crit_list(lunmet) %]);
    endif;
    printf('    %p new things ready to learn', [% length(lp_plan()) %]);
;;; `owed` and not `rev`, which is a procedure in this language.
    lvars owed = lp_review_count();
    if owed > 0 then printf(', and %p to review', [% owed %]) endif;
    printf('\n');
    ;;; Nothing owed today is not the same as nothing left to do, and a
    ;;; student who has just mastered everything in sight should be told
    ;;; when to come back rather than left to wonder.
    lvars soon = lp_review_soonest();
    if owed == 0 and soon and soon > 0 then
        printf('    nothing owed today -- the next review comes round in %p day(s)\n',
               [% max(1, round(soon / lp_day_ms)) %]);
    endif;
    ;;; HOW THE MONTH HAS ACTUALLY GONE, and a schedule only if it has
    ;;; gone badly.  The offer is built out of what this student has
    ;;; already managed -- see lp_schedule_advice -- so it is something
    ;;; they have proved they can do rather than an ideal they have just
    ;;; failed to meet.
    lvars worked, elapsed, adv = lp_schedule_advice();
    lp_period_worked() -> (worked, elapsed);
    if elapsed > 1 then
        printf('    %p of the last %p days had some study in them\n',
               [% worked, elapsed %]);
    endif;
    if adv then
        if     adv(1) == "daily" then
            printf('    a suggestion: %p minutes a day would keep up with it\n',
                   [% adv(3) %]);
        elseif adv(1) == "weekly" then
            printf('    a suggestion: %p sittings a week, %p minutes each\n',
                   [% adv(2), adv(3) %]);
        else
            printf('    a suggestion: %p sittings this month, %p minutes each\n',
                   [% adv(2), adv(3) %]);
        endif;
    endif;
    ;;; What was helping, if anything was not.  A number read without
    ;;; this is a number of unknown strictness, which is the whole
    ;;; argument for letting the aids be switched off at all.
    lvars off = [% lvars a; for a in lp_aid_names() do
                       unless lp_aid(a) then a endunless endfor %];
    if off /== [] then
        printf('    switched off by choice: %p\n', [^off]);
    endif;
    if lp_later_n > 0 or lp_pending /== [] then
        printf('    %p put off this session, %p still to come round again\n',
               [% lp_later_n, length(lp_pending) %]);
    endif;
enddefine;


;;; ------------------------------------------------------------- the audit
;;; Can this criterion be met at all, with the content the graph actually
;;; holds?
;;;
;;; --check answers a different question: it proves the graph is
;;; internally consistent -- no cycle, no dangling prerequisite, every
;;; item on a rung that exists.  A ladder can pass that and still be
;;; unclimbable, because consistency says nothing about whether there is
;;; enough to learn.  `exit(ja, n1, kanji(2230, read), ...)` is perfectly
;;; consistent against 103 kanji; it is simply unreachable, and nothing
;;; said so.
;;;
;;; This is the same move imp_verify makes for the importer: read back
;;; what is there and compare it against what was claimed, rather than
;;; trusting that writing it worked.  A rung with no door was found by
;;; hand once already (en/a1 had no exit criterion at all).  Found by
;;; hand means found by luck.
;;;
;;; Four verdicts, and they mean different things to whoever reads them:
;;;
;;;   ok           enough askable content exists to satisfy it
;;;   thin         measurable, and over so few items that passing it
;;;                says very little -- the Goodhart case, stated
;;;   short        measurable, but there is not enough content yet
;;;                -- a curation number, not a bug
;;;   no probe     the item set exists and nothing in it can be asked
;;;                -- a bug, or an unbuilt import
;;;   needs audio  the channel is outside VERIFIABLE
;;;                -- a limit of this build, recorded in
;;;                docs/langpop-pronunciation.md
;;;   unmeasured   nothing measures this criterion at all
;;;                -- the correct verdict for coverage/2
;;;
;;; Only `short` is allowed to be large.  The others are each a claim the
;;; ladder makes and cannot cash.

;;; Fewer askable items than this and a percentage over them is not a
;;; measurement, it is an anecdote.  Three is the smallest number that
;;; can disagree with itself.
lconstant AUDIT_THIN = 3;

define lp_pad(x, n) -> s;
    lvars x, n, s = x sys_>< '';
    until length(s) >= n do s <> ' ' -> s enduntil;
enddefine;

;;; Is there a probe for this item on this channel?
;;;
;;; lp_question/1 takes no channel: it asks about the item on its GATE
;;; channel and lp_drill records there, so a word's `hear` belief can
;;; only ever be moved by an assignment.  That is why the channel has to
;;; match lp_primary and not merely be one of lp_channels -- the first
;;; version of this reported vocabulary(50, hear) as askable, which is
;;; exactly the comfortable answer channels were introduced to stop.
;;; UPDATED when the listening question arrived.  The comment above was
;;; right about the old code and is now the history: lp_question takes a
;;; channel, so `hear` is askable on a word when a voice is installed and
;;; the sound is cached -- and lp_drillable_on answers exactly that,
;;; which is why this no longer needs to know anything about channels
;;; beyond asking.
define lp_probeable(item, ch) -> yes;
    lvars item, ch, yes = false;
    returnunless(lp_verifiable(ch));
    returnunless(member(ch, lp_channels(item)));
    lp_drillable_on(item, ch) -> yes;
enddefine;

;;; WOULD IT BE ASKABLE IF EVERYTHING WERE RENDERED.
;;;
;;; The audit has been saying one word about two facts.  A listening
;;; criterion reads `short by 737`, and `short` is defined in this file's
;;; own legend as CURATION -- the criterion works, the content is thin.
;;; For ja/n5 that was never true: 823 words are there, every one of them
;;; has kana, and the entire shortfall is that nobody has run
;;; `--audio n5` on this machine.  One of those is a month of reading
;;; dictionaries and the other is one command, and the report could not
;;; tell them apart.
;;;
;;; This is NOT answered by relaxing lp_hear_question, which wants the
;;; wav already cached and is right to: a student waiting on a model load
;;; mid-question is a tutor that feels broken.  It is answered by asking
;;; the question the cache is not part of -- is there something to say,
;;; and would the question build around it once it was said.
define lp_renderable(item, ch) -> yes;
    lvars item, ch, yes = false, text, why, shape, pr, p;
    returnunless(lp_verifiable(ch));
    returnunless(member(ch, lp_channels(item)));
    ;;; Every channel but hearing is waiting on no renderer at all, so
    ;;; there renderable and askable are the same question.
    returnunless(ch == "hear")(lp_probeable(item, ch) -> yes);
    returnunless(lp_audio_loaded);
    ;;; A number heard: its texts are written out in count.p, so there is
    ;;; always something to say once the voice is there.
    if lp_kind(item) == "counter" then
        (lp_count_hear_part(item) /== false) -> yes;
        return;
    endif;
    ;;; A contrast has no written form of its own -- it is not a word --
    ;;; so it is asked through the two words it keeps apart, and what has
    ;;; to be sayable is them.
    if lp_kind(item) == "sound" or lp_kind(item) == "confusion" then
        lp_pair_item(item) -> pr;
        returnunless(pr);
        for p in pr do
            lp_audio_text(p) -> (text, why);
            returnif(why);
        endfor;
        true -> yes;
        return;
    endif;
    lp_audio_text(item) -> (text, why);
    returnif(why);
    ;;; And the question must have a shape for the sound to go into.  A
    ;;; counting probe is deliberately not turned into a listening
    ;;; question -- "how many beats in what you just heard" is a real
    ;;; question but a different one -- so an item whose reading question
    ;;; is one of those would stay unaskable however much was rendered.
    lp_question(item, lp_primary(item)) -> (shape, , , );
    (shape == "type" or shape == "pick") -> yes;
enddefine;

;;; CAN THIS BUILD ASK ABOUT IT AT ALL, on any channel it has.  One item
;;; at a time, which is what a criterion measured over a set needs: a set
;;; where not one member can be asked is not a student's failure, it is
;;; the tool's, and lp_status_rows says so rather than printing 0%.
define lp_askable_here(item) -> yes;
    lvars item, ch, yes = false;
    for ch in lp_channels(item) do
        if lp_probeable(item, ch) then true -> yes; return endif;
    endfor;
enddefine;

;;; How many DIFFERENT questions this item can be asked.  One, for
;;; anything with a written form; for a skill whose probe is generated,
;;; as many as there is material in the graph.
define lp_probe_breadth(item) -> n;
    lvars item, n = 1;
    if lp_kind(item) == "skill" and lp_probe_of(item) then
        length(lp_probe_material(item)) -> n;
    elseif lp_kind(item) == "confusion" and lp_mix_of(item) then
        ;;; Two, and not the one pair: a confusion is asked from either
        ;;; side -- which word means 米, and which means シラミ -- and
        ;;; they are two different questions to a learner who has
        ;;; learned only one of the two words.
        2 -> n;
    elseif lp_kind(item) == "manner" then
        length(lp_manner_asks(item)) -> n;
    elseif lp_kind(item) == "counter" and lp_counts(item) then
        ;;; A counter is asked with a different number each time: as
        ;;; many questions as its practice range has numbers, and a date
        ;;; sum has more than anyone will answer.
        if lp_counts(item) == "calendar" then 1000 -> n
        elseif lp_count_hear_part(item) then
            0 -> n;
            lvars g;
            for g in lp_count_hear_set(lp_count_hear_part(item)) do
                n + length(g) -> n
            endfor;
        elseif lp_count_known(lp_counts(item)) then
            lvars plo, phi;
            lp_count_practice(lp_counts(item)) -> (plo, phi);
            phi - plo + 1 -> n;
        endif;
    elseif lp_kind(item) == "sound" and lp_pairs_of(item) /== [] then
        ;;; One question per confusion pair, which is why four pairs were
        ;;; written for most contrasts: AUDIT_THIN is three.
        length(lp_pairs_of(item)) -> n;
    endif;
enddefine;

;;; Items of a countable kind at this level or below, in this language.
;;; Cumulative, because the criteria are: kanji(2230) at N1 means every
;;; kanji through N1 and not 2230 more of them.
define lp_audit_pool(kind, level) -> items;
    lvars kind, level, i, top = lp_level_index(level), items = [];
    for i in lp_items do
        nextunless(lp_ilang(i) == lp_lang);
        nextunless(lp_level_index(lp_ilevel(i)) >= 0
                   and lp_level_index(lp_ilevel(i)) <= top);
        if (if kind == "kanji" then
                lp_kind(i) == "grapheme" and lp_form_of(i, "kanji")
            else lp_kind(i) == kind endif) then
            conspair(i, items) -> items
        endif;
    endfor;
enddefine;

;;; One criterion: {verdict have askable want}.  `want` is false for a
;;; criterion that is not a count, where the question is whether the set
;;; can be asked at all rather than whether there is enough of it.
;;; `silent` is how many items of an ITEM-SET criterion cannot be asked
;;; about at all.  It exists because the breadth change cost the reader
;;; something: askable counts distinct QUESTIONS, so `12 29` for
;;; sound_contrasts looks like full coverage when four of the twelve
;;; contrasts have no confusion pair and no question.  The verdict is
;;; unchanged and deliberately so -- accuracy is measured over the
;;; answers given, which is the argument in the branch below -- but a
;;; criterion measured over part of its set now says which part.
;;; How many of a pool would be askable once the voice had been run
;;; over it.  Its own procedure because the arm it is called from is an
;;; expression, and because it must not be counted unless the criterion
;;; has already failed -- it asks lp_question of every item in the pool.
define lp_count_renderable(pool, ch) -> n;
    lvars pool, ch, i, n = 0;
    for i in pool do if lp_renderable(i, ch) then n + 1 -> n endif endfor;
enddefine;

define lp_audit_one(crit, level) -> (verdict, have, askable, want, silent);
    lvars crit, level, f, i, pool, items, ch, n = 0;
    false -> want; 0 -> silent;
    if prolog_complexterm(crit) then prolog_functor(crit) else crit endif -> f;
    if f == "vocabulary" or f == "kanji" then
        prolog_full_deref(prolog_arg(1, crit)) -> want;
        prolog_deref(prolog_arg(2, crit)) -> ch;
        lp_audit_pool(if f == "kanji" then "kanji" else "word" endif,
                      level) -> pool;
        length(pool) -> have;
        for i in pool do if lp_probeable(i, ch) then n + 1 -> n endif endfor;
        n -> askable;
        if not(lp_verifiable(ch)) then "needs_audio"
        elseif askable >= want then "ok"
        ;;; Short is curation.  This is the case that is not: the content
        ;;; is there and unsaid, which is one command and not a month.
        ;;; Counted only on the failing branch, because it asks lp_question
        ;;; of every item in the pool.
        elseif lp_count_renderable(pool, ch) >= want then "unrendered"
        else "short"
        endif -> verdict;
    elseif f == "coverage" then
        ;;; Coverage is measured in PERCENTAGE POINTS, not items: `have`
        ;;; is how many words carry a frequency and `askable` is how far
        ;;; a student could get with all of them, so `short by 89` reads
        ;;; as points of coverage.  A second set of columns for one
        ;;; criterion family would be worse.
        lvars axis = prolog_deref(prolog_arg(1, crit)), frac, nw, scale, ch;
        prolog_full_deref(prolog_arg(2, crit)) -> want;
        round(want * 100) -> want;
        lp_cov_channel(axis) -> ch;
        lp_coverage(ch, true) -> (frac, nw, scale);
        lp_freq_count() -> have;
        round(frac * 100) -> askable;
        lvars rfrac;
        if     not(scale)             then "unmeasured"
        elseif not(lp_verifiable(ch)) then 0 -> askable; "needs_audio"
        elseif askable >= want        then "ok"
        else
            lp_coverage(ch, "renderable") -> (rfrac, , );
            if round(rfrac * 100) >= want then "unrendered" else "short" endif
        endif -> verdict;
    else
        ;;; An item-set criterion: recognise/1, skill/1.  Accuracy is
        ;;; measured over the answers given, so an item nobody can be
        ;;; asked about does not cap the percentage -- it leaves
        ;;; the measurement without a trace, which is worse.  Both numbers
        ;;; are reported so that a criterion measured over part of its set says so.
        lp_criterion_items(crit) -> items;
        length(items) -> have;
        lvars audible = 0, rend = 0;
        for i in items do
            unless lp_probeable(i, lp_primary(i)) then
                silent + 1 -> silent;
                ;;; Unaskable, but only for want of a render: the twelve
                ;;; English contrasts are this case the moment an English
                ;;; voice exists and nothing has been said in it yet.
                if lp_renderable(i, lp_primary(i)) then rend + 1 -> rend endif;
            endunless;
            if lp_probeable(i, lp_primary(i)) then
                ;;; DISTINCT QUESTIONS, not items.  A skill with a
                ;;; generated probe is one item that can be asked about
                ;;; forty words, and counting it as one would call the
                ;;; criterion thin when it is not.  The reverse matters
                ;;; more: when the material runs to a single word, the
                ;;; criterion IS thin, and nothing else would say so --
                ;;; skill(mora_sokuon) has exactly one pre-school word
                ;;; with a small っ in it.
                n + lp_probe_breadth(i) -> n
            elseunless lp_verifiable(lp_primary(i)) then
                audible + 1 -> audible
            endif;
        endfor;
        n -> askable;
        ;;; Nothing askable, and every item of the set sits on a channel
        ;;; this build cannot check: that is the audio limit and not a
        ;;; missing probe.  sound_contrasts was reported as a bug the
        ;;; first time this ran, which is wrong -- the probe is not
        ;;; missing, the microphone is.
        if     have == 0                     then "unmeasured"
        elseif askable == 0 and audible == have then "needs_audio"
        elseif askable == 0 and rend > 0     then "unrendered"
        elseif askable == 0                  then "no_probe"
        elseif askable < AUDIT_THIN          then "thin"
        else                                      "ok"
        endif -> verdict;
    endif;
enddefine;

;;; Every criterion on every rung of every ladder.  Deliberately not
;;; restricted to the current language or level: a ladder is hollow in
;;; places nobody is standing, and those are the places that need
;;; curating.
define lp_audit() -> rows;
    lvars e, rows = [], lang, level, crit, verdict, have, askable, want;
    dlocal lp_lang, lp_level;
    for e in lp_exits do
        hd(e) -> lang; hd(tl(e)) -> level; hd(tl(tl(e))) -> crit;
        lang -> lp_lang; level -> lp_level;
        lvars silent;
        lp_audit_one(crit, level) -> (verdict, have, askable, want, silent);
        rows <> [{% lang, level, crit, verdict, have, askable, want, silent %}]
            -> rows;
    endfor;
enddefine;

;;; ------------------------------------------------------- the rungs
;;; A criterion at a time is not enough.  --audit walks lp_exits, so a
;;; rung that declares NO criterion produces no rows and is invisible in
;;; the report -- which is how en/a1 came to be a room with no door and
;;; had to be found by hand, and how en/c1 still is.
;;;
;;; A rung is left by meeting EVERY criterion on it, so it is exitable
;;; only if every one of them is reachable.  One criterion that nothing
;;; can measure closes the rung as surely as having none.
;;;
;;; The verdict names the WORST blocker, in the order of whose problem
;;; it is: a rung with no exit is a bug in the ladder, an unmeasured
;;; criterion is a hole in the design, short is curation, and needs
;;; audio is a limit of this build that is written down elsewhere.
;;; From the criteria rows, which the caller passes in.  This used to
;;; call lp_audit() once per rung, inside the loop over the ladders, so
;;; --audit ran the whole audit thirteen times and took half a minute.
define lp_audit_rungs_of(crows) -> rows;
    lvars crows, l, r, rows = [], lang, level, n, verdict, seen;
    for l in lp_ladders do
        hd(l) -> lang; hd(tl(tl(l))) -> level;
        [] -> seen; 0 -> n;
        for r in crows do
            nextunless(r(1) == lang and r(2) == level);
            n + 1 -> n;
            unless member(r(4), seen) then seen <> [% r(4) %] -> seen endunless;
        endfor;
        if     n == 0                        then "no_exit"
        elseif member("no_probe", seen)      then "no_probe"
        elseif member("unmeasured", seen)    then "unmeasured"
        elseif member("short", seen)         then "short"
        ;;; BELOW short and ABOVE needs_audio, which is where it belongs
        ;;; on both sides.  It blocks the rung as surely as short does --
        ;;; the channel is verifiable, so the engine does not excuse the
        ;;; criterion and the student does not go up -- but it is not a
        ;;; hole in the content, and a reader who cannot tell the two
        ;;; apart will go looking for words that are already there.
        elseif member("unrendered", seen)    then "unrendered"
        elseif member("needs_audio", seen)   then "needs_audio"
        elseif member("thin", seen)          then "thin"
        else                                      "ok"
        endif -> verdict;
        rows <> [{% lang, level, n, verdict %}] -> rows;
    endfor;
enddefine;

define lp_audit_rungs() -> rows;
    lp_audit_rungs_of(lp_audit()) -> rows;
enddefine;

;;; A RUNG BLOCKED ONLY BY AUDIO CAN STILL BE LEFT, and saying "not yet"
;;; of it contradicted the engine, which excuses a criterion nothing here
;;; can measure and moves the student up.  Two different questions were
;;; being answered with one word: can this rung be left (yes), and will
;;; everything on it have been measured when it is (no).  Both are worth
;;; printing and only the first is a blocker.
define lp_audit_rungs_show(crows);
    lvars crows, r, rows = lp_audit_rungs_of(crows), bad = 0, excused = 0;
    printf('\n  %p%p%p%p\n',
           [% lp_pad('lang', 6), lp_pad('level', 11),
              lp_pad('criteria', 10), 'can it be left?' %]);
    for r in rows do
        if     r(4) == "ok" then
        elseif r(4) == "needs_audio" then excused + 1 -> excused;
        else bad + 1 -> bad;
        endif;
        printf('  %p%p%p%p\n',
               [% lp_pad(r(1), 6), lp_pad(r(2), 11), lp_pad(r(3), 10),
                  if r(4) == "ok" then 'yes'
                  elseif r(4) == "no_exit" then 'NO -- it declares no exit criterion'
                  elseif r(4) == "unrendered" then
                      'not yet -- but only for want of running --audio here'
                  elseif r(4) == "needs_audio" then
                      'yes -- with an audio criterion excused, so partly unmeasured'
                  else 'not yet -- ' <> (r(4) sys_>< '') endif %]);
    endfor;
    printf('\n  %p of %p rungs can be left as the graph stands',
           [% length(rows) - bad, length(rows) %]);
    if excused > 0 then
        printf(', %p of them with something nothing here can measure', [% excused %]);
    endif;
    printf('.\n');
enddefine;

define lp_audit_show();
    lvars r, rows = lp_audit(), v, tot = newproperty([], 8, 0, "perm"), k;
    printf('\n  %p exit criteria over %p ladder levels.\n',
           [% length(rows), length(lp_ladders) %]);
    printf('\n  %p%p%p%p%p%p\n',
           [% lp_pad('lang', 6), lp_pad('level', 11),
              lp_pad('criterion', 26), lp_pad('have', 6),
              lp_pad('askable', 9), 'verdict' %]);
    for r in rows do
        r(4) -> v;
        tot(v) + 1 -> tot(v);
        printf('  %p%p%p%p%p%p%p\n',
               [% lp_pad(r(1), 6), lp_pad(r(2), 11),
                  lp_pad(lp_term_str(r(3)), 26), lp_pad(r(5), 6),
                  lp_pad(r(6), 9), v,
                  if v == "short" or v == "unrendered"
                  then ' by ' <> ((r(7) - r(6)) sys_>< '')
                  elseif r(8) > 0 then
                      ;;; Not a different verdict: the same one, with the
                      ;;; part of the set it does not reach.
                      ' -- ' <> (r(8) sys_>< '') <> ' of ' <> (r(5) sys_>< '')
                      <> ' cannot be asked'
                  else '' endif %]);
    endfor;
    printf('\n');
    for k in [ok thin short unrendered no_probe needs_audio unmeasured] do
        if tot(k) > 0 then printf('  %p %p\n', [% tot(k), k %]) endif;
    endfor;
    ;;; Said plainly, because the three are not the same problem and a
    ;;; single "N failing" would hide which of them anyone can fix.
    lp_audit_rungs_show(rows);
    printf('\n  thin        = passes on fewer than %p askable items\n', [^AUDIT_THIN]);
    printf('  short       = curation: the criterion works, the content is thin\n');
    printf('  unrendered  = the content is there and unsaid: run --audio <level>\n');
    printf('  no probe    = a criterion nothing can ask about -- a bug, or an unbuilt import\n');
    printf('  needs audio = outside VERIFIABLE; see docs/langpop-pronunciation.md\n');
    printf('  unmeasured  = nothing measures it at all\n');
    printf('  "N of M cannot be asked" = an item-set criterion whose accuracy\n');
    printf('                is measured over part of its set -- see lp_audit_one\n');
enddefine;

define lp_why(item);
    lvars item, answers, a;
    unless lp_kind(item) then printf('  I have no item called %p.\n', [^item]); return endunless;
    printf('\n  %p  (%p, %p, %p)\n',
           [% lp_any_form(item), lp_kind(item), lp_ilevel(item),
              lp_term_str(lp_isrc(item)) %]);
    if lp_gloss_of(item, "en") then printf('    %p\n', [% lp_gloss_of(item, "en") %]) endif;
    lp_ask(item, "why", 1) -> answers;
    if answers == [] then
        printf('    no prerequisites: this is a place to start\n');
    else
        for a in answers do printf('    %p\n', [% lp_term_str(a) %]) endfor;
    endif;
    printf('    belief %p on channel %p (mastery is %p)\n',
           [% lp_bel(item, lp_primary(item)), lp_primary(item), MASTERY %]);
enddefine;

;;; -------------------------------------------------- who is at the keyboard
;;; The student is whoever is using the computer, keyed by a username.  No
;;; password: this is a local tool and a password would only be theatre.
;;;
;;; The teacher is allowed to MISremember.  Offering the nearest name and
;;; being corrected is how a person recognises somebody, and the
;;; correction is kept, so the same wrong guess is never made twice.

;;; Edit distance, for recognising a name that was typed slightly wrong.
;;;
;;; Damerau-Levenshtein, not plain Levenshtein: an adjacent transposition
;;; counts as ONE edit.  That is not a refinement, it is the whole point
;;; of the tolerance -- plain Levenshtein charges two for "bsmiht" against
;;; "bsmith", which is outside the budget for a six-letter name, so the
;;; single commonest typo a returning student makes was the one case that
;;; got no guess at all.
;;;
;;; A full table rather than two rolling rows, because the transposition
;;; rule reaches back two of each.  A roll holds a handful of students on
;;; somebody's own machine, so this runs a few dozen times at
;;; registration and never again.
define lp_edit(a, b) -> d;
    lvars a, b, la = length(a), lb = length(b), t, i, j, c, d;
    returnif(la == 0)(lb -> d);
    returnif(lb == 0)(la -> d);
    newarray([0 ^la 0 ^lb], 0) -> t;
    for i from 0 to la do i -> t(i, 0) endfor;
    for j from 0 to lb do j -> t(0, j) endfor;
    for i from 1 to la do
        for j from 1 to lb do
            if subscrs(i, a) == subscrs(j, b) then 0 else 1 endif -> c;
            min(min(t(i - 1, j) + 1, t(i, j - 1) + 1), t(i - 1, j - 1) + c)
                -> t(i, j);
            if i > 1 and j > 1
            and subscrs(i, a) == subscrs(j - 1, b)
            and subscrs(i - 1, a) == subscrs(j, b) then
                min(t(i, j), t(i - 2, j - 2) + 1) -> t(i, j);
            endif;
        endfor;
    endfor;
    t(la, lb) -> d;
enddefine;

;;; How wrong a name may be and still be the same person.  Proportional,
;;; because one wrong letter in "dk" is a different name while one wrong
;;; letter in "dkordsmeier" is a slip.
define lp_edit_tol(n) -> t;
    lvars n, t = n div 4;
    if t < 1 then 1 -> t endif;
enddefine;

;;; Split a name on whitespace.
define lp_split_name(str) -> l;
    lvars str, i, start = 0, len = length(str);
    [% for i from 1 to len + 1 do
           if i > len or subscrs(i, str) == `\s` then
               if start > 0 then substring(start, i - start, str) endif;
               0 -> start;
           elseif start == 0 then i -> start;
           endif;
       endfor %] -> l;
enddefine;

;;; Distance between two NAMES, which is not the same thing as distance
;;; between two strings.
;;;
;;; "Bob Smith" against "Bob White" is three edits apart and so outside
;;; any sane tolerance -- yet it is the exact confusion a person makes,
;;; because the two share a given name.  So the tokens are compared too,
;;; and a close token counts, with one added so that a whole-name match
;;; still wins over a shared first name.
;;;
;;; This will sometimes offer the wrong person of two who share a first
;;; name.  That is the behaviour being modelled, not a defect in it: the
;;; teacher says "Bob Smith?", is told no, and never says it again --
;;; which is what lp_refuse_guess is for.
define lp_name_dist(a, b) -> d;
    lvars a, b, ta, tb, x, y, dd;
    lp_edit(a, b) -> d;
    lp_split_name(a) -> ta;
    lp_split_name(b) -> tb;
    for x in ta do
        for y in tb do
            nextif(length(x) < 2 or length(y) < 2);
            lp_edit(x, y) + 1 -> dd;
            if dd < d then dd -> d endif;
        endfor;
    endfor;
enddefine;

;;; The nearest name on the roll to what was typed, or false.
;;;
;;; This used to compare the first three characters of the USERNAME and
;;; keep the first candidate it happened to meet -- and since it walked a
;;; property, "the first it happened to meet" was arbitrary.  With two
;;; students on the roll it guessed by hash order, which is not what its
;;; own comment promised.  Now it scores every candidate and takes the
;;; best, on the username AND on the display name if one was offered,
;;; because somebody who registered as dkords may well type David.
;;;
;;; Ties break alphabetically.  Not because that is the better guess, but
;;; because the guess has to be the same one every time: a teacher who
;;; asks "Bob Smith?" on Monday and "Bob White?" on Tuesday from the same
;;; keystrokes is not remembering, it is rolling dice.
define lp_roll_guess_full(user, typed_name) -> (other, display, why);
    lvars user, typed_name, r = lp_roll(), u = lp_norm(user sys_>< ''),
          nm = if typed_name then lp_norm(typed_name sys_>< '') else false endif,
          best = false, bd = false, bw = false, bscore = false;
    (false, false, false) -> (other, display, why);
    appproperty(r, procedure(k, v);
        lvars k, v, du, dn, score, w, refused, skip = false;
        returnif(k = u);                            ;;; that is the typed id
        ;;; a guess already refused by this student is never offered again
        for refused in lp_corrections do
            if isvector(refused) and length(refused) >= 1
            and (refused(1) sys_>< '') = (v sys_>< '') then
                true -> skip;
            endif;
        endfor;
        returnif(skip);
        lp_edit(u, lp_norm(k sys_>< '')) -> du;
        if du <= lp_edit_tol(max(length(u), length(k))) then
            du -> score; 'the username' -> w;
        else
            false -> score; false -> w;
        endif;
        if nm and v then
            lp_name_dist(nm, lp_norm(v sys_>< '')) -> dn;
            if dn <= lp_edit_tol(max(length(nm), length(v sys_>< '')))
            and (not(score) or dn < score) then
                dn -> score; 'the name' -> w;
            endif;
        endif;
        returnunless(score);
        if not(bscore) or score < bscore
        or (score == bscore and alphabefore(k, best)) then
            k -> best; v -> bd; w -> bw; score -> bscore;
        endif;
    endprocedure);
    returnunless(best);
    ;;; A WORD, because a student id is a word everywhere else in here
    ;;; (lp_user, lp_bkey, the profile path).  The roll's own keys are
    ;;; strings because they came back through JSON, and handing one of
    ;;; those out would make the caller's == comparisons fail --
    ;;; a word and a string with the same characters print identically.
    (consword(best sys_>< ''), bd, bw) -> (other, display, why);
enddefine;

;;; The two-result form the TUI has always called.
define lp_roll_guess(user) -> (other, display);
    lvars user, w;
    lp_roll_guess_full(user, false) -> (other, display, w);
enddefine;

;;; Remember that a guess was wrong, so it is not offered again.
define lp_refuse_guess(refused_display);
    lvars refused_display;
    conspair({% refused_display, lp_display %}, lp_corrections) -> lp_corrections;
enddefine;

define lp_yes(line);
    lvars line, s = lp_norm(line);
    s = 'y' or s = 'yes' or s = 'はい' or s = 'hai'
enddefine;

define lp_register(user, display, batch);
    lvars user, display, batch, guess_u, guess_d, line;
    user -> lp_user;
    if lp_load_profile(user) then
        printf('%p\n', [% lp_line('welcome_back') %]);
        printf('%p, is it not?  Level %p.\n', [% lp_display, lp_level %]);
        ;;; A language that was asked for and is not the one on file is
        ;;; a decision, so it is honoured -- and said out loud, because
        ;;; a student who typed the wrong flag should find that out now
        ;;; and not four questions in.  lp_levels_at holds the other
        ;;; language's rung exactly when the profile named a different
        ;;; one, so it is both the evidence that this happened and the
        ;;; figure worth quoting: nothing was lost, it is being kept.
        lvars othr = if lp_lang == "ja" then "en" else "ja" endif;
        if lp_lang_asked and lp_levels_at(othr) then
            printf('  (%p this session, as you asked.  %p is where you\n',
                   [% lp_lang, lp_levels_at(othr) %]);
            printf('  were in %p, and it is kept.)\n', [^othr]);
        endif;
        ;;; A profile from before the question existed.  Said, not
        ;;; asked: somebody back for their reviews did not sit down to
        ;;; fill in a form, and one line costs them nothing.
        unless lp_goal_set_for() or batch then
            printf('  (I never asked what you are learning for.  :goal, when you like.)\n');
        endunless;
        return;
    endif;
    lp_greet();
    lp_roll_guess(user) -> (guess_u, guess_d);
    if guess_d and not(batch) then
        printf('Ah -- %p?  (y/n) ', [^guess_d]);
        sysflush(popdevout);
        lp_readline() -> line;
        if line /== termin and lp_yes(line) then
            guess_u -> lp_user;              ;;; already a word
            lp_load_profile(lp_user).erase;
            printf('%p\n', [% lp_line('welcome_back') %]);
            return;
        endif;
        printf('My mistake.  And your name?  ');
        sysflush(popdevout);
        lp_readline() -> line;
        if line /== termin then lp_trim(line) -> display endif;
        conspair({% guess_d, display %}, lp_corrections) -> lp_corrections;
    elseif not(display) and not(batch) then
        printf('And your name?  ');
        sysflush(popdevout);
        lp_readline() -> line;
        if line /== termin then lp_trim(line) -> display endif;
    endif;
    unless display then user sys_>< '' -> display endunless;
    display -> lp_display;
    lp_roll_add(user, display);
    printf('%p, then.  We begin at %p.\n', [% lp_display, lp_level %]);
    ;;; After the name, before the first question.  Not in batch: a
    ;;; script has nobody to answer, and never asked is a state.
    unless batch then lp_goal_ask(); lp_before_ask() endunless;
enddefine;

;;; ----------------------------------------------------------------- cards
;;; card.p is loaded on demand: a session that never asks for a card pays
;;; nothing for it, and the TUI works unchanged if the file is absent.
vars lp_card_loaded = false;

;;; ----------------------------------------------- how hard to look at
;;; THE STROKE COUNT IS ALREADY IN THE GRAPH.  kanjidic2 carries it and
;;; the importer keeps it -- `rank(k_8a9e, strokes, 14)` -- so the
;;; question "is this glyph too detailed for a terminal cell?" is
;;; answered from a fact that has been sitting in the tree since the
;;; first import, and no new curation is needed to ask it.
;;;
;;; The MAXIMUM over the characters written inside the item, not the
;;; item's own rank, because a word has no rank of its own: 電話 is two
;;; thirteen-stroke kanji and the hardest character on the card is what
;;; decides whether the card is legible.  lp_contains is the same test
;;; lp_infer uses to tell containment from teaching order, so an antonym
;;; edge cannot drag a simple word's figure up.
define lp_strokes(item) -> n;
    lvars item, pre, m, n = lp_rank_of(item, "strokes") or 0;
    for pre in lp_edges_of(item) do
        nextunless(lp_contains(item, pre));
        lp_rank_of(pre, "strokes") -> m;
        if m and m > n then m -> n endif;
    endfor;
enddefine;

;;; Where the line goes, and it is a judgement rather than a measurement.
;;; At a 20-pixel cell a kanji gets 20 pixels of height for all of its
;;; strokes; at eight strokes the gaps are down to about two pixels and
;;; the rasteriser starts dropping them.  Eight takes in 29 of the 103
;;; N5 kanji and leaves 日, 山, 口 and the rest of the simple ones in the
;;; terminal, where they are perfectly legible and where showing a
;;; picture would be an interruption rather than a help.
lconstant GLYPH_STROKES = 8,
          GLYPH_COLS    = 18,          ;;; terminal cells wide
          CARD_COLS     = 34;          ;;; :card, which is 8:5 and wordy

;;; ONCE PER SESSION, both of them.  A terminal with no image protocol
;;; would otherwise print the same hint in front of every complicated
;;; kanji, which is thirty interruptions to say one thing.
vars lp_glyph_told = false;

define lp_glyph_wanted(item) -> yes;
    lvars item, yes = false;
    returnunless(lp_aid("glyph"));
    returnunless(lp_form_of(item, "kanji"));
    returnunless(lp_strokes(item) >= GLYPH_STROKES);
    ;;; FIRST MEETING ONLY.  Reading 聞 at terminal size is itself a
    ;;; skill, and a tutor that draws it big every time is a tutor the
    ;;; student never has to learn it from.  lp_asked counts the journal,
    ;;; so this is the first time ever and not the first time today.
    lp_asked(item) == 0 -> yes;
enddefine;

define lp_show_glyph(item);
    lvars item, path, w, h, why;
    returnunless(lp_glyph_wanted(item));
    unless lp_card_loaded then
        pop11_compile(langpop_dir <> 'card.p');
        true -> lp_card_loaded;
    endunless;
    lp_card_render(item, "glyph") -> (path, w, h, why);
    returnif(why);
    lp_card_inline(path, GLYPH_COLS) -> why;
    returnunless(why);
    returnif(lp_glyph_told);
    true -> lp_glyph_told;
    if why = 'no_converter' then
        printf('\n  (I can draw this one big, but nothing here turns an SVG\n');
        printf('  into a picture -- rsvg-convert, or ImageMagick.)\n');
    else
        printf('\n  (This terminal cannot show a picture, so a complicated\n');
        printf('  character stays small.  kitty and ghostty can.  I will\n');
        printf('  not mention it again this session.)\n');
    endif;
enddefine;

define lp_show_card(i);
    lvars i, path, w, h, why;
    ;;; pop11_compile and not `load`: load is a syntax word that takes the
    ;;; rest of the line as a literal filename, so `load (dir <> 'card.p')`
    ;;; tries to open a file called "(dir<>card.p)".
    unless lp_card_loaded then
        pop11_compile(langpop_dir <> 'card.p');
        true -> lp_card_loaded;
    endunless;
    lp_card_render(i, "word") -> (path, w, h, why);
    if why = 'no_such_item' then
        printf('  I have no item called %p.\n', [^i]);
    elseif why = 'no_written_form' then
        printf('  %p has nothing written to draw -- it is a skill.\n', [^i]);
    elseif why then
        printf('  I cannot draw that: %p\n', [^why]);
    else
        printf('  %p  (%p x %p)\n', [% path, w, h %]);
        ;;; In the terminal if the terminal can, and only then a window.
        ;;; Opening a viewer is a focus change, and a student who asked
        ;;; to see a character did not ask to leave the session.
        if lp_card_inline(path, CARD_COLS) then
            unless lp_card_open(path) then
                printf('  No viewer here; the file is on disk.\n');
            endunless;
        endif;
    endif;
enddefine;

;;; ----------------------------------------------------------------- audio
;;; The speak channel, which is the one thing in langpop that wants a
;;; microphone.  Deliberately NOT wired into lp_next: no criterion on any
;;; rung asks a student to produce a sound, so a tutor that started
;;; demanding it would be grading something the ladder never promised.
;;; `:speak <item>` is the capability; whether the ladder should declare
;;; production criteria is a curation question, and an open one.
;;;
;;; A separate drill rather than an arm of lp_drill, because there is no
;;; typed answer: the student presses enter, the recorder runs, the
;;; scorer answers, and none of lp_drill's machinery -- the slip
;;; tolerance, the confusable diagnosis, the answer list -- has anything
;;; to do.  Bending one into the other would have cost both.
;;; A VERDICT YOU CANNOT ATTRIBUTE TO THE RECORDING IS USELESS.  `wrong`
;;; from a microphone that was not plugged in, or from a room with a fan
;;; in it, is indistinguishable from `wrong` from a learner who dropped
;;; the beat -- unless somebody looks at the signal.  So :mic records
;;; two seconds and shows what the scorer would see: the level, the
;;; floor, the voiced span, and the silences inside it.
;;;
;;; Say anything at all into it.  The point is not the word; it is
;;; whether the microphone is working and whether the room is quiet
;;; enough for a held beat -- which is silence -- to survive.
define lp_mic_check();
    lvars sample, swhy, line;
    lp_load_audio();
    unless lp_recorder() then
        printf('  I have no recorder.  It is a command named in %p --\n',
               [% lp_audio_conf_path() %]);
        printf('  see the header of audio.p.\n');
        return;
    endunless;
    printf('\n  Say anything -- a word, a count to three.  I will show you\n');
    printf('  the level and the silences the scorer would see.\n');
    printf('  (enter to record)  -> ');
    sysflush(popdevout);
    lp_readline() -> line;
    returnif(line == termin);
    lp_audio_capture("mic") -> (sample, swhy);
    if swhy then
        printf('  The recorder wrote nothing (%p).  Check the command in\n',
               [^swhy]);
        printf('  %p, and that the terminal has microphone permission.\n',
               [% lp_audio_conf_path() %]);
        return;
    endif;
    printf('\n');
    unless lp_mic_meter(sample) then
        printf('  I could not run the meter.  The recording is at %p\n',
               [^sample]);
        return;
    endunless;
    ;;; Same rule as a scored sample: it goes.
    if sys_file_exists(sample) then sysdelete(sample) endif;
enddefine;

define lp_speak_drill(item) -> done;
    lvars item, done = false, text, why, sample, swhy,
          outcome, confidence, detail, t0, line, expect;
    lp_load_audio();
    unless lp_kind(item) then
        printf('  I have no item called %p.\n', [^item]); return;
    endunless;
    unless member("speak", lp_channels(item)) then
        printf('  %p is not something to say.\n', [^item]); return;
    endunless;
    lp_audio_text(item) -> (text, why);
    if why then
        printf('  There is nothing to say for %p (%p).\n', [% item, why %]);
        return;
    endif;
    unless lp_can_speak() then
        printf('  I have no microphone or no scorer.  Both are commands\n');
        printf('  named in %p -- see the header of\n',
               [% lp_audio_conf_path() %]);
        printf('  audio.p for the shape.\n');
        return;
    endunless;
    ;;; The one question this build can score is the held beat, so it is
    ;;; the one it asks.  An item with no geminate, or one whose geminate
    ;;; is a lengthened fricative, is declined HERE rather than recorded
    ;;; and then abstained on -- a student should not be asked to say
    ;;; something nobody can mark.
    unless lp_sokuon_detectable(item) then
        ;;; Two different refusals, because they are two different facts.
        ;;; ねこ has no held beat to time; いっしょ has one and it is not a
        ;;; silence.  One message for both told the student about し when
        ;;; there was no っ in the word at all.
        if issubstring('っ', text) or issubstring('ッ', text) then
            printf('  %p holds a fricative rather than a silence -- っ\n',
                   [% lp_any_form(item) %]);
            printf('  before し is a long し, so there is no gap to time.\n');
        else
            printf('  %p has no held beat in it.  The only thing I can mark\n',
                   [% lp_any_form(item) %]);
            printf('  by ear so far is っ before か, た or ぱ.\n');
        endif;
        return;
    endunless;
    lp_morae(text) -> expect;

    printf('\n  Say it: %p\n', [^text]);
    printf('  (enter to record, and hold the small っ)  -> ');
    sysflush(popdevout);
    lp_readline() -> line;
    returnif(line == termin);
    lp_now_ms() -> t0;
    lp_audio_capture(item) -> (sample, swhy);
    if swhy then
        printf('  The recorder wrote nothing (%p), so there is nothing to\n',
               [^swhy]);
        printf('  mark -- and I have recorded nothing.\n');
        return;
    endif;
    lp_pronounced(item, sample, "sokuon", expect)
        -> (outcome, confidence, detail, why);
    if why then
        if sys_file_exists(sample) then sysdelete(sample) endif;
        printf('  I could not get a verdict (%p).  Nothing recorded.\n',
               [^why]);
        return;
    endif;
    printf('  %p\n', [% detail or (outcome sys_>< '') %]);
    ;;; Anything but a clean `right` and the signal is worth seeing: it
    ;;; is the only way to tell a learner who dropped the beat from a
    ;;; room that buried it.
    unless outcome == "right" then
        printf('\n');
        lp_mic_meter(sample).erase;
    endunless;
    ;;; `near` is the scorer saying it could not tell, and tier 5 moves
    ;;; the belief in neither direction for it -- but it is still
    ;;; recorded, because "I asked and could not tell" is a fact about
    ;;; the session, and the journal is what the sheet reads.
    lp_record(item, "speak", 5, outcome, lp_now_ms() - t0);
    printf('  (machine verdict, confidence %p -- capped at %p, because a\n',
           [% confidence, MACHINE_CAP %]);
    printf('   confident model is still a model)\n');
    ;;; The sample goes, whatever happened.  See lp_sample_path.
    if sys_file_exists(sample) then sysdelete(sample) endif;
    true -> done;
enddefine;

;;; audio.p on the same terms as card.p: loaded on demand, absent without
;;; consequence.  A tutor whose Japanese voice is not installed asks the
;;; same questions it asked yesterday.
vars lp_audio_loaded = false;

;;; The rate the student asked for, held HERE and not in audio.p, because
;;; audio.p is loaded on demand and its `vars lp_rate = RATE_DEFAULT`
;;; runs at that moment -- so a choice made before the first :say (by
;;; --rate, or by a profile read at login) would be overwritten by the
;;; load that was supposed to honour it.
vars lp_rate_want = false;

;;; ASKED FOR, or merely stored?  The same distinction lp_lang_asked
;;; draws, and found by looking for the rest of the bug it came from:
;;; `--rate slow` was set in lp_main before the profile was read, and
;;; lp_load_profile then put the stored rate back over it, so a student
;;; who had ever chosen a rate could not ask for a different one from
;;; the command line.  Quieter than Mr Hill asking for hiragana, and the
;;; same defect.
vars lp_rate_asked = false;

define lp_load_audio();
    unless lp_audio_loaded then
        pop11_compile(langpop_dir <> 'audio.p');
        true -> lp_audio_loaded;
        if lp_rate_want then lp_rate_want -> lp_rate endif;
    endunless;
enddefine;

;;; :say DOES synthesise, where a question never would.  The rule is
;;; about not making a student wait mid-question; here the student asked
;;; for the sound and is waiting on purpose.
define lp_show_say(i, rate);
    lvars i, rate, path, made, why;
    unless lp_sound then
        printf('  Sound is off.  :audio on, and I will say it.\n');
        return;
    endunless;
    lp_load_audio();
    unless lp_kind(i) then
        printf('  I have no item called %p.\n', [^i]); return;
    endunless;
    unless lp_audio_ready(lp_ilang(i)) then
        printf('  I have no %p voice.  Name one in %p -- the shape is in\n',
               [% lp_ilang(i), lp_audio_conf_path() %]);
        printf('  the header of audio.p.\n');
        return;
    endunless;
    unless rate == false or member(rate, lp_audio_rates(lp_ilang(i))) then
        printf('  This voice has no %p rate.  It has: %p\n',
               [% rate, lp_audio_rates(lp_ilang(i)) %]);
        return;
    endunless;
    lp_audio_make(i, rate) -> (path, made, why);
    if why = 'no_spoken_form' then
        printf('  %p is a skill, not a sound -- there is nothing to say.\n',
               [^i]);
    elseif why = 'has_blank' then
        printf('  %p is a pattern with a blank in it; I would be reading\n',
               [^i]);
        printf('  the gap aloud.\n');
    elseif why = 'voice_failed' then
        printf('  The voice ran and wrote nothing.  Check the command in %p.\n',
               [% lp_audio_conf_path() %]);
    elseif why then
        printf('  I cannot say that: %p\n', [^why]);
    else
        printf('  %p  (%p%p)\n',
               [% path, lp_audio_rate_of(rate),
                  if made then '' else ', cached' endif %]);
        ;;; A slowed voice is good for finding the segments and wrong for
        ;;; learning the rhythm -- see the note in audio.p.  Said once,
        ;;; where the student can act on it, and not as a refusal.
        if lp_audio_rate_of(rate) /== "normal" and lp_audio_timing(i) then
            printf('  Length is contrastive in this one.  Hear its RHYTHM\n');
            printf('  at normal rate -- a slowed voice stretches the beats\n');
            printf('  and not always evenly.\n');
        endif;
        unless lp_audio_play(path) then
            printf('  No player here; the file is on disk.\n');
        endunless;
    endif;
enddefine;

;;; The rate the student listens at, which sticks: a beginner who has
;;; asked for slow should not have to ask again tomorrow.
define lp_show_audio(arg);
    lvars arg;
    if arg = 'on' then
        true -> lp_sound;
        lp_load_audio();
        if lp_audio_ready(lp_lang) then
            printf('  Sound on.  About one question in four is asked by ear,\n');
            printf('  and :say <item> says any item aloud.\n');
        else
            printf('  Sound on -- but I have no %p voice here, so there is\n',
                   [% lp_lang %]);
            printf('  nothing to hear yet.  The shape is in the header of audio.p.\n');
        endif;
    elseif arg = 'off' then
        false -> lp_sound;
        printf('  Sound off.  No listening questions until :audio on --\n');
        printf('  anything asked by ear waits until then.\n');
    elseif arg = '' then
        printf('  Sound is %p.  (:audio on, :audio off)\n',
               [% if lp_sound then 'on' else 'off' endif %]);
    else
        printf('  :audio on, or :audio off\n');
    endif;
enddefine;

define lp_show_rate(arg);
    lvars arg, r;
    lp_load_audio();
    unless lp_audio_ready(lp_lang) then
        printf('  I have no %p voice, so there is no rate to set.\n',
               [% lp_lang %]);
        return;
    endunless;
    if arg = '' then
        printf('  Listening at %p.  This voice has: %p\n',
               [% lp_rate, lp_audio_rates(lp_lang) %]);
        return;
    endif;
    consword(arg) -> r;
    unless member(r, lp_audio_rates(lp_lang)) then
        printf('  This voice has no %p rate.  It has: %p\n',
               [% r, lp_audio_rates(lp_lang) %]);
        return;
    endunless;
    r -> lp_rate; r -> lp_rate_want;
    printf('  Listening at %p from now on.\n', [% lp_rate %]);
enddefine;

;;; ------------------------------------------------------------- the session
define lp_help();
    printf('\n  <enter>          the next thing to learn\n');
    printf('  :plan            what is ready now, and why that order\n');
    printf('  :why <item>      the derivation: prerequisites, source, belief\n');
    printf('  :status          the exit criteria of this level, measured\n');
    printf('  :progress        the last four weeks, a mark a day, and the trend\n');
    printf('  :drill           practise what :status says is slow -- unscored, timed\n');
    printf('  :phrases         practise phrases for a situation, with no course to follow\n');
    printf('                   (add say, understand or reply to choose how they are asked;\n');
    printf('                   reply shows what someone says to you)\n');
    printf('  :attack [secs]   the same against the clock: answer in time or it is wrong\n');
    printf('  :place           find out where you are, instead of guessing\n');
    printf('  :oops            that answer was an accident -- ask me again later\n');
    if lp_has_syllabary() then
        printf('  :aids            which helps are on (slip, oops, later,\n');
        printf('                   glyph, say)\n');
    else
        printf('  :aids            which helps are on (slip, oops, later, say)\n');
    endif;
    printf('  :card <item>     draw it, in the terminal or in a viewer\n');
    printf('  :say <item>      hear it said, if a voice is installed\n');
    printf('  :rate slow       listen slower from now on (slow|normal|fast)\n');
    printf('  :audio off       no sound at all, until :audio on\n');
    printf('  :mic             check the microphone level, and the room\n');
    printf('  :speak <item>    say it, and have the held beat timed\n');
    printf('  :sheet           today\'s work, as a page to print\n');
    printf('  :zine            the study plan, as a booklet to fold\n');
    ;;; Not printed for a language with no syllabary.  A menu that
    ;;; offers what the track cannot do is worse than a short menu: the
    ;;; student spends their trust finding out.
    if lp_has_syllabary() then
        printf('  :chart <script>  hiragana, katakana or youon, on one page\n');
    endif;
    printf('  :assign          something to do away from the keyboard\n');
    printf('  :report <n> ok   done it (compliance)\n');
    printf('  :report <n> 17/20  done it, with a result\n');
    printf('  :goal            what you are learning for (exam, travel, conversation, reading)\n');
    printf('  :level <name>    move to another level\n');
    printf('  :time            how long this sitting has run\n');
    printf('  :quit            save and stop\n');
    printf('\n  At a question: enter means "I do not know", which is an answer.\n');
    printf('  Typing "later" puts the question off until later today instead.\n');
    printf('  At a listening question, "again" plays it once more, for free.\n');
enddefine;

define lp_split2(s) -> (a, b);
    lvars s, c = locchar(` `, 1, s);
    if c then (substring(1, c - 1, s), lp_trim(allbutfirst(c, s))) -> (a, b)
    else (s, '') -> (a, b)
    endif;
enddefine;

;;; Which of the ready items to ask about now: the weakest belief first,
;;; and among equals the one asked about least.  Without the second term
;;; the tutor hammers the first item in the plan until it is mastered,
;;; which is how a learner comes to hate a flashcard.
define lp_asked(item) -> n;
    lvars item, e, n = 0;
    for e in lp_journal do
        if e(1) == item then n + 1 -> n endif;
    endfor;
enddefine;

;;; ------------------------------------------------- the listening pool
;;; WHY THIS IS NOT lp_plan().  ready/4 excludes anything already known,
;;; and `known` reads the gate channel -- so the moment a word is
;;; mastered on READ it leaves the plan, and a listening question over
;;; the plan could never reach it.  vocabulary(50, hear) is measured over
;;; the same fifty words as vocabulary(50, read), so the pool has to be
;;; the words the student has already read-mastered.
;;;
;;; Which is also the right teaching order, and not merely the
;;; convenient one: recognising a word by ear that you cannot read is a
;;; harder and different task, and langpop has no criterion that asks
;;; for it.  Hearing comes after reading, on the same item.
;;; How many unread trip phrases are in play by ear at once.
lconstant EAR_FIRST_OPEN = 4;

define lp_hear_plan() -> items;
    lvars items = [], i, top = lp_level_index(lp_level),
          fresh = [], earnew = 0, open = 0;
    returnunless(lp_can_hear())(items);
    for i in lp_items do
        nextunless(lp_ilang(i) == lp_lang);
        nextunless(lp_level_index(lp_ilevel(i)) >= 0
                   and lp_level_index(lp_ilevel(i)) <= top);
        nextunless(member("hear", lp_channels(i)));
        ;;; a phrase is for a trip or for work: see lp_plan
        nextif(lp_kind(i) == "phrase" and not(lp_phrase_wanted(i)));
        ;;; Hearing comes after reading ON AN ITEM THAT CAN BE READ.  A
        ;;; sound contrast cannot: its channels are [hear speak], so its
        ;;; read belief is 0.0 forever, and this gate -- written for
        ;;; words, where it is the right teaching order -- kept every
        ;;; contrast out of this plan for good.  The slot above exists,
        ;;; its own comment says, so that "a student with reading work
        ;;; left would otherwise never practise listening at all"; in
        ;;; the English track it served nothing, and a student's audio
        ;;; stopped the moment the plan ran out of unseen contrasts --
        ;;; which it did two questions after their first mistake, with
        ;;; the two contrasts they had just got wrong parked behind
        ;;; thirty silent unseen items.  Found from a journal: eight
        ;;; hear answers, a wrong, a silent question, and the session
        ;;; ends.
        ;;; A TRIP PHRASE IS HEARD BEFORE IT IS READ.  Measured with the
        ;;; oracle: a traveller starting from nothing was asked their
        ;;; first phrase at question 2,421, because a phrase is written
        ;;; in kana and so waited for all of them.  The ear needs none.
        ;;; A few at a time, though: weakest-then-least-asked would walk
        ;;; all thirty-eight once before repeating one, and nothing
        ;;; heard once in thirty-eight is learned.
        if lp_kind(i) == "phrase" and not(lp_mastered_on(i, "read")) then
            nextif(lp_mastered_on(i, "hear"));
            nextif(lp_deferred(i));
            nextunless(lp_drillable_on(i, "hear"));
            if lp_asked(i) > 0 then
                items <> [^i] -> items;
            elseif earnew < EAR_FIRST_OPEN then
                earnew + 1 -> earnew;
                fresh <> [^i] -> fresh;
            endif;
            nextloop;
        endif;
        nextunless(not(member("read", lp_channels(i)))
                   or lp_mastered_on(i, "read"));
        ;;; AND ITS PREREQUISITES, which the line above was standing in
        ;;; for.  A word mastered by eye had them, or it would never have
        ;;; been in the plan to be mastered; an item with no read channel
        ;;; came in by this door alone and nothing had ever asked.  It
        ;;; did not matter while the only such items were the English
        ;;; contrasts, which require nothing.  The Japanese length pairs
        ;;; require the counting skill they are the ear's half of, and
        ;;; the oracle was offered small っ by ear before it had been
        ;;; taught that small っ is a beat.
        ;;; Asked only of what cannot be read: a word's reading mastery
        ;;; is the evidence for a word, however it was come by.
        nextunless(member("read", lp_channels(i)) or lp_prereqs_ok(i));
        nextif(lp_mastered_on(i, "hear"));
        nextif(lp_deferred(i));
        nextunless(lp_drillable_on(i, "hear"));
        items <> [^i] -> items;
    endfor;
    ;;; new phrases only up to the open set: the ones begun count first
    for i in items do
        if lp_kind(i) == "phrase" and not(lp_mastered_on(i, "read")) then
            open + 1 -> open;
        endif;
    endfor;
    for i in fresh do
        quitif(open >= EAR_FIRST_OPEN);
        open + 1 -> open;
        items <> [^i] -> items;
    endfor;
enddefine;

;;; Weakest belief first, then least asked -- the same rule lp_choose
;;; uses, on the other channel.
lconstant CONTRAST_EVERY = 4;

;;; Is this something heard that can also be read -- a word, a kana --
;;; rather than a contrast that lives on the ear alone?
define lp_hear_readable(i);
    lvars i;
    member("read", lp_channels(i)) and true
enddefine;

;;; Set by a caller that wants only the listening a criterion COUNTS --
;;; the words of vocabulary(N, hear) -- and not a kana by ear, which no
;;; criterion reads.  See lp_next.
vars lp_hear_words_only = false;

define lp_choose_hear() -> best;
    lvars best = false, i, b, a, bb = false, ba = false, fresh,
          pool = lp_hear_plan(), e, last = false, rest;
    if lp_hear_words_only then
        ;;; and a phrase, which no criterion counts and a trip is made of,
        ;;; and a number heard, which counting(Part) does.  "counting"
        ;;; is that last alone: a reader's goal sets listening aside but
        ;;; not numbers by ear (lp_goal_outside).
        [% for i in pool do
               if lp_kind(i) == "counter"
               or (lp_hear_words_only /== "counting"
                   and (lp_kind(i) == "word" or lp_kind(i) == "phrase"))
               then i endif
           endfor %] -> pool;
    endif;
    ;;; NOT TWO CONTRASTS RUNNING, when there is a word waiting.  Weakest
    ;;; first is the rule, and a contrast a student cannot yet hear stays
    ;;; weakest: three of them would take every listening slot there is,
    ;;; and the words -- which vocabulary(N, hear) is measured over, as
    ;;; the contrasts are not -- would never be asked by ear at all.  So
    ;;; after a contrast the next listening questions are things that
    ;;; can also be read, if the pool holds any.  Where it holds only
    ;;; contrasts, as English pre-school does, nothing changes.
    ;;; One listening slot in CONTRAST_EVERY, in fact, and not every
    ;;; other one.  Alternating still gave a student who cannot hear the
    ;;; contrasts half of all their listening to them for good: the
    ;;; oracle, deaf to pairs, then read all fifty words and in 3,000
    ;;; answers heard none of them to mastery, because 188 kana and
    ;;; words were sharing what was left.  A student who CAN hear them
    ;;; masters three contrasts in nine answers and they leave the pool,
    ;;; so the limit costs that student a few questions' delay.
    lvars since = 0;
    for e in lp_journal do
        nextunless(e(2) == "hear");
        if lp_hear_readable(e(1)) then since + 1 -> since
        else e(1) -> last; quitloop
        endif;
    endfor;
    if last and since < CONTRAST_EVERY - 1 then
        [% for i in pool do if lp_hear_readable(i) then i endif endfor %] -> rest;
        if rest /== [] then rest -> pool endif;
    endif;
    for fresh in [^true ^false] do
    quitif(best);
    for i in pool do
        nextif(fresh and lp_just_asked(i));       ;;; as lp_choose
        lp_bel(i, "hear") -> b;
        lp_asked(i) -> a;
        if not(best) or b < bb or (b = bb and a < ba) then   ;;; `=`: see lp_choose
            i -> best; b -> bb; a -> ba;
        endif;
    endfor;
    endfor;
enddefine;

define lp_choose(plan) -> best;
    lvars plan, item, b, a, bb = false, ba = false, fresh, pass, ear;
    false -> best;
    ;;; WHAT IS ASKED BY EAR ALONE WAITS FOR THE LISTENING SLOT, while
    ;;; there is anything else to ask.  A contrast -- small っ against
    ;;; none, /r/ against /l/ -- has no reading to fall back on, so a
    ;;; student who cannot hear it yet answers wrong, its belief goes to
    ;;; nothing, and weakest-first then asks it again at every turn the
    ;;; requeue gap allows.  Three of them is three questions in four.
    ;;; The oracle, which cannot hear at all, showed it plainly: 1,297
    ;;; skips in 2,961 answers and not one of fifty words learned.  The
    ;;; listening slot is one question in four and lp_choose_hear shares
    ;;; it out; here such an item is taken only when nothing that can be
    ;;; read is ready and not just asked -- which is every question of a
    ;;; rung made only of contrasts, and otherwise the rare turn on
    ;;; which one stuck kana would have been asked twice running.
    ;;;
    ;;; Then, as before, twice at most: once passing over what was just
    ;;; asked, and again without that only when nothing else was ready
    ;;; (lp_just_asked).
    for pass in [[^true ^false] [^true ^true] [^false ^false] [^false ^true]] do
    quitif(best);
    hd(pass) -> fresh; hd(tl(pass)) -> ear;
    for item in plan do
        nextunless(lp_drillable(item));
        nextif(lp_deferred(item));
        nextunless((lp_primary(item) == "hear") == ear);
        nextif(fresh and lp_just_asked(item));
        lp_bel(item, lp_primary(item)) -> b;
        lp_asked(item) -> a;
        ;;; `=` AND NOT `==`.  A belief is a float, and in Pop-11 `==` on
        ;;; floats is identity: two 0.0 LITERALS are not `==` each other,
        ;;; let alone two separately computed ones.  So `b == bb` was
        ;;; false for every pair of beliefs this has ever compared, the
        ;;; tie-break never fired once, and lp_choose returned the first
        ;;; item in plan order until it was mastered -- which is exactly
        ;;; what the comment above says it exists to prevent, and what it
        ;;; says makes a learner come to hate a flashcard.  Found by
        ;;; running a listening session and being asked ひと twice in a
        ;;; row with 49 untouched words in the pool.
        if not(best) or b < bb or (b = bb and a < ba) then
            item -> best; b -> bb; a -> ba;
        endif;
    endfor;
    endfor;
enddefine;

;;; One listening question in every HEAR_EVERY, when there is a pool for
;;; it.  A ratio rather than "listening once the reading is done",
;;; because a student with reading work left would otherwise never
;;; practise listening at all, and the criterion would only start moving
;;; at the very end of a level.
lconstant HEAR_EVERY = 4;

;;; lconstant is file-local, and server.p interleaves by the same rule.
define lp_hear_every_any() -> n;
    lvars n = HEAR_EVERY;
enddefine;

;;; The words by ear, that is: for conversation they are the rung, so
;;; they take every second question.  Anything else by ear -- a kana,
;;; a length pair -- keeps the fourth, because kana by ear at a higher
;;; rate was measured and put the words off by two thousand answers.
define lp_hear_every_words() -> n;
    ;;; and for travel and business, where the phrases by ear are all a student who
    ;;; cannot yet read kana has of the trip
    lvars n = if member(lp_goal(), [conversation travel business])
              then 2 else HEAR_EVERY endif;
enddefine;

define lp_next();
    lvars item, due = lp_due(), plan, hitem;
    ;;; Anything put off, or taken back, comes before anything new.  It
    ;;; is owed: the student was told it would come back -- and on the
    ;;; channel it was put off on.
    if due then
        printf('  Back to this one.\n');
        lp_drill(due, lp_due_ch(due)).erase;
        return;
    endif;
    ;;; THE WORDS BY EAR, every fourth question, BEFORE THE REVIEWS.
    ;;;
    ;;; After them, the listening slot only fired on a day with nothing
    ;;; owed, and a student learning 138 kana on a one-three-seven-day
    ;;; ladder has something owed nearly every day.  Measured on a real
    ;;; record: 20 listening questions in 786 answers, 2.5% where the
    ;;; design says 25%, none of them about a word -- and the words are
    ;;; what vocabulary(50, hear), half of the rung's word criteria,
    ;;; is counted over.
    ;;;
    ;;; Words only, here.  Moving ALL listening ahead of the reviews was
    ;;; tried and measured: kana by ear, which no criterion counts, took
    ;;; a third of the oracle's questions, the kana took that much longer
    ;;; to read, and the words -- gated on every hiragana -- opened at the
    ;;; 2,694th answer of 3,000 instead of the first thousand.  So a word
    ;;; already read waits for nothing; a kana by ear keeps its place
    ;;; after the reviews, below.
    if (lp_asked_n + 1) mod lp_hear_every_words() == 0 then
        dlocal lp_hear_words_only =
            if lp_goal_outside_hear() then "counting" else true endif;
        lp_choose_hear() -> hitem;
        false -> lp_hear_words_only;
        if hitem then lp_drill(hitem, "hear").erase; return endif;
    endif;
    ;;; Then anything owed from an earlier day.  After the within-session
    ;;; deferral, which was promised to come straight back, and before
    ;;; anything new: a student with reviews waiting has already learned
    ;;; the thing they are about to be taught instead.
    lvars ritem, rch;
    lp_review_next() -> (ritem, rch);
    if ritem then
        printf('  A review.\n');
        lp_drill_review(ritem, rch);
        return;
    endif;
    ;;; And every fourth question by ear for anything else -- a kana, a
    ;;; length pair -- when nothing is owed, as it always was.
    if (lp_asked_n + 1) mod HEAR_EVERY == 0 then
        lp_choose_hear() -> hitem;
        if hitem then lp_drill(hitem, "hear").erase; return endif;
    endif;
    lp_plan() -> plan;
    if plan == [] then
        printf('  Nothing is ready at %p -- everything here is either known\n',
               [% lp_level %]);
        printf('  or waiting on something you have not been taught yet.\n');
        return;
    endif;
    lp_choose(plan) -> item;
    ;;; Everything ready has been put off and nothing else can be asked
    ;;; by typing.  The gap gives way: the student asked for later, not
    ;;; for never, and an empty session is the worse answer.
    unless item then
        if lp_pending /== [] then hd(lp_pending)(1) -> item endif;
    endunless;
    ;;; Nothing left to read at this level, but something left to hear:
    ;;; that is how a rung whose reading is finished gets finished.
    unless item then
        lp_choose_hear() -> hitem;
        if hitem then lp_drill(hitem, "hear").erase; return endif;
    endunless;
    if item then lp_drill(item, lp_primary(item)).erase
    else printf('  Nothing here can be checked by typing.  Try :assign.\n')
    endif;
enddefine;

define lp_session();
    ;;; `back` is a Pop-11 syntax word, as `from`, `to` and `step` are
    lvars line, cmd, arg, a2, id, outcome, retaken;
    ;;; Here and not at startup: the greeting, the name and the
    ;;; recognition question come before this, and the minutes spent on
    ;;; them are not study.
    lp_now_ms() -> lp_sit_t0;
    false -> lp_sit_said;
    ;;; This process plays the sound, so its speaker is the one to ask.
    true -> lp_mute_watch; false -> lp_mute_at; false -> lp_mute_said;
    ;;; The name and the recognition question were typed before this, and
    ;;; a long pause over them is not time this sitting owes back.
    0 -> lp_idle_ms;
    lp_help();
    if lp_place_wanted then
        false -> lp_place_wanted;
        lp_place_run();
    endif;
    repeat
        ;;; The clock is in the prompt because a student who has to ask
        ;;; what time it is has already lost track of it.
        printf('\n%p %p> ',
               [% lp_teacher_name(), lp_sit_clock(lp_sit_ms()) %]);
        sysflush(popdevout);
        lp_readline() -> line;
        quitif(line == termin);
        lp_trim(line) -> line;
        if line = '' then
            lp_mute_note();
            lp_next();
            ;;; After the answer, not before the question: a rung
            ;;; finished by the answer just given should be said now.
            lp_announce_advance();
            ;;; And after that, because finishing a rung is the better
            ;;; news and a sitting is a worse reason to stop.
            lp_sit_check();
        elseif line(1) == `:` then
            lp_split2(allbutfirst(1, line)) -> (cmd, arg);
            if cmd = 'quit' or cmd = 'q' then quitloop;
            elseif cmd = 'help' or cmd = '?' then lp_help();
            elseif cmd = 'plan' then
                lvars i, n = 0;
                printf('\n');
                for i in lp_plan() do
                    n + 1 -> n;
                    quitif(n > 12);
                    printf('  %p  %p  (belief %p)\n',
                           [% lp_any_form(i), lp_kind(i), lp_bel(i, lp_primary(i)) %]);
                endfor;
                printf('  ... %p ready in all\n', [% length(lp_plan()) %]);
            elseif cmd = 'why' then
                if arg = '' then printf('  :why <item id>\n')
                else lp_why(consword(arg)) endif;
            elseif cmd = 'status' then lp_status();
            elseif cmd = 'progress' or cmd = 'stats' then lp_progress();
            elseif cmd = 'drill' or cmd = 'practice' then
                lp_practice(strnumber(arg));
            elseif cmd = 'phrases' or cmd = 'phrase' then
                lp_phrase_command(arg, false);
            elseif cmd = 'attack' or cmd = 'timeattack' then
                lp_phrase_command(arg, true);
            elseif cmd = 'place' then lp_place_run();
            elseif cmd = 'oops' then
                if not(lp_aid("oops")) then
                    printf('  :oops is off -- :aids oops on puts it back.\n');
                elseif lp_undo_last() ->> retaken then
                    ;;; Requeued, not re-asked.  I have just said what the
                    ;;; answer was, so asking it again now would be a free
                    ;;; mark for anything got wrong.
                    lp_requeue(retaken);
                    printf('  Taken back, and nothing recorded.  I will ask it\n');
                    printf('  again shortly -- not now, because you have just\n');
                    printf('  seen the answer.\n');
                else
                    printf('  Nothing to take back.\n');
                endif;
            elseif cmd = 'aids' then
                lp_split2(arg) -> (a2, outcome);
                if a2 = '' then lp_aids_show();
                elseif not(member(consword(a2), lp_aid_names())) then
                    printf('  There is no "%p".  They are: %p\n',
                           [% a2, lp_aid_names() %]);
                elseif outcome /= 'on' and outcome /= 'off' then
                    printf('  :aids %p on|off\n', [^a2]);
                else
                    lp_aid_set(consword(a2), outcome = 'on').erase;
                    lp_aids_show();
                endif;
            elseif cmd = 'goal' or cmd = 'goals' then
                if arg = '' then lp_goal_show();
                elseif lp_goal_parse(arg) then
                    lvars gwas = lp_goal(), gasked = lp_goal_set_for();
                    lp_goal_set(lp_goal_parse(arg)).erase;
                    lp_save();
                    if gasked and gwas == lp_goal() then
                        printf('\n  Already %p -- nothing changed.\n', [^gwas]);
                        lp_goal_say_means(gwas);
                    elseif not(gasked) then
                        printf('\n  Learning for: %p -- %p.\n',
                               [% lp_goal(), lp_goal_why(lp_goal()) %]);
                        lp_goal_say_means(lp_goal());
                    else lp_goal_changed(gwas);
                    endif;
                else
                    printf('  There is no "%p".  They are: %p\n',
                           [% arg, lp_goal_names() %]);
                endif;
            elseif cmd = 'sheet' then lp_show_sheet("today");
            elseif cmd = 'zine' then lp_show_sheet("zine");
            elseif cmd = 'chart' then
                ;;; Refused rather than merely unadvertised.  Hiding the
                ;;; line and leaving the command working is half a fix,
                ;;; and the half that is left is the one that writes a
                ;;; file.  The wording follows lp_show_rate, which has
                ;;; said `I have no %p voice` since the voices arrived.
                if not(lp_has_syllabary()) then
                    printf('  %p is not written in a syllabary, so there is no\n',
                           [% lp_lang %]);
                    printf('  chart to draw.  :sheet gives you today\'s work.\n');
                elseif arg = '' then
                    printf('  :chart hiragana|katakana|youon\n')
                else lp_show_sheet(consword(arg)) endif;
            elseif cmd = 'card' then
                if arg = '' then printf('  :card <item id>\n')
                else lp_show_card(consword(arg)) endif;
            elseif cmd = 'mic' then lp_mic_check();
            elseif cmd = 'speak' then
                if arg = '' then printf('  :speak <item id>\n')
                else lp_speak_drill(consword(arg)).erase endif;
            elseif cmd = 'say' then
                lp_split2(arg) -> (a2, outcome);
                if a2 = '' then printf('  :say <item id> [slow|normal|fast]\n')
                else lp_show_say(consword(a2),
                                 if outcome = '' then false
                                 else consword(outcome) endif)
                endif;
            elseif cmd = 'rate' then lp_show_rate(arg);
            elseif cmd = 'audio' or cmd = 'sound' then lp_show_audio(arg);
            elseif cmd = 'assign' then lp_assign().erase;
            elseif cmd = 'report' then
                lp_split2(arg) -> (a2, outcome);
                strnumber(a2) -> id;
                if id then lp_report(id, outcome).erase
                else printf('  :report <number> ok|17/20\n') endif;
            elseif cmd = 'level' then
                if member(consword(arg), lp_levels(lp_lang)) then
                    consword(arg) -> lp_level;
                    printf('  Level is now %p.\n', [% lp_level %]);
                else
                    printf('  Levels for %p: %p\n', [% lp_lang, lp_levels(lp_lang) %]);
                endif;
            elseif cmd = 'time' then lp_sit_show();
            elseif cmd = 'whoami' then
                printf('  %p (%p), %p at %p\n',
                       [% lp_display, lp_user, lp_lang, lp_level %]);
            else printf('  I do not know ":%p".  Try :help\n', [^cmd]);
            endif;
        elseif line = 'later' then
            ;;; Typed at the wrong prompt, which is an easy mistake to
            ;;; make: it is an answer to a question, and there is no
            ;;; question open here.
            printf('  "later" is for when I have asked you something.  Press\n');
            printf('  enter for a question, and type it then.\n');
        else
            printf('  This is not a conversation yet -- that comes with the\n');
            printf('  dialogue layer.  Try <enter>, or :help.\n');
        endif;
        ;;; EVERY TIME ROUND, not only at :quit.  Saving once at the end
        ;;; lost the whole sitting to Ctrl-C or a closed window -- three
        ;;; answers in, the journal had none of them.  The server has
        ;;; always saved per answer; the cost is one appended journal
        ;;; line and a profile bounded by the graph (10KB for a student
        ;;; nine days in), and lp_write_file makes a kill mid-save safe.
        lp_save();
    endrepeat;
    lp_save();
    printf('\n%p\n', [% lp_line('signoff') %]);
    ;;; After the signoff, not instead of it.  The teacher says goodbye;
    ;;; the program says what the sitting was.
    if lp_sit_t0 then
        printf('  %p at the keyboard, %p question(s) answered.\n',
               [% lp_sit_clock(lp_sit_ms()), lp_asked_n %]);
    endif;
enddefine;

;;; ------------------------------------------------------------------ deps
;;; WHAT THIS PROGRAM NEEDS FROM OUTSIDE ITSELF, AND WHETHER IT IS HERE.
;;;
;;; Only one thing is required -- a Poplog -- and everything else is on
;;; the terms the voice is on: named or absent, and absent without
;;; consequence.  That rule is what lets the suites pass on a machine
;;; with nothing installed, and it has a cost: a feature whose program is
;;; missing does not fail, it is simply not there.  The listening half
;;; of a rung is "not checkable here", a kana stays short, a card opens
;;; nowhere, and nothing says a `brew install` would change it.
;;;
;;; So this says it, in one place.  It is DERIVED and not a list kept by
;;; hand: the commands are read out of the config the tutor will run
;;; them from, and the programs are looked for where the code that calls
;;; them will look.  A table in the README goes stale the day somebody
;;; adds a tool; this cannot name a program the code does not use
;;; without the same edit that makes the code use it.

;;; Is this program on the machine?  A path is looked at; a bare name is
;;; asked of the shell, which is who will be asked to run it.
define lp_which(cmd) -> yes;
    lvars cmd, yes = false, c, safe = true;
    returnif(cmd = '');
    if cmd(1) == `/` then sys_file_exists(cmd) and true -> yes; return endif;
    ;;; Only a plain name goes anywhere near a shell.
    for c in_string cmd do
        unless (c >= `a` and c <= `z`) or (c >= `A` and c <= `Z`)
        or (c >= `0` and c <= `9`) or c == `-` or c == `_` or c == `.` then
            false -> safe
        endunless;
    endfor;
    returnunless(safe);
    sysobey('command -v ' <> cmd <> ' >/dev/null 2>&1');
    pop_status == 0 -> yes;
enddefine;

;;; The program a configured command runs: its first word.
define lp_cmd_program(cmd) -> prog;
    lvars cmd, prog, at;
    cmd sys_>< '' -> cmd;
    locchar(` `, 1, cmd) -> at;
    if at then substring(1, at - 1, cmd) else cmd endif -> prog;
enddefine;

;;; The words of a command, with '...' kept together and its quotes
;;; taken off: enough to read a config line, not a shell.
define lp_cmd_words(cmd) -> ws;
    lvars cmd, ws = [], c, cur = '', inq = false;
    for c in_string (cmd sys_>< '') do
        if c == `'` then not(inq) -> inq
        elseif c == ` ` and not(inq) then
            if cur /= '' then ws <> [^cur] -> ws; '' -> cur endif;
        else cur <> consstring(c, 1) -> cur
        endif;
    endfor;
    if cur /= '' then ws <> [^cur] -> ws endif;
enddefine;

;;; A SCRIPT NAMED BY ITS FULL PATH IN A CONFIG, which is how the scorer
;;; is configured: "python3 -I /somewhere/tools/score-morae.py ...".
;;; python3 being installed says nothing about whether the tree was
;;; moved since the line was written.  The first one that is not there.
define lp_cmd_lost_script(cmd) -> lost;
    lvars cmd, lost = false, w;
    for w in lp_cmd_words(cmd) do
        if w(1) == `/` and (isendstring('.py', w) or isendstring('.sh', w))
        and not(sys_file_exists(w)) then
            w -> lost; return;
        endif;
    endfor;
enddefine;

;;; THE VOICE, not just the program that speaks.  /usr/bin/say is on
;;; every Mac; "Kyoko (Enhanced)" is a download in System Settings, and
;;; a config naming a voice that is not installed renders nothing.
;;; say(1) only: the name after -v, looked for in `say -v ?`.  False
;;; when there is nothing to check or it is there; the name when not.
define lp_cmd_lost_voice(cmd) -> lost;
    lvars cmd, lost = false, ws = lp_cmd_words(cmd), name = false, c;
    returnunless(ws /== [] and isendstring('say', hd(ws)) and lp_which(hd(ws)));
    until ws == [] or tl(ws) == [] do
        if hd(ws) = '-v' then hd(tl(ws)) -> name endif;
        tl(ws) -> ws;
    enduntil;
    returnunless(name and name /= '' and name /= '%v');
    for c in_string name do returnif(c == `'` or c == `\\`) endfor;
    sysobey(lp_cmd_program(cmd) <> ' -v \'?\' 2>/dev/null | grep -qF \''
            <> name <> '  \'');
    unless pop_status == 0 then name -> lost endunless;
enddefine;

;;; Rows of {group need state detail remedy}.  state is "ok", "missing"
;;; (wanted and not here), or "off" (nothing asks for it).  Only a
;;; missing row in the `required` group is a reason to stop.
define lp_deps() -> rows;
    lvars rows = [], lang, cfg, prog, f, n, c, conv = false, opener = false,
          conf = lp_audio_conf_path(), has_conf = sys_file_exists(conf);
    define lconstant row(group, need, state, detail, remedy);
        lvars group, need, state, detail, remedy;
        rows <> [% {% group, need, state, detail, remedy %} %] -> rows;
    enddefine;
    define lconstant prog_row(group, need, cmd, remedy);
        lvars group, need, cmd, remedy, pr = lp_cmd_program(cmd), lost;
        if not(lp_which(pr)) then
            row(group, need, "missing", pr, remedy);
        elseif lp_cmd_lost_script(cmd) ->> lost then
            row(group, need, "missing", lost,
                'the config names a script that is not there -- fix the path');
        elseif lp_cmd_lost_voice(cmd) ->> lost then
            row(group, need, "missing", 'the voice "' <> lost <> '"',
                'install it: System Settings, Accessibility, Spoken Content, Manage Voices');
        else
            row(group, need, "ok", pr, remedy);
        endif;
    enddefine;

    ;;; --- required
    row("required", 'Poplog', "ok", popversion, false);
    row("required", 'lib/json', "ok", 'the profile and every config', false);
    syssearchpath(popuseslist, 'jsonrpc.p') -> f;
    row("server", 'lib/jsonrpc',
        if f then "ok" else "missing" endif,
        'server, client and oracle',
        'a Poplog from 2026-10-20 or later, or one built from source');
    syssearchpath(popuseslist, 'poptest.p') -> f;
    row("tests", 'lib/poptest', if f then "ok" else "missing" endif,
        './langpop test', 'comes with Poplog');

    ;;; --- sound
    lp_load_audio();
    row("sound", 'voice config', if has_conf then "ok" else "off" endif,
        conf, 'see "Voices" in the README; without it there is no sound');
    for lang in lp_langs() do
        lp_voice(lang) -> cfg;
        if cfg then
            prog_row("sound", 'a voice for ' <> (lang sys_>< ''), cfg(1),
                     'name a speech command for it in the voice config');
            if length(cfg) >= 5 and cfg(5) then
                prog_row("sound", 'lengthening short kana, ' <> (lang sys_>< ''),
                         cfg(5)(1), 'brew install sox (or apt install sox)');
            elseif lang == "ja" then
                row("sound", 'lengthening short kana, ja', "off",
                    'no "lengthen" entry', 'optional; see "Voices" in the README');
            endif;
        else
            row("sound", 'a voice for ' <> (lang sys_>< ''), "off",
                'none named', 'listening questions in it cannot be asked');
        endif;
    endfor;
    lp_audio_player() -> f;
    row("sound", 'something to play a recording',
        if f then "ok" elseif has_conf then "missing" else "off" endif,
        f or 'afplay, aplay, paplay or play',
        'afplay comes with macOS; on Linux, alsa-utils or sox');

    ;;; --- the microphone
    lp_recorder() -> cfg;
    if cfg then
        prog_row("microphone", 'recording', cfg(1), 'brew install sox (rec), or ffmpeg');
    else
        row("microphone", 'recording', "off", 'no "record" entry',
            'only :speak and :mic need it');
    endif;
    lp_scorer() -> cfg;
    if cfg then
        prog_row("microphone", 'scoring what was said', cfg(1), 'python3');
    else
        row("microphone", 'scoring what was said', "off", 'no "verdict" entry',
            'only :speak needs it');
    endif;
    if lp_recorder() then
        prog_row("microphone", 'the level meter', lp_meter(), 'python3');
    endif;

    ;;; --- cards and pictures
    prog_row("pictures", 'drawing in the terminal', 'python3',
             'python3; without it a card opens in a viewer instead');
    for c in ['rsvg-convert' 'magick' 'convert'] do
        if not(conv) and lp_which(c) then c -> conv endif;
    endfor;
    row("pictures", 'turning a card into an image',
        if conv then "ok" else "missing" endif,
        conv or 'rsvg-convert, magick or convert',
        'brew install librsvg (or imagemagick); only for in-terminal cards');
    for c in ['/usr/bin/open' '/usr/bin/xdg-open' '/usr/bin/see'] do
        if not(opener) and sys_file_exists(c) then c -> opener endif;
    endfor;
    row("pictures", 'opening a card, sheet or booklet',
        if opener then "ok" else "missing" endif,
        opener or 'open, xdg-open or see',
        'the file is still written, and its path printed');

    ;;; --- content
    0 -> n;
    for f in lp_generated_files() do
        if sys_file_exists(find_dir() <> f) then n + 1 -> n endif;
    endfor;
    row("content", 'imported levels',
        if n == length(lp_generated_files()) then "ok"
        elseif n == 0 then "off" else "missing" endif,
        (n sys_>< '') <> ' of ' <> (length(lp_generated_files()) sys_>< '')
            <> ' built',
        'optional: tools/fetch-upstream.sh, then ./langpop import');
    for c in ['curl' 'gunzip' 'python3'] do
        prog_row("content", 'building them: ' <> c, c,
                 'only to fetch and import reference data');
    endfor;
enddefine;

define lp_deps_show();
    lvars r, group = false, missing = 0, required = 0, mark, need;
    printf('\nWhat langpop reaches for, and whether this machine has it.\n');
    for r in lp_deps() do
        unless r(1) == group then
            r(1) -> group; printf('\n  %p\n', [^group]);
        endunless;
        if     r(3) == "ok"  then 'ok     ' -> mark
        elseif r(3) == "off" then '--     ' -> mark
        else 'MISSING' -> mark; missing + 1 -> missing;
            if r(1) == "required" then required + 1 -> required endif;
        endif;
        r(2) -> need;
        until length(need) >= 34 do need <> ' ' -> need enduntil;
        printf('  %p  %p %p\n', [% mark, need, r(4) %]);
        if r(3) /== "ok" and r(5) then
            printf('             -> %p\n', [% r(5) %]);
        endif;
    endfor;
    printf('\n  ok = here.  -- = not set up, and nothing depends on it.\n');
    if missing == 0 then
        printf('  Nothing that is asked for is missing.\n');
    else
        printf('  %p thing(s) asked for and not found.  Only Poplog is required;\n',
               [^missing]);
        printf('  each of the others switches off the one feature named beside it.\n');
    endif;
enddefine;

;;; ---------------------------------------------------------------- sheets
;;; Something to take away from the screen and put on a desk.  Loaded on
;;; demand exactly as card.p is, and for the same reason.
vars lp_sheet_loaded = false;

define lp_load_sheet();
    unless lp_sheet_loaded then
        pop11_compile(langpop_dir <> 'sheet.p');
        true -> lp_sheet_loaded;
    endunless;
enddefine;

define lp_show_sheet(style);
    lvars style, path, why;
    lp_load_sheet();
    ;;; lp_card_open is card.p's, and opening the file is the whole point
    ;;; of printing one -- so the viewer comes along even when no card
    ;;; was ever asked for.
    unless lp_card_loaded then
        pop11_compile(langpop_dir <> 'card.p');
        true -> lp_card_loaded;
    endunless;
    lp_sheet_render(style, lp_user) -> (path, why);
    if why = 'no_such_style' then
        printf('  There is no "%p" sheet.  Try hiragana, katakana,\n', [^style]);
        printf('  youon, or :sheet for today.\n');
    elseif why then
        printf('  I cannot draw that: %p\n', [^why]);
    else
        printf('  %p\n', [^path]);
        unless lp_card_open(path) then
            printf('  No viewer here; the file is on disk.\n');
        endunless;
    endif;
enddefine;

;;; ------------------------------------------------ the check's own index
;;; Poplog's Prolog does not index clause heads: a goal whose first
;;; argument is bound still walks every clause of the predicate.  That
;;; is invisible at a hundred items and decisive at seven thousand.
;;; Measured on this graph (7,565 items, 12,505 requires facts), each
;;; violation timed on its own -- the sum is a little over the 402
;;; seconds `--check` took end to end, because the machine was busier
;;; the day of the profile:
;;;
;;;     reaches/2, inside violation(cycle(I))      414 s
;;;     requires_crosses_language                   16 s
;;;     requires_from_above                         10 s
;;;     everything else together                     4 s
;;;
;;; All three of the slow ones are the same mistake: a lookup written as
;;; a goal, run once per edge or once per path, each run scanning a
;;; clause list that grows with the content.  So the check builds the
;;; three tables it wants -- an item's language, an item's level, and
;;; the edges both ways -- in one pass each, and the clauses in
;;; graph/schema.pl ask those instead.
;;;
;;; FRESH ON EVERY CALL, and deliberately not lp_index's tables:
;;; tests/bad.pl replaces item/5, form/3 and requires/2 under a loaded
;;; graph on purpose, and a check reading a cache built before that would
;;; report on the graph that is gone.  check(graph) prepares them itself
;;; (lp_check_prepare below) so that a bare `?- check(graph).` is still
;;; a complete check and not a quiet one.
vars lp_ck_lang  = newproperty([], 8192, false, "perm"),
     lp_ck_level = newproperty([], 8192, false, "perm"),
     lp_ck_rank  = newproperty([],   64, false, "perm"),
     lp_ck_out   = newproperty([], 8192, [],    "perm"),
     lp_ck_in    = newproperty([], 8192, false, "perm");

;;; lang and level together, because `preschool` is a rung of both
;;; ladders and the two are not the same rung.
define lp_ck_key(lang, level) -> k;
    lvars lang, level, k = false;
    if lang and level then
        consword((lang sys_>< '') <> '/' <> (level sys_>< '')) -> k
    endif;
enddefine;

define lp_check_tables();
    lvars t, f, a, b, c;
    clearproperty(lp_ck_lang); clearproperty(lp_ck_level);
    clearproperty(lp_ck_rank); clearproperty(lp_ck_out);
    clearproperty(lp_ck_in);
    ;;; One query, three kinds of row, dispatched on the functor: three
    ;;; passes over the clause store in one traversal of the answers.
    for t in lp_ask("check_facts", 0) do
        prolog_functor(t) -> f;
        prolog_full_deref(prolog_arg(1, t)) -> a;
        prolog_full_deref(prolog_arg(2, t)) -> b;
        if f == "ck_item" then
            prolog_full_deref(prolog_arg(3, t)) -> c;
            b -> lp_ck_lang(a);
            c -> lp_ck_level(a);
        elseif f == "ck_rung" then
            prolog_full_deref(prolog_arg(3, t)) -> c;
            b -> lp_ck_rank(lp_ck_key(a, c));
        elseif f == "ck_edge" then
            lp_ck_out(a) <> [^b] -> lp_ck_out(a);
            true -> lp_ck_in(b);
        endif;
    endfor;
enddefine;

define :prolog lp_check_prepare/0(contn);
    lvars contn;
    lp_check_tables();
    chain(contn);
enddefine;

;;; A prerequisite in another language.  Both ends have to be items --
;;; requires/2 may name something the graph does not hold, and that is
;;; requires_unknown_item's violation to report, not this one's.
define :prolog lp_cross_lang/2(x, y, contn);
    lvars x, y, contn, a = lp_ck_lang(prolog_deref(x)),
          b = lp_ck_lang(prolog_deref(y));
    if a and b and a /== b then chain(contn) endif;
enddefine;

;;; A prerequisite from a HIGHER rung of the same ladder, which is a
;;; prerequisite a student cannot have met yet.
define :prolog lp_from_above/2(x, y, contn);
    lvars x, y, contn, i = prolog_deref(x), p = prolog_deref(y),
          la, lp, ni, np;
    lp_ck_lang(i) -> la; lp_ck_lang(p) -> lp;
    returnunless(la and lp and la == lp);
    lp_ck_rank(lp_ck_key(la, lp_ck_level(i))) -> ni;
    lp_ck_rank(lp_ck_key(lp, lp_ck_level(p))) -> np;
    if ni and np and np > ni then chain(contn) endif;
enddefine;

;;; IS THIS ITEM ON A CYCLE?  The question reaches/2 was answering, asked
;;; of nodes rather than of paths.
;;;
;;; reaches/2 enumerated every distinct ROUTE below an item, and a word
;;; whose kanji each require the kana has a great many routes that all
;;; arrive at the same forty-six places.  One visited set for the whole
;;; search is all the difference: a node already seen cannot lead
;;; anywhere new, so the walk is linear in the edges below the item
;;; instead of exponential in its branching.  The start is not marked,
;;; because arriving back at it is the answer.
;;;
;;; The two guards reaches/2 needed in front of it are gone: an item with
;;; no edge out stops at the first line, and one with no edge in cannot
;;; be arrived at.
define lp_ck_reaches_self(id) -> yes;
    lvars id, x, yes = false, stack = lp_ck_out(id),
          seen = newproperty([], 64, false, "perm");
    returnunless(stack /== [] and lp_ck_in(id));
    until stack == [] do
        hd(stack) -> x; tl(stack) -> stack;
        if x == id then true -> yes; return
        elseif not(seen(x)) then
            true -> seen(x);
            lp_ck_out(x) <> stack -> stack;
        endif;
    enduntil;
enddefine;

define :prolog lp_on_cycle/1(x, contn);
    lvars x, contn;
    if lp_ck_reaches_self(prolog_deref(x)) then chain(contn) endif;
enddefine;

;;; ------------------------------------------------------------------ main
;;; The modifiers, from the graph: characters a written form may hold
;;; that are not kana in their own right.  Built on first use, like the
;;; probes and the edges.
vars lp_mods = newproperty([], 64, false, "perm"), lp_mods_ready = false;

define lp_modifier_of(glyph) -> why;
    lvars glyph, m, why;
    unless lp_mods_ready then
        true -> lp_mods_ready;
        clearproperty(lp_mods);
        for m in lp_ask("modifiers", 0) do
            prolog_deref(prolog_arg(3, m))
                -> lp_mods(consword(prolog_full_deref(prolog_arg(1, m))
                                    sys_>< ''));
        endfor;
    endunless;
    lp_mods(consword(glyph sys_>< '')) -> why;
enddefine;

;;; Every character of every written form is either a kana the graph
;;; holds or a modifier the graph declares.
;;;
;;; This is a Pop-11 check and not a Prolog one because it has to walk a
;;; string character by character, and the characters are UTF-8: splitting
;;; an atom into them is what utf8_explode is for and what Prolog here is
;;; not.  So check(graph) proves the shape of the graph and this proves
;;; the content of its forms, and lp_check returns both.
;;;
;;; What it is for: recognise(hiragana) is measured over kana/5, which
;;; holds only the kana that stand for a mora on their own.  That is the
;;; right set to measure -- ゃ has no reading to type -- but it means the
;;; graph can hold a form with a character in it that nothing teaches and
;;; nothing checks.  Now it cannot, silently.
define lp_undeclared_kana() -> bad;
    lvars i, sc, f, cp, c, bad = [],
          seen = newproperty([], 64, false, "perm");
    lp_build_kana_rom();
    for i in lp_items do
        for sc in [hiragana katakana] do
            lp_form_of(i, sc) -> f;
            nextunless(f);
            for cp in [% utf8_explode(f sys_>< '') %] do
                consutf8(#| cp |#) -> c;
                nextif(lp_kana_rom(consword(c)));
                nextif(lp_modifier_of(c));
                ;;; okurigana notation, not a glyph: あ(う)
                nextif(c = '(' or c = ')');
                nextif(seen(c));
                true -> seen(c);
                bad <> [% 'undeclared_kana(' <> c <> ', ' <> (i sys_>< '')
                          <> ')' %] -> bad;
            endfor;
        endfor;
    endfor;
enddefine;

define lp_check() -> bad;
    lvars bad;
    lp_ask("graph", "check", 1) -> bad;         ;;; ?- check(graph).
    bad <> lp_undeclared_kana() -> bad;
enddefine;

;;; Poplog wraps terminal output at poplinewidth (70 by default), and
;;; hard-breaks at poplinemax, inserting a newline and a TAB.  That is
;;; sensible for a listing and wrong for a tutor: it had been cutting the
;;; resource URLs an assignment hands out, mid-token, so a student could
;;; not copy one -- `checked 2026-10-1\n\t9)`.  Nothing here wants
;;; automatic wrapping; what needs wrapping is wrapped by hand.
4000 -> poplinewidth;
4096 -> poplinemax;

;;; ----------------------------------------------- what the flags may say
;;; Which languages the graph actually holds, read off the ladders.
;;; Derived and not listed, for the reason lp_has_syllabary is derived:
;;; a third language arrives with its ladder and this answer follows.
define lp_langs() -> ls;
    lvars l, ls = [];
    for l in lp_ladders do
        unless member(hd(l), ls) then ls <> [% hd(l) %] -> ls endunless;
    endfor;
enddefine;

;;; The flags that take a value after them.
;;;
;;; EVERY ONE OF THEM read it as hd(tl(args)) with nothing in front of
;;; it, so `./langpop --lang` -- or any of the others with the value left
;;; off -- died with MISHAP NON-EMPTY LIST NEEDED and a Pop-11 stack
;;; trace, which tells a teacher nothing at all.  --voicetest is not in
;;; the list: its item is optional and it already looks before
;;; it takes.
lconstant NEEDS_VALUE = ['--lang' '--l1' '--user' '--name' '--data'
                         '--day-ms' '--chart' '--audio' '--rate'];

define lp_args_ok(args) -> ok;
    lvars args, a, ok = true, rest = args;
    until rest == [] do
        hd(rest) -> a;
        unless member(a, NEEDS_VALUE) then tl(rest) -> rest; nextloop endunless;
        if tl(rest) == [] or issubstring('--', hd(tl(rest))) == 1 then
            printf('%p wants a value after it.\n', [^a]);
            false -> ok;
            return;
        endif;
        tl(tl(rest)) -> rest;
    enduntil;
enddefine;

define lp_main();
    lvars args = poparglist, a, user = false, display = false,
          batch = false, checkonly = false, auditonly = false,
          depsonly = false, audioclean = false, sayyes = false,
          sheetonly = false, audioonly = false, rate = false,
          voicetest = false, vtitem = false, rest = [];
    find_dir() -> langpop_dir;
    returnunless(lp_args_ok(args));
    until args == [] do
        hd(args) -> a;
        if a = '--lang' then
            consword(hd(tl(args))) -> lp_lang;
            true -> lp_lang_asked;
            tl(tl(args)) -> args;
        elseif a = '--l1' then
            ;;; Which language the STUDENT already reads.  Default is the
            ;;; flip, so `--lang en` goes on meaning a Japanese reader.
            consword(hd(tl(args))) -> lp_l1;
            tl(tl(args)) -> args;
        elseif a = '--user' then consword(hd(tl(args))) -> user; tl(tl(args)) -> args;
        elseif a = '--name' then hd(tl(args)) -> display; tl(tl(args)) -> args;
        elseif a = '--batch' then true -> batch; tl(args) -> args;
        elseif a = '--data' then hd(tl(args)) -> lp_home_dir; tl(tl(args)) -> args;
        ;;; How long a day is.  Test instrumentation, and deliberately
        ;;; the only one: it scales the clock the review ladder and the
        ;;; period are measured against, so a run lasting seconds can
        ;;; cross both.  No outcome, threshold or interval order moves.
        elseif a = '--day-ms' then
            strnumber(hd(tl(args))) -> lp_day_ms; tl(tl(args)) -> args;
        elseif a = '--check' then true -> checkonly; tl(args) -> args;
        elseif a = '--audit' then true -> auditonly; tl(args) -> args;
        elseif a = '--deps' then true -> depsonly; tl(args) -> args;
        elseif a = '--audio-clean' then true -> audioclean; tl(args) -> args;
        elseif a = '--yes' then true -> sayyes; tl(args) -> args;
        elseif a = '--chart' then
            consword(hd(tl(args))) -> sheetonly; tl(tl(args)) -> args;
        elseif a = '--sheet' then "today" -> sheetonly; tl(args) -> args;
        elseif a = '--zine' then "zine" -> sheetonly; tl(args) -> args;
        elseif a = '--audio' then
            consword(hd(tl(args))) -> audioonly; tl(tl(args)) -> args;
        elseif a = '--voicetest' then
            true -> voicetest; tl(args) -> args;
            ;;; An optional ITEM after it, because whether a verdict is
            ;;; right depends on the word -- see lp_vt_only in audio.p --
            ;;; and because the question a teacher actually has is about
            ;;; one word that came out wrong.
            ;;;
            ;;; Held in a local and not put straight into lp_vt_only:
            ;;; audio.p is compiled lazily, below, and the declaration
            ;;; there initialises the variable, so a flag that assigned
            ;;; it here would be wiped between the argument and the test
            ;;; that reads it.  Which is what the first version did --
            ;;; `--voicetest w_gakkou` tested all 118 words.
            if args /== [] and not(issubstring('--', hd(args)) == 1) then
                consword(hd(args)) -> vtitem; tl(args) -> args;
            endif;
        elseif a = '--rate' then
            consword(hd(tl(args))) -> rate; tl(tl(args)) -> args;
        else conspair(a, rest) -> rest; tl(args) -> args;
        endif;
    enduntil;
    if lp_lang == "en" then "preschool" else "preschool" endif -> lp_level;
    lp_load();
    lp_index();
    ;;; A LANGUAGE THE GRAPH DOES NOT HOLD, refused here and not three
    ;;; procedures later.  `--lang jp` is the obvious guess for Japanese
    ;;; and the wrong one, and what it used to do was print the greeting,
    ;;; ask for a username, and then die inside lp_load_profile on
    ;;; hd(lp_levels("jp")) -- an empty ladder, so no level to start at.
    ;;; From the outside that reads as "it will not start", with a
    ;;; Pop-11 stack trace for an explanation.
    unless member(lp_lang, lp_langs()) then
        printf('I have no %p ladder.  I teach: %p\n',
               [% lp_lang, lp_langs() %]);
        return;
    endunless;
    ;;; And the same for --l1.  A language nobody has glosses in would
    ;;; not crash -- lp_word_question falls back to the item's own
    ;;; language -- but a silent fallback is how a session becomes
    ;;; unexplainable, and the flag was given for a reason.
    if lp_l1 and not(member(lp_l1, lp_langs())) then
        printf('I hold no glosses in %p.  I have: %p\n',
               [% lp_l1, lp_langs() %]);
        return;
    endif;
    ;;; On demand everywhere else, but every mode below has to know up
    ;;; front whether it can ask a listening question: lp_verifiable
    ;;; ("hear") is consulted by the plan, the gate, --audit and --check,
    ;;; long before anything would have asked to hear a word.  A machine
    ;;; with no audio.conf still never compiles audio.p.
    if sys_file_exists(lp_audio_conf_path()) then lp_load_audio() endif;
    ;;; Before the check, because a hollow rung is a fact about the
    ;;; graph and wants no student bound to it.
    if auditonly then lp_audit_show(); return endif;
    ;;; What this machine has of what the tutor reaches for.  No student.
    if depsonly then lp_deps_show(); return endif;
    ;;; Recordings the present config would never play.  Lists; removes
    ;;; only with --yes.
    if audioclean then
        lp_load_audio();
        lp_audio_clean(sayyes);
        return;
    endif;
    ;;; Ahead of time, and with no student: the audio of an item is a
    ;;; property of the graph, like a card.
    if audioonly then
        lp_load_audio();
        lp_audio_show(audioonly, rate);
        return;
    endif;
    ;;; The voice as its own first student: say each scoreable word as
    ;;; written and with the beat dropped, and demand the scorer tell
    ;;; them apart.  First-pass validation with nobody in the loop -- no
    ;;; microphone is touched, so it runs anywhere the voice does.
    if voicetest then
        lp_load_audio();
        if vtitem then vtitem -> lp_vt_only endif;
        lvars va, vd, vab;
        lp_voice_test(rate) -> (va, vd, vab);
        return;
    endif;
    ;;; A chart needs no student; today's sheet needs one, and says so
    ;;; rather than drawing an empty page under somebody's name.
    if sheetonly then
        lvars spath, swhy;
        lp_load_sheet();
        if user then
            user -> lp_user; lp_load_profile(user).erase;
        endif;
        lp_sheet_render(sheetonly, user) -> (spath, swhy);
        if swhy then printf('sheet: %p\n', [^swhy])
        else printf('sheet: wrote %p\n', [^spath]) endif;
        return;
    endif;
    if checkonly then
        lvars bad = lp_check(), v;
        if bad == [] then
            printf('graph: %p items, %p ladder levels, %p exit criteria, no violations\n',
                   [% length(lp_items), length(lp_ladders), length(lp_exits) %]);
        else
            for v in bad do printf('VIOLATION %p\n', [% lp_term_str(v) %]) endfor;
        endif;
        return;
    endif;
    ;;; --rate outside --audio is the student saying how they want to be
    ;;; spoken to for the whole session.  audio.p may not be loaded yet,
    ;;; so the name is held and lp_load_audio picks it up.
    if rate then rate -> lp_rate_want; true -> lp_rate_asked endif;
    ;;; A teacher is needed before the profile is read, because the
    ;;; greeting and the username question come first and somebody has
    ;;; to ask them.  So this is the language as it stands now -- the
    ;;; flag, or the default.
    lp_load_persona(if lp_lang == "en" then 'hill' else 'aoi' endif);
    lvars uwhy;
    if user then
        ;;; --user is checked like a typed one, and refused rather than
        ;;; re-asked: a flag in a script has nobody to answer.
        consword(lp_norm(user sys_>< '')) -> user;
        if (lp_username_why(user) ->> uwhy) then
            printf('--user: %p.\n', [^uwhy]);
            return;
        endif;
    else
        lp_greet();
        repeat
            printf('Username?  ');
            sysflush(popdevout);
            lvars line = lp_readline();
            if line == termin then return endif;
            quitunless(lp_username_why(lp_norm(line)) ->> uwhy);
            printf('  (%p.)\n', [^uwhy]);
        endrepeat;
        consword(lp_norm(line)) -> user;
    endif;
    lvars was = lp_lang;
    lp_register(user, display, batch);
    ;;; AND AGAIN, if the profile turned out to be studying the other
    ;;; one.  Without this the student gets the teacher their flag named
    ;;; and the curriculum their file named: Mr Hill asking for
    ;;; hiragana, which is the bug this pair of calls exists to prevent.
    unless lp_lang == was then
        lp_load_persona(if lp_lang == "en" then 'hill' else 'aoi' endif);
    endunless;
    lp_session();
enddefine;


;;; Loaded as a library (the test suite does this) there is no session:
;;;     vars langpop_lib = true;
;;;     load 'langpop.p';
unless isdefined("langpop_lib") then
    lp_main();
    ;;; AND STOP, rather than letting lp_main RETURN.
    ;;;
    ;;; Run the documented way -- ./poplog basepop11 langpop.p -- it
    ;;; makes no difference: the engine exits when the file has been
    ;;; compiled, and a pty session confirms it.  It matters when
    ;;; langpop.p is LOADED INTO A LIVE POP-11, which is a thing
    ;;; people do and which `langpop_lib` only covers if they
    ;;; remember to set it.  There, returning drops whoever just
    ;;; said goodbye at a `: ` prompt that COMPILES WHAT THEY TYPE,
    ;;; and a session was reported ending that way -- a stray line
    ;;; compiled after the signoff, then a segmentation fault at a
    ;;; line number the file does not have.
    ;;;
    ;;; Nothing is lost either way: lp_save runs BEFORE the signoff,
    ;;; not after it, so by the time any of that can happen the
    ;;; profile is already on disk.
    sysexit();
endunless;
