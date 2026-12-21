# MH-230: Kanton 10 / Hercegbosanska županija, Zakon o visokom obrazovanju (9/09): what was compared, proposed, dropped and left

Reader's notes for the parent session. No finding, record or ledger entry is written here. Every candidate below is a
proposal, to be reread against the articles.

K10 = Zakon o visokom obrazovanju, Narodne novine Hercegbosanske županije 9/09
(`corpus/canton-10/zakon-o-visokom-obrazovanju`). The Assembly adopted it on 10. 11. 2009 and the gazette published it on
20. 11. 2009 (meta `published`). It enters into force on the eighth day after publication (čl. 169), so on 28 November 2009
(reckoned). meta's amendment check found no amending act. The text comes from a text layer and its conversion slips are
kept ('ka1endarom', 'fundamenta1na', 'Studij skim programom', 'Gedan)'); the heading 'Članak 8.' is restored.
FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09
(`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini`). ŽZH = the twin Zakon o visokom obrazovanju,
Narodne novine Županije Zapadnohercegovačke 10/09 (`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju`). Its
reader's notes are `mh-212-zzh-higher.md`, and its findings are BIH-0790 … BIH-0797.

**Jurisdiction value (tooling question for the parent).** No finding cites `corpus/canton-10` yet. `Corpus.act()` in
`scripts/check_findings.py` maps `"canton:10"` to `corpus/canton-10`, which is the right directory. But the schema regex
`JURISDICTIONS` (line 63: `canton:[A-Za-zČĆŽŠĐčćžšđ -]+`) rejects digits, so `"canton:10"` fails the schema. Every other
value (`"canton:Hercegbosanski"` and so on) maps to a directory that does not exist. The parent has to decide (allow
digits in the regex, or rename the directory/value) before any norm below can be recorded. The drafts below write
`canton:10`.

## 1. Read in full

- K10: all 169 entries with `show.py articles` (čl. 1–169), in this order. First čl. 1–13 (subject, scope, principles;
  čl. 2 st. 1 extends the act to institutions the Županija founded or co-founded whose seat is outside it). Then čl.
  149–169 (financing, penal čl. 154–156, transitional and final čl. 157–169). Then čl. 14–148 in order. meta.json notes
  read: 21 lines joined, six divided words, the restored heading čl. 8, čl. 118 printing its second paragraph '2)'. Also
  read: čl. 145, which prints '(2)' twice (show.py follows the printed numbers: the second '(2)', on the date of
  teaching, has no `st.` form and is cited on `čl. 145`; '(3)' is `st. 3`), and čl. 138 st. 1, whose list carries no
  `tač.` labels. Citations below are the forms `show.py article`
  resolves. Each was checked.
- FW: all 66 articles (čl. 1–66). The binding words are in čl. 63 st. 1 ('Zakoni Republike Srpske i kantonalni zakoni iz
  oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na
  snagu'). st. 2 leaves to cantonal law 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom'. K10
  never names FW (no 'Okvirn' in the text) and has no clause on which law prevails. Every entity_vs_state candidate below
  therefore carries the open question MH-149 recorded (whether the State could bind cantonal higher-education law; BiH
  Constitution čl. III), as BIH-0326, 0566, 0701 and 0790 do. The corpus holds no FBiH framework law on higher education.
- ŽZH, for the twin comparison. Read: the leads file `mh-212-zzh-higher.md` in full, including its "Parent session's
  decisions"; the findings BIH-0790 … BIH-0797 (titles, kinds, norms); and the ŽZH articles behind each twin (čl. 20,
  38, 48 st. 2, 82, 135 st. 2, 152 st. 1 tač. b, 154 st. 3 and 5, 155, 156). Also read with show.py: BIH-0326, 0336,
  0556, 0566 and 0701 (titles and kinds), and BIH-0267 (title).
- Templates. K10 follows ŽZH's template. The articles map ŽZH čl. N → K10 čl. N for čl. 1–13. The offset is +5 around
  the founding conditions and public documents (ŽZH 20 → 25, 38–39 → 43–44), +4 for the bodies, units and titles
  (ŽZH 48 → 52, 52 → 56, 58 → 62, 61 → 65, 70–71 → 74–75), and +3 from employment on (ŽZH 82 → 85, 135 → 138,
  138 → 141, 152–166 → 155–169). The founding procedure (K10 čl. 16–31) is longer than ŽZH's (čl. 14–26) and worded otherwise: it
  has an approval of the elaborate by the Ministry, then by the Government and the Assembly (Skupština), several expert
  commissions, and time limits. It was read on its own terms (sections 3–4).
