;;; tests/test_langpop_audio.p -- suite for audio.p.
;;;
;;;     poplog basepop11 tests/test_langpop_audio.p </dev/null
;;;
;;; THE SUITE RUNS WITH NO MODEL INSTALLED, and that is the first thing
;;; it checks.  Kokoro is not a dependency of langpop; a voice is a
;;; command named in a config file, so the tutor has to work on a machine
;;; that has none -- which is every machine in CI and most machines a
;;; student has.  Half these checks are about the absent case.
;;;
;;; Where a voice IS wanted, the suite writes its own: `cp %i %o` is a
;;; perfectly good text-to-speech engine for testing everything except
;;; the sound, and the sound is the one thing a test cannot judge.  What
;;; can be tested is that the command was handed the text in a file, ran
;;; once per item, and did not run again for a cache hit.

uses poptest;
uses utf8;

vars langpop_lib = true, langpop_audio_lib = true;
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../langpop.p');
pop11_compile(HERE <> '../audio.p');

find_dir() -> langpop_dir;
lp_load();
lp_index();

;;; Audio goes to a temp dir, never a real person's home.
lvars tmpdir = '/tmp/langpop-audio-test-' sys_>< sys_real_time() sys_>< '/';
sysobey('mkdir -p ' <> tmpdir);
tmpdir -> lp_home_dir;

define has(needle, hay);
    lvars needle, hay;
    issubstring(needle, hay) /== false;
enddefine;

;;; -------------------------------------------------- with no voice at all
;;; Nothing is configured yet, so this is the state every fresh checkout
;;; is in.
lp_voices_load();
check_true('no voice is configured', not(lp_audio_ready("ja")));
check_true('nor for English', not(lp_audio_ready("en")));

lvars path, made, why;
lp_audio_name("hi_a", false) -> (path, why);
check('a name needs a voice to name the file after', why, 'no_voice');
lp_audio_path("hi_a", false) -> (path, why);
check('and so does a lookup', why, 'no_voice');
lp_audio_make("hi_a", false) -> (path, made, why);
check('making one says so plainly', why, 'no_voice');
check_true('and writes nothing', not(sys_file_exists(tmpdir <> 'audio')));

;;; ------------------------------------------------- what there is to say
;;; This half needs no voice: it is a question about the graph.
lvars text;
lp_audio_text("hi_a") -> (text, why);
check('a kana is said as its glyph', text, 'あ');
check_true('the form comes back as a STRING, not a word',
           isstring(text));

lp_audio_text("w_gakkou") -> (text, why);
check('a word is said as its kana', text, 'がっこう');

;;; Romaji is not Japanese text.  A voice handed `gakkou` reads English.
check_true('romaji exists on that item but is not what is said',
           lp_form_of("w_gakkou", "romaji") /== false);

;;; A pattern's form has a hole in it, and a voice would read the hole.
lp_audio_text("p_kore_wa_desu") -> (text, why);
check('a pattern with a blank is not said', why, 'has_blank');
check_true('and nothing is handed back to say', text == false);

;;; A skill is an abstraction; there is no utterance for `mora_count`.
lp_audio_text("mora_count") -> (text, why);
check('a skill has no spoken form', why, 'no_spoken_form');

lp_audio_text("no_such_thing_at_all") -> (text, why);
check('an unknown item is unknown', why, 'no_such_item');

;;; WHICH SCRIPT, which the language does not settle.  A client that
;;; synthesises for itself configures its voice by something like a
;;; BCP-47 tag, and `ja` plus `katakana` is a different instruction from
;;; `ja` plus `kanji`: the second means SPOKEN_JA reached its last resort
;;; and the reading was missing.
check('a kana is said from its own script', lp_audio_script("hi_a"), "hiragana");
check('a word is said from its kana, not its kanji',
      lp_audio_script("w_gakkou"), "hiragana");
check('and English from the Latin script',
      lp_audio_script("t_mansion"), "latin");
check_true('an unknown item has no script either',
           lp_audio_script("no_such_thing_at_all") == false);
;;; Asked twice, answered the same way: the two walk the same constant in
;;; the same order, so they cannot disagree about which form was taken.
check_true('the script is the script the text actually came from',
           lp_form_of("w_gakkou", lp_audio_script("w_gakkou")) /== false);

;;; A KANJI'S KUN READING carries okurigana brackets -- もっ(て) -- and the
;;; brackets are for the eye.  They used to reach both the voice and
;;; lp_morae, and the mora count is what the geminate scorer divides by:
;;; at four morae instead of three, a DROPPED beat in 以 scored as held.
check('the kun brackets are notation and are not said',
      lp_strip_notation('もっ(て)'), 'もって');
check_true('the display form keeps them',
           lp_kind("k_4ee5") == false
           or issubstring('(', lp_form_of("k_4ee5", "hiragana") sys_>< '')
              /== false);
if lp_kind("k_4ee5") then
    lp_audio_text("k_4ee5") -> (text, why);
    check_true('and what the voice is handed has none',
               why == false and issubstring('(', text) == false);
    check('so the mora count is the word\'s', lp_morae(text), 3);
endif;

;;; A sound contrast carries IPA and no word.  /l/ is a sound, not
;;; something a voice can be asked to pronounce on its own -- it is heard
;;; through the words that exercise it, which the graph already links.
lvars ipa_only = false, i;
for i in lp_items do
    if lp_ilang(i) == "en" and lp_form_of(i, "ipa")
       and not(lp_form_of(i, "latin")) then
        i -> ipa_only; quitloop;
    endif;
endfor;
if ipa_only then
    lp_audio_text(ipa_only) -> (text, why);
    check('IPA is a notation and is never read aloud', why, 'no_spoken_form');
endif;

;;; ------------------------------------------------------ bytes to send
;;; A PATH IS NO USE TO A CLIENT THAT DOES NOT SHARE THE DISK, so the
;;; sound has to be able to travel as bytes.  An encoder is either
;;; exactly right or worthless, and the padding is where a hand-written
;;; one goes wrong, so these are RFC 4648's own vectors.
check('base64 of nothing is nothing', lp_base64(''), '');
check('one byte is two characters and two pads', lp_base64('f'), 'Zg==');
check('two bytes are three and one', lp_base64('fo'), 'Zm8=');
check('three bytes are four and no padding', lp_base64('foo'), 'Zm9v');
check('and then the cycle starts again', lp_base64('foob'), 'Zm9vYg==');
check('five bytes', lp_base64('fooba'), 'Zm9vYmE=');
check('six bytes', lp_base64('foobar'), 'Zm9vYmFy');
check('and the sentence vector', lp_base64('any carnal pleasure.'),
      'YW55IGNhcm5hbCBwbGVhc3VyZS4=');

;;; THE TOP BIT, which is the whole reason lp_read_bytes exists.  A wav
;;; is full of bytes over 127 and a text device is not promised to hand
;;; them back unchanged -- so the encoder has to be right about them and
;;; the reader has to be raw.
check('a byte with the top bit set survives',
      lp_base64(consstring(255, 1)), '/w==');
check('and a pair of them', lp_base64(consstring(255, 254, 2)), '//4=');
;;; No line breaks.  LIB * MIMENCODE wraps at 72 columns, which is right
;;; for a mail body and wrong for a JSON string.
check_true('and nothing is wrapped, however long it runs',
           issubstring('\n', lp_base64(lp_base64(
               'the quick brown fox jumped over the lazy dog, twice over')))
           == false);

;;; ------------------------------------------------------------- the key
;;; Same text, same voice, same model -> same name, or the cache never
;;; hits.  Change any one of the three and the name has to move, or the
;;; student hears the old reading of a corrected word.
define conf(cmd, voice, model);
    lvars cmd, voice, model;
    lp_write_file(lp_audio_conf_path(),
        '{"ja": {"cmd": "' <> cmd <> '", "voice": "' <> voice
        <> '", "model": "' <> model <> '"},'
        <> ' "en": {"cmd": "' <> cmd <> '", "voice": "' <> voice
        <> '", "model": "' <> model <> '"}}');
    lp_voices_load();
enddefine;

;;; The same, with rates declared.  Two configs rather than one argument
;;; because the point of several checks below is a voice that has NO rate
;;; control -- which is a config with no `rates` key, not an empty one.
define conf_rates(cmd, voice, model, rates);
    lvars cmd, voice, model, rates;
    lp_write_file(lp_audio_conf_path(),
        '{"ja": {"cmd": "' <> cmd <> '", "voice": "' <> voice
        <> '", "model": "' <> model <> '", "rates": ' <> rates <> '},'
        <> ' "en": {"cmd": "' <> cmd <> '", "voice": "' <> voice
        <> '", "model": "' <> model <> '", "rates": ' <> rates <> '}}');
    lp_voices_load();
enddefine;

lvars callfile = tmpdir <> 'calls';
lvars stub = 'echo x >> ' <> callfile <> '; cp %i %o';

conf(stub, 'jf_alpha', 'stub-1');
check_true('a voice is configured now', lp_audio_ready("ja"));

lvars n1, n2, n3, n4;
lp_audio_name("hi_a", false) -> (n1, why);
check_true('a name is produced', why == false);
lp_audio_name("hi_a", false) -> (n2, why);
check('the same question gives the same name', n2, n1);
check_true('the voice is in the name, so two voices do not collide',
           has('jf_alpha', n1));
check_true('and the language is in the path', has('/ja/', n1));

conf(stub, 'jf_beta', 'stub-1');
lp_audio_name("hi_a", false) -> (n3, why);
check_true('a different voice is a different file', n3 /= n1);

conf(stub, 'jf_alpha', 'stub-2');
lp_audio_name("hi_a", false) -> (n4, why);
check_true('a different model is a different file', n4 /= n1);
check_true('even with the voice unchanged', has('jf_alpha', n4));

;;; The text is the fourth part of the key, and it is the one that moves
;;; when a curator corrects a form.  Two items with different text must
;;; not land on one file.
conf(stub, 'jf_alpha', 'stub-1');
lvars na, ni;
lp_audio_name("hi_a", false) -> (na, why);
lp_audio_name("hi_i", false) -> (ni, why);
check_true('two items are two files', na /= ni);

;;; ------------------------------------------------------- rendering once
lp_audio_path("hi_a", false) -> (path, why);
check('nothing is cached yet', why, 'not_generated');
check_true('and asking did NOT run the voice',
           lp_read_file(callfile) == false);

lp_audio_make("hi_a", false) -> (path, made, why);
check_true('rendering succeeds', why == false);
check_true('and says it rendered', made);
check_true('the file is on disk', sys_file_exists(path));
check_true('with bytes in it', sysfilesize(path) > 0);
check('the voice ran exactly once', length(lp_read_file(callfile)), 2);

;;; The text reached the command THROUGH A FILE.  The stub copies that
;;; file to the output, so the output is the text -- which is how this
;;; suite knows the kana arrived intact rather than as whatever the shell
;;; made of them.
check('the text arrived as bytes, unmangled', lp_read_file(path), 'あ');

;;; And off the disk again the raw way, which is the path a client that
;;; cannot see this filesystem gets its sound by.  あ is three bytes of
;;; UTF-8 -- E3 81 82 -- so the answer is checkable by eye, and every one
;;; of those three has the top bit set.
check('the raw read agrees with the text read on length',
      datalength(lp_read_bytes(path)), datalength(lp_read_file(path)));
