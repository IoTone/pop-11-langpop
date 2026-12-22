;;; test_langpop_server.p -- the protocol (Proposal B), over a socket pair.
;;;
;;;     tools/test-libs.sh tests/test_langpop_server.p
;;;
;;; No forks and no ports: both ends of a sys_socket_pair live here, a
;;; request is written at one end and the server's handler is driven once,
;;; which is the idiom tools/tests/test_jsonrpc.p uses.  So these are tests
;;; of the PROTOCOL -- what a client that is not the TUI can see and do --
;;; rather than of the engine, which test_langpop.p already covers.

uses poptest;

vars langpop_server_lib = true;         ;;; no serve loop, just the handler
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../server.p');

find_dir() -> langpop_dir;
lp_load();
lp_index();

;;; Profiles go to a temp dir, never a real person's home.
lvars tmpdir = '/tmp/langpop-rpc-test-' sys_>< sys_real_time() sys_>< '/';
tmpdir -> lp_home_dir;

vars (ca, cb) = sys_socket_pair(`u`, `S`, false);
vars client = jsonrpc_wrap(ca, "line"), server = jsonrpc_wrap(cb, "line");
vars rpc_id = 0;

;;; One round trip: write a request, let the handler answer it, read back.
define call(method, params) -> reply;
    lvars method, params, reply;
    rpc_id + 1 -> rpc_id;
    jsonrpc_write(client, jsonrpc_obj([% 'jsonrpc', '2.0', 'id', rpc_id,
                                         'method', method, 'params', params %]));
    lp_rpc_handle(server, jsonrpc_read(server));
    jsonrpc_read(client) -> reply;
enddefine;

define result(method, params) -> r;
    lvars method, params, reply = call(method, params);
    reply('result') -> r;
enddefine;

;;; The reply as BYTES, before anyone parses it.  This matters because
;;; json_parse builds a property too, so a false that never reached the
;;; wire and a false that did look identical once parsed -- the only
;;; place the difference exists is the line itself.
define raw(method, params) -> line;
    lvars method, params, dev, buf = inits(1), got, n = 0;
    rpc_id + 1 -> rpc_id;
    jsonrpc_write(client, jsonrpc_obj([% 'jsonrpc', '2.0', 'id', rpc_id,
                                    'method', method, 'params', params %]));
    lp_rpc_handle(server, jsonrpc_read(server));
    jsonrpc_device(client) -> dev;
    repeat
        sysread(dev, buf, 1) -> got;
        quitif(got == 0);
        quitif(buf(1) == `\n`);
        buf(1); n + 1 -> n;
    endrepeat;
    consstring(n) -> line;
enddefine;

define errcode(method, params) -> c;
    lvars method, params, reply = call(method, params), e = reply('error');
    if e then e('code') else false endif -> c;
enddefine;

;;; ------------------------------------------------------------- the door
check('ping', result('ping', false), 'pong');
check_true('methods are listable',
           length(result('langpop/methods', false)) == 30);
check_true('and the list names them, not just counts them',
           member('langpop/card.render',
                  [% explode(result('langpop/methods', false)) %]) /== false);
check_true('recognition is on the wire, not only in the TUI',
           member('langpop/recognise',
                  [% explode(result('langpop/methods', false)) %]) /== false);
;;; The platform-free half of audio is on the wire under its own name,
;;; because a client that synthesises for itself has no use for the half
;;; that names a command and a file.
check_true('what to say is a method of its own',
           member('langpop/audio.text',
                  [% explode(result('langpop/methods', false)) %]) /== false);
;;; And the sound itself, for a client that does not share the disk.
check_true('and so is the sound itself',
           member('langpop/audio.fetch',
                  [% explode(result('langpop/methods', false)) %]) /== false);
check('an unknown method is -32601',
      errcode('langpop/nope', false), -32601);

;;; A session is the only thing that names a student, so every method that
;;; touches one must refuse without it.
check('plan needs a session', errcode('langpop/plan', false), -32001);
check('answer needs a session',
      errcode('langpop/answer', jsonrpc_obj([% 'item', 'hi_a', 'answer', 'a' %])),
      -32001);
check('register needs a student id',
      errcode('langpop/register', jsonrpc_obj([% 'display_name', 'Nobody' %])),
      -32602);

;;; ----------------------------------------------------------- the student
vars reg = result('langpop/register',
                  jsonrpc_obj([% 'student_id', 'rpcuser',
                                 'display_name', 'RPC User',
                                 'language', 'ja' %]));
check('register returns the id', reg('student_id'), 'rpcuser');
check('and the display name', reg('display_name'), 'RPC User');
check('and starts below N5', reg('level'), 'preschool');
check_false('a new student is not returning', reg('returning'));
check('the teacher has a name', reg('teacher'), 'Aoi');

vars reg2 = result('langpop/register', jsonrpc_obj([% 'student_id', 'rpcuser' %]));
check_true('registering again finds the profile', reg2('returning'));
check('and keeps the name it was given', reg2('display_name'), 'RPC User');
check('and the language it was registered with', reg2('language'), 'ja');

;;; A LANGUAGE THAT WAS ASKED FOR beats the one on file, here as on the
;;; command line.  A returning student used to have the parameter
;;; ignored entirely, which is why the client now sends one only when
;;; it was given one: a client passing its own default would flip a
;;; returning English student back to Japanese on every connect.
vars reg3 = result('langpop/register',
                   jsonrpc_obj([% 'student_id', 'rpcuser',
                                  'language', 'en' %]));
check('an asked-for language is honoured for a student already known',
      reg3('language'), 'en');
check_true('and it is still the same student', reg3('returning'));
check('on a rung of the ladder they are now climbing',
      reg3('level'), 'preschool');

;;; The teacher follows the language.  Getting this wrong is the visible
;;; half of the bug: the English teacher asking for hiragana.
check('the teacher is the one who teaches it', reg3('teacher'), 'Mr Hill');

;;; And it stuck, so a session opened after it is an English session.
vars esess = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'rpcuser' %]));
check('the session agrees', esess('language'), 'en');

;;; Back, and the Japanese rung was kept rather than overwritten.
vars reg4 = result('langpop/register',
                   jsonrpc_obj([% 'student_id', 'rpcuser',
                                  'language', 'ja' %]));
check('and back again', reg4('language'), 'ja');
check('to the teacher who was there before', reg4('teacher'), 'Aoi');

vars sess = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'rpcuser' %]));
vars sid = sess('session_id');
check_true('session.open hands back an id', isstring(sid) and sid /= '');
check('five items are ready at the start', sess('ready_count'), 5);

check('an unknown student cannot open a session',
      errcode('langpop/session.open', jsonrpc_obj([% 'student_id', 'ghost' %])),
      -32002);

;;; --------------------------------------------- the gloss language, l1
;;; --l1 reached the in-process TUI and stopped at the socket: a client
;;; of this server always got the two-way flip.  `l1` at session.open is
;;; the companion to `language` at register -- what the student already
;;; reads, beside what they are learning -- and it lives on the session,
;;; because one server serves a Japanese reader and an English-glosses
;;; learner at once.
result('langpop/register',
       jsonrpc_obj([% 'student_id', 'l1user', 'display_name', 'L1 User',
                      'language', 'en' %])).erase;
vars l1a = result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'l1user', 'l1', 'en' %]));
check('an asked-for gloss language is the session\'s',
      l1a('gloss_language'), 'en');
vars l1b = result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'l1user' %]));
check('absent, the flip stands: an english learner reads japanese',
      l1b('gloss_language'), 'ja');

;;; Per request, not per server.  The harness is in-process, so the
;;; engine's own global can be watched: serving the no-l1 session must
;;; put false back, or session A's english glosses would rewrite
;;; session B's questions.
result('langpop/plan',
       jsonrpc_obj([% 'session_id', l1b('session_id') %])).erase;
check('a session that never asked gets the flip, not the neighbour\'s l1',
      lp_l1, false);
result('langpop/plan',
       jsonrpc_obj([% 'session_id', l1a('session_id') %])).erase;
check('and the one that asked gets what it asked for', lp_l1, "en");

;;; And the same wrong guess that killed the command line is refused on
;;; the wire, before a session exists.
check('a gloss language nobody holds is a params error',
      errcode('langpop/session.open',
              jsonrpc_obj([% 'student_id', 'l1user', 'l1', 'jp' %])),
      -32602);
check('register checks the ladder the same way',
      errcode('langpop/register',
              jsonrpc_obj([% 'student_id', 'jpguess', 'language', 'jp' %])),
      -32602);
check('and the server is still standing afterwards',
      result('ping', false), 'pong');
;;; The refusal names what is held, so a client developer reads the
;;; answer instead of guessing again.
vars l1err = call('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'l1user', 'l1', 'jp' %]))('error');
check_true('and the error says what the tutor does hold',
           issubstring('held:', l1err('message')) and true);

;;; ------------------------------------------------- what may be a name
;;; The id becomes <home>/<id>.json.  Unchecked, a blank one made a
;;; hidden profile called "", and `../x` wrote outside the home -- from
;;; the network, on this server.
check('a blank id after trimming is refused',
      errcode('langpop/register', jsonrpc_obj([% 'student_id', '   ' %])),
      -32602);
check('a path is refused at register',
      errcode('langpop/register', jsonrpc_obj([% 'student_id', '../x' %])),
      -32602);
check('and at recognise, which reads the file',
      errcode('langpop/recognise', jsonrpc_obj([% 'student_id', 'a/b' %])),
      -32602);
check('and session.open will not bind one',
      errcode('langpop/session.open', jsonrpc_obj([% 'student_id', '../x' %])),
      -32002);
check_false('nothing was written beside the home',
            sys_file_exists(lp_home() <> '../x.json'));
;;; ------------------------------------------------- not straight back
;;; A miss lowers the belief and weakest-first used to hand the same item
;;; straight back.  The memory of what was just asked lives on the
;;; session, slot 14, with the rest of the queue.
result('langpop/register', jsonrpc_obj([% 'student_id', 'loopwire' %])).erase;
vars lw = result('langpop/session.open',
                 jsonrpc_obj([% 'student_id', 'loopwire' %]))('session_id');
vars lw1 = result('langpop/next', jsonrpc_obj([% 'session_id', lw %]))('item');
result('langpop/answer',
       jsonrpc_obj([% 'session_id', lw, 'item', lw1, 'answer', '',
                      'latency_ms', 900 %])).erase;
vars lw2 = result('langpop/next', jsonrpc_obj([% 'session_id', lw %]))('item');
check_true('a missed item is not the next question', lw1 /= lw2);
check_true('and the session remembers it',
           member(consword(lw1), lp_session(lw)(14)) and true);

check('a username in kana is a username',
      result('langpop/register',
             jsonrpc_obj([% 'student_id', 'ひろし' %]))('student_id'),
      'ひろし');

;;; ----------------------------------------------------- a counter, said
;;; A counter has no recording of its own -- what was asked is a number
;;; with it -- so the answer says what to read aloud: the right reading.
result('langpop/register', jsonrpc_obj([% 'student_id', 'counting',
                                          'language', 'ja' %])).erase;
vars cnsid = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'counting' %]))('session_id');
lvars (cnsh, cnp, cna, cno) = lp_question("c_fun", "read");
vars cnr = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', cnsid, 'item', 'c_fun',
                                 'answer', hd(cna), 'latency_ms', 900 %]));
check('a counter answered is marked', cnr('correct'), true);
check('and says the reading that was right', cnr('say'), cno(strnumber(hd(cna))));
vars cnr2 = result('langpop/answer',
                   jsonrpc_obj([% 'session_id', cnsid, 'item', 'hi_a',
                                  'answer', 'a', 'latency_ms', 900 %]));
check('anything else has nothing to say here', cnr2('say'), json_null);

;;; -------------------------------------------------------------- the plan
vars plan = result('langpop/plan', jsonrpc_obj([% 'session_id', sid %]));
check('the plan is the five vowels', plan('ready_count'), 5);
check('and it carries their forms', length(plan('items')), 5);
check('an item reports its kind', plan('items')(1)('kind'), 'grapheme');
check('and its belief', plan('items')(1)('belief'), 0.0);

;;; ---------------------------------------------- the question and the key
;;; The server must not hand over the answer: a protocol that does is a
;;; quiz file, not a tutor.
vars q = result('langpop/next', jsonrpc_obj([% 'session_id', sid %]));
vars qitem = q('item');
check_true('next offers an item', isstring(qitem) and qitem /= '');
check('and says how to answer it', q('shape'), 'type');
check_true('and an instruction saying which mode it is',
           issubstring('READING.', q('task')));
check_true('and shows the glyph', isstring(q('prompt')) and q('prompt') /= '');
;;; Not "does it have a field called answer", but "is the answer anywhere
;;; in this reply at all" -- including inside the prompt, which is where a
;;; careless renderer would put it.
define leaks(reply, answer) -> yes;
    lvars reply, answer, yes = false;
    json_object_app(reply,
        procedure(k, v);
            lvars k, v;
            if isstring(v) and v = answer and k /= 'item' then true -> yes endif;
        endprocedure);
