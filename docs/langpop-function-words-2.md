# The second function-word tranche

**Proposed, 2026-12-13. Nothing here is in the graph yet.** Mark each row
`yes`, `no` or `reword`, or answer by exception ("all yes except C:
*within*; reword E: *honey*"). Groups F and G want one ruling each.
The rows you keep, I wire in: id, level, forms, `requires` edges, and
the re-import that attaches pronunciation, inflections and frequency.

The source is the gap report (`import --source frequency --gap`) against
`en_50k.txt`, after the contraction halves and AGID inflections began to
count. B1 reading coverage stands at **73.47%** and wants 95.

## What it buys, and what it does not

204 rows carrying **16.86 points** between them, which would put
`coverage(reading, 0.95)` at about **90.3%**. Groups F and G are
2.30 of that.

**It does not reach 95.** The remaining five points are the long tail:
names, and thousands of words at a hundredth of a percent each.
The first tranche's notes said as much (DESIGN_NOTES, B1); this is the
last list that moves the number by whole points. After it, the question
of whether 95% over a dialogue corpus is the right line for B1 comes
back, and it is yours.

| Group | Rows | Points |
|---|---|---|
| A. People and things already in the sentence | 37 | 3.21 |
| B. Will, would, could: the verbs in front of verbs | 9 | 1.81 |
| C. Where and which way | 29 | 3.02 |
| D. Joining, comparing, and how sure | 35 | 3.49 |
| E. The commonest content words B1 left out | 66 | 3.03 |
| F. Spoken words: one ruling for the group | 20 | 2.08 |
| G. Swearing: one ruling for the group | 8 | 0.22 |

Shares are each word's own share of the corpus, plus the contraction
halves the gap report already folds in (`'ll` with *will*), plus the
inflections and second spellings named in the notes. Levels follow the
first tranche: these are A1 and A2 words by any list, and A1 and A2 are
met on their counts, so adding to them breaks nothing. The four columns
are the graph's own: id, form, English gloss, Japanese gloss.

**Left out, and why:**

- **Names:** john, jack, sam, michael, george, david, frank, joe, charlie,
  mike, tom, peter, paul, mary, ben, james, york, america. A name is not
  vocabulary.
- **Tokeniser pieces:** l, s, o, t, d, y, em, 'am, i-i, lt, la, ma. Not
  words.
- **Stage directions:** chuckles, screaming. Subtitle markup.
- **Inflections of these rows**, which come with their word: got, gets,
  getting, things, guys, kids, liked, likes, sounds, cops, ladies,
  gentlemen, others, shot, kidding, fucking.
- **`cannot`** (0.01%): *can* plus *not*, both taught. Crediting it is a
  rule in the importer (like the contraction halves), not a row.
- **Lower in the queue, kept for a later pass:** hmm, ooh, eh, ya, mm,
  mm-hmm, ha, daddy, mama, darling, dude, buddy, lord, jesus, holy,
  bloody, sex, master, chief, general, lieutenant, state, rock, gold,
  bar, mark, star, personal, agent, killer, tough, cell, art, jail,
  south, sake, dare, longer, round, force, fool.

## Group A: People and things already in the sentence (37 rows, 3.21 points)

Object and possessive cases of the pronouns A1 already has, the rest of
the determiners, and the some-/any-/every-/no- words. Each case form
`requires` its subject form, as `my` requires `I`. Japanese marks case with
a particle on one word; English changes the word, which is the teachable
fact.

**A1**

```prolog
a1(e_him,        'him',        'a male person, as object',                      '彼を・彼に').
a1(e_her,        'her',        'a female person, as object; belonging to her',  '彼女を・彼女の').
a1(e_his,        'his',        'belonging to him',                              '彼の').
a1(e_us,         'us',         'the speaker and others, as object',             '私たちを・私たちに').
a1(e_them,       'them',       'people or things already mentioned, as object', '彼らを・それらを').
a1(e_our,        'our',        'belonging to us',                               '私たちの').
a1(e_their,      'their',      'belonging to them',                             '彼らの').
a1(e_an,         'an',         'a, before a vowel sound',                       '不特定のものを指す・訳さない').
a1(e_some,       'some',       'an amount, not said exactly',                   'いくつか・いくらか').
a1(e_any,        'any',        'some, in questions and negatives',              '何か・どれでも').
a1(e_these,      'these',      'the things near the speaker',                   'これら・これらの').
a1(e_those,      'those',      'the things away from the speaker',              'それら・あれらの').
a1(e_other,      'other',      'not this one, a different one',                 'ほかの').
a1(e_something,  'something',  'a thing not named',                             '何か').
a1(e_anything,   'anything',   'any thing at all',                              '何でも・何も').
a1(e_nothing,    'nothing',    'no thing',                                      '何も〜ない').
a1(e_everything, 'everything', 'all things',                                    '全部・すべて').
```

| word | share | note |
|---|---|---|
| him | 0.34% | `he` one case over; requires e_he |
| her | 0.30% | one word for two jobs, object and possessive; requires e_she |
| his | 0.23% | requires e_he |
| us | 0.19% | requires e_we |
| them | 0.18% | requires e_they |
| our | 0.16% | requires e_we |
| their | 0.08% | requires e_they |
| an | 0.20% | as `a` went in: a word, with the rule where the translation goes; requires e_a |
| some | 0.16% |  |
| any | 0.11% |  |
| these | 0.09% | plural of this; requires e_this |
| those | 0.07% | plural of that; requires e_that |
| other | 0.09% |  |
| something | 0.14% |  |
| anything | 0.09% | 何も in a negative: `I don't see anything` |
| nothing | 0.09% |  |
| everything | 0.07% |  |

**A2**

```prolog
a2(e_another,   'another',   'one more, or a different one',   'もう一つの・別の').
a2(e_every,     'every',     'each one of all of them',        'すべての・毎〜').
a2(e_each,      'each',      'every one, taken one at a time', 'それぞれの').
a2(e_both,      'both',      'the two together',               '両方').
a2(e_either,    'either',    'one or the other of two',        'どちらか').
a2(e_neither,   'neither',   'not one and not the other',      'どちらも〜ない').
a2(e_none,      'none',      'not one of them',                '一つも〜ない').
a2(e_such,      'such',      'of this kind',                   'そのような').
a2(e_mine,      'mine',      'the one that belongs to me',     '私のもの').
a2(e_myself,    'myself',    'me, doing it to me',             '自分自身').
a2(e_yourself,  'yourself',  'you, doing it to you',           'あなた自身').
a2(e_himself,   'himself',   'him, doing it to him',           '彼自身').
a2(e_someone,   'someone',   'a person not named',             '誰か').
a2(e_somebody,  'somebody',  'a person not named',             '誰か').
a2(e_anyone,    'anyone',    'any person at all',              '誰でも・誰も').
a2(e_anybody,   'anybody',   'any person at all',              '誰でも・誰も').
a2(e_everyone,  'everyone',  'all people',                     'みんな').
a2(e_everybody, 'everybody', 'all people',                     'みんな').
a2(e_nobody,    'nobody',    'no person',                      '誰も〜ない').
a2(e_else,      'else',      'other, besides this',            'ほかに').
```

| word | share | note |
|---|---|---|
| another | 0.05% |  |
| every | 0.05% |  |
| each | 0.03% |  |
| both | 0.04% |  |
| either | 0.02% |  |
| neither | 0.01% |  |
| none | 0.01% |  |
| such | 0.04% |  |
| mine | 0.02% | requires e_my |
| myself | 0.03% |  |
| yourself | 0.04% |  |
| himself | 0.02% |  |
| someone | 0.06% | same item as `somebody`? proposed as two |
| somebody | 0.02% |  |
| anyone | 0.03% | 誰も in a negative |
| anybody | 0.02% |  |
| everyone | 0.03% |  |
| everybody | 0.03% |  |
| nobody | 0.02% |  |
| else | 0.05% | `someone else`, `what else` |


## Group B: Will, would, could: the verbs in front of verbs (9 rows, 1.81 points)

The modals. Japanese puts these meanings at the end of the verb
(〜だろう, 〜べき, 〜かもしれない), so the gloss is that ending. *will* is
the largest row in the whole queue once `'ll` counts for it.

**A1**

```prolog
a1(e_will,   'will',   'going to happen',               '〜する(未来)・〜するつもり').
a1(e_would,  'would',  'will, imagined or in the past', '〜だろう・〜するのに').
a1(e_could,  'could',  'was able to; might be able to', '〜できた・〜かもしれない').
a1(e_should, 'should', 'is the right thing to do',      '〜すべき・〜したほうがいい').
a1(e_let,    'let',    'to allow',                      '〜させる・許す').
```

| word | share | note |
|---|---|---|
| will | 0.67% | with `'ll` 0.67%, the largest row in the queue |
| would | 0.38% | with `'d` the share is the commoner reading only |
| could | 0.19% | requires e_can |
| should | 0.13% |  |
| let | 0.24% | `let's` arrives as `let` + `'s` and is credited here |

**A2**

```prolog
a2(e_must,  'must',  'has to',                          '〜しなければならない').
a2(e_may,   'may',   'is allowed to; is possible',      '〜してもよい・〜かもしれない').
a2(e_might, 'might', 'is possible, less sure than may', '〜かもしれない').
```

| word | share | note |
|---|---|---|
| must | 0.08% |  |
| may | 0.05% |  |
| might | 0.05% |  |

**B1**

```prolog
b1(e_shall, 'shall', 'will, in offers and old rules', '〜しましょうか').
```

| word | share | note |
|---|---|---|
| shall | 0.02% |  |


## Group C: Where and which way (29 rows, 3.02 points)

Prepositions and the particles of phrasal verbs (*get up*, *go out*,
*come back*). The first tranche's caveat holds: one gloss is half the
truth, and the collocations belong to A2 `pattern` items.

**A1**

```prolog
a1(e_at,    'at',    'in a place or a time, exactly', '〜で・〜に').
a1(e_from,  'from',  'starting at',                   '〜から').
a1(e_about, 'about', 'on the subject of; roughly',    '〜について・約').
a1(e_up,    'up',    'towards the top',               '上へ').
a1(e_out,   'out',   'away from the inside',          '外へ').
a1(e_by,    'by',    'next to; done by',              '〜のそばに・〜によって').
a1(e_down,  'down',  'towards the bottom',            '下へ').
a1(e_back,  'back',  'to where it was before',        '戻って・後ろへ').
```

| word | share | note |
|---|---|---|
| at | 0.34% | `at home`, `at six` |
| from | 0.24% |  |
| about | 0.34% |  |
| up | 0.34% |  |
| out | 0.35% |  |
| by | 0.15% |  |
| down | 0.14% |  |
| back | 0.19% |  |

**A2**

```prolog
a2(e_over,    'over',    'above; finished',                 '〜の上に・終わって').
a2(e_off,     'off',     'away from; not on',               '離れて・(電気などが)切れて').
a2(e_into,    'into',    'to the inside of',                '〜の中へ').
a2(e_away,    'away',    'to another place, at a distance', '離れて・あちらへ').
a2(e_around,  'around',  'on every side; roughly',          '〜の周りに・約').
a2(e_through, 'through', 'in one side and out the other',   '〜を通って').
a2(e_under,   'under',   'below',                           '〜の下に').
a2(e_before,  'before',  'earlier than',                    '〜の前に').
a2(e_after,   'after',   'later than',                      '〜の後に').
a2(e_until,   'until',   'up to the time',                  '〜まで').
a2(e_since,   'since',   'from that time until now',        '〜以来').
a2(e_between, 'between', 'in the space of two',             '〜の間に').
a2(e_behind,  'behind',  'at the back of',                  '〜の後ろに').
a2(e_near,    'near',    'a short way from',                '〜の近くに').
```

| word | share | note |
|---|---|---|
| over | 0.12% |  |
| off | 0.11% |  |
| into | 0.09% |  |
| away | 0.08% |  |
| around | 0.07% |  |
| through | 0.05% |  |
| under | 0.03% |  |
| before | 0.08% |  |
| after | 0.08% |  |
| until | 0.04% | `till` as a second form of the same item |
| since | 0.04% |  |
| between | 0.02% |  |
| behind | 0.02% |  |
| near | 0.01% |  |

**B1**

```prolog
b1(e_against, 'against', 'in opposition to; touching',  '〜に反対して・〜にもたれて').
b1(e_along,   'along',   'following the length of',     '〜に沿って').
b1(e_across,  'across',  'from one side to the other',  '〜を横切って').
b1(e_within,  'within',  'inside, not beyond',          '〜以内に').
b1(e_past,    'past',    'beyond; the time before now', '〜を過ぎて・過去').
b1(e_except,  'except',  'but not',                     '〜を除いて').
b1(e_forward, 'forward', 'towards the front',           '前へ').
```

| word | share | note |
|---|---|---|
| against | 0.02% |  |
| along | 0.02% |  |
| across | 0.01% |  |
| within | 0.01% |  |
| past | 0.01% |  |
| except | 0.01% |  |
| forward | 0.01% |  |


## Group D: Joining, comparing, and how sure (35 rows, 3.49 points)

Conjunctions, comparison, and the adverbs of degree and certainty
that dialogue is made of.

**A1**

```prolog
a1(e_if,      'if',      'on condition that',               'もし〜なら').
a1(e_as,      'as',      'in the role of; in the same way', '〜として・〜のように').
a1(e_or,      'or',      'one of two',                      'または・それとも').
a1(e_than,    'than',    'compared with',                   '〜より').
a1(e_because, 'because', 'for the reason that',             'なぜなら・〜だから').
a1(e_then,    'then',    'after that; at that time',        'それから・その時').
a1(e_now,     'now',     'at this time',                    '今').
a1(e_just,    'just',    'only; a moment ago',              'ちょうど・ただ〜だけ').
a1(e_really,  'really',  'in fact; very',                   '本当に').
a1(e_too,     'too',     'also; more than is wanted',       '〜も・〜すぎる').
a1(e_only,    'only',    'no more than',                    '〜だけ').
a1(e_more,    'more',    'a larger amount',                 'もっと').
a1(e_much,    'much',    'a large amount',                  'たくさん(数えられないもの)').
a1(e_well,    'well',    'in a good way',                   '上手に・よく').
```

| word | share | note |
|---|---|---|
| if | 0.36% |  |
| as | 0.25% |  |
| or | 0.17% |  |
| than | 0.08% |  |
| because | 0.12% |  |
| then | 0.18% |  |
| now | 0.32% |  |
| just | 0.46% |  |
| really | 0.16% |  |
| too | 0.14% |  |
| only | 0.12% |  |
| more | 0.14% |  |
| much | 0.10% |  |
| well | 0.30% | also the spoken `well...`, ええと; one item, gloss names the adverb |

**A2**

```prolog
a2(e_most,     'most',     'the largest amount',                    '最も・ほとんどの').
a2(e_less,     'less',     'a smaller amount',                      'より少ない').
a2(e_even,     'even',     'more than expected',                    '〜でさえ').
a2(e_also,     'also',     'as well',                               '〜も・また').
a2(e_yet,      'yet',      'until now, in questions and negatives', 'まだ・もう').
a2(e_while,    'while',    'during the time that',                  '〜する間に').
a2(e_probably, 'probably', 'almost certainly',                      'たぶん').
a2(e_better,   'better',   'more good',                             'より良い').
a2(e_best,     'best',     'most good',                             '最も良い').
a2(e_later,    'later',    'after this time',                       '後で').
a2(e_tonight,  'tonight',  'this evening',                          '今夜').
```

| word | share | note |
|---|---|---|
| most | 0.04% |  |
| less | 0.01% |  |
| even | 0.10% |  |
| also | 0.04% |  |
| yet | 0.04% | まだ in a negative, もう in a question |
| while | 0.04% |  |
| probably | 0.03% |  |
| better | 0.07% | `good` comparative; AGID files it under good as an adjective, which is not counted |
| best | 0.04% |  |
| later | 0.03% |  |
| tonight | 0.03% |  |

**B1**

```prolog
b1(e_least,      'least',      'the smallest amount',       '最も少ない').
b1(e_though,     'though',     'in spite of that',          '〜だけれども').
b1(e_whether,    'whether',    'if, one way or the other',  '〜かどうか').
b1(e_rather,     'rather',     'more willingly; quite',     'むしろ・かなり').
b1(e_worse,      'worse',      'more bad',                  'より悪い').
b1(e_completely, 'completely', 'in every way',              '完全に').
b1(e_totally,    'totally',    'completely',                'まったく').
b1(e_seriously,  'seriously',  'in a serious way; really?', '真剣に・本気で').
b1(e_obviously,  'obviously',  'clearly',                   '明らかに').
b1(e_forever,    'forever',    'for all time',              '永遠に').
```

| word | share | note |
|---|---|---|
| least | 0.02% |  |
| though | 0.02% |  |
| whether | 0.01% |  |
| rather | 0.01% |  |
| worse | 0.01% |  |
| completely | 0.01% |  |
| totally | 0.01% |  |
| seriously | 0.01% |  |
| obviously | 0.01% |  |
| forever | 0.01% |  |


## Group E: The commonest content words B1 left out (66 rows, 3.03 points)

Content words B1 did not take, ranked high by dialogue. Several bring
their inflections with them through AGID, which the share includes.

**A1**

```prolog
a1(e_get,     'get',     'to receive; to become',      '手に入れる・〜になる').
a1(e_like,    'like',    'to enjoy; similar to',       '好きだ・〜のような').
a1(e_thing,   'thing',   'an object, not named',       'もの・こと').
a1(e_way,     'way',     'a road; how it is done',     '道・方法').
a1(e_little,  'little',  'small',                      '小さい・少し').
a1(e_kid,     'kid',     'a child',                    '子ども').
a1(e_dad,     'dad',     'father, said by a child',    'お父さん').
a1(e_mom,     'mom',     'mother, said by a child',    'お母さん').
a1(e_mr,      'mr.',     'title before a man\'s name', '〜さん(男性)').
a1(e_english, 'english', 'the language of England',    '英語').
```

| word | share | note |
|---|---|---|
| get | 0.74% | brings `got`, `gets`, `getting` with it: 0.71% together |
| like | 0.43% | verb and preposition in one token; one item, gloss names both |
| thing | 0.17% | brings `things` |
| way | 0.14% |  |
| little | 0.12% |  |
| kid | 0.07% | brings `kids` |
| dad | 0.05% |  |
| mom | 0.05% | `mum` as a second form |
| mr. | 0.09% | the token arrives as `mr.` and `mr`; the frequency import must be checked to match both |
| english | 0.01% |  |

**A2**

```prolog
a2(e_lot,        'lot',        'a large amount',                         'たくさん').
a2(e_bit,        'bit',        'a small piece',                          '少し').
a2(e_kind,       'kind',       'a type; nice to people',                 '種類・親切な').
a2(e_guy,        'guy',        'a man',                                  '男・やつ').
a2(e_sir,        'sir',        'polite word to a man',                   '(男性への敬称)').
a2(e_lady,       'lady',       'a woman, politely',                      '女性・ご婦人').
a2(e_gentleman,  'gentleman',  'a man, politely',                        '紳士').
a2(e_second,     'second',     'after the first; a short moment',        '二番目の・秒').
a2(e_part,       'part',       'a piece of the whole',                   '部分').
a2(e_stuff,      'stuff',      'things, not named',                      'もの・こと').
a2(e_crazy,      'crazy',      'not sensible',                           'おかしい・狂った').
a2(e_party,      'party',      'a social gathering',                     'パーティー').
a2(e_set,        'set',        'to put in place',                        '置く・設定する').
a2(e_story,      'story',      'a telling of events',                    '話・物語').
a2(e_able,       'able',       'can do it',                              '〜できる').
a2(e_dear,       'dear',       'loved',                                  '親愛なる').
a2(e_sound,      'sound',      'a thing heard',                          '音').
a2(e_song,       'song',       'music with words',                       '歌').
a2(e_kiss,       'kiss',       'to touch with the lips',                 'キスする').
a2(e_film,       'film',       'a movie',                                '映画').
a2(e_girlfriend, 'girlfriend', 'a woman someone is dating',              '彼女・ガールフレンド').
a2(e_boyfriend,  'boyfriend',  'a man someone is dating',                '彼氏・ボーイフレンド').
a2(e_cute,       'cute',       'pretty, in a small way',                 'かわいい').
a2(e_wine,       'wine',       'drink made from grapes',                 'ワイン').
a2(e_lovely,     'lovely',     'very nice',                              'すてきな').
a2(e_mrs,        'mrs.',       'title before a married woman\'s name',   '〜さん(既婚女性)').
a2(e_dr,         'dr.',        'title before a doctor\'s name',          '〜先生(医師・博士)').
a2(e_whatever,   'whatever',   'anything at all; I don\'t care',         '何でも・どうでもいい').
a2(e_shut,       'shut',       'to close',                               '閉める').
a2(e_honey,      'honey',      'sweet food made by bees; a loved one',   'はちみつ・あなた(呼びかけ)').
a2(e_french,     'french',     'of France',                              'フランスの・フランス語').
a2(e_american,   'american',   'of the United States',                   'アメリカの・アメリカ人').
a2(e_tv,         'tv',         'television',                             'テレビ').
a2(e_christmas,  'christmas',  '25 December',                            'クリスマス').
a2(e_date,       'date',       'a day of the month; a romantic meeting', '日付・デート').
a2(e_third,      'third',      'after the second',                       '三番目の').
a2(e_test,       'test',       'an exam',                                'テスト').
```

| word | share | note |
|---|---|---|
| lot | 0.06% | `a lot of` |
| bit | 0.04% | `a bit` |
| kind | 0.05% | two senses in one token |
| guy | 0.12% | brings `guys` |
| sir | 0.09% |  |
| lady | 0.03% | brings `ladies` |
| gentleman | 0.01% | `gentlemen` as an inflection |
| second | 0.03% |  |
| part | 0.03% |  |
| stuff | 0.03% |  |
| crazy | 0.03% |  |
| party | 0.02% |  |
| set | 0.02% |  |
| story | 0.02% |  |
| able | 0.02% | `be able to` |
| dear | 0.02% |  |
| sound | 0.03% | brings `sounds` |
| song | 0.01% |  |
| kiss | 0.01% |  |
| film | 0.01% |  |
| girlfriend | 0.01% |  |
| boyfriend | 0.01% |  |
| cute | 0.01% |  |
| wine | 0.01% |  |
| lovely | 0.01% |  |
| mrs. | 0.02% |  |
| dr. | 0.02% |  |
| whatever | 0.02% |  |
| shut | 0.02% | `shut up` is most of it |
| honey | 0.02% | most of the share is the second sense |
| french | 0.01% |  |
| american | 0.01% |  |
| tv | 0.01% |  |
| christmas | 0.01% |  |
| date | 0.01% |  |
| third | 0.01% |  |
| test | 0.01% |  |

**B1**

```prolog
b1(e_truth,           'truth',           'what is true',                   '真実').
b1(e_shoot,           'shoot',           'to fire a gun',                  '撃つ').
b1(e_couple,          'couple',          'two; two people together',       '二、三の・カップル').
b1(e_fact,            'fact',            'something true',                 '事実').
b1(e_captain,         'captain',         'the person in charge of a ship', '船長・キャプテン').
b1(e_earth,           'earth',           'the world we live on',           '地球').
b1(e_sense,           'sense',           'meaning; feeling',               '意味・感覚').
b1(e_million,         'million',         '1,000,000',                      '百万').
b1(e_secret,          'secret',          'something kept hidden',          '秘密').
b1(e_fault,           'fault',           'a mistake that is your doing',   '責任・過ち').
b1(e_drop,            'drop',            'to let fall',                    '落とす').
b1(e_officer,         'officer',         'a police officer',               '警官・役員').
b1(e_forgive,         'forgive',         'to stop being angry at',         '許す').
b1(e_born,            'born',            'starting life',                  '生まれた').
b1(e_cop,             'cop',             'a police officer, spoken',       '警官').
b1(e_congratulations, 'congratulations', 'said for good news',             'おめでとう').
b1(e_area,            'area',            'a part of a place',              '地域').
b1(e_attention,       'attention',       'careful notice',                 '注意').
b1(e_handle,          'handle',          'to deal with',                   '扱う・対処する').
```

| word | share | note |
|---|---|---|
| truth | 0.02% |  |
| shoot | 0.03% | brings `shot` |
| couple | 0.02% |  |
| fact | 0.02% |  |
| captain | 0.02% |  |
| earth | 0.01% |  |
| sense | 0.01% |  |
| million | 0.01% |  |
| secret | 0.01% |  |
| fault | 0.01% |  |
| drop | 0.01% |  |
| officer | 0.01% |  |
| forgive | 0.01% |  |
| born | 0.01% |  |
| cop | 0.02% | brings `cops` |
| congratulations | 0.01% |  |
| area | 0.01% |  |
| attention | 0.01% |  |
| handle | 0.01% |  |


## Group F: Spoken words: one ruling for the group (20 rows, 2.08 points)

Greetings, answers and the noises of conversation. *yes*, *please*,
*sorry*, *hello* would be taught anyway and are listed here only because
they are spoken words; the ruling wanted is on the rest: hesitation
sounds (*uh*, *um*), and the spoken spellings *gonna*, *wanna*, *gotta*,
*'cause*. Teaching them to be **read** is the proposal: a learner meets
them in subtitles and messages.

**A1**

```prolog
a1(e_yes,    'yes',    'the answer that agrees',    'はい').
a1(e_please, 'please', 'asking politely',           'お願いします').
a1(e_sorry,  'sorry',  'said to apologise',         'ごめんなさい').
a1(e_hello,  'hello',  'a greeting',                'こんにちは').
a1(e_hi,     'hi',     'a greeting, casual',        'やあ').
a1(e_bye,    'bye',    'said when leaving',         'じゃあね').
a1(e_okay,   'okay',   'all right',                 'オーケー・大丈夫').
a1(e_oh,     'oh',     'surprise or understanding', 'ああ・おお').
a1(e_yeah,   'yeah',   'yes, casual',               'うん').
a1(e_hey,    'hey',    'to get attention',          'ねえ・おい').
```

| word | share | note |
|---|---|---|
| yes | 0.23% | outside the group's ruling: pairs with e_no |
| please | 0.12% |  |
| sorry | 0.11% |  |
| hello | 0.06% |  |
| hi | 0.04% |  |
| bye | 0.03% | `goodbye` as a second form |
| okay | 0.27% | `ok` and `alright` as second forms |
| oh | 0.32% |  |
| yeah | 0.28% |  |
| hey | 0.16% |  |

**A2**

```prolog
a2(e_wow,   'wow',     'surprise',                'わあ').
a2(e_huh,   'huh',     'asking to hear again',    'え？').
a2(e_uh,    'uh',      'hesitation',              'えっと').
a2(e_um,    'um',      'hesitation',              'えっと').
a2(e_ah,    'ah',      'understanding or relief', 'ああ').
a2(e_whoa,  'whoa',    'stop; surprise',          'おっと').
a2(e_gonna, 'gonna',   'going to, spoken',        '〜するつもり(口語)').
a2(e_wanna, 'wanna',   'want to, spoken',         '〜したい(口語)').
a2(e_gotta, 'gotta',   'have got to, spoken',     '〜しなきゃ(口語)').
a2(e_cause, '\'cause', 'because, spoken',         'だって(口語)').
```

| word | share | note |
|---|---|---|
| wow | 0.02% |  |
| huh | 0.04% |  |
| uh | 0.08% | with `um` and `hmm`, the same gloss; a learner gains nothing by being asked them |
| um | 0.03% |  |
| ah | 0.03% |  |
| whoa | 0.02% |  |
| gonna | 0.16% | written `going to`; a reader meets it in subtitles and messages |
| wanna | 0.03% |  |
| gotta | 0.03% |  |
| 'cause | 0.02% |  |


## Group G: Swearing: one ruling for the group (8 rows, 0.22 points)

For recognition only, and a ruling for the whole group: yes, no, or
some. The engine has no register flag, so a yes means they are asked like
any other word. Leaving them out costs 0.22 points.

**B1**

```prolog
b1(e_hell,    'hell',    'a curse; very',              'くそ・地獄').
b1(e_damn,    'damn',    'a mild curse',               'くそっ').
b1(e_shit,    'shit',    'a strong curse',             'くそ').
b1(e_fuck,    'fuck',    'the strongest common curse', '(強い罵り言葉)').
b1(e_ass,     'ass',     'the bottom; a fool',         '尻・ばか').
b1(e_bitch,   'bitch',   'an insult to a woman',       '(女性への侮辱語)').
b1(e_bastard, 'bastard', 'an insult',                  '(侮辱語)').
b1(e_idiot,   'idiot',   'a stupid person',            'ばか').
```

| word | share | note |
|---|---|---|
| hell | 0.04% | the rows are here so the choice is yours: teach to recognise, not to say |
| damn | 0.03% |  |
| shit | 0.04% |  |
| fuck | 0.07% | with `fucking` 0.07% |
| ass | 0.01% |  |
| bitch | 0.01% |  |
| bastard | 0.01% |  |
| idiot | 0.01% |  |

