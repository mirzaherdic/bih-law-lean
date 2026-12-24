# MH-911: FBiH decree on accessibility (barriers for persons with reduced mobility)

Decree: FBiH Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja
arhitektonsko-urbanističkih prepreka … (48/09, 99/14), all articles and the text of the annex read. Compared (1) with itself and
its figures, (2) with the FBiH Zakon o prostornom planiranju i korištenju zemljišta (čl. 8, 77a, 81, 104–110, 112, 116a read) and
the FBiH Zakon o prekršajima (čl. 12, 15, 22, 24, 113 read), (3) with the ten cantonal building or planning laws. Record:
`documentation/screening/mh-911.json`.

**How the cantonal laws were read.** Not whole. They were searched for barriers and persons with reduced mobility; the article on
removing barriers was read in full, and with it the provisions on adaptable flats, design review, fines and entry into force that
the decree touches. Each law was screened whole within itself by its own earlier issue.

**How the figures were read.** `corpus/` holds only the annex's text and captions. The figures were viewed as images taken from the
ministry's PDF (the source in `meta.json`). Viewed: about figures 5–29 and 32–34. Not viewed: figures 1–4 and about 30, 31, 35–41.

## Candidates

| Finding | Shape |
|---|---|
| BIH-1633 to 1641 | barriers in existing public and business buildings: the cantonal period vs two years, to 4. 8. 2011 (čl. 65 st. 1, fined by čl. 60) |
| BIH-1642 | ramp of a USK centre for inclusive practice: at least 120 cm (Pedagoški standardi čl. 33 st. 3) vs exactly 90 cm (čl. 10 st. 2 tač. 2) |
| BIH-1643 | a storey inside: lift mandatory (čl. 12 st. 2) vs vertical platform when not solved by a lift (čl. 13 st. 1) |

Cantonal periods for existing buildings:

| Finding | Canton | Period | Ends |
|---|---|---|---|
| BIH-1633 | ŽZH, građenje čl. 9 st. 2 | 5 years from 30. 3. 2024 | 30. 3. 2029, still running |
| BIH-1634 | ZDK čl. 88 st. 3 | 5 years from 25. 11. 2023 | 25. 11. 2028, still running |
| BIH-1635 | TK čl. 83 st. 3 | 5 years from 8. 5. 2011 | May 2016 |
| BIH-1636 | USK čl. 82 st. 3 | 5 years from 5. 7. 2011 | July 2016 |
| BIH-1637 | BPK čl. 86 st. 3 | 5 years from adoption (December 2009) | December 2014 |
| BIH-1638 | SBK, građenje čl. 9 st. 2 | 5 years from entry into force (2014) | 2019 |
| BIH-1639 | KS čl. 90 st. 2 | 3 years from 30. 6. 2017 | 30. 6. 2020 |
| BIH-1640 | K10, građenje čl. 10 st. 3 | 2 years from 17. 5. 2016 | 17. 5. 2018 |
| BIH-1641 | ŽP čl. 88 st. 3 | 5 years from adoption (18. 7. 2016) | 18. 7. 2021 |

HNK has none: Zakon o gradnji čl. 8 st. 3 sets no period. The main doubt for all nine: a period can be read as an outer limit only, so
that the earlier date honours both. Some of the laws also have an authority order the removal (K10
čl. 10 st. 4, SBK čl. 9 st. 3), which may support that reading. Only in ŽZH and ZDK is the cantonal period still running.

### The time limits, decided (MH-1209)

A period for performing a duty is an outer limit, not leave to wait. BIH-1633 to 1637 are rejected on it, each with a theorem
(`BihLaw/Findings/Bih1633.lean` holds the federal norms and `not_genuine_of_period`, which serves for any cantonal period of this kind).

- **Why.** The cantonal clauses command ('uklonit će se'); none says that the owner may keep the barrier until the last day, or puts the decree's
  date off. The earlier day honours both. So BIH-0133, 0179 and 0845 were decided.
- **Against BIH-0632.** There the outer limit would have added nothing for anyone who builds, which spoke for a permission. Here it has work of
  its own: the cantonal clauses also cover blocks of flats, which čl. 65 st. 1 leaves out.
- **The reading not taken.** As leave to wait the pairs would be genuine conflicts (`conflict_if_leave` in each module).
- **Second batch (MH-1210)**: BIH-1638 to 1641 rejected on the same reading. Each clause commands and no other provision lets the owner wait. SBK, KS and
  ŽP cover blocks of flats too. K10 (BIH-1640) does not: there the outer limit adds the public and business buildings below the decree's size
  limits (čl. 5 st. 2) and the authority's order (K10 čl. 10 st. 4).
- **BIH-1649 and 1650 (MH-1217)** rest on the same doubt, but not on the same argument: čl. 65 of the K10 decree is worded as the federal one, so
  check there what the later period adds as an outer limit.

### The ramp and the lift, decided (MH-1210)