check('and あ comes back through raw read and base64 together',
      lp_base64(lp_read_bytes(path)), '44GC');
check_true('a file that is not there reads as false, not as empty',
           lp_read_bytes(path <> '.nope') == false);

lp_audio_make("hi_a", false) -> (path, made, why);
check_true('a second ask is not a second render', not(made));
check_true('and no error', why == false);
check('the voice still ran only once', length(lp_read_file(callfile)), 2);

lp_audio_path("hi_a", false) -> (path, why);
check_true('and now the lookup finds it', why == false);

;;; The scratch file holding the text is not left behind: a cache
;;; directory full of .wav.txt is clutter in somebody's home.
check_true('the text file is cleaned up',
           not(sys_file_exists(path <> '.txt')));

;;; ---------------------------------------------------------- provenance
;;; A sidecar per file, so a cached wav can always answer what made it.
lvars side = lp_read_file(substring(1, length(path) - 4, path) <> '.json'),
     prov = json_parse(side);
check_true('a sidecar is written', side /== false);
check('it names the item', prov('item'), 'hi_a');
check('the text that was said', prov('text'), 'あ');
check('the voice', prov('voice'), 'jf_alpha');
check('and the model, which the engine cannot detect and so records',
      prov('model'), 'stub-1');
check_true('and the command, so a bad render can be reproduced',
           has('cp %i %o', prov('command')));

;;; ---------------------------------------------------------- a whole level
;;; Ahead of time: the reason --audio exists.
lvars m, c, sk;
lp_audio_level("preschool", false) -> (m, c, sk);
check_true('most of the level renders', m > 100);
check('and the one already cached is counted as cached', c, 1);
check_true('and the rest is reported, not silently dropped', length(sk) > 0);

;;; Everything skipped is skipped for a NAMED reason, and the reasons are
;;; the ones above -- a skill or a blank, never a failure.
lvars e, reasons = [];
for e in sk do
    unless member(hd(tl(e)), reasons) then
        conspair(hd(tl(e)), reasons) -> reasons;
    endunless;
endfor;
lvars odd = false, r;
for r in reasons do
    unless r == "no_spoken_form" or r == "has_blank" then true -> odd endunless;
endfor;
check_true('reasons were given at all', reasons /== []);
check_true('and the only reasons are the graph\'s own', not(odd));

lp_audio_level("preschool", false) -> (m, c, sk);
check('a second pass renders nothing', m, 0);
check_true('because it is all cached', c > 100);

;;; ------------------------------------------------- the listening page
;;; The one part of Stage 0 that is not wiring is a judgement, and a
;;; judgement wants every file on one page.
lvars page, pwhy;
lp_audio_index("preschool") -> (page, pwhy);
check_true('the page is written', pwhy == false);
lvars html = lp_read_file(page);
check_true('it is a document', has('<!doctype html>', html));
check_true('with a charset, because the labels are Japanese',
           has('<meta charset="utf-8">', html));
check_true('a glyph reaches the page', has('あ', html));
check_true('and an audio element to play it', has('<audio controls', html));
;;; A relative src, because the page sits in the directory the wavs are
;;; in.  An absolute path works until the directory moves.
check_true('the src is a bare filename, not a path',
           not(has('src="/', html)));
check_true('the voice and model are named on the page, since that is '
           <> 'what is being judged',
           has('jf_alpha', html) and has('stub-1', html));

;;; ------------------------------------------------------- a broken voice
;;; A command can exit 0 and write nothing.  That is not a render, and a
;;; student must not be handed a zero-byte file as though it were a word.
conf('true', 'jf_alpha', 'stub-3');
lp_audio_make("hi_u", false) -> (path, made, why);
check('a voice that writes nothing is a failure', why, 'voice_failed');
check_true('and no path is offered', path == false);

;;; A command that does not exist is the same answer, not a crash.
conf('nosuchcommand-langpop', 'jf_alpha', 'stub-4');
lp_audio_make("hi_u", false) -> (path, made, why);
check('a voice that is not installed is the same answer', why, 'voice_failed');

;;; ------------------------------------------------------------- the rate
;;; A learner asks for slower, not for 0.7.  The engine's scale lives in
;;; the engine's config and langpop uses the three names.

;;; A voice with no rate control at all -- which is most of the ways a
;;; command can be wired up, and the state the checks above ran in.
conf(stub, 'jf_alpha', 'stub-1');
check('a voice with no rates offers exactly one',
      lp_audio_rates("ja"), [normal]);
lp_audio_make("hi_a", "slow") -> (path, made, why);
check('and does not pretend to go slow', why, 'no_such_rate');
check_true('nothing is written for a rate that does not exist',
           path == false);

lvars val, ok;
lp_audio_rate_value("ja", "normal") -> (val, ok);
check_true('normal is a rate it does have', ok);
check_true('with nothing to substitute, which is the point', val == false);

;;; Declared out of order on purpose: the config is an object and
;;; json_parse gives a property, so declaration order is not preserved.
;;; The order the student is offered has to come from us.
conf_rates(stub, 'jf_alpha', 'stub-1',
           '{"fast": "1.3", "slow": "0.7", "normal": "1.0"}');
check('the rates are offered slowest first, not in config order',
      lp_audio_rates("ja"), [slow normal fast]);

;;; A name outside the three is dropped rather than honoured: see the
;;; header of audio.p.  A dial is not what a tutor needs.
conf_rates(stub, 'jf_alpha', 'stub-1',
           '{"slow": "0.7", "glacial": "0.2"}');
check('an unrecognised name is not offered',
      lp_audio_rates("ja"), [slow normal]);
check_true('and normal is supplied even when the config forgot it',
           member("normal", lp_audio_rates("ja")) /== false);
lp_audio_rate_value("ja", "normal") -> (val, ok);
check_true('as a rate with no value, so the command is left alone',
           ok and val == false);

;;; --------------------------------------------- the rate is part of the key
conf_rates(stub, 'jf_alpha', 'stub-1',
           '{"slow": "0.7", "normal": "1.0", "fast": "1.3"}');
lvars slowp, normp, fastp;
lp_audio_name("hi_a", "slow") -> (slowp, why);
lp_audio_name("hi_a", "normal") -> (normp, why);
lp_audio_name("hi_a", "fast") -> (fastp, why);
check_true('three rates are three files', slowp /= normp and normp /= fastp);
check_true('and the rate is in the name, so a directory can be read',
           has('-slow-', slowp) and has('-normal-', normp));

;;; The VALUE goes through the hash: a config that redefines slow from
;;; 0.7 to 0.8 has to invalidate what 0.7 produced, or the student goes
;;; on hearing the old speed under the new name.
lvars slow07 = slowp;
conf_rates(stub, 'jf_alpha', 'stub-1',
           '{"slow": "0.8", "normal": "1.0", "fast": "1.3"}');
lp_audio_name("hi_a", "slow") -> (slowp, why);
check_true('redefining a rate invalidates its cache', slowp /= slow07);
check_true('and the name still says slow', has('-slow-', slowp));

;;; ------------------------------------------------- %r reaches the command
lvars ratefile = tmpdir <> 'rates';
conf_rates('echo %r >> ' <> ratefile <> '; cp %i %o',
           'jf_alpha', 'stub-1',
           '{"slow": "0.7", "normal": "1.0", "fast": "1.3"}');
lp_audio_make("hi_ka", "slow") -> (path, made, why);
check_true('a slow render succeeds', why == false and made);
check_true('the engine was handed ITS number, not our name',
           has('0.7', lp_read_file(ratefile)));
check_true('and not the name we call it by',
           not(has('slow', lp_read_file(ratefile))));

lp_audio_make("hi_ka", "fast") -> (path, made, why);
check_true('and a fast one is a separate render', made);
check_true('with the other number',
           has('1.3', lp_read_file(ratefile)));

;;; --------------------------------------------------- the student's rate
;;; `false` means "whatever they are listening at", which is what every
;;; call that does not care about rate passes.
"slow" -> lp_rate;
lvars deflt;
lp_audio_name("hi_a", false) -> (deflt, why);
lp_audio_name("hi_a", "slow") -> (slowp, why);
check('a false rate is the student\'s rate', deflt, slowp);
"normal" -> lp_rate;
lp_audio_name("hi_a", false) -> (deflt, why);
check_true('and it moves when they change it', deflt /= slowp);

;;; ------------------------------------------- rhythm is not rate-neutral
;;; Japanese length is contrastive: きて and きって differ by a beat of
;;; silence.  Every engine stretches those durations under a rate change
;;; and none promises to stretch a closure by the same factor as the
;;; vowel beside it -- so the tutor says which items that applies to.
check_true('a geminate carries contrastive length',
           lp_audio_timing("w_gakkou"));
check_true('and a plain kana does not', not(lp_audio_timing("hi_a")));

lvars long_v = false, moraic = false;
for i in lp_items do
    nextunless(lp_ilang(i) == "ja");
    if not(long_v) and issubstring('ー', lp_form_of(i, "katakana") sys_>< '')
    then i -> long_v endif;
    if not(moraic) and issubstring('ん', lp_form_of(i, "hiragana") sys_>< '')
    then i -> moraic endif;
endfor;
if long_v then
    check_true('a long vowel mark counts too', lp_audio_timing(long_v));
endif;
if moraic then
    check_true('and a moraic n', lp_audio_timing(moraic));
endif;

;;; A skill has no text, so the question does not arise -- and must not
;;; raise either.
check_true('an item with nothing to say is not timing sensitive',
           not(lp_audio_timing("mora_count")));

;;; ---------------------------------------- provenance records the rate
lp_audio_make("w_gakkou", "slow") -> (path, made, why);
check_true('a word renders slow', why == false);
lvars side2 = lp_read_file(substring(1, length(path) - 4, path) <> '.json'),
     prov2 = json_parse(side2);
check('the sidecar names the rate', prov2('rate'), 'slow');
check('and the number the engine was given', prov2('rate_value'), '0.7');
check_true('and that this one is timing sensitive, which is why it matters',
           prov2('timing_sensitive'));

;;; ------------------------------------------- the page gets a column each
;;; One column per rate something was rendered at -- not per rate the
;;; config declares, because an empty `fast` column reads as a voice that
;;; cannot go fast.
lp_audio_level("preschool", "normal") -> (m, c, sk);
lp_audio_index("preschool") -> (page, pwhy);
check_true('the page is written', pwhy == false);
lp_read_file(page) -> html;
check_true('with a column for the rate that was rendered',
           has('<th>normal</th>', html));
;;; `fast` is here because ONE item was rendered fast above, which is the
;;; rule working rather than a stray: a column appears when anything has
;;; that rate, and the items that do not get an empty cell rather than a
;;; missing column or a broken player.
check_true('a rate one item has gives a column', has('<th>fast</th>', html));
check_true('and an item without it has an empty cell there',
           has('</audio></td><td></td>', html));
check_true('the timing mark is on the page, with its explanation',
           has('&#9834;', html) and has('contrastive length', html));

lp_audio_level("preschool", "slow") -> (m, c, sk);
lp_audio_index("preschool") -> (page, pwhy);
lp_read_file(page) -> html;
check_true('now there are two columns',
           has('<th>slow</th>', html) and has('<th>normal</th>', html));

