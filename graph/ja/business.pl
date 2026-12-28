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

% ---------------------------------------------- the right politeness
% A kind of its own, `manner`: who is being spoken to, or about, is
% said, and the wording that fits is chosen from wordings of the same
% thing.  Three sets: politeness (friend, colleague, customer), humble
% (about yourself or about the customer) and insiders (your own people,
% spoken of to a customer).  draft and ok as above.
item(Id, manner, ja, preschool, own(business_list)) :- manner_use(Id, _, _, _, _).
form(Id, hiragana, Kana) :- manner_use(Id, _, Kana, _, _).
gloss(Id, en, En) :- manner_use(Id, _, _, En, _).
situation(Id, Sit) :- manner_use(Id, Sit, _, _, _).
manner(Id, Why) :- manner_use(Id, _, _, _, Why).
phrase_goal(Id, business) :- manner_use(Id, _, _, _, _).
requires(Id, hiragana_all) :- manner_use(Id, _, _, _, _).

manner_use(Id, Sit, Kana, En, Why) :- manner_ja(Id, Sit, Kana, En, Why, ok).
manner_use(Id, Sit, Kana, En, Why) :-
    drafts(on), manner_ja(Id, Sit, Kana, En, Why, draft).

% manner_ja(Id, Set, Kana, GlossEn, WhyEn, draft or ok).
% manner_ask(Id, Who and what, Right, Wrong, Wrong, Wrong or '').

% --- politeness
manner_ja(m_thanks, politeness, 'まことにありがとうございます',
          'thanking somebody, at three levels',
          'まことに makes the thanks formal. ありがとう alone is for friends.', draft).
manner_ask(m_thanks, 'Thank a friend',
           'ありがとう', 'ありがとうございます', 'まことにありがとうございます', '').  % P1
manner_ask(m_thanks, 'Thank a colleague',
           'ありがとうございます', 'ありがとう', 'まことにありがとうございます', '').  % P2
manner_ask(m_thanks, 'Thank a customer',
           'まことにありがとうございます', 'ありがとう', 'ありがとうございます', '').  % P3
manner_ja(m_sorry, politeness, 'もうしわけございません',
          'apologising, at three levels',
          'もうしわけございません is the apology a customer is owed. ごめん is for friends.', draft).
manner_ask(m_sorry, 'Apologise to a friend',
           'ごめん', 'すみません', 'もうしわけございません', '').  % P4
manner_ask(m_sorry, 'Apologise to a colleague for a small thing',
           'すみません', 'ごめん', 'もうしわけございません', '').  % P5
manner_ask(m_sorry, 'Apologise to a customer',
           'もうしわけございません', 'ごめん', 'すみません', '').  % P6
manner_ja(m_understood, politeness, 'かしこまりました',
          'saying you understand, at three levels',
          'かしこまりました accepts what a customer asks. わかった is for friends.', draft).
manner_ask(m_understood, 'Tell a friend you understand',
           'わかった', 'わかりました', 'かしこまりました', '').  % P7
manner_ask(m_understood, 'Tell a colleague you understand',
           'わかりました', 'わかった', 'かしこまりました', '').  % P8
manner_ask(m_understood, 'Tell a customer you understand',
           'かしこまりました', 'わかった', 'わかりました', '').  % P9
manner_ja(m_wait, politeness, 'しょうしょうおまちください',
          'asking somebody to wait, at three levels',
          'しょうしょう and おまちください are the formal words. ちょっとまって is for friends.', draft).
manner_ask(m_wait, 'Ask a friend to wait',
           'ちょっとまって', 'すこしまってください', 'しょうしょうおまちください', '').  % P10
manner_ask(m_wait, 'Ask a colleague to wait',
           'すこしまってください', 'ちょっとまって', 'しょうしょうおまちください', '').  % P11
manner_ask(m_wait, 'Ask a customer to wait',
           'しょうしょうおまちください', 'ちょっとまって', 'すこしまってください', '').  % P12
manner_ja(m_iam, politeness, 'やまだともうします',
          'saying who you are, at three levels',
          'ともうします is how you give your name to a customer.', draft).
manner_ask(m_iam, 'You are Yamada. Say so to a friend on the phone',
           'やまだだよ', 'やまだです', 'やまだともうします', '').  % P13
manner_ask(m_iam, 'You are Yamada. Say so to a colleague',
           'やまだです', 'やまだだよ', 'やまだともうします', '').  % P14
manner_ask(m_iam, 'You are Yamada. Say so to a customer you have not met',
           'やまだともうします', 'やまだだよ', 'やまだです', '').  % P15

% --- humble
manner_ja(k_iru, humble, 'おります',
          'being somewhere, about you or a customer',
          'おります is for yourself. いらっしゃいます is for the customer.', draft).