enddefine;

;;; あ's answer is 'a', so ask about an item whose answer is not a single
;;; letter that could occur by accident.
vars probe = result('langpop/next', jsonrpc_obj([% 'session_id', sid %]));
check_false('next does not carry the answer anywhere in the reply',
            leaks(probe, 'a') or leaks(probe, 'i') or leaks(probe, 'u')
            or leaks(probe, 'e') or leaks(probe, 'o'));

;;; -------------------------------------------------------------- answering
vars wrong = result('langpop/answer',
                    jsonrpc_obj([% 'session_id', sid, 'item', qitem,
                                   'answer', 'zzz', 'latency_ms', 900 %]));
check_false('a wrong answer is wrong', wrong('correct'));
check('and now the expected answer may be shown', isstring(wrong('expected')), true);
check('a wrong answer is still tier 1', wrong('tier'), 1);
;;; A false that is ON the wire, not merely absent from it: jsonrpc_obj
;;; builds a property, where false and missing are the same thing, so
;;; every false field used to disappear from the reply.
;;; A false that is ON the wire, not merely absent from it.  jsonrpc_obj
;;; builds a property, where false and missing are the same value, so
;;; every false field used to vanish from the reply: a wrong answer came
;;; back with no "correct" member at all, leaving a client to guess what
;;; absence meant.  Checked against the raw line, since a reparse would
;;; lose the distinction all over again.
lvars raw_wrong = raw('langpop/answer',
                      jsonrpc_obj([% 'session_id', sid, 'item', 'hi_a',
                                'answer', 'zz' %]));
check_true('"correct":false is on the wire',
           issubstring('"correct":false', raw_wrong) and true);
check_true('"mastered":false too',
           issubstring('"mastered":false', raw_wrong) and true);
lvars raw_why = raw('langpop/explain',
                    jsonrpc_obj([% 'session_id', sid, 'item', 'hi_ka' %]));
check_true('a prerequisite that is not known says so',
           issubstring('"known":false', raw_why) and true);
;;; The latency is the server's, measured from the question it asked --
;;; not the 900ms the client claimed above.
check('the server timed it, not the client', wrong('latency_source'), 'server');
check_true('and the figure is its own', wrong('latency_ms') /= 900);

;;; A caller that answers an item nobody asked it about has no server
;;; timing to use, and the reply says so rather than pretending.
vars unasked = result('langpop/answer',
                      jsonrpc_obj([% 'session_id', sid, 'item', 'hi_e',
                                     'answer', 'e', 'latency_ms', 1234 %]));
check('an unprompted answer falls back to the client figure',
      unasked('latency_source'), 'client');
check('and keeps it', unasked('latency_ms'), 1234);

vars right = result('langpop/answer',
                    jsonrpc_obj([% 'session_id', sid, 'item', qitem,
                                   'answer', wrong('expected'), 'latency_ms', 700 %]));
check_true('the expected answer is accepted', right('correct'));
check_true('belief moves', right('belief') > 0.0);
check_false('one right answer is not mastery', right('mastered'));

;;; The confusable diagnosis, over the wire: 'o' for あ is the classic one.
vars mix = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', sid, 'item', 'hi_a',
                                 'answer', 'o', 'latency_ms', 800 %]));
check('a confusion is named', mix('mistook_for'), 'hi_o');
check('with the glyph the student probably meant', mix('mistook_form'), 'お');

check('answering an item that does not exist',
      errcode('langpop/answer',
              jsonrpc_obj([% 'session_id', sid, 'item', 'no_such',
                             'answer', 'x' %])),
      -32003);
check('answering with no answer at all',
      errcode('langpop/answer', jsonrpc_obj([% 'session_id', sid, 'item', 'hi_a' %])),
      -32602);

;;; ------------------------------------------------------------ explaining
vars why = result('langpop/explain',
                  jsonrpc_obj([% 'session_id', sid, 'item', 'hi_ka' %]));
check('explain names the item', why('item'), 'hi_ka');
check('its provenance is in the answer', why('source'), 'own(kana)');
check('its five prerequisites are listed', length(why('prerequisites')), 5);
check('and whether each is in place', why('prerequisites')(1)('known'), false);
check('mastery is stated, not implied', why('mastery_threshold'), 0.8);

;;; --------------------------------------------------------------- status
vars st = result('langpop/status', jsonrpc_obj([% 'session_id', sid %]));
check('status is per level', st('level'), 'preschool');
check('with every exit criterion', length(st('criteria')), 7);
check('a measured one carries its latency budget',
      st('criteria')(1)('latency_ms'), 2000);

;;; Found by name, not by index.  The index moved the moment the count
;;; criteria were split by channel, and a positional assertion fails for
;;; a reason that has nothing to do with what it was checking.
define crit(name) -> c;
    lvars name, c = false, x;
    for x in [% explode(st('criteria')) %] do
        if x('criterion') = name then x -> c; return endif;
    endfor;
enddefine;

check_true('the reading vocabulary criterion is there', crit('vocabulary(50, read)') /== false);
check('and it is a count', crit('vocabulary(50, read)')('kind'), 'count');
check('and it names its channel', crit('vocabulary(50, read)')('channel'), 'read');
check('and says it can be checked', crit('vocabulary(50, read)')('verifiable'), true);

;;; The point of the channel split: a client must be able to tell "zero so
;;; far" from "nothing here can measure this", or it reports the tool's
;;; limit as the student's ability.
check_true('the listening one is there too', crit('vocabulary(50, hear)') /== false);
check('and says it cannot be checked',
      crit('vocabulary(50, hear)')('verifiable'), false);
check('while still carrying the target',
      crit('vocabulary(50, hear)')('want'), 50);

;;; ------------------------------------------------- answering an import
;;; Every imported Japanese item used to return shape "none", so a client
;;; driving langpop/next at N5 got {"item": null, "note": "nothing here
;;; can be checked by typing"} for 251 items.  This is the whole round
;;; trip for one, in both spellings a learner might use -- and it is
;;; skipped on a checkout where the content has not been built, because
;;; there are then no imported items to ask about.
result('langpop/register', jsonrpc_obj([% 'student_id', 'n5reader',
                                          'display_name', 'N5 Reader',
                                          'language', 'ja' %])).erase;
vars n5s = result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'n5reader' %]))('session_id');

vars iq = result('langpop/next', jsonrpc_obj([% 'session_id', n5s %]));
check_true('something is askable', iq('item') /== json_null);

if lp_ilang("w_yama") then
    ;;; An imported word, answered in kana.
    vars ia = result('langpop/answer',
                     jsonrpc_obj([% 'session_id', n5s, 'item', 'w_yama',
                                    'answer', 'やま' %]));
    check('the kana reading is accepted', ia('correct'), true);
    check('and it is tier 1, a verified check', ia('tier'), 1);

    ;;; The same word in romaji, which is the whole reason the
    ;;; transliterator exists: a learner has no reason to own an IME.
    vars ib = result('langpop/answer',
                     jsonrpc_obj([% 'session_id', n5s, 'item', 'w_yama',
                                    'answer', 'yama' %]));
    check('romaji is accepted too', ib('correct'), true);

    ;;; An imported kanji, answered with its on reading.
    vars ic = result('langpop/answer',
                     jsonrpc_obj([% 'session_id', n5s, 'item', 'k_65e5',
                                    'answer', 'nichi' %]));
    check('an on reading answers a kanji', ic('correct'), true);

    ;;; And a wrong answer names the canonical spelling, not the whole
    ;;; set -- telling a learner that gakko would also have done is not
    ;;; the job of a correction.
    vars id2 = result('langpop/answer',
                      jsonrpc_obj([% 'session_id', n5s, 'item', 'w_yama',
                                     'answer', 'kawa' %]));
    check('a wrong reading is wrong', id2('correct'), false);
    check('and the expected answer is the kana', id2('expected'), 'やま');
else
    printf(';;; imported content not built -- import answers not checked\n');
endif;



;;; ------------------------------------------------------ typing slips
;;; The first near miss on an item is not recorded at all: the reply
;;; says so and the client asks again.  Recorded as wrong it would cost
;;; a belief and teach the tutor something false.
result('langpop/register', jsonrpc_obj([% 'student_id', 'typist',
                                          'language', 'ja' %])).erase;
vars tsid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'typist' %]))('session_id');

;;; w_neko answers to "neko", so "nek" is one deletion away.
vars sl = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', tsid, 'item', 'w_neko',
                                'answer', 'nek' %]));
check('a slip is named as one', sl('outcome'), 'slip');
check('and is explicitly not recorded', sl('recorded'), false);
check('nothing is revealed by it', sl('expected'), json_null);
check('the belief did not move', sl('belief'), 0.0);

;;; Sending the same near miss again records it -- the retry is offered
;;; once, not forever.
vars sl2 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', tsid, 'item', 'w_neko',
                                 'answer', 'nek' %]));
check('the second time it counts', sl2('recorded'), true);
check('as a plain wrong answer', sl2('outcome'), 'wrong');

;;; A SLIP DOES NOT END THE QUESTION.  The retry is the same question,
;;; and the server has to still know which one: clearing the item in
;;; flight as soon as an answer arrived meant the retry was filed on the
;;; gate channel rather than the one it was asked on, and -- once
;;; questions had phases -- a review answered after a typing slip was
;;; recorded as learning.  It then counted towards no criterion and left
;;; the item's rung where it was.  The oracle found it; this pins it.
result('langpop/register', jsonrpc_obj([% 'student_id', 'slipper',
                                          'language', 'ja' %])).erase;
vars ssid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'slipper' %]))('session_id');
repeat 3 times
    result('langpop/answer',
           jsonrpc_obj([% 'session_id', ssid, 'item', 'w_neko',
                          'answer', 'neko' %])).erase;
endrepeat;
check_true('three rights master it', lp_mastered_on("w_neko", "read"));
check('and schedule a review', lp_review_of("w_neko", "read")(1), 1);

;;; A day later, as far as the ladder is concerned.
{% 1, lp_now_ms() - 1 %} -> lp_reviews(lp_bkey("slipper", "w_neko", "read"));
vars rq = result('langpop/next', jsonrpc_obj([% 'session_id', ssid %]));
check('the review is what comes next', rq('item'), 'w_neko');
check('and it says so', rq('phase'), 'review');

vars rs1 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', ssid, 'item', 'w_neko',
                                 'answer', 'nek' %]));
check('the slip is not recorded', rs1('recorded'), false);
vars rs2 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', ssid, 'item', 'w_neko',
                                 'answer', 'neko' %]));
check('the retry is recorded', rs2('recorded'), true);
check('on the channel it was asked on', lp_journal(1)(2), "read");
check('and still as a review', lp_jphase(lp_journal(1)), "review");
check('so the rung moved', lp_review_of("w_neko", "read")(1), 2);

;;; PRACTICE, THE OTHER DOOR TO :drill.  `practice: true` on next asks
;;; for an item whose latest review was slow or missed; the phase rides
;;; with the question, and the answer moves nothing.
vars pq0 = result('langpop/next', jsonrpc_obj([% 'session_id', ssid,
                                                 'practice', true %]));
check('with nothing slow there is nothing to practise', pq0('item'), json_null);
check_true('and the reply says so', isstring(pq0('note')));
;;; A kana mastered, then reviewed right but slowly: held by its speed.
repeat 3 times lp_record("hi_a", "read", 1, "right", 100) endrepeat;
{% 1, lp_now_ms() - 1 %} -> lp_reviews(lp_bkey("slipper", "hi_a", "read"));
lp_record_phase("review", "hi_a", "read", 1, "right", 4000);
vars pbel = lp_bel("hi_a", "read"), prev = lp_review_of("hi_a", "read"),
     pjn = length(lp_journal);
vars pq = result('langpop/next', jsonrpc_obj([% 'session_id', ssid,
                                                'practice', true %]));
check('now the slow kana is what practice asks', pq('item'), 'hi_a');
check('as practice', pq('phase'), 'practice');
check('with the time it is held to', pq('limit_ms'), 2000);
check('and how many a round is', pq('practice_items'), 1);
vars pa = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', ssid, 'item', 'hi_a',
                                'answer', 'zzz' %]));
check('a practice answer is recorded', pa('recorded'), true);
check('and the reply says what it was for', pa('phase'), 'practice');
check('in the journal, as practice', lp_jphase(lp_journal(1)), "practice");
check('one line of it', length(lp_journal), pjn + 1);
check('a wrong one moves no belief', lp_bel("hi_a", "read"), pbel);
check('and no review', lp_review_of("hi_a", "read"), prev);
vars pq2 = result('langpop/next', jsonrpc_obj([% 'session_id', ssid,
                                                 'practice', true %]));
check('asking again goes round to it again', pq2('item'), 'hi_a');
vars pa2 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', ssid, 'item', 'hi_a',
                                 'answer', 'a' %]));