;;; ------------------------------------------------ the listening question
;;; Stage 0.5.  `hear` was parked behind a microphone with `produce`,
;;; when hearing needs a SPEAKER: play the word, the student types what
;;; they heard, and the grading is exact match exactly as it is for
;;; reading.  These checks are mostly about the conditions, because
;;; getting those wrong is how a tutor comes to ask a question it cannot
;;; play or score a channel it cannot test.

;;; --- with no voice, nothing has changed about anything
lp_write_file(lp_audio_conf_path(), '{}');
lp_voices_load();
check_true('with no voice, hearing is not verifiable',
           not(lp_verifiable("hear")));
check_true('and lp_can_hear says so', not(lp_can_hear()));
lvars hsh, hpr, hans, hopt;
lp_question("w_neko", "hear") -> (hsh, hpr, hans, hopt);
check('no voice, no listening question', hsh, "none");
check_true('and the pool is empty', lp_hear_plan() == []);
check_true('so the audit still reports needs_audio, not a score of zero',
           not(lp_probeable("w_neko", "hear")));

;;; Reading is untouched by all of this, which is the property that
;;; matters most: installing or not installing a voice must not change
;;; what a reading question is.
lp_question("w_neko", "read") -> (hsh, hpr, hans, hopt);
check('a reading question is unaffected', hsh, "type");

;;; --- a voice, but nothing rendered yet
;;; An n5 word, because every pre-school word was rendered by the level
;;; pass above -- and an item nobody has rendered is exactly the case
;;; this pair of checks is about.
lvars unsaid = false, ui;
for ui in lp_items do
    if lp_ilang(ui) == "ja" and lp_kind(ui) == "word"
    and lp_ilevel(ui) == "n5" then ui -> unsaid; quitloop endif;
endfor;

conf_rates('cp %i %o', 'jf_alpha', 'stub-1',
           '{"slow": "0.7", "normal": "1.0"}');
check_true('a voice makes hearing verifiable in principle',
           lp_verifiable("hear"));

;;; --- AND WHICH KIND OF SHORT IT IS
;;; An item nobody has rendered is not askable, and it is also not
;;; MISSING: the content is in the graph and one command says it.  The
;;; audit reported both as `short`, and `short` is defined in langpop.p's
;;; own legend as curation -- the criterion works, the content is thin --
;;; so a reader went looking for words that were already there.  ja/n5
;;; read `short by 737` with 823 words present, every one of them with
;;; kana.
if unsaid then
    check_true('an unrendered item cannot be asked',
               not(lp_probeable(unsaid, "hear")));
    check_true('and yet it is renderable, which is the other fact',
               lp_renderable(unsaid, "hear"));
endif;

;;; No channel but hearing waits on a voice, so there the two questions
;;; are one question and must give one answer.
check('on another channel renderable and askable are the same question',
      lp_renderable("w_neko", "read") and true,
      lp_probeable("w_neko", "read") and true);

;;; A skill has no utterance at all, so no amount of rendering reaches
;;; it -- which is the case that must stay `short` or `no_probe` and
;;; never become `unrendered`.
check_true('a skill is not renderable on a channel it has not got',
           not(lp_renderable("mora_count", "hear")));

;;; And the verdict itself.  Pre-school was rendered by the level pass
;;; above and n5 was not, so the two rungs must not read the same way.
if unsaid then
    lvars arow = false, ar;
    for ar in lp_audit() do
        if ar(1) == "ja" and ar(2) == "n5"
        and issubstring('hear', lp_term_str(ar(3))) /== false then
            ar -> arow; quitloop
        endif;
    endfor;
    if arow then
        check('a rung whose words are all unsaid reads unrendered',
              arow(4), "unrendered");
    endif;
    for ar in lp_audit() do
        if ar(1) == "ja" and ar(2) == "preschool"
        and issubstring('hear', lp_term_str(ar(3))) /== false then
            ar -> arow; quitloop
        endif;
    endfor;
    check('and the rung that was rendered reads ok', arow(4), "ok");
endif;

;;; --- AND WHOSE VOICE IT IS: the client's claim
;;; A voice is installed now, so every check in this block is about the
;;; claim alone.  lp_client_caps is false here and by default everywhere,
;;; which means NO CLAIM MADE and not a claim of nothing: ./langpop
;;; itself, the oracle and every caller written before the field existed
;;; say nothing at all, and must keep exactly the behaviour they had.
check_true('no claim made means this installation answers for itself',
           lp_can_hear());

{% false, [], false, false %} -> lp_client_caps;
check_true('a client that said it has no speaker cannot hear',
           not(lp_can_hear()));
check_true('and hearing stops being verifiable for it',
           not(lp_verifiable("hear")));
check_true('so its listening pool is empty, as with no voice at all',
           lp_hear_plan() == []);
;;; The same consequence as a missing voice, and deliberately so: the
;;; audit must go on saying needs_audio rather than reporting a listening
;;; vocabulary of zero, which reads as a student who failed instead of a
;;; tutor that cannot ask.
check_true('and the audit still says cannot-check, not a score of zero',
           not(lp_probeable("w_neko", "hear")));

{% true, [], false, false %} -> lp_client_caps;
check_true('a client with a speaker can hear again', lp_can_hear());

;;; TTS IS CARRIED AND NOT YET TRUSTED, which is exactly where this
;;; change stops.  A client that can synthesise Japanese itself is
;;; recorded as able to, and still gets no listening question, because
;;; lp_hear_question wants a wav cached HERE at the normal rate.  When
;;; that goes, this check changes and `timing_sensitive` has to gain
;;; teeth in the same breath.
{% false, [ja], false, false %} -> lp_client_caps;
check('the claim is carried', lp_cap_tts(), [ja]);
check_true('and does not by itself make hearing possible',
           not(lp_can_hear()));
;;; And a client that declared its audio without naming a language it
;;; can speak has claimed NO languages -- an empty list, which is a
;;; claim, where false would have meant it never said anything.
{% true, [], false, false %} -> lp_client_caps;
check('a claim of nothing is an empty list', lp_cap_tts(), []);
false -> lp_client_caps;
check('and no claim at all reads the same way to a caller', lp_cap_tts(), []);

;;; Reading is untouched by every one of these, which is the property
;;; that matters most -- the same one asserted above for a missing voice.
;;; Asked under the strongest claim against it: no speaker at all.
{% false, [], false, false %} -> lp_client_caps;
lp_question("w_neko", "read") -> (hsh, hpr, hans, hopt);
check('a reading question is unaffected by what the client can play',
      hsh, "type");

false -> lp_client_caps;
check_true('and no claim is the state everything below runs in',
           lp_can_hear());

;;; THE STUDENT'S SWITCH, :audio off.  The machine can speak and the
;;; student has said not to: no listening question is possible, exactly
;;; as for a client with no speaker, and reading carries on untouched.
false -> lp_sound;
check_true(':audio off means no listening questions', not(lp_can_hear()));
check_true('so the listening pool is empty', lp_hear_plan() == []);
lp_question("w_neko", "read") -> (hsh, hpr, hans, hopt);
check('and reading is unaffected by it', hsh, "type");
;;; BUT IT IS NOT AN EXCUSE.  The machine can still speak, so what needs
;;; an ear waits for the switch; it is not waved through.  Read the
;;; other way, turning the sound off removed the listening half of
;;; every rung.
check_true('the machine is still able to', lp_hear_able());
check_true('so hearing is still something this build can check',
           lp_verifiable("hear"));
true -> lp_sound;
check_true(':audio on gives them back', lp_can_hear());

;;; A MUTED SPEAKER is the same kind of thing: not now, rather than
;;; cannot.  The machine is stood in for -- a test must not depend on
;;; the volume of whatever it runs on, and must never change it.
lvars realprobe = lp_mute_probe, probes = 0, is_muted = true;
procedure() -> y; lvars y = is_muted; probes + 1 -> probes endprocedure
    -> lp_mute_probe;
check_true('nobody is asked unless this process plays the sound',
           lp_can_hear() and probes == 0);
true -> lp_mute_watch; false -> lp_mute_at;
check_true('muted means no listening questions', not(lp_can_hear()));
check_true('and an empty listening pool', lp_hear_plan() == []);
check_true('but the machine is able, so nothing is excused',
           lp_hear_able() and lp_verifiable("hear"));
lvars probes1 = probes;
lp_can_hear().erase; lp_can_hear().erase;
check('the answer is kept a few seconds, not asked every time',
      probes, probes1);
false -> is_muted;
check_true('and asked fresh when it matters', not(lp_muted_now()));
check_true('unmuted, they come back', lp_can_hear());
false -> lp_mute_watch; false -> lp_mute_at; false -> lp_mute_said;
realprobe -> lp_mute_probe;
;;; The n5 words are imported content, so without the generated graph
;;; there is no unrendered word to ask about, and the pair is skipped
;;; rather than asked of nothing.
if unsaid then
    lp_question(unsaid, "hear") -> (hsh, hpr, hans, hopt);
    check('but an unrendered item cannot be asked', hsh, "none");
    lvars upath, uwhy;
    lp_audio_path(unsaid, "normal") -> (upath, uwhy);
    check('because nothing is cached, and asking must never synthesise',
          uwhy, 'not_generated');
else
    printf(';;; imported content not built -- the unrendered word not checked\n');
endif;

;;; --- rendered at the normal rate
lp_audio_make("w_neko", "normal") -> (path, made, why);
check_true('the word renders', why == false);
lp_question("w_neko", "hear") -> (hsh, hpr, hans, hopt);
check('now it is a listening question', hsh, "listen");
check('and the prompt is the SOUND, not the glyph', hpr, path);
check_true('the glyph is nowhere in the prompt',
           not(has('ねこ', hpr)));

;;; SAID ALOUD AFTER A READING ANSWER.  The player and the keyboard are
;;; stood in for, so what is checked is what the drill ASKED to play.
lvars played = [], realplay = lp_audio_play, realread = lp_readline,
      realbg = lp_audio_play_bg, typed_in = [];
procedure(p) -> ok; lvars p, ok = true; played <> [^p] -> played endprocedure
    -> lp_audio_play;
;;; The word after an answer is started and not waited for, by a
;;; procedure of its own; stood in for by the same recorder.
lp_audio_play -> lp_audio_play_bg;
procedure() -> l; lvars l;
    if typed_in == [] then termin -> l
    else hd(typed_in) -> l; tl(typed_in) -> typed_in endif;
endprocedure -> lp_readline;
['neko'] -> typed_in;
lp_drill("w_neko", "read").erase;
check('a reading answer is followed by the word, said once', played, [^path]);
lp_undo_last().erase;
[] -> played; ['zzz'] -> typed_in;
lp_drill("w_neko", "read").erase;
check('and so is a wrong one -- that is when it is needed most',
      played, [^path]);
lp_undo_last().erase;
[] -> played; ['neko'] -> typed_in;
lp_drill("w_neko", "hear").erase;
check('a listening question plays it once and not again after',
      length(played), 1);
