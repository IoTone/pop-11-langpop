/* server.p -- langpop, Proposal B: one protocol is the door.

   Proposal A put the graph, the overlay and the session in one process and
   let the TUI reach straight into them.  B keeps all of that -- the engine
   below this file is unchanged, and the Prolog still answers the questions
   -- but puts ONE protocol in front of it, so the TUI has no privileges a
   phone app would not have.  That is the whole point: an interface that is
   also the first client is an interface somebody can actually build on.

       ./langpop server              # stdio
       ./langpop server --port 7801  # tcp
       ./langpop client --port 7801  # the TUI

   Line framing (one JSON value per line), which is what MCP uses over
   stdio, so an MCP host can speak to this with no shim -- see HELP JSONRPC.

   What the server will NOT do is tell a client the answer to the question
   it just asked.  langpop/next returns the prompt; langpop/answer does the
   judging.  A protocol that hands over the answer key is not a tutor, it
   is a quiz file, and once the answer leaves the process no later check
   can be trusted.
*/

vars langpop_lib = true;                ;;; no TUI session from langpop.p
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> 'langpop.p');
pop11_compile(HERE <> 'card.p');        ;;; langpop/card.render
pop11_compile(HERE <> 'sheet.p');       ;;; langpop/sheet.render
true -> sheet_served;                   ;;; the student's answers are here, not on their machine
pop11_compile(HERE <> 'audio.p');       ;;; langpop/audio.say

lp_need_lib("jsonrpc", "jsonrpc_listen");

;;; ------------------------------------------------------------- sessions
;;; A session is a row, not a process: id -> {student, opened_ms, seen}.
;;; Nothing in it is needed to answer a request except the student, which
;;; is what lets a crash lose a session and not a student.

vars
    lp_sessions = newproperty([], 32, false, "perm"),
    lp_session_seq = 0,
;

;;; The ladders this tutor holds, as one printable string -- for the
;;; refusals below, so a client developer reads "held: ja en" instead of
;;; guessing.  lp_langs() is the engine's own answer, read off the
;;; ladders, so a third language arrives with its ladder and these
;;; messages follow.
define lp_langs_str() -> str;
    lvars l, str = '';
    for l in lp_langs() do
        str sys_>< (if str = '' then '' else ' ' endif) sys_>< l -> str;
    endfor;
enddefine;

define lp_new_session(student) -> sid;
    lvars student, sid;
    lp_session_seq + 1 -> lp_session_seq;
    'sess-' <> (lp_session_seq sys_>< '') -> sid;
    ;;; student, opened, item asked, when it was asked, the item a typing
    ;;; slip has already been offered a retry on, and then the three
    ;;; pieces of queue state.
    ;;;
    ;;; The queue is HERE and not in the engine's globals, although the
    ;;; engine owns it, because "comes back in the same session" has to
    ;;; mean this connection's session.  lp_bind returns early when the
    ;;; student has not changed, so a global queue would survive a close
    ;;; and reopen and bring yesterday's deferred questions back as
    ;;; though they had just been put off.
    ;;; Slot 9 is the channel the question in flight was asked on.  It
    ;;; has to be remembered rather than recomputed, because the same
    ;;; item is now asked two ways -- read it, hear it -- and an answer
    ;;; filed against the wrong channel is the comfortable averaging that
    ;;; channels exist to prevent.
    ;;; Slot 10 is the PHASE the question in flight was asked in --
    ;;; learning, or a review owed from an earlier day.  Remembered for
    ;;; the same reason as the channel: lp_m_answer records long after
    ;;; lp_m_next chose, and an answer filed in the wrong phase would be
    ;;; a review that measures nothing or a first attempt that counts
    ;;; towards an exit criterion.
    ;;; Slot 11 is THE QUESTION ITSELF -- {shape prompt answer options} --
    ;;; and it is remembered for the hardest-won of these reasons.  It
    ;;; was recomputed at grading time, and a question is not a pure
    ;;; function of its item: a `pick` turns its options over on every
    ;;; call so a student cannot learn the position, and a written
    ;;; confusion chooses which of its two sides to ask.  So the key the
    ;;; grader built was not always the key the student was shown, and
    ;;; the answer sent against the offered options was marked wrong.
    ;;;
    ;;; Slot 12 is WHAT THE CLIENT SAID IT CAN DO, read once at
    ;;; session.open and never written back -- a capability is a fact
    ;;; about the program on the other end of the socket, so unlike the
    ;;; queue it cannot change halfway through a session.  It lives on
    ;;; the session and not in a global for the same reason the queue
    ;;; does: one server serves a browser and a terminal at once, and
    ;;; `this client has no speaker` must not leak from one to the other.
    ;;;
    ;;; It survived because lp_plan and lp_choose ask lp_question too, on
    ;;; their way to choosing, so the turnovers between asking and
    ;;; grading happened to come out even -- until a review was injected,
    ;;; which made one more call and reversed the parity.  A question
    ;;; whose answer is recomputed is a question that can be marked
    ;;; against a different question; remembering it is the fix, and the
    ;;; clock in slot 4 is remembered for the same kind of reason.
    ;;;
    ;;; Slot 13 is THE GLOSS LANGUAGE this session asked for -- `l1` at
    ;;; session.open -- or false for the engine's default, which flips to
    ;;; the other language.  Read once at open and never written back,
    ;;; like slot 12, and on the session rather than in a global for the
    ;;; reason slot 12 is: one server serves a Japanese reader and an
    ;;; English-glosses learner at once, and one session's `--l1 en`
    ;;; must not rewrite the other's vocabulary questions.
    ;;;
    ;;; Slot 14 is lp_recent, the last few items answered, which keeps a
    ;;; just-missed item from being asked again straight away.  Queue
    ;;; state, swapped in and out with slots 6-8 and for their reason.
    ;;;
    ;;; Slot 15 is A PHRASE ROUND, or false: see lp_m_phrases_start.
    ;;; Slot 16 is THE DEADLINE of the question in flight, {limit_ms
    ;;; credit_ms}, or false for a question with no clock.  The credit
    ;;; is false until langpop/shown has been heard for this question.
    {% student, lp_now_ms(), false, 0, false,
       [], 0, newproperty([], 32, 0, "perm"), false, "learn", false,
       false, false, [], false, false %}
        -> lp_sessions(consword(sid));
enddefine;

;;; The engine reads and writes the queue through its own globals, so a
;;; method that touches it swaps this session's copy in on the way past.
;;; lp_need_session does the loading; a method that changes anything says
;;; so with lp_q_out.
define lp_q_in(s);
    lvars s;
    s(6) -> lp_pending; s(7) -> lp_asked_n; s(8) -> lp_laters;
    s(14) -> lp_recent;
    ;;; And the client's claim, which lp_q_out does NOT write back:
    ;;; nothing in here may edit what the client said about itself.
    s(12) -> lp_client_caps;
    ;;; The gloss language the same way, and UNCONDITIONALLY: false must
    ;;; overwrite too, or the last session's `l1` would leak into every
    ;;; session that never asked for one.
    s(13) -> lp_l1;
enddefine;

define lp_q_out(s);
    lvars s;
    lp_pending -> s(6); lp_asked_n -> s(7); lp_laters -> s(8);
    lp_recent -> s(14);
enddefine;

define lp_session(sid) -> s;
    lvars sid, s = false;
    if isstring(sid) or isword(sid) then
        lp_sessions(consword(sid sys_>< '')) -> s
    endif;
enddefine;

;;; Bind the engine's globals to a student.  A, being one process for one
;;; person, kept them as globals; the server switches them per request and
;;; writes back after anything that changes.  The profile on disk is the
;;; only durable state, which is why a restart costs a session and nothing
;;; else.
define lp_bind(student) -> ok;
    lvars student, ok = true;
    returnif(lp_user == student)(true -> ok);
    student -> lp_user;
    lp_load_profile(student) -> ok;
    lp_load_persona(if lp_lang == "en" then 'hill' else 'aoi' endif);
enddefine;

;;; --------------------------------------------------------------- errors
;;; A method returns EITHER a result or one of these.  They are returned
;;; rather than raised so that a caller which is not a JSON-RPC client --
;;; an MCP host, the voice backend later -- gets the same answer without
;;; having to catch anything.  A mishap, by contrast, stays a mishap: that
;;; is a bug in here, and jsonrpc_serve turns it into -32603 for a client
;;; while a test still sees it break.
;;;
;;; -32602 is JSON-RPC's own "invalid params"; -32001.. are in the range
;;; the spec reserves for the implementation.  They are distinguished
;;; because a client does different things about them: fix the call, open
;;; a session, register, or tell the student the item does not exist.
;;; -32005 is the one that is not the caller's fault: the method and the
;;; argument are both real and the thing behind them is not built yet.
lconstant
    LP_E_PARAMS     = -32602,
    LP_E_SESSION    = -32001,
    LP_E_STUDENT    = -32002,
    LP_E_ITEM       = -32003,
    LP_E_ASSIGNMENT = -32004,
    LP_E_UNBUILT    = -32005,
    ;;; Too big to hand over THIS WAY.  Not a params error -- the call
    ;;; was well formed -- and not unbuilt, because the thing exists and
    ;;; is on disk.  A client that gets it should fall back to `path` if
    ;;; it shares the filesystem, and otherwise report that it cannot
    ;;; carry this one rather than retrying the same call.
    LP_E_TOO_BIG    = -32006,
    ;;; The most audio.fetch will put on one line, in bytes of WAV before
    ;;; base64 makes it a third bigger again.  A rendered word is 20-40 KB
    ;;; at the configured 22.05 kHz mono, so this is roughly fifty words'
    ;;; worth and nothing the graph holds comes near it -- the cap is for
    ;;; the case the graph does not control, a voice configured to say
    ;;; something long.
    AUDIO_FETCH_MAX = 2097152,
;

define lp_err(code, text) -> o;
    lvars code, text, o;
    jsonrpc_obj([% 'langpop_error', true, 'code', code, 'message', text %]) -> o;
enddefine;

define lp_is_err(o);
    lvars o;
    o and (isproperty(o) or isjson_object(o)) and o('langpop_error') and true
enddefine;

;;; ------------------------------------------------------- reply helpers
;;; Prolog atoms arrive in Pop-11 as WORDS, and json_generate does not
;;; take a word -- it mishaps with "unsupported item", some way away from
;;; the line that built the reply.  So everything that came out of the
;;; graph passes through here on its way to the wire.
define lp_jkey(x) -> s;
    lvars x;
    if isword(x) then x sys_>< '' else x endif -> s;
enddefine;

;;; The same, for a value that may be missing: false becomes JSON null.
define lp_jstr(x) -> s;
    lvars x;
    if x == false or isundef(x) then json_null else lp_jkey(x) endif -> s;
enddefine;

;;; Replies are built with jsonrpc_obj, which keeps its members as pairs
;;; and so can hold a member whose value is false.
;;;
;;; This file used to carry its own lp_obj for that.  jsonrpc_obj built a
;;; property, and a Pop-11 property cannot tell a member whose value is
;;; false from a member that is not there -- both read back as false, so
;;; json_generate never wrote them, and every false field vanished off
;;; the wire: "correct": false simply was not in the reply to a wrong
;;; answer, and a prerequisite that was NOT known came out as
;;; {"item": "hi_a"} with the "known" flag missing.  A client reading
;;; result.correct got nothing and had to guess what absence meant, which
;;; is precisely the ambiguity a protocol exists to remove.
;;;
;;; That is fixed in the library now (PR #71, docs/bugs/
;;; jsonrpc-obj-drops-false.md, HELP * JSONRPC), where it also fixed the
;;; same defect in the LSP and MCP servers -- an LSP CompletionList was
;;; going out without its required isIncomplete member.  So the local
;;; copy is gone and the insertion order comes free with it.

