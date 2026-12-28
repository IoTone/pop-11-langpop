#!/bin/sh
# tools/fetch-upstream.sh -- download the reference data the importer reads.
#
# Neither file belongs in the repository and neither is small: JMdict_e is
# about 10MB compressed and 63MB of XML on disk.  They are downloaded into
# a directory you name, used at build time, and never committed.  See
# import.p for why the arrangement is shaped this way.
#
#     tools/fetch-upstream.sh ~/langpop-upstream
#
# JMdict and KANJIDIC2 are the property of the Electronic Dictionary
# Research and Development Group and are distributed under Creative
# Commons Attribution-ShareAlike 4.0:
#
#     https://www.edrdg.org/edrdg/licence.html
#
# The CMU Pronouncing Dictionary is Copyright (C) 1993-2015 Carnegie
# Mellon University and carries a two-clause BSD licence, which is a
# different and more permissive arrangement -- its LICENSE is fetched
# alongside it so that the notice travels with the data.
#
# The frequency list is hermitdave/FrequencyWords, whose README states
# "MIT License for code.  CC-by-sa-4.0 for content." -- two named
# licences partitioning the repository rather than contradicting each
# other, which is the test NGSL failed.  The counts derive from the
# OpenSubtitles corpus (opus.nlpl.eu), which asks for attribution.
#
# AGID (the Automatically Generated Inflection Database), Copyright
# 2000-2014 by Kevin Atkinson, may be used, copied and distributed
# provided its copyright and permission notice appear in supporting
# documentation; its README holds that notice and those of the WordNet
# and UKACD data it derives from, and is kept beside infl.txt.  The
# release is pinned and checked, because SourceForge serves it.
#
# Please read both before doing anything with the files this script
# fetches.  The project's own arrangement -- importing them into a
# build product that is never shipped, so the share-alike stays on
# upstream's layer -- is described in import.p's header, and it is the
# reason the generated graph files are gitignored.

set -e

DEST="${1:-}"
if [ -z "$DEST" ]; then
    echo "usage: $0 <directory>" >&2
    echo "  (a new or empty directory; the files are large and are not committed)" >&2
    exit 2
fi

need() { command -v "$1" || { echo "fetch-upstream: $1 is not installed" >&2; exit 1; }; }
CURL=$(need curl)
GUNZIP=$(need gunzip)
TAR=$(need tar)
if command -v sha256sum >/dev/null; then SHA="sha256sum"
elif command -v shasum >/dev/null; then SHA="shasum -a 256"
else echo "fetch-upstream: neither sha256sum nor shasum is installed" >&2; exit 1
fi

mkdir -p "$DEST"
cd "$DEST"

EDRDG=http://ftp.edrdg.org/pub/Nihongo
CMU=https://raw.githubusercontent.com/cmusphinx/cmudict/master
FREQ=https://raw.githubusercontent.com/hermitdave/FrequencyWords/master
AGID_TAR=agid-2016.01.19.tar.gz
AGID_URL=https://downloads.sourceforge.net/wordlist/$AGID_TAR
AGID_SHA256=15d2d792d309d2dc838bf75d8abcd3feb36708c219dc5158d4fff70b89e601d1

for f in JMdict_e.gz kanjidic2.xml.gz; do
    echo "fetching $f"
    "$CURL" -fsSL -o "$f" "$EDRDG/$f"
    # -k keeps the .gz, so a re-run does not download it again
    "$GUNZIP" -kf "$f"
done

# CMUdict is plain text, and its licence requires the notice to be
# retained -- so it is fetched too, and named so that it sits beside the
# data rather than somewhere a reader has to go looking.
echo "fetching cmudict.dict"
"$CURL" -fsSL -o cmudict.dict "$CMU/cmudict.dict"
"$CURL" -fsSL -o cmudict.LICENSE "$CMU/LICENSE"

# Frequency counts, for coverage/2.  The README carries the licence
# statement, so it is fetched with the data for the same reason
# cmudict's LICENSE is.
echo "fetching en_50k.txt"
"$CURL" -fsSL -o en_50k.txt "$FREQ/content/2018/en/en_50k.txt"
# Japanese has no 50k cut upstream, only the full list -- the OpenSubtitles
# Japanese corpus is small, so read the ranks there with extra salt.
echo "fetching ja_full.txt"
"$CURL" -fsSL -o ja_full.txt "$FREQ/content/2018/ja/ja_full.txt"
"$CURL" -fsSL -o frequencywords.README.md "$FREQ/README.md"

# Inflected forms (said for say), so coverage counts a word's family.
echo "fetching $AGID_TAR"
"$CURL" -fsSL -o "$AGID_TAR" "$AGID_URL"
got=$($SHA "$AGID_TAR")
case "$got" in
    "$AGID_SHA256 "*) ;;
    *) echo "$AGID_TAR: checksum does not match the pinned release" >&2; exit 1 ;;
esac
"$TAR" -xzf "$AGID_TAR" agid-2016.01.19/infl.txt agid-2016.01.19/README
mv agid-2016.01.19/infl.txt agid-infl.txt
mv agid-2016.01.19/README agid.README
rmdir agid-2016.01.19

echo
echo "fetched into $DEST:"
ls -l JMdict_e kanjidic2.xml cmudict.dict cmudict.LICENSE \
      en_50k.txt frequencywords.README.md agid-infl.txt agid.README

cat <<NOTE

Now import.  The kanji come from a rule, the words from the pick list:

  ./langpop import \\
      --source kanjidic --file $DEST/kanjidic2.xml --level n5 --jlpt 4

  ./langpop import \\
      --source jmdict --file $DEST/JMdict_e \\
      --picks graph/ja/picks/n5.pl

Pronunciations and frequencies enrich English items the graph already
has, so they are run per level rather than from a pick list:

  ./langpop import \\
      --source cmudict --file $DEST/cmudict.dict --lang en --level a1

  ./langpop import \\
      --source agid --file $DEST/agid-infl.txt --lang en --level a1

  ./langpop import \\
      --source frequency --file $DEST/en_50k.txt --lang en --level a1

  ./langpop import \\
      --source cmudict --file $DEST/cmudict.dict --lang en --level a1

Run agid before frequency at each level: the frequency import adds the
inflections agid credits (said, went) to their word's count.

Run the kanji import FIRST: the word import draws an edge from a word to
each kanji it contains that the graph already holds, and cannot draw an
edge to a character that is not there yet.

The cmudict one is different in kind -- it creates no items, it adds a
pronunciation and the sound-contrast edges to the English words already
in graph/en/a1.pl -- so it can be run whenever, and it tells you which
contrasts no word at that level exercises.
NOTE
