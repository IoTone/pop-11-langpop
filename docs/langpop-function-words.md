# The function-word tranche

**Done, 2026-11-01.** All 33 rows are in `graph/en/a1.pl`. This page is
kept as the argument for them, and the decisions it reserved are recorded
at the bottom under [What was decided](#what-was-decided).

What it bought, measured: `coverage(reading, _)` went from **17% of the
corpus to 55%**, from 33 items. The 519 content words above them carry
13.57% between them. `coverage(reading, 0.95)` at B1 is now short by 40
points rather than 78, and the rest of that gap is thousands of words
rather than a rule.

The /ð/ edges came free, as predicted: `import --source cmudict` wrote
`requires(e_they, s_th_v)`, `requires(e_this, s_th_v)`,
`requires(e_that, s_th_v)`, `requires(e_there, s_th_v)` and
`requires(e_with, s_th_v)` from CMUdict's `DH`, with no hand-written
edges. The pre-school contrast those point at had three nouns exercising
it -- *father*, *mother*, *brother* -- and now sits under five words a
learner cannot avoid in one sentence.

---

*The original queue follows, unedited.*

**What was being asked:** mark each row `yes`, `no`, or `reword`. The rows
you keep, I wire in -- id, level, forms, `requires` edges, and the
re-import that attaches pronunciation and frequency. The rows you reject
cost nothing, because none of this is written anywhere the engine reads.

The source is `import.p --source frequency --lang en --gap`, run against
`en_50k.txt` (OpenSubtitles, 50,000 entries, 725,119,374 tokens).

> **Note, 2026-10-31.** The baseline below is out of date and the
> argument is not. `graph/en/a1.pl` held 100 words when this was
> written and holds 519 now, so the graph answers 13.57% of the corpus
> rather than 5.60%. Nothing on this page was taken: the second tranche
> was content words only, and not one of its rows appears in any group
> here -- the six question words it added are the six this queue does
> not hold, `what` being the seventh and still here. So each row's own
> *share* is unchanged, being a fact about the corpus; the `if-added`
> totals in the table at the end are **understated** by about the eight
> points the tranche bought, because they were computed up from 5.60%.

---

## Why this tranche exists

`graph/en/a1.pl` holds 100 words. Every one of them is a content word --
*people*, *water*, *remember*, *beautiful*. `very` is the only member of
a closed class in the list.

Not one of the fifty most frequent words in English is in the graph.

That is what the 5.60% means. The 111 English words the graph answers
for carry 5.60% of subtitle dialogue, and the reason is not that the list
is short. It is that the list is made entirely of the words that
frequency lists put in the long tail. A hundred content words is a
hundred content words; a hundred of the *commonest* words would be about
half the corpus.

The ladder already depends on fixing this. `coverage(reading, 0.95)` is a
B1 exit criterion, `coverage(reading, 0.98)` is B2, and
`coverage(listening, 0.95)` is B2 as well. None of them is reachable
through content words at any list length. A learner who knows five
thousand nouns and no articles reads nothing.

**What the tranche buys:** the 36 words below take the graph from 5.60%
to 44.24% of the corpus -- thirty-nine points, from thirty-three items.
The caveat from the gap report still applies: OpenSubtitles is
dialogue, so these ranks suit `coverage(listening, _)` and are a proxy
for reading.

---

## Group A -- the people in the sentence (13 rows)

These translate. The teachable fact is not the translation; it is that
English requires the pronoun where Japanese drops it, and that `あなた`
is avoided in Japanese exactly where English says *you* most. The gloss
carries that.

```prolog
a1(e_i,     'I',     'the person speaking',              '私').
a1(e_you,   'you',   'the person spoken to',             'あなた').
a1(e_me,    'me',    'the person speaking, as object',   '私を・私に').
a1(e_my,    'my',    'belonging to the speaker',         '私の').
a1(e_your,  'your',  'belonging to the one spoken to',   'あなたの').
a1(e_we,    'we',    'the speaker and others',           '私たち').
a1(e_he,    'he',    'a male person already mentioned',  '彼').
a1(e_she,   'she',   'a female person already mentioned','彼女').
a1(e_they,  'they',  'people already mentioned',         '彼ら・それら').
a1(e_this,  'this',  'the thing near the speaker',       'これ・この').
a1(e_that,  'that',  'the thing away from the speaker',  'それ・あれ').
a1(e_here,  'here',  'the place the speaker is',         'ここ').
a1(e_there, 'there', 'a place away from the speaker',    'そこ・あそこ').
```

`requires(e_my, e_i)` and `requires(e_your, e_you)` are the edges I would
add; *this/that* and *here/there* I would leave unordered, because
neither is a prerequisite for the other and the こ/そ/あ series a Japanese
speaker already has makes both available at once.

The /ð/ edges come free. CMUdict gives `DH` to `the`, `this`, `that`,
`they`, `there` and `with`, and `import.p --source cmudict` turns that
into `requires(Id, s_th_v)` by rule -- no hand-written edges needed.

Which is worth stopping on. The pre-school contrast *this, those* has
existed since the first commit, and the only words exercising it were
*father*, *mother*, *brother* -- three nouns a learner can route around
for years. It is about to sit under six words they cannot avoid in a
single sentence. The sound contrasts were built before there was anything
frequent enough to make them matter, and this tranche is where that
groundwork gets paid.

---

## Group B -- the frame (6 rows)

These map onto particles, badly and many-to-many, which is why they are
the error class they are. The gloss is deliberately one sense, the
commonest, not a list.

```prolog
a1(e_to,   'to',   'towards, or the direction of',   'に・へ').
a1(e_of,   'of',   'belonging to, or part of',       'の').
a1(e_in,   'in',   'inside',                         'の中に').
a1(e_on,   'on',   'resting on top of',              'の上に').
a1(e_for,  'for',  'intended for, or on behalf of',  'のために').
a1(e_with, 'with', 'together with, or using',        'と・で').
```

**The objection to this group, stated rather than hidden:** a
preposition with one gloss is a half-truth, and the half that is missing
is where learners actually fail -- *in* the morning but *on* Monday, and
nothing in `'の中に'` predicts that. My position is that the one-sense
gloss is still worth having at A1, because a student who cannot read *to*
at all is not helped by being told it is complicated; and that the
collocations belong to A2 as `pattern` items, where they can be asked
about rather than merely glossed. If you would rather these wait for the
pattern work, cut the group and the tranche drops about 6.5 points.

---

## Group C -- joining, asking, refusing (8 rows)

```prolog
a1(e_and,  'and',  'joining two things',              'と・そして').
a1(e_but,  'but',  'joining two things that disagree','でも・しかし').
a1(e_so,   'so',   'and therefore',                   'だから').
a1(e_what, 'what', 'asking which thing',              '何').
a1(e_all,  'all',  'every one of them',               '全部').
a1(e_no,   'no',   'the answer that refuses',         'いいえ').
a1(e_not,  'not',  'making a sentence negative',      '〜ない').
a1(e_can,  'can',  'is able to',                      '〜できる').
```

`and` is worth a note: `と` joins nouns and `そして` joins clauses, and
English *and* does both jobs with one word. That asymmetry runs the
opposite way from most of this list, where English makes a distinction
Japanese does not. It is a gloss note, not a second item.

`no` against `not` is a real confusion and the two rows are adjacent on
purpose.

---

## The six that need a decision I should not make alone

### `the` and `a` -- there is no translation, and the cell wants one

Japanese has no articles. There is no word to put in the `GlossJa`
column, and `'冠詞'` ("article") is the name of the category, not the
meaning -- it tells a student what grammarians call the thing they cannot
use.

This is the precedent the graph has not set. Three ways out:

1. **Prose in the Japanese cell.** `a1(e_the, 'the', 'the one we both
   know about', '話し手と聞き手が既に知っているもの')`. Cheapest, no schema
   change, and it makes the column mean two different things in two
   different rows -- a translation here, a paragraph there.

2. **A new item kind.** `item(e_the, function, en, a1, own(a1_list))`
   with its own `note/2`. Accurate, and it is a schema change plus
   `--check` work plus a question about what else becomes a `function`.

3. **`pattern` items, which already exist.** An article is only learnable
   in a frame. `p_a_noun` as `'a ___'` against `p_the_noun` as
   `'the ___'`, glossed *"a dog -- any dog, you do not know which"* and
   *"the dog -- that dog, we both know which"*, each `requires` a noun
   already in the list. The kind exists, `graph/ja/items.pl` uses it for
   exactly this reason, and the DCG work it anticipates would make the
   pair askable rather than only readable.

**My recommendation is (3), with (1) as the fallback.** The argument for
it is the one `graph/ja/items.pl:108` already makes: a pattern is an item
too, and it requires the words it needs to be demonstrated with. *The*
and *a* are not vocabulary; they are a choice made about a noun, and the
item should have the noun in it.

The cost is that a `pattern` carries no `latin` form, so
`imp_en_forms()` will not find it and the frequency importer will not
enrich it -- which means **articles as patterns do not count toward
coverage**, and that is 5.14 points of the thirty-nine.  Either coverage learns
to credit a pattern for the words it frames, or articles stay words and
take option (1). That is the real decision, and it is yours.

### `it` -- the same problem, less famous

*It's raining.* 雨が降っている. There is no pronoun in the Japanese and
there cannot be one; English needs a subject in a slot where the sentence
has no subject to put there. `'それ'` is right for *it* the referring
pronoun and silently wrong for the dummy *it*, which in dialogue is most
of the 1.88%.

Proposal: `a1(e_it, 'it', 'a thing already mentioned', 'それ')` as a word
now, and an A2 `pattern` for the weather/time/distance *it* later. Marked
here because glossing it as `それ` alone is a thing I would rather you
agree to than discover.

### `is`, `are`, `was`, `be` -- one word, four rows

The frequency list counts four tokens. English has one verb. Four items
would be a lie about the language that happens to measure correctly;
one item measured wrong, because the importer read
`lp_form_of(i, "latin")` -- a single form per item -- so one `e_be` with
four forms would have collected 0.58% and dropped the 2.21% the other
three carry.

Proposal (**the code change it asked for is done**: both enriching
modes read every `latin` form through `imp_en_forms`, and
`imp_frequency` sums them. It was made for a different multi-form item
-- a written confusion, which has two spellings -- and this row is
waiting on nothing but the gloss decision below):

```prolog
a1(e_be, 'be', 'joining a thing to what it is', '〜です').
form(e_be, latin, 'is').
form(e_be, latin, 'are').
form(e_be, latin, 'was').
```

That is correct on both axes at once -- one item for
`vocabulary(500, read)` to count, four tokens for `coverage` to credit --
and `imp_graph_words()` already walks every form, so the gap report will
stop listing the other three the moment they exist.

That importer change is in, with its own test, so the choice left here
is only whether `be` is one item with four spellings or four flat rows.

### `do` and `have` -- two jobs each

*Do you know?* and *do the dishes*. *I have a car* and *I have eaten*.
The auxiliary and the lexical verb are different things that a frequency
list cannot separate, and the auxiliary is the one carrying the rank in
dialogue.

Proposal: gloss the auxiliary, since that is what the frequency is, and
let the lexical senses arrive as ordinary A2 verbs.

```prolog
a1(e_do,   'do',   'asking or denying, before another verb', '疑問や否定を作る').
a1(e_have, 'have', 'owning, or finishing something',         '持つ・〜した').
```

`have` is the weaker of the two and I am not confident in that cell.

---

## Three I would defer, with reasons

| word | share | why not now |
|---|---|---|
| `just` | 0.46% | Four senses in dialogue (*just now*, *just one*, *just leave*, *just a moment*) and no core. A gloss that covers them is a page. |
| `like` | 0.41% | The rank is inflated by discourse *like*, which is not the verb and should not be taught as it. `like` the verb belongs at A1 as a verb; this row is not that. |
| `get` | 0.40% | The most polysemous word in the list. A gloss that covers the rank would say nothing. |

Deferring all three costs 1.27 points and keeps three bad glosses out of
the graph. They are the rows where a frequency list is most clearly
measuring something other than a word.

## And the rows that are not words at all -- **done**

`'s`, `'t`, `'m`, `'re`, `'ll` and `don` were sitting at the top of the
queue, and would have sat there forever: the tokeniser split *don't*,
and neither half is something anybody can teach.

`--gap` now takes them out and reports them under the table instead:

```
not in the queue, because there is nothing to teach:
  23 tokeniser shards, 6.39% of the corpus -- 's 't 'm don 're 'll 've
  'd didn doesn isn wasn wouldn haven couldn aren ain shouldn weren
  hasn hadn mustn needn
```

Twenty-three, not six, and 6.39% rather than the 5.43% the top forty-six
showed -- the rest were further down the list than the queue reached.

**The first attempt at this was wrong and the way it was wrong matters
here.** The rule was structural -- a leading apostrophe, since no English
word starts with one -- and it found 315 tokens: Irish names split at
the apostrophe (*'brien*, *'neill*, *'connor*), French (*'etat*,
*'amour*), OCR damage (*'ciock*, *'aii*), and clipped words that are
real spoken English: *'em*, *'cause*, *'bout*, *'til*, *'scuse*.

That last group is the problem. `'em` and `'cause` are words a curator
might well want, at a rank a curator should see. Filing them under
"nothing to teach" would have been the report deciding a curation
question on its own, which is the one thing `--gap` exists not to do. So
the rule is now two closed lists, seven tails and sixteen stems, and
anything else carrying an apostrophe stays in the queue where a person
looks at it. The report says so in a line.

The stems are still a judgement, and the report says that too: `don` and
`haven` are real English words whose rank in film dialogue is not about
dons or havens.

---

## What the numbers do

The share column is the gap report's own: what fraction of the corpus
the graph's words account for. The word column is what the list
recognises, which is three higher than the item count because `is`,
`are` and `was` are forms of `be`.

**Updated 2026-10-31.** `graph/en/a1.pl` now holds 519 words, not 100,
and the gap report reads 530 words recognised for **13.57%** of the
corpus. Nothing below was marked or wired: the tranche took content
words only, deliberately, and every row in this queue is still a row in
this queue. The group totals below were computed up from 5.60% and so
understate where they would land today, by about the eight points the
tranche bought; each row's own share is a property of the corpus and has
not moved.

What the tranche settled is the argument rather than the queue. Four
hundred content words bought eight points; the thirteen pronouns in
Group A are worth fifteen on their own, and the twenty-one words the
report now ranks highest are every one of them a row on this page. A
learner who knows five hundred nouns and no articles reads nothing, and
the number says so twice now.

| | words the list knows | corpus share |
|---|---|---|
| when this was written | 111 | 5.60% |
| now, after the second A1 tranche | 530 | 13.57% |
| Group A (13 rows) | 124 | 21.07% |
| plus Group B (6 rows) | 130 | 27.57% |
| plus Group C (8 rows) | 138 | 33.16% |
| plus the six decided items | 147 | 44.24% |
| if articles become patterns instead | 145 | 39.10% |

A1's exit is `vocabulary(500, read)`, so 33 new items does not open the
door; it was never going to. What this changes is `coverage`, which was
the criterion with no path to it at all. Note that Group A alone --
thirteen pronouns, the easiest rows in the queue and the only group with
no objection attached -- is worth more than fifteen points on its own.

## What I do once rows are marked

1. The accepted rows into `graph/en/a1.pl`, in sections, in house style.
2. `requires` edges: `e_my -> e_i`, `e_your -> e_you`, and whatever the
   article decision implies.
3. ~~`imp_frequency` sums every `latin` form of an item, with a test.~~
   Done 2026-10-31, for a written confusion rather than for `be`.
4. ~~The shards note in `--gap`.~~ Done.
5. Re-import `cmudict` and `frequency`, which attaches pronunciation,
   the sound-contrast edges, and the counts coverage reads.
6. `--check` and the full suite, and the coverage figure before and after
   in the commit message.

Nothing in steps 1 through 6 happens before the rows are marked.

---

## What was decided

Asked and answered 2026-11-01. The six rows this page reserved, and the
reasoning given with each:

**`the` and `a`: words, with a rule where the translation goes.** Japanese
has no articles, so the Japanese cell cannot hold a translation; it holds
`特定のものを指す・訳さない` -- *refers to a particular one; not
translated* -- which is itself the fact a Japanese speaker needs. The
alternative was `pattern` items contrasting *the book I showed you*
against *I need a book*, which is truer to how articles are learned and
buys **no reading coverage at all**, a pattern being on the `produce`
channel. 5.14 points against nothing. The contrast still belongs at A2 as
pattern work, and is not written.

**`it`: one word, the gloss carrying both jobs.** The thing already
mentioned, *and* the subject English requires where Japanese has none --
*it* is raining, 雨が降る. The second half of the gloss is the teachable
part: a dropped subject is among the commonest Japanese-speaker errors in
English.

**`be`: four words, with `be` required by the other three.** Each form
carries its own frequency rank and its own question, as every other
inflection the graph teaches does. Folding them into one item would have
hidden the commonest form behind the lemma -- `is` is rank 12 of the
corpus and `be` is rank 44 -- and a student would never be asked for
`was` as such. The edges say they are one verb, so the infinitive comes
first.

**`do` and `have`: the main verb now, the auxiliary at A2 as patterns.**
*To perform an action* and *to possess* are plain translations and go in
for the coverage. Making a question and making a perfect are grammatical
jobs, which is what a `pattern` item is for -- `___ you know?`, `I ___
seen it` -- where they can be asked about instead of mentioned in a
gloss. Those two patterns are A2 work and are not written.

Three things were therefore owed to A2 by this page: the article
contrast, `do` as a question-former, and `have` as a perfect-former.

**Paid, the same day.** Four `pattern` items in `graph/en/a2.pl`:

```prolog
form(p_article_known, latin, '___ book is here').      % the
form(p_article_any,   latin, 'I need ___ book').       % a
form(p_do_question,   latin, '___ you know?').         % do
form(p_have_perfect,  latin, 'I ___ seen it').         % have
```

The article contrast is **two** items, because a learner who can fill
either blank in isolation has not learned the distinction. The two frames
differ in exactly one thing -- whether the speaker and the listener
already share the book -- and that difference is the fact being taught.
They do not require each other: neither is a prerequisite for the other.

Each pattern requires the function word whose job it teaches *and* the
content words of its frame, so nothing can ask a learner to produce a
sentence containing a word they have never seen:

```
  ___ you know?  (pattern, a2, own(function_words))
    turning a statement into a question
    missing(e_do)  missing(e_you)  missing(e_know)
    belief 0.0 on channel produce (mastery is 0.8)
```

The Japanese gloss on each says what Japanese does *instead*, which is
the whole of why these are hard: the first two have no Japanese form at
all (`日本語には冠詞がない`), the third is a particle
(`「か」をつけるところ`) and the fourth a verb ending
(`「〜たことがある」にあたる`).

None of it moves a coverage figure, and that is the point rather than a
shortcoming. A pattern is on the `produce` channel alone, coverage counts
what can be read, and `vocabulary(1000, read)` at A2 still reads 1117:
four patterns are not four words. A count of vocabulary that could be
satisfied by writing grammar frames would be measuring the curator.