define lp_vec(l) -> v;
    lvars l, x;
    consvector(#| for x in l do x endfor |#) -> v;
enddefine;

define lp_param(msg, name) -> v;
    lvars msg, name, p = msg('params'), v = false;
    if p and (isproperty(p) or isjson_object(p)) then p(name) -> v endif;
enddefine;

;;; One item, as the protocol describes it.  Every client needs the same
;;; five things, and none of them is the answer.
;;; One object of channel -> belief, for every channel the item is judged
;;; on.  A word has two, so a client can see a reading belief of 0.9
;;; beside a listening belief of 0.0 instead of one number.
define lp_belief_obj(i) -> o;
    lvars i, ch;
    jsonrpc_obj([% for ch in lp_channels(i) do
                       lp_jkey(ch); lp_bel(i, ch);
                   endfor %]) -> o;
enddefine;

define lp_item_json(i) -> o;
    lvars i, o;
    jsonrpc_obj([% 'item', lp_jkey(i),
                   'form', lp_jkey(lp_any_form(i)),
                   'kind', lp_jkey(lp_kind(i)),
                   'level', lp_jkey(lp_ilevel(i)),
                   'gloss', lp_jstr(lp_gloss_of(i, "en")),
                   'belief', lp_bel(i, lp_primary(i)),
                   'mastered', lp_mastered(i),
                   ;;; Every channel, not just the gate.  A client that
                   ;;; only ever saw the gate would rebuild the same
                   ;;; single-number view this change exists to undo.
                   'channel', lp_jkey(lp_primary(i)),
                   'beliefs', lp_belief_obj(i) %]) -> o;
enddefine;

;;; ---------------------------------------------------------- the methods
;;; Each takes the parsed message and returns a result object.  They are
;;; separate procedures rather than a cond in the dispatcher so that a
;;; later transport (a socket, an MCP host, the voice backend) can call
;;; them directly without pretending to be a JSON-RPC client.

;;; Does the tutor think it has met this person?
;;;
;;; This is the one thing the TUI could do that the protocol could not,
;;; which made Proposal B's premise -- the TUI is just a client -- false
;;; for precisely the feature the project asked for by name: "ahh, is it
;;; Bob Smith?  No, my mistake, Bob White."  A client got a database
;;; lookup where the TUI got a teacher.
;;;
;;; No session, because this happens BEFORE registration.  It is also a
;;; read: it creates nothing and registers nobody, so a client is free to
;;; ignore the answer and go straight to register.
define lp_m_recognise(msg) -> res;
    lvars msg, res,
          user = lp_param(msg, 'student_id'),
          name = lp_param(msg, 'display_name'),
          known, other, display, why;
    unless user and isstring(user) and user /= '' then
        lp_err(LP_E_PARAMS, 'recognise: student_id needed') -> res; return
    endunless;
    ;;; The id becomes a file name, so it is checked before it is used
    ;;; for anything -- see lp_username_why, and `../x`.
    lvars uwhy = lp_username_why(lp_norm(user));
    if uwhy then
        lp_err(LP_E_PARAMS, 'recognise: ' sys_>< uwhy) -> res; return
    endif;
    consword(lp_norm(user)) -> lp_user;
    ;;; Loading the typed id first is what makes the guess correct rather
    ;;; than merely plausible: it settles whether this person is already
    ;;; known, and it loads THEIR refused guesses, so one that has been
    ;;; turned down before is not offered again.
    lp_load_profile(lp_user) -> known;
    if known then
        (false, false, false) -> (other, display, why);
    else
        lp_roll_guess_full(lp_user, name) -> (other, display, why);
    endif;
    jsonrpc_obj([% 'student_id', lp_jkey(lp_user),
                   'known', known and true,
                   'guess', if other then
                                jsonrpc_obj([% 'student_id', lp_jkey(other),
                                               'display_name', display,
                                               'matched_on', why %])
                            else false endif %]) -> res;
enddefine;

define lp_m_register(msg) -> res;
    lvars msg, res,
          user = lp_param(msg, 'student_id'),
          name = lp_param(msg, 'display_name'),
          lang = lp_param(msg, 'language'),
          not_me = lp_param(msg, 'not_me'),
          known;
    unless user and isstring(user) and user /= '' then
        lp_err(LP_E_PARAMS, 'register: student_id needed') -> res; return
    endunless;
    ;;; The id becomes a file name, so it is checked before it is used
    ;;; for anything -- see lp_username_why, and `../x`.
    lvars uwhy = lp_username_why(lp_norm(user));
    if uwhy then
        lp_err(LP_E_PARAMS, 'register: ' sys_>< uwhy) -> res; return
    endif;
    consword(lp_norm(user)) -> lp_user;
    ;;; A LANGUAGE THAT WAS ASKED FOR beats the one on file, and has to
    ;;; be set before the profile is read rather than after it, because
    ;;; lp_load_profile is what would otherwise put the stored one back.
    ;;; Cleared again straight away: this server binds whoever asks
    ;;; next, and one caller's flag must not outlive their call.
    ;;;
    ;;; This is why the client sends `language` only when it was given
    ;;; one.  A client that always sent its own default would flip a
    ;;; returning English student back to Japanese on connect.
    ;;; Checked before it is believed, for the reason lp_main checks it:
    ;;; "jp" is the obvious guess and the wrong one, and unchecked it
    ;;; died three procedures later on hd(lp_levels("jp")) -- a mishap
    ;;; on the server, -32603 on the wire, and the engine's globals left
    ;;; half-bound to a language it does not teach.
    if lang and not(member(consword(lp_norm(lang)), lp_langs())) then
        lp_err(LP_E_PARAMS, 'register: no ' sys_>< lang
               sys_>< ' ladder; held: ' sys_>< lp_langs_str()) -> res;
        return;
    endif;
    if lang then consword(lang) -> lp_lang; true -> lp_lang_asked endif;
    lp_load_profile(lp_user) -> known;
    false -> lp_lang_asked;
    ;;; Written back when it really was a switch, so that a later bind --
    ;;; after some other student has been served -- reads the language
    ;;; this caller asked for rather than reverting.  lp_levels_at holds
    ;;; the other language's rung exactly when the profile named a
    ;;; different one, which is the signal that a switch happened.
    if known and lang
    and lp_levels_at(if lp_lang == "ja" then "en" else "ja" endif) then
        lp_save();
    endif;
    unless known then
        if name then name else user endif -> lp_display;
        if lang then consword(lang) else "ja" endif -> lp_lang;
        "preschool" -> lp_level;
        ;;; A guess that was turned down is remembered, so the same wrong
        ;;; name is never offered to this person twice.  Recorded after
        ;;; lp_display is set, because a correction is a pair of the name
        ;;; refused and the name it turned out to be.
        if not_me and isstring(not_me) and not_me /= '' then
            lp_refuse_guess(not_me);
        endif;
        lp_roll_add(lp_user, lp_display);
        lp_save();
    endunless;
    lp_load_persona(if lp_lang == "en" then 'hill' else 'aoi' endif);
    jsonrpc_obj([% 'student_id', lp_jkey(lp_user),
                   'display_name', lp_display,
                   'language', lp_jkey(lp_lang),
                   'level', lp_jkey(lp_level),
                   'teacher', lp_teacher_name(),
                   'returning', known and true %]) -> res;
enddefine;

;;; ---------------------------------------------------- capabilities
;;; WHAT THE CLIENT SAYS IT CAN DO, read once at session.open:
;;;
;;;     "capabilities": {"audio": {"play":   ["wav"],
;;;                                "tts":    ["ja"],
;;;                                "record": true}}
;;;
;;; Only `audio` is read today, and a key this server does not
;;; understand is IGNORED rather than refused.  That is the point of the
;;; field: clients arrive later than the server that serves them, and a
;;; browser build that describes a capability invented next year must
;;; still be able to open a session with this one.
;;;
;;; An ABSENT `capabilities` is not an empty one -- see lp_client_caps in
;;; langpop.p, where the difference is the whole design.  But an absent
;;; `play` INSIDE a present `audio` is a claim of nothing: a client that
;;; troubled to describe its audio and left the speaker out has told us
;;; about the speaker.
;;;
;;; A list of formats and a bare `true` both mean yes.  The formats are
;;; not checked against anything yet -- audio.say serves wav and only wav
;;; -- but a client that names them is saying something a later server
;;; will want, and refusing to parse it now would teach clients not to
;;; send it.
;;; `image` is a SIBLING of `audio` and not a field inside it, because
;;; the two travel separately: a terminal with a speaker has no canvas,
;;; and a silent browser has nothing but.  A client may send either, both
;;; or neither, and `audio` absent with `image` present is a perfectly
;;; coherent thing to say -- so neither block may gate the other.
define lp_caps_of(msg) -> caps;
    lvars msg, caps = false, c = lp_param(msg, 'capabilities'),
          a, im, play, tts, l, langs = [], show = true;
    returnunless(c and (isproperty(c) or isjson_object(c)));
    c('image') -> im;
    if im and (isproperty(im) or isjson_object(im)) then
        im('show') -> show;
        if isvector(show) then datalength(show) > 0 -> show
        else show and true -> show
        endif;
    endif;
    c('audio') -> a;
    unless a and (isproperty(a) or isjson_object(a)) then
        ;;; An image claim on its own is still a claim.  Returning false
        ;;; here would have thrown it away and told the engine that
        ;;; nothing was said at all.
        if im then {% true, [], true, show %} -> caps endif;
        return;
    endunless;
    a('play') -> play;
    if isvector(play) then datalength(play) > 0 -> play
    else play and true -> play
    endif;
    a('tts') -> tts;
    if isvector(tts) then
        for l in_vector tts do
            if isstring(l) or isword(l) then
                langs <> [% consword(l sys_>< '') %] -> langs
            endif;
        endfor;
    endif;
    {% play, langs, (a('record') and true), show %} -> caps;
enddefine;

define lp_m_session_open(msg) -> res;
    lvars msg, res, student = lp_param(msg, 'student_id'), sid, caps,
          l1 = lp_param(msg, 'l1');
    unless student then
        lp_err(LP_E_PARAMS, 'session.open: student_id needed') -> res; return
    endunless;
    ;;; `l1` is the language the student reads glosses in -- what they
    ;;; already know, where `language` at register is what they are
    ;;; learning.  Optional, and absent is NOT a default `l1`: it is the
    ;;; engine's two-way flip, which is why the TUI sends it only when
    ;;; it was given one (the same discipline as `language`, and for the
    ;;; same reason).  Checked here, before the session exists, so a bad
    ;;; value costs the caller one error and the server nothing.
    if l1 then
        consword(lp_norm(l1)) -> l1;
        unless member(l1, lp_langs()) then
            lp_err(LP_E_PARAMS, 'session.open: no glosses in '
                   sys_>< l1 sys_>< '; held: ' sys_>< lp_langs_str()) -> res;
            return;
        endunless;
    else
        false -> l1;
    endif;
    if not(isstring(student)) or lp_username_why(lp_norm(student)) then
        lp_err(LP_E_STUDENT, 'no such student: register first') -> res; return
    endif;
    consword(lp_norm(student)) -> student;
    unless lp_bind(student) then
        lp_err(LP_E_STUDENT, 'no such student: register first') -> res; return
    endunless;
    lp_new_session(student) -> sid;
    ;;; Installed before the reply is built, because the reply reports
    ;;; lp_can_hear() and that now depends on what was just said.
    lp_caps_of(msg) -> caps;
    caps -> lp_client_caps;
    caps -> lp_session(sid)(12);
    l1 -> lp_session(sid)(13);
    l1 -> lp_l1;
    jsonrpc_obj([% 'session_id', sid,
                   'teacher', lp_teacher_name(),
                   ;;; A student with no history has not been here before,
                   ;;; whatever the roll says -- "welcome back" to someone
                   ;;; on their first question is the kind of small lie a
                   ;;; teacher with memory should not tell.
                   'greeting', lp_line(if lp_journal == [] then 'greeting'
                                       else 'welcome_back' endif),
                   'returning', lp_journal /== [],
                   'display_name', lp_display,
                   'language', lp_jkey(lp_lang),
                   'level', lp_jkey(lp_level),
                   'ready_count', length(lp_plan()),
                   ;;; WHAT THIS SERVER MADE OF WHAT THE CLIENT SAID, so
                   ;;; a client learns on connect whether listening
                   ;;; questions are coming -- rather than finding out
                   ;;; from a question it cannot render.  It is the
                   ;;; server's conclusion and not an echo: it folds in
                   ;;; whether a voice is installed here at all, which
                   ;;; the client cannot know.
                   'can_hear', lp_can_hear(),
                   'can_see', lp_can_see(),
                   ;;; The server's conclusion, like can_hear: the
                   ;;; language this session's glosses will be in,
                   ;;; whether it was asked for or fell out of the flip.
                   'gloss_language', lp_jkey(lp_learner_lang()) %]) -> res;
enddefine;

;;; Every method below this line needs a session, and the session is the
;;; only thing that says which student the caller may touch.  Returns the
;;; session, or an error object the method passes straight back.
define lp_need_session(msg) -> s;
    lvars msg, s = lp_session(lp_param(msg, 'session_id'));
    unless s then
        lp_err(LP_E_SESSION, 'no such session: call langpop/session.open') -> s;
        return;
    endunless;
    unless lp_bind(s(1)) then
        lp_err(LP_E_STUDENT, 'session: that student is gone') -> s;
        return;
    endunless;
    lp_q_in(s);
enddefine;

define lp_m_plan(msg) -> res;
    lvars msg, res, i, n = 0, limit = lp_param(msg, 'limit') or 12,
          s = lp_need_session(msg);
    returnif(lp_is_err(s))(s -> res);
    jsonrpc_obj([% 'level', lp_jkey(lp_level),
                   'ready_count', length(lp_plan()),
                   'items', lp_vec([% for i in lp_plan() do
                                          n + 1 -> n;
                                          quitif(n > limit);
                                          lp_item_json(i)
                                      endfor %]) %]) -> res;
enddefine;

;;; The question, and only the question.  No answer leaves here.
define lp_m_next(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), item, shape, prompt, answer, options;
    returnif(lp_is_err(s))(s -> res);
    ;;; Anything put off, or taken back with oops, is owed: the student
    ;;; was told it would come round again, so it comes before anything
    ;;; new.  Reported as `requeued` so a client can say so rather than
    ;;; showing it as a fresh question.
    lvars requeued = lp_due(), ch = false, phase = "learn";
    (requeued or lp_choose(lp_plan())) -> item;
    if requeued then lp_due_ch(item) -> ch endif;
    ;;; The order lp_next asks in, so both doors ask the same way: the
    ;;; words by ear on the fourth question even with reviews owed, then
    ;;; the reviews, then anything else by ear on the fourth question.
    ;;; A reader's slot holds only the numbers heard, which every goal
    ;;; needs (lp_goal_outside).
    lvars slot = not(requeued) and (lp_asked_n + 1) mod lp_hear_every_words() == 0,
          anyslot = not(requeued) and (lp_asked_n + 1) mod lp_hear_every_any() == 0
                 and not(lp_goal_outside_hear()),
          hitem;
    if slot then
        dlocal lp_hear_words_only =
            if lp_goal_outside_hear() then "counting" else true endif;
        lp_choose_hear() -> hitem;
        false -> lp_hear_words_only;
        if hitem then hitem -> item; "hear" -> ch endif;
    endif;
    unless requeued or ch == "hear" then
        lvars ritem, rch;
        lp_review_next() -> (ritem, rch);
        if ritem then ritem -> item; rch -> ch; "review" -> phase endif;
    endunless;
    if anyslot and not(ch) then
        lp_choose_hear() -> hitem;
        if hitem then hitem -> item; "hear" -> ch endif;
    endif;
    ;;; Everything ready is deferred and nothing else can be asked: the
    ;;; gap gives way rather than handing the client an empty reply.
    if not(item) and lp_pending /== [] then
        hd(lp_pending)(1) -> item; true -> requeued;
    endif;
    ;;; Nothing left to read here, but something left to hear.
    unless item then
        lvars hitem2 = lp_choose_hear();
        if hitem2 then hitem2 -> item; "hear" -> ch endif;
    endunless;
    ;;; PRACTICE, when the caller asks for it: `practice: true`.  Instead
    ;;; of whatever is next, one of the items whose latest review was
    ;;; slow or missed -- see lp_practice in langpop.p, which this is the
    ;;; other door to.  The phase is what makes it count for nothing, and
    ;;; the phase is remembered with the question, so the answer needs no
    ;;; flag of its own and cannot be turned into practice after the fact.
    lvars plimit = false, ptotal = 0;
    if lp_param(msg, 'practice') == true then
        lp_practice_next() -> (item, plimit, ptotal);
        false -> ch; false -> requeued; "practice" -> phase;
        unless item then
            jsonrpc_obj([% 'item', json_null,
                           'note', 'nothing to practise -- no latest review here was slow or missed' %])
                -> res;
            return;
        endunless;
    endif;
    unless item then
        jsonrpc_obj([% 'item', json_null,
                       'note', 'nothing here can be checked by typing -- try assign' %])
            -> res;
        return;
    endunless;
    unless ch then lp_primary(item) -> ch endunless;
    lp_question(item, ch) -> (shape, prompt, answer, options);
    ;;; Remember what was asked and when, so the latency is OURS.  A
    ;;; client's own figure is a claim: the speed half of every pre-school
    ;;; exit criterion would be worth nothing if a client could send
    ;;; latency_ms: 1.  The clock that matters is the one the client
    ;;; cannot reach.
    item -> s(3);
    lp_now_ms() -> s(4);
    ch -> s(9);
    phase -> s(10);
    {% shape, prompt, answer, options %} -> s(11);
    ;;; An ordinary question has no deadline, whatever was asked before.
    false -> s(16);
    ;;; A listening question's `prompt` is a PATH and not something to
    ;;; print: showing it would not give the answer away, but a client
    ;;; that rendered it as a glyph would be showing the student a
    ;;; filename.  So it goes in `audio` under its own name, and `prompt`
    ;;; is null -- there is nothing to read, which is the whole point of
    ;;; the question.
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'shape', lp_jkey(shape),
                   'prompt', if ch == "hear" then json_null
                             else lp_jkey(prompt) endif,
                   'audio', if ch == "hear" then prompt else json_null endif,
                   'channel', lp_jkey(ch),
                   'options', lp_vec([% lvars o; for o in options do lp_jkey(o) endfor %]),
                   'kind', lp_jkey(lp_kind(item)),
                   ;;; The mode and what to type, as the TUI prints it
                   ;;; above the question: every client shows the same
                   ;;; instruction rather than inventing its own.
                   'task', lp_task_line(item, ch, shape, prompt) or json_null,
                   'requeued', requeued and true,
                   ;;; Said out loud, because a client should be able to
                   ;;; tell a student that this one is a review of
                   ;;; something they already know rather than a fresh
                   ;;; failure waiting to happen.
                   'phase', lp_jkey(phase),
                   ;;; For practice: the time this item is held to, and
                   ;;; how many items a round of practice is.
                   'limit_ms', plimit or json_null,
                   'practice_items', ptotal,
                   'reviews_due', lp_review_count(),
                   'belief', lp_bel(item, ch) %]) -> res;
