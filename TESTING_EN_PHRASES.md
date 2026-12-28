# Testing the English phrase practice

For a tester who reads Japanese. About 30 minutes. You are testing two
things: **the program** (does it behave) and **the phrases** (are the
English and the Japanese right). Please use a real terminal window, not a
pipe or a recording: the live countdown only exists there.

## Set up

```sh
git checkout phrase-practice-time-attack
./langpop --deps                          # Poplog is the only requirement
./langpop --user tester --lang en
```

Answer the questions as you like (enter to skip them). The teacher is Mr
Hill. Sound is not needed for this test.

## Part 1: practice, no clock

1. Type `:phrases`. You should see seven scenarios with counts.
2. Type `:phrases train`. Ten (or fewer) phrases; the Japanese is the
   question and you pick the English by number.
3. Type `:phrases hotel understand`. Now the English is the question.
4. Press enter at one question: that means "I do not know".
5. Type `:phrases tran` (a typo). It should refuse, not guess.

## Part 2: the time attack

1. `:attack train` — 8 seconds a phrase. Watch the line above the prompt
   count down. Answer some quickly, let some run out.
2. When it runs out the question should end **by itself** and ask for
   enter. Type some letters *before* it runs out, then wait: they must not
   become the answer to the next question.
3. `:attack 4 food say` — tighter. Is 4 seconds possible? Is 8 too easy?
4. After the round, `:attack 4 food say` again: the phrases you missed
   should come first.
5. Answer correctly but after the time is up: it must count as wrong.

## Part 3: replying

1. `:phrases`. Six scenarios should say how many phrases they have "to
   reply with"; `street` has none.
2. `:phrases shop reply`. The question is now English, something a clerk
   says to you, and the four options are things to say back.
3. `:attack 5 food reply`. Five seconds to answer a waiter.
4. `:phrases street reply` should say there are no replies there.
5. Miss one on purpose: the summary should show what was said and the
   answer under it.

## Part 4 (optional): the same over the network

This is what a phone app will use. In one window:

```sh
./langpop server --port 7801
```

and in another:

```sh
./langpop client --port 7801 --user tester --lang en
```

Run `:attack 4 train` again. It should look and behave the same as Part
2 (and `:attack 5 shop reply` as Part 3). If it feels *stricter* or *looser* than Part 2 at the same number of
seconds, say so: the server is doing the timing here and takes the
network delay off.

## Things to tell me

- **Speed.** What default feels right (8 s)? What is realistic for a
  Japanese speaker on a first try? On the third?
- **Screen.** Does the countdown redraw cleanly, or leave junk? Say which
  terminal (Terminal.app, iTerm, VS Code...). A stray `: ` at the prompt
  is known and not new.
