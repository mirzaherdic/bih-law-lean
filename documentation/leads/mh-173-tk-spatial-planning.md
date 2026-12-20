# MH-173: Tuzlanski kanton, spatial planning and construction — candidate search

Act: `corpus/canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju` (ZPUG TK, Službene novine Tuzlanskog kantona 6/11
with the amending laws 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23 and 7/26 applied by hand in MH-172; 186 articles,
908 norms, coverage complete). No official consolidated text exists (20/23 čl. 20 authorises one).

Federal law read where it binds the canton: FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH
(2/06 … 72/24) čl. 1, 2, 6, 7, 14–19, 22–34, 40 and 116a; FBiH Zakon o upravnom postupku čl. 11 and 222 (appeals); FBiH
Zakon o inspekcijama čl. 136–137 (appeals against inspectors' decisions). The record is
`documentation/screening/mh-173.json`. The twins in the other cantons were read as controls and each of their shapes
checked here: USK (MH-155, BIH-0545 to BIH-0550, `mh-155-usk-spatial-planning.md`) and Posavski (MH-164, BIH-0651 to
BIH-0657, `mh-164-zp-spatial-planning.md`).

## What was read

Every article of the act: first the subject (čl. 1), the definitions (čl. 2, 43 items, tač. 43 added by 20/23), the
principles (čl. 3–4) and the transitional and final provisions (čl. 179–185), then the rest in order in four ranges (čl.
5–60 planning, the planning documents, their making, the information system and building land; čl. 61–76 location
information and urban planning consent; čl. 77–139 technical properties, participants, technical documentation,
building permit, site, use permit; čl. 140–178 use and maintenance, removal, inspection and the penal provisions). Each
range was read pairwise within itself, against the rest of the act by cross-reference, and against the federal provisions
above. The amending laws' edits (`scripts/corpus/amendments/canton-tuzlanski-zakon-o-prostornom-uredjenju-i-gradjenju.json`)
were read for provisions they changed while leaving a related one as it was (the amendment shape).

## Candidates added (4)

- **BIH-0693** (permission_conflict, intra_act, medium): čl. 109 st. 1 third indent (15/13: no building permit for montage
  objects and kiosks of up to 12 m2) vs čl. 122 st. 1 (temporary buildings used more than 90 days only with a permit for
  temporary buildings), kiosks named among temporary buildings in čl. 2 tač. 31. Found by schedule `tk-zpug-122`
  (GenuineConflictAt at a temporary object of up to 12 m2 used 91 days); the twin of BIH-0653. Advertising panels of up
  to 12 m2 (sixth indent) give the same pair, read by hand.
- **BIH-0694** (permission_conflict, amendment, low): čl. 93 st. 7 (6/11: Ministry-permitted designs are audited, except
  residential up to 300 m2 and simple agricultural up to 400 m2) vs čl. 106 st. 4 (20/23 added 'pomoćne objekte' to the
  exemptions). Found by schedule `tk-zpug-106` (GenuineConflictAt for an auxiliary building whose permit the Ministry
  issues).
- **BIH-0695** (duty_conflict, cross_jurisdiction, low): čl. 44 st. 3 and čl. 21 st. 3 (the investor chooses the maker of
  a detailed plan it finances) vs FBiH čl. 26 st. 2 (the holder of preparation chooses, under the procurement law); the
  twin of BIH-0655.
- **BIH-0696** (permission_conflict, cross_jurisdiction, low): čl. 97 with čl. 105 st. 4 (every engineer must have passed
  the exam; proof bound into every design) vs FBiH čl. 30 st. 3 (exemptions); the twin of BIH-0550 and BIH-0656.

## Leads weighed and not recorded

Planning (čl. 5–60):

- čl. 21 st. 2–3 and čl. 44 st. 2–3 say the same twice (20/23 left both); within the act, st. 3 is the special rule
  (investor-financed detailed plan) against st. 2: settled by lex specialis. The federal pair is BIH-0695.
- čl. 10 st. 1–2 (ban on building on the decision to draw up a detailed plan, at most two years) and čl. 41 st. 3 (the
  same in the decision): one rule twice. Against FBiH čl. 23 st. 4 (at most two years): agrees.
- čl. 25 st. 2 (development plans for 10 to 20 years) vs čl. 29 st. 4 and čl. 34 st. 4 (cantonal and municipal plans for
  20 years): 20 is within the range. čl. 50a (20/23: extension by up to 10 years) is a later decision on the period, not
  a second period for the same adoption; FBiH čl. 16 st. 1, 3 leaves the period to the cantonal law.
- čl. 28 st. 4 (a narrower plan applies with the prior consent of the cantonal Ministry) vs FBiH čl. 28 st. 2 (with the
  prior opinion of the ministry that implements the wider plan): both can be obtained (the USK search dropped the same
  shape).
- čl. 32 st. 1 vs FBiH čl. 18 st. 1 (special-features plan of cantonal significance if the cantonal plan sets the need and
  the area is not of federal significance): same conditions. čl. 32 st. 5 asks only the municipalities' opinion, FBiH
  čl. 19 st. 5 the Federal Ministry's too: silence, both can be obtained. čl. 29 st. 5 (the Federal Ministry's opinion
  before the cantonal plan) agrees with FBiH čl. 16 st. 2.