enddefine;

vars procedure lp_round_note, lp_round_json;

;;; The judging, which stays here for the same reason the answer does.
define lp_m_answer(msg) -> res;
    lvars msg, res, s = lp_need_session(msg),
          item = lp_param(msg, 'item'),
          given = lp_param(msg, 'answer'),
          latency = lp_param(msg, 'latency_ms'),
          shape, prompt, answer, options, typed, correct, other = false;
    returnif(lp_is_err(s))(s -> res);

    ;;; An ACTION instead of an answer.  Both of these say "do not record
    ;;; what I just did", and they are the two halves of one admission:
    ;;; `later` before answering, `oops` after.  Neither is a wrong
    ;;; answer and neither moves a belief.
    lvars act = lp_param(msg, 'action');
    if act then (act sys_>< '') -> act endif;

    ;;; Not in the middle of a phrase round: the round has counted the
    ;;; answer, and a take-back would requeue the phrase as a scored
    ;;; question, which is the one thing a round promises not to do.
    if act = 'oops' and s(15) and s(15)(4) /== [] then
        lp_err(LP_E_PARAMS, 'oops is not offered in a phrase round') -> res;
        return;
    endif;
    if act = 'oops' then
        unless lp_aid("oops") then
            lp_err(LP_E_PARAMS, 'oops is switched off for this student') -> res;
            return;
        endunless;
        lvars took = lp_undo_last();
        ;;; Requeued, not re-asked: the previous reply carried `expected`,
        ;;; so the client has already shown the answer, and asking again
        ;;; straight away would hand over a free correct one.
        if took then lp_requeue(took); lp_q_out(s); lp_save() endif;
        jsonrpc_obj([% 'outcome', 'oops',
                       'accepted', took and true,
                       'item', if took then lp_jkey(took) else json_null endif,
                       'recorded', false,
                       'requeued', took and true,
                       'reply', if took then 'Taken back. It will come round again.'
                                else 'nothing to take back' endif,
                       'belief', if took then lp_bel(took, lp_primary(took))
                                 else json_null endif %]) -> res;
        return;
    endif;

    ;;; `given` may be the empty string: that is a client saying "I do
    ;;; not know", which is an answer and not a missing parameter.  An
    ;;; action does not need one at all.
    unless item and (isstring(given) or act) then
        lp_err(LP_E_PARAMS, 'answer: item and answer needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    unless lp_kind(item) then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res; return
    endunless;

    ;;; Is this the answer to a phrase-round question?  Decided once, here.
    lvars inround = s(15) and s(3) == item and s(10) == "practice"
                    and s(15)(4) /== [] and hd(s(15)(4)) == item;
    if act = 'later' and inround then
        lp_err(LP_E_PARAMS, 'later is not offered in a phrase round') -> res;
        return;
    endif;
    ;;; `timeout`: the client's own clock ran out and it is saying so.
    ;;; Taken at its word, because it is an admission and not a claim --
    ;;; the only thing it can do to the record is make it worse.
    lvars gaveup = false;
    if act = 'timeout' then
        unless inround and s(16) then
            lp_err(LP_E_PARAMS, 'timeout: no timed question is in flight') -> res;
            return;
        endunless;
        true -> gaveup; false -> act; '' -> given;
    endif;
    if act = 'later' then
        unless lp_aid("later") then
            lp_err(LP_E_PARAMS, 'later is switched off for this student') -> res;
            return;
        endunless;
        ;;; Twice, and then it has to be answered -- see lp_can_later.
        ;;; Refused with a reply rather than an error, because the client
        ;;; did nothing wrong: it asked, and the answer is no.
        lvars may = lp_can_later(item);
        if may then
            lp_later_on(item, (if s(3) == item then s(9) else false endif)
                              or lp_primary(item));
            lp_q_out(s);
        endif;
        ;;; s(3) and s(4) are left alone.  A deferred question is asked
        ;;; again from scratch, so there is no clock to stop, and the
        ;;; item in flight stays in flight until something is recorded.
        jsonrpc_obj([% 'item', lp_jkey(item),
                       'outcome', 'later',
                       'accepted', may,
                       'recorded', false,
                       'requeued', may,
                       'reply', if may then lp_line('later')
                                else 'that one has been put off twice -- it needs an answer'
                                endif,
                       'belief', lp_bel(item, lp_primary(item)) %]) -> res;
        return;
    endif;
    unless act == false or act = '' or act = 'answer' then
        lp_err(LP_E_PARAMS, 'answer: action must be later, oops, timeout or answer') -> res;
        return;
    endunless;
    unless isstring(given) then
        lp_err(LP_E_PARAMS, 'answer: item and answer needed') -> res; return
    endunless;
    ;;; Server-side timing wins whenever this is the item we asked about;
    ;;; the client's figure is kept only as a fallback for a caller that
    ;;; drives the graph without going through next (a batch import, a
    ;;; test), and it is reported separately so the two never blur.
    unless isinteger(latency) and latency >= 0 then false -> latency endunless;
    ;;; THE QUESTION STAYS IN FLIGHT UNTIL SOMETHING IS RECORDED.
    ;;; Clearing s(3) here cleared it for the slip retry too, and the
    ;;; retry is the same question: the second answer arrived with
    ;;; `asked` false, so it was filed on the gate channel instead of
    ;;; the one it was asked on, and -- once questions had phases -- a
    ;;; review answered after a typing slip was recorded as learning.
    ;;; It then counted towards no criterion and left the item's rung
    ;;; where it was, which is how the oracle found this: it had seen
    ;;; six passed reviews of a four-rung ladder.
    ;;;
    ;;; The CLOCK still runs from s(4), which the slip path has always
    ;;; left alone on purpose, so a deliberate slip still buys no time.
    lvars timed = false, asked = s(3) == item;
    if asked and s(4) > 0 then lp_now_ms() - s(4) -> timed endif;
    lvars used = timed or latency or 0;
    ;;; A DEADLINE, if this question was asked with one.  The clock is
    ;;; ours, as it is everywhere; what is taken off it is the delay WE
    ;;; measured between sending the question and hearing it was on the
    ;;; screen (langpop/shown), capped -- see lp_m_shown.
    lvars dline = inround and s(16), late = false, credit = 0;
    if dline and timed then
        dline(2) or 0 -> credit;
        max(0, timed - credit) -> used;
        if gaveup or used > dline(1) then true -> late; dline(1) -> used endif;
    endif;
    ;;; The channel the question IN FLIGHT was asked on -- and only when
    ;;; the item matches.  The first version read s(9) whenever it was
    ;;; set, so a client answering some other item inherited the last
    ;;; question's channel: answer `hi_a` after a listening question and
    ;;; it was graded on `hear`, which a grapheme does not have, so the
    ;;; question came back empty and the reply builder did hd([]).
    ;;;
    ;;; s(3) is cleared by the clock above, so this is computed from
    ;;; `asked`, captured before it.
    lvars ach = (if asked then s(9) else false endif) or lp_primary(item);
    ;;; And a belt: a channel this item cannot be asked on falls back to
    ;;; the gate channel rather than producing a question with no answer
    ;;; in it.  Nothing should reach here now, which is the point of
    ;;; putting it where a stale session would.
    unless lp_drillable_on(item, ach) then lp_primary(item) -> ach endunless;
    ;;; The question that was ASKED, when this is the answer to it.  A
    ;;; caller that drives the graph without going through next -- a
    ;;; batch import, a test -- gets one computed now, which is the same
    ;;; fallback the client's own latency is kept as.
    lvars q = if asked then s(11) else false endif;
    if q then (q(1), q(2), q(3), q(4)) -> (shape, prompt, answer, options);
    else lp_question(item, ach) -> (shape, prompt, answer, options);
    endif;
    lp_norm(given sys_>< '') -> typed;
    member(typed, answer) and true -> correct;
    ;;; Late is late whether the answer was right or not.
    if late then false -> correct endif;
    ;;; Which of the four this was.  A client says "I do not know" by
    ;;; sending an empty answer, which is the same gesture the TUI reads
    ;;; as an empty line -- and it is worth more than a guess, so it gets
    ;;; its own outcome rather than being filed as wrong.
    lvars outcome;
    unless correct then lp_mistook(item, typed) -> other endunless;

    ;;; A TYPING SLIP IS NOT AN ANSWER.  A learner typing romaji, or
    ;;; fighting an input method they do not know well, makes mistakes
    ;;; that are not gaps in their knowledge -- and recorded as wrong
    ;;; they cost a belief and teach the tutor something false.  So the
    ;;; first one on an item is not recorded at all: the reply says so
    ;;; and the client asks again.  The clock keeps running (s(3) and
    ;;; s(4) are left alone) so that a deliberate slip cannot buy time.
    ;;;
    ;;; Once per item, which is what s(5) remembers -- a client that
    ;;; sends the same near-miss twice gets it recorded the second time.
    if lp_aid("slip") and not(correct) and not(other) and not(dline)
    and typed /= '' and typed /= '?'
    and lp_slip(typed, answer) and s(5) /== item then
        item -> s(5);
        jsonrpc_obj([% 'item', lp_jkey(item),
                       'correct', false,
                       'outcome', 'slip',
                       'recorded', false,
                       'reply', lp_line('slip'),
                       'expected', json_null,
                       'belief', lp_bel(item, lp_primary(item)) %]) -> res;
        return;
    endif;
    false -> s(5);

    ;;; A count that is the katakana's and not the English word's is a
    ;;; near miss and not a wrong answer -- it is the katakana box,
    ;;; answered correctly, and the reply names which count they gave.
    lvars kslip = false;
    if shape == "count" and not(correct) then
        lp_count_near(item, typed) -> kslip
    endif;
    if     correct              then "right" -> outcome
    ;;; Wrong, and not a skip: see lp_limit_ms in langpop.p.
    elseif late                 then "wrong" -> outcome; false -> other
    elseif typed = '' or typed = '?' then "skip" -> outcome; false -> other
    elseif other or kslip       then "near"  -> outcome
    else                             "wrong" -> outcome
    endif;
    ;;; Wrapped, so that action:oops has something to take back.
    ;;; lp_undo_last restores every belief this moved, which is more than
    ;;; one whenever a correct answer inferred a prerequisite from what
    ;;; the item contains.
    ;;; Out of flight, now that it is being recorded -- the question
    ;;; goes with the item, so a later answer to it cannot be graded
    ;;; against a key nobody was shown.
    false -> s(3);
    false -> s(11);
    lp_undo_start(item);
    ;;; In the phase the question was ASKED in, and only when the answer
    ;;; is to the question in flight -- a client answering something else
    ;;; is learning, whatever the last question happened to be.
    lvars aphase = if asked then s(10) else "learn" endif;
    lp_record_phase(aphase, item, ach, 1, outcome, used);
    lp_undo_stop();
    lp_answered(item);
    ;;; A rung finished by this answer moves the student now, and the
    ;;; reply says so -- the rule lives in the engine so both doors
    ;;; behave the same way, exactly as the hear interleave does.
    lvars moved = lp_advance();
    ;;; The round's own count, and the question out of its queue.
    lvars rnd = false;
    if inround then
        lp_round_note(s(15), item, if late then "late" else outcome endif, used);
        s(15) -> rnd;
        false -> s(16);
    endif;
    lp_q_out(s);
    lp_save();
    lvars said = lp_count_said(item, shape, answer, options, prompt);
    jsonrpc_obj([% 'item', lp_jkey(item),
                   ;;; A round's question says how the round stands, and
                   ;;; the last one carries the summary.
                   if rnd then
                       'late', late,
                       'limit_ms', if dline then dline(1) else json_null endif,
                       'delay_credit_ms', credit,
                       'round', lp_round_json(rnd)
                   endif,
                   'correct', correct,
                   ;;; correct stays a plain boolean for a client that
                   ;;; only wants to know whether to move on; outcome is
                   ;;; what the belief was actually moved by.
                   'outcome', lp_jkey(outcome),
                   'recorded', true,
                   'reply', if correct then lp_line('praise')
                            elseif late then
                                if lp_line('timeup') = '' then 'Time.'
                                else lp_line('timeup') endif
                            elseif outcome == "skip" then lp_line('skip')
                            elseif other then lp_line('almost')
                            else lp_line('wrong') endif,
                   ;;; The canonical spelling only.  A client does not
                   ;;; need the whole accepted set, and showing it would
                   ;;; tell a learner that gakko would have done.
                   ;;;
                   ;;; For a question answered by NUMBER this is the
                   ;;; option itself and not the number: `expected: "2"`
                   ;;; is not something a client can show a learner, and
                   ;;; for a confusion pair the word IS the lesson.
                   'expected', if correct then json_null
                               elseif (shape == "pick" or shape == "listen_pick")
                               and strnumber(hd(answer))
                               and strnumber(hd(answer)) <= length(options)
                               then lp_jkey(options(strnumber(hd(answer))))
                               else lp_jkey(hd(answer)) endif,
                   ;;; What to say aloud now, for an item with no recording
                   ;;; of its own: a counter is never said alone, and what
                   ;;; was asked is a number with it -- さんぷん, or the day
                   ;;; a date sum came to.  null for everything else, which
                   ;;; has audio.text.
                   'say', said or json_null,
                   ;;; a phrase as it is usually written, with its kanji
                   'written', lp_writtens(item) or json_null,
                   ;;; why that wording fits, for a question of politeness
                   'why', lp_manner_whys(item) or json_null,
                   if said then 'say_romaji', lp_count_romaji(said) or json_null endif,
                   'mistook_for', if other then lp_jkey(other) else json_null endif,
                   ;;; the katakana whose beats they counted, so a client
                   ;;; can show the two side by side
                   'level_passed', if moved then lp_jkey(moved) else json_null endif,
                   'counted_instead', if kslip then lp_jkey(kslip)
                                      else json_null endif,
                   'mistook_form', if other then lp_jkey(lp_any_form(other))
                                   else json_null endif,
                   'belief', lp_bel(item, lp_primary(item)),
                   'mastered', lp_mastered(item),
                   ;;; AND THE CHANNEL THIS ANSWER WAS ABOUT.  `belief`
                   ;;; is the gate channel's, which answers "is this item
                   ;;; known" -- but a listening answer moved a different
                   ;;; number, and without this a client that asked by
                   ;;; ear could not show how the listening was going,
                   ;;; and nothing outside the server could tell that a
                   ;;; heard item had fallen out of mastery.
                   'channel', lp_jkey(ach),
                   'channel_belief', lp_bel(item, ach),
                   'latency_ms', used,
                   ;;; What the answer was FOR.  A practice answer moved
                   ;;; nothing, and a client should be able to say so
                   ;;; rather than show a belief that did not change as
                   ;;; though it had been earned or lost.
                   'phase', lp_jkey(aphase),
                   'latency_source', if timed then 'server' else 'client' endif,
                   'tier', 1 %]) -> res;
enddefine;

;;; ------------------------------------------------- phrases by scenario
;;; THE OTHER DOOR TO :phrases AND :attack (langpop.p, "phrases by
;;; scenario").  A round is ten phrases of one scenario, asked one way,
;;; unscored; with `limit_ms` it is the time attack.
;;;
;;;     langpop/phrases        the scenarios, and the numbers a round uses
;;;     langpop/phrases.start  choose scenario, direction and clock
;;;     langpop/phrases.next   the next question of the round
;;;     langpop/shown          "it is on the screen now" -- see below
;;;     langpop/answer         as ever; `action: "timeout"` gives up
;;;
;;; THE ROUND LIVES HERE, in slot 15, and not in the client, for the
;;; reason the answer does: which ten, in what order, how many were late
;;; and what the score was are all things a client could otherwise say
;;; whatever it liked about.
;;;
;;;     {scenario say limit_ms todo size right late wrong skip
;;;      right_times missed questions}
;;;
;;; `questions` is false for phrases.  In A NUMBERS ROUND it is the
;;; questions still to ask (lp_count_round), beside `todo`: the same few
;;; counters come round again with a different number each time, so the
;;; item alone does not say what to ask.
;;;
;;; THE DEADLINE, AND WHAT IS TAKEN OFF IT.  A phone is not a terminal:
;;; the question takes time to arrive and to be drawn, and the answer
;;; takes time to come back.  Timed from our send to our receive, a
;;; student on a slow connection has less time than one on a fast one --
;;; at four seconds a phrase, half a second of network is an eighth of
;;; the test.  But the fix cannot be the client's own stopwatch, which
;;; is a claim (lp_m_next says why).
;;;
;;; So the client says WHEN, and we do the measuring.  The moment the
;;; question is on the screen it calls langpop/shown; the time from our
;;; send to that arriving is one whole round trip plus the drawing, and
;;; it is taken off the answer's time.  The answer's own trip back is
;;; the one the acknowledgement already made, so what is left is the
;;; time the student had the question in front of them.
;;;
;;; A client that sat on the acknowledgement would be buying thinking
;;; time, so the credit is CAPPED (SHOWN_CAP_MS): ordinary delays are
;;; under it, and a padded one gains at most that.  It is given once
;;; per question, and a client that never sends it is timed from the
;;; send, as every other question is.
lconstant SHOWN_CAP_MS = 1500;

define lp_round_note(r, item, outcome, ms);
    lvars r, item, outcome, ms, q = false;
    if r(12) and r(12) /== [] then hd(r(12)) -> q; tl(r(12)) -> r(12) endif;
    if r(4) /== [] and hd(r(4)) == item then tl(r(4)) -> r(4) endif;
    if outcome == "right" then r(6) + 1 -> r(6); r(10) <> [^ms] -> r(10)
    elseif outcome == "late" then r(7) + 1 -> r(7)
    elseif outcome == "skip" then r(9) + 1 -> r(9)
    else r(8) + 1 -> r(8) endif;
    unless outcome == "right" then r(11) <> [% q or item %] -> r(11) endunless;
enddefine;

;;; A number missed: what was shown (null when it was heard), what it
;;; is, and how it is said, in kana and romaji.
define lp_numbers_missed(q) -> o;
    lvars q, o, (item, ch, shape, prompt, answer, options) = explode(q),
          said = lp_count_said(item, shape, answer, options, prompt);
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'cue', if shape == "type" then prompt else json_null endif,
                   'text', if shape == "pick" then prompt else hd(answer) endif,
                   'gloss', said or '',
                   'romaji', lp_count_romaji(said) or json_null %]) -> o;