check('a right one moves nothing either', lp_bel("hi_a", "read"), pbel);
check_true('and comes back with its time', isnumber(pa2('latency_ms')));
vars pq3 = result('langpop/next', jsonrpc_obj([% 'session_id', ssid %]));
check_true('an ordinary next is not practice', pq3('phase') /= 'practice');
check('and carries no limit', pq3('limit_ms'), json_null);

;;; AND :status NAMES IT.  The slow kana is in the criterion's own row,
;;; with what was wrong with it, so a client can say what to work on.
vars wst = result('langpop/status', jsonrpc_obj([% 'session_id', ssid %])),
     wrow = false, wc;
for wc in_vector wst('criteria') do
    if wc('criterion') = 'recognise(hiragana)' then wc -> wrow endif;
endfor;
check_true('the hiragana criterion is measured', wrow and wrow('kind') = 'measured');
check('one kana holds it', datalength(wrow('to_work_on')), 1);
check('by name', wrow('to_work_on')(1)('item'), 'hi_a');
check('with the form to show', wrow('to_work_on')(1)('form'), 'あ');
check('right, so what was wrong was the time', wrow('to_work_on')(1)('outcome'), 'right');
check('which is given', wrow('to_work_on')(1)('latency_ms'), 4000);
check('and the rest have not been reviewed this period',
      wrow('not_reviewed'), wrow('need') - 1);

;;; :progress, down the line: the TUI's lines, and the numbers under them.
vars pg = result('langpop/progress', jsonrpc_obj([% 'session_id', ssid %]));
check('four weeks of days', datalength(pg('days')), 28);
check('which is said', pg('span_days'), 28);
check_true('today has the answers this student just gave',
           pg('days')(28)('answers') > 0);
check_true('and how many were right', pg('days')(28)('right') > 0
           and pg('days')(28)('right') <= pg('days')(28)('answers'));
check('a day with nothing in it has no typical time',
      pg('days')(1)('typical_ms'), json_null);
check_true('the text is what :progress prints',
           issubstring('studied', pg('text')) and issubstring('questions', pg('text')));
check_true('sparklines and all', issubstring('█', pg('text')) /== false);

;;; THE CHANNEL THE ANSWER WAS ABOUT.  `belief` is the gate channel's,
;;; which answers "is this item known"; a listening answer moves a
;;; different number, and without `channel_belief` nothing outside the
;;; server could tell that a heard item had fallen out of mastery.
vars cb = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', ssid, 'item', 'w_neko',
                                'answer', 'neko' %]));
check('the channel is named', cb('channel'), 'read');
check_true('and its belief is reported', isreal(cb('channel_belief')));

;;; A rung is passed by the engine, not announced by the client, so the
;;; reply has to carry it -- and it is null on an ordinary answer.
check('no rung was passed by that', cb('level_passed'), json_null);

;;; What a client is told about the period: the numbers it needs to say
;;; which month a score belongs to, and advice only when there is any.
vars pst = result('langpop/status', jsonrpc_obj([% 'session_id', ssid %]));
check('the period is reported', pst('period'), 1);
check_true('with an end to it', pst('period_ends') /== json_null);
check_true('reviews owed are counted', isinteger(pst('reviews_due')));
check_true('consistency is reported', pst('consistency') and true);
check_true('the verdict on the rung is reported',
           pst('level_finished') == false or pst('level_finished') == true);
check('with the next rung named', pst('next_level'), 'n5');
check_true('and what is still unmet', pst('unmet') and true);
check_true('including the days',
           isinteger(pst('consistency')('days_worked')));
check('and no advice on the first day',
      pst('consistency')('advice'), json_null);
lvars mrow = false, cc;
for cc in datalist(pst('criteria')) do
    if cc('criterion') = 'recognise(hiragana)' then cc -> mrow endif;
endfor;
check_true('a measured criterion is still there', mrow and true);
check('measured over reviews, which need a floor', mrow('need'), 69);

;;; And when the next review comes round, so a client with nothing to
;;; ask can say "nothing today, two more tomorrow".
check_true('the next review is dated',
           pst('next_review_in') == json_null
           or isinteger(pst('next_review_in')));

;;; THE KEY THAT WAS OFFERED, not one recomputed afterwards.
;;;
;;; A `pick` turns its options over on every call so that a student
;;; cannot learn the position, and a written confusion also chooses
;;; which of its two sides to ask -- so a question is not a pure
;;; function of its item, and lp_m_answer was rebuilding it to mark the
;;; answer.  The key it built was not always the key the student had
;;; been shown.
;;;
;;; It survived in the learning phase because lp_plan and lp_choose ask
;;; lp_question too, on their way to choosing, so the turnovers between
;;; asking and grading came out even.  Injecting a review made one more
;;; call and reversed the parity: every other English answer was marked
;;; wrong, including the ones the oracle had just been told were right.
;;; One extra call is all it takes, so that is what this does.
result('langpop/register', jsonrpc_obj([% 'student_id', 'picker',
                                          'language', 'en' %])).erase;
vars psid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'picker' %]))('session_id');
vars pq = result('langpop/next', jsonrpc_obj([% 'session_id', psid %]));
check('an English question is a choice', pq('shape'), 'pick');
check('between two options', length(datalist(pq('options'))), 2);
;;; This student reads Japanese, so the instruction is in Japanese with
;;; the same sentence in English under it.
check_true('the instruction is in the student\'s own language',
           issubstring('意味', pq('task')));
check_true('and the same sentence in English',
           issubstring('MEANING.', pq('task')));
;;; The key, as the session remembers it -- which is the thing under
;;; test: the grading has to use this and not build another.
vars pitem = consword(pq('item') sys_>< ''),
    pkey = hd(lp_session(consword(psid sys_>< ''))(11)(3)) sys_>< '';
;;; Somebody else asks the same question in between.  This is exactly
;;; what the review injection did.
lp_question(pitem, consword(pq('channel') sys_>< '')) -> (, , , );
vars pa = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', psid, 'item', pq('item'),
                                'answer', pkey %]));
check('the answer is marked against the question that was asked',
      pa('correct'), true);
check('and recorded', pa('recorded'), true);

;;; A short answer is never treated as a slip, so nothing hints that it
;;; was close.
vars sl3 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', tsid, 'item', 'hi_ka',
                                 'answer', 'ke' %]));
check('ke for ka is a mistake, not a slip', sl3('outcome'), 'wrong');
check('and it is recorded', sl3('recorded'), true);

;;; An ordinary correct answer still says it was recorded.
vars sl4 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', tsid, 'item', 'hi_a',
                                 'answer', 'a' %]));
check('a right answer is recorded', sl4('recorded'), true);
check('and named right', sl4('outcome'), 'right');

;;; ------------------------------------------------------------ audit
;;; Which rungs are hollow.  No session: this is a property of the
;;; graph and not of anybody's progress, so requiring one would be a
;;; privilege check protecting nothing.
vars au = result('langpop/audit', false);
check('every criterion is reported', length(au('criteria')),
      length(lp_exits));

define aurow(name) -> r;
    lvars name, i, c;
    false -> r;
    for i from 1 to length(au('criteria')) do
        au('criteria')(i) -> c;
        if c('criterion') = name then c -> r; return endif;
    endfor;
enddefine;

;;; A SHORT ONE, whichever it is.  This named kanji(2230, read) and the
;;; comment below already said why that could not last -- every count on
;;; the ladder shrinks as content arrives, and that one reached its
;;; number, taking the check's subject with it.  Both ends of the field
;;; are asserted instead, which is the protocol's promise rather than a
;;; measure of how much curation has happened.
define aufind(verdict) -> r;
    lvars verdict, i, c;
    false -> r;
    for i from 1 to length(au('criteria')) do
        au('criteria')(i) -> c;
        if c('verdict') = verdict then c -> r; return endif;
    endfor;
enddefine;

vars ac = aufind('short');
check_true('some criterion is short, or this check is spent', ac /== false);
check_true('it says what was wanted', ac('wanted') > 0);
check_true('and how short, so a client need not subtract',
           ac('short_by') == ac('wanted') - ac('askable'));
check_true('which is a number a client can print', ac('short_by') > 0);
check_true('and it names the rung the criterion is on',
           isstring(ac('level')));

;;; And nothing pretends to a shortfall it does not have: short_by is
;;; null on a criterion that is met, not 0 and not a negative number,
;;; because a client that printed "short by -47" would be reporting this
;;; file's arithmetic as the tutor's opinion.
vars aco = aufind('ok');
check_true('a criterion that is met is short by nothing at all',
           aco == false or aco('short_by') == json_null);

vars ah = aurow('vocabulary(50, hear)');
check('a listening criterion needs audio', ah('verdict'), 'needs_audio');
check('nothing on it is askable', ah('askable'), 0);
check('and it is not short of anything', ah('short_by'), json_null);

;;; A criterion that is not a count has no target, and a 0 there would
;;; read as one that wants nothing.
vars ar = aurow('recognise(hiragana)');
check('an item-set criterion wants no number', ar('wanted'), json_null);
check('and is reachable', ar('verdict'), 'ok');

vars av = aurow('coverage(reading, 0.95)');
;;; Measured once the frequency list is imported, and unmeasured before
;;; that.
check_true('coverage is measured or says it is not',
           av('verdict') = 'short' or av('verdict') = 'ok'
           or av('verdict') = 'unmeasured');

;;; And whether each rung can be left, worked out from the same rows:
;;; one entry per rung, with the worst blocker on it.
check('every rung is reported', length(au('rungs')), length(lp_ladders));
vars aur1 = au('rungs')(1);
check_true('a rung names its language, level and verdict',
           isstring(aur1('language')) and isstring(aur1('level'))
           and isstring(aur1('verdict')));
check_true('and counts its criteria', isinteger(aur1('criteria')));

;;; A COVERAGE CRITERION ON STATUS, measured.  It said `needs the
;;; content build` for as long as the wire existed, after the content
;;; build had begun importing the frequency list, so a client showed
;;; the criterion that holds English B1 shut with no number at all.
result('langpop/register', jsonrpc_obj([% 'student_id', 'reader',
                                          'language', 'en' %])).erase;
vars cvsid = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'reader' %]))('session_id');
"b1" -> lp_level;
vars cvst = result('langpop/status', jsonrpc_obj([% 'session_id', cvsid %])),
     cvc = false;
lvars cvx;
for cvx in [% explode(cvst('criteria')) %] do
    if cvx('kind') = 'coverage' then cvx -> cvc endif;
endfor;
check_true('B1 has a coverage criterion on status', cvc /== false);
check('it wants 95 points of running text', cvc('want'), 95);
check('a new student has none of it', cvc('have'), 0);
check('on the reading channel', cvc('channel'), 'read');
check_true('measured exactly when the words carry frequencies',
           cvc('measured') == (lp_freq_count() > 0));
check_true('and no placeholder note', cvc('note') == false);

;;; One language at a time, for a client drawing one ladder.
vars auja = result('langpop/audit', jsonrpc_obj([% 'language', 'ja' %]));
check_true('filtering by language returns fewer',
           length(auja('criteria')) < length(au('criteria')));
check_true('and only that language',
           [% lvars i; for i from 1 to length(auja('criteria')) do
                  unless auja('criteria')(i)('language') = 'ja'
                  then 1 endunless endfor %] == []);
check_true('its rungs too',
           [% lvars i; for i from 1 to length(auja('rungs')) do
                  unless auja('rungs')(i)('language') = 'ja'
                  then 1 endunless endfor %] == []);


;;; -------------------------------------------------- counting beats
;;; A third question shape, over the wire unchanged: the protocol
;;; carries whatever lp_question returns, so a client that can render
;;; `type` and `pick` gets `count` for free -- it is a prompt and a
;;; text box like any other.
result('langpop/register', jsonrpc_obj([% 'student_id', 'beater',
                                          'language', 'ja' %])).erase;
vars bsid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'beater' %]))('session_id');

vars bq = result('langpop/next', jsonrpc_obj([% 'session_id', bsid %]));
check_true('a question comes back', bq('item') /== false);

;;; Asked about the skill directly, since the plan starts on the kana.
lvars (bsh, bpr, ban, bop) = lp_question("mora_count", lp_primary("mora_count"));
vars bw = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', bsid, 'item', 'mora_count',
                                'answer', hd(ban) %]));
check('the right number is right', bw('correct'), true);
check('and recorded against the skill', bw('item'), 'mora_count');
check('on the read channel', bw('outcome'), 'right');

;;; A wrong count is an ordinary wrong answer and says what it should
;;; have been -- the number, not the word.
vars bx = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', bsid, 'item', 'mora_count',
                                'answer', '99' %]));
check('a wrong count is wrong', bx('outcome'), 'wrong');
check_true('and the expected answer is a number',
           strnumber(bx('expected')) /== false);

