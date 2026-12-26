# Amendment checks

Phase 6 of `docs/roadmap.md` (paused by MH-2298: a round runs only when the owner files it): each maintenance round checks every act in `INDEX.md` for amendments
published after the version read, and records here what it read, what it found and what it could
not check. Newest round first. An amendment in force means: re-ingest the act, re-extract its
norms, re-check the findings that cite it. `meta.json` notes are rewritten when an act is fetched
again, so the record of each check lives here.

Gazette tables of contents (state, FBiH, Kanton Sarajevo, and from MH-116 Republika Srpska) are read with
`python3 scripts/corpus/gazette_toc.py --gazette bih|fbih|ks|rs --from YEAR --to YEAR --match REGEX …`
(free act lists of sluzbenilist.ba and online.slglasnik.org; one line per matching act, then the issues read per
year). An issue whose page lists no act is checked in its free PDF; where that PDF needs a subscription or
is missing (always, for RS), the script prints the issue as UNCHECKED. `--match .` lists every act, which a round
can dump once (`--cache DIR`) and match offline against every title in `INDEX.md`.

**Constitutional courts.** The FBiH act lists print the judgments of the Constitutional Courts without the law's name
('PRESUDU', 'RJEŠENJE'), so matching titles misses them (MH-238: U-22/16, four laws). Each round also reads the
Constitutional Court of BiH's overviews of rulings on general acts (ustavnisud.ba) and the FBiH court's judgments since
the last round (ustavnisudfbih.ba, `open_page_nw.php?l=hr&pid=N`; when it does not answer, the Internet Archive's copy).

## Each round, after the amendments are applied (MH-510)

Every round runs these steps on the acts it re-ingested; they come with the round, not as separate issues per act:

1. Apply each amending act as `amend.py` edits in `scripts/corpus/amendments/` (or fetch the official consolidation),
   re-split, and run the linter on the acts (`scripts/lint/run.py --issue`).
2. Record the dates: in `meta.json` `validity`, one `provisions` group per amending act with the paragraphs and points
   it changed or inserted, each date known with evidence (`text`, `reckoned`, `gazette`) or `unknown` with
   `decided_by`; never guessed (corpus/README.md "Validity dates"). Run `scripts/corpus/validity.py` and
   `scripts/corpus/validity_lean.py`.
3. Run the delta on the whole round, once:
   `python3 scripts/maintenance/delta.py --issue MH-n --md documentation/maintenance/mh-n.md --json
   documentation/maintenance/mh-n.json --lean BihLaw/Maintenance/MhN.lean` (`docs/method/maintenance.md`, "Maintenance:
   amendments"). Work through its actions: re-extract the norms it names, re-read the findings it lists (resolved:
   `rejected`, "resolved by …"; windows with no common day: `not_genuine_of_endsBefore` after reading; unknown dates:
   no conclusion), and recheck only its `recheck` ledger entries in the round's applicable-analysis record (with an
   `amendment_regression` entry per amended act, `unsupported` where the delta says so). Rebuild the ledger.
4. End with `--strict` passing, and summarise the report in this file's entry for the round.

Bills and drafts are not amendments: they stay in `scripts/lint/drafts/` and out of this procedure.

## Kanton 10 laws on internal affairs and on police officials (MH-1686, 2026-12-25)

**Read.** The Cantonal Court in Livno's list of the canton's laws (up to 12/26) against all 22 Kanton 10 acts in `corpus/`; the two amending laws of
10/26 as page images. Sources: `corpus/sources/canton-10--police-and-weapons.md`.

**Applied** (delta: `documentation/maintenance/mh-1686.md`): Zakon o policijskim službenicima, 22 edits (čl. 64, 65, 76, 86, 89, 92, 96, 98, 107, 116, 119,
new čl. 119a); Zakon o unutarnjim poslovima, čl. 37 item h). In force 26. 8. 2026.

**Findings.** None cites a changed provision. New candidate BIH-2270 (police law čl. 96 st. 1 and 3; certify: MH-1694); the notes of BIH-0961 and BIH-1438 updated. No new linter entry.

**Not checked.** Amendments of the two decrees after 10/25: the court's list has laws only.

## Judgments of the Constitutional Court of FBiH (MH-1152, 2026-12-24)

**Read.** ustavnisudfbih.ba does not answer. The Internet Archive has 487 of its pages (`bs|hr/open_page_nw.php?…pid=N` and
the site before 2010, `odluke/odluke/uN_YY.htm`); all were fetched: 454 cases of 1997 to 16 September 2026, 311 of them
judgments. The operative part of each was matched against `INDEX.md`, by script and then by reading. Every case, with its
date, page, operative part and the acts whose notes name it: `documentation/maintenance/mh-1152-judgments.tsv`.