enddefine;

define lp_round_json(r) -> o;
    lvars r, o, asked = r(6) + r(7) + r(8) + r(9), done = r(4) == [],
          l = syssort(r(10), nonop <), i, lo, hi;
    lp_phrase_defaults() -> (, , lo, hi);
    jsonrpc_obj([% 'scenario', if r(1) then lp_jkey(r(1)) else json_null endif,
                   'numbers', r(12) and r(2) /== "manner",
                   'direction', if r(12) then lp_jkey(r(2))
                                elseif r(2) == "reply" then 'reply'
                                elseif r(2) then 'say' else 'understand' endif,
                   'limit_ms', r(3) or json_null,
                   'size', r(5),
                   'asked', asked,
                   'right', r(6), 'late', r(7), 'wrong', r(8), 'skipped', r(9),
                   'done', done,
                   ;;; The rest is the summary, and waits for the end.
                   if done then
                       'quickest_ms', if l == [] then json_null else hd(l) endif,
                       'median_ms', if l == [] then json_null
                                    else l((length(l) + 1) div 2) endif,
                       'missed', lp_vec([% for i in r(11) do
                           if isvector(i) then lp_numbers_missed(i); nextloop endif;
                           jsonrpc_obj([% 'item', lp_jkey(i),
                                          ;;; What it was the answer to,
                                          ;;; in a reply round.
                                          'cue', if r(2) == "reply" and lp_cues(i) /== []
                                                 then lp_jkey(lp_any_form(hd(lp_cues(i))))
                                                 else json_null endif,
                                          'text', lp_jkey(lp_any_form(i)),
                                          'written', lp_writtens(i) or json_null,
                                          'gloss', lp_jkey(lp_gloss_of(i,
                                              if lp_ilang(i) == "ja" then "en"
                                              else "ja" endif) or '') %])
                           endfor %]),
                       ;;; What the TUI says after a clean round: two
                       ;;; seconds less, down to the floor.
                       'suggest_limit_ms',
                           if r(3) and r(11) == [] and r(3) > 3000
                           then max(lo * 1000, r(3) - 2000) else json_null endif
                   endif %]) -> o;
enddefine;

define lp_m_phrases(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), st, size, secs, lo, hi;
    returnif(lp_is_err(s))(s -> res);
    lp_phrase_defaults() -> (size, secs, lo, hi);
    jsonrpc_obj([% 'language', lp_jkey(lp_lang),
                   'scenarios', lp_vec([% for st in lp_phrase_situations() do
                       jsonrpc_obj([% 'name', lp_jkey(st),
                                      ;;; `travel` or `business`
                                      'goal', lp_jkey(lp_situation_goal(st)),
                                      'phrases', length(lp_phrase_items(st)),
                                      ;;; How many of them a `reply`
                                      ;;; round can ask: nought is a
                                      ;;; scenario with no exchanges.
                                      'replies', lp_phrase_replies(st) %])
                       endfor,
                       ;;; Questions of politeness: asked one way only,
                       ;;; whatever direction the round is given.
                       for st in lp_manner_sets() do
                           jsonrpc_obj([% 'name', lp_jkey(st),
                                          'goal', lp_jkey(lp_situation_goal(st)),
                                          'kind', 'manner',
                                          'phrases', lp_manner_size(st),
                                          'replies', 0 %])
                       endfor %]),
                   'phrases', length(lp_phrase_items(false)),
                   'replies', lp_phrase_replies(false),
                   'round_size', size,
                   'default_direction', if lp_lang == "en" then 'say'
                                        else 'understand' endif,
                   'default_limit_ms', secs * 1000,
                   'min_limit_ms', lo * 1000,
                   'max_limit_ms', hi * 1000,
                   'round', if s(15) then lp_round_json(s(15)) else json_null endif %])
        -> res;
enddefine;

define lp_m_phrases_start(msg) -> res;
    lvars msg, res, s = lp_need_session(msg),
          sit = lp_param(msg, 'scenario'), dir = lp_param(msg, 'direction'),
          limit = lp_param(msg, 'limit_ms'), say, items, size, secs, lo, hi;
    returnif(lp_is_err(s))(s -> res);
    lp_phrase_defaults() -> (size, secs, lo, hi);
    if sit == json_null or sit = '' then false -> sit endif;
    if sit then
        consword(lp_lower(sit sys_>< '')) -> sit;
        ;;; Refused by name and not widened to "all" -- as the TUI does.
        unless member(sit, lp_phrase_situations()) or member(sit, lp_manner_sets()) then
            lp_err(LP_E_PARAMS, 'phrases.start: no scenario "' <> (sit sys_>< '')
                   <> '" for ' <> (lp_lang sys_>< '')) -> res;
            return;
        endunless;
    endif;
    if dir == json_null or dir == false then
        lp_lang == "en" -> say;
    elseif dir = 'say' then true -> say
    elseif dir = 'understand' then false -> say
    elseif dir = 'reply' then "reply" -> say
    else
        lp_err(LP_E_PARAMS, 'phrases.start: direction is say, understand or reply') -> res;
        return;
    endif;
    if limit == json_null then false -> limit endif;
    if limit then
        unless isinteger(limit) and limit >= lo * 1000 and limit <= hi * 1000 then
            lp_err(LP_E_PARAMS, 'phrases.start: limit_ms from ' <> (lo * 1000 sys_>< '')
                   <> ' to ' <> (hi * 1000 sys_>< '') <> ', or none') -> res;
            return;
        endunless;
    endif;
    if sit and member(sit, lp_manner_sets()) then
        lvars qs = lp_manner_round(sit, size, lp_now_ms() mod 1000003), q;
        {% sit, "manner", limit, [% for q in qs do q(1) endfor %], length(qs),
           0, 0, 0, 0, [], [], qs %} -> s(15);
        false -> s(16);
        jsonrpc_obj([% 'round', lp_round_json(s(15)) %]) -> res;
        return;
    endif;
    ;;; In the round's own direction: whether a phrase can be asked
    ;;; depends on which way it is asked.
    dlocal lp_phrase_say = say;
    lp_phrase_pick(lp_phrase_items(sit), size) -> items;
    if items == [] then
        lp_err(LP_E_UNBUILT, if say == "reply"
                             then 'phrases.start: no replies to practise here'
                             else 'phrases.start: no phrases to practise here' endif) -> res;
        return;
    endif;
    {% sit, say, limit, items, length(items), 0, 0, 0, 0, [], [], false %} -> s(15);
    false -> s(16);
    jsonrpc_obj([% 'round', lp_round_json(s(15)) %]) -> res;
