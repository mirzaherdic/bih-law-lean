# MH-167: Tuzlanski kanton, Zakon o srednjem obrazovanju i odgoju: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-tuzlanski/zakon-o-srednjem-obrazovanju-i-odgoju/` (Закон о средњем образовању и одгоју, Službene
  novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25,
  18/25): all 194 entries, čl. 1–185 with 34a, 35a, 94a, 101a, 125a and 135a (both emptied by 5/25), 131a, 136a, 165a.
  Read in nine `show.py articles` pages; scope, definitions (čl. 1, 5), transitional and final articles (čl. 166–185)
  first. The text history of the provisions behind each pair was checked in
  `scripts/corpus/amendments/canton-tuzlanski-zakon-o-srednjem-obrazovanju-i-odgoju.json` and `meta.json` (notes on
  each amending law; the amending laws' own transitional articles are not part of the act).
- State framework laws, read in full: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61) and Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni
  glasnik BiH 63/08, čl. 1–25).
- Other TK acts, matching articles only: Закон о основном одгоју и образовању (čl. 82 st. 3, 87, 104; the music-school
  articles čl. 5, 34, 35, 49 for the integrated art school of secondary čl. 13 st. 9); Закон о образовању одраслих
  (9/15, 5/22: čl. 2 tač. b, 7 st. 3, 10, 11). FBiH Zakon o radu (26/16 … 39/24) čl. 94 for čl. 105.