- **Wording.** Is each Japanese instruction line natural? ("話す：なんと言
  いますか。" "意味：この文の意味はどれですか。")
- **Direction.** Which is harder for you, saying or understanding? Does
  "say it" (Japanese shown, pick the English) feel like real speaking?
- **Replying.** Does `reply` feel closer to a real conversation than
  `say`? Is reading four English answers in 5 seconds fair?
- **Wrong options.** Is any wrong option so absurd it gives the answer
  away, or so similar it is unfair?
- Anything that crashes: copy the screen.

## The phrases (please mark any that are wrong)

Neither list has been reviewed by a native speaker. For each: is the
English what a person would actually say, and does the Japanese mean the
same thing? Some are what the traveller says, some what is said *to*
them.

| scenario | English | Japanese |
| --- | --- | --- |
| basics | Excuse me. | すみません |
| basics | Thank you very much. | ありがとうございます |
| basics | Could you say that again? | もう一度言ってください |
| basics | Could you speak more slowly? | もっとゆっくり話してください |
| basics | I do not understand. | わかりません |
| basics | Does anyone speak Japanese? | 日本語を話せる人はいますか |
| street | Where is the bathroom? | トイレはどこですか |
| street | Where is the station? | 駅はどこですか |
| street | Turn right at the corner. | 角を右に曲がってください |
| street | Turn left at the light. | 信号を左に曲がってください |
| street | Go straight ahead. | まっすぐ行ってください |
| street | Is it far from here? | ここから遠いですか |
| train | Which platform is it? | 何番線ですか |
| train | It leaves from platform three. | 三番線から出ます |
| train | One ticket to London, please. | ロンドンまで切符を一枚ください |
| train | Does this train go to the airport? | この電車は空港に行きますか |
| train | Where do I change trains? | どこで乗り換えますか |
| train | What time is the next train? | 次の電車は何時ですか |
| hotel | I would like to check in. | チェックインをお願いします |
| hotel | I have a reservation. | 予約があります |
| hotel | May I see your passport? | パスポートを見せていただけますか |
| hotel | Could I have the room key? | 部屋の鍵をください |
| hotel | What time is breakfast? | 朝食は何時ですか |
| hotel | What time is check-out? | チェックアウトは何時ですか |
| food | A table for two, please. | 二人です |
| food | Could I see the menu? | メニューを見せてください |
| food | I will have this one. | これをください |
| food | Could I have some water? | 水をください |
| food | Could I have the bill? | お会計をお願いします |
| food | For here or to go? | 店内ですか、お持ち帰りですか |
| shop | How much is this? | これはいくらですか |
| shop | Can I pay by card? | カードで払えますか |
| shop | Cash or card? | 現金ですか、カードですか |
| shop | Do you need a bag? | 袋はいりますか |
| help | Please help me. | 助けてください |
| help | Where is the hospital? | 病院はどこですか |
| help | I have lost my passport. | パスポートをなくしました |
| help | Please call the police. | 警察を呼んでください |
| basics | Where are you from? | どこから来ましたか |
| basics | I am from Japan. | 日本から来ました |
| basics | Do you speak English? | 英語を話せますか |
| basics | I speak a little English. | 英語を少し話せます |
| basics | Is this your first time here? | ここは初めてですか |
| basics | Yes, it is my first time. | はい、初めてです |
| basics | What is the purpose of your visit? | 訪問の目的は何ですか |
| basics | I am here for sightseeing. | 観光で来ました |
| train | Where are you travelling to? | どちらまで行きますか |
| train | To London, please. | ロンドンまでお願いします |
| train | Single or return? | 片道ですか、往復ですか |
| train | A return ticket, please. | 往復切符をお願いします |
| hotel | Here you are. | はい、どうぞ |
| hotel | How many nights are you staying? | 何泊しますか |
| hotel | Three nights. | 三泊です |
| hotel | Do you have a reservation? | 予約はありますか |
| hotel | Yes, the name is Tanaka. | はい、田中です |
| food | To go, please. | 持ち帰りでお願いします |
| food | How many people? | 何名様ですか |
| food | There are four of us. | 四人です |
| food | Are you ready to order? | ご注文はお決まりですか |
| food | We need a little more time. | もう少し時間をください |
| food | Anything to drink? | お飲み物はいかがですか |
| food | Just water, please. | 水だけでお願いします |
| food | How was everything? | お食事はいかがでしたか |
| food | It was delicious, thank you. | おいしかったです。ありがとう |
| shop | Card, please. | カードでお願いします |
| shop | No bag, thank you. | 袋はいりません |
| shop | Can I help you find anything? | 何かお探しですか |
| shop | I am just looking, thank you. | 見ているだけです |
| help | Are you all right? | 大丈夫ですか |
| help | No, I need a doctor. | いいえ、医者が必要です |
| help | What is wrong? | どうしましたか |
| help | I feel sick. | 気分が悪いです |

### The exchanges (for `reply`)

For each row: would a person really answer that way? And is there any
OTHER reply in this table that would also be a fair answer to the same
line? That matters: the wrong options are taken from the other replies,
so one that fits is a right answer the program marks wrong.

| scenario | said to you | you say back |
| --- | --- | --- |
| basics | Where are you from? | I am from Japan. |
| basics | Do you speak English? | I speak a little English. |
| basics | Is this your first time here? | Yes, it is my first time. |
| basics | What is the purpose of your visit? | I am here for sightseeing. |
| train | Where are you travelling to? | To London, please. |
| train | Single or return? | A return ticket, please. |
| hotel | May I see your passport? | Here you are. |
| hotel | How many nights are you staying? | Three nights. |
| hotel | Do you have a reservation? | Yes, the name is Tanaka. |
| food | For here or to go? | To go, please. |
| food | How many people? | There are four of us. |
| food | Are you ready to order? | We need a little more time. |
| food | Are you ready to order? | Just water, please. |
| food | Anything to drink? | Just water, please. |
| food | Anything to drink? | We need a little more time. |
| food | How was everything? | It was delicious, thank you. |
| shop | Cash or card? | Card, please. |
| shop | Do you need a bag? | No bag, thank you. |
| shop | Can I help you find anything? | I am just looking, thank you. |
| help | Are you all right? | No, I need a doctor. |
| help | Are you all right? | I feel sick. |
| help | What is wrong? | I feel sick. |

Write corrections as `English → better English`, or `Japanese → better
Japanese`. The files are `graph/en/travel.pl`, one line per phrase.