**Applied** (delta of the three acts: `documentation/maintenance/mh-1152.md`; an emptied paragraph reads '(ne primjenjuje se)', `corpus/README.md`):

| Act | No longer applied | Judgment |
|---|---|---|
| fbih · Zakon o matičnim knjigama | čl. 72a (registrars' pay supplement) | U-27/18 (40/19) and thirteen more, each for one municipality or city; the Court says the effect is for all (U-29/18, U-12/24) |
| Ustav Hercegovačko-neretvanskog kantona | čl. 37 st. 1–3, čl. 48 st. 3 | U-48/17 (56/18) |
| Ustav Županije Zapadnohercegovačke | čl. 10 st. 1 (official languages) | U-48/17 (56/18) |

8 norms went. BIH-1557, 1558, 1813 and 1820 are rejected as resolved by U-48/17; the explanations of BIH-1140, 1538, 1821,
1863 and 1875 now name the judgment. New lint entry LINT-00191: čl. 83b of the registers law still cites čl. 72a.

**Read, text unchanged, noted in `meta.json`** (26 acts; `delta.py` shows no text change, so their ledger entries stay). Every other hit: the reviewed provision was found in conformity, has been replaced
or deleted since, is not printed any more, or the request was rejected or withdrawn. The leads of the issue: 93/19 is
U-36/18 (FBiH pension law čl. 116), 94/20 the ruling that it was not carried out, 42/23 is U-13/22 (čl. 9 of 19/22); 47/24 has
since deleted čl. 116. Citations '51/24 – O.U.S.' of that law mean the state court's U-5/24, printed there too.

**Constitutional Court of BiH.** Its overviews of rulings on general acts were read again: the files are unchanged since MH-238
and no decision of a U case after 20 November 2026 is listed. Its ruling of 2 July 2026 on the execution of U-7/24 is a scan without
a text layer and was not read.

**Could not be read** on the Court's pages: most judgments of 2011 to 2016, and 122 numbers other pages cite. MH-1480 (next section) read part of
them elsewhere. pid 669 and 912: the archive kept only the site's bot check.

## Judgments still not read after MH-1480 (MH-1822, 2026-12-26)

**Sites.** The Court's site still does not answer. Read and searched instead: the whole archive of Narodne novine Hercegbosanske županije (1996 to 2025) and of Narodne
novine Županije Zapadnohercegovačke (every issue open to guests, 1/96 to 27/25; `corpus/SOURCES.md`), and by OCR the scans MH-1480 had to leave out: Zenica-Doboj 1998 and
1999, Una-Sana 1995 to 2000 and later scans, and the Kanton 10 issues without a text layer. Of the 117 scanned issues, 109 were searched by their list of contents (first and last pages, some in full) and
8, whose list the OCR did not catch, page by page: no judgment in them. Kanton 10 has no issue of 2000 and 2021 online; its register of 2000 names no judgment.

**The list was too long.** 31 of its 112 numbers are not judgments of this Court to look for: 14 belong to the Constitutional Court of BiH or of the RS (or are a letter's file number), 17
are requests joined to a case that was decided, and read, under another number (`documentation/maintenance/mh-1822-not-cases.tsv`, from the pages that cite them).

**Read:** 12 judgments and a ruling, 6 of them from the list, with address, operative part and act in `documentation/maintenance/mh-1822-judgments.tsv`. Two (U-7/02, U-21/02) MH-1152 had already fetched.

- **U-12/99** (48/00), one of the four to look for first. Its operative part is quoted in the decision U 39/00 of the Constitutional Court of BiH (Bilten 2001). It finds the use of the names 'županija',
  'župan', 'guverner' and 'zamjenik guvernera' in the Constitution of Hercegovina-Neretva not in conformity. It is about names and gives no other, so the text stays; the act's note lists the articles.
- **U-69/14** (Livno): čl. 363 st. 1 and 3 of the FBiH Zakon o stvarnim pravima do not breach local self-government. Noted there.
- **U-27/11** (ruling of 2. 2. 2012): the request against čl. 22 and 26 i) of the Constitution of Zapadnohercegovački kanton was rejected, because Amendments XLIX and L had changed them. Noted there.
- The others concern acts not in `corpus/` (the forest laws of Kanton 10 and Zapadnohercegovački kanton, both in conformity), municipal and cantonal decisions, and drafts before the Council for vital interests.

No text changed, so there is no delta report and the ledger entries stay.

**What the other three are about**, from judgments that cite them: U-24/98 the Constitution of Kanton 10 (not in `corpus/`), whose Assembly decided on 12. 10. 1999 to appeal against it and U-11/97 (NN HBŽ 11/99); U-29/98 the name
'Hercegbosanska županija'; U-13/99 the name 'županija' in the constitution of a canton, not said which (U-27/11). None of the searched gazettes printed them.
The yearly lists of the Assembly of Hercegovina-Neretva name U-12/99 (Službene novine HNK 8/00, p. 69), so that issue has the full judgment.

**Still not read:** 75 numbers, `documentation/maintenance/mh-1152-not-read.tsv`. Free copies of whole issues of the gazettes of Sarajevo and Hercegovina-Neretva were not found. What is left needs the Court's site, a request to the Court or a
subscription to Službene novine FBiH; searching the free gazettes again will not help.

**OCR without installing anything:** `apt-get download` of `tesseract-ocr`, `tesseract-ocr-hrv`, `poppler-utils` and what they depend on, `dpkg -x` into a folder under `$TMPDIR`, then `LD_LIBRARY_PATH`, `TESSDATA_PREFIX` and
`PATH` set to it. 130 dpi reads a gazette page as well as 200 for searching, in about 3 seconds. The Zenica-Doboj register of 1998 on zdk.ba is a truncated file.

## Judgments the Court's pages do not have (MH-1480, 2026-12-25)

**Where they were found.** The Court's site still does not answer and the Internet Archive has no new page of it. But a judgment on a canton's or
municipality's act, or on a federal law that a court or municipality asked about, is also printed in the gazettes of cantons and municipalities.
Read and searched: every free issue with a text layer of the gazettes of Zenica-Doboj, Tuzla, Bosansko-podrinjski, Posavina, Srednja Bosna and
Maglaj, the archived issues of Una-Sana of 2010 to 2016, the Parliament's sitting papers, and ministries' archived files. 61 judgments and rulings of 1998 to 2018 and an opinion of October 2026 that
MH-1152 had not read, with address, operative part and act: `documentation/maintenance/mh-1480-judgments.tsv`.

**Applied.** U-8/16 (Maglaj, 25 October 2016; 96/16 of 7 December 2016) is the first judgment on čl. 72a of the Zakon o matičnim knjigama. The article
now ends with it, not with U-27/18 (40/19), and `applies_from` in `validity` is known: 7 December 2016. The gazette page itself was not read: the text is
that of Službene novine Općine Maglaj 7/16, the issue number that of the Court's later citations, the date that of the act list. The paragraphs are the
same as before (`documentation/maintenance/mh-1480.md`), so ledger entries stay.

**Noted in `meta.json`, text unchanged** (14 acts). Where a judgment struck words of a law in `corpus/`, a later amendment had already changed them
(health care čl. 53, tax administration čl. 50, the veterans' laws, fire protection čl. 114). The other judgments concern municipal decisions,
collective agreements, or laws that are replaced or not ingested.

**Still not read** then (now: MH-1822, above): 112 numbers, `documentation/maintenance/mh-1152-not-read.tsv`. The Court's list of judgments not carried out (2011 to 2019; address in
`corpus/sources/fbih.md`) names the subject of 20 of them: last column. First to look for: **U-24/98, U-29/98** (3/99), **U-12/99** (48/00) and **U-13/99**
(15/00), on the name 'županija' and other features of cantons; the state court refused the appeal against U-12/99 (42/01, p. 885). U-25/98 is read: it found
the names 'županija' and 'župan' in the Constitution of the Posavina canton not in conformity. Both constitutions are ingested (MH-2241): U-11/97 is applied to that of Kanton 10,
and the judgments on that of the Posavina canton are in its notes.

**Not searched:** scans without text (Zenica-Doboj 1998 and 1999; Una-Sana 1998 to 2000, 1/13, 9/14, 14/15), Travnik (bot check), and the gazettes of Sarajevo, Hercegovina-Neretva,
Zapadnohercegovački and Kanton 10 (no free archive found).

For the next round: the archive answers one request about every five to ten seconds and refuses parallel ones for minutes; ask for the raw copy
(`https://web.archive.org/web/<time>id_/<address>`), and list the addresses first with its CDX index. The Court's page numbers
rise with time; the newest read is pid=1041. In a cantonal gazette the judgment's own number stands under the signature, after the reasoning;
numbers at the top of the text are often citations.

## Brčko Statute, Amendment I (MH-1153, 2026-12-24)

One act. The Assembly's page Važni dokumenti (skupstinabd.ba) now has **Amandman I na Statut Brčko distrikta BiH**, No.
01-02-1735-K/26 of 16 December 2026, labelled **40-26**, its gazette issue. It replaces čl. 41 st. 2: the Assembly considers
the proposed budget during **one month** before approval, not two. The duty to adopt the budget at least 30 days before the
fiscal year ends stays, so the news items' "deadline for adoption cut from 60 to 30 days" is not what the text says. Applied
with one `amend.py` edit (`scripts/corpus/constitutions.py`).

- **Dates.** In force on the eighth day after publication. The day of 40/26 was not found on an official site (bdcentral.net
  does not answer), so `validity` has it `unknown`. The earliest day possible is 24 December 2026, the day a commercial contents
  list (a lead only) also leads to. For the next round: read the day of 40/26 and fill in the dates.
- **Delta** (`documentation/maintenance/mh-1153.md`): one paragraph changed, no lint defect, no finding affected. BIH-0028, 0333,
  0334 and 0335 cite the Statute, none of them čl. 41. The ledger's one entry to recheck (definitions) is redone.
- **Not searched:** the Statute has 8 norms (čl. 1 and 12); extraction and search of the rest is MH-1462.

## Round 1 after the cantons (MH-238, 2026-12-23)

All acts in `INDEX.md` (531 in the ledger). The complete free act lists were dumped with `gazette_toc.py --match .` and
every title matched offline: **Službeni glasnik BiH** to 90/26, its **international treaties** to 10/26, **Službene
novine FBiH** to 99/26, **Službene novine Kantona Sarajevo** to 50/26, **Službeni glasnik RS** to 123/26. The matcher
finds 578 of the 615 amending acts the corpus already names (94%); the 37 it misses are mostly court decisions and
titles worded otherwise. The other cantons and Brčko have no such lists: their newest issues or registers were looked
at (below). Dates, changed provisions and ledger work: `documentation/maintenance/mh-238.md`.

**Found by title: nothing new.** Every amending act the lists show is already named in the corpus.

**Found through the courts, applied.** The Constitutional Court of FBiH's judgment **U-22/16** of 6 March 2019 (Službene
novine FBiH 32/19 of 15 May 2019) found the notarial form that four laws require not in conformity with the FBiH
Constitution. It let them apply for at most six months more so that the Parliament could align them (point 7); no
aligning law was published up to 99/26, so under čl. IV.C.12 b) of the FBiH Constitution they are no longer applied. The
lists print the judgment as 'PRESUDU', without the laws, which is why the ingest sessions missed it.