- čl. 46 st. 5 (cantonal plans: public debate of 60 to 90 days) vs FBiH čl. 29 st. 3 (at most three months): two upper
  bounds and a floor below any three months; a debate within both honours both (as MH-164 for the Posavski 60–90 days).
  The cantonal 'ne … duže od 90 dana' is a ceiling, not a permission to last 90 days.
- čl. 50 st. 3 (an initiative to amend a detailed plan at the earliest two years after its entry into force) vs FBiH čl.
  22 st. 4 (an amendment of a detailed plan may be adopted at the earliest five years after its adoption): an initiative
  is not the adoption, so starting one after two years and adopting after five honours both; whether FBiH čl. 22 st. 4
  reaches cantonal and municipal plans at all (its st. 3 speaks of the plans the Parliament adopts) need not be decided.
  čl. 49 st. 2 (shortened procedure) says how, not when.
- čl. 46 st. 9 (the Ministry's consent on the draft municipal plan, deemed given after 30 days) vs čl. 34 st. 5 and čl. 35
  st. 6 (consent before adoption): the consent on the draft serves both; no collision. čl. 46 st. 10 (15/13) begins with a
  capital 'O' after a comma, kept as printed (MH-172): mechanical.
- čl. 53 st. 1 (municipal report by 15 January) agrees with FBiH čl. 33 st. 1; čl. 53 st. 2 (data by 5 January) is
  stricter than FBiH čl. 33 st. 2 (regularly): delivering by 5 January honours both.
- čl. 54 st. 2–3, 5 (building on unequipped land, the investor's investment counted against the fee) vs čl. 59 st. 3
  (the fee paid once all other conditions are met): different matters (who equips, when the fee is paid).
- čl. 181 st. 3 (no consent or permit where the municipal plan was not adopted by 31. 12. 2017) vs čl. 115 st. 2 (the
  permit issued within 15 days where the conditions are met) and čl. 181 st. 2 (the cantonal plan 2005–2025 applies until
  the municipal plan): the transitional ban is the special rule for those municipalities; čl. 181 st. 2 and st. 3 read
  together (the cantonal plan applies to what may still be decided, the ban after the deadline). Not recorded. Whether the
  cantonal plan 2005–2025 was extended under čl. 50a st. 1 after 2025 is a fact about a plan not in corpus/ (not read).

Location information and urban planning consent (čl. 61–76):

- čl. 74 st. 2, čl. 118 st. 2, čl. 138 st. 2, čl. 144 st. 2 ('Protiv rješenja Ministarstva … žalba Komisiji za
  drugostupanjsko upravno rješavanje Vlade Kantona') after st. 1 of each (appeal against the municipal decision to the
  Ministry): read literally, st. 2 would also reach the Ministry's decision on that appeal, a third instance against ZUP
  čl. 11 st. 4 ('Protiv rješenja donesenog u drugom stupnju žalba nije dopuštena'). Not the BIH-0651 shape, which rests on
  express words ('u drugostupanjskom postupku'): here the Ministry decides in the first instance in the cases of čl. 62
  st. 2, the appeal body is named a second-instance commission, and ZUP čl. 222 st. 2 has the cantonal law regulate the
  appeal 'protiv prvostepenog rješenja kantonalnih organa uprave'; st. 2 reads as the appeal against the Ministry's
  first-instance decisions, and no norm of the act says a second-instance decision is appealable. Not recorded.
- čl. 61 st. 4 (consent within 20 days of the complete request) vs čl. 68 st. 6 (public companies deliver their consent
  within 15 days) and čl. 71 st. 3 (parties invited to inspect within 8 days): the authority controls when it asks and
  invites, and the periods can run together; not an impossible duty.
- čl. 64 st. 2 (the environmental permit is issued in the consent procedure) vs čl. 113 st. 2 sixth indent (the permit
  with the building-permit request): the consent precedes the building permit, so the permit exists by then.
- čl. 67 st. 1 (location information valid until the detailed plan changes) vs čl. 67 st. 2 (after a year, a certificate
  that it has not changed): compatible.
- čl. 73 st. 1–3 (consent valid a year, extendable once) vs čl. 119 st. 2 (amendment requested before it expires):
  compatible.

Design, participants and permits (čl. 77–139):

- čl. 91 st. 4 (an investor building for an unknown buyer entrusts supervision to another legal person registered 'za
  poslove projektiranja i nadzora') vs čl. 95 st. 1 (supervision by a legal person registered for design 'i/ili'
  building): the special rule for those investors; a firm registered for design honours both.
- čl. 91 st. 2 (design, audit, building and supervision entrusted to registered legal or natural persons) vs čl. 92 st. 1,
  93 st. 1, 95 st. 1 (legal persons only): entrusting a legal person honours both; čl. 94 st. 1, 3 allow natural persons
  to build within limits.
- čl. 94 st. 7 vs st. 8 (site manager qualifications; an exception for natural-person investors up to 300 m2): express
  exception.
- čl. 92 st. 1 ('Projektant … je pravna osoba') vs čl. 92 st. 3 ('Projektant, diplomirani inženjer … može … obavljati
  poslove projektiranja'): the BIH-0194/BIH-0419 reading, čl. 92 st. 1 names the participant and st. 3 who may work for it;
  not a definition defect (see the record).
- čl. 105 st. 4 second sentence (the audit report bound with every design) vs čl. 106 st. 4 (no audit for exempt designs):
  čl. 106 st. 4, čl. 113 st. 2 fourth indent and čl. 115 st. 4 are the special rules for exempt designs; not the BIH-0549
  shape, because the permit request carries the exemption. The audit pair that survives is BIH-0694.
- čl. 120 st. 11 (the audit report with the request for a permit for a part of a complex building, without exception) vs
  čl. 106 st. 4: a part of a complex building that is a residential building up to 300 m2 or an auxiliary building is
  conceivable, but čl. 120 st. 9 applies the permit procedure, čl. 113 with its exception, to it; read so, not recorded.
- čl. 109 st. 4 seventh indent (22/22: roof solar panels for own needs without permit) and st. 1 ninth indent (replacing
  and supplementing equipment) vs čl. 2 tač. 16 ('rekonstrukcija' includes installing new equipment) with čl. 111 (permit
  for reconstruction): the lists of čl. 109 are the special rules; čl. 2 tač. 16 itself excepts replacements under the
  permit's conditions.
- čl. 109 st. 1 vs čl. 139 st. 1 (building without a permit not allowed): čl. 139 reaches buildings that need a permit
  (čl. 108 st. 1 excepts čl. 109).
- čl. 128 st. 1 (use only after the use permit) vs čl. 136 (trial operation): express special rule. čl. 128 st. 2 and
  čl. 135 (completion decision for čl. 109 works) with čl. 129 st. 2 first indent: compatible.
- čl. 130–133 timetable (commission in 8 days, inspection within 30 days of the request or 20 of the commission, documents
  8 days ahead with the date agreed with the investor, minutes in 8 days, permit in 7): can be met; not an impossible duty.
- čl. 123 st. 3 (7/26, Cyrillic: a second extension for contracting authorities under the state procurement law) vs st. 2
  (one extension): express special rule.
- čl. 114 st. 2–4 (land-registry gaps: the right to build as a preliminary question until 31. 12. 2026): a dated
  transitional rule still in force on the date of reading (2026-12-20).

Use, inspection and penalties (čl. 140–178):

- čl. 157 st. 1 first indent (the inspector bans use where no use permit or completion decision was obtained) vs the works
  of čl. 109 st. 4, which need neither: no provision expressly allows their use without one (unlike BIH-0548, where the
  USK act did); the duty is read as reaching buildings for which the act provides one of the two acts. Not recorded.
- čl. 161 (appeals against the cantonal and municipal inspectors' decisions to the Ministry, no suspension) vs FBiH Zakon o
  inspekcijama čl. 136–137 (federal inspectors; cantonal inspectors' decisions 'doneseno po federalnim ili propisima BiH'
  to the Federal Administration): these inspectors decide under the cantonal act; no overlap (as MH-155).
- čl. 145 (removal for dilapidation, urgent, the appeal does not suspend) and čl. 156 st. 1 fourth indent (the same
  ground among the removal orders): one route, the same appeal (čl. 161).
- čl. 151 st. 1–2 (cantonal and municipal inspectors by who issued the permit) vs čl. 146 st. 2: compatible; two bodies
  empowered is no duty conflict.
- Penal overlaps: čl. 166 st. 1 (investor) and čl. 175 (investor and contractor continuing after closure): different
  conducts; čl. 163–178 fix ranges for distinct offences, and no offence of one addressee carries a clashing narrower one.
- čl. 143 st. 3 ('Kada Ministarstvo izdaje odobrenje za građenje' in the article on the removal permit) and čl. 71 st. 4
  ('u roku iz stavka (2)', the 8 days are st. 3), kept as printed by MH-172: each still names its object; mechanical.

Against the FBiH framework law, beyond the above:

- FBiH čl. 40 (the Federal Ministry issues the consent and permit for buildings over two or more cantons, at the state
  border, in free zones, within national monuments and those the federal decree lists) vs TK čl. 62 st. 1 (the municipal
  service sets the preconditions in every other case) and st. 2: the TK act reserves nothing for the Federation in words;
  read with FBiH čl. 34 st. 2 and the FBiH Constitution, the cantonal act governs cantonal and municipal competence only.
  A `competence` question at most, and no conduct collides (as MH-155 and MH-164 decided for their acts). Not recorded.
  The federal decree on buildings of significance for the Federation is not in corpus/ and was not read.
- FBiH čl. 34 st. 4–5 (building outside urban areas) vs TK čl. 9 st. 2 (20/23 added solar plants on agricultural land):
  the federal rule governs building 'iz nadležnosti Federacije' (čl. 34 st. 2); no overlap with cantonal permits.
- FBiH čl. 7 (mandatory plans) vs TK čl. 26 st. 1: agree. FBiH čl. 116a (alignment within six months) is BIH-0440.

## Not read

The FBiH Uredba o jedinstvenoj metodologiji, the federal decree on buildings of significance for the Federation, the
cantonal Zakon o građevinskom zemljištu, the cantonal Zakon o uvjetima i postupku legalizacije (3/26), the Zakon o
rudarstvu and the Zakon o stvarnim pravima (cited in čl. 11, 58–59, 69) and the Prostorni plan Tuzlanskog kantona
2005–2025 are not in corpus/; nothing here rests on them.
