% graph/en/travel.pl -- what a trip abroad needs said and understood, for
% a Japanese speaker.
%
% The mirror of graph/ja/travel.pl: see its header for why a phrase is
% its own kind, why it is asked by meaning, and why only a student whose
% goal is `travel` is offered one.
%
% At A1, the first rung with words on it.  The Japanese gloss is ours,
% typed here, as the A1 glosses are.  Some are what the traveller says
% and some are what is said to them ('Cash or card?').
%
% reply(Cue, Reply), at the foot of the file, joins the two: Cue is said
% TO the traveller and Reply is something they can say back.  It is what
% the reply drill asks -- the cue is shown and the reply is picked from
% among the other replies.  A cue may have several replies and a reply
% several cues.  EVERY reply in this file that would do for a cue must
% be declared for it, natural or not: the drill takes its wrong options
% from the replies that are NOT declared, and an undeclared one that
% fits is a second right answer marked wrong.
%
% NOT REVIEWED by a native speaker of Japanese at the time of writing.

item(Id, phrase, en, a1, own(travel_list)) :- travel_en(Id, _, _, _).
form(Id, latin, Text) :- travel_en(Id, _, Text, _).
gloss(Id, ja, Ja) :- travel_en(Id, _, _, Ja).
situation(Id, Sit) :- travel_en(Id, Sit, _, _).

% travel_en(Id, Situation, Text, GlossJa).

% --- Getting by -----------------------------------------------------------
travel_en(et_excuse,     basics, 'Excuse me.',                       'すみません').
travel_en(et_thanks,     basics, 'Thank you very much.',             'ありがとうございます').
travel_en(et_again,      basics, 'Could you say that again?',        'もう一度言ってください').
travel_en(et_slowly,     basics, 'Could you speak more slowly?',     'もっとゆっくり話してください').
travel_en(et_understand, basics, 'I do not understand.',             'わかりません').
travel_en(et_japanese,   basics, 'Does anyone speak Japanese?',      '日本語を話せる人はいますか').

% --- The bathroom, and finding things -------------------------------------
travel_en(et_bathroom,   street, 'Where is the bathroom?',           'トイレはどこですか').
travel_en(et_station,    street, 'Where is the station?',            '駅はどこですか').
travel_en(et_right,      street, 'Turn right at the corner.',        '角を右に曲がってください').
travel_en(et_left,       street, 'Turn left at the light.',          '信号を左に曲がってください').
travel_en(et_straight,   street, 'Go straight ahead.',               'まっすぐ行ってください').
travel_en(et_far,        street, 'Is it far from here?',             'ここから遠いですか').

% --- Trains ---------------------------------------------------------------
travel_en(et_platform,   train,  'Which platform is it?',            '何番線ですか').
travel_en(et_platform3,  train,  'It leaves from platform three.',   '三番線から出ます').
travel_en(et_ticket,     train,  'One ticket to London, please.',    'ロンドンまで切符を一枚ください').
travel_en(et_airport,    train,  'Does this train go to the airport?', 'この電車は空港に行きますか').
travel_en(et_change,     train,  'Where do I change trains?',        'どこで乗り換えますか').
travel_en(et_next,       train,  'What time is the next train?',     '次の電車は何時ですか').

% --- The hotel ------------------------------------------------------------
travel_en(et_checkin,    hotel,  'I would like to check in.',        'チェックインをお願いします').
travel_en(et_reserve,    hotel,  'I have a reservation.',            '予約があります').
travel_en(et_passport,   hotel,  'May I see your passport?',         'パスポートを見せていただけますか').
travel_en(et_key,        hotel,  'Could I have the room key?',       '部屋の鍵をください').
travel_en(et_breakfast,  hotel,  'What time is breakfast?',          '朝食は何時ですか').
travel_en(et_checkout,   hotel,  'What time is check-out?',          'チェックアウトは何時ですか').

% --- Eating ---------------------------------------------------------------
travel_en(et_table,      food,   'A table for two, please.',         '二人です').
travel_en(et_menu,       food,   'Could I see the menu?',            'メニューを見せてください').
travel_en(et_this,       food,   'I will have this one.',            'これをください').
travel_en(et_water,      food,   'Could I have some water?',         '水をください').
travel_en(et_bill,       food,   'Could I have the bill?',           'お会計をお願いします').
travel_en(et_togo,       food,   'For here or to go?',               '店内ですか、お持ち帰りですか').

% --- Paying ---------------------------------------------------------------
travel_en(et_howmuch,    shop,   'How much is this?',                'これはいくらですか').
travel_en(et_card,       shop,   'Can I pay by card?',               'カードで払えますか').
travel_en(et_cashcard,   shop,   'Cash or card?',                    '現金ですか、カードですか').
travel_en(et_bag,        shop,   'Do you need a bag?',               '袋はいりますか').