| Act | Removed | Norms |
|---|---|---|
| fbih · Zakon o stvarnim pravima | čl. 53 st. 2 and words of st. 3; 82 st. 2; 147 st. 5; words of 190 st. 1 and 278 st. 2; 305 st. 2 | 1378 (5 removed, 2 rewritten) |
| fbih · Zakon o nasljeđivanju | words of čl. 128, 130 st. 1, 131 st. 3, 136 st. 3; 136 st. 2; 147 st. 1; 167 st. 3; 176 st. 2; first sentence of 237 st. 6 | 799 (7 removed, 3 rewritten) |
| fbih · Zakon o zemljišnim knjigama | čl. 41 st. 2 | 307 (1 removed) |
| fbih · Zakon o registraciji poslovnih subjekata | words of čl. 29 tač. 2 and 3 and of 36 st. 1 | not extracted |

A removed paragraph leaves its printed number empty, so citations stay right: BIH-0219 (certified) cites čl. 41 st. 3 of
the land register law, which keeps its number and words, and needs no change, although the delta counts it as st. 2.
The day the change takes effect is `unknown` in `validity`: the judgment sets six months, and no rule of `validity.py`
counts months.

**Read, text unchanged, note added to `meta.json`.** Constitutional Court of BiH: U-12/23 (74/23; FBiH pay law 45/10
čl. 20) and U-7/24 (68/24; Kanton Sarajevo pay law) order a change not made yet; U-14/12 (38/15; state election law): its
provisions were rewritten by 67/22 except čl. 12.3, still printed. FBiH pension law: 93/19, 94/20 and 42/23 are known
by number only. The delta lists these four acts and the Brčko Statute as 'meta.json changed but not the text'; their fingerprints are the
same, so their ledger entries are not stale and were not redone. Other rulings read (RS U-21/23, U-29/22, U-11/17,
U-4/20, U-5/12; Zeničko-dobojski kanton U-8/26, U-39/25, U-9/22, U-10/21; Tuzlanski kanton U-22/18) concern text not
ingested, older laws, or changes already in the corpus.