enddefine;

;;; ------------------------------------------------- numbers by topic
;;; Counting, prices, times and dates without the course: any level, no
;;; kana asked for first, nothing scored.
;;;
;;;     langpop/numbers        the topics, and how each can be asked
;;;     langpop/numbers.chart  a topic's chart, to study before a round
;;;     langpop/numbers.start  choose topic and direction: read or listen
;;;     langpop/phrases.next   the next question, as for any round
define lp_m_numbers(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), t, size;
    returnif(lp_is_err(s))(s -> res);
    lp_phrase_defaults() -> (size, , , );
    jsonrpc_obj([% 'round_size', size,
                   'topics', lp_vec([% if lp_lang == "ja" then
                       for t in lp_count_topics() do
                           jsonrpc_obj([% 'name', lp_jkey(t),
                                          'read', true,
                                          ;;; one recording is enough to ask
                                          'listen', lp_count_round(t, true, 1, 0) /== [] %])
                       endfor endif %]) %]) -> res;
enddefine;

;;; The topic asked for, or an error.
define lp_numbers_topic(msg, who) -> (topic, err);
    lvars msg, who, topic = lp_param(msg, 'topic'), err = false;
    if isstring(topic) then consword(lp_lower(topic)) -> topic endif;
    unless lp_lang == "ja" and member(topic, lp_count_topics()) then
        lp_err(LP_E_PARAMS, who <> ': no topic "' <> (topic sys_>< '')
               <> '" for ' <> (lp_lang sys_>< '')) -> err
    endunless;
enddefine;

define lp_m_numbers_chart(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), topic, err, g, w, path, why;
    returnif(lp_is_err(s))(s -> res);
    lp_numbers_topic(msg, 'numbers.chart') -> (topic, err);
    returnif(err)(err -> res);
    jsonrpc_obj([% 'topic', lp_jkey(topic),
        'groups', lp_vec([% for g in lp_count_chart(topic) do
            jsonrpc_obj([% 'name', lp_jkey(g(1)),
                'rows', lp_vec([% for w in g(2) do
                    lp_audio_path_of('count', w(2), "ja", "normal") -> (path, why);
                    jsonrpc_obj([% 'shown', w(1), 'kana', w(2),
                                   'romaji', lp_count_romaji(w(2)) or json_null,
                                   'changed', w(3),
                                   'audio', if why then json_null else path endif %])
                    endfor %]) %])
            endfor %]) %]) -> res;
enddefine;

define lp_m_numbers_start(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), topic, err,
          dir = lp_param(msg, 'direction'), qs, q, size;
    returnif(lp_is_err(s))(s -> res);
    lp_numbers_topic(msg, 'numbers.start') -> (topic, err);
    returnif(err)(err -> res);
    unless dir = 'read' or dir = 'listen' then
        lp_err(LP_E_PARAMS, 'numbers.start: direction is read or listen') -> res;
        return;
    endunless;
    lp_phrase_defaults() -> (size, , , );
    ;;; seeded by the clock: a round again is different numbers
    lp_count_round(topic, dir = 'listen', size, lp_now_ms() mod 1000003) -> qs;
    if qs == [] then
        lp_err(LP_E_UNBUILT, 'numbers.start: nothing recorded to listen to here') -> res;
        return;
    endif;
    {% topic, consword(dir), false, [% for q in qs do q(1) endfor %], length(qs),
       0, 0, 0, 0, [], [], qs %} -> s(15);
    false -> s(16);
    jsonrpc_obj([% 'round', lp_round_json(s(15)) %]) -> res;
enddefine;

define lp_m_phrases_next(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), r, item, ch = "read",
          shape, prompt, answer, options;
    returnif(lp_is_err(s))(s -> res);
    s(15) -> r;
    unless r then
        lp_err(LP_E_PARAMS, 'phrases.next: no round -- call langpop/phrases.start') -> res;
        return;
    endunless;
    ;;; A TIMED QUESTION WALKED AWAY FROM IS A LATE ONE.  Asking for the
    ;;; next without answering would otherwise be a way to see a question,
    ;;; think about it for as long as one liked, and never be charged.
    ;;; An untimed one is simply asked again: it is still at the front.
    if s(16) and r(4) /== [] and s(3) == hd(r(4)) then
        hd(r(4)) -> item;
        lp_record_phase("practice", item, "read", 1, "wrong", s(16)(1));
        lp_answered(item);
        lp_round_note(r, item, "late", s(16)(1));
        false -> s(3); false -> s(11); false -> s(16);
        lp_q_out(s);
        lp_save();
    endif;
    if r(4) == [] then
        jsonrpc_obj([% 'item', json_null, 'round', lp_round_json(r) %]) -> res;
        return;
    endif;
    hd(r(4)) -> item;
    dlocal lp_phrase_say = r(2);
    if r(12) then
        explode(hd(r(12))) -> (item, ch, shape, prompt, answer, options)
    else
        lp_question(item, "read") -> (shape, prompt, answer, options)
    endif;
    item -> s(3);
    lp_now_ms() -> s(4);
    ch -> s(9);
    "practice" -> s(10);
    {% shape, prompt, answer, options %} -> s(11);
    if r(3) then {% r(3), false %} else false endif -> s(16);
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'shape', lp_jkey(shape),
                   ;;; a number heard: the path goes in `audio`, as in next
                   'prompt', if ch == "hear" then json_null else lp_jkey(prompt) endif,
                   'audio', if ch == "hear" then prompt else json_null endif,
                   'channel', lp_jkey(ch),
                   'options', lp_vec([% lvars o; for o in options do lp_jkey(o) endfor %]),
                   if r(12) and lp_kind(item) == "counter" then
                       'options_romaji', lp_vec([% for o in options do
                           lp_count_romaji(o) or json_null endfor %])
                   endif,
                   'kind', lp_jkey(lp_kind(item)),
                   'task', lp_task_line(item, ch, shape, prompt) or json_null,
                   'phase', 'practice',
                   'limit_ms', r(3) or json_null,
                   ;;; Said, so a client need not guess whether to send
                   ;;; langpop/shown: only a question with a clock wants it.
                   'acknowledge', r(3) and true,
                   'round', lp_round_json(r) %]) -> res;
enddefine;

;;; "It is on the screen now."  See the comment at the head of this
;;; section for what the credit is and why it is capped.
define lp_m_shown(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), item = lp_param(msg, 'item'),
          took, credit;
    returnif(lp_is_err(s))(s -> res);
    unless item then
        lp_err(LP_E_PARAMS, 'shown: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    ;;; Not the question in flight, or one with no clock: nothing to
    ;;; credit, and not an error -- a client may acknowledge everything.
    unless s(3) == item and s(16) then
        jsonrpc_obj([% 'item', lp_jkey(item), 'accepted', false,
                       'delay_credit_ms', 0 %]) -> res;
        return;
    endunless;
    ;;; ONCE.  A second acknowledgement would move the start of the clock
    ;;; later, which is the thing the cap is there to bound.
    if s(16)(2) then
        jsonrpc_obj([% 'item', lp_jkey(item), 'accepted', false,
                       'delay_credit_ms', s(16)(2),
                       'limit_ms', s(16)(1) %]) -> res;
        return;
    endif;
    max(0, lp_now_ms() - s(4)) -> took;
    min(took, SHOWN_CAP_MS) -> credit;
    credit -> s(16)(2);
    jsonrpc_obj([% 'item', lp_jkey(item), 'accepted', true,
                   'delay_ms', took,
                   'delay_credit_ms', credit,
                   'capped', took > SHOWN_CAP_MS,
                   'limit_ms', s(16)(1) %]) -> res;
enddefine;

;;; The derivation, which is the thing a knowledge graph owes its user.
define lp_m_explain(msg) -> res;
    lvars msg, res, s = lp_need_session(msg),
          item = lp_param(msg, 'item'), answers, a, pres = [];
    returnif(lp_is_err(s))(s -> res);
    unless item then
        lp_err(LP_E_PARAMS, 'explain: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    unless lp_kind(item) then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res; return
    endunless;
    lp_ask(item, "why", 1) -> answers;
    [% for a in answers do
           jsonrpc_obj([% 'item', lp_jkey(prolog_full_deref(prolog_arg(1, a))),
                          'known', prolog_functor(a) == "known" %])
       endfor %] -> pres;
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'form', lp_jkey(lp_any_form(item)),
                   'kind', lp_jkey(lp_kind(item)),
                   'level', lp_jkey(lp_ilevel(item)),
                   'source', lp_term_str(lp_isrc(item)),
                   'gloss', lp_jstr(lp_gloss_of(item, "en")),
                   'channel', lp_jkey(lp_primary(item)),
                   'belief', lp_bel(item, lp_primary(item)),
                   'mastery_threshold', MASTERY,
                   'prerequisites', lp_vec(pres) %]) -> res;
enddefine;

define lp_m_consistency() -> o;
    lvars o, worked, elapsed, n, minutes, adv = lp_schedule_advice();
    lp_period_worked() -> (worked, elapsed);
    lp_period_sessions() -> (n, minutes);
    jsonrpc_obj([% 'days_worked', worked,
                   'days_elapsed', elapsed,
                   'sittings', n,
                   'minutes', minutes,
                   'advice', if adv then
                                 jsonrpc_obj([% 'shape', lp_jkey(adv(1)),
                                                'times', adv(2),
                                                'minutes', adv(3) %])
                             else json_null endif %]) -> o;
enddefine;

;;; THE LAST FOUR WEEKS, a mark a day -- :progress, down the line.
;;;
;;; Two things, because clients differ.  `text` is the lines the TUI
;;; prints, sparklines and all: a terminal client shows it as it is, and
;;; every client that does says the same thing about the same record.
;;; `days` is what the text was drawn from, oldest first, for a client
;;; with a screen that would rather draw its own: answers, how many were
;;; right, minutes at the keyboard, and the typical time of a right
;;; answer (null on a day with none).
define lp_m_progress(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), r,
          days;
    returnif(lp_is_err(s))(s -> res);
    lp_progress_days(lp_progress_span()) -> days;
    jsonrpc_obj([% 'text', lp_printed(lp_progress),
                   'span_days', lp_progress_span(),
                   'days', lp_vec([% for r in_vector days do
                       jsonrpc_obj([% 'answers', r(1), 'right', r(2),
                                      'minutes', r(3),
                                      'typical_ms', r(4) or json_null %])
                   endfor %]) %]) -> res;
enddefine;