lp_undo_last().erase;
lp_aid_set("say", false).erase;
[] -> played; ['neko'] -> typed_in;
lp_drill("w_neko", "read").erase;
check(':aids say off keeps it quiet', played, []);
lp_undo_last().erase;
lp_aid_set("say", true).erase;
false -> lp_sound;
[] -> played; ['neko'] -> typed_in;
lp_drill("w_neko", "read").erase;
check('and so does :audio off', played, []);
lp_undo_last().erase;
true -> lp_sound;
[] -> played; [] -> typed_in;
lp_drill("w_neko", "read").erase;
check('nothing is said when no answer was given', played, []);
;;; THE LISTENING SLOT DOES NOT WAIT FOR THE REVIEWS.  With a review
;;; owed, the fourth question is still by ear; the others are reviews.
lvars ouser = lp_user, ojournal = lp_journal, oasked = lp_asked_n,
      orecent = lp_recent, sri, src;
"slotter" -> lp_user; [] -> lp_journal; lp_queue_reset();
repeat 3 times lp_record("w_neko", "read", 1, "right", 500) endrepeat;
repeat 3 times lp_record("hi_a", "read", 1, "right", 500) endrepeat;
{% 1, lp_now_ms() - 1 %} -> lp_reviews(lp_bkey("slotter", "hi_a", "read"));
lp_review_next() -> (sri, src);
check('a review is owed', sri, "hi_a");
check_true('and a word is waiting to be heard', member("w_neko", lp_hear_plan()) /== false);
3 -> lp_asked_n;                    ;;; the next question is the fourth
['neko'] -> typed_in; [] -> played;
lp_next();
check('the fourth question is by ear, review or no review',
      lp_journal(1)(2), "hear");
check('and it is the word, which a criterion counts', lp_journal(1)(1), "w_neko");
4 -> lp_asked_n;
['a'] -> typed_in;
lp_next();
check('the next is the review', lp_jphase(lp_journal(1)), "review");
;;; A kana by ear counts for no criterion, so it does not jump the queue.
repeat 3 times lp_record("w_neko", "hear", 1, "right", 500) endrepeat;
{% 1, lp_now_ms() - 1 %} -> lp_reviews(lp_bkey("slotter", "hi_a", "read"));
3 -> lp_asked_n; lp_queue_reset(); [] -> lp_recent;
['a'] -> typed_in;
lp_next();
check('with no word to hear, a review owed comes before a kana by ear',
      lp_jphase(lp_journal(1)), "review");
ouser -> lp_user; ojournal -> lp_journal; oasked -> lp_asked_n;
orecent -> lp_recent; lp_queue_reset();
;;; Muted between choosing a listening question and asking it: nothing
;;; is played, nothing is asked, nothing is recorded.
lvars realprobe2 = lp_mute_probe, mjn = length(lp_journal);
procedure() -> y; lvars y = true; endprocedure -> lp_mute_probe;
true -> lp_mute_watch; false -> lp_mute_at; false -> lp_mute_said;
[] -> played; ['neko'] -> typed_in;
check('a listening question into a muted speaker is not asked',
      lp_drill("w_neko", "hear"), false);
check('nothing was played', played, []);
check('nothing was read from the student', typed_in, ['neko']);
check('and nothing was recorded', length(lp_journal), mjn);
check_true('and they were told why', lp_mute_said);
false -> lp_mute_watch; false -> lp_mute_at; false -> lp_mute_said;
realprobe2 -> lp_mute_probe;
realplay -> lp_audio_play; realread -> lp_readline; realbg -> lp_audio_play_bg;

;;; The answer key is the reading question's, unchanged.  That is the
;;; whole design: one stimulus swapped, nothing else.
lvars rsh, rpr, rans, ropt;
lp_question("w_neko", "read") -> (rsh, rpr, rans, ropt);
check('the answer key is the reading question\'s', hans, rans);
check_true('which is the romaji', member('neko', hans));

;;; --- rate: a listening question is asked at the normal rate only
if unsaid then
    lp_audio_make(unsaid, "slow") -> (path, made, why);
    check_true('a slow render succeeds', why == false);
    lp_question(unsaid, "hear") -> (hsh, hpr, hans, hopt);
    check('slow audio alone does not make a listening question', hsh, "none");
    check_true('because a slowed voice is an easier exposure, and for the '
               <> 'geminates a rhythm the language does not have',
               lp_audio_timing("w_gakkou"));
    lp_audio_make(unsaid, "normal") -> (path, made, why);
    lp_question(unsaid, "hear") -> (hsh, hpr, hans, hopt);
    check('at normal rate it can be asked', hsh, "listen");
else
    printf(';;; imported content not built -- the rate gate not checked\n');
endif;

;;; --- the pool: words already read-mastered, not yet heard
"hearer" -> lp_user;
check_true('a word not yet read is not in the listening pool',
           member("w_neko", lp_hear_plan()) == false);
MASTERY -> lp_beliefs(lp_bkey(lp_user, "w_neko", "read"));
check_true('once read, it is', member("w_neko", lp_hear_plan()) /== false);
MASTERY -> lp_beliefs(lp_bkey(lp_user, "w_neko", "hear"));
check_true('once heard, it leaves', member("w_neko", lp_hear_plan()) == false);
0.0 -> lp_beliefs(lp_bkey(lp_user, "w_neko", "hear"));

;;; KANA BY EAR.  A hiragana has one sound and is the sound, so it is
;;; heard too -- after it is read, like a word.  A katakana is the same
;;; recording under another script, and is not.
check_true('a hiragana has a hear channel', member("hear", lp_channels("hi_a")));
check_true('but is not in the pool before it is read',
           member("hi_a", lp_hear_plan()) == false);
MASTERY -> lp_beliefs(lp_bkey(lp_user, "hi_a", "read"));
lvars (kpath, kwhy) = lp_audio_path("hi_a", "normal");
if kpath then
    check_true('once read, it is', member("hi_a", lp_hear_plan()) /== false);
    lvars (ksh, kpr, kans, ) = lp_question("hi_a", "hear");
    check('asked as a listening question', ksh, "listen");
    check('the prompt is the sound, not the glyph', kpr, kpath);
    check('and the answer is what was heard', kans, ['a']);
else
    check_true('once read, it waits only on a render',
               member("hi_a", lp_hear_plan()) == false);
endif;
MASTERY -> lp_beliefs(lp_bkey(lp_user, "ka_a", "read"));
check_true('a katakana never enters: the same sound twice',
           member("ka_a", lp_hear_plan()) == false);
0.0 -> lp_beliefs(lp_bkey(lp_user, "hi_a", "read"));
0.0 -> lp_beliefs(lp_bkey(lp_user, "ka_a", "read"));

;;; --- the audit can measure it now
check_true('a rendered, read-mastered word is probeable on hear',
           lp_probeable("w_neko", "hear"));

;;; --- a contrast still cannot be asked, and MUST NOT lock the ladder
;;; The twelve English contrasts are sound items whose gate channel is
;;; `hear`.  Making `hear` verifiable took away the exemption that kept
;;; them from locking everything built on them -- which is the defect
;;; 570849c fixed, and this is the check that it stays fixed.
lvars encfg = lp_read_file(lp_audio_conf_path());
lp_write_file(lp_audio_conf_path(),
    '{"en": {"cmd": "cp %i %o", "voice": "af", "model": "stub-1"}}');
lp_voices_load();
"en" -> lp_lang;
check_true('with an English voice, hearing is verifiable', lp_can_hear());
lp_question("s_r_l", "hear") -> (hsh, hpr, hans, hopt);
check('a contrast with no audio rendered cannot be asked', hsh, "none");
check_true('so nothing can gate on it yet', lp_ungateable("s_r_l"));
check_true('and the English rung still has something ready',
           lp_plan() /== []);

;;; ------------------------------------------------ the confusion pairs
;;; WHICH WORD DID YOU HEAR.  A contrast has no written form -- it is not
;;; a word -- so there was nothing for the listening question to swap the
;;; stimulus of, and all twelve were reported needs_audio.  It was never
;;; the microphone that was missing; it was a pair.
check('four pairs separate /r/ from /l/',
      length(lp_pairs_of("s_r_l")), 4);
check('and they are words, not ids',
      hd(lp_pairs_of("s_r_l")), [right light]);
check('a contrast with no pair has none', lp_pairs_of("s_final"), []);
check('breadth is one question per pair', lp_probe_breadth("s_r_l"), 4);

;;; Render the pair words.  They are NOT items, which is the whole
;;; reason lp_audio_make_of exists: making them items to get them spoken
;;; would have inflated every English vocabulary criterion with words
;;; whose only job is a drill.
define say_pairs(c);
    lvars c, pr, w;
    for pr in lp_pairs_of(c) do
        for w in pr do
            lp_audio_make_of(lp_pair_word_name(w), w, "en", "normal", false)
                -> (, , );
        endfor;
    endfor;
enddefine;
say_pairs("s_r_l");

lp_question("s_r_l", "hear") -> (hsh, hpr, hans, hopt);
check('now a contrast can be asked', hsh, "listen_pick");
check('with two words to choose between', length(hopt), 2);
check_true('and a sound to judge', sys_file_exists(hpr));

;;; THE ANSWER MUST POINT AT THE WORD THAT WAS PLAYED.  The path carries
;;; the slug of the word in it, so this can be checked from the outside
;;; rather than by trusting the builder -- and an off-by-one here would
;;; mark every right answer wrong.
define played_is_answer(sh, pr, ans, opt) -> ok;
    lvars sh, pr, ans, opt, said = opt(strnumber(hd(ans)));
    has(lp_audio_slug(said sys_>< ''), pr) -> ok;
enddefine;
check_true('the answer is the word that was played',
           played_is_answer(hsh, hpr, hans, hopt));

;;; Both the word played and the position it is offered in turn over.
;;; Otherwise the answer is always 1, or always the first word of the
;;; pair, and the student learns the pattern instead of the contrast.
;;; Answers are recorded between builds, because that is what advances
;;; lp_asked and so the rotation -- eight builds in a row with nothing
;;; answered is the same question eight times, which is correct and
;;; tests nothing.
lvars saids = [], answers = [], pairs_seen = [], k;
"rotator" -> lp_user;
for k from 1 to 8 do
    lp_question("s_r_l", "hear") -> (hsh, hpr, hans, hopt);
    check_true('every rotation is internally consistent',
               played_is_answer(hsh, hpr, hans, hopt));
    unless member(hd(hans), answers) then
        answers <> [% hd(hans) %] -> answers;
    endunless;
    lvars w2;
    for w2 in hopt do
        if has(lp_audio_slug(w2 sys_>< ''), hpr)
        and not(member(w2, saids)) then saids <> [^w2] -> saids endif;
    endfor;
    unless member(sort([% explode(hopt) %]), pairs_seen) then
        pairs_seen <> [% sort([% explode(hopt) %]) %] -> pairs_seen;
    endunless;
    lp_record("s_r_l", "hear", 1, "right", 1000);
endfor;
check('all four pairs come round in eight questions',
      length(pairs_seen), 4);
check_true('the answer is not always the same option',
           length(answers) == 2);
check_true('and both sides of a pair get played across two cycles',
           length(saids) >= 5);

;;; One file per word, shared between the contrasts that use it: `berry`
;;; separates /r/-/l/ from belly and /v/-/b/ from very.
lvars bp1, bp2, bw;
lp_pair_audio('berry', "normal") -> (bp1, bw);
check_true('a shared word renders once', bw == false);
lp_pair_audio('berry', "normal") -> (bp2, bw);
check('and is one file for both contrasts', bp2, bp1);