**Adopted, not found in the gazette.** Brčko Statute, Amendment I (čl. 41 st. 2, budget period 60 to 30 days), second
reading on 16 December 2026: MH-1153 (applied, above).

Not checked, for the next round:

- **Judgments of the Constitutional Court of FBiH** on other ingested acts: done in MH-1152 and MH-1480 (above), except those listed there as not read (MH-1822: 75 left).
- Issues whose page lists no act and whose PDF is not free. BiH: 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61,
  80/25; 1, 5/26, and those of the earlier rounds. RS: 74, 104/24. Treaties: 9/02, 6/03, 1, 3, 4/13, 9/22.
- Amending acts known and still without a free text: RS 103/25 (two price lists) and the correction 55/09 of the
  inheritance law; FBiH 103/24 and 33/10; state 32/07; Srednjobosanski kanton 15/12; Zapadnohercegovački kanton 27/23
  and pp. 847–851 of 14/26 (police pay law, held as the bill; look first at `https://uip-zzh.com/zakoni-detaljno?id=1` to `10`, down on 2026-12-24, MH-946);
  once those pages are read, compare čl. 2, 4, 6, 7, 10 and 33 with the bill's text and file "Certify: BIH-0909, 0910, 0911", which MH-872 left as candidates for want of them.
- FBiH 99/21, amending the rulebook on specialisations of health workers 75/20: čl. 1 and čl. 45a not read (čl. 45b and 45c are applied). The only known
  copy, on uip-zzh.com, was down on 2026-12-23 and 24 (MH-1159, 1176, 1184, 1186). Its address: `corpus/sources/fbih--health-and-pensions.md`; send one request a
  round. Once read: finish `scripts/corpus/fbih_specialisations.py` and its notes, extract the norms, quote čl. 45b and 45c in Bosnian, and correct the reservation on 99/21 in BIH-0883
  and in the findings of MH-1178 that carry it (BIH-2056, 2057, 2058 and 2061 are certified on the text of 75/20 without čl. 1 of 99/21: check čl. 3, 12, 26 and 35 first).