define lp_m_status(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), e, c, th, ms, items, acc, fast, n,
          crits = [];
    returnif(lp_is_err(s))(s -> res);
    [% for e in lp_exits do
           nextunless(hd(e) == lp_lang and hd(tl(e)) == lp_level);
           hd(tl(tl(e))) -> c; hd(tl(tl(tl(e)))) -> th; hd(tl(tl(tl(tl(e))))) -> ms;
           if prolog_complexterm(c) and prolog_functor(c) == "vocabulary" then
               lvars vch = prolog_deref(prolog_arg(2, c));
               jsonrpc_obj([% 'criterion', lp_term_str(c),
                              'says', lp_crit_plain(c),
                              'kind', 'count',
                              'channel', lp_jkey(vch),
                              ;;; A client must be able to tell "zero so
                              ;;; far" from "nothing here can measure
                              ;;; this".  Without the flag it would show
                              ;;; a listening score of 0 of 800 and be
                              ;;; reporting the tool's limit as the
                              ;;; student's ability.
                              'verifiable', lp_verifiable(vch) and true,
                              'have', lp_count_mastered("word", vch),
                              'want', prolog_full_deref(prolog_arg(1, c)),
                              ;;; What the graph holds, which is not the
                              ;;; same as what the student is short of: a
                              ;;; client that showed 12/800 without this
                              ;;; would be reporting the curation's state
                              ;;; as the student's.
                              'in_graph', lp_count_items("word") %])
           elseif prolog_complexterm(c) and prolog_functor(c) == "kanji" then
               lvars kch = prolog_deref(prolog_arg(2, c));
               jsonrpc_obj([% 'criterion', lp_term_str(c),
                              'says', lp_crit_plain(c),
                              'kind', 'count',
                              'channel', lp_jkey(kch),
                              'verifiable', lp_verifiable(kch) and true,
                              'have', lp_count_mastered_kanji(kch),
                              'want', prolog_full_deref(prolog_arg(1, c)),
                              'in_graph', lp_count_items("kanji") %])
           elseif prolog_complexterm(c) and prolog_functor(c) == "coverage" then
               ;;; Percentage points of the corpus, both of them: what the
               ;;; mastered words carry, and what the rung wants.  `words`
               ;;; is how many words carry a frequency at all, so a client
               ;;; can say over what.  `measured` false when the content
               ;;; build did not import a frequency list -- nothing here
               ;;; can say how much real text a student reads then, and a
               ;;; 0 would say they read none of it.
               lvars caxis = prolog_deref(prolog_arg(1, c)), cfrac, cnw, cscale;
               lp_coverage(lp_cov_channel(caxis), false) -> (cfrac, cnw, cscale);
               jsonrpc_obj([% 'criterion', lp_term_str(c),
                              'says', lp_crit_plain(c),
                              'kind', 'coverage',
                              'channel', lp_jkey(lp_cov_channel(caxis)),
                              'measured', cscale and true,
                              'have', if cscale then round(cfrac * 100) else 0 endif,
                              'want', round(prolog_full_deref(prolog_arg(2, c)) * 100),
                              'words', if cscale then lp_freq_count() else 0 endif %])
           else
               lp_criterion_items(c) -> items;
               ;;; Reviews, this period -- see lp_measure_in.  `need` is
               ;;; the floor: a client that showed 100% over three
               ;;; reviews of a sixty-nine item set would be reporting
               ;;; a sample, not a skill.
               ;;; Each item once, by its latest review: `answers` is the
               ;;; number of ITEMS read that way, which is what `need`
               ;;; is a floor on.  See lp_measure_latest.
               lvars misses, mm;
               ;;; the limit this student is held to: see lp_goal_ms
               lp_goal_ms(ms) -> ms;
               lp_measure_latest(items, ms, lp_period_start)
                   -> (acc, fast, n, misses);
               lvars settled = lp_settled_count(items);
               ;;; Blended with the settled items -- see lp_blend.  Both
               ;;; counts stay in the reply, so a client can show what
               ;;; the percentage is made of.
               lp_blend(acc, fast, n, settled) -> (acc, fast);
               jsonrpc_obj([% 'criterion', lp_term_str(c),
                              'says', lp_crit_plain(c),
                              'kind', 'measured',
                              'accuracy', acc,
                              'within_latency', fast,
                              'answers', n,
                              'need', length(items),
                              ;;; Burned for good, and so counted
                              ;;; towards the floor rather than towards
                              ;;; the percentage -- see lp_settled_count
                              'settled', settled,
                              ;;; WHAT HOLDS IT, BY NAME: the items whose
                              ;;; latest review was slow or wrong.  A
                              ;;; percentage tells a student they are
                              ;;; slow and not at what.  `outcome` right
                              ;;; means right but over the time.
                              'to_work_on',
                              lp_vec([% for mm in misses do
                                  jsonrpc_obj([% 'item', lp_jkey(mm(1)),
                                                 'form', lp_jkey(lp_any_form(mm(1))),
                                                 'outcome', lp_jkey(mm(2)),
                                                 'latency_ms', mm(3) %])
                              endfor %]),
                              ;;; and the ones not yet shown this period
                              'not_reviewed',
                              max(0, length(items) - n - settled),
                              'threshold', th,
                              'latency_ms', ms %])
           endif;
       endfor %] -> crits;
    lvars lfin, lmet, lunmet, lexc;
    lp_level_state() -> (lfin, lmet, lunmet, lexc);
    jsonrpc_obj([% 'display_name', lp_display,
                   'language', lp_jkey(lp_lang),
                   'level', lp_jkey(lp_level),
                   'ready_count', length(lp_plan()),
                   ;;; Which period the student is in, and what it has
                   ;;; left: the scores reset with it, so a client that
                   ;;; shows a score has to be able to say over what.
                   'period', lp_period_n,
                   'period_started', lp_period_start or json_null,
                   'period_ends', if lp_period_start
                                  then lp_period_start + lp_period_span()
                                  else json_null endif,
                   'reviews_due', lp_review_count(),
                   ;;; And when the next one comes round, so a client
                   ;;; with nothing to ask can say "nothing today, two
                   ;;; more tomorrow" instead of sounding exhausted.
                   ;;; Zero means something is owed now; null means
                   ;;; nothing is on the ladder at all.
                   'next_review_in', lp_review_soonest() or json_null,
                   ;;; How the period has gone, and the schedule to offer
                   ;;; if it has gone badly.  Numbers, not a sentence: a
                   ;;; client says it in the language its student reads,
                   ;;; and `advice` is null whenever the student is
                   ;;; keeping up -- there is nothing to say then.
                   'consistency', lp_m_consistency(),
                   ;;; The verdict, and the reasons for it.  `excused`
                   ;;; is named rather than folded into `met`, because a
                   ;;; criterion nothing here can measure is the tool's
                   ;;; limit and a client should be able to say so.
                   'level_finished', lfin,
                   'met', lp_vec([% lvars q; for q in lmet do q endfor %]),
                   'unmet', lp_vec([% lvars q; for q in lunmet do q endfor %]),
                   'excused', lp_vec([% lvars q; for q in lexc do q endfor %]),
                   ;;; What the student is learning for, and which of
                   ;;; the excused are excused by THAT rather than by
                   ;;; the machine.  `goal_assumed` is true when nobody
                   ;;; has been asked: a client can ask.
                   'goal', lp_jkey(lp_goal()),
                   'goal_assumed', not(lp_goal_set_for()),
                   'outside_goal', lp_vec([% lvars q; for q in lp_goal_aside() do q endfor %]),
                   ;;; the same, in the words a learner reads, in order
                   'outside_goal_says', lp_vec([% lvars q; for q in lp_goal_aside() do lp_crit_plain(q) endfor %]),
                   ;;; the trip's or work's own list, which holds no
                   ;;; rung: null for any other goal
                   'phrases', if lp_goal() == "travel" or lp_goal() == "business" then
                                  jsonrpc_obj([% lvars pr, ph, pt;
                                      lp_phrase_counts() -> (pr, ph, pt);
                                      'read', pr, 'heard', ph, 'total', pt %])
                              else json_null endif,
                   'next_level', if lp_level_next() then lp_jkey(lp_level_next())
                                 else json_null endif,
                   'criteria', lp_vec(crits) %]) -> res;
enddefine;

;;; Work to do away from the keyboard.  The resource is a pointer with a
;;; date; no content from it ever passes through here.
define lp_m_assign(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), item, r, again, a = false;
    returnif(lp_is_err(s))(s -> res);
    ;;; The selector is lp_assign_pick in langpop.p, which the TUI uses
    ;;; too: this handler had its own copy of the loop and so its own
    ;;; copy of the bug -- the same item handed back for ever, and a row
    ;;; appended to lp_assigns on every call.
    lp_assign_pick() -> (item, r, again);
    unless item then
        jsonrpc_obj([% 'assignment_id', json_null,
                       'note', 'everything ready for you can be checked here' %])
            -> res;
        return;
    endunless;
    ;;; An outstanding assignment comes back as itself.  Nothing is
    ;;; appended and nothing is saved, because nothing changed.
    if again then
        again -> a;
    else
        {% length(lp_assigns) + 1, item, hd(r), lp_now_ms(), 'open' %} -> a;
        lp_assigns <> [^a] -> lp_assigns;
        lp_save();
    endif;
    jsonrpc_obj([% 'again', again and true or false,
                   'assignment_id', a(1),
                   'item', lp_jkey(a(2)),
                   'form', lp_jkey(lp_any_form(a(2))),
                   'gloss', lp_jstr(lp_gloss_of(a(2), "en")),
                   'resource', lp_jkey(hd(r)),
                   'resource_kind', lp_jkey(hd(tl(tl(r)))),
                   'url', lp_jkey(hd(tl(tl(tl(tl(r)))))),
                   'checked', lp_jkey(hd(tl(tl(tl(tl(tl(r))))))),
                   'say', lp_line('assign') %]) -> res;
enddefine;

;;; The tier is decided here, from the shape of what was reported -- a
;;; client cannot choose its own evidence tier, which is the only reason
;;; the tiers mean anything.
define lp_m_report(msg) -> res;
    lvars msg, res, s = lp_need_session(msg),
          id = lp_param(msg, 'assignment_id'),
          outcome = lp_param(msg, 'outcome'),
          a, c, got, tot, frac, tier, note;
    returnif(lp_is_err(s))(s -> res);
    unless isinteger(id) then
        lp_err(LP_E_PARAMS, 'report: assignment_id needed') -> res; return
    endunless;
    lp_find_assign(id) -> a;
    unless a then
        lp_err(LP_E_ASSIGNMENT, 'no such assignment') -> res; return
    endunless;
    unless outcome then 'ok' -> outcome endunless;
    locchar(`/`, 1, outcome) -> c;
    if c then
        strnumber(substring(1, c - 1, outcome)) -> got;
        strnumber(allbutfirst(c, outcome)) -> tot;
        unless got and tot and tot > 0 then
            lp_err(LP_E_PARAMS,
                   'report: outcome is "ok" or a score like 17/20') -> res; return
        endunless;
        (got * 1.0) / tot -> frac;
        2 -> tier;
        lp_record(a(2), lp_primary(a(2)), 2,
                  if frac >= 0.7 then "right" else "wrong" endif, 0);
        'a reported result carries an item to just below mastery; '
            <> 'the next check here settles it' -> note;
    elseif member(lp_norm(outcome sys_>< ''),
                  ['ok' 'done' 'yes' 'finished' 'complete']) then
        false -> frac; 3 -> tier;
        lp_record(a(2), lp_primary(a(2)), 3, "right", 0);
        'compliance alone cannot reach mastery -- report a result, '
            <> 'or let the tutor check you' -> note;
    else
        ;;; Anything else is refused rather than filed as compliance.  A
        ;;; client that sends "18 out of 20" without the slash means a
        ;;; RESULT, and recording it as "I did it" would throw the
        ;;; number away and cap the item at 0.50 without saying so.
        lp_err(LP_E_PARAMS,
               'report: outcome is a score like 17/20, or one of '
               <> 'ok/done/yes/finished/complete') -> res;
        return;
    endif;
    [% lvars e; for e in lp_assigns do
           if e(1) == id then {% e(1), e(2), e(3), e(4), 'reported' %} else e endif
       endfor %] -> lp_assigns;
    lp_save();
    jsonrpc_obj([% 'assignment_id', id,
                   'accepted', true,
                   'tier', tier,
                   'fraction', frac or json_null,
                   'item', lp_jkey(a(2)),
                   'belief', lp_bel(a(2), lp_primary(a(2))),
                   'mastered', lp_mastered(a(2)),
                   'note', note %]) -> res;
enddefine;

define lp_m_session_close(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), sid = lp_param(msg, 'session_id');
    returnif(lp_is_err(s))(s -> res);
    lp_save();
    ;;; Counted BEFORE the reset, which is the whole of what it reports:
    ;;; questions the student put off and the session ended before it
    ;;; could come back to.
    lvars owed = length(lp_pending);
    ;;; The queue dies with the session, by definition -- and so does the
    ;;; count of how often each item was put off.
    lp_queue_reset();
    false -> lp_sessions(consword(sid sys_>< ''));
    jsonrpc_obj([% 'saved', true,
                   'put_off_unanswered', owed,
                   'signoff', lp_line('signoff'),
                   'answers_recorded', length(lp_journal) %]) -> res;
enddefine;