- **BIH-1642 proved, on an open term.** Čl. 1 st. 2 is a clause by which the decree gives way to conditions of a greater degree of accessibility; the text
  does not say whether a wider ramp is one ('tačno' against the minimums of the other widths). The conflict holds if it has not been determined to
  be one. Also read: 'širina rampe' as the width the user has, not the outer width of the structure.
- **BIH-1643 rejected, *lex specialis*.** Čl. 12 st. 2 (a storey, inside) is a narrower part of čl. 13 st. 1 (over 120 cm, anywhere). 'Kada se isto ne
  rješava … liftom' describes the investor's choice and gives no leave where the lift is mandatory. BIH-1651 (K10) is another case: there the lift is
  mandatory from 120 cm, where the platforms begin.

## The leads of MH-847, one by one

- **Text against its figures** (slope 6 % and '5–8,3 %' in figures 15, 27; parking 375 and 625 cm in čl. 38 and 370, 590 in figures 33,
  34; corridor 150 cm and ≥120 in figures 22, 23; washbasin 60 cm and ≥50 in figure 16): confirmed on the images. Not candidates. The
  decree presents the drawings as examples, their dimensions are not in the corpus text and cannot be quoted. A building can keep the
  written measure and the drawing's bound together (6 %, 150 cm, 60 cm). The parking places differ in how the total is divided
  (375 against 150 + 220; 625 with 125 between against 220 + 150 + 220); the text is the rule and the drawing an example.
- **Public garage**: čl. 5 st. 2 tač. 9 names every public garage, čl. 44 st. 1 the articles for one from 300 vehicles. A smaller garage
  still falls under the decree; čl. 50 st. 1 sets its accessible places and čl. 6 st. 2 the residual condition. No gap.
- **Post halls and 'sve ostale građevine' (group 16)**: the residual condition of čl. 6 st. 2 applies. No gap.
- **References** (čl. 12 st. 4 and 5, 22 st. 7, 26 st. 4, 49 st. 1, 58 st. 1, two titles of 10/04 in čl. 64 and 67): wrong numbers, the
  target is clear from the text in each case. Mechanical; čl. 49 st. 1 is already in the lint list.
- **99/14 čl. 4** replaces an amount that čl. 63 st. 2 does not print: a slip of the amending act, handled in `meta.json`.
- **Croatian čl. 60 st. 1 cites čl. 64**, the other two versions čl. 65: a slip in one language version; the period is in čl. 65.
- **Fines and the Zakon o prekršajima**: the highest fines (10.000, 5.000 and 3.000 KM) are within čl. 22 st. 7. No conflict.
- **Time limits, čl. 65 beside čl. 51**: čl. 51 is about reconstruction, čl. 65 about all existing public and business buildings; čl. 65 asks
  more and meets both. Against the cantonal laws: the nine candidates.

## Weighed, not candidates

- **Fines of the decree vs FBiH law čl. 107, 109 and the cantonal laws**: different regulations, so different misdemeanours. Fine
  ranges of two regulations do not clash by themselves (Zakon o prekršajima čl. 12 st. 3 and 24; the reading of the rejected BIH-0887).
- **Exemptions, čl. 49 st. 4, 52, 53**: special rules inside the decree. A cantonal law that takes the decree's conditions takes them with
  these exemptions.
- **Which buildings**: the cantonal laws name buildings with 'više stambenih jedinica' (K10 and ŽZH: ten or more flats), the decree those
  with ten or more. The wider cantonal class adds buildings and takes none away.
- **Adaptable flats**: 10 % + 1 (čl. 22 st. 6) and smaller cantonal shares (K10, BPK, USK čl. 191): minimums, the higher meets both.
- **Design review**: čl. 58 (legal person) and the cantonal review articles can be met together; in K10 čl. 24 the reviewer acts
  through a legal person.
- **Citations of the decree**: BPK čl. 86 st. 2 cites 10/04, replaced before that law was adopted; TK čl. 83 st. 2 uses the title of 10/04 without a
  number; USK and ŽP cite 48/09; ZDK names the federal decree without a number. FBiH law čl. 112 st. 3 lists 10/04. Čl. 67 of the decree
  replaces 10/04, so the reference passes to the decree in force. Out-of-date references, no opposite duties.
- **FBiH law čl. 112 st. 3–4 vs čl. 67**: the Government replaced its own decree when bringing it into line with the law.
- **Definitions, čl. 4**: read by hand, no circle and no term with two meanings.
- **Health premises** (health rulebook čl. 2 st. 2, USK hospital rulebook čl. 9, ZDK hospital law čl. 14): no measures of their own.

## Not in the corpus

The cantons' own acts on accessibility: KS decree 5/00 (kept by the KS law čl. 67 st. 2 and 180), and those that K10 čl. 10 st. 6, ŽZH čl. 9 st. 4 and 96 st. 2,
and HNK gradnja čl. 8 st. 2 require. Not compared; a follow-up issue takes them.