- Cantonal gazettes, newest issue seen: Tuzla 14/26, Zenica-Doboj 29/26, Central Bosnia 14/26, Una-Sana 28/26, Posavina
  15/26, Kanton 10 10/25, Goražde 15/26. Zapadnohercegovački and Hercegovačko-neretvanski kanton could not be checked in
  full, nor the Brčko rulebooks and instructions, which the Assembly's register of laws does not hold.

## Round 2 (MH-116, 2026-12-15)

All 130 acts in `INDEX.md` (121 of them ingested after round 3, on 2026-12-13 to 12-15). The complete free act lists
were read with `gazette_toc.py --match .`: **Službeni glasnik BiH** 1996–2026 (2 389 issues), **Službene novine FBiH**
1996–2026 (2 648), **Službene novine Kantona Sarajevo** 1996–2026 (1 307) and, new in this round, **Službeni glasnik
Republike Srpske** 1992–2026 (3 357 issues; its per-issue tables of contents are free, `corpus/SOURCES.md`), so the RS
bylaws, which round 3 and the ingest sessions could not check, are covered too. Each act's title (from its second
word, so 'Zakon o X' also finds 'Zakon o izmjenama … Zakona o X', and Cyrillic titles are transliterated) was matched
against every listed act of its gazette; every hit whose gazette number is not among those the corpus text names
and whose title reads like an amendment, correction, repeal, re-enactment or decision on it was read. Brčko: the
Assembly's register of laws (skupstinabd.ba), each ingested law's folder listed. International treaties (the
death-penalty protocols) are not amended this way and were not re-checked.

**Found and applied.** The state **Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama BiH**
(19/12) was amended by the Pravilnik o izmjeni of **49/13** (21. 5. 2013), which replaces čl. 4 st. 2 (a higher or
lower level of post is now the post of the next higher or lower rank with the same degree of education, no longer a
post requiring a higher or lower degree of education). MH-68 had reported no amendment. Re-ingested from the act page
(`scripts/corpus/labour_bylaws.py`, edit in `scripts/corpus/amendments/`), norm čl. 4 st. 2 re-extracted, lint run (no
entry). Findings re-checked: BIH-0044 (rejected), BIH-0045, BIH-0046 and BIH-0047 (certified) cite čl. 7, 8, 12 and
13, which 49/13 does not touch: none is resolved and no new conflict arises; their explanations no longer say that no
amendment exists.

