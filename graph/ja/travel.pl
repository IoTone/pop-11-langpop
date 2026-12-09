% graph/ja/travel.pl -- what a trip to Japan needs said and understood.
%
% Hand-written, like the starter words, and for the same reason: no
% source we can use publishes "the forty sentences of a week in Kyoto".
% The list came from a native speaker's description of the goal -- the
% bathroom, the hotel desk, the platform -- and was filled out along the
% same line: asking, paying, eating, and getting help.
%
% A PHRASE IS ITS OWN KIND, not a word.  vocabulary(N, Channel) counts
% words, and forty sentences added to that count would be forty words a
% student never learned.  A phrase is asked whole and answered by
% meaning: here it is, which of these does it say.  Some are things the
% traveller says and some are things said TO them (げんきんだけです),
% because half of asking for a platform is understanding the answer.
%
% ONLY UNDER :goal travel.  The engine leaves these out of everybody
% else's plan (lp_plan in langpop.p), so the exam student's ladder is
% what it was.
%
% Kana only, because pre-school is the kana rung: every phrase needs the
% hiragana, and the ones with a loanword in them need the katakana too.
% The `hiragana` form of those holds both scripts.  It is the sentence
% as it is written without kanji, and the voice reads it the same.
%
% NOT REVIEWED by a native speaker at the time of writing.

item(Id, phrase, ja, preschool, own(travel_list)) :- travel_ja(Id, _, _, _).
form(Id, hiragana, Kana) :- travel_ja(Id, _, Kana, _).
gloss(Id, en, En) :- travel_ja(Id, _, _, En).
situation(Id, Sit) :- travel_ja(Id, Sit, _, _).
requires(Id, hiragana_all) :- travel_ja(Id, _, _, _).
requires(Id, katakana_all) :- travel_ja_kata(Id).

% travel_ja(Id, Situation, Kana, GlossEn).

% --- Getting by -----------------------------------------------------------
travel_ja(t_sumimasen,   basics, 'すみません',               'Excuse me').
travel_ja(t_arigatou,    basics, 'ありがとうございます',     'Thank you').
travel_ja(t_onegai,      basics, 'おねがいします',           'Yes, please').
travel_ja(t_wakarimasen, basics, 'わかりません',             'I do not understand').
travel_ja(t_eigo,        basics, 'えいごをはなせますか',     'Do you speak English?').
travel_ja(t_mouichido,   basics, 'もういちどおねがいします', 'Once more, please').
travel_ja(t_yukkuri,     basics, 'ゆっくりおねがいします',   'Slowly, please').

% --- The bathroom, and finding things -------------------------------------
travel_ja(t_toire,       street, 'トイレはどこですか',       'Where is the bathroom?').
travel_ja(t_eki_doko,    street, 'えきはどこですか',         'Where is the station?').
travel_ja(t_migi,        street, 'みぎにまがってください',   'Please turn right').
travel_ja(t_hidari,      street, 'ひだりにまがってください', 'Please turn left').
travel_ja(t_massugu,     street, 'まっすぐいってください',   'Please go straight on').
travel_ja(t_chikai,      street, 'ここからちかいですか',     'Is it near here?').

% --- Trains ---------------------------------------------------------------
travel_ja(t_nanbansen,   train,  'なんばんせんですか',       'Which platform is it?').
travel_ja(t_sanbansen,   train,  'さんばんせんです',         'It is platform three').
travel_ja(t_kippu,       train,  'きっぷをいちまいください', 'One ticket, please').
travel_ja(t_kyouto_iku,  train,  'このでんしゃはきょうとにいきますか',
                                                             'Does this train go to Kyoto?').
travel_ja(t_tsugi,       train,  'つぎのえきはどこですか',   'What is the next station?').
travel_ja(t_norikae,     train,  'のりかえはどこですか',     'Where do I change trains?').