- Tool output read: `$TMPDIR/mh167/rl-zakon-o-srednjem-obrazovanju-i-odgoju.txt`, `triage.jsonl` (this act's entry),
  `definitions.txt`. Earlier findings and leads read for precedent: BIH-0018 (overlapping fine ranges), BIH-0259/0260/
  0296/0297 (equal representation on boards), `mh-146-education-candidates.md` (census, parents' council), `mh-158-zp-
  secondary.md` and `mh-474-usk-education.md` (63/08 pools, advisory council, foreign-language teaching).

## 2. Proposed candidates (2)

### Candidate A. Difference subjects due 'najkasnije do 15. априла текуће школске године' for a transfer the act allows after 15 April

- **Title**: Pupil who changes educational programme must pass the difference subjects 'najkasnije do 15. aprila tekuće
  školske godine', otherwise repeats the grade (TK Zakon o srednjem obrazovanju i odgoju čl. 63 st. 5–6; the school is
  fined if it does not enable it, čl. 164 st. 1 tač. t), while the transfer may be approved at any time (same field,
  čl. 63 st. 1) or until the end of the third grade (čl. 63 st. 2): for a transfer approved after 15 April the deadline
  has passed before the duty arises.
- **Kind**: impossible_duty. **Scope**: intra_act. **Severity guess**: medium (narrow cases, but the act's consequence
  is that the pupil repeats the grade and the school is fined).
- **Norms** (act `Закон о средњем образовању и одгоју`, gazette `Službene novine Tuzlanskog kantona 10/20 – prečišćeni
  tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25` for all):
  1. čl. 63 st. 5 (duty): "утврђену разлику наставних предмета дужан је положити најкасније до 15. априла текуће
     школске године"
  2. čl. 63 st. 1: "Ученик може прећи из једног у други образовни програм у оквиру исте струке, највише једанпут у току
     средњошколског образовања, на основу одлуке наставничког вијећа школе"
  3. čl. 63 st. 2: "Ученик може прећи из једног у други образовни програм у оквиру различите школе или различите
     струке … али најкасније до завршетка трећег разреда"
  4. čl. 63 st. 6: "Ако не положи разлику наставних предмета у року из става (5) овог члана ученик понавља разред."
  5. čl. 42 st. 1: "Школска година траје од 1. септембра текуће до 31. августа наредне календарске године."
  6. čl. 164 st. 1 tač. t: "ne omogući učeniku polaganje razlike predmeta do 15. travnja tekuće školske godine"
- **Reasoning.** Addressees: the pupil whose transfer is approved (st. 5, duty 'dužan je položiti'), and the school,
  fined 2 000–5 000 KM if it does not enable the exam by the same day (čl. 164 st. 1 tač. t, 5/25). The difference to
  be passed is the one the teachers' council 'utvrđuje' in the decision approving the transfer (st. 1 and 2, second
  sentence each), so the exam cannot precede the decision. St. 1 sets no time limit for a transfer within the same
  field; st. 2 allows a transfer to another school or field 'najkasnije do završetka trećeg razreda'. The school year
  runs 1 September to 31 August (čl. 42 st. 1), so 'tekuća školska godina' on a day in May is the year ending on the
  next 31 August, whose 15 April is past. Witness: a second-grade pupil whose transfer within the same field (st. 1)
  is approved by the teachers' council on 4 May 2026, with effect at once, the decision fixing two difference subjects.
  The duty governs (an approved transfer, a fixed difference); no exam taken on or after 4 May 2026 is 'najkasnije do
  15. aprila' of the school year 2025/26; st. 6 then makes the pupil repeat the grade and čl. 164 st. 1 tač. t fines a
  school that could not have complied. The same holds for every approval between 16 April and 31 August, under st. 1
  or (until the end of the third grade) st. 2. Control: an approval before 15 April can be met.
- **Text history** (amendments file): the pair 'до завршетка трећег разреда' (st. 2) / '15. априла' (st. 5) is the
  10/20 text. 8/21 čl. 2 changed them to 'првог полугодишта првог разреда' and 'почетка другог полугодишта' (a
  consistent pair); 11/21 čl. 1 restored both. 5/25 čl. 10 added the enrolment-criteria condition and the Ministry's
  consent to st. 2 and 5/25 čl. 30 wrote tač. t with the same deadline. No date of entry into force is needed: the
  defect is in one version of the act.
- **No priority rule**: st. 5 is the only deadline for the difference; no article gives a later exam window for late
  transfers (čl. 83 st. 2 calls the exam on a change of school 'dopunski ispit' and leaves its timing to the minister's
  regulation, čl. 83 st. 9, not in corpus, which could not move a statutory day).
- **Doubts.** (1) The saving reading: a transfer approved after 15 April takes effect from the next school year and
  'tekuća školska godina' is the year the pupil attends the new programme. The state Okvirni zakon čl. 13 st. 4 (the
  source of the 15 April, 'Učenik se upisuje u naredni razred, a škola je dužna da mu omogući polaganje eventualne
  razlike predmeta najkasnije do 15. aprila tekuće godine') supports it for transfers at the end of a grade (enrolment
  in the next grade). TK st. 1–2 say nothing of deferred effect, and for a transfer that takes effect at once (the
  witness) the reading does not help; it would have to read 'tekuća' as 'next'. The candidate rests on the literal
  reading, as BIH-0556 and BIH-0425 do. (2) A teachers' council may refuse to approve after 15 April (st. 1–2 are
  permissions), but once it approves the duty governs and cannot be met. (3) Whether a mid-year transfer is allowed:
  nothing in the act forbids it, and st. 2 'najkasnije do završetka trećeg razreda' contemplates transfers late in a
  year.

### Candidate B. Private schools may teach in a foreign language (TK) vs only a part of the subjects, with the ministry's approval (63/08)

- **Title**: Private secondary schools may teach in a foreign language, with the official languages studied as subjects
  (TK Zakon o srednjem obrazovanju i odgoju čl. 7 st. 7) vs in vocational schools only a part of the subjects may be
  taught in a world language besides the languages of the constituent peoples, with the approval of the competent
  ministry (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity guess**: low (private vocational schools only).
- **Norms**:
  1. Закон о средњем образовању и одгоју (gazette as in A), čl. 7 st. 7: "Изузетно, међународне и приватне школе могу
     наставу изводити на страном језику уз обавезно изучавање језика из става (1) овог члана."
  2. Same act, čl. 7 st. 1: "Настава у школи се изводи на службеним језицима Босне и Херцеговине: босанском, хрватском
     и српском језику"
  3. Same act, čl. 61 st. 1: "У техничкој школи образују се ученици за сложеније захтјеве рада у трајању од четири
     године по општеобразовном и стручном програму средњег стручног образовања"
  4. Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini, Službeni glasnik BiH 63/08, čl. 8 st. 5:
     "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na jezicima konstitutivnih
     naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva."
  5. Same act, čl. 2 tač. b: "Institucija srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao srednja
     tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"
  6. Same act, čl. 24: "Svi zakoni u entitetu Republici Srpskoj, kantonima u Federaciji BiH i Brčko Distriktu BiH … bit
     će usaglašeni sa odredbama ovog zakona"
  7. Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 18/03, čl. 7 st. 1:
     "Jezici konstitutivnih naroda Bosne i Hercegovine upotrebljavat će se u svim školama, u skladu sa Ustavom Bosne i
     Hercegovine."
- **Reasoning.** Addressee: a private secondary vocational school in the canton (founded by a domestic or foreign
  legal or natural person, čl. 13 st. 2) and the Ministry that supervises it. Witness: a private four-year technical
  school in Tuzla (čl. 61 st. 1, a 'srednja tehnička škola' and so a VET institution under 63/08 čl. 2 tač. b) that
  teaches all subjects in English, with Bosnian, Croatian and Serbian taught as subjects, and has no approval of the
  Ministry for teaching in English. TK čl. 7 st. 7 allows it ('Izuzetno' to st. 1, no approval required; the only
  condition is the compulsory study of the official languages). 63/08 čl. 8 st. 5 allows teaching in a world language
  only for 'dio nastavnih predmeta i sadržaja' and only 'uz odobrenje nadležnog ministarstva', next to ('osim na
  jezicima konstitutivnih naroda') the constituent peoples' languages, which 18/03 čl. 7 st. 1 requires in all
  schools; the whole teaching in English without approval is outside that permission. One allows what the other
  forbids.
- **Binding force and priority**: different legal orders, so neither specialis nor posterior orders them; no clause of
  either defers to the other. 63/08 binds the cantons by its own terms (čl. 24 alignment within six months; čl. 23
  st. 2; čl. 2 tač. d takes the competent authorities of 18/03 čl. 1, whose st. 16 obliges them to apply its norms),
  and the TK act copies 63/08 elsewhere (čl. 5 st. 4 = 63/08 čl. 2 tač. c; čl. 122 = čl. 10; čl. 27 st. 4 implements
  čl. 5 st. 3). Whether the State could bind the cantons in education is the question MH-149 left open: if it binds,
  the collision is genuine; if not, no finding (as BIH-0551 states).
- **Doubts.** (1) The decisive reading: 63/08 čl. 8 st. 5 is worded as a permission; the prohibition of teaching more
  than a part, or without approval, in a world language follows only if the permission is exhaustive (the background
  rule being teaching in the constituent peoples' languages, 18/03 čl. 7 st. 1). (2) Whether TK's compulsory study of
  the official languages is their 'use' in the school under 18/03 čl. 7 st. 1 (if so, 18/03 alone is satisfied and
  the collision rests on 63/08 only). (3) TK 'наставу изводити на страном језику' read as the whole teaching; a school
  teaching only a part in English with approval honours both. (4) International schools (also in čl. 7 st. 7 and
  čl. 13 st. 10) are usually general schools, outside 63/08; the witness is a technical school. (5) USK (MH-474) found
  its foreign-language rule compatible with 63/08 čl. 8 st. 5; the TK rule differs in having no approval and no
  'part'.

## 3. Earlier leads (`mh-166-tk-education.md`, "Zakon o srednjem obrazovanju i odgoju"), each dispositioned

1. **čl. 165 st. 1 tač. f vs čl. 164 st. 1 tač. aa** (same conduct, two fine ranges): dropped. A breach of čl. 101
   st. 1, 7, 8, 10, 12 or 13 falls under both: 2 000–5 000 KM (aa) and 1 000–3 000 KM (f) for the school, 1 000–2 000
   and 500–1 500 KM for the responsible person (čl. 164 st. 2, čl. 165 st. 2). (a) No duty conflict for the
   misdemeanour court: the ranges overlap (2 000–3 000 KM; 1 000–1 500 KM), and a fine there meets both (patterns:
   two ranges clash only if disjoint; BIH-0018). (b) Read as f permitting any amount in its range against aa's floor
   (1 500 KM allowed by f, below aa's 2 000), it is settled by specialis: both were written by 5/25 (čl. 30, 31, same
   day, so no posterior), and aa names the paragraphs while f covers 'odredbama članka 101.' as a whole; aa governs the
   six paragraphs and f keeps st. 2–6, 9, 11, 14, 15 (not emptied). Apparent concurrence of two offence descriptions is
   resolved this way by settled principle. Same lead: item dd cites čl. 115 st. 4 (the list of honorary titles) and aa
   cites čl. 101 st. 13 (the minister's regulation), which a school cannot breach as such; čl. 165 st. 1 tač. c fines
   'upiše učenika suprotno odredbi članka 63. stavak (2)', a provision on transfers: mechanical (a fine whose cited
   article has no matching duty is not a conflict).
2. **čl. 63 st. 2 vs st. 5**: proposed, Candidate A (with st. 1, the stronger witness). The 11/21 quotation slip
   ('почетка првог полугодишта' for 'другог'): mechanical, already resolved in the text (meta.json).
3. **čl. 180 st. 4 vs čl. 124 st. 4**: dropped. čl. 180 st. 4 (14/19) obliges schools of other founders to ensure,
   within 30 days of 14/19's entry into force, a board 'u skladu sa članom 124. stavovi (2) i (3)'; čl. 124 st. 4 (in
   the 10/20 text, unchanged since) has their founder appoint the members 'na način utvrđen pravilima škole'. Both can
   be honoured: the founder appoints, under the school rules, a board of the st. 2–3 composition. And temporally
   spent: the 30 days ran in 2019, and st. 2–3 were since replaced (8/21, 10/22). No day on which a school is bound by
   both and no conduct satisfies them.
4. **čl. 111 st. 3 vs čl. 113 st. 4**: dropped. čl. 111 st. 3 (5/25: the trainee's fixed-term contract 'u trajanju od
   12 mjeseci', itself 'U skladu sa propisom iz člana 113. stav (4)') and čl. 113 st. 4 (the Government's regulation
   on the length of the traineeship): a delegated power is bounded by the law; the Government can set 12 months, and
   a regulation setting another length would be a law-vs-bylaw question about a bylaw not in corpus. No two conducts
   collide.
5. **čl. 116 st. 2 vs čl. 126 st. 1 item ц**: dropped. The board decides the loss of the right to further work
   (čl. 116 st. 2) on the Pedagoški zavod's finding (st. 1), and item ц calls it 'drugostepeni organ' for decisions on
   that right. Read with čl. 117 st. 1–2 (the director decides, objection to the board) the board can act in both
   capacities; an odd allocation, but nothing one requires the other forbids.
6. **čl. 13 st. 5 (5/25)** vs čl. 41 st. 1, 56 st. 2, 69 st. 6 (and čl. 101 st. 1, 124 st. 4, 129 st. 1): dropped. A
   public school founded by way of exception by a church or another person has a founder other than the Assembly or a
   city/municipality, so čl. 41 st. 2, 56 st. 3, 101 st. 2 and 124 st. 4 (the other-founder rules) govern it, and
   they match čl. 13 st. 5 (founder's acts, Pedagoški zavod's opinion, Ministry's consent). čl. 69 st. 6 (enrolment
   plan) is not among the matters of čl. 13 st. 5. čl. 13 st. 5 lets the founder regulate the choice of the director;
   it does not exclude the board's appointment after a competition (čl. 126 tač. g, 129 st. 1), which such acts can
   provide. Against the framework (18/03 čl. 52 st. 1, procedure left to cantonal laws and school acts): the same.
7. **čl. 5 st. 1 (six kinds) vs čl. 57 st. 1 (adds mixed and special-purpose schools)**: dropped. čl. 5 st. 1
   distinguishes schools 'zavisno od vrste obrazovnog programa'; a mixed school runs programmes of the listed kinds
   (čl. 57 st. 1 tač. g) and a special-purpose school is a vocational school for a particular occupation. Not a
   definition defect (no term defined twice, none unsatisfiable) and no permission is forbidden.
8. **čl. 177 st. 2 (Ministry) vs čl. 64 st. 3 (minister); čl. 172 naming čl. 8 in st. 2 and 3, čl. 69 in st. 1 and 3**:
   mechanical; deadlines spent (2011–2019).
9. **čl. 101 st. 4 'Лица из става (1)'; čl. 121 st. 3 garbled; čl. 135 st. 2 'чл. 134 тачке а) и ј)'; čl. 65 st. 3
   'organ škole' unnamed; čl. 95 st. 1 ending on item б with a comma; čl. 154 st. 1 'општих услова'; 'Скупштина
   Канона' (čl. 129 st. 2)**: mechanical (listed in section 6). čl. 154 st. 1 reads as the general conditions of
   čl. 94a, applied to student homes by čl. 148 st. 2.
10. **čl. 25 st. 7 vs st. 6**: dropped. St. 7 applies to the closure and to the temporary interruption alike ('Aktom o
    prestanku odnosno prekidu rada škole'): the Ministry's interruption act under st. 6 must set its date not before
    the end of the current school year. Both can be honoured (an odd but feasible result). čl. 47 (interrupting
    educational work for weather or epidemics) is a different measure.

## 4. Considered and dropped

Within the act:
- čl. 105 st. 2 ('дужем од три мјесеца': dismissal) and st. 3 ('краћем од три мјесеца': suspension): exactly three
  months falls under neither (a strict split, `Band.strict_split_gap`): a hole, not a conflict. Not a gap: the act's
  domain covers the status of teachers (čl. 1 st. 1), but čl. 117 st. 1 gives the director the decision on employees'
  rights and obligations 'ako zakonom nije drugačije propisano' (a power to decide is an outcome), and the FBiH Zakon
  o radu applies subsidiarily (its čl. 94 tač. h ends the contract only for 'dužem od tri mjeseca', so it does not fill
  the hole but confirms the general regime). st. 1 (unfitness for listed offences) with st. 3 (a person convicted of a
  listed offence to under three months must report back to work, st. 3 second sentence): st. 1 attaches no duty of its
  own beyond st. 2, 4, 5 and čl. 128; no collision. Same pair in primary čl. 87 (identical).
- čl. 46 st. 2: one sentence, both branches at 'најмање 90%' (may finish at 90 % or more; otherwise must extend until
  90 %): complementary, no hole or overlap; st. 3 (minister may end the year with less) and st. 1 (full annual fund)
  are exception and rule. Since 5/25 deleted st. 4 no fine refers to čl. 46 (unlike primary čl. 134).
- čl. 79 st. 3 and čl. 63 st. 6 ('ponavlja razred') vs čl. 71 st. 2 (the same grade only once): specialis; a pupil who
  has used his repetitions loses regular status (čl. 70 st. 1 tač. b) and may continue as a polaznik (čl. 71 st. 4).
- čl. 108 st. 1 (at most 35 hours of educational work in the 40-hour week) vs st. 2 (up to six lessons above the norm,
  'Izuzetno', counted as overtime, st. 3): express exception, and overtime lies outside the 40-hour week.
- čl. 45 st. 1 vs st. 2 and čl. 165 st. 1 tač. a; čl. 40 st. 1 vs st. 4; čl. 42 st. 2 vs st. 3; čl. 69 st. 1 vs st. 2
  (age 17 vs 19 for special-needs schools, without competition vs competition, st. 3); čl. 68 st. 3 vs st. 4; čl. 79
  st. 3 vs st. 4; čl. 101 st. 1 vs st. 4–5; čl. 126 st. 1 tač. a vs čl. 132 st. 1 tač. d; čl. 126 st. 1 tač. g vs
  čl. 129 st. 9 (the Ministry consents for Assembly-founded schools); čl. 132 st. 1 tač. k and čl. 117 st. 1 vs
  čl. 116 st. 2; čl. 25 st. 5 vs st. 6: express exceptions or specialis.
- čl. 101a st. 1 vs st. 3 (three years; replacement contracts do not convert): exception, same threshold, consistent.
- čl. 129 st. 10 (majority of all board members) with st. 13 (a member who is a candidate does not take part): with
  three members, two candidate members would leave one voter and no majority; the competition then fails and čl. 131
  (acting director) applies. A contingent failure of a procedure, not an impossible duty (no article requires an
  appointment from every competition).
- čl. 5 st. 6 / čl. 69 st. 1 ('није старије од 17 година') vs čl. 5 st. 8 ('старије од 18 година'): a person who
  finished primary school and is past 17 but not past 18 at enrolment is neither a regular pupil nor a polaznik. Two
  definitions, not one term defined twice; the outcome (no enrolment as a regular pupil) follows from čl. 69 st. 1, so
  no gap; the adult education law counts 'druga lica koja se obrazuju, a da pri tom nemaju status učenika' as adults
  (čl. 2 tač. b).

Against the state framework laws:
- 18/03 čl. 51 st. 3 (equal representation of staff, founder, local community, parents) vs čl. 124 st. 2–3 (three
  members, the founder's member also representing the local community, and in technical schools the labour market):
  every group represented, none ahead, on the reading BIH-0296 and five others were rejected on. 63/08 čl. 16 st. 2:
  pools, not seats (MH-146, MH-474).
- 18/03 čl. 51 st. 4 (national structure 'u datom trenutku … u principu prema popisu stanovništva u BiH 1991') vs
  čl. 124 st. 5 ('по важећем попису становништва'): TK names the current census expressly, but the framework's own
  reference point is unclear ('u datom trenutku' and 'u principu … 1991') and 'odražavati' with three seats is too
  imprecise to collide (MH-146, State 5; MH-158 preschool). Recorded here as the closest miss against 18/03.
- 18/03 čl. 53 st. 3 tač. f (the parents' council 'kandiduje i bira' the parents' representative) vs čl. 124 st. 2–3,
  7 and čl. 140 st. 5 (Government appoints after a public competition; the council 'predlaže'): čl. 51 st. 3 leaves the
  procedure to law, and appointment on the council's proposal is a procedure (MH-146). 18/03 čl. 53 st. 2 (the council's
  procedure in the school's general acts) vs čl. 140 st. 7 (the minister's regulation): both instruments can coexist.
- 63/08 čl. 9 st. 2 (the school-designed part at most 30 % of the whole curriculum) vs čl. 40 st. 4 (religious schools:
  specific contents above 30 % but not above 35 % 'у односу на утврђени наставни план и програм'): dropped. Overlap
  doubtful: a religious school is equivalent to a gymnasium (čl. 60 st. 4) and prepares for further education (st. 3);
  whether it is a VET institution under 63/08 čl. 2 tač. b rests on its 'srednja stručna sprema društvenog smjera'
  (st. 8) and the classification of occupations, not in corpus; and 'u odnosu na' may state a ratio to the rest of the
  plan (35:100 is under 26 % of the whole). čl. 40 st. 1 (30 % of the common core) is within 30 % of the whole.
- 63/08 čl. 8 st. 2 and čl. 9 st. 3 (the competent minister adopts the VET curriculum and approves the school part) vs
  čl. 41 st. 2 and čl. 40 st. 3 (the founder adopts with the Ministry's prior consent; the teachers' council sets the
  specific contents with the Ministry's consent): cumulative acts, all can be made.
- 63/08 čl. 7 st. 4 (the minister's decision sets the conditions of transfer) vs čl. 63 st. 2: a decision within the
  law's conditions honours both.
- 63/08 čl. 18 st. 1 (an advisory council in every VET school, drawn from the local labour market) vs čl. 138 st. 1–2
  (vocational schools; seven members from the labour market, local community and staff): silence for technical
  schools leaves the framework rule in place; st. 1 names a pool (MH-158 ZP secondary).
- 63/08 čl. 5 st. 2 (tripartite councils with employers, unions, authorities) vs čl. 27 st. 3 (nine members, adding
  schools and the employment service): includes all required groups.
- 18/03 čl. 13 st. 4 ('15. aprila tekuće godine', the pupil enrolled in the next grade) vs čl. 63 st. 5–6: TK's 'tekuće
  školske godine' is the same day or later; the framework says nothing of failure, so st. 6 (repeat) collides with
  nothing. Used as a doubt in Candidate A.
- 18/03 čl. 12 st. 5 (right to compete for any secondary school) vs čl. 69 st. 1 (age 17): an age rule for all applicants
  does not deny equal competition (MH-158 ZP secondary).
- 18/03 čl. 9, 10, 17, 19, 26, 29–31, 40, 42, 52, 54, 55 against the matching TK articles (čl. 9, 10, 66–69, 13, 19,
  36, 41, 126, 141, 142): the canton copies or narrows; no collision.

Against other TK laws:
- Primary čl. 104 (board) and čl. 87 (fitness) are word for word secondary čl. 124 and čl. 105: no law-vs-law pair. For
  an art school running primary and secondary programmes (secondary čl. 13 st. 9), both laws give a three-member board
  of the same composition.
- Primary čl. 82 st. 3 tač. a (taking over an employee on the Commission's decision) vs secondary čl. 101 st. 4 tač. a
  (no such decision named): each governs its own school's hiring; tač. e and g both require the Ministry's consent.
- Adult education law čl. 2 tač. b (adults: over 15 without primary school, over 18 with it, and others without pupil
  status) vs secondary čl. 5 st. 8 and čl. 71 st. 4: compatible. Adult law čl. 10–11 (accreditation of providers,
  secondary schools included) vs secondary čl. 57 st. 2, 147: cumulative.

## 5. Techniques

- **semantic**: every article read and paired against its neighbours, the two framework laws and the matching TK
  articles; results in sections 2–4.
- **finite_case**: the triage lead 'čl. 164 st. 1 tač. f' (issuing a certificate before registration, čl. 20 st. 2):
  one condition, one fine, no case split to enumerate. The fine lists of čl. 164–165a were checked item by item against
  the articles they cite (one overlap, item 1 of section 3; the rest are distinct conduct). No finite-case candidate.
- **threshold_grid**: provisions with amounts, counts, periods or percentages against thresholds: čl. 105 st. 2–3
  (prison term, 'дужем од три мјесеца' / 'краћем од три мјесеца'); čl. 106 st. 1 and čl. 136 st. 1 ('kazna zatvora
  veća od pet godina', one provision per addressee); čl. 46 st. 2 ('najmanje 90%' twice); čl. 45 st. 1–2 with čl. 165
  st. 1 tač. a (more than 7 lessons a day, 35 a week); čl. 40 st. 1, 4 (30 %, 35 %); čl. 78 st. 2 (averages 'најмање
  4,50 / 3,50 / 2,50 / 2,00'); čl. 83 st. 6 (absence 'више од једне трећине'); čl. 86 st. 3 tač. j ('19 i više časova');
  čl. 101a st. 1, 3 ('дужи од три године'); čl. 5 st. 6 / 8 and čl. 69 st. 1–2 (age at enrolment 17 / 18 / 19);
  čl. 94a st. 1 tač. b (18–65); čl. 125 st. 4 (90 days), čl. 131 st. 3 (six months), čl. 131a st. 4 (60 + 60 days).
  Groups where two or more provisions sort the same cases by the same measure: (1) **čl. 105 st. 2 and st. 3**, the
  length of a prison sentence of a school employee, 'у трајању дужем од три мјесеца' and 'у трајању краћем од три
  мјесеца': grid-eligible; both bounds exclusive, so a hole at exactly three months (no overlap, no clash; the hole is
  not a gap, section 4). (2) **čl. 5 st. 6 (= čl. 69 st. 1) and čl. 5 st. 8**, age at enrolment, 'није старије од 17
  година' and 'старије од 18 година': grid-eligible as two classes of one measure; a hole between 17 and 18 (not a
  defect, section 4). (3) čl. 45 st. 1, st. 2 and čl. 165 st. 1 tač. a, weekly load, '≤ 35' / '> 35 with the Ministry's
  decision' / fined '> 35 contrary to st. 1': contiguous, the exception settles. (4) čl. 40 st. 1 and st. 4: different
  bases (common core / plan), exception. (5) čl. 101a st. 1 and st. 3: same threshold, exception. čl. 46 st. 2 is one
  provision with complementary branches at an inclusive 90 % (triage: not eligible, agreed). čl. 78 st. 2: literally
  overlapping floors, read as the highest band reached (as ZP čl. 62 st. 3, MH-158). No schedule was run.
- **dead_rule**: searched by reading every article; no rule whose own conditions cannot hold together (čl. 63 st. 2's
  'do završetka trećeg razreda' and st. 5 make a duty impossible in some cases, Candidate A, not a dead rule).
- **impossible_duty**: the reading-lead list has 13 event deadlines, none inserted by an amending law ('amended':
  false): every period counted from an entry into force names the law it counts from (17/11, 9/15, 6/16, 14/18, 14/19;
  čl. 166–181), and the amending laws' own transitional articles (8/21 čl. 16–18, 10/22 čl. 15–18, 5/25 čl. 32–34, …)
  were not written into the act. So the BIH-0556 pattern does not occur. čl. 171 st. 3 and čl. 172 st. 1, 2, 4 ('do
  početka naredne školske godine', 'u roku od godine dana', no reference point) are 17/11 text, spent, and the
  consolidated text keeps the validity of the consolidated laws (čl. 185). Candidate A is the one impossible duty found.
- **definition_defect**: definitions.txt lists six definitions for this act (čl. 4 st. 2, 3; čl. 5 st. 5; čl. 58; čl. 111;
  čl. 126 st. 3), no circle and no same-scope pair; the other-act pairs with the primary and preschool laws (inkluzija,
  jednak pristup, odgovarajuće obrazovanje, pripravnik, raspolaganje stvarima) are controls. The tool misses čl. 5
  st. 1–4, 6–18; read by hand: no term defined twice in the act's scope, none unsatisfiable or indeterminate ('redovan
  učenik' čl. 5 st. 6 is restated by čl. 69 st. 1; 'polaznik' st. 8; 'pripravnik' čl. 111 st. 1 as 5/25 wrote it).
- **gap**: express domain, čl. 1 st. 1: "Овим законом уређује се обављање дјелатности средњег општег образовања,
  средњег стручног образовања, обуке и одгоја у средњој школи, оснивање, организација и финансирање рада средње
  школе, … статус наставника, стручних сарадника и сарадника, статус ученика, образовање и обука одраслих". Searched:
  čl. 105 (three months: residual director's decision, čl. 117 st. 1, and Zakon o radu), enrolment between 17 and 18
  (čl. 69 st. 1 gives the outcome), adult education (the Zakon o obrazovanju odraslih governs, čl. 171 st. 2 called
  for it), failed competitions (čl. 131, 131a). None is a gap; matters left to bylaws or school rules are discretion.
- **temporal_scope**: one consolidated version with the amending laws applied (meta.json). Pairs that depend on
  dates: čl. 180 st. 4 vs čl. 124 st. 4 (spent 2019 duty; section 3 item 3); čl. 63 st. 2/5 text history (8/21 and
  11/21; Candidate A). čl. 182 applies 6/20 from the school year 2019/2020, which began before 6/20 was published
  (retroactive application; the same in primary čl. 153); not a finding kind. 8/21 čl. 16 (mandates ended) was held
  unconstitutional (U-30/21) and is not in the act. Against the framework laws (2003, 2008) posterior does not cross
  legal orders; Candidate B depends on no date.
- **joint_compliance**: composition rules read: čl. 27 st. 2–3 (tripartite council: 3 employers' members, 2 + 1 by the
  chambers, 3 schools, 1 employment service, 1 Ministry, 1 union = 9); čl. 124 st. 2–3, 5, 13 (three members, one per
  group, national structure, exclusions) with 18/03 čl. 51 and 63/08 čl. 16; čl. 135 st. 1 ('најмање три члана' of a
  three-member board: the whole board); čl. 129 st. 10, 13 (majority of all members, candidate members abstain;
  section 4); čl. 138 st. 2 (seven members from three pools); čl. 140 st. 2–3 (one per class, two per grade); čl. 141
  st. 2; čl. 153 st. 2–3 (home board of three, one per group). All can be met together; no tool was run.

## 6. Mechanical, not recorded

- čl. 101 st. 4 'Лица из става (1) овог члана' (st. 1 names no persons; the employees of the school are meant).
- čl. 121 st. 3 'Izvještaj o izvršenom stručnom nadzoru škola Pedagoški zavod je dužan dostaviti svakih šest mjeseci'
  (recipient garbled).
- čl. 135 st. 2 'чланом 134. тачке а) и ј)' without the paragraph (čl. 134 st. 1).
- čl. 65 st. 3 'organ škole' unnamed.
- čl. 95 st. 1 ends on item б with a comma (5/25 deleted item ц).
- čl. 154 st. 1 'поред општих услова' (now čl. 94a's 'opći uvjeti').
- čl. 129 st. 2 'Скупштина Канона'.
- čl. 164 st. 1 tač. dd (čl. 115 st. 4, a list of titles), tač. aa (čl. 101 st. 13, the minister's regulation); čl. 165
  st. 1 tač. c ('upiše učenika' contrary to čl. 63 st. 2, a transfer rule); čl. 165 st. 1 tač. k ends '132..'; čl. 165
  st. 3 fines board members for 'prekršaj iz članaka 126. stavak (1)', a list of powers.
- čl. 177 st. 2 (Ministry) vs čl. 64 st. 3 (minister); čl. 172 st. 2–3 (čl. 8 twice) and st. 1, 3 (čl. 69 twice);
  čl. 172 st. 3 still lists the regulation of čl. 52 that čl. 181 st. 2 sets again.
- čl. 126 st. 1 tač. g ends with a full stop inside the list (as printed, meta.json).

## 7. Coverage

Every entry of the act was read in full (194 of 194, including the two emptied by 5/25, čl. 125a and 135a, which have
headings only). Both framework laws were read in full (61 and 25 articles). Nothing could not be read. Ambiguous
provisions, noted where they matter: čl. 63 st. 5 ('tekuće školske godine', Candidate A), čl. 121 st. 3 (garbled),
čl. 40 st. 4 ('u odnosu na'), čl. 13 st. 5 (scope of 'svojim aktima regulirati'). Reading economy: the Cyrillic pages
were read in a Latin transliteration made in `$TMPDIR` for reading only; every quote above was copied from `show.py
article` output in the original script.


## Parent session's decisions (MH-167)

Reread against the articles. Recorded: candidate A as **BIH-0660** (impossible_duty, low, the saving reading written as
the main doubt), candidate B as **BIH-0661** (low, resting on the exhaustive reading of 63/08 čl. 8 st. 5). The grid
groups in Cyrillic (čl. 105 st. 2–3, čl. 5 st. 6 and 8) are recorded as `unsupported` for the grid (run.py reads Latin
text only) and read by hand as here.
