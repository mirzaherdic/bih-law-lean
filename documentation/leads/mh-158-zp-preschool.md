# MH-158: Županija Posavska, Zakon o predškolskom odgoju i obrazovanju: what was compared, recorded, dropped and left

Read for MH-158: every article of `corpus/canton-posavski/zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj/`
(8/08 with 10/16, 11/22 and 6/26 applied; 98 entries; scope čl. 1–3, the binding clause čl. 3 and the transitional
and final articles čl. 92–97 first), and the whole state Okvirni zakon o predškolskom odgoju i obrazovanju u BiH
(`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`, 88/07, 55 articles). Each
lead of `documentation/leads/mh-528-zp-preschool-adult.md` on this act is dispositioned below. The state-vs-canton
precedence question is the one MH-149 recorded (a certify session settles it once); every entity_vs_state candidate
repeats it. The ŽP law repeats the framework's binding clause for itself (čl. 3).


## Parent session's decisions (MH-158)

All five drafts were reread against `articles.jsonl` and the state Okvirni zakon 88/07 and recorded as **BIH-0560 to
BIH-0564** (in the order of the drafts below). The parent session wrote a discovery schedule for čl. 92 st. 2–3
(`scripts/discovery/schedules/zp-pou-92.json`) from the reading given here.

The parent session **reversed** one drop: board size čl. 62 st. 4 (3 to 5) against parity čl. 63 st. 1. MH-489 read
'ravnopravna zastupljenost' as near-equal, and noted that 'paritetna' is the word the texts use for equal numbers
(BIH-0259). On that reading a board of four or five, which st. 4 allows, cannot be paritetna among three groups. The
pair is recorded as **BIH-0567** (permission_conflict, intra_act, low), with the reconciling reading as its doubt: the
founder must pick three.

## Recorded (5 candidates)