;;; The audit can measure the family now, and says which part of it it
;;; cannot reach: four contrasts have no pair.
check_true('a contrast with a pair is probeable', lp_probeable("s_r_l", "hear"));
check_true('one without is not', not(lp_probeable("s_final", "hear")));

;;; --- the listening slot can finally serve a contrast
;;; lp_hear_plan required lp_mastered_on(i, "read"), and a sound's
;;; channels are [hear speak]: its read belief is 0.0 forever, so no
;;; contrast ever entered the pool and the every-fourth listening slot
;;; served nothing in the English track.  A student's session: eight
;;; contrasts by ear, a mistake, and then silence -- the two contrasts
;;; they got wrong parked behind every unseen silent item in the plan.
"listener" -> lp_user;
"preschool" -> lp_level;
check_true('a contrast is in the listening pool, unread and unreadable',
           member("s_r_l", lp_hear_plan()) /== false);
lp_record("s_r_l", "hear", 1, "wrong", 1000);
check_true('getting it wrong keeps it there',
           member("s_r_l", lp_hear_plan()) /== false);
check('and the slot picks it: weakest ear first',
      lp_choose_hear(), "s_r_l");
;;; The gate still stands where it was right: a WORD is read first.
;;; Same voice, same session -- the split is the channel list, not the
;;; language.
lvars wpath, wdid, wwhy;
lp_audio_make("t_mansion", "normal") -> (wpath, wdid, wwhy);
check('the word rendered', wwhy, false);
check_true('a word not yet read-mastered stays out of the pool',
           member("t_mansion", lp_hear_plan()) == false);
MASTERY -> lp_beliefs(lp_bkey(lp_user, "t_mansion", "read"));
check_true('read-mastered, it enters',
           member("t_mansion", lp_hear_plan()) /== false);
0.0 -> lp_beliefs(lp_bkey(lp_user, "t_mansion", "read"));

;;; AND THE GATE.  s_th_v requires s_th_un, and with pairs that edge is
;;; a real gate for the first time -- which is what `requires` means.
;;; The contrasts that still have no pair must stay exempt, or they lock
;;; everything built on them all over again.
say_pairs("s_th_un");
check_true('a contrast that can be asked is gateable now',
           not(lp_ungateable("s_th_un")));
check_true('and one that cannot is still exempt',
           lp_ungateable("s_final"));
check_true('so the rung still has something ready', lp_plan() /== []);

;;; An English trap is a pick question, and listening keeps it one.
lp_audio_make("t_mansion", "normal") -> (path, made, why);
check_true('an English word renders', why == false);
lp_question("t_mansion", "hear") -> (hsh, hpr, hans, hopt);
check('a pick question heard is still a pick', hsh, "listen_pick");
check_true('with its options intact', length(hopt) == 2);
;;; NOT the same answer as a second call: a pick question flips its
;;; options every time it is built, so the answer is 1 or 2 by turns.
;;; (Which also means lp_drillable_on advances that flip, as
;;; lp_drillable always did.)  What has to hold is that the listening
;;; question is internally consistent.
check_true('the answer is one of the two options it offered',
           member(hd(hans), ['1' '2']) /== false);
check_true('and the trap pair is what it offers',
           member(lp_trap_pick("t_mansion", lp_learner_lang()).erase,
                  [% lvars oo; for oo in hopt do oo sys_>< '' endfor %])
           /== false);
;;; A phrase for a trip, by ear: the sentence is played whole and the
;;; four meanings stay on the screen.
lp_audio_make("et_bathroom", "normal") -> (path, made, why);
check_true('a phrase renders, whole', why == false);
lp_question("et_bathroom", "hear") -> (hsh, hpr, hans, hopt);
check('a phrase by ear is a pick', hsh, "listen_pick");
check('of four meanings', length(hopt), 4);
check('keyed to its own', hopt(strnumber(hd(hans))) sys_>< '', 'トイレはどこですか');
check_true('and announced as a sentence, not a word',
           issubstring('one sentence',
                       lp_task_line("et_bathroom", "hear", hsh, hpr)) /== false);
"ja" -> lp_lang;
lp_write_file(lp_audio_conf_path(), encfg);
lp_voices_load();

;;; --- a traveller hears a phrase before they can read it
;;; Measured: from nothing, the first phrase came at question 2,421,
;;; behind every kana.  By ear it needs none -- but only where the sound
;;; has been made, and only a few at a time.
procedure();
    lvars i, n = 0, plan, un, ul, saved_goal = lp_goal();
    dlocal lp_journal = [];
    lp_goal_set("travel").erase;
    check_true('nothing has been read', not(lp_mastered_on("t_sumimasen", "read")));
    for i in lp_items do
        if lp_kind(i) == "phrase" and lp_ilang(i) == "ja" then
            lp_audio_make(i, "normal") -> (, , );
        endif;
    endfor;
    lp_phrase_unsaid() -> (un, ul);
    check('made, none is unsaid', un, 0);
    ;;; one file gone is one phrase unsaid, and the rung to make is named
    lvars gone, gwhy;
    lp_audio_path("t_ikura", "normal") -> (gone, gwhy);
    sysdelete(gone).erase;
    lp_phrase_unsaid() -> (un, ul);
    check('a phrase with no file is counted', un, 1);
    check('and the rung to make is named', ul, "preschool");
    lp_audio_make("t_ikura", "normal") -> (, , );
    [% for i in lp_hear_plan() do
           if lp_kind(i) == "phrase" then i endif endfor %] -> plan;
    check('four phrases open by ear, with no kana read', length(plan), 4);
    check('by ear on every second question', lp_hear_every_words(), 2);
    lp_goal_set("exam").erase;
    check('and for an exam student none, as before',
          [% for i in lp_hear_plan() do
                 if lp_kind(i) == "phrase" then i endif endfor %], []);
    lp_goal_set(saved_goal).erase;
endprocedure();

;;; --- what lives on the ear alone, in a rung that also has reading
;;; The Japanese length pairs: contrasts with prerequisites, beside kana
;;; and words.  Found by the oracle, which was offered small っ by ear
;;; before the skill it depends on, and then asked little else.
lvars luser = lp_user, ljournal = lp_journal, lw, lpr;
"lengths" -> lp_user; [] -> lp_journal;
for lpr in lp_pairs_of("l_sokuon") do
    for lw in lpr do
        lp_audio_make_of(lp_pair_word_name(lw), lw, "ja", "normal", false)
            -> (, , );
    endfor;
endfor;
check_true('the pair can be asked here', lp_drillable_on("l_sokuon", "hear"));
check_false('but its prerequisite is not in place', lp_prereqs_ok("l_sokuon"));
check_true('so it is not in the listening pool',
           member("l_sokuon", lp_hear_plan()) == false);
repeat 3 times
    lp_record("mora_sokuon", lp_primary("mora_sokuon"), 1, "right", 500);
endrepeat;
check_true('with the skill known, it is', lp_prereqs_ok("l_sokuon")
           and member("l_sokuon", lp_hear_plan()) /== false);
;;; In the ordinary slot it gives way to anything that can be read.
check('a kana is asked before a contrast of the same belief',
      lp_choose([l_sokuon hi_a]), "hi_a");
check('whichever way round they are listed',
      lp_choose([hi_a l_sokuon]), "hi_a");
check('and a contrast is still asked when it is all there is',
      lp_choose([l_sokuon]), "l_sokuon");
;;; In the listening slot, not two contrasts running when a word waits.
repeat 3 times lp_record("w_neko", "read", 1, "right", 500) endrepeat;
lp_audio_make("w_neko", "normal") -> (path, made, why);
check_true('a word and a contrast are both in the pool',
           member("w_neko", lp_hear_plan()) /== false
           and member("l_sokuon", lp_hear_plan()) /== false);
lp_record("l_sokuon", "hear", 1, "wrong", 500);
check_true('after a contrast, the next listening question can be read too',
           lp_hear_readable(lp_choose_hear()));
;;; The items of a criterion are asked of the graph once.
lvars lcrit = false, lex;
for lex in lp_exits do
    if hd(lex) == "ja" and hd(tl(lex)) == "preschool" and not(lcrit) then
        hd(tl(tl(lex))) -> lcrit
    endif;
endfor;
check_true('a criterion has items', lp_criterion_items(lcrit) /== []);
check_true('and the second asking is the first one\'s answer',
           lp_criterion_items(lcrit) == lp_criterion_items(lcrit));
luser -> lp_user; ljournal -> lp_journal;

;;; --- the queue remembers the channel
;;; Without this a listening question put off came back as a reading
;;; question, so the belief the student was working on never moved.
lp_queue_reset();
lp_later_on("w_neko", "hear");
check('one waiting', length(lp_pending), 1);
check('and it is waiting on hear', lp_due_ch("w_neko"), "hear");
lp_queue_reset();
lp_requeue("w_neko");
check('a plain requeue is the gate channel', lp_due_ch("w_neko"), "read");
lp_queue_reset();

;;; --- the interleave is one rule, shared with the protocol
check('one question in four is by ear', lp_hear_every_any(), 4);

;;; ------------------------------------------------------- the microphone
;;; Stage A: the interface, with no model behind it.  The recorder and the
;;; scorer are commands named in the config, on exactly the terms the
;;; voice is on -- so the first thing to check is that their absence is
;;; an answer and not a crash.
conf_rates('cp %i %o', 'jf_alpha', 'stub-1', '{"normal": "1.0"}');
check_true('no recorder and no scorer means no speaking',
           not(lp_can_speak()));
lvars spath, swhy;
lp_audio_capture("w_kitte") -> (spath, swhy);
check('and recording says so plainly', swhy, 'no_recorder');
lvars o2, c2, d2, w2;
lp_pronounced("w_kitte", false, "sokuon", 3) -> (o2, c2, d2, w2);
check('as does scoring', w2, 'no_scorer');

;;; --- which geminates can be timed at all
;;; っ before し is a lengthened [ʃ] with energy all the way through, so
;;; there is no gap and no threshold that finds one.  The graph knows
;;; the following kana, so the tutor declines to ASK.
check_true('a geminate stop can be timed', lp_sokuon_detectable("w_kitte"));
check_true('and so can a geminate p', lp_sokuon_detectable("w_ippai"));
check_true('a geminate fricative cannot',
           not(lp_sokuon_detectable("w_issho")));
check_true('and a word with no geminate has nothing to time',
           not(lp_sokuon_detectable("w_neko")));

;;; --- a wav this suite makes itself
;;; Sixteen-bit mono PCM, written byte by byte, so the threshold has a
;;; regression guard that needs no recording, no voice and no fixture
;;; checked into the repo.  A Pop-11 string holds bytes, which is the
;;; only reason this is possible.
define wav_le(n, bytes) -> s;
    lvars n, bytes, s = '', i;
    for i from 1 to bytes do
        s <> consstring(n mod 256, 1) -> s;
        n div 256 -> n;
    endfor;
enddefine;

