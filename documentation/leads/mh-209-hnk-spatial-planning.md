# MH-209: Hercegovačko-neretvanski kanton, spatial planning and construction — candidate search

Act:

- **ZG**: `corpus/canton-hercegovacko-neretvanski/zakon-o-gradnji` (Zakon o gradnji, Narodne novine HNŽ 4/13, the Croatian
  edition, with the Zakon o dopuni 16/25 applied in MH-208: čl. 30 st. (3) inserted, the former st. (3) now st. (4); 91
  articles, 554 norms, coverage complete).

The canton's second law, the **Zakon o prostornom uređenju** (4/04, 4/14, 16/25), is not in `corpus/`: its base text is
posted only as an upside-down scan (MH-208, `corpus/sources/canton-hercegovacko-neretvanski.md`); its transcription and
extraction are MH-786 and MH-787, and its candidate search is filed as **MH-789** (blocked by MH-787). Everything that turns
on the urban planning consent the ZG requires 'sukladno odredbama Zakona o prostornom uređenju HNŽ/K' (čl. 24 st. 2,
30 st. 4, 33 st. 2–3, 36, 37 st. 5 tač. c, 41 st. 3, 42 st. 5, 43 st. 4, 69) was read only on the ZG's side; its comparison
with the planning law is MH-789's work.

