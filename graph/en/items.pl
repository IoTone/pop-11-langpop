% graph/en/items.pl -- English pre-school, for a Japanese speaker.
%
% Two kinds of item, and the second kind is the unusual one.
%
% SOUNDS: the contrasts Japanese does not make.  A learner who cannot
% hear /r/ against /l/ does not have a vocabulary problem when they miss
% a listening question, and no amount of sticky notes fixes it.
%
% LOANWORD TRAPS: a Japanese speaker starts English with several thousand
% words already half-known, in katakana, and some of them are wrong.
% These are not vocabulary to learn -- they are vocabulary to UNLEARN,
% which is a different exercise and needs its own items.  The same
% katakana layer that makes reading easier is what makes listening and
% usage harder, and that asymmetry is the whole reason this level exists.

% --- Sound contrasts -----------------------------------------------------
item(Id, sound, en, preschool, own(contrast)) :- contrast(Id, _, _, _).
form(Id, ipa, Ipa) :- contrast(Id, Ipa, _, _).
gloss(Id, en, Gloss) :- contrast(Id, _, Gloss, _).
gloss(Id, ja, Ja) :- contrast(Id, _, _, Ja).

% contrast(Id, Ipa, GlossEn, GlossJa).
contrast(s_r_l,    '/r/ - /l/',   'right and light',          'ラ行では区別されない').
contrast(s_th_un,  '/th/',        'think, three',             'サ行で代用しがち').
contrast(s_th_v,   '/dh/',        'this, those',              'ザ行で代用しがち').
contrast(s_v_b,    '/v/ - /b/',   'vote and boat',            'バ行で代用しがち').
contrast(s_f_h,    '/f/ - /h/',   'food and hood',            'ハ行で代用しがち').
contrast(s_ae_uh,  '/ae/ - /uh/', 'cat and cut',              'どちらもアに聞こえる').
contrast(s_si_shi, '/si/ - /sh/', 'see and she',              'シの前では混ざる').
contrast(s_final,  'final C',     'need, not need-o',         '語末に母音を付けない').
contrast(s_cluster,'CCC-',        'street, splash',           '子音連続').
contrast(s_stress, 'stress',      'PREsent and preSENT',      '強勢の位置で意味が変わる').
contrast(s_schwa,  '/uh/',        'the weak vowel in about',  '弱母音').
contrast(s_rhythm, 'rhythm',      'stress-timed, not mora-timed', 'モーラ拍ではない').
% Added 2026-10-31 with the written confusions below, which needed a
% cause for `presents` against `presence`.  A word-final /ts/ is not a
% sound Japanese is short of -- ツ is ordinary -- but it is not a sound
% Japanese allows to CLOSE a word, so the cluster loses its stop and the
% plural, the possessive and the third person all go quiet with it.
contrast(s_ts,     '/ts/ - /s/',  'presents and presence',    '語末の ts と s').

requires(s_th_v,   s_th_un).
requires(s_cluster, s_final).
requires(s_ts,     s_final).
requires(s_rhythm, s_stress).
requires(s_schwa,  s_stress).

% --- Confusion pairs ------------------------------------------------------
% pair(Contrast, A, B): two real English words that this contrast keeps
% apart and that a Japanese speaker is liable to merge.  This is what
% makes a contrast ASKABLE: play one of them and ask which was said.
% Discrimination needs no microphone -- the answer is typed -- which is
% the same discovery the mora probe and the listening question both made.
%
% NOT "minimal pairs" in the strict phonemic sense, and the name says so.
% right/light differ in one phoneme; sport/support do not -- they differ
% by a whole schwa.  They are a pair HERE because the epenthesis a
% Japanese speaker brings to a consonant cluster turns the first into the
% second, which is the confusion the item exists to teach.  A relation
% called minimal_pair would have been a claim about English; this one is
% a claim about the learner, which is what the graph is for.
%
% Four contrasts have no pair and are deliberately absent: s_final
% (need against need-o is not two words), s_stress (PREsent and preSENT
% are one spelling, so a question offering both would be offering the
% same option twice), s_schwa and s_rhythm (properties of a whole
% utterance, not of a word).  --audit reports them as short rather than
% pretending, and that is the honest state until a different probe exists.
pair(s_r_l,    'right',   'light').
pair(s_r_l,    'pray',    'play').
pair(s_r_l,    'correct', 'collect').
pair(s_r_l,    'berry',   'belly').

pair(s_th_un,  'think',   'sink').
pair(s_th_un,  'thick',   'sick').
pair(s_th_un,  'path',    'pass').
pair(s_th_un,  'mouth',   'mouse').

pair(s_th_v,   'breathe', 'breeze').
pair(s_th_v,   'then',    'den').
pair(s_th_v,   'those',   'doze').