;;; ------------------------------------------------------- the sheets
;;; A chart is a picture of the GRAPH and needs no session; a zine is a
;;; picture of one student's standing and needs one.  This is the only
;;; method that requires a session conditionally, and refusing a kana
;;; chart to someone not logged in would protect a table anybody can buy
;;; on a poster.
vars ch = result('langpop/sheet.render',
                 jsonrpc_obj([% 'style', 'hiragana' %]));
check('a chart needs no session', ch('style'), 'hiragana');
check('it is A4', ch('page'), 'A4');
check('portrait', ch('orientation'), 'portrait');
check('one page', ch('pages'), 1);
check('210mm across', ch('width_mm'), 210);

check_true('an unknown sheet is an error',
           call('langpop/sheet.render',
                jsonrpc_obj([% 'style', 'klingon' %]))('error') /== false);
check_true('and a missing style is a different error',
           call('langpop/sheet.render', false)('error') /== false);

;;; The zine is landscape, eight pages, and refused without a session --
;;; it is somebody's own standing on it.
check_true('a zine without a session is refused',
           call('langpop/sheet.render',
                jsonrpc_obj([% 'style', 'zine' %]))('error') /== false);

result('langpop/register', jsonrpc_obj([% 'student_id', 'folder',
                                          'language', 'ja' %])).erase;
vars fsid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'folder' %]))('session_id');
vars zn = result('langpop/sheet.render',
                 jsonrpc_obj([% 'session_id', fsid, 'style', 'zine' %]));
check('with one it draws', zn('style'), 'zine');
check('landscape, so it folds', zn('orientation'), 'landscape');
check('eight pages on one sheet', zn('pages'), 8);
check('297mm across', zn('width_mm'), 297);
check('and 210 down', zn('height_mm'), 210);
check_true('the path is on the server, not the bytes',
           issubstring('.svg', zn('path')) /== false);
vars zsvg = lp_read_file(zn('path'));
check_true('it carries the copyright',
           issubstring('Copyright © 2026 IoTone, Inc.', zsvg) /== false);
check_true('and does not say it was made on the reader\'s machine',
           issubstring(hd(zine_wrap(zine_say("privacy"), 38)), zsvg) == false);

;;; ------------------------------------------------ later, oops, aids
;;; The two halves of one admission: `later` before answering, `oops`
;;; after.  Neither is a wrong answer, so neither moves a belief -- and
;;; both put the question back in this session's queue, because the
;;; student was told it would come round again.
result('langpop/register', jsonrpc_obj([% 'student_id', 'deferrer',
                                          'language', 'ja' %])).erase;
vars dsid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'deferrer' %]))('session_id');

vars la = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', dsid, 'item', 'hi_a',
                                'action', 'later' %]));
check('later is accepted', la('accepted'), true);
check('and named', la('outcome'), 'later');
check('nothing is recorded', la('recorded'), false);
check('it is requeued', la('requeued'), true);
check('and the belief did not move', la('belief'), 0.0);
check('no answer is needed to defer one', la('item'), 'hi_a');

;;; Twice, and then it has to be answered.  Refused with a reply rather
;;; than an error: the client asked, and the answer is no.
result('langpop/answer', jsonrpc_obj([% 'session_id', dsid, 'item', 'hi_a',
                                        'action', 'later' %])).erase;
vars la3 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', dsid, 'item', 'hi_a',
                                 'action', 'later' %]));
check('a third deferral is refused', la3('accepted'), false);
check('and not requeued again', la3('requeued'), false);
check('still nothing recorded', la3('recorded'), false);

;;; The gap, over the wire.  The deferred question comes back ahead of
;;; anything new, and is flagged, so a client can say so rather than
;;; showing it as a fresh question.
;;;
;;; The three intervening answers are named rather than taken from
;;; langpop/next, because next is entitled to choose the deferred item
;;; itself -- it has the lowest belief of anything ready -- and an answer
;;; to it settles the debt rather than deferring it.
vars dq, di;
for di in ['hi_i' 'hi_u'] do
    result('langpop/answer', jsonrpc_obj([% 'session_id', dsid, 'item', di,
                                            'answer', allbutfirst(3, di) %])).erase;
endfor;
result('langpop/next', jsonrpc_obj([% 'session_id', dsid %])) -> dq;
check('two answers in, nothing is owed yet', dq('requeued'), false);
result('langpop/answer', jsonrpc_obj([% 'session_id', dsid, 'item', 'hi_e',
                                        'answer', 'e' %])).erase;
result('langpop/next', jsonrpc_obj([% 'session_id', dsid %])) -> dq;
check('the third brings it back', dq('requeued'), true);
check('and it is the one that was put off', dq('item'), 'hi_a');

;;; oops takes back the last answer and requeues it.  It must restore
;;; every belief that answer moved, and it must NOT re-ask straight away:
;;; the previous reply carried `expected`, so the client has already
;;; shown the answer.
result('langpop/register', jsonrpc_obj([% 'student_id', 'oopser',
                                          'language', 'ja' %])).erase;
vars osid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'oopser' %]))('session_id');
vars ow = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', osid, 'item', 'hi_ka',
                                'answer', 'ke' %]));
check('a wrong answer is recorded', ow('recorded'), true);
check_true('and it told the client the answer', ow('expected') /== json_null);

vars oo = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', osid, 'action', 'oops' %]));
check('oops is accepted', oo('accepted'), true);
check('and names the item to ask again', oo('item'), 'hi_ka');
check('it is requeued, not re-asked', oo('requeued'), true);
check('nothing is recorded for it', oo('recorded'), false);
check('and the belief is back where it was', oo('belief'), 0.0);

;;; One answer deep.  A second oops has nothing to take back, which is
;;; said rather than raised.
vars oo2 = result('langpop/answer',
                  jsonrpc_obj([% 'session_id', osid, 'action', 'oops' %]));
check('a second oops is refused', oo2('accepted'), false);
check('with no item', oo2('item'), json_null);

;;; A correct answer credits what the item contains, so undoing it has
;;; to undo those too -- the same requirement the TUI has.
if lp_ilang("k_65e5") then
    result('langpop/answer',
           jsonrpc_obj([% 'session_id', osid, 'item', 'w_tanjoubi',
                          'answer', 'tanjoubi' %])).erase;
    check_true('reading the word credited the kanji in it',
               lp_bel("k_65e5", "read") > 0.0);
    result('langpop/answer',
           jsonrpc_obj([% 'session_id', osid, 'action', 'oops' %])).erase;
    check('and oops took the inference back too',
          lp_bel("k_65e5", "read"), 0.0);
else
    printf(';;; imported content not built -- inferred undo not checked\n');
endif;

;;; The switches.  Names rather than booleans, because an absent JSON
;;; field and a field set to false arrive here identically.
vars ai = result('langpop/aids', jsonrpc_obj([% 'session_id', osid %]));
check('slip is on', ai('aids')('slip'), true);
check('oops is on', ai('aids')('oops'), true);
check('later is on', ai('aids')('later'), true);
check('nothing changed by reading', length(ai('changed')), 0);

vars ai2 = result('langpop/aids',
                  jsonrpc_obj([% 'session_id', osid,
                                 'off', lp_vec(['slip' 'later']) %]));
check('two switched off', length(ai2('changed')), 2);
check('slip is off', ai2('aids')('slip'), false);
check('later is off', ai2('aids')('later'), false);
check('oops is untouched', ai2('aids')('oops'), true);
check('and both changes are logged', ai2('changes_logged'), 2);

;;; Switched off, it is refused rather than hidden -- otherwise a client
;;; could offer the button and the student would never know which
;;; standard they were being held to.
vars lo = call('langpop/answer',
               jsonrpc_obj([% 'session_id', osid, 'item', 'hi_a',
                              'action', 'later' %]));
check_true('later off means the call is refused', lo('error') /== false);

;;; And with slip off, a near miss is an ordinary wrong answer, recorded
;;; the first time.
vars so = result('langpop/answer',
                 jsonrpc_obj([% 'session_id', osid, 'item', 'w_neko',
                                'answer', 'nek' %]));
check('with slip off a near miss is recorded at once', so('recorded'), true);
check('and called wrong', so('outcome'), 'wrong');

result('langpop/aids', jsonrpc_obj([% 'session_id', osid,
                                      'on', lp_vec(['slip' 'later']) %])).erase;

check_true('an unknown aid is an error',
           call('langpop/aids',
                jsonrpc_obj([% 'session_id', osid,
                               'off', lp_vec(['cheat']) %]))('error') /== false);

;;; What the student is learning for.  A client has its own onboarding,
;;; so the question is the client's to put and this is where it lands.
vars go = result('langpop/goal', jsonrpc_obj([% 'session_id', osid %]));
check('never asked reads as a test', go('goal'), 'exam');
check('and says nobody was asked', go('assumed'), true);
check('four to choose from', length(go('goals')), 4);
vars go2 = result('langpop/goal',
                  jsonrpc_obj([% 'session_id', osid, 'goal', 'travel' %]));
check('the word a person would use is understood', go2('goal'), 'travel');
check('and it is no longer assumed', go2('assumed'), false);
check('logged', go2('changes_logged'), 1);
vars gst = result('langpop/status', jsonrpc_obj([% 'session_id', osid %]));
check('status says what for', gst('goal'), 'travel');
check('and sets nothing aside for it', length(gst('outside_goal')), 0);
result('langpop/goal', jsonrpc_obj([% 'session_id', osid, 'goal', 'everyday' %])) -> go2;
check('the old name still lands, as conversation', go2('goal'), 'conversation');
result('langpop/status', jsonrpc_obj([% 'session_id', osid %])) -> gst;
check_true('a talker has reading set aside', length(gst('outside_goal')) >= 1);
check('each set aside has its plain name',
      length(gst('outside_goal_says')), length(gst('outside_goal')));
define lconstant all_plain(says, names);
    lvars says, names, i;
    for i from 1 to datalength(says) do
        if locchar(`_`, 1, says(i)) or says(i) = names(i) then return(false) endif
    endfor;
    true
enddefine;
check_true('and the plain names are not the internal ones',
           all_plain(gst('outside_goal_says'), gst('outside_goal')));
result('langpop/goal', jsonrpc_obj([% 'session_id', osid, 'goal', 'reading' %])).erase;
result('langpop/status', jsonrpc_obj([% 'session_id', osid %])) -> gst;
check_true('a reader has something set aside', length(gst('outside_goal')) >= 1);
check_true('an unknown goal is an error',
           call('langpop/goal',
                jsonrpc_obj([% 'session_id', osid, 'goal', 'sideways' %]))('error') /== false);
result('langpop/goal', jsonrpc_obj([% 'session_id', osid, 'goal', 'exam' %])).erase;

;;; An action nobody implements is an error, not a silently recorded
;;; wrong answer.
check_true('an unknown action is refused',
           call('langpop/answer',
                jsonrpc_obj([% 'session_id', osid, 'item', 'hi_a',
                               'answer', 'a', 'action', 'pass' %]))('error')
           /== false);

;;; The queue dies with the session: "it comes back in the same session"
;;; cannot mean the session before last.  A session of its own, so the
;;; count is of these two deferrals and not of everything oopser has
;;; taken back above.
result('langpop/register', jsonrpc_obj([% 'student_id', 'closer',
                                          'language', 'ja' %])).erase;
vars csid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'closer' %]))('session_id');
result('langpop/answer', jsonrpc_obj([% 'session_id', csid, 'item', 'hi_i',
                                        'action', 'later' %])).erase;
result('langpop/answer', jsonrpc_obj([% 'session_id', csid, 'item', 'hi_u',
                                        'action', 'later' %])).erase;
vars cl = result('langpop/session.close', jsonrpc_obj([% 'session_id', csid %]));
check('the close says what was still owed', cl('put_off_unanswered'), 2);
vars csid2 = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'closer' %]))('session_id');
vars nq = result('langpop/next', jsonrpc_obj([% 'session_id', csid2 %]));
check('a new session owes nothing', nq('requeued'), false);


;;; ------------------------------------------------------- placement
;;; Deliberately not a stateful test.  There is no placement session and
;;; nothing to resume, because lp_place_next is a pure function of the
;;; beliefs already recorded -- so a dropped connection costs the one
;;; question in flight and nothing else.
result('langpop/register', jsonrpc_obj([% 'student_id', 'placed',
                                          'language', 'ja' %])).erase;
vars psid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'placed' %]))('session_id');

vars pq = result('langpop/placement.next', jsonrpc_obj([% 'session_id', psid %]));
check('a fresh student has somewhere to start', pq('done'), false);
check_true('and is told which axis it is about', pq('axis') /== false);
check_true('with a level', pq('level') /== false);
check_true('and a question to ask', pq('shape') /== 'none');

