% graph/ja/business.pl -- what work in Japan needs said and understood.
%
% Cards, introductions, greetings, customers, thanks and leaving, for the
% goal `business`.  Japanese only, by the owner's decision: see
% docs/langpop-business-and-counting.md, Part 2.
%
% NOTHING HERE IS USED UNTIL A NATIVE SPEAKER HAS PASSED IT.  The last
% argument is that mark.  `draft` is written down and nothing more: it is
% no item, so it cannot be asked, recorded, listed or offered as a wrong
% answer.  `ok` makes it a phrase like the travel ones.  To pass one,
% change draft to ok on its line, with the wording as corrected; the
% numbers are those of docs/business-phrases-review.md.  The goal itself
% is offered once enough are ok to ask about (lp_goal_names).
%
% To try the drafts, set LANGPOP_DRAFTS=1.  Not for students.
%
% Kana is the form asked, as in travel.pl; how it is usually written,
% 名刺を頂戴いたします, is shown with the answer.

item(Id, phrase, ja, preschool, own(business_list)) :- business_use(Id, _, _, _, _).
form(Id, hiragana, Kana) :- business_use(Id, _, Kana, _, _).
gloss(Id, en, En) :- business_use(Id, _, _, _, En).
situation(Id, Sit) :- business_use(Id, Sit, _, _, _).
written(Id, W) :- business_use(Id, _, K, W, _), K \== W.
phrase_goal(Id, business) :- business_use(Id, _, _, _, _).
requires(Id, hiragana_all) :- business_use(Id, _, _, _, _).

business_use(Id, Sit, Kana, W, En) :- business_ja(Id, Sit, Kana, W, En, ok).
business_use(Id, Sit, Kana, W, En) :-
    drafts(on), business_ja(Id, Sit, Kana, W, En, draft).

% business_ja(Id, Situation, Kana, AsWritten, GlossEn, draft or ok).

% --- cards
business_ja(b_choudai, cards, 'めいしをちょうだいいたします',
            '名刺を頂戴いたします',
            'Thank you for your card', draft).  % 1
business_ja(b_moushimasu, cards, 'さくらしょうじのやまだともうします',
            'さくら商事の山田と申します',
            'I am Yamada, from Sakura Trading', draft).  % 2
business_ja(b_kirashite, cards, 'もうしわけありません、めいしをきらしておりまして',
            '申し訳ありません、名刺を切らしておりまして',
            'I am sorry, I have run out of cards', draft).  % 3
business_ja(b_oyomi, cards, 'おなまえはなんとおよみすればよろしいでしょうか',
            'お名前は何とお読みすればよろしいでしょうか',
            'How should I read your name?', draft).  % 4

% --- introductions
business_ja(b_hajimemashite, introductions, 'はじめまして',
            'はじめまして',
            'How do you do', draft).  % 5
business_ja(b_yoroshiku, introductions, 'よろしくおねがいいたします',
            '宜しくお願いいたします',
            'I look forward to working with you', draft).  % 6
business_ja(b_kochira, introductions, 'こちらはぶちょうのたなかです',
            'こちらは部長の田中です',
            'This is Tanaka, our department head', draft).  % 7
business_ja(b_ojikan, introductions, 'ほんじつはおじかんをいただき、ありがとうございます',
            '本日はお時間をいただき、ありがとうございます',
            'Thank you for your time today', draft).  % 8

% --- greetings
business_ja(b_osewa, greetings, 'いつもおせわになっております',
            'いつもお世話になっております',
            'Thank you for your continued support', draft).  % 9
business_ja(b_otsukaresama, greetings, 'おつかれさまです',
            'お疲れ様です',
            'Hello (to a colleague, at work)', draft).  % 10
business_ja(b_shitsurei_in, greetings, 'しつれいします',
            '失礼します',
            'Excuse me (going into a room)', draft).  % 11
business_ja(b_irasshai, greetings, 'いらっしゃいませ',
            'いらっしゃいませ',
            'Welcome (to a customer)', draft).  % 12

% --- customers
business_ja(b_kashikomari, customers, 'かしこまりました',
            'かしこまりました',
            'Certainly', draft).  % 13
business_ja(b_shoushou, customers, 'しょうしょうおまちください',
            '少々お待ちください',
            'One moment, please', draft).  % 14
business_ja(b_omatase, customers, 'おまたせいたしました',
            'お待たせいたしました',
            'Sorry to keep you waiting', draft).  % 15
business_ja(b_osoreiri, customers, 'おそれいりますが',
            '恐れ入りますが',
            'I am sorry to trouble you, but...', draft).  % 16
business_ja(b_mouichido, customers, 'もういちどおっしゃっていただけますか',
            'もう一度おっしゃっていただけますか',
            'Could you say that again?', draft).  % 17
business_ja(b_hazushite, customers, 'たなかはただいませきをはずしております',
            '田中はただいま席を外しております',
            'Tanaka is not at their desk just now', draft).  % 18
business_ja(b_orikaeshi, customers, 'のちほどおりかえしおでんわいたします',
            '後ほど折り返しお電話いたします',
            'I will call you back shortly', draft).  % 19

% --- thanks
business_ja(b_makotoni, thanks, 'まことにありがとうございます',
            '誠にありがとうございます',
            'Thank you very much indeed', draft).  % 20
business_ja(b_senjitsu, thanks, 'せんじつはありがとうございました',
            '先日はありがとうございました',
            'Thank you for the other day', draft).  % 21
business_ja(b_oisogashii, thanks, 'おいそがしいところありがとうございます',
            'お忙しいところありがとうございます',
            'Thank you for making time when you are busy', draft).  % 22
business_ja(b_tasukari, thanks, 'たすかりました',
            '助かりました',
            'That was a great help', draft).  % 23

% --- leaving
business_ja(b_shitsurei_out, leaving, 'しつれいいたします',
            '失礼いたします',
            'Goodbye (formal)', draft).  % 24
business_ja(b_osakini, leaving, 'おさきにしつれいします',
            'お先に失礼します',
            'I am leaving before you', draft).  % 25
business_ja(b_otsukare_kaeri, leaving, 'おつかれさまでした',
            'お疲れ様でした',
            'Good work today (to someone leaving)', draft).  % 26
business_ja(b_kongo, leaving, 'こんごともよろしくおねがいいたします',
            '今後ともよろしくお願いいたします',
            'I look forward to continuing to work with you', draft).  % 27

% --- Too close to be set against each other
% A room is left with しつれいします as well as with しつれいいたします.
near_phrase(b_shitsurei_in, b_shitsurei_out).
near_phrase(b_yoroshiku,    b_kongo).
near_phrase(b_otsukaresama, b_otsukare_kaeri).
near_phrase(b_ojikan,       b_oisogashii).
near_phrase(b_makotoni,     b_senjitsu).