pair(s_v_b,    'vote',    'boat').
pair(s_v_b,    'van',     'ban').
pair(s_v_b,    'vest',    'best').
pair(s_v_b,    'very',    'berry').

pair(s_f_h,    'food',    'hood').
pair(s_f_h,    'fat',     'hat').
pair(s_f_h,    'fill',    'hill').
pair(s_f_h,    'fair',    'hair').

pair(s_ae_uh,  'cat',     'cut').
pair(s_ae_uh,  'bad',     'bud').
pair(s_ae_uh,  'hat',     'hut').
pair(s_ae_uh,  'match',   'much').

pair(s_si_shi, 'see',     'she').
pair(s_si_shi, 'sip',     'ship').
pair(s_si_shi, 'save',    'shave').
pair(s_si_shi, 'sell',    'shell').

% The epenthesis pairs: a vowel inserted into the cluster lands the
% learner on a different word that exists.
pair(s_cluster, 'sport',  'support').
pair(s_cluster, 'train',  'terrain').

pair(s_ts,      'presents', 'presence').

% --- Written confusions ---------------------------------------------------
% The same merge, met on paper.  A learner whose ears do not separate
% /r/ from /l/ does not separate `rice` from `lice` when writing either,
% and that half of the problem needs no microphone, no speaker and no
% audio cache: show what one of them means, offer both spellings, and
% the answer is typed.
%
% WHY THIS IS A SEPARATE ITEM AND NOT A CHANNEL OF THE CONTRAST.  A
% contrast is a fact about perception and is measured by playing a
% sound; a confusion is a fact about two words and is measured by
% showing a meaning.  Folding them together would have let a reading
% answer stand as evidence of hearing, which it is not -- so
% sound_contrasts goes on saying needs_audio on a machine with no voice,
% honestly, while written_confusions below can be finished today.
%
% The fourth argument is the cause, and it is one of the contrasts above
% wherever one explains it.  It is NOT a prerequisite edge: see the note
% on mix/4 in graph/schema.pl.
%
% The pairs are the ones a Japanese learner is actually caught by, and
% one of them is not a minimal pair at all: `sport`/`support` differ by
% a whole vowel, and they are a pair here because the epenthesis a
% Japanese speaker brings to a cluster turns the first into the second.
% Same argument as pair/3, one layer along.

% Guarded once, here, and every derivation below reads the guarded
% form.  mix/4 carries a mix(none, ...) clause so that a graph with no
% confusions in it answers instead of raising (graph/schema.pl says why),
% and the first version of this section derived an item from it: `none`
% became a confusion item with two empty forms, and written_confusions
% was measured over thirteen things of which one could never be asked.
mixed(Id, A, B, Why) :- mix(Id, A, B, Why), Id \== none.

item(Id, confusion, en, preschool, own(contrast)) :- mixed(Id, _, _, _).

% Both spellings are forms of the item, because the item IS the pair.
% Nothing reads form(_, latin, _) expecting exactly one, and a confusion
% with only its first word on record would render as half a card.
form(Id, latin, A) :- mixed(Id, A, _, _).
form(Id, latin, B) :- mixed(Id, _, B, _).

% And the item's gloss is the gloss of whatever makes the two merge, in
% both languages -- which is why `Why` is a contrast id and not prose.
gloss(Id, en, G) :- mixed(Id, _, _, W), contrast(W, _, G, _).
gloss(Id, ja, G) :- mixed(Id, _, _, W), contrast(W, _, _, G).
gloss(Id, en, G) :- mixed(Id, _, _, W), why_gloss(W, G, _).
gloss(Id, ja, G) :- mixed(Id, _, _, W), why_gloss(W, _, G).

% A cause that is not one of the sound contrasts, and the observation
% this section was built from: コーヒー and コピー are two ordinary
% Japanese words, fluently known and plainly different, while the
% English pair they stand for is one consonant apart in the middle.  The
% merge is in the katakana rather than in the phonology, which is why it
% is not filed under a contrast that would then be making a claim about
% English it cannot support.
why_gloss(katakana_near, 'two katakana words that sit next to each other',
                         'カタカナの形が近い二語').

% A confusion is asked through its pair as well, once there is a voice:
% the same two words, played instead of shown.  Derived rather than
% written twice, so a confusion added below is audible for free.
pair(Id, A, B) :- mixed(Id, A, B, _).

% mix(Id, A, B, Why).
mix(m_rice,     'rice',     'lice',     s_r_l).
mix(m_glass,    'glass',    'grass',    s_r_l).
mix(m_correct,  'correct',  'collect',  s_r_l).
mix(m_think,    'think',    'sink',     s_th_un).
mix(m_mouth,    'mouth',    'mouse',    s_th_un).
mix(m_vote,     'vote',     'boat',     s_v_b).
mix(m_fair,     'fair',     'hair',     s_f_h).
mix(m_cat,      'cat',      'cut',      s_ae_uh).
mix(m_sip,      'sip',      'ship',     s_si_shi).
mix(m_presents, 'presents', 'presence', s_ts).
mix(m_sport,    'sport',    'support',  s_cluster).
mix(m_coffee,   'coffee',   'copy',     katakana_near).