;;; segs is [[ms amplitude] ...]: amplitude 0 is silence.
define wav_write(path, rate, segs);
    lvars path, rate, segs, seg, data = '', n, i, amp, hi, lo;
    dlocal pop_file_versions = false;
    for seg in segs do
        hd(tl(seg)) -> amp;
        (rate * hd(seg)) div 1000 -> n;
        ;;; A square wave at a quarter the sample rate: RMS is the
        ;;; amplitude, which is all the envelope looks at.
        for i from 1 to n do
            ;;; wav_le(0, 2) and NOT '\s\s': \s is a SPACE, 0x20, so a
            ;;; "silence" written that way came out at amplitude 8224 --
            ;;; as loud as the tone beside it -- and the scorer correctly
            ;;; found no gap in a file that had none.
            if amp == 0 then wav_le(0, 2) -> lo
            elseif i mod 4 < 2 then wav_le(amp, 2) -> lo
            else wav_le(65536 - amp, 2) -> lo
            endif;
            data <> lo -> data;
        endfor;
    endfor;
    'RIFF' <> wav_le(36 + length(data), 4) <> 'WAVEfmt ' <> wav_le(16, 4)
      <> wav_le(1, 2) <> wav_le(1, 2) <> wav_le(rate, 4)
      <> wav_le(rate * 2, 4) <> wav_le(2, 2) <> wav_le(16, 2)
      <> 'data' <> wav_le(length(data), 4) <> data -> data;
    lp_write_file(path, data);
enddefine;

;;; A three-mora word at 130ms a mora, with a 200ms held beat in the
;;; middle: き っ て, which is the shape きって has.
lvars held = tmpdir <> 'held.wav', flat = tmpdir <> 'flat.wav';
wav_write(held, 16000, [[130 8000] [200 0] [130 8000]]);
;;; The same word with the beat left out, which is what a learner who
;;; says きて instead of きって produces.
wav_write(flat, 16000, [[130 8000] [60 0] [130 8000]]);
check_true('the suite wrote a wav', sysfilesize(held) > 1000);

;;; The real scorer, as a command, exactly as the engine runs it.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "v", "model": "m"},'
    <> ' "record":  {"cmd": "cp ' <> held <> ' %o", "seconds": "3"},'
    <> ' "verdict": {"cmd": "python3 -I ' <> langpop_dir
    <> 'tools/score-morae.py --request %q --out %v"}}');
lp_voices_load();
check_true('a recorder and a scorer means speaking is possible',
           lp_can_speak());

lp_audio_capture("w_kitte") -> (spath, swhy);
check_true('the recorder produced a sample', swhy == false);
check_true('and it is on disk', sys_file_exists(spath));

lp_pronounced("w_kitte", spath, "sokuon", 3) -> (o2, c2, d2, w2);
check_true('the scorer answered', w2 == false);
check('and heard the held beat', o2, "right");
check_true('with a reason a learner can act on',
           has('silence', d2) and has('mora', d2));
check_true('and a confidence', c2 > 0.0);

;;; The same question, a recording with no held beat in it.
lp_pronounced("w_kitte", flat, "sokuon", 3) -> (o2, c2, d2, w2);
check('a missing beat is wrong, not unknown', o2, "wrong");
check_true('and it says what was missing', has('missing', d2));

;;; An item whose geminate is a fricative: the scorer is told, and
;;; declines rather than inventing a verdict.
lp_pronounced("w_issho", held, "sokuon", 3) -> (o2, c2, d2, w2);
check('a fricative geminate cannot be timed', o2, "near");
check('and says why', c2, 0.0);

;;; A scorer that answers something the engine does not know is refused
;;; before it reaches lp_record, which mishaps on an unknown outcome.
lp_write_file(tmpdir <> 'bad.json', '{"outcome": "magnificent"}');
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "v", "model": "m"},'
    <> ' "record":  {"cmd": "cp ' <> held <> ' %o", "seconds": "3"},'
    <> ' "verdict": {"cmd": "cp ' <> tmpdir <> 'bad.json %v"}}');
lp_voices_load();
lp_pronounced("w_kitte", held, "sokuon", 3) -> (o2, c2, d2, w2);
check('an outcome the engine does not know is refused', w2, 'bad_verdict');

;;; And a scorer that writes nothing at all.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "v", "model": "m"},'
    <> ' "record":  {"cmd": "cp ' <> held <> ' %o", "seconds": "3"},'
    <> ' "verdict": {"cmd": "true"}}');
lp_voices_load();
lp_pronounced("w_kitte", held, "sokuon", 3) -> (o2, c2, d2, w2);
check('a scorer that writes nothing is a failure, not a verdict',
      w2, 'scorer_failed');

;;; The request and verdict scratch files do not survive the call: a
;;; recording of somebody's voice is the most sensitive thing here, and
;;; what the engine writes beside it goes with it.
check_true('no scratch json is left behind',
           not(sys_file_exists(spath <> '.req.json'))
           and not(sys_file_exists(spath <> '.verdict.json')));

;;; -------------------------------------------------------- the meter
;;; A verdict you cannot attribute to the recording is useless, so the
;;; level and the room are inspectable.  Tested THROUGH the interface -- the
;;; meter is a configured command, so pointing it at a file is how its
;;; output gets read back here.
lvars mout = tmpdir <> 'meter.txt';
define meter_conf(wav);
    lvars wav;
    lp_write_file(lp_audio_conf_path(),
        '{"ja": {"cmd": "cp %i %o", "voice": "v", "model": "m"},'
        <> ' "record":  {"cmd": "cp ' <> wav <> ' %o", "seconds": "2"},'
        <> ' "meter":   {"cmd": "python3 -I ' <> langpop_dir
        <> 'tools/mic-level.py %o > ' <> mout <> '"}}');
    lp_voices_load();
enddefine;

;;; Unconfigured, it falls back to the tool in the tree rather than
;;; disabling itself: unlike the voice and the scorer there is no
;;; third-party choice to make.
lp_write_file(lp_audio_conf_path(), '{}');
lp_voices_load();
check_true('the meter has a default', lp_meter() /== false);
check_true('and it is the tool in the tree',
           has('mic-level.py', lp_meter()));

;;; A good recording: き, a 200ms held beat, って.
meter_conf(held);
check_true('the meter runs', lp_mic_meter(held));
lvars m = lp_read_file(mout);
check_true('it reports a peak in dBFS', has('peak', m) and has('dBFS', m));
check_true('and the floor, because a held beat IS silence',
           has('floor', m));
check_true('it finds the silence the scorer times',
           has('200 ms', m));
check_true('and draws it under the envelope', has('^', m));
check_true('a clean signal is called good', has('level is good', m));

;;; Too quiet to measure: the commonest way a microphone is "not
;;; working" is working at the wrong gain.
lvars faint = tmpdir <> 'faint.wav';
wav_write(faint, 16000, [[130 200] [200 0] [130 200]]);
lp_mic_meter(faint).erase;
lp_read_file(mout) -> m;
check_true('a faint recording says so', has('too quiet', m));

;;; A NOISY ROOM IS THE TRAP THIS WHOLE TOOL EXISTS FOR.  The scorer
;;; looks for silence; a fan fills it in, and the verdict comes back
;;; `wrong` for a learner who did nothing wrong.
lvars noisy = tmpdir <> 'noisy.wav';
wav_write(noisy, 16000, [[130 8000] [200 1500] [130 8000]]);
lp_mic_meter(noisy).erase;
lp_read_file(mout) -> m;
check_true('a noisy room is named as a room, not as a wrong answer',
           has('ROOM IS NOISY', m));

;;; And nothing at all: no microphone, wrong input, nobody spoke.
lvars dead = tmpdir <> 'dead.wav';
wav_write(dead, 16000, [[400 0]]);
lp_mic_meter(dead).erase;
lp_read_file(mout) -> m;
check_true('silence throughout is the one case this tool is for',
           has('NOTHING REACHED THE MICROPHONE', m));
check_true('and it says what to check',
           has('permission', m));
check_true('and says nothing else, because there is nothing to measure',
           not(has('level is good', m)) and not(has('clipped', m)));

check_true('a missing recording is not a crash',
           not(lp_mic_meter(tmpdir <> 'nope.wav')));

;;; ------------------------------------------------ the voice as student
;;; --voicetest closes the loop with no human in it: the configured voice
;;; says each scoreable word as written and degeminated, and the scorer
;;; must call the first right and the second wrong.  Here the "voice" is
;;; a script that copies a held-beat wav for text containing っ and a
;;; flat one otherwise -- which is exactly what a real voice does to the
;;; envelope, and the envelope is all the scorer sees.

lvars dg, dgc;
lp_degeminate('きって') -> (dg, dgc);
check('the learner error is built by dropping the beat', dg, 'きて');
check_true('and the drop is reported', dgc);
lp_degeminate('ネット') -> (dg, dgc);
check('katakana drops its beat too', dg, 'ネト');
lp_degeminate('ねこ') -> (dg, dgc);
check('a word with no beat is left alone', dg, 'ねこ');
check_true('and says nothing changed', not(dgc));

;;; A twin with a SHORT gap rather than none: a learner who drops the
;;; beat still pauses a little between morae, and the chain must call
;;; that wrong, not merely a literal zero.
lvars vtflat = tmpdir <> 'vtflat.wav';
wav_write(vtflat, 16000, [[130 8000] [40 0] [130 8000]]);
lvars vtvoice = tmpdir <> 'vtvoice';
;;; A GEMINATE IS WRITTEN IN EITHER SCRIPT, and this stub used to look
;;; for the hiragana one alone.  That was true of every geminate word in
;;; the graph while the N5 list was native vocabulary; the loanwords
;;; brought in コップ, ポケット, ベッド and サッカー, whose beat is the
;;; KATAKANA ッ -- so the stub handed each of them the dropped-beat
;;; recording and the chain, quite correctly, said the beat was missing.
;;; Four disagreements, none of them the scorer's: measured against the
;;; real voice the same four come back at 1.24-1.46 on the ratio, which
;;; is where the native words are.
lp_write_file(vtvoice,
    'if grep -qE "っ|ッ" "$1"; then cp ' <> held <> ' "$2"; else cp '
    <> vtflat <> ' "$2"; fi\n');
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "sh ' <> vtvoice <> ' %i %o", "voice": "vt", "model": "vt-1"},'
    <> ' "verdict": {"cmd": "python3 -I ' <> langpop_dir
    <> 'tools/score-morae.py --request %q --out %v"}}');
lp_voices_load();
check_true('a voice and a scorer is enough -- no recorder is needed',
           not(lp_can_speak()));

lvars va, vd, vab;
lp_voice_test(false) -> (va, vd, vab);
check('a working chain has no disagreements', vd, 0);

;;; ABSTENTIONS ARE NOT FAILURES, AND THEY GROW WITH THE WORD.  This
;;; line said `and with gaps this clear, no abstentions either` while
;;; the longest geminate word in the graph had five morae.  N2's
;;; vocabulary brought 専門学校 and 高等学校: at seven morae a dropped
;;; beat is a seventh of the word, the 40ms fixture gap lands inside the
;;; near band, and the scorer declines instead of guessing -- which is
;;; what the band is for, and the same arithmetic the comment below
;;; spells out for がっこう.  Two of 568 checks, both of them seven
;;; morae long.
;;;
;;; What must stay true is that nothing is CREDITED wrongly, which is
;;; the check above, and that declining stays the exception.
check_true('and abstentions are the rare exception, not the rule',
           vab * 20 =< va);
check_true('every geminate word was tried both ways, plus the fricative '
           <> 'and the controls', va >= 12);

