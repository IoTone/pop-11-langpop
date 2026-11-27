% graph/en/ladder.pl -- the English ladder, as two axes.
%
% TOEIC has no syllabus to teach to, so the ladder is CEFR bands with
% their score ranges, and the scores are kept as TWO numbers plus a
% total.  Listening and Reading are each 5-495; the total is 10-990 and
% is derived from the sections, never set independently.
%
% PROVENANCE, carefully: the band ranges below come from the published
% CEFR/TOEIC correspondence tables.  Section FLOORS are a different
% claim -- a band needs a total AND a minimum in each section -- and only
% B2's floors have been verified here against the ETS mapping document.
% The other floors are deliberately absent rather than guessed: a floor
% invented by the engine would quietly fail a student who had passed.

ladder(en, 0, preschool).
ladder(en, 1, a1).
ladder(en, 2, a2).
ladder(en, 3, b1).
ladder(en, 4, b2).
ladder(en, 5, c1).

level_name(en, preschool, 'Pre-school', 'the sounds, and the katakana that lie').
level_name(en, a1, 'A1', 'TOEIC 120-225').
level_name(en, a2, 'A2', 'TOEIC 225-550').
level_name(en, b1, 'B1', 'TOEIC 550-785').
level_name(en, b2, 'B2', 'TOEIC 785-945 -- the usual hiring bar').
level_name(en, c1, 'C1', 'TOEIC 945-990').

% level_means(Lang, Level, Plain) -- what the rung is, said to a student
% who has never heard of CEFR.  Shown when placement names a level.
level_means(en, preschool, 'the sounds of English, and the katakana words that mislead').
level_means(en, a1, 'beginner English: the first 500 words, for family, food, the body and the house').
level_means(en, a2, 'elementary English: everyday words for work, travel, money and health').
level_means(en, b1, 'intermediate English: enough for most everyday situations').
level_means(en, b2, 'upper-intermediate English: the level most employers ask for').
level_means(en, c1, 'advanced English').

% criterion_means(Lang, Criterion, Plain) -- see graph/ja/ladder.pl.
criterion_means(en, sound_contrasts,     'hearing r from l, v from b, and the other pairs').
criterion_means(en, no_katakana_reading, 'English words that do not mean their katakana').
criterion_means(en, final_consonants,    'ending a word without an extra vowel').
criterion_means(en, written_confusions,  'telling apart words that sound alike').

% band(Lang, Level, TotalMin, TotalMax)
band(en, a1, 120, 225).
band(en, a2, 225, 550).
band(en, b1, 550, 785).
band(en, b2, 785, 945).
band(en, c1, 945, 990).

% floor(Lang, Level, Section, Minimum) -- only where verified.
floor(en, b2, listening, 400).
floor(en, b2, reading,   385).

% A band is reached only if every floor it declares is met.  Where no
% floor is on record the total alone decides, and the tutor says so.
reaches_band(Level, L, R) :-
    band(en, Level, Min, _), Total is L + R, Total >= Min,
    all_hold(floor(en, Level, listening, FL), L >= FL),
    all_hold(floor(en, Level, reading,   FR), R >= FR).

floors_known(Level) :- floor(en, Level, _, _).

exit(en, preschool, sound_contrasts,       0.90, 3000).
exit(en, preschool, no_katakana_reading,   0.85, 3000).
exit(en, preschool, final_consonants,      0.85, 3000).
% Added 2026-10-31.  The three criteria above were all the rung had, and
% two of them were unaskable without a voice: this level had nothing a
% student could finish on an ordinary laptop, which is a rung that
% cannot be left however well its student reads.  The written
% confusions are the same merges asked on paper, so the threshold is
% the reading one (0.85) and not hearing's 0.90 -- a choice on a page is
% an easier question than a sound in the air, and saying otherwise
% would make the easier criterion the harder one to pass.
exit(en, preschool, written_confusions,    0.85, 4000).

% --- Counts, by channel ---------------------------------------------------
% graph/ja/ladder.pl argues this at length and the argument is the same
% here, with one difference worth noting: this ladder was already built
% with the counterweight, since coverage(reading, _) and
% coverage(listening, _) below are not counts at all.  Only the one
% vocabulary criterion needed splitting.
%
% The 5000 at B2 is what a strong reader is usually reckoned to carry,
% and it is an estimate.  It sits beside a coverage criterion rather than
% replacing it, because coverage is the better measure and a count is
% what a learner will actually track -- stating both is how the ladder
% says that the number is a proxy.
;;; A1 declared NO exit criterion at all, so a student who reached it
;;; could never leave: :status had nothing to measure and the level was a
;;; room with no door.  The ladder went straight from pre-school's three
;;; criteria to A2's vocabulary.  500 is the usual reckoning for A1 and
;;; it is an estimate like the rest of them.
exit(en, a1, vocabulary(500, read),        0.80, 4500).
exit(en, a1, vocabulary(500, hear),        0.80, 4500).
exit(en, a2, vocabulary(1000, read),       0.80, 4000).
exit(en, a2, vocabulary(1000, hear),       0.80, 4000).

% B1 declared ONE criterion, coverage(reading, 0.95), and nothing
% measures coverage -- so B1 was a room with the same missing door A1
% had, differently disguised.  --audit reported the criterion as
% `unmeasured` and said nothing about the rung, because a rung is not a
% row in that table; lp_audit_rungs exists because of this.
%
% And the counts jumped 1000 to 5000 with nothing between, which is two
% CEFR bands of silence.  2500 reading and 2000 listening are the usual
% reckoning for B1 and are estimates like every other number on this
% ladder.
exit(en, b1, vocabulary(2500, read),       0.80, 3800).
exit(en, b1, vocabulary(2000, hear),       0.80, 3800).
exit(en, b1, coverage(reading, 0.95),      0.80, 4000).

exit(en, b2, vocabulary(5000, read),       0.80, 3500).
exit(en, b2, vocabulary(3000, hear),       0.80, 3500).
exit(en, b2, coverage(reading, 0.98),      0.80, 3500).
exit(en, b2, coverage(listening, 0.95),    0.80, 3500).

% C1 declared NOTHING.  The top rung needs an exit criterion as much as
% any other -- "what does it mean to have finished?" is the question a
% ladder exists to answer, and ja/n1 answers it.  This one did not, and
% check(graph) now refuses a rung without one so that the next level
% added cannot repeat it.
exit(en, c1, vocabulary(8000, read),       0.80, 3000).
exit(en, c1, vocabulary(6000, hear),       0.80, 3000).
exit(en, c1, coverage(listening, 0.98),    0.80, 3000).

provenance(band(en, _, _, _), cefr_toeic_correspondence).
provenance(floor(en, b2, _, _), ets(cefr_mapping)).
provenance(exit(en, _, coverage(_, _), _, _), nation(2006)).
provenance(exit(en, _, vocabulary(_, _), _, _), estimate(community)).