define lp_m_card_render(msg) -> res;
    lvars msg, res, item = lp_param(msg, 'item'),
          style = lp_param(msg, 'style'), path, w, h, why;
    unless item then
        lp_err(LP_E_PARAMS, 'card.render: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    consword(if style then style sys_>< '' else 'word' endif) -> style;

    ;;; No session.  A card is a picture of the GRAPH -- nothing on it
    ;;; depends on who is looking, and nothing about it is recorded -- so
    ;;; requiring a session would be a privilege check protecting nothing.
    lp_card_render(item, style) -> (path, w, h, why);

    if why = 'no_such_item' then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res
    elseif why = 'no_written_form' then
        lp_err(LP_E_ITEM, 'nothing to draw: ' <> (item sys_>< '')
                          <> ' has no written form') -> res
    elseif why = 'no_such_style' then
        lp_err(LP_E_PARAMS, 'no such style: ' <> (style sys_>< '')
                            <> ' (word, stroke, sentence)') -> res
    elseif why = 'style_not_built' then
        lp_err(LP_E_UNBUILT, 'style not built yet: ' <> (style sys_>< '')
                             <> ' needs the graphics path') -> res
    elseif why then
        lp_err(LP_E_PARAMS, 'card.render: ' <> why) -> res
    else
        ;;; The path is on the SERVER's filesystem.  A client sharing it
        ;;; can open the file; one that does not has to ask for the bytes,
        ;;; which this method deliberately does not send -- a card is a
        ;;; file on disk, cached by item, and sending it down a JSON-RPC
        ;;; line would make every call pay for it.
        jsonrpc_obj([% 'item', lp_jkey(item), 'style', lp_jkey(style),
                       'path', path, 'width', w, 'height', h,
                       'format', 'svg' %]) -> res
    endif;
enddefine;

;;; ------------------------------------------------------------ dispatch

;;; --------------------------------------------------------- placement
;;; The descent, over the wire.  Deliberately not a stateful test: there
;;; is no placement session, no cursor and nothing to resume, because
;;; lp_place_next is a pure function of the beliefs already recorded.  A
;;; client asks what to ask, answers it through the ordinary
;;; langpop/answer, and asks again -- so a dropped connection costs the
;;; one question in flight and nothing else.
;;;
;;; One question at a time, for the same reason the TUI does it: a
;;; second freeze has to end that axis immediately, and a client handed
;;; a whole batch would keep asking past it.
;;;
;;; action:later needs no special case here, although the TUI refuses it
;;; during a placement.  Nothing is recorded, and this is a function of
;;; the record, so the same question simply comes back -- and lp_can_later
;;; refuses the third attempt, so it cannot be used to stall a descent.
define lp_m_place_next(msg) -> res;
    lvars msg, res, s = lp_need_session(msg),
          axis, level, items, item, shape, prompt, answer, options;
    returnif(lp_is_err(s))(s -> res);
    lp_place_next() -> (axis, level, items);
    unless axis and items /== [] then
        ;;; The verdict is APPLIED here, as lp_place_show applies it in
        ;;; the terminal: a client that sat the interview and then had to
        ;;; know to set the level itself was a placement that placed
        ;;; nobody.  Only where something was asked -- a client that
        ;;; calls this cold has not been placed, it has been greeted.
        lvars took = 0, lv = lp_place_level();
        if lv and lp_journal /== [] then
            lp_place_credit() -> took;
            lv -> lp_level;
            lp_save();
        endif;
        jsonrpc_obj([% 'done', true,
                       'level', lp_jkey(lv or lp_level),
                       'credited', took %]) -> res;
        return;
    endunless;
    hd(items) -> item;
    lp_question(item, lp_primary(item)) -> (shape, prompt, answer, options);
    ;;; the clock is ours, exactly as in langpop/next -- the speed half
    ;;; of a pre-school criterion is worth nothing if a client can send
    ;;; latency_ms: 1
    item -> s(3);
    lp_now_ms() -> s(4);
    jsonrpc_obj([% 'done', false,
                   'axis', axis(1),
                   'level', lp_jkey(level),
                   'item', lp_jkey(item),
                   'shape', lp_jkey(shape),
                   'prompt', lp_jkey(prompt),
                   'options', lp_vec([% lvars o;
                                        for o in options do lp_jkey(o) endfor %]),
                   'kind', lp_jkey(lp_kind(item)) %]) -> res;
enddefine;

;;; Where the student stands on each axis.  Read-only, and callable at
;;; any point -- halfway through a placement it reports what is settled
;;; so far, which is what a client showing progress wants.
define lp_m_place_report(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), r;
    returnif(lp_is_err(s))(s -> res);
    jsonrpc_obj([% 'axes', lp_vec([% for r in lp_place_report() do
                       jsonrpc_obj([% 'axis', r(1),
                                      'placed', if r(2) then lp_jkey(r(2))
                                                else json_null endif,
                                      ;;; why there is no placement, which
                                      ;;; is three different things: not
                                      ;;; passed, not reached, or nothing
                                      ;;; askable at all
                                      'why', lp_jkey(r(3)) %]);
                   endfor %]),
                   'level', lp_jkey(lp_place_level() or lp_level) %]) -> res;
enddefine;

;;; --------------------------------------------------------------- aids
;;; Read, and switch.  A client that offers "I typed it wrong" and a skip
;;; button has to be able to offer the settings too, or the student can
;;; only refuse the help by not pressing the button -- which is not the
;;; same thing, because the point of switching one off is to stop having
;;; to decide each time.
;;;
;;; NAMES rather than a map of booleans, for the reason given in lp_save:
;;; an absent JSON field and a field set to false arrive here
;;; indistinguishable, so {"slip": false} could not be told from a client
;;; that simply did not mention slip.  {"off": ["slip"]} can.
;;; --------------------------------------------------------------- goal
;;; Read, and set.  The TUI asks a new student after their name; a
;;; client has its own onboarding, so here it is a method and the
;;; question is the client's to put.  `assumed` says nobody has answered.
define lp_m_goal(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), g = lp_param(msg, 'goal'), w;
    returnif(lp_is_err(s))(s -> res);
    if g then
        ;;; what a person types, as the TUI reads it: `travel`, `toeic`
        lp_goal_parse(g sys_>< '') -> w;
        unless w and lp_goal_set(w) then
            lp_err(LP_E_PARAMS, 'no such goal: ' <> (g sys_>< '')) -> res;
            return;
        endunless;
        lp_save();
    endif;
    jsonrpc_obj([% 'goal', lp_jkey(lp_goal()),
                   'assumed', not(lp_goal_set_for()),
                   'language', lp_jkey(lp_lang),
                   'goals', lp_vec([% for w in lp_goal_names() do
                       jsonrpc_obj([% 'name', lp_jkey(w),
                                      'for', lp_goal_why(w),
                                      'means', lp_goal_means(w) %])
                   endfor %]),
                   'changes_logged', length(lp_goal_log) %]) -> res;
enddefine;

define lp_m_aids(msg) -> res;
    lvars msg, res, s = lp_need_session(msg), a, i, pair, changed = [];
    returnif(lp_is_err(s))(s -> res);
    for pair in [% {% lp_param(msg, 'on'),  true  %},
                   {% lp_param(msg, 'off'), false %} %] do
        nextunless(pair(1) and isvector(pair(1)));
        for i from 1 to length(pair(1)) do
            consword(pair(1)(i) sys_>< '') -> a;
            unless lp_aid_set(a, pair(2)) then
                lp_err(LP_E_PARAMS, 'no such aid: ' <> (a sys_>< '')) -> res;
                return;
            endunless;
            changed <> [^a] -> changed;
        endfor;
    endfor;
    ;;; Saved immediately.  A switch that did not survive a crash would be
    ;;; the one setting a student had to remember to set again, and the
    ;;; log of changes is part of the record, not a session nicety.
    if changed /== [] then lp_save() endif;
    jsonrpc_obj([% 'aids', jsonrpc_obj([% for a in lp_aid_names() do
                                             a sys_>< '', lp_aid(a) endfor %]),
                   'changed', lp_vec([% for a in changed do lp_jkey(a) endfor %]),
                   'changes_logged', length(lp_aid_log),
                   'note', 'every change is logged with its time, so what was '
                           <> 'available at any answer stays recoverable' %]) -> res;
enddefine;

;;; -------------------------------------------------------------- sheets
;;; A page to print.  A chart is a picture of the GRAPH and needs no
;;; session, exactly like card.render; today's sheet is a picture of one
;;; student's session and needs one, because it is their answers on it.
;;; So the session is required conditionally, which is the only method
;;; here that does that -- and it is the right shape, since refusing a
;;; kana chart to someone who has not logged in would be a privilege
;;; check protecting a table anybody can buy on a poster.
define lp_m_sheet_render(msg) -> res;
    lvars msg, res, style = lp_param(msg, 'style'), s, path, why, who = false;
    unless style then
        lp_err(LP_E_PARAMS,
               'sheet.render: style needed '
               <> '(hiragana, katakana, youon, today, zine)')
            -> res;
        return;
    endunless;
    consword(style sys_>< '') -> style;
    ;;; The two that are a picture of one STUDENT rather than of the
    ;;; graph.  A chart needs no session; these do.
    if style == "today" or style == "zine" then
        lp_need_session(msg) -> s;
        returnif(lp_is_err(s))(s -> res);
        lp_user -> who;
    endif;
    lp_sheet_render(style, who) -> (path, why);
    if why = 'no_such_style' then
        lp_err(LP_E_PARAMS, 'no such sheet: ' <> (style sys_>< '')) -> res
    elseif why then
        lp_err(LP_E_PARAMS, 'sheet.render: ' <> why) -> res
    else
        ;;; The path, not the bytes -- the same bargain card.render makes.
        jsonrpc_obj([% 'style', lp_jkey(style),
                       'path', path,
                       'format', 'svg',
                       'page', 'A4',
                       ;;; the zine is the one landscape sheet, and a
                       ;;; client that printed it portrait would get a
                       ;;; booklet nobody can fold
                       'orientation', if style == "zine" then 'landscape'
                                      else 'portrait' endif,
                       'pages', if style == "zine" then 8 else 1 endif,
                       ;;; printable is the whole point, so say so in the
                       ;;; units a print dialog uses
                       'width_mm', if style == "zine" then 297 else 210 endif,
                       'height_mm', if style == "zine" then 210 else 297 endif
                       %]) -> res
    endif;
enddefine;

;;; -------------------------------------------------------------- audit
;;; Which rungs of the ladder are hollow.  No session, for the same
;;; reason card.render needs none: this is a property of the GRAPH, not
;;; of anybody's progress, and requiring a session would be a privilege
;;; check protecting nothing.
;;;
;;; A client that draws a ladder wants this. Showing a student
;;; `kanji(2230)` as a goal they are 0.05% of the way to, when the graph
;;; holds 103 kanji, reports the tool's emptiness as the student's
;;; failure -- the same mistake `"verifiable": false` exists to prevent
;;; on langpop/status.
define lp_m_audit(msg) -> res;
    lvars msg, res, r, lang = lp_param(msg, 'language'), rows;
    if lang then consword(lang sys_>< '') -> lang endif;
    lp_audit() -> rows;
    jsonrpc_obj([% 'rungs',
        ;;; Whether each rung can be left, from the same rows.  `verdict`
        ;;; is the worst blocker on it, as --audit's second table.
        lp_vec([% for r in lp_audit_rungs_of(rows) do
            nextif(lang and r(1) /== lang);
            jsonrpc_obj([% 'language', lp_jkey(r(1)),
                           'level', lp_jkey(r(2)),
                           'criteria', r(3),
                           'verdict', lp_jkey(r(4)) %]);
        endfor %]),
        'criteria',
        lp_vec([% for r in rows do
            nextif(lang and r(1) /== lang);
            jsonrpc_obj([% 'language', lp_jkey(r(1)),
                           'level', lp_jkey(r(2)),
                           'criterion', lp_term_str(r(3)),
                           'verdict', lp_jkey(r(4)),
                           'in_graph', r(5),
                           'askable', r(6),
                           ;;; null, not 0: a criterion that is not a
                           ;;; count has no target, and a 0 there would
                           ;;; read as one that wants nothing.
                           'wanted', if r(7) then r(7) else json_null endif,
                           'short_by', if r(4) == "short" or r(4) == "unrendered"
                                       then r(7) - r(6)
                                       else json_null endif,
                           ;;; items of an item-set criterion nothing can ask
                           'silent', r(8) %]);
        endfor %]) %]) -> res;
enddefine;

;;; ---------------------------------------------------------- audio.fetch
;;; THE SOUND ITSELF, for a client that does not share the disk.
;;;
;;; audio.say hands back a path, and its header defends that well: a wav
;;; down a JSON-RPC line makes every caller pay for it in base64.  The
;;; argument holds for a caller on this machine and collapses for one in
;;; a browser, where a path names nothing and bytes are not the expensive
;;; option but the only one.  So both exist and the CLIENT chooses, which
;;; is the same principle as `capabilities`: the server does not guess
;;; which door a program on the other end of a socket can walk through.
;;;
;;; And this is the whole portable path for the `hear` channel.  It
;;; cannot be replaced by handing over the text for the client to speak,
;;; however many platform voices there are: a listening question asks
;;; what did you hear, so its stimulus IS its answer, and `listen_pick`
;;; is no better -- lp_pair_question sends both words as options and the
;;; position of the right one as the answer, so naming which to say names
;;; which position is right.  Sound, not text.  See section 6.6 of
;;; docs/langpop-audio.md.
;;;
;;; Everything about WHICH sound is audio.say's, called straight through,
;;; so the two cannot disagree about rates, caching or what a missing
;;; voice means.  This method adds exactly one thing: the bytes.
;;; Defined further down; declared so the compiler has nothing to say.
vars procedure lp_m_audio_say;

define lp_m_audio_fetch(msg) -> res;
    lvars msg, res, item, path, raw, b64;
    lp_m_audio_say(msg) -> res;
    ;;; Every error audio.say can give is this method's error too, and
    ;;; `generated: false` -- a cached_only call with nothing cached -- is
    ;;; not an error and has nothing to send.
    returnif(lp_is_err(res));
    returnunless(res('generated'));
    res('path') -> path;
    lp_read_bytes(path) -> raw;
    unless raw then
        lp_err(LP_E_UNBUILT, 'audio.fetch: the file went away: ' <> path) -> res;
        return;
    endunless;
    ;;; A WORD IS A FEW TENS OF KILOBYTES and the cap is not about them.
    ;;; It is about this being the one method whose reply size is set by
    ;;; a file rather than by the graph: a pattern, a sentence or a voice
    ;;; configured to render something long would put a megabyte on one
    ;;; line, and a line-framed protocol makes every reader hold the
    ;;; whole of it.  Four thirds of the file, because that is what
    ;;; base64 costs.
    if datalength(raw) > AUDIO_FETCH_MAX then
        lp_err(LP_E_TOO_BIG,
               'audio.fetch: ' <> (datalength(raw) sys_>< '')
               <> ' bytes is over the ' <> (AUDIO_FETCH_MAX sys_>< '')
               <> ' this method will send; use audio.say and the path')
            -> res;
        return;
    endif;
    lp_base64(raw) -> b64;
    ;;; Added to what audio.say said, not replacing it: a client that
    ;;; fetched the bytes still wants the voice, the model, the rate and
    ;;; timing_sensitive, and they mean the same here as there.
    'base64' -> res('encoding');
    datalength(raw) -> res('bytes');
    b64 -> res('data');
    ;;; AND THE PATH IS WITHDRAWN, deliberately.  It names a file on a
    ;;; machine this caller is not on, so leaving it in invites a client
    ;;; to try it -- and a client that could have used it would have
    ;;; called audio.say.  `false` and not a removal, because a false
    ;;; member and a missing member are different statements and this one
    ;;; is a statement: there is no path for you.  (That distinction only
    ;;; works at all because jsonrpc_obj was fixed to put false on the
    ;;; wire; see docs/bugs/jsonrpc-obj-drops-false.md in the Poplog
    ;;; tree, which was found from this very server.)
    false -> res('path');
enddefine;

;;; ---------------------------------------------------------- image.fetch
;;; THE PHOTOGRAPH ITSELF, and there is no image.say beside it.
;;;
;;; That asymmetry with audio is the architecture, not an omission.
;;; audio.say exists because a wav is RENDERED -- there is a command to
;;; run, a rate to choose and a cache that may or may not hold it, so a
;;; caller on this machine has a real reason to want the path and skip
;;; the base64.  A photograph is none of that.  It is committed content
;;; sitting in the graph directory: forty seconds of generation and a
;;; human review that cannot be repeated on demand (see
;;; docs/langpop-photographs.md).  There is nothing to say about making
;;; one, so the only question a client can ask is "give it to me".
;;;
;;; The path is not offered for the same reason audio.fetch withdraws
;;; it: it names a file on a machine this caller is not on.  A local
;;; caller that wants the file already knows where the graph is.
define lp_m_image_fetch(msg) -> res;
    lvars msg, res, path, raw, b64;
    lvars item = lp_param(msg, 'item');
    unless item then
        lp_err(LP_E_PARAMS, 'image.fetch: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    unless lp_kind(item) then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res; return
    endunless;
    unless lp_kind(item) == "photo" then
        lp_err(LP_E_ITEM, 'image.fetch: not a photograph: '
                          <> (item sys_>< '')) -> res;
        return;
    endunless;
    lp_photo_file(item) -> path;
    unless path then
        lp_err(LP_E_UNBUILT, 'image.fetch: no file is recorded for '
                             <> (item sys_>< '')) -> res;
        return;
    endunless;
    lp_read_bytes(path) -> raw;
    unless raw then
        lp_err(LP_E_UNBUILT, 'image.fetch: the file is not on this disk: '
                             <> path) -> res;
        return;
    endunless;
    ;;; The same cap as audio.fetch and the same reason -- one line, held
    ;;; whole by every reader of it.  A 640px jpeg is around 100 KB, so
    ;;; nothing the pipeline produces comes near this; the cap is for the
    ;;; case the pipeline did not produce, a photograph added by hand at
    ;;; full resolution.  The very first image generated here was 2.2 MB
    ;;; and would have failed it, which is why resizing is a step in
    ;;; tools/mkphoto.py rather than advice in a README.
    if datalength(raw) > AUDIO_FETCH_MAX then
        lp_err(LP_E_TOO_BIG,
               'image.fetch: ' <> (datalength(raw) sys_>< '')
               <> ' bytes is over the ' <> (AUDIO_FETCH_MAX sys_>< '')
               <> ' this method will send') -> res;
        return;
    endif;
    lp_base64(raw) -> b64;
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'encoding', 'base64',
                   'bytes', datalength(raw),
                   'data', b64,
                   'media_type', 'image/jpeg',
                   'path', false %]) -> res;