;;; On a word short enough for the gap to be unambiguous the chain is
;;; decisive and not merely safe: がっこう is four morae, and this is the
;;; same fixture the whole-graph run above used.  It is a starter word,
;;; so this holds with or without the imported content.
"w_gakkou" -> lp_vt_only;
lp_voice_test(false) -> (va, vd, vab);
false -> lp_vt_only;
check('a four-mora word leaves no room to abstain', vab, 0);
check('and nothing to disagree about', vd, 0);
check_true('with both its cases measured', va >= 2);

;;; The degeminated render is a wrong pronunciation and must not stay in
;;; the cache a student hears from; the word as written is ordinary
;;; teaching material and does.
lvars twname, twwhy;
lp_degeminate('きって') -> (dg, dgc);
lp_audio_name_of('w_kitte-vt', dg, "ja", false) -> (twname, twwhy);
check_true('the wrong pronunciation does not survive in the cache',
           twname /= false and not(sys_file_exists(twname)));
lp_audio_path("w_kitte", false) -> (path, why);
check_true('the word as written is kept -- the same render :say plays',
           why == false);

;;; A voice whose dropped-beat gap sits AT the border of one beat -- which
;;; is what a real TTS does, Kyoko's first run showed it -- must come back
;;; as an abstention, not a failure: `near` never credits the beat, and
;;; the abstain count is the calibration signal the summary reports.
;;; 90ms: against a four-mora expectation the mora is (260+90)/4 = 87ms,
;;; so the ratio sits inside the near band; against three it stays wrong.
;;;
;;; WHICH IS WHY THIS NAMES ITS WORD.  がっこう has four morae and the
;;; arithmetic above is about がっこう; run over the whole graph the same
;;; wav is a held beat in any word of five morae or more, and when N4's
;;; words arrived しょうがっこう, いっこだて, ひゃっかてん, ひょっとして
;;; and いっぱんに duly reported disagreements that were the fixture's
;;; and not the scorer's.
lvars vtmid = tmpdir <> 'vtmid.wav';
wav_write(vtmid, 16000, [[130 8000] [90 0] [130 8000]]);
lp_write_file(vtvoice,
    'if grep -qE "っ|ッ" "$1"; then cp ' <> held <> ' "$2"; else cp '
    <> vtmid <> ' "$2"; fi\n');
"w_gakkou" -> lp_vt_only;
lp_voice_test(false) -> (va, vd, vab);
false -> lp_vt_only;
check('a borderline gap is never a disagreement', vd, 0);
check_true('and it was actually measured', va + vd + vab > 0);
check_true('but it is counted, because it is where the threshold is soft',
           vab > 0);

;;; A chain that cannot tell きって from きて must be CAUGHT, or the test
;;; is theatre.  Sabotage the voice: it says きって whatever text it is
;;; handed, and the twin cases must disagree -- a dropped beat CREDITED
;;; is the one verdict this test exists to make impossible.
lp_write_file(vtvoice, 'cp ' <> held <> ' "$2"\n');
lp_voice_test(false) -> (va, vd, vab);
check_true('a voice that never drops the beat is caught', vd > 0);

;;; And with no verdict command there is nothing under test, which is a
;;; refusal rather than a vacuous pass.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "sh ' <> vtvoice <> ' %i %o", "voice": "vt", "model": "vt-1"}}');
lp_voices_load();
lp_voice_test(false) -> (va, vd, vab);
check('no scorer means no checks, not a pass', va, 0);

;;; ------------------------------------------------- the real scorer
;;; EVERYTHING ABOVE USES A FAKE VOICE AND A FAKE SCORER, which is what
;;; lets this suite run on a machine with no sound at all -- and it means
;;; nothing above has an opinion about the bands the real scorer decides
;;; by.  Those bands were set once from a single threshold with a
;;; symmetric band around it, and the band turned out to be the only
;;; thing stopping three dropped beats from being CREDITED.  So the
;;; scorer carries its own self-test over every ratio `--voicetest`
;;; measured, and it is run from here, where it cannot be forgotten.
;;;
;;; pop_status is the wait status and not the exit code, so a child that
;;; exits 1 leaves 256 there; zero is the only value either reading
;;; agrees on, which is all this needs.
sysobey('python3 -I ' <> HERE <> '../tools/score-morae.py --selftest');
check('the real scorer agrees with its own measurements', pop_status, 0);

;;; ------------------------------------------------- silence in front
;;; A hiragana lasts a fifth of a second and starts at once, and an idle
;;; speaker wakes on the first samples it is handed -- so the kana could
;;; be over before anything was heard.  What is PLAYED gets LEAD_MS of
;;; silence first; the cached file is left alone.  Built here by hand,
;;; with the FLLR chunk macOS `say` puts between fmt and data, since a
;;; 44-byte-header reader is the obvious way to get this wrong.
vars t_lo = 77, t_hi = 77;                      ;;; the bytes of every sample
define t_wav(path, nframes);
    lvars path, nframes, s, i, dev, n = 12 + 24 + 12 + 8 + nframes * 2;
    define lconstant put32(s, i, v); lvars s, i, v, k;
        for k from 0 to 3 do v mod 256 -> s(i+k); v div 256 -> v endfor;
    enddefine;
    inits(n) -> s;
    'RIFF' -> substring(1, 4, s); put32(s, 5, n - 8);
    'WAVE' -> substring(9, 4, s);
    'fmt ' -> substring(13, 4, s); put32(s, 17, 16);
    1 -> s(21); 1 -> s(23);                     ;;; PCM, mono
    put32(s, 25, 22050); put32(s, 29, 44100);
    2 -> s(33); 16 -> s(35);                    ;;; 2 bytes a frame, 16 bits
    'FLLR' -> substring(37, 4, s); put32(s, 41, 4);
    'data' -> substring(49, 4, s); put32(s, 53, nframes * 2);
    for i from 57 by 2 to n do t_lo -> s(i); t_hi -> s(i+1) endfor;
    syscreate(path, 1, true) -> dev; syswrite(dev, s, n); sysclose(dev);
enddefine;

sysobey('mkdir -p ' <> lp_audio_dir());
lvars wv = tmpdir <> 'short.wav', wout, wsz;
t_wav(wv, 2205);                                ;;; a tenth of a second
lp_audio_lead(wv) -> wout;
check('what is played is a scratch copy', wout, lp_audio_lead_path());
sysfilesize(wout) -> wsz;
;;; 44-byte header, then 0.4 s + 0.1 s + 0.15 s of 16-bit mono at 22050.
check('with 0.4 s in front and 0.15 s behind', wsz,
      44 + (8820 + 2205 + 3307) * 2);
lvars wdev = sysopen(wout, 0, true), wbuf = inits(wsz);
sysread(wdev, wbuf, wsz).erase; sysclose(wdev);
check('the lead is silence', wbuf(44 + 8820 * 2), 0);
define t_s16(b, i) -> v; lvars b, i, v = b(i) + b(i+1) * 256;
    if v >= 32768 then v - 65536 -> v endif;
enddefine;
;;; 77,77 is 19789: below the peak it is raised to, so it is raised.
check('and the recording follows it, raised to the playing level',
      t_s16(wbuf, 44 + 8820 * 2 + 1), 29000);
check('the lead stays silence after the raise', wbuf(44 + 8820 * 2 - 1), 0);
check('the FLLR chunk is dropped, not mistaken for sound',
      substring(37, 4, wbuf), 'data');
check('the cached file is left as it was', sysfilesize(wv), 56 + 2205 * 2);
lvars cdev = sysopen(wv, 0, true), cbuf = inits(56 + 2205 * 2);
sysread(cdev, cbuf, datalength(cbuf)).erase; sysclose(cdev);
check('its samples too: the raise is in the copy only', t_s16(cbuf, 57), 19789);
;;; Kyoko's level: 0.12 of full scale is about 4000.  Raised to 29000.
0 -> t_lo; 15 -> t_hi;                          ;;; 3840
t_wav(wv, 100); lp_audio_lead(wv) -> wout;
lvars ldev = sysopen(wout, 0, true), lbuf = inits(sysfilesize(wout));
sysread(ldev, lbuf, datalength(lbuf)).erase; sysclose(ldev);
check('a quiet clip is raised to the playing peak',
      t_s16(lbuf, 44 + 8820 * 2 + 1), 29000);
;;; A negative sample stays negative: -3840 is 0,241.
0 -> t_lo; 241 -> t_hi;
t_wav(wv, 100); lp_audio_lead(wv) -> wout;
sysopen(wout, 0, true) -> ldev; inits(sysfilesize(wout)) -> lbuf;
sysread(ldev, lbuf, datalength(lbuf)).erase; sysclose(ldev);
check('and keeps its sign', t_s16(lbuf, 44 + 8820 * 2 + 1), -29000);
;;; Never more than eight times: 1000 is raised to 8000, not 29000.
232 -> t_lo; 3 -> t_hi;                         ;;; 1000
t_wav(wv, 100); lp_audio_lead(wv) -> wout;
sysopen(wout, 0, true) -> ldev; inits(sysfilesize(wout)) -> lbuf;
sysread(ldev, lbuf, datalength(lbuf)).erase; sysclose(ldev);
check('a near-silent clip is raised at most eight times',
      t_s16(lbuf, 44 + 8820 * 2 + 1), 8000);
;;; Already loud is left alone: Samantha at 0.9 of full scale.
128 -> t_lo; 115 -> t_hi;                       ;;; 29568
t_wav(wv, 100); lp_audio_lead(wv) -> wout;
sysopen(wout, 0, true) -> ldev; inits(sysfilesize(wout)) -> lbuf;
sysread(ldev, lbuf, datalength(lbuf)).erase; sysclose(ldev);
check('a loud clip is never turned down', t_s16(lbuf, 44 + 8820 * 2 + 1), 29568);
77 -> t_lo; 77 -> t_hi;
t_wav(wv, 2205);
lp_audio_lead(wv).erase;
check_false('and overwriting it leaves no backup copy behind',
            sys_file_exists(lp_audio_lead_path() <> '-'));
;;; Anything not understood is played as it is.
lvars junk = tmpdir <> 'junk.wav', jdev;
syscreate(junk, 1, true) -> jdev; syswrite(jdev, inits(100), 100); sysclose(jdev);
check('a file that is not RIFF is played unchanged', lp_audio_lead(junk), junk);
check('and so is one that is not a wav', lp_audio_lead(tmpdir <> 'x.mp3'),
      tmpdir <> 'x.mp3');

;;; ---------------------------------------------- a kana long enough
;;; One-beat clips are stretched to a floor by a command the config
;;; names; nothing longer is, and nothing at all without the entry.
77 -> t_lo; 77 -> t_hi;
t_wav(wv, 2205);                                ;;; a tenth of a second
check('the sound in a clip is measured', lp_wav_voiced_ms(wv), 100);
check('and a file that is not a wav cannot be', lp_wav_voiced_ms(junk), false);

define conf_len(len);
    lvars len;
    lp_write_file(lp_audio_conf_path(),
        '{"ja": {"cmd": "cp %i %o", "voice": "v", "model": "m"' <> len <> '}}');
    lp_voices_load();
enddefine;

lvars lname0, lname1, lname2, wname0, wname1, lfrom, lfac;
conf_len('');
check('with no entry nothing is lengthened', lp_audio_long("ja", 'あ'), false);
lp_audio_name("hi_a", "normal") -> (lname0, why);
lp_audio_name("w_neko", "normal") -> (wname0, why);
conf_len(', "lengthen": {"cmd": "cp %i %o", "min_ms": "250"}');
check_true('with one, a single kana is', lp_audio_long("ja", 'あ') /== false);
check_true('and one written with a small kana, which is still one beat',
           lp_audio_long("ja", 'きゃ') /== false);