;;; The whole descent, answered correctly, ends.
vars pn = 0, pitem;
repeat
    result('langpop/placement.next', jsonrpc_obj([% 'session_id', psid %])) -> pq;
    quitif(pq('done'));
    pq('item') -> pitem;
    ;;; answer it right, whatever it is
    lvars (psh, ppr, pans, popt) = lp_question(consword(pitem), lp_primary(consword(pitem)));
    result('langpop/answer',
           jsonrpc_obj([% 'session_id', psid, 'item', pitem,
                          'answer', hd(pans) %])).erase;
    pn + 1 -> pn;
    quitif(pn > 60);
endrepeat;
check_true('a placement terminates', pn < 60);
check_true('and does not take all day', pn < 40);
;;; And the verdict is APPLIED: a client that sat the interview and then
;;; had to know to set the level itself was placed nowhere.
check_true('what was passed is taken as known', pq('credited') > 0);
check_true('and the level is the one it reported',
           consword(pq('level') sys_>< '') == lp_level);
check_true('asking again credits nothing twice',
           result('langpop/placement.next',
                  jsonrpc_obj([% 'session_id', psid %]))('credited') == 0);

vars prep = result('langpop/placement.report', jsonrpc_obj([% 'session_id', psid %]));
check_true('every axis is reported', length(prep('axes')) > 3);
check_true('with a level to teach at', prep('level') /== false);

;;; An axis with nothing askable says so, rather than being reported as
;;; a failure -- three different things used to look like one.
vars pwhy = [% lvars x;
               for x in [% explode(prep('axes')) %] do x('why') endfor %];
check_true('the reasons are named', member('askable', pwhy) /== false);

;;; Placement needs a session, because it writes beliefs against a
;;; student.
check('placement.next needs a session',
      errcode('langpop/placement.next', false), -32001);
check('and so does the report',
      errcode('langpop/placement.report', false), -32001);

;;; ----------------------------------------------------------- recognition
;;; The one thing the TUI could do that the protocol could not, which made
;;; Proposal B's premise -- the TUI is just a client -- false for exactly
;;; the feature the project named: "ahh, is it Bob Smith?  No, my mistake,
;;; Bob White."  A client got a lookup where the TUI got a teacher.

;;; Two people on the roll, one of whom shares a given name with somebody
;;; about to arrive.
result('langpop/register', jsonrpc_obj([% 'student_id', 'bsmith',
                                          'display_name', 'Bob Smith' %])).erase;
result('langpop/register', jsonrpc_obj([% 'student_id', 'yuki',
                                          'display_name', 'Yuki Tanaka' %])).erase;

vars rec = result('langpop/recognise',
                  jsonrpc_obj([% 'student_id', 'bwhite',
                                 'display_name', 'Bob White' %]));
check('a new person is not known', rec('known'), false);
check_true('but is offered the near name', rec('guess') /== false);
check('by id', rec('guess')('student_id'), 'bsmith');
check('and by the name it would call them',
      rec('guess')('display_name'), 'Bob Smith');
check('and says what it matched on', rec('guess')('matched_on'), 'the name');

;;; A typo in a username that IS on the roll.  This is the case plain
;;; Levenshtein missed, because it charges two for a transposition.
vars rec2 = result('langpop/recognise', jsonrpc_obj([% 'student_id', 'bsmiht' %]));
check_true('a transposed username is recognised', rec2('guess') /== false);
check('as the same person', rec2('guess')('student_id'), 'bsmith');
check('on the username this time', rec2('guess')('matched_on'), 'the username');

;;; Somebody already on the roll needs no guessing at.
vars rec3 = result('langpop/recognise', jsonrpc_obj([% 'student_id', 'yuki' %]));
check('a known student is known', rec3('known'), true);
check('and gets no guess', rec3('guess'), false);

;;; And somebody unrelated gets none either -- a teacher who guesses at
;;; everybody is not remembering anything.
vars rec4 = result('langpop/recognise',
                   jsonrpc_obj([% 'student_id', 'carlos',
                                  'display_name', 'Carlos Ruiz' %]));
check('an unrelated name is not guessed at', rec4('guess'), false);

;;; The correction is what makes it memory rather than guessing: register
;;; carries back the name that was refused.
result('langpop/register', jsonrpc_obj([% 'student_id', 'bwhite',
                                          'display_name', 'Bob White',
                                          'not_me', 'Bob Smith' %])).erase;
vars rec5 = result('langpop/recognise',
                   jsonrpc_obj([% 'student_id', 'bwhite',
                                  'display_name', 'Bob White' %]));
check('after registering they are known', rec5('known'), true);

;;; A different new typo must still be offered Bob Smith -- the refusal
;;; belongs to the person who made it, not to the roll.
vars rec6 = result('langpop/recognise', jsonrpc_obj([% 'student_id', 'bsmitj' %]));
check_true('a refusal is one student\'s, not everyone\'s',
           rec6('guess') /== false);

check('recognise needs a student_id',
      errcode('langpop/recognise', jsonrpc_obj([])), -32602);
check_true('and needs no session, because it happens before one exists',
           result('langpop/recognise',
                  jsonrpc_obj([% 'student_id', 'nobody' %])) /== false);

;;; ---------------------------------------------- assignment and reporting
;;; English has items that cannot be checked by typing, which is what
;;; assignments are for.
vars reg_en = result('langpop/register',
                     jsonrpc_obj([% 'student_id', 'rpcjp',
                                    'display_name', 'Taro',
                                    'language', 'en' %]));
check('the English teacher is a different person', reg_en('teacher'), 'Mr Hill');
vars sess_en = result('langpop/session.open',
                      jsonrpc_obj([% 'student_id', 'rpcjp' %]));
vars sid_en = sess_en('session_id');

vars asg = result('langpop/assign', jsonrpc_obj([% 'session_id', sid_en %]));
check('an assignment is handed out', asg('assignment_id'), 1);
check('it points at a resource', asg('resource'), 'r_minimal_rl');
check('with a url', asg('url'), 'https://en.wikipedia.org/wiki/Minimal_pair');
check('and the date it was last checked', asg('checked'), '2026-10-19');

;;; A client cannot choose its own tier: the shape of the outcome decides.
vars rep3 = result('langpop/report',
                   jsonrpc_obj([% 'session_id', sid_en, 'assignment_id', 1,
                                  'outcome', 'ok' %]));
check('"ok" is compliance, tier 3', rep3('tier'), 3);
check_false('which cannot reach mastery', rep3('mastered'));
check_true('but is accepted', rep3('accepted'));

vars asg2 = result('langpop/assign', jsonrpc_obj([% 'session_id', sid_en %]));

;;; A DIFFERENT ITEM, which is the whole of the fix.  Reporting "ok" caps
;;; an item at tier 3, below MASTERY, so it stays unmastered and stays in
;;; the plan -- and this handler used to hand the same one back for ever,
;;; appending a row to lp_assigns every time it was asked.
check_false('the first assignment was not a re-offer', asg('again'));
check_true('the second assignment is a different item',
           asg2('item') /= asg('item'));
check('with an id of its own', asg2('assignment_id'), 2);
vars rep2 = result('langpop/report',
                   jsonrpc_obj([% 'session_id', sid_en,
                                  'assignment_id', asg2('assignment_id'),
                                  'outcome', '18/20' %]));
check('a score is a result, tier 2', rep2('tier'), 2);
check('and the fraction is kept', rep2('fraction'), 0.9);

check('reporting an assignment nobody made',
      errcode('langpop/report',
              jsonrpc_obj([% 'session_id', sid_en, 'assignment_id', 99 %])),
      -32004);
check('reporting a score that is not one',
      errcode('langpop/report',
              jsonrpc_obj([% 'session_id', sid_en, 'assignment_id', 1,
                             'outcome', 'pretty good' %])),
      -32602);

;;; ------------------------------------------------- the session ends, the
;;; student does not
vars close = result('langpop/session.close', jsonrpc_obj([% 'session_id', sid %]));
check_true('closing saves', close('saved'));
check_true('and says goodbye', isstring(close('signoff')));
check('the session is gone afterwards',
      errcode('langpop/plan', jsonrpc_obj([% 'session_id', sid %])), -32001);

;;; The work survives it, which is the difference between a session and a
;;; student.
vars sess2 = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'rpcuser' %]));
vars why2 = result('langpop/explain',
                   jsonrpc_obj([% 'session_id', sess2('session_id'),
                                  'item', 'hi_a' %]));
check_true('a belief recorded last session is still there', why2('belief') > 0.0);

;;; ---------------------------------------------------------- card.render
;;; A card needs no session: it is a picture of the GRAPH, and nothing on
;;; it depends on who is looking.
lvars card = result('langpop/card.render',
                    jsonrpc_obj([% 'item', 'w_neko', 'style', 'word' %]));
check('card: the item it drew', card('item'), 'w_neko');
check('card: the style', card('style'), 'word');
check('card: the format', card('format'), 'svg');
check('card: width', card('width'), 640);
check('card: height', card('height'), 400);
check_true('card: a path came back', isstring(card('path')));
check_true('card: and the file is there', sys_file_exists(card('path')));
check_true('card: the file holds the glyph',
           issubstring('ねこ', lp_read_file(card('path'))) /== false);

;;; THE GLYPH STYLE IS ON THE WIRE TOO, because the TUI gets it by the
;;; same route a phone app would: lp_card_render is the only renderer and
;;; the method hands the style straight to it.  A client that wants to
;;; draw a character big at a prompt needs the one card that does not
;;; carry the answer.
if lp_ilang("k_56fd") then
    lvars gcard = result('langpop/card.render',
                         jsonrpc_obj([% 'item', 'k_56fd', 'style', 'glyph' %]));
    check('card: the glyph style is built', gcard('style'), 'glyph');
    check('card: and is square', gcard('width'), gcard('height'));
    check('card: 420 of them', gcard('width'), 420);
    check_true('card: the glyph is on it',
               issubstring('国', lp_read_file(gcard('path'))) /== false);
    check_false('card: and its reading is not',
                issubstring('くに', lp_read_file(gcard('path'))) /== false);
else
    printf(';;; imported content not built -- the glyph card not checked\n');
endif;

;;; The style defaults, so the smallest possible call works.
check('card: style defaults to word',
      result('langpop/card.render', jsonrpc_obj([% 'item', 'hi_a' %]))('style'),
      'word');

check('card: no item is a params error',
      errcode('langpop/card.render', jsonrpc_obj([])), -32602);
check('card: an unknown item is an item error',
      errcode('langpop/card.render', jsonrpc_obj([% 'item', 'nonesuch' %])), -32003);
check('card: an item with nothing to draw is an item error',
      errcode('langpop/card.render', jsonrpc_obj([% 'item', 'mora_count' %])), -32003);
check('card: an unknown style is a params error',
      errcode('langpop/card.render',
              jsonrpc_obj([% 'item', 'hi_a', 'style', 'hologram' %])), -32602);

;;; A style from the design that is not built yet gets its own code, so a
;;; client can tell "you asked wrongly" from "that does not exist yet".
check('card: a designed but unbuilt style is -32005',
      errcode('langpop/card.render',
              jsonrpc_obj([% 'item', 'hi_a', 'style', 'stroke' %])), -32005);

;;; ----------------------------------------------------------- audio.text
;;; WHAT TO SAY, with nothing about who says it.  Every check in this
;;; block runs BEFORE a voice is configured in this suite, and that is
;;; the whole point: a client that synthesises for itself must be able to
;;; ask what to say on a server that cannot say anything at all.  If any
;;; of these ever starts needing the voice below, this method has grown
;;; a dependency it exists to be free of.
check('audio.text: no item is a params error',
      errcode('langpop/audio.text', jsonrpc_obj([])), -32602);
check('audio.text: an unknown item is an item error',
      errcode('langpop/audio.text', jsonrpc_obj([% 'item', 'nonesuch' %])),
      -32003);

;;; A skill and a pattern are item errors here and -32005 is NOT
;;; available to this method: there is no voice in its answer to be
;;; missing, so `nothing to say` means the graph has nothing to say, on
;;; this machine and on every other.
check('audio.text: a skill has nothing to say',
      errcode('langpop/audio.text', jsonrpc_obj([% 'item', 'mora_count' %])),
      -32003);
check('audio.text: a pattern with a blank has nothing to say',
      errcode('langpop/audio.text',
              jsonrpc_obj([% 'item', 'p_kore_wa_desu' %])), -32003);

lvars txt = result('langpop/audio.text', jsonrpc_obj([% 'item', 'hi_a' %]));
check('audio.text: the item', txt('item'), 'hi_a');
check('audio.text: the language', txt('lang'), 'ja');
check('audio.text: the text, with no voice installed anywhere',
      txt('text'), 'あ');
;;; The script, because the language does not settle it.  Every
;;; platform TTS is configured by something like a BCP-47 tag, and a
;;; client has to be told which to ask for.
check('audio.text: the script it came from', txt('script'), 'hiragana');
check('audio.text: and the beats, as the engine counts them',
      txt('morae'), 1);
check_true('audio.text: あ is not timing sensitive',
           not(txt('timing_sensitive')));