Federal law read where it binds the canton: FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH
(2/06 … 72/24; **FBiH**) čl. 1–5, 30, 34, 38, 40, 47–98 (55a, 64a, 77a, 81a–81b included; the longest paragraphs of čl. 47–81b read in
their first 500 characters, which hold their operative words), 99–101, 111, 112, 115–118;
FBiH Zakon o upravnom postupku (**ZUP**) čl. 1, 2, 11, 222–224; FBiH Zakon o inspekcijama čl. 1–3 and the provisions on
appeals (čl. 136–139: federal inspectors and cantonal inspectors applying federal or state law, not the canton's own law);
FBiH Zakon o zemljišnim knjigama, searched for a rule on registering buildings (none beyond čl. 2 st. 2, the definition of
'nekretnine'). The record is `documentation/screening/mh-209.json`. The twins of the other cantons were each checked
(table below): USK (MH-155), Posavski (MH-164), TK (MH-173), ZDK (MH-182), BPK (MH-191), SBK (MH-200).

## What was read

Every article of the ZG, in this session: first the subject (čl. 1), the definitions (čl. 2, 22 numbered items, and the
restatements in čl. 4 st. 2, 17 st. 1, 18 st. 1, 19 st. 1, 21 st. 1, 24 st. 1, 28 st. 1) and the transitional and final
provisions (čl. 88–91, with čl. 62); then the rest in order, pairwise within the act, by cross-reference, and against the
federal provisions above. The provisions of the candidates, of the schedule and of the leads below were reread before
recording.

## Candidates added (3)

- **BIH-0777** (permission_conflict, cross_jurisdiction, low): ZG čl. 22 st. (1)–(2) (doctors and masters relieved only of
  'stručnog dijela ispita'; the rest of the exam still to be passed) vs FBiH čl. 30 st. 3 (doctors and masters in planning
  and building exempt from the exam). The twin of BIH-0550, 0656, 0696, 0721, 0752, 0769, with a partial exemption of the
  canton's own; the second limb of FBiH st. 3 (an exam passed elsewhere in BiH) matches ZG čl. 22 st. (4).
- **BIH-0778** (permission_conflict, intra_act, low): ZG čl. 20 st. (4) (the engineer-investor of a residential building up
  to 300 m2 and P+2 for own needs may design and supervise it himself with the exam, no experience asked) vs čl. 17 st. (2)
  with its exception st. (4) ('Izuzetno', at least three years of experience) and čl. 82 st. (3) (fine for not entrusting
  the supervision, 'osim za slučajeve iz članka 17. stavak 4.'). From schedule `hnk-zg-17`. No twin: no other canton
  search recorded this shape.
- **BIH-0779** (permission_conflict, cross_jurisdiction, medium): ZG čl. 77 st. (4)–(5) ('Na rješenje županijskog inspektora
  može se izjaviti žalba', to the minister) read with st. (7) (the cantonal inspector decides appeals against municipal
  inspectors) vs ZUP čl. 11 st. 4 (no appeal against a second-instance decision). The shape of BIH-0651/0652 and of the
  literal reading of BIH-0654; the systematic reading that would remove it is written in the finding.

## Tool runs

- Schedule `hnk-zg-17` (ZG čl. 17 st. 2, st. 4, čl. 20 st. 4: who supervises the building of a residential building up to
  300 m2 and P+2 that an engineer with the exam builds for his own needs, by his years of experience, unit 'godina',
  threshold 3; outcome a set {entrusted to a registered person, the investor himself} with stances): searched fresh in Lean
  (`run.py --search --only hnk-zg-17`, after `lake build`). Raw collisions: čl. 17 st. 2 (duty) with čl. 20 st. 4
  (permission) at every count of years (`collide_c17_2_c20_4`; verdict `same_conditions`: within the restricted situation
  type the two have the same conditions, so the grid gives no priority by conditions); čl. 17 st. 2 with čl. 17 st. 4 from
  three years on, **settled** by lex specialis (`settled_c17_2_c17_4`). The two permissions never clash. Reread: the first
  collision is BIH-0778 (the priority question, whether čl. 20 st. 4 is the special rule against the general duty of
  čl. 17 st. 2, is the finding's doubt (1)); the second is the express exception. Two small extensions of `run.py` were
  needed and are tested (`scripts/discovery/test_discovery.py`, `Mh209`): a count printed in digits and restated in words in
  brackets ('najmanje 3 (tri) godine') is read as the count, and 'mora'/'moraju' state a duty ('ne mora' does not).
- `python3 scripts/corpus/definitions.py corpus/canton-hercegovacko-neretvanski/zakon-o-gradnji`: 6 definitions found (the
  items of čl. 2 written 'je' or 'podrazumijeva'), one circle (C1, D001 'Građevna (bruto) površina' ↔ D003 'Iskolčenje
  građevine', through the word 'građevne' in 'građevne čestice': a spurious mention, harmless), no same-term pair. The 16
  items written 'smatra se' were read by hand (below).

## Leads weighed and not recorded

Participants, exam, documentation (čl. 16–28):

- ZG čl. 22 st. (3) (the exam taken under the cantonal Ministry's rulebook and programmes) vs FBiH čl. 30 st. 2 and 4 (the
  federal minister's regulation; the commission appointed by the federal minister): a question of who regulates the exam,
  not of what a person may do: an engineer who passed the cantonal exam has 'položen stručni ispit na teritoriji Bosne i
  Hercegovine' and is exempt under FBiH čl. 30 st. 3, and one who passed the federal exam meets ZG čl. 22 st. (4). Written as
  doubt (3) of BIH-0777; no `competence` finding (the act regulates within the canton's shared competence; nothing citable
  says otherwise).
- ZG čl. 17 st. (4) / čl. 20 st. (4) against čl. 19 st. (7) ('Izvođač i nadzor ne mogu biti iste osobe na istom objektu'):
  the investor who supervises is not the contractor (čl. 19 st. (1), a registered person) unless he also builds; čl. 19
  st. (6) (a site manager with secondary education building for his own needs) is a qualification rule. Not a conflict.
- ZG čl. 21 st. (1) (the revident a natural person) vs čl. 28 st. (2) and čl. 87 st. (2) (a legal person appoints the
  revident, the employer fined): compatible (the revident is employed by or engaged through a legal person).
- ZG čl. 26 st. (4) (audit report bound in 'ukoliko projekt podliježe reviziji') vs čl. 33 st. (2) tač. e) (the control
  report with every permit request) and st. (3) (individual housing up to net 200 m2 for own needs: no report asked): st. (3)
  is the special list for those houses; čl. 27 st. (1) and (6) leave the list of buildings subject to control to the
  minister. A shorter list of attachments forbids no control. Not the BIH-0694/0754 shape (no two lists of the same designs).
- ZG čl. 24 st. (5) ('stavka 4. alineja 1.' for tač. a)), čl. 40 st. (3) ('prethodnog članka' for the paragraph), čl. 64
  st. (5) ('čl. od 26. do 29.' on the execution design), čl. 83 st. (1) tač. a) ('(članak 24.)'), čl. 8 st. (2) ('u roku
  utvrđenom iz stavka 3.', a paragraph that sets no period; čl. 89 sets six months for all bylaws): mechanical, not findings.

Building permit and special cases (čl. 29–48):

- ZG čl. 30 st. (2), the two fence items ('ograđivanje parcele, osim s ulične strane'; 'ograde koje su na granici
  građevinske parcele i ako su u skladu s uvjetima iz urbanističke suglasnosti' within the yard works): two exemptions from
  one duty (čl. 29), cumulative; 'osim s ulične strane' only limits the first exemption and forbids nothing. Not the
  BIH-0720/0755 shape (both items have the same outcome, no permit).
- ZG čl. 30 st. (2) last item ('osim ako su u pitanju radovi iz člana 2. stav 13,14,15,16,17,18, i 19'): item 15 defines
  building products, not works (mechanical); items 14 and 18 are exempt anyway under st. (1), so that part of the exception
  takes nothing away; the item keeps its cases (works for access of persons with reduced mobility that are not those works).
  Not a dead rule.
- ZG čl. 30 st. (1) with čl. 2 tač. 14 (the replacement of the roof structure of residential buildings up to 400 m2 and P+3
  counted as current maintenance, no permit) vs čl. 64 st. (1) with čl. 2 tač. 16 (reconstruction, a change of structural
  elements, needs a permit): tač. 14's lead-in limits it to works that 'ne utiču na konstrukciju građevine', and čl. 30
  st. (1) with tač. 14 is the narrower, express exception; read as the special rule. Not recorded.
- ZG čl. 2 tač. 10 (replacing or adding equipment in line with the building's purpose is not reconstruction) vs tač. 16
  ('ugrađuje nova oprema' is reconstruction): an express carve-out ('ne smatraju se rekonstrukcijom') from the general
  definition; the meaning (tač. 16 or 17, without the cases of tač. 10) satisfies both. Not a definition defect.
- ZG čl. 30 st. (2) (advertising panels up to 12 m2 exempt) vs čl. 44 (a permit for temporary buildings for fairs and
  montage objects): a panel is neither; the ZG has no kiosk exemption. Not the BIH-0653/0693/0750 shape.
- ZG čl. 30 st. (3) (16/25: the act does not apply to roof solar panels for own needs and to charging points for at most two
  vehicles): inside the ZG it takes those works out of every duty; the FBiH law's permit rules govern only the buildings of
  its čl. 40 st. 1, among which no roof prosumer panel falls on the words read (tač. 5–6 rest on a Government
  regulation, FBiH čl. 40 st. 7, not in `corpus/`). Its counterpart in the planning law (čl. 50
  st. 3, 16/25) is MH-789's.
- ZG čl. 37 st. (3) (complete within the set period, at the latest 15 days from receipt of the notice) vs st. (5) tač. a)
  (refused if not completed 'u roku od 15 dana od zatražene dopune iz stavka 3.'): the reference to st. (3) is read as taking
  its period; not recorded.
- ZG čl. 37 st. (7)–(10) (appeal to the cantonal Government against the Ministry's first-instance decisions; the Government's
  and, for municipal decisions, the Ministry's decisions final; administrative dispute in 30 days) vs ZUP čl. 11, 222 st. 2,
  224 st. 1: the cantonal law names the appellate body for first-instance decisions, as ZUP čl. 224 st. 1 allows; no
  second-instance appeal. No BIH-0651/0652 shape here (but see BIH-0779 for čl. 77).
- ZG čl. 38 (permit lapses after two years, extension one year, two for complex buildings) and čl. 42 st. (9)–(10), čl. 44
  st. (2) (two years) vs FBiH čl. 58, 61 st. 10–11, 63 st. 2 (one year; five and two years; three years): the federal
  provisions govern the permits of the Federal Ministry for the buildings of FBiH čl. 40 st. 1 (čl. 34 st. 2, čl. 54 st. 1);
  the ZG's govern the canton's and municipalities' permits (čl. 31 st. 1 reserves the bodies another law names). A
  competence boundary, as MH-155/164/173/182/191/200 recorded it. Likewise ZG čl. 49–62 against FBiH čl. 66–77 (use permit,
  commission of five years' experience against ten), ZG čl. 65–67 against FBiH čl. 78–80, ZG čl. 68–79 against FBiH
  čl. 82–98.
- ZG čl. 41 st. (4) (after a disaster the permit 'u skladu sa odobrenjem za gradnju na temelju kojega je građevina
  izgrađena') for a building that had none: the compliance words are open; not recorded (as MH-200 for SBK čl. 32 st. 4).
- ZG čl. 45 st. (1)–(3) (the status of buildings built without a permit by cantonal and municipal regulations, fees not
  lower than the regular ones) and st. (4) (no connection to the water, sewage, heating and power networks): consistent with
  FBiH čl. 100 st. 2 (prison for approving such a connection). Not the BIH-0770 shape.
- ZG čl. 44 st. (3) cites the FBiH Zakon o poljoprivrednom zemljištu (52/09) čl. 47, which is not in `corpus/`: not compared.
- ZG čl. 17 st. (5) and čl. 46 st. (1) (start notice eight days before), čl. 17 st. (7) and čl. 40 (change of investor),
  čl. 39 st. (2)–(3), čl. 42 st. (2)–(8), čl. 43 st. (1)–(4), čl. 47 st. (5)–(8) vs čl. 75 st. (1) tač. e): duplicates or
  duties one conduct meets.

Use permit, maintenance, removal (čl. 49–67):

- ZG čl. 49 st. (1) (a building may be used only after the use permit) with čl. 50 st. (2) tač. a), čl. 54 st. (1) tač. a)
  (no use permit for a building built without a building permit) for the works of čl. 30 that need no permit (a greenhouse,
  a well) and buildings older than 31. 5. 1974 that čl. 62 st. (1) does not reach: no norm permits their use, so the ban
  and the refusal can both be honoured; harsh, not a conflict (as MH-200). Not an impossible duty: a ban is met by not using.
- ZG čl. 57 (trial operation) vs čl. 49 st. (1) and čl. 73 st. (3): čl. 73 st. (3) names the trial approval itself, so the
  inspector stops use only where neither exists. Not the BIH-0723 shape; the ZG has no completion certificate (no BIH-0548/0751
  shape).
- ZG čl. 53 st. (1) (defects removed within the period the conclusion sets, at most 90 days), st. (2) (the use permit only
  after the defects are removed) and čl. 54 st. (1) tač. c) (refused if not removed within 90 days), čl. 56 (15 days from
  the minutes): a removal after the period ends the route; the rules can all be met. čl. 51 st. (1), (3), (7), čl. 52
  st. (4): compatible periods.
- ZG čl. 61 st. (2) (no land-register entry for a building without 'odgovarajući akti za gradnju') vs čl. 62 st. (1)–(2)
  (old buildings deemed to have a use permit): the deeming concerns the use permit, not the entry; FBiH čl. 77 st. 2 says the
  same for federal buildings; the Zakon o zemljišnim knjigama has no rule on it. Not a conflict.
- ZG čl. 62 st. (1) ('do 31.05.1974.') and st. (2) ('do travnja 1992.', the day of the permit): two rules with one outcome
  (deemed to have a use permit) and no rule with another outcome on the same question, so a grid has nothing to compare; the
  date of st. (2) is a month, not a day the grid reads. Read by hand.
- ZG čl. 65–66 (removal only on a removal permit; the request to the body 'koji je izdao odobrenje za gradnju') for a
  building that had no permit (an emergency building of čl. 41 st. (1) that st. (2) orders removed, an old building): the
  relative clause identifies the competent body, which čl. 31–32 give for every 'gradnja' (čl. 2 tač. 1 includes removal);
  read so, the duty can be met. Not an impossible duty, and not a gap.
- ZG čl. 64 st. (3) (the reconstruction request lists no urban planning consent) with st. (2) ('shodno' čl. 33–62): the
  consent comes through čl. 33 st. (2) tač. a); compatible.

Inspection and penal provisions (čl. 68–87):

- ZG čl. 70 st. (1) ('predstavku, žalbu' to the mayor and to the Ministry's inspectorate when the municipal first-instance
  body does not decide; to the minister when the cantonal inspector does not) vs čl. 77 st. (7) and ZUP čl. 11 st. 3, 223
  st. 3: a petition to two bodies is not an exclusive appeal route; the silence appeal goes to the second-instance body ZUP
  and čl. 77 st. (7) give. Not the BIH-0547 shape.
- ZG čl. 77 st. (8) (an appeal suspends removal only in the cases of čl. 75 st. (1) tač. a) and e)) and čl. 69 st. (3)
  (inspectors with five or three years' experience) vs the FBiH Zakon o inspekcijama: that law governs federal inspectors and
  cantonal inspectors applying federal or state law (čl. 1, 137 st. 2, 139), not the canton's own law. Not compared further.
- ZG čl. 80 st. (1) (a legal-person investor who builds a new building, an extension, a new storey or dangerous works without
  a permit: 10 000 to 15 000 KM) vs čl. 81 st. (1) tač. f) (a legal-person investor who 'pristupi gradnji bez odobrenja za
  gradnju, ukoliko nije drugačije utvrđeno odredbama ovog Zakona': 1 500 to 8 000 KM): the ranges do not meet, but čl. 80
  st. (1) takes a strict subset of the works of čl. 81 st. (1) tač. f), so it is the special rule (and tač. f) yields where
  the act 'drugačije utvrđuje'); settled by lex specialis. The natural-person ranges (čl. 80 st. (3), čl. 81 st. (3)) overlap
  anyway. čl. 81 st. (1) tač. b) vs čl. 82 st. (1), (3) (not ensuring or not entrusting supervision): overlapping ranges.
  čl. 86 st. (1) tač. i) is the contractor's offence (another person).