% sense(Id, Word, MeansEn, MeansJa) -- what each spelling means.  The
% Japanese is what the question SHOWS: a pre-school learner cannot be
% asked to read an English definition in order to prove they can read an
% English word, which would be testing the harder thing to measure the
% easier one.  The English is for the card, where both belong.
sense(m_rice,     'rice',     'the grain you eat',            '米').
sense(m_rice,     'lice',     'more than one louse',          'シラミ').
sense(m_glass,    'glass',    'what a window is made of',     'ガラス').
sense(m_glass,    'grass',    'what a lawn is made of',       '草').
sense(m_correct,  'correct',  'right, not wrong',             '正しい').
sense(m_correct,  'collect',  'gather things together',       '集める').
sense(m_think,    'think',    'use your mind',                '考える').
sense(m_think,    'sink',     'go down under water',          '沈む').
sense(m_mouth,    'mouth',    'you eat with it',              '口').
sense(m_mouth,    'mouse',    'a small grey animal',          'ネズミ').
sense(m_vote,     'vote',     'choose in an election',        '投票する').
sense(m_vote,     'boat',     'a small one, with oars',       'ボート').
sense(m_fair,     'fair',     'treating everyone the same',   '公平な').
sense(m_fair,     'hair',     'it grows on your head',        '髪').
sense(m_cat,      'cat',      'the animal that says meow',    '猫').
sense(m_cat,      'cut',      'divide it with a knife',       '切る').
sense(m_sip,      'sip',      'drink a very little',          '少しずつ飲む').
sense(m_sip,      'ship',     'a big one, that crosses seas', '大型船').
sense(m_presents, 'presents', 'gifts, more than one',         '贈り物（複数）').
sense(m_presents, 'presence', 'being there',                  '存在・出席').
sense(m_sport,    'sport',    'a game you play',              'スポーツ').
sense(m_sport,    'support',  'hold it up, or back someone',  '支える').
sense(m_coffee,   'coffee',   'the dark drink',               'コーヒー').
sense(m_coffee,   'copy',     'make another one the same',    'コピー').

% --- Loanword traps ------------------------------------------------------
% The ja gloss is JAPANESE.  It used to hold "what the katakana means",
% in English -- 'apartment building' filed under ja -- which made
% gloss/3 say something it does not mean: schema.pl defines it as what
% an item means IN A NAMED LANGUAGE.  Nothing read it that way until the
% card renderer started showing a learner the gloss in their own
% language, and then the card for `mansion` proudly displayed the very
% meaning the item exists to unteach.
%
% So the contrast now lives in the English gloss, which is where a
% contrast belongs, and the Japanese slot holds Japanese.
item(Id, word, en, preschool, own(loanword_trap)) :- trap(Id, _, _, _, _).
form(Id, latin, English) :- trap(Id, English, _, _, _).
form(Id, katakana, Kata) :- trap(Id, _, Kata, _, _).
gloss(Id, en, Means) :- trap(Id, _, _, Means, _).
gloss(Id, ja, Ja) :- trap(Id, _, _, _, Ja).

% trap(Id, EnglishToUse, Katakana, WhatItMeansAndWhatTheKatakanaDoesNot, Japanese).
trap(t_mansion,  'mansion',   'マンション',
     'a very large house -- the katakana means an apartment building', '大邸宅').
trap(t_service,  'service',   'サービス',
     'work done for a customer -- the katakana means free of charge',  '客への奉仕').
trap(t_arbeit,   'part-time', 'アルバイト',
     'arbeit is German, not English -- the English word is part-time', 'アルバイト').
trap(t_consent,  'outlet',    'コンセント',
     'consent means agreement -- a コンセント is an outlet',            'コンセント').
trap(t_tension,  'excited',   'ハイテンション',
     'high tension means strain, not high spirits',                    '興奮した').
trap(t_smart,    'slim',      'スマート',
     'smart means clever -- スマート means slim',                       '細い').
trap(t_naive,    'sensitive', 'ナイーブ',
     'naive means credulous and unworldly, not sensitive',             '繊細な').
trap(t_viking,   'buffet',    'バイキング',
     'a viking is a Norse seafarer -- バイキング is a buffet',          'バイキング料理').
trap(t_claim,    'complaint', 'クレーム',
     'a claim is an assertion of a right -- クレーム is a complaint',   '苦情').
trap(t_manner,   'manners',   'マナー',
     'a manner is a way of doing something -- マナー is etiquette',     '礼儀').
