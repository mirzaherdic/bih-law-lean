# Leads for "Hercegovačko-neretvanski kanton: find candidates in education", noticed in MH-202

Noticed while ingesting and extracting the norms of the Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu
(Službene novine HNK 4/12, as published, the Bosnian edition). **Not checked as conflicts**: each needs the reading of scope,
definitions and transitional articles that the candidate stage does (`docs/method.md`). Several would be `mechanical`
defects (a reference to an existing but wrong article) that the cross-reference linter does not catch; the linter found no
entry in this act (48 chains, 47 resolved). Article numbers are those of
`corpus/canton-hercegovacko-neretvanski/zakon-o-visokom-obrazovanju-u-hercegovacko-neretvanskom-kantonu/articles.jsonl`.
The canton's primary and secondary school laws are not in `corpus/` (MH-778, MH-779). The leads marked "read" were checked
against the text in MH-202; the others were noted during extraction and not re-read.

## Zakon o visokom obrazovanju u HNK (4/12)

- čl. 128 st. 3 (read): officers elected before the law stay in office "ukoliko to nije u suprotnosti s odredbama člana 78."
  — čl. 78 is the retirement of teachers ('( Penzionisanje nastavnika )'); the end of an officer's mandate on meeting the
  conditions for retirement is in čl. 51 st. 1 tač. b. Possibly a reference to the wrong article.
- čl. 125 st. 1 tač. b against čl. 49 st. 3 (read): the fine is for a rector or dean/director who does not suspend a general
  act 'koji nije u saglasnosti s Ustavom ili je u suprotnosti sa zakonom', or an individual act harming the institution or
  the community, and does not inform the Ministry ('član 49.'); čl. 49 st. 3 is a duty to annul or suspend a decision
  contrary to the law, other regulations or the statute and to inform the senate or governing board and the Ministry within
  seven days. The fined conduct and the cited duty do not match (constitution, damage; statute, senate).
- čl. 126 st. 1 tač. a (read): fines starting work before the work permit 'suprotno članu 19.'; čl. 19 st. 1 only says the
  Ministry issues the permit (licence) after the founding act and the decision on conditions; the rule on starting work is
  čl. 24.
- čl. 126 st. 1 tač. b against čl. 137 st. 1–2: fines starting work without licence and accreditation (čl. 24–29), while
  čl. 137 gives the institutions in the canton a temporary accreditation and up to two years to be accredited.
- čl. 134 st. 2 (read): lecturers and senior lecturers elected before the law whose titles do not conform must acquire the
  title of docent (a university title, čl. 62 st. 1) within two years or lose theirs — also at a college, whose titles are
  professor, lecturer and assistant of a college (čl. 62, sub-title 'B) Visoka škola').
- Election of the governing board (read): čl. 15 st. 3 tač. e has the registrar commission announce the competition and
  elect the members of the governing board ('objavljuje konkurs i vrši izbor članova upravnog odbora'), while čl. 44 st. 2
  has the founder appoint at least one third and the senate the others (čl. 45 st. 1: the founder's appointment). Possibly
  the first board of a new institution against the regular procedure; check the scope of čl. 15.
- čl. 14 st. 6–9: st. 6 gives the opinion on the study (elaborat) to a 'posebna ekspertna komisija' of five; st. 7 has the
  Ministry decide 'na prijedlog ekspertne komisije'; st. 8–9 call the review body after a refusal a 'posebna ekspertna
  komisija' too, which may not include members of the 'prvostepena komisija'. The commissions' names are confused.
- čl. 21 st. 5 against čl. 38: a decision is sent to the Agency 'radi brisanja … iz Registra', while čl. 38 has the Ministry
  keep the Register; 'Agencija' is defined only in čl. 21 st. 5, after čl. 21 st. 1 and čl. 26–27 use it.
- Accreditation by the Ministry on the Agency's recommendation (čl. 21 st. 1, čl. 26 st. 1, čl. 27 st. 2): compare with the
  state Okvirni zakon o visokom obrazovanju u BiH (in `corpus/state/`, not read in MH-202) on which body accredits.
- Standards and norms: čl. 18 has the Government adopt them; čl. 15 st. 3 tač. c refers to uniform election criteria 'koje
  donosi Ministarstvo'.
- Use of funds given to three organs: the governing board (čl. 46 st. 1 tač. g), the rector or dean/director (čl. 49 st. 1
  tač. h: up to the amount the statute sets) and the senate (čl. 54 st. 1 tač. o).
- čl. 46 st. 1 tač. k: the governing board decides 'o osnivanju, ukidanju i statusnim promjenama', overlapping the founder's
  powers (čl. 16, čl. 23 st. 2).
- Senate composition fixed in čl. 53 st. 2, but left to the statute by čl. 54 st. 3 and čl. 40 st. 1 tač. r.
- čl. 41 st. 3: a supervisory board (nadzorni odbor) is mandatory, but no article regulates it.
- Election of the dean: čl. 61 st. 2 has the 'organizacijska jedinica' elect and appoint the dean (no organ named); čl. 60
  st. 2 tač. c (council sets the list of candidates) and čl. 54 st. 1 tač. h (senate's consent).
- čl. 92: st. 1 has the dean decide on suspending a student's rights, st. 2 gives the power to 'the institution'.
- Tuition set by two bodies: čl. 84 st. 2 (the institution's decision, foreign students) and čl. 89 st. 1 (the governing
  board on the senate's proposal).
- čl. 49 st. 3: the seven days run 'od dana donošenja odluke' — the annulled decision or the annulment.
- Duplicates: čl. 100 and čl. 119 share the title 'Organizacija nastave'; čl. 112 st. 1 repeats čl. 108 st. 1.
- čl. 68 st. 1 tač. d and e: the same conditions for lector and senior assistant.
- Printing slips kept as printed: čl. 34 '3)' for '(3)'; čl. 47 st. 2 a full stop mid-sentence ('redovnog profesora. ako');
  čl. 54 st. 1 tač. f 'dekan/ravnatelj' (Croatian) where the law says 'dekan/direktor'; čl. 70 st. 1 tač. a ends 'pokazana
  nastavna' (a word missing); čl. 103 st. 2 'ETCS'; čl. 115 st. 2 'djelotvorntu'; čl. 126 st. 1 tač. e 'članaka'; čl. 126
  numbers its second paragraph '(4)'; čl. 62 numbers the college's paragraph '(1)' a second time.