% --- The hotel ------------------------------------------------------------
travel_ja(t_checkin,     hotel,  'チェックインをおねがいします', 'I would like to check in').
travel_ja(t_yoyaku,      hotel,  'よやくがあります',         'I have a reservation').
travel_ja(t_kagi,        hotel,  'へやのかぎをください',     'The room key, please').
travel_ja(t_asagohan,    hotel,  'あさごはんはなんじですか', 'What time is breakfast?').
travel_ja(t_checkout,    hotel,  'チェックアウトはなんじですか', 'What time is check-out?').

% --- Eating ---------------------------------------------------------------
travel_ja(t_futari,      food,   'ふたりです',               'There are two of us').
travel_ja(t_menu,        food,   'メニューをください',       'The menu, please').
travel_ja(t_kore,        food,   'これをください',           'This one, please').
travel_ja(t_mizu,        food,   'みずをください',           'Water, please').
travel_ja(t_okaikei,     food,   'おかいけいをおねがいします', 'The bill, please').
travel_ja(t_oishikatta,  food,   'おいしかったです',         'That was delicious').

% --- Paying ---------------------------------------------------------------
travel_ja(t_ikura,       shop,   'いくらですか',             'How much is it?').
travel_ja(t_card,        shop,   'カードはつかえますか',     'Can I pay by card?').
travel_ja(t_genkin,      shop,   'げんきんだけです',         'Cash only').
travel_ja(t_fukuro,      shop,   'ふくろはいりますか',       'Do you need a bag?').

% --- When it goes wrong ---------------------------------------------------
travel_ja(t_tasukete,    help,   'たすけてください',         'Please help me').
travel_ja(t_byouin,      help,   'びょういんはどこですか',   'Where is the hospital?').
travel_ja(t_passport,    help,   'パスポートをなくしました', 'I have lost my passport').
travel_ja(t_keisatsu,    help,   'けいさつをよんでください', 'Please call the police').

% --- What is said to you, and what you say back ---------------------------
% The cues (tc_) are said TO the traveller and the replies (tr_) are
% theirs; the lists above are mostly what the traveller says.  The
% English list has the same pairs for the other direction.
%
% reply(Cue, Reply), at the foot of the file, joins them, and the rule
% is the English file's: EVERY reply here that would do for a cue is
% declared for it, because the drill takes its wrong options from the
% replies that are NOT declared.  Some phrases above are replies too
% (ふたりです, みずをください), and a cue may be one already in the
% lists (ふくろはいりますか).
travel_ja(tc_dokokara,   basics, 'どこからきましたか',       'Where are you from?').
travel_ja(tr_amerika,    basics, 'アメリカからきました',     'I am from America').
travel_ja(tc_nihongo,    basics, 'にほんごがはなせますか',   'Can you speak Japanese?').
travel_ja(tr_sukoshi,    basics, 'すこしだけはなせます',     'Just a little').
travel_ja(tc_hajimete,   basics, 'にほんははじめてですか',   'Is this your first time in Japan?').
travel_ja(tr_hajimete,   basics, 'はい、はじめてです',       'Yes, it is my first time').
travel_ja(tc_mokuteki,   basics, 'りょこうのもくてきはなんですか', 'What is the purpose of your trip?').
travel_ja(tr_kankou,     basics, 'かんこうです',             'Sightseeing').

travel_ja(tc_dochira,    train,  'どちらまでですか',         'Where are you going?').
travel_ja(tr_kyouto,     train,  'きょうとまでおねがいします', 'To Kyoto, please').
travel_ja(tc_seki,       train,  'していせきですか、じゆうせきですか',
                                                             'Reserved or unreserved seat?').
travel_ja(tr_jiyuuseki,  train,  'じゆうせきでおねがいします', 'Unreserved, please').

travel_ja(tc_passport,   hotel,  'パスポートをおねがいします', 'Your passport, please').
travel_ja(tr_douzo,      hotel,  'はい、どうぞ',             'Here you are').
travel_ja(tc_nanpaku,    hotel,  'なんぱくですか',           'How many nights?').
travel_ja(tr_sanpaku,    hotel,  'さんぱくです',             'Three nights').
travel_ja(tc_onamae,     hotel,  'おなまえをおねがいします', 'Your name, please').
travel_ja(tr_smith,      hotel,  'スミスです',               'It is Smith').