check('a word is not -- its rhythm is the lesson', lp_audio_long("ja", 'ねこ'), false);
check('least of all one told apart by length', lp_audio_long("ja", 'きって'), false);
lp_audio_name("hi_a", "normal") -> (lname1, why);
lp_audio_name("w_neko", "normal") -> (wname1, why);
check_true('turning it on renames the kana, so it is made again',
           lname1 /= lname0);
check('and leaves every word where it was', wname1, wname0);
conf_len(', "lengthen": {"cmd": "cp %i %o", "min_ms": "300"}');
lp_audio_name("hi_a", "normal") -> (lname2, why);
check_true('and so does another floor', lname2 /= lname1);

;;; The stand-in command copies, so what is checked is what it was ASKED.
lp_audio_lengthen(wv, {'cp %i %o' 250}) -> (lfrom, lfac);
check('a 100 ms clip under a 250 ms floor is lengthened from 100', lfrom, 100);
check('at the tempo that brings it there', lfac, '0.400');
check_true('the clip is still there', sys_file_exists(wv));
check_false('and the voice\'s own copy is not left beside it',
            sys_file_exists(wv <> '.raw.wav'));
lp_audio_lengthen(wv, {'cp %i %o' 100}) -> (lfrom, lfac);
check('a clip already at the floor is left as the voice made it', lfrom, false);
lp_audio_lengthen(wv, {'cp %i %o' 1000}) -> (lfrom, lfac);
check('nothing is stretched past the limit, however short', lfac, '0.350');
lvars wsize = sysfilesize(wv);
lp_audio_lengthen(wv, {'false %i %o %f' 250}) -> (lfrom, lfac);
check('a command that fails lengthens nothing', lfrom, false);
check('and the voice\'s clip is put back', sysfilesize(wv), wsize);

;;; Through the renderer: the sidecar says what was done.
t_wav(tmpdir <> 'src.wav', 2205);
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp ' <> tmpdir <> 'src.wav %o", "voice": "v", "model": "m",'
    <> ' "lengthen": {"cmd": "cp %i %o", "min_ms": "250"}}}');
lp_voices_load();
lp_audio_make("hi_a", "normal") -> (path, made, why);
check_true('a kana renders through the lengthener', made and not(why));
check_true('and its sidecar records the length the voice gave it',
           has('"lengthened_from_ms":100',
               lp_read_file(substring(1, length(path) - 4, path) <> '.json')));
lp_audio_make("w_neko", "normal") -> (path, made, why);
check_false('a word\'s sidecar says nothing of the kind',
            has('lengthened', lp_read_file(substring(1, length(path) - 4, path) <> '.json')));

;;; ------------------------------------------- said without waiting
;;; The pid of the word still sounding is kept so it can be stopped
;;; before the next sound.  A stale number must cost nothing: no error,
;;; and nothing killed that is not a player.
sysobey('mkdir -p ' <> lp_audio_dir());
lp_write_file(lp_audio_echo_pid(), '999999\n');
lp_audio_hush();
check_false('a stale pid is cleared away', sys_file_exists(lp_audio_echo_pid()));
lp_audio_hush();
check_false('and hushing nothing is nothing', sys_file_exists(lp_audio_echo_pid()));
check('the two scratch copies do not share a file',
      lp_audio_lead_path(), lp_audio_dir() <> '.playing.wav');
check('neither is taken for a recording', lp_audio_stem('.echo.wav'), false);

;;; ------------------------------------------------ what nothing plays
;;; A changed voice writes new names and leaves the old ones; the
;;; cleaner finds exactly those, and removes them only when told.
check('a recording has a name of a known shape',
      lp_audio_stem('hi_a-Kyoko-normal-14029705.wav'), 'hi_a-Kyoko-normal-14029705');
check('and so does its sidecar',
      lp_audio_stem('hi_a-Kyoko-normal-14029705.json'), 'hi_a-Kyoko-normal-14029705');
check('the listening page is not a recording', lp_audio_stem('listen-preschool.html'), false);
check('nor the scratch copy that is played', lp_audio_stem('.playing.wav'), false);
check('nor a wav somebody else put there', lp_audio_stem('my-notes.wav'), false);

sysobey('rm -rf ' <> lp_audio_lang_dir("ja"));
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "old", "model": "m"}}');
lp_voices_load();
lvars oldp, newp, stl, skept;
lp_audio_make("hi_a", "normal") -> (oldp, made, why);
lp_write_file(lp_audio_lang_dir("ja") <> 'listen-preschool.html', 'a page');
lp_audio_stale("ja") -> (stl, skept);
check('with the voice that made it, nothing is stale', stl, []);
check('and the wav and its sidecar are both in use', skept, 2);
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "new", "model": "m"}}');
lp_voices_load();
lp_audio_make("hi_a", "normal") -> (newp, made, why);
lp_audio_stale("ja") -> (stl, skept);
check('a new voice leaves the old recording behind, and its sidecar',
      length(stl), 2);
check_true('the old wav is one of them', member(oldp, stl) /== false);
check_true('the new one is not', member(newp, stl) == false);
lp_audio_clean(false);
check_true('a report removes nothing', sys_file_exists(oldp));
lp_audio_clean(true);
check_false('told to, it removes the old one', sys_file_exists(oldp));
check_true('and keeps the one in use', sys_file_exists(newp));
check_true('and anything that is not a recording',
           sys_file_exists(lp_audio_lang_dir("ja") <> 'listen-preschool.html'));
;;; No voice named is a missing config, not an unused cache.
lp_write_file(lp_audio_conf_path(), '{}');
lp_voices_load();
lp_audio_clean(true);
check_true('with no voice at all, nothing is touched', sys_file_exists(newp));

;;; ------------------------------------------------------- numbers heard
;;; The four listening items of graph/ja/counting.pl.  Nothing is asked
;;; until a recording is on disk, then it is played and typed.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "jf_alpha", "model": "stub-1"}}');
lp_voices_load();
"ja" -> lp_lang;
check('a number heard is asked on hearing alone',
      lp_channels("c_hear_times"), [hear]);
check('a counter that is read stays read', lp_channels("c_fun"), [read]);
lvars csh, cpr, cans, copt;
lp_question("c_hear_times", "hear") -> (csh, cpr, cans, copt);
check('with nothing recorded, nothing is asked', csh, "none");
check_true('though it is renderable, so the audit says to record it',
           lp_renderable("c_hear_times", "hear"));

lvars ce, cmade = 0;
for ce in hd(lp_count_hear_set("times")) do
    lp_audio_make_of('count', ce(1), "ja", "normal", false) -> (path, made, why);
    if made then cmade + 1 -> cmade endif;
endfor;
check_true('the times are recorded', cmade > 150);
lp_question("c_hear_times", "hear") -> (csh, cpr, cans, copt);
check('then it is a listening question', csh, "listen");
check_true('played from a recording on disk', sys_file_exists(cpr));
check_true('and answered as a clock time',
           issubstring(':', hd(cans)) /== false);
lvars csaid = lp_count_said("c_hear_times", csh, cans, copt, cpr);
check_true('after the answer, what was said is shown in kana',
           isstring(csaid) and csaid(1) == 16:E3);
lvars cwant = false;
for ce in hd(lp_count_hear_set("times")) do
    if ce(2) = cans then ce(1) -> cwant endif;
endfor;
check('and it is the reading of the time asked', csaid, cwant);
;;; Marking is member(lp_norm(typed), answers), so an answer that is not
;;; its own normal form could never be typed.
lvars cpart, cg, cnot = [], ca;
for cpart in lp_count_parts() do
    for cg in lp_count_hear_set(cpart) do
        for ce in cg do
            for ca in ce(2) do
                unless lp_norm(ca) = ca then cnot <> [^ca] -> cnot endunless
            endfor
        endfor
    endfor
endfor;
check('every accepted answer can be typed as it stands', cnot, []);
check('a time typed with a Japanese input method is the same time',
      lp_norm('１５：３０'), '15:30');
check_false('and a wrong number is a mistake, not a typo',
            lp_slip('9:31', ['9:30']));
check_true('a word one letter out is still a typo', lp_slip('nekko', ['neko']));
lvars ctask = lp_task_line("c_hear_times", "hear", "listen", cpr);
check_true('the task says it is a time and how to write it',
           issubstring('9:30', ctask) /== false);

;;; BY TOPIC, for somebody who has read none of it: a round to hear.
lvars cr = lp_count_round("times", true, 10, 5), crq, crp = [];
for crq in cr do
    if crq(1) == "c_hear_times" and crq(2) == "hear" and crq(3) == "listen"
    and sys_file_exists(crq(4)) then crq(4) :: crp -> crp endif
endfor;
check('ten different times to hear', length(lp_count_uniq(crp)), 10);
check('and none where nothing is recorded', lp_count_round("dates", true, 10, 5), []);
check('nor a sum to hear', lp_count_round("calendar", true, 10, 5), []);
;;; IN THE PLAN once the counters it draws on are read: 時 and 分.
"n5" -> lp_level;
check_false('not before the clock is read',
            member("c_hear_times", lp_hear_plan()));
0.95 -> lp_beliefs(lp_bkey(lp_user, "c_ji", "read"));
0.95 -> lp_beliefs(lp_bkey(lp_user, "c_fun", "read"));
check_true('then it is listening to do',
           member("c_hear_times", lp_hear_plan()) /== false);
;;; And on the rung, for every goal: a reader still has to catch a time.
lvars crow, cfound = false;
for crow in lp_status_rows() do
    if crow(1) = 'counting(times)' then crow -> cfound endif;
endfor;
check_true('counting(times) is a requirement of N5', cfound /== false);
check('measured, now a voice can ask it', cfound(2), "measured");
check_false('and not set aside by a goal', cfound(10));
lvars cgoal = lp_goals(lp_lang), cvoc = false;
"reading" -> lp_goals(lp_lang);
for crow in lp_status_rows() do
    if crow(1) = 'counting(times)' then crow -> cfound endif;
    if crow(1) = 'vocabulary(800, hear)' then crow -> cvoc endif;
endfor;
check_false('not even a reader\'s', cfound(10));
check_true('though words by ear are', cvoc and cvoc(10));
cgoal -> lp_goals(lp_lang);
0 -> lp_beliefs(lp_bkey(lp_user, "c_ji", "read"));
0 -> lp_beliefs(lp_bkey(lp_user, "c_fun", "read"));
"preschool" -> lp_level;

;;; The dates have no recordings here, and the other parts neither: each
;;; is asked only once its own are made.
lp_question("c_hear_dates", "hear") -> (csh, cpr, cans, copt);
check('a part with none recorded is still not asked', csh, "none");

;;; The deploy records every one with the level that holds them, and a
;;; clean keeps them.
lvars cstale, ckept;
lp_audio_stale("ja") -> (cstale, ckept);
lvars cf, cbad = false;
for cf in cstale do
    if issubstring('/count-', cf) then true -> cbad endif;
endfor;
check_false('no number recording is stale', cbad);
check('every text is said once, whichever part says it',
      length(lp_count_hear_texts()), 1156);

sysobey('rm -rf ' <> tmpdir);
test_summary();