**Found, not read (filed as MH-317).** The RS **Правилник о облику и садржају пореских пријава и пореске картице**
(26/16, 77/18, 43/20 in the corpus) has later amending rulebooks 92/21, 18/22 (correction 19/22) and 23/23 (correction
40/23), and a **new rulebook of the same title in 17/24** (22. 2. 2024), amended 45/24 and 3/25. The text read is
therefore probably no longer in force; no official free text of 17/24 was found (the RS Tax Administration's media
API holds only the 2021 and 2023 amending rulebooks, as scans). No finding cites this act. `INDEX.md` flags it.
*Resolved by MH-317:* the Tax Administration's notice of 23 February 2024 links a scan of 17/24, whose čl. 3 repeals
26/16 with all six later acts; the act is re-ingested from 17/24 (transcribed from the scan), with 3/25 (replaces form
1011 only). 45/24 was not found and is not read (the act's `meta.json` notes). The same "probably out of date" note had
been copied onto the profit tax forms rulebook (11/17, 77/19) in `INDEX.md`; its act lists 2017–2026 show no later act,
and the note is removed.

**Hits read and set aside** (not amendments of the text read, or already known):

| Act | Hit | Why it changes nothing |
|---|---|---|
| fbih · Ustav FBiH | **18/03**: the High Representative's Decision 134/03 enacting **Amendment LXXXVIII** (čl. IV.B.3.7 a)(ii): the President as commander-in-chief of the Federation's military, subject to civilian command under the BiH Constitution čl. V.5 a)); read in the OHR's text (ohr.int, Laws of BiH, Constitutions, 'HR Decision amending the Constitution of the FBH 134-03') | Missing from the House of Representatives' footnote list (it jumps from LXXXVII to LXXXIX) and from the corpus' gazette list, but its item (II) of čl. IV.B.7 a) is printed **empty** in the consolidated text read, so a later amendment removed the provision (which one was not checked). The text is not affected; the gazette list is incomplete by this one issue. |
| fbih · Ustav FBiH | 'Amandman' hits 2001–2026 | Amendments of loan and grant agreements, not of the Constitution. Nothing after 31/23. |
| state · Zakon o sistemu indirektnog oporezivanja | **32/07**: 'Zakon o usvajanju Zakona o izmjenama i dopunama Zakona o sistemu indirektnog oporezivanja' (Parliamentary Assembly, 30. 4. 2007) | An Assembly act adopting a law the High Representative imposed (as 72/05 does for the Zakon o akcizama). Its text is not free (the 2007 issue PDF needs a subscription), so not read. The later amending acts cite the law as 44/03, 52/04, 34/07, 4/08 … (the corpus' `meta.json`), without 32/07, which fits an adoption that changes no text. To read when a text is found. |
| state · Zakon o javnim nabavkama | 47/14 Zakon o dopuni Zakona o javnim nabavkama BiH | Amends the repealed law of 2004 (MH-110, read on its act page). |
| state · Odluka … naknadu za porodiljsko odsustvo | 6/26 Odluka … naknadu za vrijeme privremene spriječenosti za rad | A decision on sick-leave pay; its čl. 6 repeals the sick-leave decision 58/09, not this one (read on its act page). Other hits are sister decisions (regres, extended status, …). |
| state · Izborni zakon BiH | CIK instructions (31/24, 78/26), working groups (70/25) | Not amendments; no amending law or HR decision after 24/24. |
| state · Ustav BiH | 70/25 working group for draft amendments (with the Election Law) | No amendment after Amendment I (25/09). |
| state · Pravilnik o postupku direktnog sporazuma | 22/15, 44/15 | Two ministries' own rulebooks on direct agreements. |
| state · tax bylaws (UIO) | 79/13, 10/18 Uputstvo o registraciji i upisu …; 99/14 Instrukcija … akcizama; 58/09 Pravilnik o provedbi … prinudne naplate | Other acts of the Authority, not the rulebooks ingested. |
| rs · Ustav RS | 118/05 Council of Peoples' decision on the change of the Constitution; drafts 115/07, 27/08, 19/11; Odluka … novog Ustava (22/25), Nacrt (23/25) | Procedure only. The only amendment proclaimed after those the text read includes (to 117/05) is CXXII (48/11), already in čl. 79; the new Constitution is a draft. 125/08 amends the Constitutional Law on the flag, coat of arms and anthem, not the Constitution. |
| rs · Pravilnik o koncesionim naknadama … elektroenergetike (79/18) | 102/19 | Another rulebook (trade, tourism and catering). |
| rs · Pravilnik o postupku ustupanja ugovora o koncesiji | 56/17 | The Government's consent to the draft that became 61/17 (already applied). |
| rs · laws | drafts and conclusions (22/19, 60/22, …), decisions confirming the 2020 decree 35/20 (53/20) | Procedure only; every amending law listed is in the corpus text. |
| fbih · laws | working groups for amending the concessions law (3/08, 10/09, 68/15, 46/26) and the civil protection law (21/16, 59/16); rulebooks under the tax laws | No amending law. The FBiH Government formed a working group for a new Zakon o koncesijama on 19. 6. 2026 (46/26). |

Every other act: no act in the lists amends, corrects or repeals it after the version read, and none before it is
missing from the corpus text. Kanton Sarajevo: Zakon o prostornom uređenju (24/17, 1/18), nothing later.

**Brčko District.** The register lists, per law folder, the original, every amending law and the consolidated texts
(PDF names carry the gazette numbers); all eleven ingested laws end with the versions in the corpus (koncesije 39/25;
obrazovanje u osnovnim i srednjim školama 21/24, 27/26, 35/26; Porezna uprava 11/20; porez na dobit 17/22, 38/22; porez
na dohodak … 5/25; preduzeća 49/11, 11/20; rad 12/25; registracija poslovnih subjekata 11/20; upravni sporovi 4/00, 1/01;
upravni postupak 48/11, 21/18, 23/19; visoko obrazovanje 21/24, 4/26). **Statute, Amendment I** (čl. 41 st. 2, budget
review period): adopted in first reading on 2. 12. 2026, public debate 8. 12. 2026; its second reading is item of
the 43rd regular session on **16. 12. 2026** (Assembly news, 15. 12. 2026). Not adopted on this day; re-check next round.

Not checked, for the next round:

- Issues whose page lists no act and whose PDF is not free: Službeni glasnik BiH 2009–2026: 2013: 016; 2014: 091;
  2015: 015, 047, 049, 064, 066; 2016: 027, 050, 073; 2017: 031, 061, 063, 065; 2018: 073; 2019: 018, 031, 047, 049,
  051, 057, 058, 067, 071; 2020: 003, 005, 009, 011, 019, 037, 042, 050; 2021: 037, 055, 072; 2022: 002, 007, 009, 020,
  032, 034, 036, 048, 052, 058, 061, 063, 088; 2023: 033, 067, 069, 073, 089; 2024: 001, 030, 045, 076; 2025: 019,
  027, 055, 061, 080; 2026: 001, 005. Službene novine FBiH: 72/12, 90/18, 59/19, 61/19, 4/22, 5/22. Službene novine KS
  after 24/17: 20/17, 28/17, 40/17, 28/18, 43/18, 8/19, 3/21. Službeni glasnik RS issues with an empty table of contents
  (179 in all, most before 2002; since 2010: 45, 48, 51, 130/10; 50, 80, 108/12; 39, 105/14; 75, 99/16; 55, 110/18;
  113/20; 3, 86/21; 116/22; 74, 104/24). Before 2009 many issues of the BiH and FBiH gazettes list no act and were not
  opened one by one.
- Constitutional Court decisions that annul provisions: their titles ('Odluku o dopustivosti i meritumu') do not name
  the act, so title matching does not find them.
- Amendments made by another law (an omnibus or a new law that changes this one in its final provisions) whose title
  does not name the act.
- The texts of 32/07 (state) and of the RS rulebooks listed above (MH-317).
- The Brčko gazette itself (bdcentral.net does not answer); the Brčko check rests on the Assembly's register.


## Note (MH-59, 2026-12-14): FBiH Constitution before 2008

Round 3 read the FBiH act lists from 2008. The HR's Decision 06/22 lists the Constitution's gazettes, among them
**32/07**, which the House of Representatives' consolidated text does not: the HR's Decision 44/07 correcting the
first sentence of čl. VI.C st. 7 (Službene novine FBiH 32/07, 16. 5. 2007; `gazette_toc.py --gazette fbih --from 2007
--to 2007 --match USTAV`). It is now ingested with 06/22 and 09/23 as acts of their own and mapped in the
Constitution's `meta.json`. The rest of the HR's list matches the text's footnote (which also names 60/02). Older
FBiH act lists (before 2007) were not read.

## Round 3 (MH-141, 2026-12-13)

Run on the day the nine acts were ingested; it closes the gaps the ingest sessions left (FBiH
Zakon o upravnom postupku after 61/22, FBiH Constitution 2009–2026, RS Constitution after 48/11).
**No amendment in force was found that the corpus text lacks.** Nothing was re-ingested;
`findings/findings.json` has no findings to re-check.

| Act | Version read | Checked | Result |
|---|---|---|---|
| state · Ustav BiH | Annex 4 + Amendment I (25/09) | Službeni glasnik BiH act lists 2009–2026 (`--match "USTAV(A)? BOSNE" --match "AMANDMAN.* USTAV"`) | Only Amendment I (25/09). 70/25: the Council of Ministers formed a working group to draft amendments to the Constitution (with the Election Law); no amendment published. |
| state · Zakon o upravnom postupku | 29/02 … 53/16 | Službeni glasnik BiH act lists 2009–2026 (`"UPRAVNOM POSTUPKU"`) | Amending laws 93/09, 41/13, 53/16, all in the text read; after 53/16 only the Ministry of Justice reporting instruction 71/18 (not an amendment). |
| state · Zakon o slobodi pristupa informacijama na nivou institucija BiH | 61/23 | Službeni glasnik BiH act lists 2009–2026 (`"SLOBODI PRISTUPA INFORMACIJAMA"`) | After 61/23 only the Council of Ministers' fee decision 63/24 (implementing act, not an amendment). |
| fbih · Ustav FBiH | Amendments I–CIX (to 88/08) | Službene novine FBiH act lists 2008–2026 (`"USTAV(A)? FEDERACIJE" "AMANDMAN" "DEBLOKIRA"`) | After CIX (88/08): the HR's decision enacting Amendments CX–CXXX (**79/22**, 5.10.2022), its correction of the Bosnian, Croatian and Serbian texts (**80/22**, 7.10.2022), and the HR's decision unblocking the appointment of the FBiH Government (**31/23**, 28.4.2023; Amendment CXXXI). All three are already known as not applied (MH-59); 80/22 and the gazette number 31/23 are new. Nothing after 31/23. |
| fbih · Zakon o upravnom postupku | 2/98, 48/99, 61/22 | Službene novine FBiH act lists 2008–2026 (`"UPRAVNOM POSTUPKU"`) | After 61/22 (3.8.2022) nothing; 6/10 is a reporting instruction of the FBiH Vice-President (not an amendment). Every issue after 61/22 was read. |
| rs · Ustav RS | 21/92 … 117/05, CXXII (48/11) in čl. 79 | National Assembly: adopted laws (all 67 pages, 1 324 laws, 23.12.2003–21.8.2026), Ostali akti, Odluke, Zakoni u proceduri, Javne rasprave | Lists Amendments 106–113 (98/03) and Amendment 122 (48/11), and the Constitutional Law implementing Amendments 115–121 (117/05). No later amendment. A **new Constitution is in procedure, not adopted**: Odluka da se pristupi donošenju novog Ustava (22/25, 14.3.2025), Odluka o utvrđivanju Nacrta Ustava (23/25, 18.3.2025), Nacrt in "Zakoni u proceduri". Gazette (slglasnik.org) not read: login. |
| rs · Zakon o opštem upravnom postupku | 13/02, 87/07, 50/10, 66/18 | National Assembly adopted laws (as above) | Amending laws 50/10 and 66/18 only, both applied. |
| brcko · Statut | 17/08, 39/09 (consolidated 2/10) | Assembly site: Statute PDF (last modified 25.8.2017), news | **Pending, not in force:** Prijedlog Amandmana I na Statut (shortens the budget review period in čl. 41 st. 2 from two months to one), adopted in first reading on 2.12.2026, public debate 8.12.2026, second reading to follow. Re-check in the next round. |
| brcko · Zakon o upravnom postupku | 3/00 … 48/11, 21/18, 23/19 | Assembly laws register folder | Files 48/11 (prečišćeni tekst), 21/18, 23/19 and the unofficial consolidated version; nothing after 23/19. |

Not checked, for the next round:

- Issues whose page lists no act and whose PDF is not free (they are probably issues without an
  official part, but this was not confirmed). Službene novine FBiH: 72/12, 90/18, 59/19, 61/19, 4/22,
  5/22 (all before 61/22; only the Constitution check depends on them). Službeni glasnik BiH 2009–2026
  (the Constitution check; from 73/16 also the Zakon o upravnom postupku, from 67/23 also the
  Zakon o slobodi pristupa informacijama): 16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58,
  67, 71/19; 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61,
  63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26.
- The RS and Brčko gazettes themselves (slglasnik.org needs a login; bdcentral.net does not answer
  from the runner): RS and Brčko checks rest on the legislatures' lists.
- Službeni glasnik BiH and Službene novine FBiH issues published after 2026-12-13.