- Tool runs (outputs in sections 3, 5 and 7):
  - `python3 scripts/corpus/definitions.py corpus/canton-10/zakon-o-visokom-obrazovanju`: 4 definitions (D001
    'publikacijom' čl. 80 st. 1; D002 'Studentsko predstavničko tijelo' čl. 106 st. 2 tač. a; D003 'Studentska
    organizacija' čl. 106 st. 2 tač. b, which uses D002; D004 'Gramatička terminologija' čl. 162). 6 aliases, 1 use. No
    circle and no same-term pair.
  - `python3 scripts/bulk/triage.py corpus/canton-10/zakon-o-visokom-obrazovanju`: 827 norms, 782 units; signals age 1,
    amount 6, category 2, composition 8, count 16, deadline 17, definition 226, exception 12, percent 7, period 53,
    sanction 6, set 1. 13 groups, 2 eligible (čl. 119/period, čl. 138/percent). The ineligible single-provision groups
    are čl. 16, 28, 37, 89, 127 and 164 (period), čl. 18, 77, 78 and 138 st. 4 (count), and čl. 61 (percent). Finite
    leads: čl. 67 st. 1, čl. 97 st. 1 tač. a. Composition leads: čl. 18 st. 2, 24 st. 2, 52 st. 1, 61 st. 2, 77, 78,
    119 st. 4, 119 st. 8. dead_rule: none. Fingerprint `87eebf97…`.
  - `python3 scripts/bulk/reading_leads.py --text corpus/canton-10/zakon-o-visokom-obrazovanju`: domain čl. 1. Temporal:
    čl. 30, 157–169. Event deadlines: čl. 5 st. 2, 157 st. 2, 158, 159 st. 1, 160 st. 2, 5, 7, 165 st. 2, 166 st. 2–3.
    Exclusive 'and': čl. 131 st. 1.
  - `python3 scripts/corpus/coverage.py --summary corpus/canton-10/zakon-o-visokom-obrazovanju`: section 7.
  - `scripts/discovery/run.py` was not run: no schedule was written (section 5).
- Not used, because not in corpus: Zakon o Sveučilištu u Mostaru (čl. 167), Zakon o visokom školstvu 8/06 (čl. 168), the
  FBiH Zakon o ustanovama (čl. 13), the Government's Standardi i normativi (čl. 25 st. 1, 159 st. 1) and the minister's
  rulebooks (čl. 158), and the earlier rules čl. 157 st. 3 and čl. 160 st. 1 refer to. The FBiH Zakon o radu (čl. 91) and
  ZUP (čl. 105) are in corpus, but no pair needed them.

## 2. Proposed candidates (8)

All eight are twins of ŽZH findings. For each, the K10 provision was compared with the ŽZH wording, and the defect
survives. One twin is wider in K10 (C4: K10 lacks ŽZH čl. 82 st. 1's public-institution term). Two have changed numbers
in K10 (C7: three years and one half, where ŽZH had five years and a third or a quarter; C5: the range is printed once,
not twice). Every quote below was copied from `show.py article` output and checked verbatim with
`scripts/check_findings.py`'s `check_quotes` (a scratch script; all quotes passed, slips kept as printed). Norm form, as
BIH-0790: FW `{"jurisdiction": "state", "rank": "law", "act": "Okvirni zakon o visokom obrazovanju u Bosni i
Hercegovini", "gazette": "Službeni glasnik BiH 59/07, 59/09", "url": "https://www.hea.gov.ba/Content/Open/105"}`. K10
`{"jurisdiction": "canton:10" (see the tooling question above), "rank": "law", "act": "Zakon o visokom obrazovanju",
"gazette": "Narodne novine Hercegbosanske županije 9/09", "url":
"https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2009/NN_09_2009.pdf"}`.

### C1. Re-election of a rector or college director: elected for four years 'i može biti ponovo izabran', with no limit (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs Kanton 10 lets the rector and the director/dean of a college be re-elected 'još jedanput' only (Zakon o visokom obrazovanju čl. 56 st. 1)

- kind `permission_conflict`, scope `entity_vs_state`, severity low. **ŽZH twin: BIH-0790**, same words (K10 adds
  '/dekana'). Nearest: BIH-0326 (RS, certified) and BIH-0701 (ZDK, consecutive mandates).
- Norms:
  1. FW čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
  2. K10 čl. 56 st. 1: "Rektora sveučilišta i ravnatelja/dekana visoke škole bira senat na temelju javnog natječaja, na
     mandat od četiri godine i mogu biti ponovo izabrani još jedanput."
  3. FW čl. 18 st. 1 (context): "Rektora javnog univerziteta bira senat na osnovu javnog konkursa."
  4. FW čl. 63 st. 1 (binding): "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će
     se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."
- Draft explanation.
  - Addressee: the senate electing the rector of a university, or the director (ravnatelj/dekan) of a college, to which
    the act applies (K10 čl. 2 st. 1, čl. 62 st. 1 tač. f; FW čl. 16 st. 2, čl. 18 st. 1, 3).
  - What each says: FW čl. 18 st. 5 makes a rector or director re-electable with no number. FW counts where it means
    to, e.g. čl. 33 'bez mogućnosti reizbora'. K10 čl. 56 st. 1 allows re-election 'još jedanput', i.e. at most two
    mandates in all.
  - Witness: a full professor (K10 čl. 55 st. 2) was elected rector of a public university under the act for 2018–2022
    and re-elected for 2022–2026. In 2026 he applies on a public competition for a third mandate. FW allows the senate
    to elect him; K10 forbids it.
  - Control: the first re-election is allowed by both.
  - Priority: different legal orders, so neither specialis nor posterior decides (posterior does not cross orders), and
    neither act defers to the other. Within K10, čl. 6 tač. a ('izabrati svoja upravna i rukovodna tijela i odrediti im
    mandat') yields to čl. 56 st. 1 as the special rule.
  - Doubts:
    1. The other reading of BIH-0326: FW leaves mandates to the institution's autonomy (FW čl. 22). Here, though, the
       canton's law sets the limit, not the institution.
    2. Binding force (MH-149).
    3. K10 čl. 157 st. 3 (transitional, Sveučilište u Mostaru) lets officials whose mandate expired before the new rules
       were adopted be elected 'po ranijim propisima'. Those rules (8/06) are not in corpus, and nothing here rests on
       them.

### C2. Legal personality of a scientific institute within a university: a scientific institute, a research unit of the university, may have the status of a legal person, set by the founding act (Kanton 10 Zakon o visokom obrazovanju čl. 65 st. 3, 5) vs from one year after the framework law's entry into force the units of a higher education institution have no legal personality independent of the institution (Okvirni zakon o visokom obrazovanju čl. 20 st. 1–2)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium. **ŽZH twin: BIH-0791**, same words (K10
  st. 3/4/5 = ŽZH st. 4/5/6). Nearest: BIH-0566 (Posavski) and BIH-0757 (SBK).
- Norms:
  1. K10 čl. 65 st. 5: "Znanstveni institut može imati status pravne osobe što se utvrđuje osnivačkim aktom."
  2. K10 čl. 65 st. 3: "Znanstveni institut je znanstveno istraživačka ustrojbena jedinica sveučilišta koja obavlja
     fundamenta1na, primijenjena i razvojna istraživanja iz odgovarajućeg znanstvenog područja." (slip '1' for 'l' as
     printed)
  3. FW čl. 20 st. 2: "S ciljem promocije i osiguranja integracije akademskog, finansijskog i prostornog planiranja i
     razvoja ustanove, godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće imati pravni subjektivitet
     nezavisno od ustanove."
  4. FW čl. 20 st. 1: "Statut visokoškolske ustanove predviđa organizacionu strukturu unutar ustanove koju čine jedinice
     koje mogu biti fakulteti, instituti, centri, akademije ili škole."
  5. FW čl. 63 st. 1 (as C1).
  - Context, not norms of the finding: K10 čl. 65 st. 4 "Ustroj bene jedinice ne mogu imati status pravne osobe." (st. 5
    is its exception, settled within K10). čl. 157 st. 1 "kao i znanstvene ustroj bene jedinice (instituti) i druge
    pravne osobe u sastavu Sveučilišta" shows that institutes with legal personality exist.
- Draft explanation: as BIH-0791/0566, with the citations shifted (st. 3 the definition, st. 4 the rule, st. 5 the
  exception).
  - Addressees: the founder(s) of a university under the act (čl. 2 st. 1) who adopt or amend the founding act, and the
    registering court.
  - Witness: in 2026 the founders amend the founding act so that a scientific institute of the university has the status
    of a legal person. K10 st. 5 allows it. FW čl. 20 st. 2 forbids a unit's legal personality independent of the
    institution from one year after 59/07 (August 2008, reckoned), before K10 was adopted.
  - Priority: different orders; no clause.
  - Doubts: as BIH-0566 ('nezavisno od ustanove' read as allowing a dependent personality; 'osnivačkim aktom' as the
    founding act of a separate person; binding force). Neither K10 čl. 64 st. 2 (units for commercialisation) nor čl. 68
    (powers in legal transactions under the university's name) grants personality.

### C3. The term 'univerzitet' applies to an institution with at least five study programmes in at least three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs Kanton 10 lets a university in the field of arts be founded if it has all three levels of study in at least three areas of art (Zakon o visokom obrazovanju čl. 10 st. 3)

- kind `permission_conflict`, scope `entity_vs_state`, severity low. **ŽZH twin: BIH-0792**, same words and same
  numbers. Nearest: BIH-0706 (ZDK), 0668 (TK), 0739 (BPK).
- Norms:
  1. FW čl. 10 st. 2: "odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih programa iz
     najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene
     nauke i humanističke nauke."
  2. K10 čl. 10 st. 3: "Izuzetno od stavka (1) ovog članka sveučilište u polju umjetnosti može se osnovati ako ima sve
     tri razine studija iz najmanje tri područja umjetnosti."
  3. K10 čl. 10 st. 2 (the general rule, in FW's words): "koja realizira najmanje pet različitih studijskih programa iz
     barem tri znanstvena područja - prirodne znanosti, tehničke znanosti, društvene znanosti, biomedicina i zdravstvo,
     biotehničke i humanističke znanosti." (hyphen as printed; the paragraph also prints '1' for 'i' before 'koja')
  4. K10 čl. 33 st. 2 (the licence fixes the kind): "Licencom se utvrđuju vrsta visokoškolske ustanove, akreditirani
     studijski programi kao i stupnjevi i diplome koje se mogu dodjeljivati."
  5. FW čl. 63 st. 1 (as C1).
- Draft explanation: as BIH-0792.
  - Addressees: the founder (čl. 15–23) and the Ministry, whose licence fixes 'vrsta visokoškolske ustanove' (čl. 33).
  - Witness: a founder sets up a 'sveučilište' with first, second and third cycles in music, fine arts and drama only.
    K10 st. 3 allows it. FW limits the term to institutions with five programmes in three of the six listed scientific
    areas, and the arts are not among them (K10 itself sets 'područja umjetnosti' apart from 'znanstvena područja').
  - Within K10, st. 3 is an express exception; its 'od stavka (1)' should read 'od stavka (2)' (section 6).
  - Doubts: as BIH-0792 ('ograničen je … odnosi se na' read as a restriction on what may be founded); binding force. No
    arts university is known under the act (the Sveučilište u Mostaru has an Akademija likovnih umjetnosti as a unit,
    čl. 157 st. 1).

### C4. Employment contract of academic staff: fixed-term, for the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs Kanton 10: fixed-term 'ako ugovorom nije drukčije određeno', so the contract may provide another term or none, at public institutions too (Zakon o visokom obrazovanju čl. 75 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, **severity medium**. **ŽZH twin: BIH-0793** (low there), same
  words. The difference that raises severity: ŽZH čl. 82 st. 1 'a na razdoblje kako je određeno člankom 70.' tied
  employment at public institutions to the election periods, and BIH-0793 used that as the control. K10's twin, čl. 85
  st. 1, stops at 'javnog oglasa'. Nothing in K10 fixes the contract's term at a public institution. The ŽZH reader
  (mh-212 C4, doubt 2) said the witness would then reach public institutions, with severity medium. Nearest: BIH-0663
  (TK) and BIH-0734 (BPK), both duty_conflict. BIH-0366 (rejected, full professor) sets the control.
- Norms:
  1. FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na
     period na koji je izabran."
  2. K10 čl. 75 st. 2: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako
     ugovorom nije drukčije određeno."
  3. K10 čl. 74 st. 1 tač. d (the period): "docent na razdoblje od pet godina s mogućnošću reizbora;"
  4. K10 čl. 85 st. 1 (public institutions: no term): "Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem
     javnog natječaja, odnosno javnog oglasa."
  5. FW čl. 63 st. 1 (as C1).
  - Optional, to show that private institutions are covered too: K10 čl. 15 st. 3 "Visokoškolske ustanove mogu biti
    javne i privatne."
- Draft explanation.
  - Addressee: a higher education institution under the act, public or private, and the member of its academic staff,
    concluding the employment contract.
  - What each says: K10 copies FW čl. 33 st. 4 but replaces 'i to na period na koji je izabran' with 'ako ugovorom nije
    drukčije određeno'.
  - Witness: in 2026 a docent is elected for five years (čl. 74 st. 1 tač. d) at a public university under the act and
    concludes with it a contract of indefinite duration, as the contract provides. K10 allows it; FW requires a
    fixed-term contract for the period of election.
  - A second witness on the same words: a one-year contract for the same docent (K10: any fixed term; FW: five years).
  - Control: a full professor (FW čl. 33 st. 2, K10 čl. 74 st. 2, indefinite in both; BIH-0366).
  - Priority: different orders; no clause. K10 čl. 91 applies the Zakon o radu only 'ako ovim zakonom nije drukčije
    uređeno', and a labour law that limits fixed-term contracts does not forbid an indefinite one.
  - Doubts:
    1. 'ugovorom' may be a misprint for 'zakonom', or may mean a collective agreement. On the words, it lets the
       parties' contract set the term.
    2. Binding force (MH-149).

### C5. Split of a subject's 100 points between coursework and the final exam: the study programme sets it, with pre-exam obligations at no less than 30 and no more than 70 points (Kanton 10 Zakon o visokom obrazovanju čl. 138 st. 4) vs every subject carries 70 points earned during teaching and 30 on the final exam (čl. 138 st. 5)

- kind `permission_conflict`, scope `intra_act`, severity medium. **ŽZH twin: BIH-0794** (ŽZH čl. 135 st. 6 and st. 2
  vs st. 7). K10 prints the range once (st. 4) and does not repeat st. 1–2. Nearest: BIH-0565 (Posavski, certified),
  BIH-0758 (SBK).
- Norms:
  1. K10 čl. 138 st. 4: "Studij skim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na ispitu, s
     tim da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova." (slip 'Studij skim' as printed)
  2. K10 čl. 138 st. 5: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave
     ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova"
  3. K10 čl. 138 st. 7 (reading): "na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do
     70.0 %"
  4. Optional, for the adopter: K10 čl. 130 st. 1: "Studijski program donosi znanstvenonastavno vijeće (fakultetsko
     vijeće), umjetničko-nastavno vijeće uz prethodnu suglasnost senata, a sadrži: … h) način izvođenja studija i način
     provjere znanja za svaki predmet i"
  - Unit: st. 6 "Jedan obrazovni bod predstavlja 1.0 % usvojenog znanja, vještina i kompetencija."
- Draft explanation: as BIH-0794/0565.
  - Addressee: the faculty or art-teaching council that adopts a study programme with the senate's prior consent (čl.
    130 st. 1; the programme fixes 'način provjere znanja za svaki predmet', tač. h), and the institution grading under
    it.
  - Witness: a programme adopted in 2026 gives a subject 50 pre-exam points and 50 on the final exam. st. 4 allows it;
    st. 5 requires 70/30. 70/30 honours both, so this is a permission against a duty (st. 5 empties st. 4's choice).
  - Priority: one act, one article, equal scopes, no clause, so it is unsettled within the act.
  - Reading: st. 5 is a rule ('Svaki predmet ukupno nosi', no qualifier), and st. 7's 40.0–70.0 % frame matches it.
    With st. 4's lower range (30–39 pre-exam points), no student could reach the 40.0 % that st. 7 requires to sit the
    final exam, so nobody could pass (the BIH-0565 `st10_unreachable` remark).
  - Doubts:
    1. st. 5 may be read as describing the model split.
    2. 'predispitne obveze' and 'aktivnost tijekom nastave' are read as the same points (st. 3 'prati se kontinuirano
       tijekom nastave' supports this).
  - Grade 2 printed for both 'E' and 'D' (st. 1) is no further collision (section 4).

### C6. Content of public documents other than the diploma: the higher education institution adopts the detailed rule, the diploma's the competent State body (Kanton 10 Zakon o visokom obrazovanju čl. 43 st. 2–3) vs the competent ministry or minister to adopt within a year 'bliže propise o … sadržaju javnih isprava iz članka 43.' (čl. 158 tač. c)

- kind `duty_conflict`, scope `intra_act`, severity low. **ŽZH twin: BIH-0795**, same words (ŽZH čl. 38 / 155 tač.
  c). Nearest: BIH-0267 (USK, certified) and BIH-0774 (HNK).
- Norms:
  1. K10 čl. 43 st. 2: "Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska
     ustanova."
  2. K10 čl. 158 tač. c: "Nadležno ministarstvo odnosno ministar će u roku od godinu dana od dana stupanja na snagu ovog
     zakona donijeti bliže propise o: … c) sadržaju javnih isprava iz članka 43. ovog Zakona,"
  3. K10 čl. 43 st. 3 (the diploma): "Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo."
  4. K10 čl. 44 st. 2 (a public document whose content is at stake): "Na zahtjev studenta, visokoškolska ustanova izdaje
     javnu ispravu o savladanom dijelu studijskog programa, koja sadrži podatke o razini, prirodi i sadržaju studija, kao
     i postignute rezultate."
- Draft explanation.
  - Addressees: each higher education institution, and the Ministry or the minister.
  - What each says: čl. 43 st. 2 gives the 'bliži propis o sadržaju javnih isprava' other than the diploma to the
    institution, and st. 3 gives the diploma's to the State body. čl. 158 tač. c orders the Ministry or the minister to
    adopt, within a year of 28 November 2009, 'bliže propise o … sadržaju javnih isprava iz članka 43.': the same words
    for the same act.
  - Witness: the rule on the content of the certificate of a completed part of a programme (čl. 44 st. 2). If the
    institution adopts it, čl. 43 st. 2 is met and čl. 158 tač. c is not; if the Ministry adopts it, the reverse.
  - The pattern of čl. 158: tač. b (čl. 42 st. 3 'donosi ministar'), tač. e (čl. 93 st. 3 'propisuje nadležno
    ministarstvo') and tač. f (čl. 128 st. 1 'kojeg donosi ministar') cite an article that names the Ministry or the
    minister. tač. a and tač. d cite čl. 17 and čl. 47 by mistake, but the articles they mean name the minister or the
    Ministry (čl. 22 st. 5 'Bliži propis o sastavu i radu povjerenstva matičara donosi ministar'; čl. 26 st. 5
    'sadržaj i način vođenja registara donosi Ministarstvo'; section 6). tač. c alone cites, correctly, an article that
    gives the act to another body, which is the BIH-0774/0795 reasoning.
  - Priority: one act, one version; no clause. čl. 158 carves no case out of čl. 43 (it orders adoption within a time
    limit), so specialis does not decide (as BIH-0267).
  - Doubts:
    1. The two may be read as two levels of rule (a ministerial framework and the institution's detailed rule). Both
       are called 'bliži propis(e)'.
    2. The year ended on 28 November 2010. What was adopted, and by whom, is not in corpus.
    3. For the diploma the State body is not bound by a cantonal law.

### C7. Institution with too few teachers (licensed under čl. 25 st. 5, or found short of them later): it may not issue public documents (Kanton 10 Zakon o visokom obrazovanju čl. 25 st. 4) vs on a student's request it issues a public document on the completed part of the study programme (čl. 44 st. 2)

- kind `duty_conflict`, scope `intra_act`, severity medium. **ŽZH twin: BIH-0796** (ŽZH čl. 20 st. 4–5 vs čl. 39 st. 2).
  K10's numbers differ: st. 2 asks two thirds of the teachers of both a university and a college (ŽZH: a third for a
  college), and st. 5 licenses with at least one half for three years (ŽZH: a third or a quarter, five years). Nearest:
  BIH-0336 (RS, certified).
- Norms:
  1. K10 čl. 25 st. 4: "Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne
     isprave."
  2. K10 čl. 44 st. 2: "Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog
     programa, koja sadrži podatke o razini, prirodi i sadržaju studija, kao i postignute rezultate."
  3. K10 čl. 25 st. 5 (the situation): "Sveučilištu i visokoj školi koja nema u radnom odnosu najmanje dvije trećine
     potrebnog broja nastavnika, a ima najmanje polovicu, može se izdati rješenje o odobrenju osnivanja i početka rada i
     obavljanja djelatnosti i dozvola za rad uz uvjet da u razdoblju od tri godine zapošljava nastavnike do potrebnog
     broja"
  4. K10 čl. 25 st. 2 (the condition not met): "Sveučilište i visoka škola mogu početi s radom i obavljanjem djelatnosti
     ako ispunjava kadrovske uvjete i ima u radnom odnosu najmanje dvije trećine od ukupnog broja nastavnika potrebnih za
     izvođenje nastave na obveznim nastavnim predmetima utvrđenim nastavnim planom za sve cikluse koje organizira, osim
     na umjetničkim akademijama."
  5. K10 čl. 26 st. 3 (it enrols and works): "Visokoškolska ustanova može izvršiti upis studenata i početi sa radom nakon
     upisa u Registar Ministarstva i Sudski registar."
  - Optional second situation: K10 čl. 28 st. 2 "Ako nadležno ministarstvo utvrdi da visokoškolska ustanova, odnosno
    ustrojbena jedinica visokoškolske ustanove ne ispunjava uvjete, odredit će rok za otklanjanje utvrđenih nedostataka,
    koji ne može biti manji od šest mjeseci."
- Draft explanation.
  - Addressee: a higher education institution licensed under čl. 25 st. 5 (a university or college with at least half
    but less than two thirds of the teachers it needs), within its three years.
  - Witness: a visoka škola with 55 % of the teachers it needs receives the decision and licence under st. 5 in 2026. It
    is registered and enrols first-year students (čl. 26 st. 3, čl. 24 st. 7). In 2027 a student who passed the first
    year asks for a public document on the completed part (čl. 44 st. 2). čl. 44 st. 2 requires the institution to
    issue it ('izdaje'). čl. 25 st. 4 forbids an institution that does not meet st. 2's staffing condition to issue
    public documents, and st. 5 states in its own words that this one does not ('koja nema … najmanje dvije trećine').
    No conduct honours both.
  - The same holds for the diploma (a public document: čl. 43 st. 2 'javnih isprava, osim diplome') of a three-year
    first cycle that ends as the three years run out.
  - A second situation, which the ŽZH finding did not use: an institution in operation that the Ministry's check (čl.
    28 st. 1–2) finds below two thirds of its teachers. During the remedy period of at least six months its enrolled
    students' requests under čl. 44 st. 2 fall under st. 4 too.
  - Priority: one act, one version; no clause. st. 5 is an exception to st. 2 for the decision and the licence only and
    says nothing of st. 4. Specialis does not decide between st. 4 and čl. 44 st. 2, because the scopes cross: an
    institution that meets st. 2 and has a request falls only under čl. 44 st. 2; an institution below st. 2 with no
    request falls only under st. 4. This is BIH-0336's `unsettled_within_act_of_incomparable`.
  - Doubts:
    1. 'ne ispunjava uvjete iz stavka (1), (2) i (3)' could be read as failing all three paragraphs together. The
       natural reading is failing any of the conditions they set.
    2. st. 5 may be read as treating the licensed institution as meeting the conditions for its three years. Its
       words state the shortfall.
    3. Whether the indeks (čl. 93 st. 2) is a public document is not said, so it is not used as the witness.

### C8. Teaching plans and programmes: adopted by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs Kanton 10 has the units' scientific-teaching or art-teaching councils adopt the teaching plans and programmes of all cycles, the senate and the Ministry only consenting (Zakon o visokom obrazovanju čl. 141 st. 1, čl. 62 st. 1 tač. e)

- kind `duty_conflict`, scope `entity_vs_state`, severity low. **ŽZH twin: BIH-0797**, same words (ŽZH čl. 138 st.
  1, čl. 58 st. 1 tač. e). Nearest: BIH-0332 (RS, certified).
- Norms:
  1. FW čl. 16 st. 2: "Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … donosi nastavne
     planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog studija;"
  2. K10 čl. 141 st. 1: "Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska)
     vijeća, odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno
     ministarstvo."
  3. K10 čl. 62 st. 1 tač. e: "Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … daje
     suglasnost na nastavne planove i nastavne programe dodiplomskog, diplomskog i doktorskog studij a;" (slip 'studij
     a' as printed)
  4. FW čl. 16 st. 3 (reading): "Senat visokoškolske ustanove odlučuje o akademskim pitanjima na prijedlog stručnih tijela
     organizacionih jedinica, kao i drugih tijela visokoškolske ustanove i predstavničkih tijela studenata."
  5. FW čl. 63 st. 1 (as C1).
  - Context:
    - K10 čl. 70 st. 2 tač. a: the council 'predlaže nastavni plan i program za ustrojbenu jedinicu kao dio integralnog
      nastavnog plana i programa visokoškolske ustanove'.
    - čl. 130 st. 1: the study programme is adopted by the council 'uz prethodnu suglasnost senata'.
    - čl. 155 st. 1 tač. c: a fine for teaching under a plan 'koji nije donio nadležni organ suprotno članku 141.'
      (K10 cites čl. 141 correctly, where ŽZH cited čl. 38).
    - čl. 22 st. 2 tač. d: the registrar commission adopts the plan at founding (founding-time, before a senate exists).
- Draft explanation: as BIH-0797.
  - Addressees: the scientific-teaching (or art-teaching) council of a faculty or academy, and the university's senate,
    for the one act that adopts a teaching plan and programme.
  - What each says: FW čl. 16 st. 2 has the senate adopt them. K10 čl. 141 st. 1 has the units' councils adopt them for
    all cycles, with the consent of the senate and the Ministry. čl. 62 st. 1 tač. e, which otherwise copies FW čl. 16
    st. 2 item by item, turns the senate's adoption into a consent.
  - Witness: in 2026 a faculty council adopts the teaching plan and programme of a new second-cycle programme and sends
    it to the senate for consent. Under K10 the council's act is the plan; under FW the senate must adopt it.
  - Priority: different orders; no clause.
  - Doubts:
    1. Consent as the senate's decision in substance (FW čl. 16 st. 3). BIH-0332 was certified on the formal adopter.
    2. čl. 70 st. 2 tač. a has the council only propose its unit's part of an 'integralni nastavni plan i program'
       whose adopter K10 does not name. On that reading the collision shrinks to the units' own plans.
    3. The Ministry's consent against FW čl. 22 is not claimed.
    4. Binding force.

## 3. Tool and reading leads, each dispositioned

The MH-229 ingest wrote no leads file for this act (no `documentation/leads/mh-229*`), and `findings/lint.json` has no
entry for `canton-10`. The leads below come from the tools and from reading.

| Lead | Disposition | Reason |
|---|---|---|
| ŽZH BIH-0790 … 0797 twins | **C1–C8** | Section 2: each twin provision read; the wording survives in all eight; C4 wider (no public-institution term), C7 with other numbers. |
| triage čl. 119/period (st. 2 '30 dana', st. 3 '10 dana', '8 dana') | read, no defect; not grid material | Three time limits on three steps of one procedure (call, submission, publication), measured from different events. 30 ≥ 10 ≥ 8 is consistent (as mh-212 for ŽZH čl. 116). Section 5. |
| triage čl. 138/percent (st. 6–8) and čl. 138/count (st. 4) | **C5** (st. 4 vs st. 5); otherwise unsupported | Section 5: percent is not a counted unit; 39.9/40.0 is a tenths hole; '30 ni više od 70 bodova' is not read by run.py. |
| triage finite leads čl. 67 st. 1, čl. 97 st. 1 tač. a | not a sorting | čl. 67 st. 1 founds faculties 'u skladu sa standardima i normativima'; čl. 97 tač. a is a list of student rights. Neither sorts cases into different outcomes. |
| triage composition leads (čl. 18 st. 2, 24 st. 2, 52 st. 1, 61 st. 2, 77, 78, 119 st. 4, 8) | read, satisfiable | Section 5 joint_compliance. |
| triage single-provision groups (čl. 16 st. 6 '30 dana', 18 st. 2, 28 st. 2 'šest mjeseci', 37 st. 2, 61 st. 2 '15%', 77, 78, 89, 127 st. 1 tač. a, 138 st. 4, 164 st. 2) | read | čl. 28 st. 2 ('ne može biti manji od šest mjeseci') against čl. 37 st. 2 ('ne duži od šest mjeseci'): a floor and a ceiling at one value, in different procedures; six months meets both (as mh-212). The others have nothing to compare in the act. |
| reading_leads domain čl. 1 | used for gap | Section 5. |
| reading_leads temporal čl. 30, 157–169 | read | Section 5 temporal_scope. čl. 30 is a closing rule, not temporal. |
| reading_leads event deadlines čl. 5 st. 2, 157 st. 2, 158, 159 st. 1, 160 st. 2, 5, 7, 165 st. 2, 166 st. 2–3 | no impossible duty | One version, never amended: every period 'od dana stupanja na snagu ovog Zakona' runs from 28 November 2009 and could be met when written (no BIH-0556 shape). čl. 157 st. 2 counts from 'stupanja na snagu istih' (the 'novi propisi'), whose date is not in corpus (as mh-212, `Bound.unknown`). čl. 5 st. 2 binds the legislature to a special law within a year; whether it was passed is a failure to implement, not a defect. |
| reading_leads exclusive 'and' čl. 131 st. 1 | satisfiable | Two or more institutions, each accredited for the study field: can hold together. |
| definitions.py D001–D004 | no definition_defect | Section 5. |
| čl. 158 tač. c vs čl. 43 st. 2–3 | **C6** | Section 2. |
| čl. 25 st. 4 vs st. 5 / čl. 44 st. 2 | **C7** | Section 2. |
| čl. 75 st. 2 (no K10 counterpart of ŽZH čl. 82 st. 1's term) | **C4** (severity raised) | Section 2. |
| čl. 25 st. 1 (criteria, standards and norms 'koje donosi Vlada Županije') vs čl. 158 tač. g (the Ministry or minister to adopt 'kriterije i mjerila za obavljanje djelatnosti visokog obrazovanja') | dropped (closest new K10 lead) | K10's own item (ŽZH čl. 155 has no tač. g). tač. g cites no article. Its object, the criteria for being allowed to provide higher education, matches čl. 33 st. 3 ('Kriterije za dobivanje licence … donosi nadležno ministarstvo'): a licence is the 'dozvola' to provide that service (čl. 33 st. 1). čl. 25 st. 1's 'koje donosi Vlada' may attach only to the last item ('standarde i normative za osnivanje te za prestrukturiranje'), and čl. 159 st. 1 gives the Government only the 'Standarde i normative'. So there are two sets of criteria for two acts (the decision on conditions, čl. 24 st. 3, and the licence, čl. 26 st. 1), which can coexist. If the parent reads 'kriterije' in čl. 25 st. 1 as the Government's and as the same thing as tač. g's, a BIH-0795-shaped `duty_conflict`, `intra_act`, low remains. |
| čl. 17 st. 4 (the founder appoints the registrar commission after adopting the elaborate) vs čl. 22 st. 1 (for a public institution, the Government on the Ministry's proposal) and čl. 21 st. 3 (after the Assembly's consent) | dropped | čl. 22 st. 1 is the special rule for public institutions (settled by specialis, as mh-212 for ŽZH čl. 16 st. 4 / 17 st. 1). For others, appointing after the Assembly's decision is also appointing after the founder's adoption, so both time conditions can be met. |
| čl. 22 st. 3 (the act appointing the registrar commission contains a calendar 'za donošenje akta o osnivanju visokoškolske ustanove od strane Skupštine') vs čl. 22 st. 4 / čl. 23 st. 1 (the founder adopts the founding act) | dropped | For a public institution of the Županija, the founder acts through its Assembly, so the two agree. For a private founder, st. 3 asks for a calendar entry naming the wrong adopter: a content duty that can be met (the calendar can be written) and a drafting leftover, not two outcomes for one act. 'Vladi odnosno osnivaču koji donosi' (st. 4): 'koji' agrees with 'osnivaču'. |
| čl. 20 st. 5 (the Government rejects the request if both commissions' reports are negative) vs čl. 21 st. 1–2 (the Assembly's decision on the request, final, within four months) | dropped | Two bodies may both decide the same request the same way. Nothing makes either decision exclusive, and čl. 21 st. 4 expects an Assembly decision in every case ('ukoliko je ona bila negativna'). Odd sequence, no collision. |
| čl. 21 st. 1 (the Assembly decides within four months of the orderly request) | dropped (impossible_duty considered) | On the ordinary path the time limits fit (Ministry 60 days from the elaborate, čl. 18 st. 4; 8 days' notice; Government 30 days from the report, čl. 20 st. 2). On the special-commission path (čl. 19) neither the founder's request nor the commission has a time limit, so the Government's proposal may come late. Nothing stops the Assembly deciding without it (or negatively): slow, not impossible (defects.md). |
| čl. 16 st. 5–7 (the Ministry sets a remedy period 'ne može biti duži od 30 dana'; the founder is deemed to have withdrawn if the defects are not removed within 30 days of the notice) | dropped | A shorter Ministry deadline has no consequence besides st. 7's at 30 days: a loose fit, not two outcomes. |
| čl. 18 st. 4 (the Ministry decides on the elaborate within 60 days of its delivery, on the proposal of the commission it appoints only after the request is orderly, čl. 18 st. 1) | dropped (impossible_duty considered) | A request made orderly late in the 60 days leaves little time, but the Ministry controls when it notifies the founder (čl. 16 st. 5) and the commission's time limit (čl. 18 st. 3): costly, not impossible. |
| čl. 155 st. 1 tač. b (fine for starting 'bez dobivanja licence i akreditacije suprotno odredbama članaka 32., 33., 34., 35. i 36.') | dropped | Same words as ŽZH čl. 152 st. 1 tač. b. čl. 32 asks only for a licence before starting; čl. 33 st. 2's 'akreditirani studijski programi' can be accredited ex ante (čl. 35 st. 1 a year before the date sought). There is no K10 bar like the RS two years of BIH-0336, so the sequence can be followed (as mh-212, mh-203). |
| čl. 154 st. 1 tač. b (a fine for not suspending and 'o tome ne obavijesti nadležno ministarstvo', čl. 60 holding no notice duty) | dropped | As mh-212 for ŽZH čl. 151 st. 1 tač. b: a penal item that words its offence otherwise. Not dead. |
| čl. 157 st. 5 (the Sveučilište u Mostaru continues 'na službenom hrvatskom jeziku') vs FW čl. 22 / K10 čl. 6 tač. i (the institution's right to choose its official language(s)) | dropped | A transitional statement that the university continues as it is, not a bar on adding languages. K10 čl. 8 st. 1 lets the statute add the other constitutive peoples' languages. Same words in ŽZH čl. 154 st. 5, which mh-212 did not raise. |
| čl. 157 st. 3, second sentence (officials elected 'po ranijim propisima') | dropped | The earlier rules (8/06) are not in corpus. |

## 4. Considered and dropped

- **The ŽZH near misses, checked in K10.** All the same words and the same disposition as mh-212 section 4:
  - associate professor without 'originalni stručni uspjeh' (čl. 81 st. 1 tač. b, heading 'Uvjeti');
  - doctoral commissions (čl. 70 st. 2 tač. b vs čl. 62 st. 1 tač. i);
  - election of academic staff (čl. 62 st. 1 tač. h 'daje suglasnost na izbor' vs FW čl. 16 st. 2; K10 never names the
    elector: čl. 76 st. 1–2 the senate announces, the council's commission proposes);
  - accreditation on another agency's report (čl. 35 st. 1–2, 5, 'agencije iz st. (1)');
  - the remedy periods (čl. 28 st. 2 / čl. 37 st. 2);
  - the registrar commission electing teachers and the first board (čl. 22 st. 2 tač. b, f);
  - first student elections at a later institution (čl. 119 st. 6, čl. 166 st. 3 only for 90/120 days from 28 November
    2009; čl. 108 st. 2, 4 gives the institution the duty and its general act: an outcome by delegation);
  - ECTS of a doctorate after a 360-ECTS medical study (čl. 127 st. 1 tač. c, st. 3);
  - ECTS hours (čl. 127 st. 4, čl. 126 st. 1);
  - 'publikacija' (čl. 80 st. 1 against čl. 79's journal register: one definition, narrowing);
  - 'studentska organizacija' (čl. 106 st. 2 tač. b vs čl. 115 st. 2);
  - senate and statute at founding (čl. 22 st. 2 tač. e, čl. 23 st. 2 tač. k).
- **K10-specific differences read and found harmless.**
  - čl. 52 st. 2 'Jednu trećinu članova Upravnog vijeća … imenuje osnivač/i', where ŽZH and FW say 'najmanje jednu
    trećinu'. Exactly a third is at least a third, so FW čl. 15 st. 1 is honoured. Read as exact, it is an integer only
    for 9 of the 7–11 members st. 1 allows: a board of 9 (3 + 6) meets everything (joint_compliance, section 5).
  - čl. 77 'najmanje dva člana … iz užeg znanstvenog/umjetničkog područja' (ŽZH: one): a floor on a committee of at
    least three; satisfiable.
  - čl. 25 st. 2 two thirds for colleges too (ŽZH: a third), within C7.
  - čl. 145 st. 3: a semester of at least 15 weeks and a trimester of at least 10. 2 × 15 and 3 × 10
    both fit an academic year of 1 October to 30 September (st. 2).
  - čl. 81 tač. f, čl. 83 tač. c, čl. 84 tač. c: averages '3,50' / '3,5' only (FW '8 ili 3,5'). K10's grades are 1–5
    (čl. 138 st. 1), so the condition is FW's on K10's scale; stricter within FW's minimum.
  - čl. 82 (art titles: second cycle where FW čl. 29 says 'najmanje prvog'; assistant 300 ECTS) and čl. 81 tač. c
    (docent: also an assessed inaugural lecture): stricter than FW's 'Minimalni uslovi'; allowed.
  - čl. 154 st. 2 'novčanom kaznom od 1.500 KM' (a fixed amount where čl. 155–156 say 'do'): no collision within the
    act. The FBiH misdemeanour law is not in this search.
- **FW pairs read and found equal or allowed** (as mh-212 for the same ŽZH articles):
  - čl. 47 st. 2 = FW čl. 12 st. 2; čl. 52 st. 5 and čl. 53 vs FW čl. 15 st. 2 (each appointer dismisses its own: no
    BIH-0775 shape); čl. 55 st. 2–3 vs FW čl. 18 st. 2, 4 (an omission); čl. 54 tač. b / čl. 62 st. 1 tač. g (the
    senate proposes the systematisation where FW čl. 17 st. 3 has the rector propose it: two proposal powers);
    čl. 61 st. 2 '15%' (silent on cycles: an omission); čl. 62 st. 1 tač. f, i, j = FW čl. 16 st. 2.
  - čl. 73 = FW čl. 27; čl. 74 = FW čl. 33 item by item; čl. 75 st. 1, čl. 85 st. 3 = FW čl. 34; čl. 83 st. 1 tač. a–b
    = FW čl. 30; čl. 84 = FW čl. 31.
  - čl. 89 (periods pause; open list 'i u drugim slučajevima utvrđenim zakonom, kolektivnim ugovorom ili statutom') and
    čl. 90 (full professor to 70): not claimed, as mh-212, mh-176, mh-185, mh-203.
  - čl. 9 st. 3 (arts without secondary school) vs FW čl. 7 st. 1: access granted, no one excluded. čl. 45 (the
    Ministry declares a diploma null) vs FW čl. 55 st. 1: nullity is not revocation. čl. 102 (court protection only for
    decisions 'iz članka 101. stavka (2)') vs FW čl. 39 st. 3: silence, not a contrary rule. čl. 104 = FW čl. 41.
  - čl. 127 = FW čl. 5 (medical '360' within FW's 'do 360', BIH-0540's reading). čl. 128 st. 1, čl. 158 tač. f (the
    minister's titles rulebook) vs FW čl. 6 st. 5: a cantonal rulebook can comply. čl. 131 st. 2 consistent with FW čl.
    50.
  - čl. 12 st. 1 = FW čl. 19 st. 1. čl. 151 st. 2–6 (units dispose of their sub-account funds) within FW čl. 20 st. 3,
    which leaves it to the statute (as mh-212).
  - čl. 160 st. 1, 3–5 vs FW čl. 57–59, 64: spent, and not exclusive (as mh-203). čl. 161 = FW čl. 56 (an omission of the
    supplement). čl. 163 = FW čl. 65.
  - čl. 164 st. 2 (accreditation within two years of 28 November 2009) and FW čl. 61 st. 2 (four years from August
    2007): two ceilings; meeting FW's earlier one meets both; spent.
  - čl. 7 = FW čl. 23.
- **Within K10, specialis or two steps:**
  - čl. 6 tač. a vs čl. 52 st. 5 and čl. 56 st. 1;
  - čl. 65 st. 4 vs st. 5;
  - čl. 96 st. 1 vs st. 3 (citizens of former Yugoslav states: the special rule);
  - čl. 110 tač. h vs čl. 112 st. 1 (the SPT's statute adopted by the institution);
  - čl. 17 st. 4 vs čl. 22 st. 1;
  - čl. 18 st. 4 (the Ministry consents to the elaborate) then čl. 20 st. 1–2 (the Government's proposal) then čl. 21
    (the Assembly): successive approvals, each obtainable;
  - čl. 29 st. 2 vs čl. 54 tač. j (founding a new faculty by the founding procedure, the board's decision on the
    senate's proposal);
  - čl. 70 st. 2 tač. a vs čl. 141 st. 1 (C8 doubt 2);
  - čl. 166 st. 3 vs čl. 119 st. 6 (transitional special rule, spent);
  - čl. 23 st. 3 = čl. 26 st. 2 and čl. 22 st. 2 tač. c = tač. g (identical content printed twice).
- **Grade 2 for 'E' and 'D'** (čl. 138 st. 1): a many-to-one map; no case gets two grades (as mh-212).

## 5. Techniques

### semantic
Every K10 article was read and compared within the act (same addressee and action; definitions, scope and transitional
articles first) and against FW article by article. Groups compared:

| K10 | FW |
|---|---|
| institutions and university, čl. 10 | čl. 10 |
| bodies, čl. 49–63 | čl. 12–18 |
| board, čl. 51–54 | čl. 14–15 |
| senate, čl. 61–62 | čl. 16 |
| rector, čl. 55–60 | čl. 17–18 |
| units and legal personality, čl. 64–72 | čl. 13 st. 2, čl. 20 |
| titles, periods, conditions, competition, contracts, čl. 73–91 | čl. 27–35 |
| students, čl. 92–121 | čl. 36–41 |
| cycles, ECTS, titles, programmes, grading, čl. 122–148 | čl. 5–6, 9, 53–55 |
| founding, licence, accreditation, public documents, čl. 14–46 | čl. 48–50, 53–54 |
| financing, čl. 149–151 | čl. 19 |
| transitional, čl. 157–168 | čl. 56–65 |

The K10 founding procedure (čl. 16–31) was read on its own terms: who acts, which time limit, in what order (section 3).

Competence pairs read:
- institution vs Ministry vs State body (čl. 43 / 158 tač. c): C6;
- council vs senate (čl. 141, 62 tač. e: C8; čl. 70 tač. b, 62 tač. i: dropped);
- Government vs Ministry (čl. 25 st. 1 / 158 tač. g: dropped, flagged; čl. 96 st. 1 / 3: specialis);
- founder vs Government vs Assembly (čl. 17 st. 4, 20–23: dropped);
- minister vs Ministry (čl. 22 st. 5, 26 st. 1, 33, 42 st. 3: one body).

Result: C1–C8, all twins of BIH-0790 … 0797. No K10-only pair survived (closest: čl. 25 st. 1 / čl. 158 tač. g).

### finite_case
Closed lists were enumerated by hand:
- kinds of institution (čl. 10, 14–15);
- titles (čl. 73 = FW čl. 27);
- election periods (čl. 74 = FW čl. 33);
- conditions (čl. 81–84 vs FW čl. 28–31: omission in čl. 81 tač. b; stricter in čl. 81 tač. c, 82);
- grounds for dismissing a board member (čl. 53 st. 1 tač. a–f, open by tač. f) and the rector (čl. 59 st. 1 tač. a–d,
  open by tač. d);
- end of student status (čl. 104, 137);
- rest of rights (čl. 136);
- ZUP matters (čl. 105 tač. a–f);
- the enrolment decision's categories (čl. 24 st. 7);
- units (čl. 64–65, 69);
- registers (čl. 26 st. 4);
- accreditation outcomes (čl. 35 st. 2 tač. a–c: tač. b defers, so every request has an outcome);
- the founding outcomes (čl. 18 st. 4, 19, 20 st. 1, 4, 5, 21: positive/negative from each commission; the
  negative–positive and positive–negative combinations go on to the Government, čl. 19 st. 1, čl. 20 st. 1 and 4, so
  every combination has a next step);
- grades (čl. 138 st. 1–2, 8);
- public documents (čl. 43–46);
- the triage's finite leads (section 3).

Each list gives one outcome per case, or lists rights, powers or contents. No features schedule was written, because no
list sorts cases into two norms' different outcomes. This was a reading, not a tool search; the record would say
`not_applicable` for the tool (as mh-212, mh-203).

### threshold_grid
Units in `scripts/discovery/run.py` `COUNTED_UNITS` include 'dan', 'mjesec', 'godina', 'član', 'student',
'predstavnik' and 'bod'. Percentages are not a counted unit; bound outcomes stay in KM; one act and order per schedule.

- **čl. 138/count** (st. 4; triage lists it as a single-provision group). st. 4: "predispitne obveze ne mogu iznositi
  manje od 30 ni više od 70 bodova". st. 5: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz
  aktivnost tijekom nastave ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova" (exactly 70).
  - The measure is the points a programme gives a subject's pre-exam obligations (unit 'bod').
  - A schedule could take the group in principle: st. 4 is a permission within [30, 70], st. 5 a duty of exactly 70,
    and every value in [30, 70) would show as a collision, which is C5.
  - The quotes are not in the forms run.py reads. In st. 4 the '30' is followed by 'ni više od', not a unit word
    (`range_re` joins only '-', 'do', 'i', 'ili'), so it is not counted. 'ni više od' would be read by
    `counted_endpoint` as 'više od' (gt), because only 'ne', 'nije' or 'nisu' invert it, where it means 'at most'
    (le). In st. 5, '70' has no unit word, and 'obrazovnih' stands between '30' and 'bodova' (only 'navršenih' or
    'punih' may).
  - So the group is `unsupported` as written, unless run.py learns 'ni više od', the shared unit across 'ni više od',
    and an adjective infix. C5 is recorded by reading (as BIH-0565, 0758 and 0794 were).
- **čl. 138/percent** (triage eligible: st. 6, 7, 8). st. 6 "Jedan obrazovni bod predstavlja 1.0 % … izražava se od
  0.0 do 100%"; st. 7 "za prolaz na predmetu iznosi 40 %, a na obvezni završni ispit izlazi student koji je tijekom
  nastave ostvario od 40.0 do 70.0 %"; st. 8 "Student koji je ostvario od 0.0% do 39.9 % … ocjenjuje se ocjenom
  nedovoljan".
  - `unsupported`: percent is not a counted unit; the values are in tenths (39.9/40.0, a fening-style hole that
    discovery.md says is no candidate); and st. 7's admission window measures points earned, against st. 4's points
    allotted.
  - Read by hand: st. 7 and st. 8 agree (pass at 40.0, fail up to 39.9). st. 7's 40.0–70.0 matches st. 5's 70 during
    teaching. Against st. 4's 30–39 it cannot be reached (folded into C5).
- **čl. 119/period** (triage eligible: st. 2, 3). st. 2: "Izbore raspisuje čelnik visokoškolske ustanove najmanje 30
  dana prije njihova održavanja". st. 3: "Kandidature se podnose izbornom povjerenstvu najkasnije 10 dana prije održavanja
  izbora, a objavljuju se najmanje 8 dana prije provođenja izbora".
  - These are three measures (days from the call, from the submission, and from the publication to the election), each
    a time limit on a different act of one procedure. No two provisions sort the same cases by one measure, so it is not
    grid material in substance.
  - Read: 30 ≥ 10 ≥ 8 is consistent; no collision and no gap (as mh-212, mh-158).
- **Other numbers** (single provisions, or nothing to compare within one order):
  - čl. 16 st. 6–7 (30 and 30 days; section 3);
  - čl. 16 st. 4 (five years / the first cycle);
  - čl. 18 st. 2 (at least five), st. 4 (60 and 8 days);
  - čl. 20 st. 2–3, 6 (30, 8, 30 days);
  - čl. 21 st. 1 (four months), st. 4 (five years);
  - čl. 24 st. 2 (five), st. 5 (six months);
  - čl. 25 st. 5 (three years);
  - čl. 28 st. 1–2 (five years, six months) and čl. 37 st. 2 (six months; section 3);
  - čl. 35 st. 1, 3, 4 (one year, four years, one year);
  - čl. 38 st. 3 (three years);
  - čl. 52 st. 1, 5 (7–11, four years);
  - čl. 56 st. 1 (four years, once: C1);
  - čl. 61 st. 2 (15 %);
  - čl. 74 (the periods = FW);
  - čl. 77–78 (at least three / two; at least five: floors never clash, and čl. 78 is the special rule);
  - čl. 87–90 (one year, two semesters, one year, three months, 70 years);
  - čl. 101 st. 3 (6/12 months);
  - čl. 111 st. 1, 3 and čl. 118 st. 3 (60 ECTS in the last two years, the same threshold for ending a mandate and for
    barring a candidacy: consistent);
  - čl. 114 st. 2 (monthly, a quarter, 8 days);
  - čl. 119 st. 4, 6 tač. f, 8 (5, 12 hours, 5);
  - čl. 120 st. 1 (one year);
  - čl. 127 (cycles = FW čl. 5; 'ECTS' between the count and 'bodova', not readable);
  - čl. 136 st. 2 (one year);
  - čl. 142 (four years);
  - čl. 145 st. 3 (15 / 10 weeks);
  - čl. 157–166 (transitional periods);
  - fines čl. 154–156 (ceilings for different offences, not thresholds on one situation).

  None is eligible.

**Schedule eligibility:** no group can go to a discovery schedule as the text is written. čl. 138/count is the only group
a schedule could carry in substance (C5), and it waits on the run.py forms named above. If those forms are added, a
schedule `k10-vo-138` could take st. 4 and st. 5 verbatim: measure 'bod', st. 4 'ne mogu iznositi manje od 30 ni više od
70 bodova' as a permission [30, 70], st. 5 'ostvaruje 70' as a duty = 70.

### dead_rule
The conjunctions and cross-references of every article were read. In particular:
- čl. 10 st. 2–4 (definitions with several conditions, as in FW);
- čl. 25 st. 4 ('(1), (2) i (3)'; C7 doubt 1);
- čl. 46 st. 1 ('Javne isprave iz članka 44.': narrower, not dead);
- čl. 74 st. 1 tač. b ('isključivo ako postigne stupanj trećeg ciklusa');
- čl. 80 st. 2 tač. c ('ISBN i ISSN': satisfiable);
- čl. 90 (pension conditions, need, no qualified applicant, at most 70: can hold together);
- čl. 102 (decisions 'iz članka 101. stavka (2)', exclusions, exist);
- čl. 127 st. 1 tač. c with st. 3;
- čl. 131 st. 1 ('exclusive and': satisfiable);
- čl. 138 st. 2 ('prolazne ocjene iz stavka (3)': st. 3 has no grades. Read literally, nothing would be entered; this is a
  wrong cross-reference to st. 1–2, and mechanical, section 6);
- čl. 166 st. 3 ('sukladno članku 116.': elections are in čl. 119; mechanical, section 6);
- čl. 154 st. 1 tač. b, čl. 155 st. 1 tač. b.

Each set of conditions can hold together once the cross-references are read as meant. None found.

### impossible_duty
- Event deadlines read, each found meetable:
  - čl. 16 st. 5–7; čl. 18 st. 4; čl. 20 st. 2–3, 6; čl. 21 st. 1 (section 3: special-commission path, slow not
    impossible);
  - čl. 24 st. 5 (a request six months before the academic year, with land-register extract, ownership sheet and
    building, location and use permits; these can be obtained for a rented building too, as mh-158 and mh-212);
  - čl. 24 st. 6; čl. 25 st. 5 (three years, a yearly report);
  - čl. 28 st. 2–4; čl. 35 st. 1 (a year before the date sought: the founder chooses the date); čl. 37 st. 2;
  - čl. 101 st. 3 (a limitation on starting proceedings, not a duty); čl. 114 st. 2; čl. 119 st. 2–3;
  - čl. 166 st. 4 (15 days from the results).
- The founding / licensing / accreditation sequence can be followed in order: request and fee (čl. 16) → expert
  commission and the Ministry's consent (čl. 17–18) → Government and Assembly (čl. 20–21) → registrar commission (čl. 22
  st. 1–2) → its report and the Ministry's opinion (čl. 22 st. 4) → founding act (čl. 23) → the Ministry's commission and
  decision on conditions (čl. 24) → licence (čl. 26 st. 1) → registration in both registers (čl. 23 st. 3, čl. 26 st. 2–3)
  → enrolment. Accreditation can come ex ante (čl. 33 st. 2, 35 st. 1; section 3, čl. 155 tač. b row).
- Public documents issued later: C7 is a collision of two duties, recorded as `duty_conflict`, not as an impossible duty
  of one norm.
- Transitional periods čl. 157 st. 2, 4, čl. 158, 159 st. 1, 160 st. 2, 5–7, 164 st. 2, 165 st. 2, 166 st. 2–4. The act
  was never amended, so every period 'od dana stupanja na snagu ovog Zakona' counts from 28 November 2009 and was
  meetable when written (no BIH-0421/0556 pattern). Time limits counted from FW's entry into force (FW čl. 20 st. 2,
  60, 61, 63) bind other addressees or ended before K10, and K10 sets none that point back to them.
- The 'novi propisi' of čl. 157 and 164 rest on an unknown date (mh-212 section 3).

None found.

### definition_defect
`python3 scripts/corpus/definitions.py corpus/canton-10/zakon-o-visokom-obrazovanju`: 4 definitions (D001 'publikacijom'
čl. 80 st. 1; D002 'Studentsko predstavničko tijelo' čl. 106 st. 2 tač. a; D003 'Studentska organizacija' čl. 106 st. 2
tač. b, which uses D002; D004 'Gramatička terminologija' čl. 162). No circle, no same-term pair.

Its questions, answered:
- D003 uses D002: genus and kind, no circle.
- D001 against čl. 79 and 81: one definition that narrows, not a failure (section 4).
- D003 against čl. 115 st. 2: section 4.

Inline definitions read by hand: čl. 1 'Županija'; čl. 8 st. 2 and čl. 17 st. 5 'nadležno ministarstvo'; čl. 9 st. 1
'BiH'; čl. 10 st. 2–4 (university, college); čl. 21 st. 3 'Sudski registar'; čl. 28 st. 5 'Agencija'; čl. 48 tač. h
'ECTS'; čl. 65 st. 1–3 (faculty, academy, institute); čl. 129 st. 2 (study programme); čl. 140 st. 2 'nastava'; čl. 147
st. 1 'Dragovoljni rad' (not caught by the tool).

'nadležno ministarstvo' is defined twice in one scope, with the ministry's name in two word orders: 'Ministarstva
znanosti, prosvjete, kulture i športa Hercegbosanske županije' (čl. 8 st. 2) and 'Ministarstvu prosvjete, znanosti,
kulture i športa' (čl. 17 st. 5). Both name the one cantonal ministry, and the act uses one body throughout. This is a
naming slip (section 6), not an unsatisfiable or indeterminate definition.

Terms used but not defined ('visoko učilište', 'sastavnice', 'studentski zbor') each have one reading the act fixes (as
mh-212).

None recorded.

### gap
Express domains:
- čl. 1: 'Ovim zakonom uređuje se sustav, uvjeti i način obavljanja djelatnosti visokog obrazovanja, financiranje, kao i
  druga pitanja od značaja za obavljanje ove djelatnosti na području Hercegbosanske županije'.
- čl. 106 st. 1, the students' matters: 'Studenti imaju pravo na predstavljanje u tijelima visokoškolske ustanove, pravo
  na udruživanje … studentski izbori, izbor i djelovanje studentskog pravobranitelja …'. This is worded as a right, not
  'Ovim se Zakonom uređuje' as in ŽZH čl. 103 st. 1, so it is weaker as an express domain.

Subsidiary rules: Zakon o ustanovama (čl. 13; not in corpus); Zakon o radu (čl. 91); ZUP (čl. 105); the statute and
general acts (čl. 47–50, 53 st. 2, 56 st. 3, 57 st. 4, 59 st. 2, 62 st. 3, 64 st. 3, 71 st. 2, 76 st. 3, 85 st. 2, 86
st. 2, 97 st. 2, 100, 101 st. 4, 108 st. 4, 112, 119 st. 6, 132, 134, 135 st. 5, 139 st. 5, 147 st. 2, 148 st. 2); the
founding act (čl. 23 st. 2).

Searched, none claimed:
- the registrar commission for private legal-person founders (čl. 22 st. 1, čl. 17 st. 4);
- the outcome for every combination of commission reports (finite_case);
- early dismissal of board members (čl. 53);
- who elects academic staff (statute, čl. 48 tač. f);
- who dismisses the rector (statute, čl. 56 st. 3, 59 st. 2);
- first student elections at a later institution (section 4);
- the fine on colleges' responsible persons (čl. 156 st. 2 'na sveučilištu': a sanction, not an outcome of the domain);
- bylaws of čl. 158–159 not in corpus (a failure to implement is not a gap).

### temporal_scope
- One version in corpus (9/09, never amended per meta). Published 20 November 2009, in force 28 November 2009 (čl. 169,
  eighth day, reckoned).
- čl. 168 repeals the Zakon o visokom školstvu 8/06 (not in corpus) on that day. čl. 160 st. 1 keeps the old rules for
  elections already begun. čl. 165 keeps earlier bylaws until they are replaced, where not contrary. čl. 167 keeps the
  Zakon o Sveučilištu u Mostaru where not contrary (not in corpus).
- All transitional periods are spent (by 30 September 2011, čl. 157 st. 4; November 2010–2014 otherwise).
- C5–C7 are provisions of the one version, governing together since 28 November 2009 (C6's year ended in November 2010;
  the clash is over who adopts the act, as BIH-0267/0795).
- C1–C4 and C8 rest on permanent K10 articles of 2009 against FW 2007. FW 59/09 changed only čl. 6 and 61, and posterior
  does not cross orders.
- FW čl. 20 st. 2's year ended in August 2008, before K10 (C2).
- Spent transitional pairs with FW (čl. 157 / FW čl. 60; čl. 164 / FW čl. 61; čl. 160 / FW čl. 57, 59, 64): section 4.

### joint_compliance
Composition rules were read together. No Collective/Shares module was run, so no tool searched them: `unsupported` for
the tool, read by hand.

- Board, čl. 52 st. 1–3, 6 with FW čl. 15 st. 1: 7–11 members, exactly one third by the founder ('Jednu trećinu'), the
  rest by the senate; the rector, unit heads and senators excluded. A board of 9, with 3 founder members and 6 senate
  appointees from outside the senate, meets K10 exactly and FW's 'najmanje jednu trećinu'. A board of 7, 8, 10 or 11
  cannot have exactly a third, but the statute chooses the size (čl. 50).
- Senate, čl. 61 st. 1–2: rector, prorectors, deans, students at least 15 %, others by statute. With a rector, four
  prorectors and the ten units of čl. 157 st. 1, three students give 3/18 ≥ 15 %.
- SPT, čl. 113 st. 2–4: at least as many members as student senators; every unit's SPT represented; the units'
  representatives at most two thirds. With ten units and at least 15 members, 10 ≤ 10.
- SPT statute, čl. 112 st. 1: a majority of the student senators.
- Commissions:
  - čl. 17 st. 2: university teachers.
  - čl. 18 st. 2: at least five, including scholars, a founder's and a Ministry's representative, and a lawyer as
    secretary.
  - čl. 19 st. 3: scholars who were not in the first commission, a third on the founder's proposal.
  - čl. 24 st. 2: five university teachers, at least one of them the founder's representative. Satisfiable if the
    founder names a university teacher.
  - čl. 77: at least three, none of a lower title, at least two from the narrow field.
  - čl. 78: at least five, one per narrow field (a floor that grows with the fields, allowed).
  - čl. 116 st. 4: majority students appointed by the SPT, the rest teachers; applicants excluded.
  - čl. 119 st. 2, 4–5: five; three proposed by the 'studentski zbor', two teachers; majority students. SPT members,
    candidates, polling-board and complaint-commission members are excluded, but other students remain.
  - čl. 119 st. 8–9: five; two students, three teachers; exclusions.

All are satisfiable together. The first board, elected by the registrar commission (čl. 22 st. 2 tač. f), can meet čl.
52 st. 2–3 if the founder appoints its third. None found.

## 6. Mechanical, not recorded

- čl. 10 st. 3 'Izuzetno od stavka (1)' (st. 2 meant).
- čl. 17 st. 5 'Ministarstvu prosvjete, znanosti, kulture i športa (u daljem tekstu: nadležno ministarstvo)', a second
  definition in another word order from čl. 8 st. 2 and without 'Hercegbosanske županije'.
- čl. 17 st. 3 and čl. 26 st. 4 tač. d 'na području Kantona' (the act says Županija elsewhere).
- čl. 20 st. 4 'povjerenstva iz članka 20. stavka (1)' (its own article; čl. 18 meant). čl. 20 st. 6 'odluka Vlade iz
  stavaka (4) i (5)' (st. 4 is the Ministry's referral, not a Government decision).
- čl. 22 st. 1 garbled ('kao ustanove imenuje osnivača', for 'imenuje osnivač'). čl. 22 st. 2 tač. c and tač. g printed
  twice.
- čl. 22 st. 2 tač. f and čl. 62 st. 1 tač. k 'upravnog odbora' / 'upravnom odboru' (the body is the 'upravno vijeće').
- čl. 25 st. 5 'jednog godišnje' ('jednom').
- čl. 30 st. 5 'ekspertnu povjerenstvo'.
- čl. 46 st. 1 'Javne isprave iz članka 44.' (čl. 43 meant; ŽZH čl. 41 has the same slip).
- čl. 102 'iz članka 101. stavka (2)' (FW čl. 39 st. 3's 'iz stava 2.' = K10 čl. 100 st. 2 meant; as mh-212).
- čl. 118 st. 3 (printed '(3)') 'prema propisima koji.su vrijedili prije stupanja na snagu ovog te' ('Zakona' missing).
- čl. 138 st. 2 'prolazne ocjene iz stavka (3)' (st. 1–2 meant).
- čl. 154 st. 1 tač. b cites čl. 60 for a notice duty and 'društvena zajednica', which čl. 60 does not hold.
- čl. 155 st. 1 tač. f stray 'g)'.
- čl. 158 tač. a 'iz članka 17.' (čl. 22 st. 5 meant) and tač. d 'registra iz članka 47.' (čl. 26 st. 4–5 meant): the
  same body (minister / Ministry) either way, so no clash.
- čl. 166 st. 3 'sukladno članku 116.' (elections are in čl. 119; ŽZH čl. 116 left in).
- čl. 167 'Zakona o Sveučilišta u Mostaru'; čl. 168's mixed quotation marks.
- 'visoko učilište', 'sastavnice', 'studentski zbor' (Croatian-law vocabulary, undefined, one reading each).
- Conversion slips of the text layer (meta): 'ka1endarom', 'v1jednovanja', 'Gedan)', 'fundamenta1na', 'ekviva1enciji',
  'Studij skim', 'studij a', 'tješenje' for 'rješenje' (čl. 35 st. 2 tač. c, st. 4; čl. 36 st. 1; čl. 37 st. 1), 'lješenje'
  (čl. 28 st. 5), 'cizabrati' (čl. 6 tač. c), 'kdaje' (čl. 62 st. 1 tač. k), 'easistent' (čl. 82 tač. e), '1' for 'i'
  (čl. 10 st. 2, čl. 48 tač. p, čl. 119 st. 1); čl. 118 '2)'; čl. 145 '(2)' printed twice.

## 7. Coverage

`python3 scripts/corpus/coverage.py --summary corpus/canton-10/zakon-o-visokom-obrazovanju`:

| Act | Norms | Articles with a norm | Paragraphs: linked / reviewed / unread / ambiguous | Items: linked / reviewed / unread / ambiguous |
|---|---|---|---|---|
| canton-10/zakon-o-visokom-obrazovanju | 827 | 169/169 | 460: 460 / 0 / 0 / 0 (100% read) | 321: 234 / 87 / 0 / 0 (100% read) |

- Read in full: all 169 entries of K10 (čl. 1–169), every paragraph and list item, including čl. 138 st. 1's unlabelled
  grade list, čl. 118's '2)' and čl. 145's doubled '(2)'. All 66 articles of FW. The ŽZH articles behind each twin
  (section 1).
- Not available in corpus, and so not used: the Zakon o Sveučilištu u Mostaru (čl. 167); the Zakon o visokom školstvu
  8/06 (čl. 168) and the earlier rules of čl. 157 st. 3 and 160 st. 1; the FBiH Zakon o ustanovama (čl. 13); the
  Government's Standardi i normativi and the bylaws of čl. 158–159 (whether, and by whom, C6's public-documents rule was
  adopted); the date of the 'novi propisi' (čl. 157, 164); the gazette's 2026 issues (meta's amendment check stops at
  2025).
- Not reread, because no candidate rests on them: ZUP and the FBiH Zakon o radu.
- Ambiguities are stated in the candidates' doubts (C1 autonomy reading; C2 'nezavisno od ustanove'; C3 the restriction
  reading; C4 'ugovorom'; C5 st. 5 as a description; C6 two levels of rules; C7 the reading of st. 4–5; C8 consent as
  decision, and the integral plan) and in sections 3–4 (čl. 25 st. 1 / 158 tač. g; čl. 81 tač. b 'Uvjeti'; doctoral
  commissions; accreditation through another agency).
- Open for the parent: the `canton:10` jurisdiction value fails the schema regex (top of this file).

## Parent session's decisions (MH-230)

Every proposal reread against `show.py article` output for čl. 10, 25, 43, 44, 56, 62, 65, 74, 75, 85, 138, 141, 158 and the
framework articles cited.

- **C1–C8 recorded as BIH-0867 … BIH-0874**, in that order, with the kinds, scopes and severities proposed (C4 medium,
  because čl. 85 st. 1 lacks the ŽZH public-institution term that was BIH-0793's control).
- čl. 25 st. 1 / čl. 158 tač. g dropped as the reader read it (the Government's standards and norms for starting work
  against the Ministry's licence criteria: two different sets).
- No schedule: čl. 138 st. 4 needs 'ni više od' read as an endpoint; left `unsupported` in the record, C5 recorded by reading.