- FBiH čl. 100 st. 1 and 3 (prison for the responsible person and the natural person who build without a permit) vs ZG
  čl. 80 st. (2)–(3) (fines for the same conduct): both forbid the conduct (ne bis in idem is not a deontic conflict), as
  MH-200 read it. FBiH čl. 99, 101 concern planning and are not mirrored in the ZG.
- ZG čl. 74 st. (1)–(3), čl. 75 st. (1)–(3), (5) vs FBiH čl. 92–93: the same measures, for different inspectors. ZG čl. 75
  st. (2) and (5) (removal by an 'ovlašteni izvođač' / a legal person registered for building): no craftsman rule in the ZG,
  so no BIH-0657 shape.

Definitions (čl. 2 and the restatements):

- 'Rekonstrukcija' (tač. 16 and 17: 'smatra se' and 'smatraju se i'): additive; tač. 16's second sentence and tač. 10 carve
  cases out. One meaning satisfies all.
- 'Sanacija' (tač. 13) and 'rekonstrukcija' (tač. 17, a building damaged over 70 % brought back to its earlier state): two
  terms that can both apply to one work; the act gives both the same consequence where it matters (čl. 30 st. (2) last item
  names tač. 13 and 17 together). Not a defect kind.
- 'Uklanjanje građevine' (tač. 22: removal 'zbog fizičke dotrajalosti ili većih oštećenja' and for the land's final use) and
  the inspector's removals of unlawful buildings (čl. 75): the inspector's removal is the ordinary verb, and čl. 65 sets it
  apart from the removal permit. Not a defect kind.
- 'Investitor' (čl. 17 st. (1)), 'projektant' (čl. 18 st. (1)), 'izvođač' (čl. 19 st. (1)), 'revident' (čl. 21 st. (1)),
  'glavni projekt' (čl. 24 st. (1)), 'nostrifikacija' (čl. 28 st. (1)), 'sigurnost' (čl. 4 st. (2)): one definition each in
  the act's scope. 'Građevina' (tač. 2) and 'privremena građevina' (tač. 6): genus and species.

## Twin shapes

| Shape | HNK | Where |
|---|---|---|
| Professional exam vs FBiH čl. 30 st. 3 (BIH-0550, 0656, 0696, 0721, 0752, 0769) | **Yes**: BIH-0777 | ZG čl. 22 st. (1)–(2), a partial exemption |
| Appeal against a second-instance decision (BIH-0651, 0652) / cantonal inspector (BIH-0654) | **Yes**: BIH-0779 | ZG čl. 77 st. (4)–(7); čl. 37 has none |
| Kiosk exempt vs permit for temporary buildings (BIH-0653, 0693, 0750) | No | no kiosk exemption in čl. 30 |
| Two items of one article on the same works with different outcomes (BIH-0720, 0755) | No | čl. 30 st. (2), both items exempt |
| Completion certificate instead of a use permit vs the inspector's ban (BIH-0548, 0723, 0751) | No | no such certificate; čl. 57 vs čl. 73 st. (3) read above |
| Audit for Ministry-permitted designs vs small houses (BIH-0694, 0754) | No | čl. 33 st. (3) a special list |
| Removal by a craftsman vs an authorised legal person (BIH-0657) | No | no craftsman rule |
| Connection of unpermitted buildings allowed vs FBiH čl. 100 st. 2 (BIH-0770) | No | čl. 45 st. (4) forbids it |
| Impossible consent duty in detailed-plan areas (BIH-0772) | Not searched | turns on the planning law (MH-789) |
| Planning shapes (BIH-0655, 0695, 0722, 0724, 0725, 0753, 0767, 0768, 0771) | Not searched | the planning law (MH-789) |
| Period from an amending law's entry into force (BIH-0440, 0569) | No | 16/25 wrote no period |
| Dead references to deleted paragraphs (BIH-0545, 0546) | No | 16/25 deleted nothing; the renumbered čl. 30 st. (4) still cites st. 1 and 2 |