;;; The same item audio.say flags, flagged here too -- and on this
;;; method it is the warning that matters, because the voice about to say
;;; it is one the mora scorer has never heard.
lvars gemt = result('langpop/audio.text',
                    jsonrpc_obj([% 'item', 'w_gakkou' %]));
check_true('audio.text: a geminate is flagged as timing sensitive',
           gemt('timing_sensitive'));
check('audio.text: and its beats are counted off the kana, not the kanji',
      gemt('morae'), 4);

;;; English, where there is no voice and never was one in this suite.
;;; audio.say answers -32005 for this item; audio.text answers the
;;; question, which is the difference the two methods exist to make.
lvars ent = result('langpop/audio.text',
                   jsonrpc_obj([% 'item', 't_mansion' %]));
check('audio.text: an English item needs no English voice',
      ent('lang'), 'en');
check('audio.text: and reports the Latin script', ent('script'), 'latin');
check_true('audio.text: with no mora count, which would be a lie in letters',
           ent('morae') == json_null or ent('morae') == false);

;;; ------------------------------------------------------------ audio.say
;;; Stage 0.  Like card.render, no session: the sound of an item is a
;;; property of the graph.  Unlike card.render, the renderer may not be
;;; installed at all -- and that is the case this suite runs in, because
;;; nothing configured a voice.
check('audio: no item is a params error',
      errcode('langpop/audio.say', jsonrpc_obj([])), -32602);
check('audio: an unknown item is an item error',
      errcode('langpop/audio.say', jsonrpc_obj([% 'item', 'nonesuch' %])),
      -32003);

;;; A skill and a pattern are ITEM errors: the item is fine, there is
;;; simply nothing to say.  A missing voice is -32005, the unbuilt code,
;;; because the item could be said on a machine that had one.  A client
;;; has to be able to tell "install a voice" from "this will never have
;;; a sound".
check('audio: a skill has nothing to say',
      errcode('langpop/audio.say', jsonrpc_obj([% 'item', 'mora_count' %])),
      -32003);
check('audio: a pattern with a blank has nothing to say',
      errcode('langpop/audio.say',
              jsonrpc_obj([% 'item', 'p_kore_wa_desu' %])), -32003);
check('audio: no voice installed is -32005, not an item error',
      errcode('langpop/audio.say', jsonrpc_obj([% 'item', 'hi_a' %])),
      -32005);

;;; cached_only is a POSITIVE flag, and it has to be, because lp_param
;;; cannot tell an absent key from a JSON false -- a `render: false`
;;; would read every client that omitted it as one switching off the
;;; render.  With no voice it reaches the same -32005 either way.
check('audio: cached_only reaches the same answer with no voice',
      errcode('langpop/audio.say',
              jsonrpc_obj([% 'item', 'hi_a', 'cached_only', true %])),
      -32005);

;;; audio.fetch is audio.say plus the bytes, so EVERY error audio.say can
;;; give is its error too, with the same code.  Checked here rather than
;;; taken on trust, because a method that wrapped another and, without
;;; saying so, reclassified its errors would be the worst of both.
check('fetch: no item is the same params error',
      errcode('langpop/audio.fetch', jsonrpc_obj([])), -32602);
check('fetch: an unknown item is the same item error',
      errcode('langpop/audio.fetch', jsonrpc_obj([% 'item', 'nonesuch' %])),
      -32003);
check('fetch: a skill has nothing to say here either',
      errcode('langpop/audio.fetch', jsonrpc_obj([% 'item', 'mora_count' %])),
      -32003);
check('fetch: and no voice is -32005, not a transport problem',
      errcode('langpop/audio.fetch', jsonrpc_obj([% 'item', 'hi_a' %])),
      -32005);

;;; Now give the server a voice, and the method stops being a stub.  The
;;; voice is `cp`, so the wav is the text -- which is what lets this
;;; check that the Japanese reached the command intact over the wire.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "jf_test", "model": "rpc-stub",'
    <> ' "rates": {"slow": "0.7", "normal": "1.0"}}}');
lp_voices_load();

lvars sayv = result('langpop/audio.say', jsonrpc_obj([% 'item', 'hi_a' %]));
check('audio: the item it said', sayv('item'), 'hi_a');
check('audio: the language', sayv('lang'), 'ja');
check('audio: the format', sayv('format'), 'wav');
check('audio: the text it was given', sayv('text'), 'あ');
check('audio: the voice is named, because the student hears it',
      sayv('voice'), 'jf_test');
check('audio: and the model, which the engine records rather than detects',
      sayv('model'), 'rpc-stub');
check_true('audio: it rendered just now', sayv('rendered_now'));
check_true('audio: a path came back, not bytes', isstring(sayv('path')));
check_true('audio: and the file is there', sys_file_exists(sayv('path')));
check('audio: the glyph survived the round trip to the command',
      lp_read_file(sayv('path')), 'あ');

;;; A second call is a cache hit, and says so: a client showing a spinner
;;; wants to know which it got.
lvars say2 = result('langpop/audio.say', jsonrpc_obj([% 'item', 'hi_a' %]));
check_true('audio: the second call did not render', not(say2('rendered_now')));
check('audio: and gave the same file', say2('path'), sayv('path'));

;;; cached_only never runs a model.  This is the call the question path
;;; makes, so the one thing it must not do is wait on one.
lvars say3 = result('langpop/audio.say',
                    jsonrpc_obj([% 'item', 'hi_i', 'cached_only', true %]));
check_true('audio: nothing cached for an item never asked for',
           not(say3('generated')));
check_true('audio: and no path is invented', say3('path') == false);
check_true('audio: and it is NOT an error -- the answer is simply "not yet"',
           call('langpop/audio.say',
                jsonrpc_obj([% 'item', 'hi_i',
                               'cached_only', true %]))('error') == false);
check_true('audio: and the model was not run',
           not(sys_file_exists(lp_audio_lang_dir("ja") <> 'hi_i-jf_test')));

;;; The rate the student hears, over the wire.  A client with a speed
;;; control needs three things: the rate it got, the rates it may ask
;;; for, and whether slowing THIS item down misleads.
check('audio: the rate it was said at', sayv('rate'), 'normal');
check_true('audio: and the rates this voice offers, so a client can offer them',
           member('slow', [% explode(sayv('rates')) %]) /== false);
check_true('audio: あ is not timing sensitive',
           not(sayv('timing_sensitive')));

lvars slowv = result('langpop/audio.say',
                     jsonrpc_obj([% 'item', 'hi_a', 'rate', 'slow' %]));
check('audio: a rate asked for is the rate reported', slowv('rate'), 'slow');
check_true('audio: and a different file', slowv('path') /= sayv('path'));
check_true('audio: with the rate in its name',
           issubstring('-slow-', slowv('path')) /== false);

;;; An item where length is contrastive says so, because a slowed voice
;;; stretches the beats and not always evenly -- a client offering a
;;; speed control has to be able to warn.
lvars gem = result('langpop/audio.say',
                   jsonrpc_obj([% 'item', 'w_gakkou' %]));
check_true('audio: a geminate is flagged as timing sensitive',
           gem('timing_sensitive'));

;;; An unknown rate is a PARAMS error, not an unbuilt one: the name came
;;; from the client, and the message names the ones that exist.
check('audio: an unknown rate is -32602',
      errcode('langpop/audio.say',
              jsonrpc_obj([% 'item', 'hi_a', 'rate', 'glacial' %])), -32602);

;;; ---------------------------------------------------------- audio.fetch
;;; THE SAME SOUND, down the same line, for a client with no disk in
;;; common with this process.  The voice here is `cp`, so the "wav" is
;;; the text -- which makes the round trip checkable by eye: あ is three
;;; bytes of UTF-8, E3 81 82, and base64 of those three bytes is 44GC.
lvars fv = result('langpop/audio.fetch', jsonrpc_obj([% 'item', 'hi_a' %]));
check('fetch: the item', fv('item'), 'hi_a');
check('fetch: the encoding is named, not assumed', fv('encoding'), 'base64');
check('fetch: the length is of the BYTES, not of the base64', fv('bytes'), 3);
check('fetch: and the glyph survived the round trip through base64',
      fv('data'), '44GC');

;;; The path is WITHDRAWN and says so.  It names a file on a machine this
;;; caller is not on, and false is a statement where a missing key would
;;; be an omission.
check_true('fetch: no path is offered to a caller that cannot use one',
           fv('path') == false);
check_true('fetch: and the key is on the wire saying so, not absent',
           issubstring('"path"', raw('langpop/audio.fetch',
                       jsonrpc_obj([% 'item', 'hi_a' %]))) /== false);

;;; Everything audio.say said is still said: a client that took the bytes
;;; still wants to know whose voice it is about to play.
check('fetch: the voice is still named', fv('voice'), 'jf_test');
check('fetch: and the model', fv('model'), 'rpc-stub');
check('fetch: and the rate', fv('rate'), 'normal');
check('fetch: and the text, for a client that wants to show it after',
      fv('text'), 'あ');

;;; cached_only with nothing cached is not an error here either -- the
;;; answer is "not yet", and there is nothing to send.
lvars f2 = result('langpop/audio.fetch',
                  jsonrpc_obj([% 'item', 'hi_e', 'cached_only', true %]));
check_true('fetch: nothing cached is not an error', not(f2('generated')));
check_true('fetch: and no data is invented', f2('data') == false);

;;; THE CAP, and it is tested rather than trusted, because the one reply
;;; whose size is set by a file rather than by the graph is this one.  A
;;; voice that writes three megabytes gets refused by code and told which
;;; method to use instead.
lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "head -c 3000000 /dev/zero > %o", "voice": "jf_big",'
    <> ' "model": "rpc-stub"}}');
lp_voices_load();
check('fetch: a file over the cap is -32006, its own code',
      errcode('langpop/audio.fetch', jsonrpc_obj([% 'item', 'hi_o' %])),
      -32006);
;;; And audio.say is unaffected by the size, which is the point of there
;;; being two methods: the path costs nothing to hand over.
check_true('say: the same file is served happily as a path',
           isstring(result('langpop/audio.say',
                           jsonrpc_obj([% 'item', 'hi_o' %]))('path')));

lp_write_file(lp_audio_conf_path(),
    '{"ja": {"cmd": "cp %i %o", "voice": "jf_test", "model": "rpc-stub",'
    <> ' "rates": {"slow": "0.7", "normal": "1.0"}}}');
lp_voices_load();

;;; An English item with no voice for English: the per-language table
;;; means one installed voice does not imply the other.
check('audio: a language with no voice of its own is -32005',
      errcode('langpop/audio.say', jsonrpc_obj([% 'item', 't_mansion' %])),
      -32005);

;;; -------------------------------------------------- the listening question
;;; Stage 0.5 over the wire.  A voice is configured above, so `hear` is
;;; verifiable here -- and the two things a client needs are the channel
;;; it was asked on and a path it can play, under their own names.
lvars hearer = result('langpop/register',
                      jsonrpc_obj([% 'student_id', 'hearer',
                                     'display_name', 'Hearer' %]));
lvars hsess = result('langpop/session.open',
                     jsonrpc_obj([% 'student_id', 'hearer' %]))('session_id');

;;; Read-mastered and rendered, which are the two conditions.
MASTERY -> lp_beliefs(lp_bkey("hearer", "w_neko", "read"));
lp_audio_make("w_neko", "normal") -> (, , );

lvars hq = result('langpop/next',
                  jsonrpc_obj([% 'session_id', hsess %]));
;;; The interleave is one question in four, so the first question of a
;;; session is a reading one -- which is itself worth asserting: a
;;; student does not open a session and get asked to listen first.
check('the first question is read', hq('channel'), 'read');

;;; Answer three, so the fourth is by ear.
define answer_one(sid);
    lvars sid, q = result('langpop/next', jsonrpc_obj([% 'session_id', sid %]));
    result('langpop/answer',
           jsonrpc_obj([% 'session_id', sid, 'item', q('item'),
                          'answer', '' %])).erase;
    q;
enddefine;

answer_one(hsess).erase;
answer_one(hsess).erase;
answer_one(hsess).erase;
lvars hq4 = result('langpop/next', jsonrpc_obj([% 'session_id', hsess %]));
check('the fourth question is by ear', hq4('channel'), 'hear');
check('and its shape says so', hq4('shape'), 'listen');
check_true('and its instruction says a word is coming, not a sentence',
           issubstring('LISTENING.  You will hear one word', hq4('task')));
check('the item is the word that was read-mastered', hq4('item'), 'w_neko');

;;; A listening question has NOTHING TO READ.  prompt is null and the
;;; sound is under its own key, so a client cannot accidentally render a
;;; filename where the glyph would go -- and cannot show the answer.
check_true('prompt is null, because there is nothing to read',
           hq4('prompt') == json_null or hq4('prompt') == false);
check_true('the sound is under its own name', isstring(hq4('audio')));
check_true('and the file is there', sys_file_exists(hq4('audio')));
check_true('the glyph is nowhere in the reply',
           issubstring('ねこ', hq4('audio')) == false);