trap(t_restruct, 'layoff',    'リストラ',
     'restructuring reorganises a business -- リストラ is being laid off', '解雇').
trap(t_soft,     'software',  'ソフト',
     'soft is the opposite of hard -- ソフト is software',              'ソフトウェア').

% trap_pick(Id, ReaderLang, Right, Wrong) -- the meaning question, in the
% language the student reads.  Asked with the two glosses above, it
% offered the English explanation against the word's own Japanese
% translation -- 客への奉仕 for `service`, which is CORRECT -- and marked
% only the English one right, so a Japanese reader who knew the word
% was told they did not.  Here the wrong option is the false friend's
% sense: what the katakana means, or what the English word it came from
% means.  The English explanation above is still the lesson, shown
% after the answer.  The Japanese wants a native speaker's eye.
trap_pick(t_mansion,  ja, '大邸宅',               '集合住宅').
trap_pick(t_service,  ja, '客への奉仕',           '無料・おまけ').
trap_pick(t_arbeit,   ja, 'アルバイト（短時間の仕事）', '正社員の仕事').
trap_pick(t_consent,  ja, 'コンセント（差込口）', '同意').
trap_pick(t_tension,  ja, '興奮した',             '緊張した').
trap_pick(t_smart,    ja, '細い',                 '頭のいい').
trap_pick(t_naive,    ja, '繊細な',               '世間知らずな').
trap_pick(t_viking,   ja, 'バイキング料理',       '北欧の海賊').
trap_pick(t_claim,    ja, '苦情',                 '権利の主張').
trap_pick(t_manner,   ja, '礼儀',                 'やり方').
trap_pick(t_restruct, ja, '解雇',                 '組織の再編').
trap_pick(t_soft,     ja, 'ソフトウェア',         '柔らかい').
trap_pick(t_mansion,  en, 'a very large house',               'an apartment building').
trap_pick(t_service,  en, 'work done for a customer',         'free of charge').
trap_pick(t_arbeit,   en, 'working fewer hours than a full job', 'a full-time job').
trap_pick(t_consent,  en, 'a socket in the wall for a plug',  'agreement').
trap_pick(t_tension,  en, 'in high spirits',                  'under strain').
trap_pick(t_smart,    en, 'thin, in a good way',              'clever').
trap_pick(t_naive,    en, 'easily hurt or upset',             'too trusting').
trap_pick(t_viking,   en, 'a meal where you serve yourself',  'a Norse seafarer').
trap_pick(t_claim,    en, 'saying you are unhappy with something', 'saying something is yours by right').
trap_pick(t_manner,   en, 'polite ways of behaving',          'a way of doing something').
trap_pick(t_restruct, en, 'losing your job when a firm cuts staff', 'reorganising a business').
trap_pick(t_soft,     en, 'computer programs',                'not hard').

% The skill of distrusting the katakana reading.  Every trap feeds it,
% and it is what exit(en, preschool, no_katakana_reading, ...) measures.
item(no_katakana_reading, skill, en, preschool, own(contrast)).
gloss(no_katakana_reading, en, 'reads an English word without its katakana meaning').
gloss(no_katakana_reading, ja, 'カタカナ語の意味に引きずられずに読む').
requires(no_katakana_reading, Id) :- trap(Id, _, _, _, _).

item(sound_contrasts, skill, en, preschool, own(contrast)).
gloss(sound_contrasts, en, 'hears every contrast above').
requires(sound_contrasts, Id) :- contrast(Id, _, _, _).

% The reading half, and the reason this rung can be finished on a
% machine with no voice at all.  Every confusion feeds it, exactly as
% every contrast feeds the one above: the two criteria are about the
% same merges from opposite sides -- thirteen contrasts asked by ear,
% twelve pairs of words asked on paper -- and the tutor says which of
% the two it could not ask.
item(written_confusions, skill, en, preschool, own(contrast)).
gloss(written_confusions, en, 'tells apart the words that sound alike').
gloss(written_confusions, ja, '同じように聞こえる語を書き分ける').
requires(written_confusions, Id) :- mixed(Id, _, _, _).

item(final_consonants, skill, en, preschool, own(contrast)).
gloss(final_consonants, en, 'ends a word without adding a vowel').
requires(final_consonants, s_final).

% And it carries its own question, which is why the English pre-school
% rung can be exited at all.
%
% The skill was measured over s_final -- a `hear` item -- so --audit
% reported it as needs_audio, and two of this rung's three criteria were
% unreachable.  Producing a final consonant without a vowel after it
% does need a microphone.  KNOWING that English does not add one is a
% count: `slim` is one syllable and スマート is four, and a learner who
% answers four has told you exactly which of the two they are reading.
probe(final_consonants, syllables(katakana)).