| Pair | Kind, scope | Analog |
|---|---|---|
| ŽP čl. 67 (11/22: a director may hold a degree in class teaching or subject teaching) vs state čl. 37 st. 2 (preschool education, pedagogy, special pedagogy or psychology; exception only for a distinguished preschool teacher) | permission_conflict, entity_vs_state | certified BIH-0342, BIH-0345 |
| ŽP čl. 49 st. 1–2 (after a repeated competition, a person who does not meet the conditions may be engaged as educator on an external contract, up to 90 days) vs state čl. 54 st. 1 (educators working with children must have higher education in preschool education), čl. 30 | permission_conflict, entity_vs_state | certified BIH-0347 |
| ŽP čl. 14 ('predškola' at a primary school carried out by specially trained class teachers) vs state čl. 29 st. 2, čl. 30, čl. 54 st. 1 | permission_conflict, entity_vs_state | certified BIH-0346, BIH-0541 |
| ŽP čl. 66 st. 1–2, čl. 64 tač. e (the board appoints every director, private institutions included, the founder consenting) vs state čl. 37 st. 4 with čl. 53 st. 2 (the founder appoints a private institution's director) | duty_conflict, entity_vs_state | certified BIH-0341, BIH-0344 (who appoints) |
| ŽP čl. 5 st. 3 (written by 6/26: Pravilnik on discrimination 'u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona'; read in the act, the period ended 12. 6. 2009) | impossible_duty, amendment | certified BIH-0514, BIH-0522 |

## Leads of MH-528 on this act (each dispositioned)

- **Wrong references** čl. 22 st. 2 ('članka 19.' for the conditions of čl. 20 st. 2), čl. 49 st. 1 ('članka 45.' for
  čl. 46), čl. 49 st. 2 ('stavka (2)' in st. 2 itself, st. 1 meant): mechanical errors, not findings (the linter does
  not catch references whose target exists). Read through in the candidates where they matter (čl. 49).
- **Board size čl. 62 st. 4 (3 to 5, 6/26) vs parity čl. 63 st. 1**: dropped. A board of three (one each from the
  founder, the parents' council and the staff) honours both, so the duties are jointly compliable; on the strict
  reading of 'paritetne zastupljenosti' (equal numbers) the founder's choice narrows to three, on the reading BIH-0343
  was rejected on (as near equal as the size allows) every size works. Before 6/26 the range was 5 to 7 (six worked).
  No transitional clause for sitting boards of 6 or 7 (temporal note below). Recorded under joint_compliance.
- **čl. 62 st. 1 (members by public competition) vs čl. 57 st. 1 tač. f, čl. 71 st. 3 tač. f (the councils nominate
  representatives)**: dropped; the councils' nominees take part in the competition, the structure of state čl. 36 st. 2
  with čl. 33 tač. f and čl. 38 tač. e. Both can be met.
- **Who proposes the annual work programme**, the director (čl. 69 tač. b) or the professional council (čl. 44 st. 3,
  čl. 57 st. 1 tač. c): dropped; the director chairs the council (čl. 57 st. 3, čl. 69 tač. d) and proposes within it;
  the board adopts on the council's proposal. Same in state čl. 27 st. 2, čl. 33 st. 2.
- **In-service training programme**, the council (čl. 57 st. 1 tač. b) or the minister (čl. 53 st. 2): dropped; two
  levels (the minister's canton-wide programme, the institution's programme within it), as state čl. 33 tač. b and
  čl. 52 tač. e.
- **čl. 44 after 6/26** (report on the calendar year, by the end of June, to the municipal/city service, which adopts a
  report the board adopted): dropped; a second adoption after the board's is not a collision, and both deadlines can be
  met. Against state čl. 27 st. 3 (report on the past working year to the competent institutions by the end of
  September): two reports for two periods can both be made, and the June date meets 'najkasnije do kraja septembra';
  no conduct is excluded. čl. 91 fines a breach of čl. 44 st. 4: consistent.
- **čl. 90** (fine for not delivering the Statute and Pravilnik to the municipal/city service 'na davanje suglasnosti')
  vs čl. 60 st. 1 (the founder consents) and st. 4 (delivery within eight days): dropped, a drafting slip; the
  offence is the non-delivery of čl. 60 st. 4, and the Pravilnik's name differs only in wording.
- **čl. 2 st. 3 (preschool institutions are public institutions) vs the private institutions of čl. 10 st. 1, čl. 16
  st. 1 and 4, čl. 17 st. 3, čl. 28 st. 1**: dropped; read with its second half ('koje djelatnost predškolskog odgoja
  obavljaju kao javnu službu'), it qualifies the activity as a public service; no duty or permission turns on the
  words, and the act regulates private institutions throughout. Not a definition defect: no term is defined.
- **Ages** six months (čl. 24 st. 1, čl. 46 st. 3), the seventh month (čl. 27 st. 1), one year (čl. 32 st. 2, čl. 34):
  dropped; a child of six completed months is in its seventh month (one boundary in two words); čl. 32 st. 2 and čl. 34
  describe the content of programmes, they do not bar a younger child from nursery. The framework's jaslice also start
  at six months (state čl. 19, identical); čl. 24 st. 1 'od rođenja' describes programme purposes.
- **'Predškola'** compulsory for all (čl. 14) vs programmes for children not otherwise covered (čl. 30 tač. f, čl. 37
  st. 1): dropped; the children already in a kindergarten receive the preschool year there; čl. 30 tač. f and čl. 37
  st. 1 describe the separate programme for the others (BIH-0374 was rejected on the same reading of the RS law).
  'minimalno 272 do 306 sati' (6/26) is a band, not two minima. 'nastavnici predškolskog odgoja' in čl. 14 are the
  educators. The class-teacher limb of čl. 14 is recorded against the framework (above).
- **čl. 68** acting director for at most two months (st. 2) and a new competition within 30 days (st. 3): dropped;
  st. 2 applies after a failed competition, st. 3 after a dismissal: different situations. What happens if the
  repeated competition fails too is left to the Zakon o ustanovama (čl. 64, 69 refer to it), not in corpus, so no gap
  can be claimed.
- **čl. 69 tač. f** (the director concludes external contracts) vs čl. 49 st. 1 (the board's consent): compatible (the
  director concludes, with consent). After 6/26, čl. 48 st. 4 ('ugovor o radu' without a competition, at most 90 days,
  with the board's consent) is an exception ('Iznimno') to čl. 48 st. 1 and to čl. 64 tač. f: specialis.
- **čl. 50 st. 1** (convicted persons barred) vs st. 2 (the board 'cijeni' unworthiness in each case): dropped; st. 2
  names the body that establishes in each case whether the bar applies; it has no words of permission to admit a
  person st. 1 bars.
- **čl. 46 st. 2** (educators have higher education) vs st. 4 (the type left to the Standards): dropped; the law fixes
  the level, the Standards the details ('bliže će se definirati'), as state čl. 29 st. 1–2.
- **čl. 92 st. 2–3** (exactly 20 years): not a gap; st. 1 gives the outcome for every educator neither st. 2 nor st. 3
  covers (the reading for the threshold schedule is given to the parent session). All periods ended (six years from
  12. 12. 2008). Not an entity_vs_state collision: st. 2 copies state čl. 54 st. 2, st. 3 is the transition state
  čl. 54 st. 3 leaves to the canton.
- **Funding overlaps** (salaries: founder čl. 75 st. 1 tač. a, health ministry čl. 80 st. 1 tač. b, canton čl. 77
  st. 1; didactic material čl. 75 st. 1 tač. f, čl. 78 st. 1): dropped; duties to provide funds can all be met at once
  (no conduct excludes another), the specific funder for medical staff and the 'predškola' teachers reads as specialis,
  and each 'dio' is a share. The framework has the same overlaps (čl. 40, 43, 45). Food for 'predškola' in a preschool
  institution from the founder's budget (čl. 77 st. 2) against food paid by users (čl. 76 st. 2): čl. 77 st. 2 with
  čl. 14 ('besplatan') is the special rule.
- **Regulations**: čl. 93 st. 2 tač. f and čl. 94 both give the Ministry the educational programme within 60 days
  (the same duty twice); čl. 39 st. 2 (the minister) and čl. 77 st. 3 (the Ministry) name the same body; čl. 93 st. 4
  vs čl. 80 st. 2 (the health ministry, its minister): one body. čl. 93 st. 3 asks the founder for regulations under
  čl. 76 (set by the municipal/city council, which is the founder of a municipal institution) and čl. 79 (which
  authorises none): a drafting slip, not impossible (the founder can adopt criteria), and the period ended in 2009.
- **čl. 5 st. 3** (6/26, six months 'od dana stupanja na snagu ovoga Zakona'): recorded as impossible_duty (above).
- **čl. 19 st. 1** (conformity check of the founding act covers founders under čl. 16 st. 2 and 4, not the Assembly,
  st. 3): dropped; nothing forbids the Assembly to submit its act, čl. 19 st. 2 sends the procedure to the Zakon o
  ustanovama, and čl. 26 st. 2 tač. a asks every founder for the Ministry's decision; no conduct is excluded.
- **čl. 86** ('Zavod za školstvo u Mostaru') against the other Posavski laws' 'Zavod za školstvo': naming, not a
  conflict.

## Further pairs read and dropped

- Framework čl. 1 st. 2 (standards 'ne mogu se smanjivati') vs ŽP čl. 15 st. 5 (group size above the Standards by up
  to 10 % with the Ministry's consent): dropped; the framework fixes no group size, the Standards are the canton's own
  act (ŽP čl. 12, framework čl. 25 st. 2), and whether a statutory tolerance 'lowers' a standard the canton itself
  sets is too doubtful to carry a candidate.
- Framework čl. 43 tač. g (the competent educational authorities decide on the start of work) vs ŽP čl. 20–21 (the
  municipal/city service decides): dropped; the framework defines those authorities as the bodies competent for the
  education system 'u … kantonima' (čl. 3) without fixing their level, and the canton made the municipal service
  competent.
- Framework čl. 31 st. 1 vs ŽP čl. 47 st. 2 (professional exam): the same rule (one-year internship, exam before the
  end of the second year); čl. 47 st. 4 (no running during sick or maternity leave) fits 'neposrednog
  odgojno-obrazovnog rada'; čl. 47 st. 5 (volunteers) concerns persons not in employment.
- Framework čl. 36 (board, competition commission, national structure) vs ŽP čl. 61–63: the same rules; the ŽP law
  extends the board to private institutions, where the framework is silent.
- Framework čl. 37 st. 1 vs ŽP čl. 66 st. 2, čl. 68 st. 2 for public institutions: the board appoints in both; the
  founder's prior consent is procedure the framework leaves to the canton. (Private institutions: recorded above.)
- Framework čl. 41 (parents' contributions 'zavisno od socijalnog statusa', except for the compulsory programme) vs
  ŽP čl. 76 st. 1 (municipal criteria): a divergence of detail within what čl. 35 st. 2 leaves to the canton; the
  compulsory programme is free (ŽP čl. 14).
- ŽP čl. 21 st. 1 (start of work after court registration) vs čl. 26 st. 3–4 (legal capacity on entry in both
  registers): no prohibition collides with the permission; a drafting point.
- ŽP čl. 52 st. 1 as amended by 6/26 (annual leave at most 30 working days, longer by collective agreement) agrees with
  the FBiH Zakon o radu čl. 47 st. 1.

## Per technique

- **dead_rule**: searched by reading every conjunctive condition; none found. čl. 92 st. 2 'sa višom i srednjom
  stručnom spremom' is satisfiable even read conjunctively (a person with a post-secondary degree has completed
  secondary school) and reads as 'or'.
- **impossible_duty**: found: čl. 5 st. 3 (6/26) on the literal reading (candidate above). The 2008 deadlines of
  čl. 92 st. 3, čl. 93–95 ran from the act's own entry into force and could be met; čl. 92 st. 1 is a condition of
  working, met by not working, not an impossible duty; 6/26 čl. 17's new report (calendar year, by end of June) could
  be met in 2026 (six weeks after entry into force).
- **gap**: searched against the express domain of čl. 1 ('upravljanje, vođenje, … financiranje, nadzor'); no gap: the
  exactly-20-years case of čl. 92 falls under st. 1; the case of a twice-failed director competition (čl. 68) is left to
  the Zakon o ustanovama, which the act applies subsidiarily (čl. 18, 19, 64, 69) and which is not in corpus, so a gap
  cannot be claimed.
- **temporal_scope**: read 10/16 (čl. 66 st. 4–5), 11/22 (čl. 67), 6/26 (in force 17. 5. 2026; čl. 1, 1a, 2, 4, 5, 8,
  10, 15, 27–29, 32, 37, 39, 44, 48, 52, 62 and the board's renaming). Found: čl. 5 st. 3 (impossible_duty above).
  Noted, not a finding: 6/26 cut the board from 5–7 to 3–5 members with no transitional clause, so a sitting board of
  six or seven no longer complies from 17. 5. 2026 (the founder can reconstitute it; no impossibility); 6/26 moved the
  report from the pedagogical to the calendar year (January to August 2025 reported twice, harmless). The original
  act's čl. 96 replaces the 5/98 law from its entry into force, with old bylaws kept 'ukoliko nisu u suprotnosti'.
- **joint_compliance**: board composition čl. 62 st. 4 with čl. 63 st. 1 (and the national structure of čl. 63 st. 2):
  jointly compliable with three members (one per group); the national-structure rule ('u principu', by the 1991
  census) is an open term no tool takes (unsupported). čl. 21 st. 2 (a commission of at least three) and čl. 62 st. 2
  (one representative each of founder, parents' council and institution) carry no competing share.