;;; The answer is recorded against `hear`, not against reading.  An
;;; answer filed on the wrong channel is the comfortable averaging that
;;; channels exist to prevent -- and reading is already mastered here, so
;;; a misfiled right answer would be invisible.
lvars hbefore = lp_bel("w_neko", "hear");
result('langpop/answer',
       jsonrpc_obj([% 'session_id', hsess, 'item', 'w_neko',
                      'answer', 'neko' %])).erase;
check_true('the hear belief moved', lp_bel("w_neko", "hear") > hbefore);
check('and the read belief did not', lp_bel("w_neko", "read"), MASTERY);

;;; An item the session was never asked about falls back to the gate
;;; channel, which is what this method did before listening existed.
result('langpop/answer',
       jsonrpc_obj([% 'session_id', hsess, 'item', 'hi_a',
                      'answer', 'a' %])).erase;
check_true('an unasked item is answered on its gate channel',
           lp_bel("hi_a", "read") > 0.0);
check('and not on the channel of the question before it',
      lp_bel("hi_a", "hear"), 0.0);

;;; `expected` for a question answered by NUMBER is the option, not the
;;; number: "2" is not something a client can show a learner, and for a
;;; confusion pair the word is the whole lesson.
lvars trapq = result('langpop/answer',
                     jsonrpc_obj([% 'session_id', hsess, 'item', 't_mansion',
                                    'answer', '9' %]));
check_true('a wrong pick is wrong', not(trapq('correct')));
check_true('and expected names the option, not its index',
           trapq('expected') /= '1' and trapq('expected') /= '2');

;;; ---------------------------------------------------------- capabilities
;;; WHO CAN MAKE THE SOUND is a fact about the client, not about this
;;; machine: the voice is a shell command and a browser has no shell to
;;; run it in.  A voice IS configured above and `hearer` is read-mastered
;;; on a rendered word, so the listening question is available to every
;;; session below and the only thing that differs is what each client
;;; said about itself.
check_true('a session that said nothing can hear, exactly as before',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer' %]))('can_hear'));

;;; THE DEFECT THIS FIELD REMOVES.  client.p handles `pick` and prints
;;; `prompt` for every other shape; a listening question's prompt is null
;;; by design, because there is nothing to read.  So a client with no
;;; speaker was being offered a question that would have shown the
;;; student nothing and marked what they typed wrong.
lvars mute = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'hearer',
                                   'capabilities', jsonrpc_obj([%
                                       'audio', jsonrpc_obj([%
                                           'play', {} %]) %]) %]));
check_true('a client with no speaker is told so on connect',
           not(mute('can_hear')));
lvars msid = mute('session_id');

;;; Two sessions of ONE student on ONE server, and they must be told
;;; apart -- which a global could not do.  The second assertion is what
;;; keeps the first from passing vacuously: if the listening question
;;; were simply unavailable here, `both` would fail.
lvars both = result('langpop/session.open',
                    jsonrpc_obj([% 'student_id', 'hearer' %]))('session_id');
answer_one(msid).erase; answer_one(msid).erase; answer_one(msid).erase;
answer_one(both).erase; answer_one(both).erase; answer_one(both).erase;
check('the mute session is offered a fourth question by eye',
      result('langpop/next', jsonrpc_obj([% 'session_id', msid %]))('channel'),
      'read');
check('and the session beside it, by ear',
      result('langpop/next', jsonrpc_obj([% 'session_id', both %]))('channel'),
      'hear');

;;; A named format is a yes, and so is a bare `true`: a client that has
;;; not thought about formats still has a speaker.
check_true('a named format keeps the listening',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                      jsonrpc_obj([% 'audio', jsonrpc_obj([%
                          'play', {% 'wav' %} %]) %]) %]))('can_hear'));
check_true('and so does a bare true',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                      jsonrpc_obj([% 'audio', jsonrpc_obj([%
                          'play', true %]) %]) %]))('can_hear'));

;;; TTS ALONE IS NOT YET HEARING, and that is a boundary rather than an
;;; oversight.  lp_hear_question refuses an item until a wav for it is
;;; cached HERE at the normal rate, so a browser that can say 日本語
;;; perfectly well is recorded as able to and still not asked -- until
;;; that precondition is lifted and `timing_sensitive` is given teeth.
;;; When this check changes, those two have to change with it.
check_true('a client that can only synthesise is not yet asked to listen',
           not(result('langpop/session.open',
                      jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                          jsonrpc_obj([% 'audio', jsonrpc_obj([%
                              'tts', {% 'ja' %} %]) %]) %]))('can_hear')));

;;; AN ABSENT CLAIM IS NOT AN EMPTY ONE, which is the whole design.  A
;;; capabilities object with no audio in it has said nothing about audio
;;; and gets the old behaviour; an audio object with no speaker in it has
;;; said something.
check_true('a capabilities object with no audio says nothing about audio',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer',
                                 'capabilities', jsonrpc_obj([]) %]))('can_hear'));

;;; Ignored, not refused: clients arrive later than the servers that
;;; serve them, and a field invented next year must not close the door.
check_true('a capabilities field that is not an object is ignored',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer',
                                 'capabilities', 'yes please' %]))('can_hear'));

;;; ---------------------------------------------------------- image.fetch
;;; THE PHOTOGRAPH ON THE WIRE.  There is no image.say beside this, and
;;; the asymmetry is deliberate: a wav is rendered, so a local caller has
;;; a reason to want the path instead; a photograph is committed content
;;; and the only question is "give it to me".
;;; NOT THROUGH THE SOCKET, and the reason is worth recording because it
;;; caught us: `call` above is one process talking to itself over a
;;; sys_socket_pair, so lp_rpc_handle writes the whole reply BEFORE
;;; anything reads it.  A reply larger than the socket buffer -- about
;;; 64 KB -- blocks the write for ever and the suite hangs with no
;;; output at all.  audio.fetch escapes it only because a word is 20 KB
;;; of wav; a 106 KB photograph is 141 KB of base64 and does not.
;;;
;;; That is a limit of this harness, not of the method: a real client is
;;; a second process reading while the server writes.  So the payload is
;;; checked by calling the method directly, and the error cases -- which
;;; are small -- still go over the wire below, where the framing is what
;;; is being tested.
define direct(method, params) -> res;
    lvars method, params, res;
    method(jsonrpc_obj([% 'params', params %])) -> res;
enddefine;

vars fet = direct(lp_m_image_fetch, jsonrpc_obj([% 'item', 'ph_dog_walk' %]));
check('the photograph comes back base64', fet('encoding'), 'base64');
check('and says what it is', fet('media_type'), 'image/jpeg');
check_true('and how many bytes it was before encoding',
           fet('bytes') > 1000);
check_false('and offers no path to a machine the caller is not on',
            fet('path'));
;;; `false` and not a removal: a false member and a missing member are
;;; different statements, and this one is a statement -- there is no path
;;; for you.  That jsonrpc_obj actually puts false on the wire rather
;;; than dropping it is checked once, over at audio.fetch, where the
;;; reply is small enough to read back through the socket.
check_true('the item is named in the reply', fet('item') = 'ph_dog_walk');

;;; The bytes are the file, not a description of it.  Decoding here would
;;; re-implement the encoder and prove nothing, so this compares against
;;; lp_base64 of the file read off the disk -- which test_langpop_audio
;;; has already checked against /usr/bin/base64.
vars disk = lp_read_bytes(lp_photo_file("ph_dog_walk"));
check_true('the data is exactly the file on disk',
           fet('data') = lp_base64(disk));
check_true('and the byte count is the file length too',
           fet('bytes') == datalength(disk));

check('an item that is not a photograph is -32003',
      errcode('langpop/image.fetch', jsonrpc_obj([% 'item', 'hi_a' %])),
      -32003);
check('an item that does not exist is -32003 too',
      errcode('langpop/image.fetch', jsonrpc_obj([% 'item', 'nonesuch' %])),
      -32003);
check('and no item at all is -32602',
      errcode('langpop/image.fetch', jsonrpc_obj([])), -32602);

;;; ------------------------------------------------- what the client sees
;;; `show` is a SIBLING of `play`, not a field inside it, because the two
;;; travel separately -- a terminal with a speaker has no canvas.  So
;;; each must be settable without the other.
check_true('with no claim at all the server assumes a screen',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer' %]))('can_see'));
check_false('a client that says it cannot show is believed',
            result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                       jsonrpc_obj([% 'image', jsonrpc_obj([%
                           'show', {} %]) %]) %]))('can_see'));
check_true('and one that says it can is believed too',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                      jsonrpc_obj([% 'image', jsonrpc_obj([%
                          'show', {% 'jpeg' %} %]) %]) %]))('can_see'));

;;; An image claim ARRIVING ALONE must not be thrown away because there
;;; is no audio block beside it -- the bug that an early draft had, where
;;; a missing `audio` returned before `image` was ever read.
check_false('an image claim with no audio block beside it still counts',
            result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                       jsonrpc_obj([% 'image', jsonrpc_obj([%
                           'show', {} %]) %]) %]))('can_see'));
check_true('and it leaves the audio answer alone',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                      jsonrpc_obj([% 'image', jsonrpc_obj([%
                          'show', {} %]) %]) %]))('can_hear'));

;;; The mute client and the blind one are different clients.
check_true('a client with no speaker may still have a screen',
           result('langpop/session.open',
                  jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                      jsonrpc_obj([% 'audio', jsonrpc_obj([% 'play', {} %]),
                                     'image', jsonrpc_obj([%
                                         'show', {% 'jpeg' %} %]) %]) %])
                 )('can_see'));
check_false('and is still not asked to listen',
            result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'hearer', 'capabilities',
                       jsonrpc_obj([% 'audio', jsonrpc_obj([% 'play', {} %]),
                                      'image', jsonrpc_obj([%
                                          'show', {% 'jpeg' %} %]) %]) %])
                  )('can_hear'));

;;; A STUDENT WHO HAS ANSWERED NOTHING.  Every status call above comes
;;; after an answer, and the first one a real client makes does not:
;;; with no period started, lp_period_answers returned two values, the
;;; spare one became an object key, and the reply could not be written.
result('langpop/register', jsonrpc_obj([% 'student_id', 'untouched',
                                          'language', 'ja' %])).erase;
vars usid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'untouched' %]))('session_id');
vars ust = call('langpop/status', jsonrpc_obj([% 'session_id', usid %]));
check_true('status before any answer is a reply', ust('result') and true);
check('with the consistency block where it belongs',
      ust('result')('consistency')('days_worked'), 0);
check('and a goal nobody has been asked for', ust('result')('goal_assumed'), true);

;;; ------------------------------------ phrases by scenario, and the clock
;;; The other door to :phrases and :attack.  What a client that is not
;;; the TUI must be able to rely on: the round is the server's, the
;;; deadline is the server's, the delay taken off it is one the server
;;; measured and capped, and none of it moves a belief.
result('langpop/register', jsonrpc_obj([% 'student_id', 'phraser',
                                          'language', 'en' %])).erase;
vars ta_psid = result('langpop/session.open',
                   jsonrpc_obj([% 'student_id', 'phraser' %]))('session_id');
define ta_psess(); lp_sessions(consword(ta_psid)) enddefine;
;;; The key of the question in flight, read off the session: the wire
;;; never carries it, so the test goes round the back.
define ta_pkey(); hd(ta_psess()(11)(3)) enddefine;
;;; As though the question had been sent `ms` ago.
define ta_page(ms); lvars ms; ta_psess()(4) - ms -> ta_psess()(4) enddefine;
define ta_pp(more) -> o;
    lvars more, o = jsonrpc_obj([% 'session_id', ta_psid, dl(more) %]);
enddefine;

vars ta_plist = result('langpop/phrases', ta_pp([]));
check_true('the scenarios are listed',
           length(ta_plist('scenarios')) >= 7 and ta_plist('scenarios')(1)('name') = 'basics');
check('with how many phrases each holds', ta_plist('scenarios')(2)('phrases'), 6);
check('English learners say it by default', ta_plist('default_direction'), 'say');
check('eight seconds by default', ta_plist('default_limit_ms'), 8000);
check('and no round yet', ta_plist('round'), json_null);

check('next before start is refused', errcode('langpop/phrases.next', ta_pp([])), -32602);
check('a misspelt scenario is refused, not widened to all',
      errcode('langpop/phrases.start', ta_pp(['scenario' 'tran'])), -32602);
check('a clock under the floor is refused',
      errcode('langpop/phrases.start', ta_pp(['scenario' 'train' 'limit_ms' 500])), -32602);
check('and a direction that is neither',
      errcode('langpop/phrases.start', ta_pp(['direction' 'sideways'])), -32602);

vars ta_prnd = result('langpop/phrases.start',
                 ta_pp(['scenario' 'Street' 'limit_ms' 4000]))('round');