% --- When it goes wrong ---------------------------------------------------
travel_en(et_help,       help,   'Please help me.',                  '助けてください').
travel_en(et_hospital,   help,   'Where is the hospital?',           '病院はどこですか').
travel_en(et_lost,       help,   'I have lost my passport.',         'パスポートをなくしました').
travel_en(et_police,     help,   'Please call the police.',          '警察を呼んでください').

% --- Said to you, and what you say back -----------------------------------
% The cues (ec_) and the replies (er_) that the lists above did not
% already hold.  Phrases like any other: understood and said as well as
% answered.
travel_en(ec_from,       basics, 'Where are you from?',              'どこから来ましたか').
travel_en(er_from,       basics, 'I am from Japan.',                 '日本から来ました').
travel_en(ec_english,    basics, 'Do you speak English?',            '英語を話せますか').
travel_en(er_little,     basics, 'I speak a little English.',        '英語を少し話せます').
travel_en(ec_first,      basics, 'Is this your first time here?',    'ここは初めてですか').
travel_en(er_first,      basics, 'Yes, it is my first time.',        'はい、初めてです').
travel_en(ec_purpose,    basics, 'What is the purpose of your visit?', '訪問の目的は何ですか').
travel_en(er_sightsee,   basics, 'I am here for sightseeing.',       '観光で来ました').

travel_en(ec_whereto,    train,  'Where are you travelling to?',     'どちらまで行きますか').
travel_en(er_london,     train,  'To London, please.',               'ロンドンまでお願いします').
travel_en(ec_single,     train,  'Single or return?',                '片道ですか、往復ですか').
travel_en(er_return,     train,  'A return ticket, please.',         '往復切符をお願いします').

travel_en(er_here,       hotel,  'Here you are.',                    'はい、どうぞ').
travel_en(ec_nights,     hotel,  'How many nights are you staying?', '何泊しますか').
travel_en(er_nights,     hotel,  'Three nights.',                    '三泊です').
travel_en(ec_reserved,   hotel,  'Do you have a reservation?',       '予約はありますか').
travel_en(er_name,       hotel,  'Yes, the name is Tanaka.',         'はい、田中です').

travel_en(er_togo,       food,   'To go, please.',                   '持ち帰りでお願いします').
travel_en(ec_people,     food,   'How many people?',                 '何名様ですか').
travel_en(er_people,     food,   'There are four of us.',            '四人です').
travel_en(ec_order,      food,   'Are you ready to order?',          'ご注文はお決まりですか').
travel_en(er_moretime,   food,   'We need a little more time.',      'もう少し時間をください').
travel_en(ec_drink,      food,   'Anything to drink?',               'お飲み物はいかがですか').
travel_en(er_justwater,  food,   'Just water, please.',              '水だけでお願いします').
travel_en(ec_howwas,     food,   'How was everything?',              'お食事はいかがでしたか').
travel_en(er_delicious,  food,   'It was delicious, thank you.',     'おいしかったです。ありがとう').

travel_en(er_cardplease, shop,   'Card, please.',                    'カードでお願いします').
travel_en(er_nobag,      shop,   'No bag, thank you.',               '袋はいりません').
travel_en(ec_find,       shop,   'Can I help you find anything?',    '何かお探しですか').
travel_en(er_looking,    shop,   'I am just looking, thank you.',    '見ているだけです').

travel_en(ec_allright,   help,   'Are you all right?',               '大丈夫ですか').
travel_en(er_doctor,     help,   'No, I need a doctor.',             'いいえ、医者が必要です').
travel_en(ec_wrong,      help,   'What is wrong?',                   'どうしましたか').
travel_en(er_sick,       help,   'I feel sick.',                     '気分が悪いです').

% reply(Cue, Reply).  A reply with several cues is asked after each in
% turn, in the order they stand here -- so its own cue goes first, or a
% round opens by asking the same line twice.
reply(ec_from,      er_from).
reply(ec_english,   er_little).
reply(ec_first,     er_first).
reply(ec_purpose,   er_sightsee).
reply(ec_whereto,   er_london).
reply(ec_single,    er_return).
reply(et_passport,  er_here).
reply(ec_nights,    er_nights).
reply(ec_reserved,  er_name).
reply(et_togo,      er_togo).
reply(ec_people,    er_people).
reply(ec_order,     er_moretime).
reply(ec_drink,     er_justwater).
reply(ec_order,     er_justwater).     % an order, and a fair one
reply(ec_drink,     er_moretime).
reply(ec_howwas,    er_delicious).
reply(et_cashcard,  er_cardplease).
reply(et_bag,       er_nobag).
reply(ec_find,      er_looking).
reply(ec_allright,  er_doctor).
reply(ec_wrong,     er_sick).
reply(ec_allright,  er_sick).