manner_ask(k_iru, 'To a customer, about yourself: I am in the office',
           'おります', 'いらっしゃいます', 'もうします', 'おっしゃいます').  % P16
manner_ask(k_iru, 'To a customer, about them: you are in the office',
           'いらっしゃいます', 'おります', 'おっしゃいます', 'もうします').  % P17
manner_ja(k_iku, humble, 'まいります',
          'going, about you or a customer',
          'まいります is for yourself. いらっしゃいます is for the customer.', draft).
manner_ask(k_iku, 'To a customer, about yourself: I will go',
           'まいります', 'いらっしゃいます', 'はいけんします', 'ごらんになります').  % P18
manner_ask(k_iku, 'To a customer, about them: you will go',
           'いらっしゃいます', 'まいります', 'ごらんになります', 'はいけんします').  % P19
manner_ja(k_iu, humble, 'もうします',
          'saying, about you or a customer',
          'もうします is for yourself. おっしゃいます is for the customer.', draft).
manner_ask(k_iu, 'To a customer, about yourself: I am called Yamada',
           'もうします', 'おっしゃいます', 'いたします', 'なさいます').  % P20
manner_ask(k_iu, 'To a customer, about them: you say so',
           'おっしゃいます', 'もうします', 'なさいます', 'いたします').  % P21
manner_ja(k_suru, humble, 'いたします',
          'doing, about you or a customer',
          'いたします is for yourself. なさいます is for the customer.', draft).
manner_ask(k_suru, 'To a customer, about yourself: I will do it',
           'いたします', 'なさいます', 'まいります', 'いらっしゃいます').  % P22
manner_ask(k_suru, 'To a customer, about them: you will do it',
           'なさいます', 'いたします', 'いらっしゃいます', 'まいります').  % P23
manner_ja(k_miru, humble, 'はいけんします',
          'looking, about you or a customer',
          'はいけんします is for yourself. ごらんになります is for the customer.', draft).
manner_ask(k_miru, 'To a customer, about yourself: I will look at the document',
           'はいけんします', 'ごらんになります', 'いただきます', 'めしあがります').  % P24
manner_ask(k_miru, 'To a customer, about them: you will look at the document',
           'ごらんになります', 'はいけんします', 'めしあがります', 'いただきます').  % P25
manner_ja(k_taberu, humble, 'いただきます',
          'eating, about you or a customer',
          'いただきます is for yourself. めしあがります is for the customer.', draft).
manner_ask(k_taberu, 'To a customer, about yourself: I will eat',
           'いただきます', 'めしあがります', 'はいけんします', 'ごらんになります').  % P26
manner_ask(k_taberu, 'To a customer, about them: you will eat',
           'めしあがります', 'いただきます', 'ごらんになります', 'はいけんします').  % P27
manner_ja(k_shiru, humble, 'ぞんじております',
          'knowing, about you or a customer',
          'ぞんじております is for yourself. ごぞんじです is for the customer.', draft).
manner_ask(k_shiru, 'To a customer, about yourself: I know',
           'ぞんじております', 'ごぞんじです', 'いたします', 'なさいます').  % P28
manner_ask(k_shiru, 'To a customer, about them: you know',
           'ごぞんじです', 'ぞんじております', 'なさいます', 'いたします').  % P29

% --- insiders
manner_ja(u_phone, insiders, 'たなかはただいませきをはずしております',
          'talking about a colleague to a customer',
          'To a customer, your own colleague has no さん and takes the humble verb. The customer\'s people have さま and the respectful one.', draft).
manner_ask(u_phone, 'A customer phones for your colleague Tanaka. Say Tanaka is away',
           'たなかはただいませきをはずしております', 'たなかさんはただいませきをはずしていらっしゃいます', 'たなかさまはただいませきをはずしております', '').  % P30
manner_ask(u_phone, 'You phone a customer\'s office. Ask whether their Suzuki is in',
           'すずきさまはいらっしゃいますか', 'すずきはおりますか', 'すずきさまはおりますか', '').  % P31
manner_ja(u_intro, insiders, 'こちらはぶちょうのたなかです',
          'introducing your manager to a customer',
          'Your own manager is introduced to a customer with no さん. A customer always has さま, even when you speak to your manager.', draft).
manner_ask(u_intro, 'Introduce Tanaka, your department head, to a customer',
           'こちらはぶちょうのたなかです', 'こちらはたなかぶちょうです', 'こちらはぶちょうのたなかさんです', '').  % P32
manner_ask(u_intro, 'Tell your manager that Suzuki, a customer, has arrived',
           'すずきさまがおみえになりました', 'すずきがまいりました', 'すずきさまがまいりました', '').  % P33