check('a round of the street', ta_prnd('scenario'), 'street');
check('all six of them', ta_prnd('size'), 6);
check('to be said', ta_prnd('direction'), 'say');
check('not done', ta_prnd('done'), false);

;;; 1: right, and in time.
vars ta_pq1 = result('langpop/phrases.next', ta_pp([]));
check('the question carries its deadline', ta_pq1('limit_ms'), 4000);
check('and asks to be acknowledged', ta_pq1('acknowledge'), true);
check('it is practice', ta_pq1('phase'), 'practice');
check('four sentences to choose from', length(ta_pq1('options')), 4);
check_true('the instruction is the say-it one',
           issubstring('SAY IT', ta_pq1('task')) and true);
vars ta_psh = result('langpop/shown', ta_pp(['item' ^(ta_pq1('item'))]));
check('the acknowledgement is taken', ta_psh('accepted'), true);
check_true('and credits a delay that was real', ta_psh('delay_credit_ms') < 1500);
check('once only', result('langpop/shown', ta_pp(['item' ^(ta_pq1('item'))]))('accepted'), false);
vars ta_pa1 = result('langpop/answer', ta_pp(['item' ^(ta_pq1('item')) 'answer' ^(ta_pkey())]));
check('right inside the limit is right', {% ta_pa1('correct'), ta_pa1('late') %}, {^true ^false});
check('and the round counts it', ta_pa1('round')('right'), 1);
check('as practice', ta_pa1('phase'), 'practice');

;;; 2: a right answer, six seconds on.  The delay is capped, so sitting
;;; on the acknowledgement buys a second and a half and no more.
vars ta_pq2r = result('langpop/phrases.next', ta_pp([]));
ta_page(6000);
vars ta_psh2 = result('langpop/shown', ta_pp(['item' ^(ta_pq2r('item'))]));
check('a long delay is capped', {% ta_psh2('capped'), ta_psh2('delay_credit_ms') %}, {^true 1500});
vars ta_pa2r = result('langpop/answer', ta_pp(['item' ^(ta_pq2r('item')) 'answer' ^(ta_pkey())]));
check('a RIGHT answer after the deadline is late and wrong',
      {% ta_pa2r('late'), ta_pa2r('correct'), ta_pa2r('outcome') %}, {^true ^false 'wrong'});
check('it costs the whole limit', ta_pa2r('latency_ms'), 4000);
check('and says what the sentence was', isstring(ta_pa2r('expected')), true);
check('journalled wrong, as practice, at the limit',
      {% lp_journal(1)(4), lp_jphase(lp_journal(1)), lp_journal(1)(5) %},
      {wrong practice 4000});

;;; 3: 4.5 seconds from send to answer, one of them in transit.  The
;;; measured delay is what makes this in time.
vars ta_pq3r = result('langpop/phrases.next', ta_pp([]));
ta_page(1000);
result('langpop/shown', ta_pp(['item' ^(ta_pq3r('item'))])).erase;
ta_page(3500);
vars ta_pa3r = result('langpop/answer', ta_pp(['item' ^(ta_pq3r('item')) 'answer' ^(ta_pkey())]));
check('the round trip is taken off', {% ta_pa3r('correct'), ta_pa3r('late') %}, {^true ^false});
check_true('and the reply says how much', ta_pa3r('delay_credit_ms') >= 1000
           and ta_pa3r('delay_credit_ms') < 1500);
check_true('the time recorded is the student\'s, not the wire\'s',
           ta_pa3r('latency_ms') >= 3500 and ta_pa3r('latency_ms') < 4000);

;;; 4: the same 4.5 seconds from a client that never acknowledged.
vars ta_pq4 = result('langpop/phrases.next', ta_pp([]));
ta_page(4500);
vars ta_pa4 = result('langpop/answer', ta_pp(['item' ^(ta_pq4('item')) 'answer' ^(ta_pkey())]));
check('no acknowledgement, no credit: timed from the send', ta_pa4('late'), true);

;;; 5: the client's own clock ran out, and it says so.
vars ta_pq5 = result('langpop/phrases.next', ta_pp([]));
vars ta_pa5 = result('langpop/answer', ta_pp(['item' ^(ta_pq5('item')) 'action' 'timeout']));
check('a timeout is late, on the client\'s word', {% ta_pa5('late'), ta_pa5('recorded') %}, {^true ^true});
check('three late now', ta_pa5('round')('late'), 3);

;;; 6: later is refused, and walking away is late.
check('nor is oops, mid-round',
      errcode('langpop/answer', ta_pp(['action' 'oops'])), -32602);
vars ta_pq6 = result('langpop/phrases.next', ta_pp([]));
check('later is not offered in a round',
      errcode('langpop/answer', ta_pp(['item' ^(ta_pq6('item')) 'action' 'later'])), -32602);
vars ta_pjn6 = length(lp_journal);
vars ta_pend = result('langpop/phrases.next', ta_pp([]));
check('asking for the next without answering is not a way out',
      length(lp_journal), ta_pjn6 + 1);
check('the round is over', {% ta_pend('item'), ta_pend('round')('done') %}, {^json_null ^true});
check('two right, four late', {% ta_pend('round')('right'), ta_pend('round')('late') %}, {2 4});
check('the missed phrases are named', length(ta_pend('round')('missed')), 4);
check_true('with their text', isstring(ta_pend('round')('missed')(1)('text')));
check_true('and the quickest right time', isnumber(ta_pend('round')('quickest_ms')));

;;; Nothing in a round is the ladder's business.
check('no phrase belief moved', lp_bel(consword(ta_pq1('item')), "read"), 0.0);
check('a timeout with nothing in flight is refused',
      errcode('langpop/answer', ta_pp(['item' ^(ta_pq1('item')) 'action' 'timeout'])), -32602);

;;; An untimed round: no deadline, nothing to acknowledge.
vars ta_pru = result('langpop/phrases.start',
                  ta_pp(['scenario' 'hotel' 'direction' 'understand']))('round');
check('no clock', ta_pru('limit_ms'), json_null);
vars ta_pqu = result('langpop/phrases.next', ta_pp([]));
check('nothing to acknowledge', {% ta_pqu('limit_ms'), ta_pqu('acknowledge') %}, {^json_null ^false});
check('and an acknowledgement credits nothing',
      result('langpop/shown', ta_pp(['item' ^(ta_pqu('item'))]))('accepted'), false);
ta_page(90000);
vars ta_pau = result('langpop/answer', ta_pp(['item' ^(ta_pqu('item')) 'answer' ^(ta_pkey())]));
check('a slow right answer is simply right', ta_pau('correct'), true);
check('what was missed in the last round does not leak into this one',
      ta_pau('round')('late'), 0);
;;; An ordinary question after a round is an ordinary question.
vars ta_pqo = result('langpop/next', ta_pp([]));
check_true('next is not practice', ta_pqo('phase') /= 'practice');
check('and has no deadline', ta_psess()(16), false);

;;; A reply round: the question is what somebody says, the options are
;;; things to say back.
check('the listing says how many can be answered',
      {% ta_plist('scenarios')(6)('name'), ta_plist('scenarios')(6)('replies') %},
      {'shop' 3});
check('and which scenario has none', ta_plist('scenarios')(2)('replies'), 0);
check('a reply round where nothing is answered is refused',
      errcode('langpop/phrases.start',
              ta_pp(['scenario' 'street' 'direction' 'reply'])), -32005);
vars ta_prr = result('langpop/phrases.start',
                  ta_pp(['scenario' 'shop' 'direction' 'reply' 'limit_ms' 5000]))('round');
check('a reply round, of the three the shop has',
      {% ta_prr('direction'), ta_prr('size') %}, {'reply' 3});
vars ta_pqr = result('langpop/phrases.next', ta_pp([]));
check_true('the prompt is what was said, in English',
           member(ta_pqr('prompt'),
                  ['Cash or card?' 'Do you need a bag?' 'Can I help you find anything?']));
check_true('and the task says to answer it', issubstring('REPLY', ta_pqr('task')));
check('timed like any other', ta_pqr('limit_ms'), 5000);
vars ta_par = result('langpop/answer', ta_pp(['item' ^(ta_pqr('item')) 'action' 'timeout']));
check('a timeout is late', ta_par('late'), true);
result('langpop/phrases.next', ta_pp([])).erase;
result('langpop/answer', ta_pp(['item' ^(ta_psess()(3) sys_>< '') 'answer' ^(ta_pkey())])).erase;
result('langpop/phrases.next', ta_pp([])).erase;
vars ta_pzr = result('langpop/answer',
                  ta_pp(['item' ^(ta_psess()(3) sys_>< '') 'answer' ^(ta_pkey())]))('round');
check('the round ends', {% ta_pzr('done'), ta_pzr('right'), ta_pzr('late') %}, {^true 2 1});
check('and what was missed comes back with what it answers',
      ta_pzr('missed')(1)('cue'), ta_pqr('prompt'));

;;; ------------------------------------------------- numbers by topic
;;; Counting for somebody who has learned nothing yet: no level, no kana
;;; first, nothing scored, and never the same question twice in a round.
check('no numbers for someone learning English',
      length(result('langpop/numbers', ta_pp([]))('topics')), 0);
check('nor a round of them',
      errcode('langpop/numbers.start', ta_pp(['topic' 'prices' 'direction' 'read'])), -32602);
result('langpop/register', jsonrpc_obj([% 'student_id', 'mover',
                                          'language', 'ja' %])).erase;
result('langpop/session.open',
       jsonrpc_obj([% 'student_id', 'mover' %]))('session_id') -> ta_psid;
vars nb = result('langpop/numbers', ta_pp([]));
check('six topics', length(nb('topics')), 6);
check('the first is things, and it can be read',
      {% nb('topics')(1)('name'), nb('topics')(1)('read') %}, {'things' ^true});
check('nothing to hear where nothing is recorded', nb('topics')(1)('listen'), false);
check('so a listening round is refused',
      errcode('langpop/numbers.start', ta_pp(['topic' 'things' 'direction' 'listen'])), -32005);
check('a topic nobody made is refused',
      errcode('langpop/numbers.start', ta_pp(['topic' 'pets' 'direction' 'read'])), -32602);
check('and a direction that is neither',
      errcode('langpop/numbers.start', ta_pp(['topic' 'things' 'direction' 'say'])), -32602);
vars nch = result('langpop/numbers.chart', ta_pp(['topic' 'prices']));
check('a chart row has kana, romaji and whether it changes',
      {% nch('groups')(1)('rows')(3)('kana'), nch('groups')(1)('rows')(3)('romaji'),
         nch('groups')(1)('rows')(3)('changed') %},
      {'さんびゃくえん' 'sanbyakuen' ^true});
check('an apostrophe where ん meets a vowel', lp_count_romaji('さんえん'), 'san\'en');

define nb_round(topic) -> (rounds, prompts);
    lvars topic, prompts = [], q, a, n = 0,
          rounds = result('langpop/numbers.start',
                          ta_pp(['topic' ^topic 'direction' 'read'])
                          )('round');
    repeat 12 times
        result('langpop/phrases.next', ta_pp([])) -> q;
        quitif(q('item') == json_null);
        q('prompt') :: prompts -> prompts;
        n + 1 -> n;
        result('langpop/answer', ta_pp(['item' ^(q('item')) 'answer'
              ^(if n == 1 then 'zzz' else ta_pkey() endif)])) -> a;
        a('round') -> rounds;
    endrepeat;
enddefine;
vars nbt, nbr, nbp, nbad = [];
for nbt in ['things' 'prices' 'times' 'dates' 'lengths' 'calendar'] do
    nb_round(nbt) -> (nbr, nbp);
    unless nbr('done') and nbr('size') == 10 and nbr('right') == 9
    and nbr('numbers') == true
    and length(nbr('missed')) == 1 and length(lp_count_uniq(nbp)) == 10 then
        {% nbt, nbr('size'), nbr('right'), nbp %} :: nbad -> nbad
    endunless;
endfor;
check('every topic is a round of ten different questions, marked', nbad, []);
check_true('what was missed says how it is read, in kana and romaji',
           isstring(nbr('missed')(1)('gloss')) and isstring(nbr('missed')(1)('romaji')));
check('a round moves no belief', lp_bel("c_calendar", "read"), 0.0);
result('langpop/numbers.start', ta_pp(['topic' 'times' 'direction' 'read'])).erase;
vars nq1 = result('langpop/phrases.next', ta_pp([])), nq2 = result('langpop/phrases.next', ta_pp([]));
check('asking again before answering is the same question', nq1('prompt'), nq2('prompt'));
check('with romaji beside every option',
      length(nq1('options_romaji')), length(nq1('options')));
vars nqa = result('langpop/answer', ta_pp(['item' ^(nq1('item')) 'answer' ^(ta_pkey())]));
check('and the answer in romaji too', nqa('say_romaji'), lp_count_romaji(nqa('say')));

jsonrpc_close(client); jsonrpc_close(server);
sysobey('rm -rf ' <> tmpdir);

test_summary();