enddefine;

;;; ----------------------------------------------------------- audio.text
;;; WHAT TO SAY, with nothing in it about who says it.  The
;;; platform-free half of audio.say: no voice, no command, no file, no
;;; cache and no rate -- just the text of the item as a mouth would say
;;; it, which is a property of the GRAPH and therefore the same answer on
;;; every machine there will ever be.
;;;
;;; This is the method a client that synthesises for itself calls.  A
;;; browser with SpeechSynthesisUtterance, an iOS app with
;;; AVSpeechSynthesizer, an Android app with TextToSpeech and a Windows
;;; app with the WinRT synthesiser all have a Japanese voice installed
;;; already; not one of them can run `say -v Kyoko -o %o`, and not one of
;;; them should have to be sent a wav to say a word it can say itself.
;;; Client-side synthesis is not the poor relation here -- it is the only
;;; option that covers all five platforms.
;;;
;;; `timing_sensitive` travels with the text, and on this method it is a
;;; warning with a job rather than a note.  These are the items whose
;;; rhythm IS the lesson -- きて against きって -- and a client's own
;;; voice is not the voice the mora scorer was calibrated against.  Say
;;; them by all means; do not measure them.
define lp_m_audio_text(msg) -> res;
    lvars msg, res, item = lp_param(msg, 'item'), text, why, sc;
    unless item then
        lp_err(LP_E_PARAMS, 'audio.text: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    unless lp_kind(item) then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res; return
    endunless;
    lp_audio_text(item) -> (text, why);
    ;;; The same two item errors audio.say gives, and NOT -32005: there
    ;;; is no voice in this answer to be missing, so `nothing to say`
    ;;; here means the graph has nothing, on this machine or any other.
    if why = 'no_spoken_form' then
        lp_err(LP_E_ITEM, 'nothing to say: ' <> (item sys_>< '')
                          <> ' has no spoken form') -> res; return
    elseif why = 'has_blank' then
        lp_err(LP_E_ITEM, 'nothing to say: ' <> (item sys_>< '')
                          <> ' is a pattern with a blank in it') -> res; return
    elseif why then
        lp_err(LP_E_UNBUILT, 'audio.text: ' <> why) -> res; return
    endif;
    lp_audio_script(item) -> sc;
    jsonrpc_obj([% 'item', lp_jkey(item),
                   'lang', (lp_ilang(item) sys_>< ''),
                   'text', text,
                   'script', lp_jkey(sc),
                   ;;; The mora count, for the client that will want to
                   ;;; show beats: it must be the number the ENGINE uses,
                   ;;; not one the client counted off the codepoints --
                   ;;; small kana do not get a beat and もって is three.
                   ;;; Only where it means something: a count over kanji
                   ;;; would be a number of characters wearing the name
                   ;;; of a number of beats.
                   'morae', if sc == "hiragana" or sc == "katakana"
                            then lp_morae(text) else json_null endif,
                   'timing_sensitive', lp_audio_timing(item) %]) -> res;
enddefine;

;;; ---------------------------------------------------------------- audio
;;; Stage 0 of docs/langpop-audio.md: the student hears a correct
;;; model of the item.  No verdict, no session, nothing recorded -- the
;;; sound of an item is a property of the GRAPH, like a card, so this
;;; method is as stateless as langpop/card.render and for the same reason.
;;;
;;; A PATH, NOT BYTES, again like card.render: the audio is a file on
;;; disk cached by item, and putting a wav down a JSON-RPC line would
;;; make every caller pay for it in base64.
;;;
;;; Synthesising is the DEFAULT, and the opt-out is a positive flag:
;;; `cached_only: true`.  It is not a `render: false`, because lp_param
;;; cannot tell a JSON false from an absent key -- both arrive as the
;;; Pop-11 false -- so a `render` parameter would read every client that
;;; omitted it as one that had switched rendering off.  The question path
;;; passes cached_only and so never waits on a model load.
define lp_m_audio_say(msg) -> res;
    lvars msg, res, item = lp_param(msg, 'item'),
          cached = lp_param(msg, 'cached_only'),
          rate = lp_param(msg, 'rate'),
          path, made, why, cfg, text, twhy;
    unless item then
        lp_err(LP_E_PARAMS, 'audio.say: item needed') -> res; return
    endunless;
    consword(item sys_>< '') -> item;
    unless lp_kind(item) then
        lp_err(LP_E_ITEM, 'no such item: ' <> (item sys_>< '')) -> res; return
    endunless;
    ;;; An absent rate is the server's own default, not an error: a client
    ;;; that does not care about rate should not have to name one.
    if rate then consword(rate sys_>< '') -> rate endif;

    if cached then lp_audio_path(item, rate) -> (path, why); false -> made;
    else lp_audio_make(item, rate) -> (path, made, why);
    endif;

    if why = 'no_spoken_form' then
        lp_err(LP_E_ITEM, 'nothing to say: ' <> (item sys_>< '')
                          <> ' has no spoken form') -> res
    elseif why = 'has_blank' then
        lp_err(LP_E_ITEM, 'nothing to say: ' <> (item sys_>< '')
                          <> ' is a pattern with a blank in it') -> res
    elseif why = 'no_voice' then
        lp_err(LP_E_UNBUILT, 'no voice for ' <> (lp_ilang(item) sys_>< '')
                             <> ': name one in ' <> lp_audio_conf_path()) -> res
    elseif why = 'voice_failed' then
        lp_err(LP_E_UNBUILT, 'the voice command wrote nothing') -> res
    elseif why = 'no_such_rate' then
        ;;; A params error and not -32005: the rate is a name the CLIENT
        ;;; chose, and the reply names the ones this voice has so the
        ;;; client can offer them rather than guess again.
        lp_err(LP_E_PARAMS, 'no such rate: ' <> (rate sys_>< '')
                            <> ' (this voice has: '
                            <> (lp_audio_rates(lp_ilang(item)) sys_>< '')
                            <> ')') -> res
    elseif why = 'not_generated' then
        ;;; Not an error: the caller asked what was cached and nothing is.
        jsonrpc_obj([% 'item', lp_jkey(item), 'generated', false,
                       'path', false %]) -> res
    elseif why then
        lp_err(LP_E_UNBUILT, 'audio.say: ' <> why) -> res
    else
        lp_voice(lp_ilang(item)) -> cfg;
        lp_audio_text(item) -> (text, twhy);
        jsonrpc_obj([% 'item', lp_jkey(item),
                       'lang', (lp_ilang(item) sys_>< ''),
                       'generated', true,
                       'rendered_now', made,
                       'path', path, 'format', 'wav',
                       'text', text,
                       'voice', cfg(2), 'model', cfg(3),
                       'rate', (lp_audio_rate_of(rate) sys_>< ''),
                       'rates', lp_vec([% lvars r;
                                          for r in lp_audio_rates(lp_ilang(item))
                                          do r sys_>< '' endfor %]),
                       ;;; Said, not enforced: length is contrastive in
                       ;;; this item, so a client offering a rate control
                       ;;; can warn that the RHYTHM is only trustworthy at
                       ;;; the normal rate.
                       'timing_sensitive', lp_audio_timing(item) %]) -> res
    endif;
enddefine;

lconstant METHODS = [
    ['langpop/recognise'     ^lp_m_recognise]
    ['langpop/register'      ^lp_m_register]
    ['langpop/session.open'  ^lp_m_session_open]
    ['langpop/session.close' ^lp_m_session_close]
    ['langpop/plan'          ^lp_m_plan]
    ['langpop/next'          ^lp_m_next]
    ['langpop/answer'        ^lp_m_answer]
    ['langpop/phrases'       ^lp_m_phrases]
    ['langpop/phrases.start' ^lp_m_phrases_start]
    ['langpop/phrases.next'  ^lp_m_phrases_next]
    ['langpop/numbers'       ^lp_m_numbers]
    ['langpop/numbers.chart' ^lp_m_numbers_chart]
    ['langpop/numbers.start' ^lp_m_numbers_start]
    ['langpop/shown'         ^lp_m_shown]
    ['langpop/explain'       ^lp_m_explain]
    ['langpop/status'        ^lp_m_status]
    ['langpop/progress'      ^lp_m_progress]
    ['langpop/aids'          ^lp_m_aids]
    ['langpop/goal'          ^lp_m_goal]
    ['langpop/audit'         ^lp_m_audit]
    ['langpop/placement.next'   ^lp_m_place_next]
    ['langpop/placement.report' ^lp_m_place_report]
    ['langpop/assign'        ^lp_m_assign]
    ['langpop/report'        ^lp_m_report]
    ['langpop/card.render'   ^lp_m_card_render]
    ['langpop/sheet.render'  ^lp_m_sheet_render]
    ['langpop/audio.text'    ^lp_m_audio_text]
    ['langpop/audio.fetch'   ^lp_m_audio_fetch]
    ['langpop/image.fetch'   ^lp_m_image_fetch]
    ['langpop/audio.say'     ^lp_m_audio_say]
];

define lp_method(name) -> p;
    lvars name, e, p = false;
    for e in METHODS do if hd(e) = name then hd(tl(e)) -> p; return endif endfor;
enddefine;

define lp_rpc_handle(conn, msg);
    lvars conn, msg, method, id, p;
    returnunless(msg and (isproperty(msg) or isjson_object(msg)));
    ;;; ONE CALLER'S CLAIM MUST NOT OUTLIVE THEIR CALL -- the same rule
    ;;; lp_lang_asked keeps, and for a sharper reason.  A session-bearing
    ;;; method restores the claim through lp_q_in; a stateless one
    ;;; (card.render, audio.say, audio.text, register) restores nothing,
    ;;; so without this line a browser's `I have no speaker` would still
    ;;; be installed when the next caller's request arrived and the
    ;;; terminal would stop being offered listening questions.
    false -> lp_client_caps;
    msg('method') -> method;
    msg('id') -> id;
    if method = 'langpop/methods' then
        jsonrpc_respond(conn, id,
            lp_vec([% lvars e; for e in METHODS do hd(e) endfor %]));
    elseif method = 'ping' then
        jsonrpc_respond(conn, id, 'pong');
    elseif lp_method(method) ->> p then
        lvars r = p(msg);
        if lp_is_err(r) then
            jsonrpc_error(conn, id, r('code'), r('message'))
        else
            jsonrpc_respond(conn, id, r)
        endif;
    elseif id then
        jsonrpc_error(conn, id, -32601, 'method not found: ' <> (method sys_>< ''));
    endif;
enddefine;

;;; --------------------------------------------------------------- main
define lp_server_main();
    lvars args = poparglist, a, port = false, listener, conn;
    find_dir() -> langpop_dir;
    until args == [] do
        hd(args) -> a;
        if a = '--port' then strnumber(hd(tl(args))) -> port; tl(tl(args)) -> args;
        elseif a = '--data' then hd(tl(args)) -> lp_home_dir; tl(tl(args)) -> args;
        ;;; A short day, for a run that lasts seconds -- see lp_day_ms.
        elseif a = '--day-ms' then
            strnumber(hd(tl(args))) -> lp_day_ms; tl(tl(args)) -> args;
        elseif a = '--stdio' then tl(args) -> args;
        else tl(args) -> args;
        endif;
    enduntil;
    lp_load();
    lp_index();
    if port then
        jsonrpc_listen(port) -> listener;
        printf('langpop: serving %p items on port %p\n',
               [% length(lp_items), port %]);
        sysflush(popdevout);
        repeat
            jsonrpc_accept(listener, "line") -> conn;
            jsonrpc_serve(conn, lp_rpc_handle);
            jsonrpc_close(conn);
        endrepeat;
    else
        jsonrpc_serve(jsonrpc_stdio("line"), lp_rpc_handle);
    endif;
enddefine;

unless isdefined("langpop_server_lib") then
    lp_server_main();
    ;;; AND STOP, for the reason langpop.p gives at the same place:
    ;;; returning here drops whoever is at the terminal into the
    ;;; Pop-11 top level, which compiles what they type next.
    sysexit();
endunless;