travel_ja(tc_nanmei,     food,   'なんめいさまですか',       'How many people?').
travel_ja(tr_yonin,      food,   'よにんです',               'There are four of us').
travel_ja(tc_chuumon,    food,   'ごちゅうもんはおきまりですか', 'Are you ready to order?').
travel_ja(tr_mousukoshi, food,   'もうすこしまってください', 'Please wait a little').
travel_ja(tc_nomimono,   food,   'おのみものはいかがですか', 'Anything to drink?').
travel_ja(tc_ikaga,      food,   'おしょくじはいかがでしたか', 'How was your meal?').
travel_ja(tc_tennai,     food,   'てんないでおめしあがりですか', 'Will you eat here?').
travel_ja(tr_mochikaeri, food,   'もちかえりでおねがいします', 'To go, please').

travel_ja(tc_shiharai,   shop,   'おしはらいはげんきんですか、カードですか',
                                                             'Cash or card?').
travel_ja(tr_cardde,     shop,   'カードでおねがいします',   'Card, please').
travel_ja(tc_sagashi,    shop,   'なにかおさがしですか',     'Are you looking for something?').
travel_ja(tr_miteru,     shop,   'みているだけです',         'I am just looking').
travel_ja(tr_daijoubu,   shop,   'いいえ、だいじょうぶです', 'No, I am fine').

travel_ja(tc_daijoubu,   help,   'だいじょうぶですか',       'Are you all right?').
travel_ja(tc_doushita,   help,   'どうしましたか',           'What is the matter?').
travel_ja(tr_kibun,      help,   'きぶんがわるいです',       'I feel sick').
travel_ja(tr_isha,       help,   'いしゃがひつようです',     'I need a doctor').

travel_ja_kata(t_toire).
travel_ja_kata(t_checkin).
travel_ja_kata(t_checkout).
travel_ja_kata(t_menu).
travel_ja_kata(t_card).
travel_ja_kata(t_passport).
travel_ja_kata(tr_amerika).
travel_ja_kata(tc_passport).
travel_ja_kata(tr_smith).
travel_ja_kata(tc_shiharai).
travel_ja_kata(tr_cardde).

% reply(Cue, Reply).  Read down a cue's lines for everything that would
% do as an answer to it.
reply(tc_dokokara,  tr_amerika).
reply(tc_nihongo,   tr_sukoshi).
reply(tc_hajimete,  tr_hajimete).
reply(tc_mokuteki,  tr_kankou).
reply(tc_dochira,   tr_kyouto).
reply(tc_seki,      tr_jiyuuseki).
reply(tc_passport,  tr_douzo).
reply(tc_nanpaku,   tr_sanpaku).
reply(tc_onamae,    tr_smith).
reply(tc_nanmei,    tr_yonin).
reply(tc_nanmei,    t_futari).
reply(tc_chuumon,   tr_mousukoshi).
reply(tc_chuumon,   t_kore).
reply(tc_chuumon,   t_mizu).          % an order, and a fair one
reply(tc_nomimono,  t_mizu).
reply(tc_nomimono,  tr_mousukoshi).
reply(tc_nomimono,  t_kore).
reply(tc_nomimono,  tr_daijoubu).     % no thank you
reply(tc_ikaga,     t_oishikatta).
reply(tc_tennai,    tr_mochikaeri).
reply(tc_shiharai,  tr_cardde).
reply(t_fukuro,     tr_daijoubu).
reply(tc_sagashi,   tr_miteru).
reply(tc_sagashi,   tr_daijoubu).
reply(tc_sagashi,   t_kore).          % holding it up
reply(tc_daijoubu,  tr_kibun).
reply(tc_daijoubu,  tr_isha).
reply(tc_daijoubu,  t_tasukete).
reply(tc_daijoubu,  tr_daijoubu).
reply(tc_doushita,  tr_kibun).
reply(tc_doushita,  tr_isha).
reply(tc_doushita,  t_tasukete).
reply(tc_doushita,  t_passport).
