# Candidates, health insurance sweep (MH-127): leads weighed and pairs dropped

Seven readers swept the 16 health insurance and health care acts in `corpus/` (state Pravilnik 16/17 with the Zakon o azilu;
FBiH, RS and Brčko insurance laws and bylaws; the three health care laws), scope, definitions and transitional articles
first, and weighed every lead of MH-125 (`mh-125-health.md`), MH-126 and MH-415 (comments on MH-127). Each recorded pair was
then reread against `articles.jsonl` before it entered `findings/findings.json`. The notes below are the readers' records,
kept so that later sessions do not weigh the same leads again. "X.json #n" in them is the n-th draft of cluster X:

| Cluster | Acts | Draft | Finding |
|---|---|---|---|
| A | RS ZZO (internal, except čl. 72–90); RS rights-procedure, contract-control and standards rulebooks | #1 | BIH-0149 (candidate) |
| A |  | #2 | BIH-0150 (candidate) |
| A |  | #3 | BIH-0151 (candidate) |
| A |  | #4 | BIH-0152 (candidate) |
| A |  | #5 | BIH-0171 (rejected) |
| B | RS medical devices, rehabilitation and co-payment rulebooks vs RS ZZO | #1 | BIH-0153 (candidate) |
| B |  | #2 | BIH-0154 (candidate) |
| B |  | #3 | BIH-0155 (candidate) |
| B |  | #4 | BIH-0156 (candidate) |
| B |  | #5 | BIH-0172 (rejected) |
| B |  | #6 | BIH-0173 (rejected) |
| C | RS ZZO čl. 72–90; RS sick-leave rulebook, refund instruction | #1 | BIH-0157 (candidate) |
| C |  | #2 | BIH-0158 (candidate) |
| C |  | #3 | BIH-0159 (candidate) |
| C |  | #4 | BIH-0174 (rejected) |
| D | FBiH ZZO, Pravilnik 31/02, Odluka 21/09, Naredba | #1 | BIH-0160 (candidate) |
| D |  | #2 | BIH-0161 (candidate) |
| D |  | #3 | BIH-0162 (candidate) |
| D |  | #4 | BIH-0163 (candidate) |
| D |  | #5 | BIH-0175 (rejected) |
| E | Brčko ZZO; state Pravilnik vs Zakon o azilu; entity vs state | #1 | BIH-0164 (candidate) |
| E |  | #2 | BIH-0165 (candidate) |
| E |  | #3 | BIH-0176 (rejected) |
| F | FBiH and Brčko Zakon o zdravstvenoj zaštiti | #1 | BIH-0166 (candidate) |
| F |  | #2 | BIH-0167 (candidate) |
| F |  | #3 | BIH-0177 (rejected) |
| F |  | #4 | BIH-0178 (rejected) |
| G | RS Zakon o zdravstvenoj zaštiti (and vs RS ZZO) | #1 | BIH-0168 (candidate) |
| G |  | #2 | BIH-0169 (candidate) |
| G |  | #3 | BIH-0170 (candidate) |
| G |  | #4 | BIH-0179 (rejected) |

## Cluster A notes (MH-127): RS ZZO intra-act (except čl. 72–90), Pravilnik o postupku ostvarivanja prava (53/25, 105/26), Pravilnik o kontroli ugovora (58/24), Pravilnik o osnovama standarda i normativa (48/24)

Before the leads, I read the scope, definition and transitional articles: ZZO čl. 1, 12, 14–20, 113–118; the bylaws' čl. 1–3 and final articles.
67/26 has 42 articles. Articles 1–41 amend the law (the amendment record uses every one), and čl. 42 is entry into force. **67/26 has no transitional
clause that keeps or orders alignment of bylaws.** ZZO čl. 115 st. 4 keeps in force only acts adopted under the earlier Zakon o
zdravstvenom osiguranju, not these three bylaws. None of the three bylaws follows a superseded paragraph of the ZZO that I could see:
- Pravilnik o kontroli rests on čl. 47 st. 4, which 67/26 did not change.
- Pravilnik o standardima rests on čl. 45 st. 5, also unchanged.
- The Rights pravilnik rests on čl. 28 st. 3 (unchanged). Its amendment 105/26 came after 67/26, but čl. 19 and 11 stayed as they were.
67/26 replaced ZZO čl. 32 and 35 whole. Their 93/22 wording is not in corpus, so I cannot say whether čl. 19 st. 3 once matched the law.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| ZZO "family member" three ways: čl. 19 st. 4–6, čl. 54 st. 2, čl. 55 st. 2 | dropped | Each definition is expressly scoped: čl. 19 to inclusion in insurance (st. 1–3), čl. 54 st. 2 'u smislu člana 53.' to the refund paid by a relative, čl. 55 st. 2 'iz stava 1.' to the IVF refund. The method excludes different scopes from `definition_defect`, and the situations do not overlap (čl. 55 has its own procedure). |
| ZZO commission pay caps: čl. 38 st. 6 (300 KM/session), 43 st. 6, 44 st. 8, 64 st. 8, 69 st. 7 (800 KM/month), 75 st. 9 (100 KM/session) | dropped | Each cap binds a different commission appointed under its own article. Even the identically named 'Komisija stručno-medicinskih konsultanata' is appointed separately in each article. One member on two commissions can honour both caps. No pair has the same addressee and object. The unpaid, employees-only commissions of čl. 54 st. 7 and 55 st. 8 are also separate bodies. |
| ZZO čl. 54 st. 5 and čl. 55 st. 6: appeal with no deciding body | dropped (gap at most) | St. 6 and st. 7 have the appeal commission propose 'direktoru Fonda … donošenje rješenja po žalbi', so the Director decides by necessary implication. ZUP applies in the alternative (čl. 12), and čl. 112 st. 1 tač. 8 requires two instances. Silence, not a collision. |
| ZZO stale references after 67/26 | mechanical, not findings | See the list below. None makes two norms collide. |
| Rights pravilnik čl. 19 st. 3 vs ZZO čl. 35 st. 1 | **candidate** (A.json #1; ZZO čl. 32 st. 1 added) | The bylaw copies ZZZ čl. 151 st. 3, but ZZO čl. 32 and 35 restrict access at insurance expense to the registered team (urgent cases excepted), and čl. 71 tač. 7 excludes other routes. |
| Rights pravilnik čl. 4 st. 1, čl. 11 tač. 1 vs ZZO čl. 31 st. 1 | **candidate** (A.json #2; čl. 18 st. 1 tač. 1 added) | A non-specialist family team doctor (allowed by ZZZ čl. 58 st. 6) must and may refer to diagnostics, MR and CT. ZZO čl. 31 st. 1 opens diagnostics only on the proposal of a specialist of family medicine (or the other listed specialists, or a dentist). |
| Kontrola čl. 6 st. 2 vs čl. 12 st. 3 (internal) | dropped | čl. 12 st. 3 gives a sufficient condition (the protector finds a violation, so the Fund controls). It does not forbid a control when the protector finds none. Controlling on every report honours both. čl. 6 st. 2 'у складу са овим правилником' may also import the protector's filter. No conduct is required by one and forbidden by the other. |
| Kontrola čl. 1–2 'други субјект' vs ZZO čl. 47 st. 1 | dropped | ZZO čl. 47 st. 3 itself speaks of 'zdravstvena ustanova ili drugi davalac zdravstvene usluge' in the contracts, and the power of st. 4 ('postupak obavljanja kontrole izvršavanja zaključenih ugovora') is not limited to institutions. Wider control is not forbidden by the law. |
| Standards čl. 13 st. 1 (1 team per 10 000) vs čl. 13 st. 5 tač. 3 item 2 (1 per 12 000 up to 80 000) | **rejected** (A.json #5) | Lex specialis inside the article: item 2 applies only to municipalities of 75 000 or more with five or more teams and says the norm 'примјењује се' there. |
| Standards čl. 13 st. 5 tač. 1–3 tiers | dropped (gap and overlap noted) | Gap: places of 40 000–75 000 with 5 or more teams, and places over 75 000 with exactly 4 teams, fit no tier. Overlap: a place of 10 000–40 000 with fewer than five teams (under st. 1 that is every such place) falls under both tač. 1 ('приправност') and tač. 2 ('дежурство'). Both parentheticals demand the same outcome, 'присуство једног тима континуирано у току 24 часа', so one conduct satisfies both. The labels differ but the duties do not. Not recorded. |
| Standards čl. 38 st. 2 vs ZZO čl. 71 tač. 20 | **candidate** (A.json #3; ZZO čl. 27 tač. 2 added) | Read literally, all care of athletes over 15 is outside insurance, while the law excludes only sports-ability care. A strong contextual reading (sports medicine, parallel to st. 1 on occupational care) may dissolve it, and the doubt is written into the finding. |
| Standards čl. 10 st. 1 omits local self-government units | dropped (gap, to check) | The list has 55 units. I count Jezero, Kupres (RS), Vukosavlje, Pelagićevo, Donji Žabar, Osmaci, Istočna Ilidža and Istočni Mostar missing. No list of RS units is in corpus to verify against. čl. 9 st. 1 ('за сва осигурана лица') could be a domain clause for a `gap`, but the brief says note gaps, not record them. |
| Standards: power cited as čl. 45 st. 4 vs st. 5 | mechanical | The bylaw's preamble correctly cites čl. 45 st. 5. The law's own čl. 45 st. 6 ('Pravilnikom iz stava 4.') and čl. 115a ('član 45. stav 4') point at st. 4, which describes the contracting pravilnik of st. 3. Read literally, st. 6 hands the standards to the Upravni odbor's pravilnik (st. 3) rather than the Minister's (st. 5). But st. 6's content ('standardi i normativi') identifies the st. 5 pravilnik, and the slip dates from 132/22. Not a competence collision. |

### Further pairs considered and dropped (my own sweep)

- **ZZO čl. 46 st. 3 vs čl. 112 st. 1 tač. 7**: candidate (A.json #4). 'Fond može platiti' emergency care in non-contracted institutions, yet non-payment is an offence of the Fund.
- **ZZO čl. 36 st. 2 vs st. 4** (non-urgent transport): 'druge vrste prevoza pacijenta' is provided at the primary level (st. 2). St. 3 defines sanitetski prevoz as non-urgent transport that 'podrazumijeva druge vrste prevoza', and st. 4 provides it at the secondary and tertiary levels. The allocation is muddled (who carries dialysis transport?), but neither paragraph says 'only', and both levels providing honours both. Dropped; worth a drafting note.
- **ZZO čl. 53 tač. 6 vs čl. 29a st. 1 and čl. 71 tač. 24**: the Fund refunds 'na teret sredstava obaveznog zdravstvenog osiguranja' a device approved under the programme of čl. 29a st. 2 tač. 4. Programmes are by definition care 'koja se ne finansira iz sredstava obaveznog zdravstvenog osiguranja', and t. 24 excludes programme services. Dropped: tač. 6 is the special rule for that exact case, re-enacted by 67/26 with the new reference. Compare čl. 71 tač. 17, which expressly excepts čl. 53 tač. 12.
- **ZZO čl. 28 st. 2 (rights only in contracted institutions) vs čl. 64 st. 4 and čl. 46 st. 3**: settled. čl. 64 st. 4 is an 'Izuzetno' case, and čl. 46 st. 3 cross-refers to it.
- **ZZO čl. 62 st. 1 vs čl. 62 st. 6, čl. 68, čl. 69 st. 1** (treatment outside RS): urgent and Serbia-contract special rules, settled by 'Izuzetno' or specialis.
- **ZZO čl. 3 st. 9 ('Osiguranik' may appeal) vs čl. 43 st. 4, 44 st. 6, 64 st. 6, 69 st. 5 ('Osigurano lice')**: the grants overlap, and none forbids another's appeal. No conflict.
- **ZZO čl. 70 st. 4**: the appeal against the refund of the cost of transporting remains is given to 'osigurano lice', who by st. 1 is dead. The applicant (a family member, st. 2) is not named, though ZUP covers it. Possible `dead_rule`, not recorded (outside the brief's kinds). Note for a defects session.
- **ZZO čl. 108 st. 2–3 (the Fund supervises čl. 27–88) vs čl. 107 (Ministry administrative supervision, inspection)**: different kinds of supervision, no collision.
- **Rights pravilnik čl. 23** ('осигураник Фонда по основу пензије … са пребивалиштем у иностранству', at most 30 days a year) vs **ZZO čl. 15 tač. 8** (a pensioner is an osiguranik only 'ako ima prebivalište na teritoriji Republike'): this implements social-security treaties (ZZO čl. 15 tač. 7, čl. 21, 'ako međunarodnim ugovorom nije drugačije određeno'). Treaties are not in corpus. Dropped; a treaty session could check the 30-day cap.
- **Rights pravilnik čl. 17 st. 3** (dental and mental-health services without referral) vs **ZZO čl. 34 st. 1** (dental access 'na prijedlog doktora stomatologije … kod kojeg je registrovan'): going straight to one's own dentist is consistent. Dropped.
- **Standards čl. 38 st. 1** ('здравствену заштиту радника на раду обезбјеђује послодавац') vs **ZZO čl. 3 st. 1 and čl. 51 st. 1 tač. 3** (injuries at work covered): read as occupational health care (ZZO čl. 71 tač. 4, 6). Dropped. The same contextual reading is the main doubt in candidate #3.
- **ZZO čl. 28 st. 2** (right conditional on paid contributions) vs **čl. 20 st. 1** (children and emergencies insured): čl. 20 applies only to persons not insured under čl. 15 or 19, so they do not overlap. The outcome is harsh for family members of a defaulting employer's worker, but there is no collision.

### Mechanical slips (ZZO unless stated; several already recorded by scripts/lint per meta.json)

- čl. 29 st. 3: 'Pravilnikom iz člana 28. stav 3. ovog **člana**' should read 'ovog zakona'.
- čl. 44 st. 5 ('Komisije iz stava 7.', now st. 4), st. 6 ('rješenje iz stava 8.', now st. 5), st. 8 ('st. 7. i 10.', now st. 4 and 7), st. 10 ('stava 12.', now st. 9). Stale after the 67/26 renumbering.
- čl. 45 st. 6 'Pravilnikom iz stava 4.' and čl. 115a '(član 45. stav 4)': should be st. 5.
- čl. 56 st. 2: 'odlukom Vlade iz člana 37.'. 67/26 deleted čl. 37 st. 3–13, and the decision is now čl. 29a st. 7.
- čl. 64 st. 6: 'žalbe na rješenje iz stava 3.'. Since 67/26, st. 3 is the uputnica case and the rješenje is in st. 5. St. 8 'Članovi Komisije iz st. 1. i 5.': st. 5 is the head of the branch office, and the appeal commission is now st. 7.
- čl. 71 tač. 14 and čl. 115 st. 1 tač. 1: 'član 28. stav 6'. čl. 28 has three paragraphs, and the pravilnik is st. 3. 67/26 čl. 41 itself changed the earlier correct '3' to '6'.
- čl. 115 st. 2 tač. 4: '(član 44. stav 11)', now st. 9. čl. 115 st. 4: 'iz st. od 1. do 4.' after 67/26 deleted st. 3 (now st. 1–3).
- čl. 103 st. 3 tač. 2 ('posebnim programom iz člana 30.'): **not stale**, contrary to the MH-125 lead. čl. 30 st. 3–4 still provide for the annual prevention programmes.
- Rights pravilnik čl. 11 tač. 6: 'Посебни програм медицинских средстава'. Since 67/26 the programme is the 'Program za obezbjeđivanje medicinskih sredstava' (ZZO čl. 29a st. 2 tač. 4). Old name, not a conflict.

### Quote check

All 14 quotes in A.json were verified twice. A python3 script loaded articles.jsonl, found the cited paragraph and checked that the ' … ' pieces occur in order. The repo's own `scripts/check_findings.check_quotes`, run read-only on A.json, also reported no problems. Every URL is an entry of the act's meta.json `source_urls`.

## Cluster B notes (MH-127): RS medical devices, medical rehabilitation, co-payment bylaws vs ZZO

Read first: ZZO čl. 1, 12–14, 27–29a, 31–35, 43–52, 57, 62–64, 69, 71, 101, 113–118; the three bylaws in full;
RS Zakon o zdravstvenoj zaštiti čl. 3, 16, 100–102 (who is a provider).

### Background checked

- **67/26 vs the bylaws.** The bylaws on medical devices (14/25, 28/26 of April 2026) and on rehabilitation (69/24,
  53/26 of June 2026) were adopted under ZZO 93/22 + 132/22. The co-payment bylaw's 85/26 (September 2026) already
  follows 67/26: its new čl. 4 and 8 use half the net lowest wage, as the new ZZO čl. 49 st. 2 does.
  - 67/26 has no transitional rule of its own. Its čl. 1–41 are all edits and čl. 42 is entry into force. ZZO čl. 115
    st. 4 keeps in force only acts adopted under the *earlier law* (18/99 …). Nothing therefore keeps the bylaws in
    force "until aligned"; they simply stay in force as far as they agree with the law.
  - What 67/26 changed in ZZO čl. 44: it deleted 'sadržana u listi' from st. 2 (implants), deleted old st. 4–6 (the
    device programme, now čl. 29a st. 6) and renumbered st. 7–13 as 4–10. The devices bylaw's čl. 2 st. 2 already
    matches the new st. 2. Its references are stale (below), but no substantive rule follows a superseded wording.
    67/26 did not touch ZZO čl. 43.
- **"davalac zdravstvene usluge" vs "zdravstvena ustanova".** In RS all health activity is carried out in public or
  private health institutions (Zakon o zdravstvenoj zaštiti čl. 3 st. 3, čl. 100–102; there is no private practice
  outside an institution). A "davalac zdravstvene usluge" doing health activity in RS is therefore a health
  institution. The premise of two leads (rehabilitation čl. 3 tač. 3 / 11 / 12; co-payment čl. 14 st. 1) fails.

### Leads weighed

#### Medical devices (14/25, 28/26)

| Lead | Verdict | Reason |
|---|---|---|
| čl. 41 st. 6 'člana 44. stav 10. Zakona'; preamble 'став 12.' | dropped (mechanical) | Correct under 93/22 + 132/22 (old st. 10 appeal commission, st. 12 power to adopt). After 67/26 these are st. 7 and st. 9. A stale reference that makes no two norms collide. |
| čl. 35, čl. 43 st. 2 vs ZZO čl. 44 st. 3, čl. 29a st. 6 | **rejected** (in B.json) | The device is a List device, with its code on the Nalog. Only the indication or quantity departs from the List, and the law leaves those to this bylaw as 'uslovi' (ZZO čl. 44 st. 9). ZZO čl. 44 st. 4 provides for prior approval, and čl. 29a st. 6 covers devices not on the List. |
| čl. 17 st. 3 optical devices only under 18 / 18–26 in schooling vs ZZO čl. 44 st. 1, 3 | dropped | ZZO čl. 44 st. 3 finances only devices on the List, and st. 9 leaves the List and its conditions to the bylaw. An age condition is such a condition. The law grants no adult a right to glasses outside the List. |
| čl. 20 st. 2 vs čl. 5 st. 1, čl. 33 st. 1 tač. 2 (dental devices) | **candidate** (low) | Dental devices are given to a "доктор медицине специјалиста", while the dentist's general competence would otherwise have nearly no case. Specialis is doubtful. Probably a drafting slip; the List may settle it. |
| čl. 22 st. 2 vs čl. 33 st. 1 tač. 1, čl. 34 st. 2 (paediatrician) | **candidate** (low) | A child registered with a paediatrician has no family medicine doctor. Čl. 46 st. 2 has the same problem for diabetes prescriptions. Strong chance that a systematic reading (čl. 24 st. 3, čl. 34) settles it; flagged in the explanation. |
| čl. 41 st. 2 vs čl. 42 st. 1 (prior decision for every repair) | dropped | Čl. 42 is the special rule on repairs. The List's column 'начин одобравања' concerns new devices; repair has its own column, 'могућност одобравања поправке' (čl. 6 st. 2). Specialis settles it. |
| čl. 38 st. 2 (no document age) vs čl. 33 st. 2, 35, 37 (six months) | dropped | Silence, not conflict. Čl. 33 st. 2 is general ("набавку/поправку") and applies to repair Nalogs anyway. |
| čl. 52 st. 2 cites Прилог 5 | dropped (mechanical / unverifiable) | The meta lists annexes 1–4 only, and annexes are not ingested. Whether 14/25 printed a Прилог 5 (the reverse form) cannot be checked from corpus. Worth a look at the gazette PDF. |

#### Medical rehabilitation (69/24, 53/26)

| Lead | Verdict | Reason |
|---|---|---|
| čl. 3 tač. 3, čl. 11 st. 1, čl. 12 st. 1 ('давалац здравствене услуге') vs ZZO čl. 43 st. 1 ('u zdravstvenoj ustanovi') | dropped | In RS every provider is a health institution (ZZZ čl. 3 st. 3). Čl. 11 and 12 also require a contract with the Fund. ZZO čl. 45 st. 3–4 itself speaks of contracts with 'davaoci zdravstvenih usluga'. |
| čl. 16 vs čl. 16a | **candidate** (low, amendment) | Inserted into the base text, čl. 16a's 'овог правилника' reads identically to čl. 16's but orders a different law to apply. Even on the intended reading (16a = 53/26's own transitional rule) the sets overlap. Rare cases. |
| čl. 13 st. 1 (six months) vs čl. 14 (30 days) | dropped | Situations do not overlap: čl. 13 covers unlisted indications or a child's early renewal, čl. 14 a late filing within a List period. Even where they did, two maximum ages can both be met (a document under 30 days old satisfies both). |
| čl. 15 st. 2 'Комисији … из члана 7. став 3.' | dropped (mechanical) | The commission is čl. 7 st. 5; st. 3 is the request. This was already in 69/24 (53/26 replaced st. 3 but did not renumber). Not caused by 53/26. |

#### Co-payment (112/25, 85/26)

| Lead | Verdict | Reason |
|---|---|---|
| čl. 8 cap only for čl. 7 percentages vs ZZO čl. 49 st. 2–3 | **rejected** (in B.json) | Bylaw čl. 4 sets the cap for every service in the RS price list, as the law does. Čl. 8 only spells it out, and the čl. 5 amounts (100 KM at most) stay below the cap. |
| čl. 14 st. 1 'здравственој установи' vs ZZO čl. 48 st. 2 'davaocu zdravstvene usluge' | dropped | In RS providers of health services are health institutions (ZZZ čl. 3 st. 3). Device and medicine suppliers are covered by čl. 14 st. 2. |
| čl. 7 st. 6 (TILT 25 % of the contracted price) vs čl. 3 st. 1 and the rest of čl. 7 (price list) | dropped | Čl. 7 st. 6 is an express exception ('изузев') with its own base, a lex specialis within the act. ZZO čl. 49 st. 1 says only 'cijene zdravstvene usluge' and does not fix the price list as base. Likely TILT is not in the price list at all. |
| Exemptions vs ZZO čl. 50–51 | dropped | The bylaw contains no exemption rules and does not say exemptions yield. ZZO čl. 50–52 apply directly. Children under 18 and persons over 65 are exempt by status, which covers the 50 % rate on dental devices (bylaw čl. 10 tač. 4) against ZZO čl. 51 st. 1 tač. 7. |

### Pairs found in the sweep and dropped

- **Rehabilitation in Serbia** (bylaw čl. 3 tač. 2, čl. 8) vs ZZO čl. 62 st. 1, 63 st. 1 (exhaustion; tertiary consilium
  proposal): **kept as candidate** (medium), with heavy doubts. ZZO čl. 27 tač. 2 separates rehabilitation from
  'liječenje', and čl. 43 may be the special rule. The bylaw's silence on exhaustion may leave čl. 62 st. 1 applying on
  top. The outside-RS Pravilnik (ZZO čl. 57 st. 4) is not in corpus.
- Devices delivered by specialised shops, manufacturers and legal entities (bylaw čl. 5 st. 2 tač. 4–5, čl. 45 st. 1
  tač. 3) vs ZZO čl. 27 and čl. 46 st. 1 (contracts with health institutions): dropped. ZZO čl. 44 st. 9 and čl. 45
  st. 4 ('način ugovaranja isporuke … medicinskih sredstava' with 'davaoci') leave device supply to the bylaw.
  Čl. 46 st. 1 is a duty to contract with institutions, not a ban on other suppliers.
- Rehabilitation čl. 13 (rehabilitation for conditions not on the List) vs ZZO čl. 43 st. 7 (the bylaw sets the 'listu
  bolesti … za koje se obezbjeđuje'): dropped. The law does not make the List exhaustive, and čl. 27 tač. 2 grants
  rehabilitation by medical indication.
- Co-payment čl. 12 (10 % for every service outside RS on a Fund decision) vs ZZO čl. 62 st. 5 (co-payment 'u slučaju iz
  st. 2. i 3.', not naming st. 4 and st. 6): dropped. St. 4 is a variant of the st. 2 case, ZZO čl. 48 is general, and
  emergency care is exempt by čl. 51 st. 1 tač. 2 anyway. Too weak an *a contrario*.
- Devices čl. 4 st. 2 (no new device before expiry after intentional damage) vs the law: dropped. Expiry periods are
  'uslovi' under ZZO čl. 44 st. 9.
- Rehabilitation čl. 6 st. 2 and čl. 11 st. 2 (family doctor only) vs čl. 7 st. 10, 10 st. 2, 12 st. 2 (paediatrician
  too): dropped. Children under 18 are covered by čl. 10, a special rule, and the referral clauses that matter for
  children name the paediatrician.
- Devices čl. 38 st. 1 (repair proposal by the specialist) vs čl. 33 st. 1 tač. 1 (family doctor prescribes on the
  specialist's proposal): dropped. The two can be applied together.

### Mechanical slips (for the linter, not findings)

- Devices preamble: 'члана 44. став 12.' (now st. 9 after 67/26) and 'члана 101. став 1. тачка 3)': ZZO čl. 101 has
  one unnumbered paragraph. Rehabilitation preamble correctly says 'члана 101. тачка 3)'.
- Devices čl. 41 st. 6: 'члану 44. став 10. Закона', now st. 7 after 67/26.
- Devices čl. 52 st. 2: Прилог 5 not among the annexes the meta notes list (1–4); check the gazette.
- Devices čl. 23 st. 2 and čl. 24 st. 4: the same rule (two stomas, double quantity) printed twice.
- Rehabilitation čl. 15 st. 2: 'члана 7. став 3.' should be st. 5 (in the original 69/24).
- ZZO (already in MH-125 leads): čl. 44 st. 5 'stava 7.', st. 6 'stava 8.', st. 8 'st. 7. i 10.', st. 10 'stava 12.' are stale
  after 67/26 renumbering. Čl. 115 st. 2 t. 4 cites 'član 44. stav 11' (93/22 already wrong, the power is st. 9 now).
  Čl. 29 st. 3 says 'člana 28. stav 3. ovog člana' ('ovog zakona' meant).

### Quotes

All 17 quotes were verified by the B-scripts/verify.py script and by the repo's `check_findings.check_quotes`: none
failed.

## Cluster C notes (MH-127): RS ZZO cash benefits, Pravilnik o privremenoj spriječenosti (82/26), Uputstvo o povratu naknade (15/26, 82/26)

Versions read: ZZO 93/22 + 132/22 + 67/26 (corpus, by hand; 67/26 in force late July 2026). Pravilnik 82/26: preamble cites
ZZO "93/22, 132/22 и 67/26", in force 10. 9. 2026, so written against the current ZZO. Uputstvo 15/26: preamble cites
ZZO "93/22 и 132/22", in force 2. 3. 2026, so written before 67/26. Its amendment 82/26 only replaces annexes (Prilog 3, 5, 6),
which are not ingested. Old wording of 67/26-changed paragraphs taken from scripts/corpus/amendments/rs-zakon-o-obaveznom-zdravstvenom-osiguranju.json
("old" fields). For articles 67/26 replaced whole (čl. 73, 74) the old text is not in the repo.

### MH-126 leads weighed

- Pravilnik čl. 16 st. 1 vs ZZO čl. 80 (referral for a work-capacity assessment). **Candidate** (C.json #1). The bylaw adds "када сматра да је то потребно" and limits the duty to people after hospital treatment or inpatient rehabilitation. ZZO čl. 80 is unchanged since 93/22.
- Pravilnik čl. 6 st. 3 vs ZZO čl. 74 st. 4 (45-day referral). **Candidate** (#2), for pregnancy and care of a family member (čl. 7) only. The čl. 9 st. 3 cases (hospital, accompanying a patient, continuous treatment of a child) are settled by ZZO čl. 74 st. 6, which takes them out of st. 1–4.
- Pravilnik čl. 2 st. 1 (the chosen doctor may be a doctor of medicine or another specialist) vs ZZO čl. 76 st. 2, 4, čl. 77, čl. 79 st. 7 ("specijalista porodične medicine"). **Dropped** as a conflict between these provisions. ZZO čl. 74 st. 1 (67/26) itself gives the competence to the "doktor medicine u timu porodične medicine". RS ZZZ čl. 58 st. 6 and čl. 224 st. 1 let non-specialists lead family medicine teams until 2030. The "specijalista" phrases name the same registered doctor and are an internal drafting inconsistency of ZZO, with no conduct conflict. The part that does collide, the evidentiary basis (ZZO čl. 76 st. 1 vs Pravilnik čl. 5 st. 1), is **candidate #3**.
- Pravilnik čl. 14 st. 2 (an extension without re-examination is capped at 30 days) vs ZZO čl. 76 st. 3. **Dropped.** St. 3 sets the effect of the commission's extension (consent to the doctor, "najduže za vrijeme koje je … odredila"). It grants the commission no permission to extend for any length. The cap is procedure within čl. 76 st. 5–6. Internally, čl. 14 st. 2 vs st. 3–4 (total duration by recommended length) do not collide: st. 2 limits the interval between examinations.
- Pravilnik čl. 15 st. 1 (decision only for assessments "преко 30 дана") vs čl. 3 st. 2 and ZZO čl. 78 st. 1 (also the čl. 74 st. 3–4 cases). **Dropped.** The bylaw restates the right "у складу са Законом" and forbids nothing. Its own čl. 3 st. 2 gives the second-instance commission the čl. 6 st. 1–2 cases. This is a narrower restatement, a silence and not a prohibition.
- Uputstvo point 10 (Form Ref-04 data on the average gross wage that is the contribution base) vs ZZO čl. 86 st. 3 (lowest prescribed base). **Rejected** (#4). Point 10 lists data. It does not set the base the Fund pays on. It matched the pre-67/26 čl. 86 st. 3 ("od propisane osnovice", per čl. 83 st. 1). 67/26 čl. 39 changed the paragraph to "čl. 83 st. 4 … od najmanje propisane osnovice". 82/26 replaced Form Ref-04 (Prilog 5) but not point 10's words, which are stale. The Zakon o doprinosima, which sets the base, is **not in corpus/**.

### Further pairs considered and dropped

- Pravilnik čl. 11 st. 2 (no attendance at the commission → the doctor rates the person fit "са даном са којим је упућен", with no justified-reason exception) vs ZZO čl. 84 st. 1 tač. 5, st. 7, 9, 11 (compensation lost only "bez opravdanog razloga", established by the Fund's controller, from the day the facts are established). Dropped: the two set different effects (fitness vs compensation). After day 30 only the commission can establish incapacity anyway (čl. 74 st. 2), so the overlap is a few days at most. It is worth a look if someone formalises the retroactive "from the day of referral".
- Pravilnik čl. 9 st. 8 (missed control examination, unexcused → rated fit) vs ZZO čl. 84 st. 1 tač. 5. Dropped: the bylaw keeps the excuse ("не оправда"), and the effects differ.
- Pravilnik čl. 19 st. 8–9 (on a call for an extraordinary assessment the doctor first checks, and if the person is no longer incapacitated tells the commission) vs ZZO čl. 79 st. 4 and čl. 74a st. 2 (the commission "obavezna da pregleda"). Dropped: the bylaw does not stop the commission from examining. Once incapacity ends, the object of the assessment is gone.
- Pravilnik čl. 2 st. 1 adds a condition: a doctor "коме је Фонд додијелио шифру". ZZO čl. 74 st. 1 has none. Dropped: administrative procedure under čl. 76 st. 5–6.
- Pravilnik čl. 9 st. 2 (no leaving the place of residence) is a duty the law does not state, but the law presupposes it (ZZO čl. 79 st. 3). No law norm permits leaving. Not a conflict.
- ZZO čl. 83 st. 4 tač. 6 (injury 70 %) vs RS Zakon o radu čl. 131 st. 1 (100 % for an injury at work or a professional disease). Settled by ZZO čl. 83 st. 6, which sends work injuries and professional diseases to the labour law. Note that čl. 83 st. 6 also names "oboljenje u vezi sa radom", which ZOR čl. 131 st. 1 does not cover: no rate is set for it outside čl. 83 st. 4. Also, čl. 85 st. 4 excludes a refund only for an injury at work or a professional disease, not for a work-related disease. That is an ambiguity, not a collision.
- ZZO čl. 79 st. 4 (the commission must examine at an extraordinary assessment) vs čl. 76 st. 1 (documents only, for immobile persons and others). Rare, and the scopes are only partly nested. Low; not recorded.
- ZZO čl. 79 st. 6 (no response → fit from the next day, with no excuse) vs čl. 84 st. 1 tač. 5 (the excuse counts). Different situations: čl. 84 covers a commission examination on referral "od doktora", čl. 79 one requested by the employer or the Fund.
- ZZO čl. 114a (refund under the old law for absences up to 28. 9. 2022, filed by 31. 3. 2023) vs čl. 85 st. 2 (90 days) and čl. 114 st. 1. Express transitional rule, different periods (the law entered into force on 29. 9. 2022). The three-year condition now has no effect in practice.
- Uputstvo point 8 restates ZZO čl. 83 st. 1–2 but omits st. 3 (half-time workers). This is a silence in a document list, not a conflict.
- Gaps (not recorded): ZZO čl. 78 gives a decision and an appeal only for over-30-day assessments and the čl. 74 st. 3–4 cases. A commission's ruling on a prigovor (čl. 77) or an extraordinary assessment (čl. 79, 74a) has no decision and no appeal. ZZO čl. 74 st. 7 tač. 3 lists only the employer's request for an extraordinary assessment, not the Fund's request under čl. 74a st. 2 (added by 67/26). Harmless: čl. 74a gives the power, and the Pravilnik čl. 3 st. 1 tač. 3 lists both.

### Mechanical slips (for the linter)

- ZZO čl. 78 st. 1: "člana 74. st. 3. i 4. ovog člana" should read "ovog zakona" (already in meta notes).
- ZZO čl. 83 st. 4: "Obračun i isplatu naknade iz člana 82. … vrši poslodavac". Čl. 82 also covers the self-employed person's compensation, which the Fund pays (čl. 86), so the reference is too wide.
- ZZO "specijalista porodične medicine" (čl. 74 st. 7 tač. 1, 76 st. 2–4, 77, 79 st. 7, 84 st. 1 tač. 5 and st. 3, 86 st. 2 tač. 5) vs "doktor medicine u timu porodične medicine" (čl. 74 st. 1, 3, 4; 74a st. 2). The same registered doctor is named two ways. Read literally, the specialist wording leaves non-specialist team doctors (ZZZ čl. 58 st. 6, 224) outside čl. 84 st. 1 tač. 5 and st. 3. Possibly a definition_defect (indeterminate); not recorded.
- ZZO čl. 115 st. 4: "Do donošenja akata iz st. od 1. do 4." The paragraph is itself st. 4 after 67/26 deleted st. 3 (already in meta notes).
- Pravilnik čl. 9 st. 3: "одобрено у складу са овим законом". A pravilnik refers to "this law"; it means the ZZO.
- Pravilnik čl. 6 st. 4: "Прилогу" and "2." are split across a line break (extraction artefact, harmless).
- Pravilnik čl. 7 st. 1 omits ZZO čl. 73 st. 2 (the duration limits do not apply to the čl. 74 st. 6 cases). Covered by Pravilnik čl. 4 st. 2 and the law.

### Acts needed and not in corpus/

- RS Zakon o doprinosima: the "najmanje propisana osnovica" of ZZO čl. 86 st. 3 and the self-employed person's contribution base in Uputstvo point 10.
- RS Pravilnik o postupku utvrđivanja privremene spriječenosti za rad 15/26 (repealed by 82/26; still governs procedures begun before 10. 9. 2026, čl. 23): not ingested.

## Cluster D notes (MH-127): FBiH ZZO, Pravilnik 31/02, Odluka o osnovnom paketu 21/09, Naredba 82/14 … 1/26

Read in full: ZZO (all 130 articles incl. čl. 100a), Pravilnik (43 articles incl. čl. 38a), Odluka (I–XX), Naredba (all points), and ZUP FBiH čl. 223–225 (for Pravilnik čl. 41). Quotes in D.json checked mechanically (D-work/verify.py): all 18 verified.

### Leads weighed

#### ZZO (MH-125 list)
- čl. 89 st. 1 cites "člana 80. stav 1. tačka 13." (co-payment) for budget funds (t. 12): **dropped**, mechanical. Read with the wrong reference, the article still empowers the canton/municipality to approve budget funds; it makes no norm collide.
- Age limits for children (čl. 19 t. 13, 13a; čl. 22 st. 1; čl. 32; čl. 86 t. 7a, 8; čl. 90 st. 2–3): **dropped**. They answer different questions (who is insured as osiguranik vs family member, which care the law lists, who pays the contribution, who is exempt from co-payment); no outcome collides. Possible gaps only: children of 13a between start of primary school and enrolment, or out of school, have no contributor in čl. 86 (t. 7a ends at school start, t. 8 covers pupils/students); a child of an insured aged 15–18 out of school and not registered with the employment bureau fits neither čl. 22 st. 1 nor čl. 19 t. 13 unless "djeca od rođenja" in 13a covers every child to 26. čl. 90 st. 2 exempts only children "koji nisu zdravstveno osigurani po drugom osnovu", so children insured as family members pay co-payment: odd, not a conflict.
- Persons over 65: čl. 32 alineja (care of citizens over 65 with an income test) vs čl. 19 t. 13b and čl. 90 st. 2 (no test, 70/08): **dropped**. 13b gives insured status; čl. 32 lists care categories; a 13b person with higher income is an osiguranik and gets the full package that the Odluka (III, IV) gives every insured person, so the income test only limits one category of čl. 32, not his rights. No conduct is forbidden by one and required by the other. (The Odluka's XI package for uninsured persons does not reach him either: he is insured.)
- Penal provisions after 48/11 (čl. 111 t. 4, 113 t. 2, 114 t. 2, 115 t. 1): **dropped**. čl. 111 t. 4 and 113 t. 2 cite "član 87. stav 1." and now follow it to the Porezna uprava's control: no staleness. čl. 114 t. 2 says "nadležnom pravnom licu" (neutral). čl. 115 st. 1 still fines not delivering registration data "nadležnom kantonalnom zavodu osiguranju" (član 54.), while čl. 54 st. 1 (48/11) sends the forms to the Porezna uprava: a stale sanction (an employer that complied with čl. 54 can still be fined under the words of čl. 115), but the two duties can both be honoured, so no conflict. Worth a mechanical/lint note.
- Same conduct, different fines: čl. 113 t. 1 vs 114 t. 1: **rejected** (in D.json): čl. 113 t. 1 cites čl. 86 st. 2 ("Ostala lica"), which excludes the farmer of čl. 86 st. 1 t. 11 that čl. 114 t. 1 cites; non-overlapping. čl. 115 st. 1 vs 114 t. 2: **dropped**, same reason (čl. 115 addresses "pravno odnosno fizičko lice", the employers defined in čl. 19 t. 1; farmers are čl. 114's special addressee).
- 7/02 self-references kept as published: čl. 37 st. 2 "člana 7. stav 2. alineja 1. i 2." (= čl. 35 st. 2 alineje), čl. 38 st. 1 and 2, čl. 100 st. 1, čl. 104 st. 1 "člana 8." (= čl. 37 st. 2; read literally čl. 8 is the extended insurance, which has no contracts), čl. 104 st. 1 "člana 15. stav 1. alineje 6, 7. i 8." (= čl. 100 st. 1 alineje 6–8; čl. 15 has one paragraph): **dropped**, mechanical; no collision results.
- čl. 87 st. 6 "kontrole iz stava 8." (čl. 87 has 7 paragraphs; after 48/11 and 36/18 the Federal Institute's monitoring of solidarity-fund payments is st. 5): **dropped**, mechanical.
- čl. 82 st. 8 (Government decision on criteria and manner of using the solidarity-fund money) vs čl. 87 st. 7 (Government regulation on cooperation of the insurance institutions and the Porezna uprava for payment of contributions and of solidarity-fund money): **dropped**, different subjects (use vs collection); both lie with the Government anyway.

#### Pravilnik (MH-126 list)
- čl. 41 (Federal Ministry decides solidarity-fund rights in second instance) vs ZZO čl. 62: **candidate** (D.json #1).
- čl. 14 st. 2 (missing the 48-hour report deemed intentional prevention of recovery) vs ZZO čl. 45 st. 1: **candidate** (D.json #2).
- čl. 38a st. 1 (20/19: co-financing of services, medicines and devices the institute does not finance) vs Odluka X item 16 (unlisted medicines not covered by the basic package): **dropped**. The Odluka sets the minimum ("minimalni opseg", I st. 1; II lets cantons widen it), and X lists what the minimum package does not ensure, not a ban on financing; 38a is discretionary and limited to funds planned for it (st. 2). Residual doubt: Odluka II st. 2 widens the package by a decision of the cantonal legislature, whereas 38a st. 3 leaves criteria to the institutes' general acts; "može" in II is not exclusive enough to make a prohibition.

#### Odluka o osnovnom paketu (MH-126 list)
- VII st. 5 vs VII st. 7 (where occupational medicine, gynaecology, dentistry are provided): **candidate** (D.json #4), low; likely drafting slip ("ostalih").
- III st. 1 item 4 (orthopaedic aids, dental-prosthetic help and replacements "suglasno Listi", Prilog 1) vs X item 9 (dental prosthetic works not covered except dentures for insured over 65): **dropped**. III grants only per the List (Prilog 1, not ingested: scanned images), so X item 9 reads as the specific limit; whether the List itself contradicts X item 9 cannot be checked without Prilog 1. Against ZZO čl. 33 (right to dental prosthetics, scope by cantonal regulations) also no conflict: the Odluka is a minimum and cantons may widen it.
- XI st. 1 tač. b (package for uninsured adults) vs ZZO čl. 32: **dropped**. ZZO rights belong only to persons with insured status (čl. 53 st. 1, čl. 5 st. 1); XI is an express extra package for uninsured persons ("Izuzetno", I st. 3). Since 70/08 (applied 1.1.2009, before the Odluka took effect on 2.4.2009) persons over 65 and children/pupils of 13a are insured, so XI tač. a and the over-65 category barely have a scope; that is at most a near-dead rule, not a collision. The Odluka's preamble cites only 30/97 and 7/02.

#### Naredba (MH-126 list)
- čl. 6 st. 3 (1/26): cantonal ministry may set another insurance share than 85 % where the insured share "odstupa značajno": **dropped**. An express exception inside the same point with an open term, not a collision; applies only from 1.1.2027 (until then čl. 6 as 58/18 worded it: 90 %, no exception), so nothing collides today. Possible competence note (the law, ZZO čl. 35 st. 4, gives the standards to the federal minister; the Naredba lets cantonal ministries change one financing parameter) — not a constitutional competence finding.

### Further pairs considered (sweep)
- ZZO čl. 60 st. 2 (14-month limit, expressly "u slučaju iz člana 58.") vs čl. 58 and čl. 36 t. 4 (work-injury compensation until fitness / final invalidity decision, for the whole sick leave): **candidate** (D.json #3), doubt about deliberate cap.
- ZZO čl. 43 st. 1 ("dok ta spriječenost traje") vs čl. 60 st. 2 (14 months) for ordinary illness: **dropped**, čl. 60 st. 2 is the special rule for long sick leave and st. 3 covers a late pension body.
- ZZO čl. 47 st. 1–2 (at least 80 %, or 100 %, of the base) vs st. 3 (managing board sets the maximum amount paid at the institute's cost): **dropped**. Any finite cap is below 80/100 % of some base, but st. 3 reads as a deliberate qualification of st. 1–2 in the same article, and the actual cap is a board decision not in corpus.
- ZZO čl. 50 st. 2 (appropriate transport approved where health requires) vs Odluka X item 17 (non-urgent ambulance transport not covered): **dropped**, Odluka is a minimum package; ZZO čl. 48 st. 2 already excludes emergency-ambulance transport from travel costs.
- Odluka IX st. 1 item 1 (transport to haemodialysis) vs X item 17: **dropped**, specific item; not necessarily by ambulance vehicle.
- Odluka III st. 4 (persons of ZZO čl. 24 get the family-member scope) vs ZZO čl. 24 (health care in the scope of osiguranici): **dropped**; the family-member scope of health care equals the insured's (III st. 3, only wage compensation differs) and čl. 24 grants only health care.
- Odluka VI st. 4 (Federation/canton secure funds for public-health and preventive-promotive programmes) vs Naredba čl. 6 (hygienic-epidemiological, public-health and, from 2027, health-promotion centres financed 90 %/85 % from compulsory insurance): **dropped**, VI st. 4 is not an exclusive financing rule and the "programmes" and the "djelatnost" standards are not shown to be the same object.
- Pravilnik čl. 37 (medicines whose marketing the federal minister approved) vs ZZO čl. 33 st. 1 (since 7/02: approved by the Government): **dropped**. Pravilnik 31/02 was adopted after 7/02 but kept the old body; "mogu se propisivati" is permissive, and marketing authorisation is probably now a state matter (state law on medicines not in corpus, not cited), so both conditions are stale. Mechanical/lint note.
- Naredba čl. 2a (1/26, cantons may set standards above the minimum) vs čl. 1 st. 2 / ZZO čl. 35 st. 1 (one standard under equal conditions): **dropped**, minimum vs above-minimum is compatible; applies from 2027.
- ZZO čl. 87 st. 2 (unpaid contributor: health care suspended except emergency) vs čl. 32 list: **dropped**, specific rule, emergency exception matches Pravilnik čl. 32 st. 3.

### Mechanical slips / notes for the lint
- ZZO čl. 89 st. 1 "tačka 13." for budget funds (t. 12).
- ZZO čl. 87 st. 6 "stava 8." (no st. 8; probably st. 5).
- ZZO čl. 37 st. 2, 38 st. 1–2, 100 st. 1, 104 st. 1: references to 7/02's own articles ("člana 7. stav 2.", "člana 8.", "člana 15. stav 1. alineje 6, 7. i 8.").
- ZZO čl. 115 st. 1: offence still names the cantonal institute as recipient of registration data although čl. 54 st. 1 (48/11) sends the forms to the Porezna uprava.
- ZZO čl. 59 st. 2 "saglasno članu 46. stav 2." (the base where no wage was earned) looks intended; no slip.
- Pravilnik čl. 37 "federalni ministar zdravstva" vs ZZO čl. 33 st. 1 "Vlada Federacije" (7/02).
- Pravilnik čl. 5 st. 1 alineja 3 and čl. 25, 26 refer to the Odluka o utvrđivanju prioriteta 22/02 and "do donošenja" the basic package (now Odluka 21/09, IX citing 8/05 … 33/08); čl. 35 to Zakon o zdravstvenoj zaštiti čl. 63 st. 3 (29/97, replaced by 46/10).
- Odluka preamble and I st. 1 cite the ZZO as "30/97 i 7/02" only (70/08 was already published); XVII st. 2 names "Odlukom iz stavka 2." within st. 2 itself (already noted in meta).
- Lead outside the cluster's acts: ZZO čl. 84–85 give the cantonal legislature the bases and rates of all čl. 80 contributions, while health contributions from wages are set by the federal Zakon o doprinosima (not in corpus; not read, not cited). Worth ingesting before weighing.

## Cluster E notes (MH-127)

Acts read in full: Brčko Zakon o zdravstvenom osiguranju (19/20, 14/24; all 102 articles); state Pravilnik
(16/17, 17/26; all 14 articles); Zakon o azilu ("ZA"), the articles on definitions, family, data, decisions,
legal remedies, cessation/revocation, cards, rights, duties and bylaws (čl. 1, 2, 13, 14, 17, 41, 43, 51–55, 62,
71, 73, 76–81). I searched the FBiH ZZO, the RS ZOZO and the Brčko ZZO for refugees, asylum, international or
subsidiary protection and foreigners.

### Findings (E.json)

1. candidate, law_vs_bylaw, permission_conflict: Pravilnik čl. 3 tač. a ('pravosnažna') and čl. 6 st. 1 vs ZA
   čl. 78 st. 1 tač. f, st. 4, čl. 51 st. 1, čl. 71 st. 1, čl. 55 st. 3 ('konačna', enforceable at once).
2. candidate, intra_act, duty_conflict: Brčko ZZO čl. 88 tač. 3 (2.000–5.000 KM) vs čl. 90 tač. 2 (500–1.000 KM).
   The same obstruction of the čl. 79 inspection by a natural person, and the ranges do not overlap.
3. rejected: Brčko ZZO čl. 33 st. 1 vs čl. 38 st. 1 and čl. 49 (who pays compensation for an injury at work). Lex
   specialis settles it.

### Leads weighed

#### MH-125, Brčko ZZO
- Injury at work: čl. 33 st. 1 (employer to day 30, then the Fund, at most 12 months) vs čl. 38 st. 1 and čl. 49
  (employer in full until recovery). **rejected** (finding 3): the special rule for injury at work prevails. 14/24
  re-enacted čl. 33 as a later general rule, which does not derogate it.
- čl. 48 st. 1, cases c) and e) (Fund pays from the first day) vs čl. 33 st. 1 (employer to day 30). **dropped**:
  this is an express special rule, and 14/24 amended čl. 33 and čl. 48 together (c and e are its own carve-outs).
  čl. 48 st. 2 (employer pays, Fund refunds in 45 days) fits it. čl. 39 st. 1 (80 % refund for days 1–30 under
  reinsurance) does not collide either.
- Over 65: exempt from co-payment (čl. 82 st. 3) and budget pays the costs above the compulsory level (čl. 81 st. 2
  tač. d). **dropped**: these are different matters (the person's co-payment within compulsory insurance, and who
  funds care beyond it). Both hold at once. The per-capita participation of čl. 82 st. 4 is a power ('može'), and
  the Assembly can honour st. 3 by exempting.

#### MH-415 comment, state Pravilnik vs ZA
1. Preamble cites ZA 'člana 81. stava (4)' (the Council of Ministers' reception-centre bylaw). The Ministry's power
   is čl. 81 st. 6. **dropped, mechanical** (wrong legal basis; not a conflict).
2. 'pravosnažna' (Pravilnik čl. 3 tač. a) vs 'konačna' (ZA čl. 41, 51 st. 1, 55 st. 3, 71 st. 1, 73 st. 1 and 5,
   78). **candidate** (finding 1). On "excludes or just doesn't cover": čl. 3 lists the persons who exercise the
   right 'u skladu s ovim pravilnikom i važećim zakonima u BiH', and the Pravilnik is the only instrument of access
   under čl. 81 st. 6. So I read it as exhaustive, which makes it a conflict. The other reading (the Pravilnik's
   own scope only, a gap) is written into the explanation as the main doubt. Subsidiary protection matches (ZA
   čl. 51 st. 2, čl. 71 st. 2). Extension (ZA čl. 43 st. 5): the person still holds a status 'priznat pravosnažnom
   odlukom' (the original grant) and gets a new card on the konačna extension decision (čl. 71 st. 2). No issue.
3. Pravilnik čl. 7 st. 5 (report to the Ministry on the 10th of each month) vs ZA čl. 79 (closed list of duties)
   and čl. 78 st. 1 tač. f. **dropped**: a duty the law lacks is not a conflict. Both can be honoured, the
   Pravilnik attaches no loss of right to missing a report, and ZA nowhere forbids further duties. Whether
   'način pristupa i ostvarivanja' (čl. 81 st. 6) covers a periodic reporting duty is a legality (ultra vires)
   question, not a DutyConflict/PermissionConflict.
4. Deregistration (Pravilnik čl. 8 st. 2) only on a pravosnažna decision on cessation ('prestanak'). **dropped,
   gap**: revocation ('ukidanje', ZA čl. 53), subsidiary protection lapsing without an extension request (ZA čl. 43
   st. 3, no decision) and a refused extension (čl. 43 st. 6) are not named. The 'pravosnažna' matches ZA čl. 54
   st. 3 (the action suspends).
5. Family members. **dropped**: čl. 13 reunited members (Pravilnik čl. 3 tač. c) become refugees on entry anyway
   (ZA čl. 13 st. 4). Members given 'isti status' under ZA čl. 14 st. 2 fall under tač. a or b. Children born in BiH
   (čl. 14 st. 3) and other family members are insured through the insured person (Pravilnik čl. 6 st. 1, last
   sentence).
6. Data to the country of origin (Pravilnik čl. 10 st. 2 vs ZA čl. 17 st. 1). **dropped**: the bylaw is stricter
   (the Ministry's opinion plus written consent; ZA requires prior consent). Both can be honoured.
7. Asylum seekers (ZA čl. 76) and temporary protection (čl. 62) outside the Pravilnik. **dropped**: out of scope by
   design. ZA čl. 78 and čl. 81 st. 6 concern refugees and subsidiary protection only.

#### MH-126 comment, state Pravilnik
- Internal references: čl. 7 st. 1 'stranca iz člana 2.' (persons are in čl. 3), čl. 7 st. 3 'identifikacionim
  dokumentom iz člana 3.' (documents are in čl. 4), čl. 3 tač. c 'stav (1)' (čl. 3 has unnumbered text), čl. 4
  st. 1–2 'člana 3. stav (1)' (same), čl. 5 st. 2 'ovoga član', čl. 7 st. 5 'iz član 3.'. **mechanical**, no
  collision.
- čl. 6 (Ministry pays a contribution of 5 % of the BiH average gross wage to the RS Fund, the FBiH Zavod, the
  cantonal institutes and the Brčko Fund) vs čl. 9 (Ministry pays 'premije' yearly to the 'zavodi' by residence,
  'u skladu s propisima iz ove oblasti'). **dropped**: read as one payment, the Ministry can pay 5 % yearly by
  residence; read as two, it can pay both. No conduct is ruled out. This is a drafting duplication, probably a
  remnant of the 54/10 Pravilnik. Also čl. 9 st. 1 (premium for every čl. 3 person) vs čl. 8 st. 2 (deregister those
  insured on another basis): compatible conduct, the overlap is redundant. Dropped.

### Task 3: entity / Brčko health insurance laws vs ZA (entity_vs_state)
- **Nothing recorded.** ZA binds no entity or Brčko body on health care. Čl. 78 st. 1 tač. f grants the bare right,
  čl. 78 st. 4 puts access on the state MHRR, čl. 81 st. 6 lets that Ministry regulate the manner, and no clause
  names the entity funds or their laws. The FBiH ZZO (čl. 19, 30), the RS ZOZO (čl. 15, 19 st. 8) and the Brčko ZZO
  (čl. 18, 77) do not mention refugees or subsidiary protection. Their silence is a difference or gap, not a
  collision with a state rule. (RS ZOZO čl. 15 tač. 20 voluntary insurance and Brčko čl. 18 st. 1 tač. 13 / čl. 77
  tač. o, 'druga lica', may in fact accommodate them.)
- What binds the funds is the state **Pravilnik**, not ZA: čl. 6 st. 1 (contributions paid to them), čl. 7 st. 4
  (funds must check other insurance, notify, return the registration), čl. 5 st. 2 (entity rules apply 'u onoj mjeri
  u kojoj ti propisi nisu u suprotnosti sa Zakonom i ovim pravilnikom'), and čl. 12 (entities may give better
  treatment only if citizens get it too). A state ministry's bylaw subordinating entity and Brčko health-insurance
  law is a possible **competence** question. I found no concrete collision in corpus/ with a witness: the Brčko
  contribution base and rates are set by Assembly decisions (čl. 74–76), which are not in corpus, and no entity law
  sets a refugee rate that 5 % would contradict. Not recorded; a lawyer's question.

### Further pairs swept and dropped (Brčko ZZO)
- čl. 45 st. 3–4 (appeal against the Fund's decision on insured status goes to the Odjel za zdravstvo) vs čl. 53
  st. 1–2 (two instances within the Fund, the Fund's second-instance decision final). Dropped: čl. 45 is the special
  rule for status decisions. Doubt noted only.
- čl. 44 st. 1 (rights only with a paid contribution) vs čl. 79 st. 4 (unpaid contribution → care suspended except
  emergency aid). Dropped: specific. čl. 79 st. 4 suspends care to the 'obvezniku doprinosa', literally the payer
  (e.g. the employer), not the insured. A drafting oddity.
- čl. 44 st. 1 vs čl. 45 st. 2 (worker may ask the Fund for status when the employer failed to register). These
  are compatible.
- čl. 83 st. 4 (family doctor first contact 'čak i kada se radi o hitnom slučaju') vs čl. 86 st. 2 (hospital does
  not charge in emergencies) and čl. 30. Dropped: an information duty against a charging rule, with no incompatible
  conduct.
- čl. 3 st. 1 (contributions for čl. 18 persons paid by residence under Brčko rules) vs čl. 18 st. 1 tač. 3 and
  čl. 77 tač. m (persons with only temporary residence in the District). Unclear wording, not a deontic collision.
  Dropped.
- čl. 37 st. 1 (80 %, not below the minimum wage) vs čl. 37 st. 3 (Fund act sets the lowest amount). The Fund must
  respect the law. Dropped.
- čl. 47 st. 1 (employer's general act sets the amount 'u skladu sa ovim zakonom') vs čl. 36–37. Dropped.
- Penal: čl. 92 (1.000–3.000 KM, not submitting registration data) vs čl. 91 tač. 2 (farmer, 300–1.000 KM). The
  ranges meet at 1.000 and the farmer is the special addressee. Dropped. čl. 90 tač. 1 vs čl. 91 tač. 1 overlap
  (500–1.000) and the farmer is special. Dropped. čl. 88 tač. 1 vs čl. 90 tač. 1 are different conduct (wage
  contributions vs own contribution).
- čl. 88 tač. 2 fines not reporting an injury at work 'u propisanom roku', but no article of the law sets that duty
  or deadline (a Fund act may). Noted, not a conflict.

### Mechanical slips (for the linter)
- Pravilnik preamble: ZA 'člana 81. stava (4)' should be st. (6).
- Pravilnik čl. 7 st. 3 'identifikacionim dokumentom iz člana 3.': the documents are in čl. 4. Also čl. 7 st. 1
  'člana 2.', čl. 3 tač. c and čl. 4 st. 1–2 'stav (1)' of an article without numbered paragraphs (the last ones
  already in meta notes / MH-126).
- Brčko ZZO čl. 52 st. 1 'iz člana 35, stav 1 ovog člana' (should be 'ovog zakona'); čl. 46 st. 2 'iz stava 1 ovog
  zakona' (should be 'ovog člana').
- Brčko ZZO čl. 90 tač. 2 cites 'član 79' whole while čl. 88 tač. 3 cites 'član 79, stav1'. Same conduct, used in
  finding 2.
- ZA (already MH-421): čl. 55 st. 4 '41. (6)'; čl. 54 st. 6 'Izuzetno od stava (4)'; čl. 7 and 54 st. 2 '53. (1) a)'.

All 14 quotes in E.json verified: by my own script and by `scripts/check_findings.py`'s `check_quotes`, imported
read-only. No failures.

## Cluster F notes (MH-127): health care laws (zdravstvena zaštita), FBiH and Brčko

Acts read: FBiH Zakon o zdravstvenoj zaštiti (46/10, 75/13; "FZZ"), FBiH Zakon o zdravstvenom osiguranju (30/97 … 61/22; "FZO"),
Brčko Zakon o zdravstvenoj zaštiti (5/23, 7/23, 31/24, 38/26; "BZZ"), Brčko Zakon o zdravstvenom osiguranju (19/20, 14/24; "BZO").
I read scope, definitions and transitional articles first (FZZ čl. 1–3, 233–249; BZZ čl. 1–2, 179–190; FZO and BZO outline and the
articles on coverage, contracts, choice of doctor, solidarity fund). Then I read every MH-125 lead, then the chapters on patients' rights,
governance, licensing, private practice, supervision, death and autopsy, and the penal provisions against the duties they cite.

Result: 2 candidates (both FZZ intra_act), 2 rejected (strong-looking leads), 0 in Brčko.

### MH-125 leads, FBiH Zakon o zdravstvenoj zaštiti

- čl. 55 st. 5 "uslova iz st. 1. i 3.": dropped, mechanical. St. 3 is AKAZ's duty to define the safety standards of st. 1 t. 5, so "st. 1 and 3" reads as "st. 1 with the standards of st. 3". No second norm collides.
- čl. 60 st. 3 opinion before the "rješenje iz stava 2" in case of alineja 1, where st. 2 gives that case to the owner's odluka: dropped, mechanical (should say "odluke"). The opinion duty still has a clear addressee and moment.
- čl. 187 st. 1 "nesreće iz člana 189.": dropped, mechanical (the declaration is in čl. 186 st. 1; čl. 189 is the duty to plan).
- čl. 225 st. 1 t. 24 (fine for not ensuring a minimum work process during a strike, citing čl. 190): dropped. čl. 190 st. 1 bans strikes in emergency, transfusion and public-health institutions; st. 2 leaves the rest to the strike regulations, which set the minimum. The fine refers to a duty set elsewhere; no collision, at most a reference that is incomplete.
- čl. 229 st. 1 t. 5 (cites čl. 163–164 for "one practice, personal work", which is čl. 168 st. 1–2) and t. 9 (cites čl. 174 for the termination ruling, which is in čl. 175 st. 2 / 176): dropped, mechanical. The descriptions of the offences match the duties; only the brackets are off.
- čl. 236 st. 1 bullet 8 "tradicionalne medicine (član 47. stav 3.)" vs čl. 47 st. 3 "alternativne medicine": dropped, mechanical (a deadline list for a rulebook; čl. 46 defines alternative medicine).
- Licence 6 years (čl. 148 st. 1) vs reference-centre title 5 years (čl. 129 st. 2) and university-hospital status 5 years (čl. 104 st. 2): dropped. Three different acts (a worker's licence from the chamber; a title from the federal minister; a status from a public university). No situation is governed by two of them.
- Appeal 15 days (čl. 177 st. 2) vs 8 days (čl. 202 st. 1–2): REJECTED (recorded in F.json). čl. 177 covers the cantonal minister's private-practice rulings, čl. 202 the health inspectors' rulings; no ruling falls under both.
- Federal and cantonal institutes of public health both give opinions on founding/changing/closing institutions (čl. 116 st. 2, 119 st. 3): dropped. čl. 56 st. 2 says "zavod za javno zdravstvo kantona, odnosno Federacije", i.e. the competent one, and both opinions are advisory (an opinion the founder must attach). Two opinions can both be obtained; no conduct is excluded. Possible overlap of competence, not a collision.

### MH-125 leads, Brčko Zakon o zdravstvenoj zaštiti

- Board appointed by the Mayor (čl. 71 st. 8), dismissed by "Osnivač" (čl. 76 st. 1) and by the Government with the Assembly's consent (čl. 76 st. 2): dropped. The founder of a public institution is the District (čl. 54 st. 1); čl. 76 st. 2 names the organ that acts for it in dismissal. Different bodies for appointment and dismissal are asymmetric but do not collide: each act has one competent body. (Not recorded as rejected: it never looked like a conflict on a full reading.)
- čl. 121 st. 7 "evidencije iz stava 5" (kept under st. 6), čl. 117 st. 5 "Izuzetno od odredbe stava 4" (the exception departs from the secrecy duty of st. 1–3; st. 4 is the disciplinary qualification), čl. 122 st. 4 "komisije iz stava 4" (st. 3 since 7/23), čl. 169 st. 5 "Općim aktom iz stava 3" (the general act is in st. 4): all mechanical, confirmed. čl. 117 st. 5 does not make two norms collide: its addressees ("lica iz stavova 1 i 2") make it plainly special to st. 1–2.
- čl. 176 st. 1 t. e fines denying "slobodan izbor zdravstvene ustanove (član 24)"; čl. 24 grants free choice of the family doctor only; no article of BZZ or BZO grants a free choice of institution: dropped. A penal description without a matching duty (a nullum-crimen problem for the misdemeanour court), not a collision of two norms. Mechanical/drafting slip.
- čl. 188a "člana 85 stava 4 tačke d)": čl. 85 st. 4 prints its points c), d), c), d) (no a, b), so "tačka d)" names two points (5 years' experience; under 65). Context (čl. 72 st. 2 t. g, čl. 80 st. 1 t. d, both age limits) points to the second d). Mechanical. Also: čl. 188a and 188b (inserted by 31/24) exempt persons whose mandate runs "u momentu stupanja na snagu ovog zakona"; inside the consolidated law "ovog zakona" literally means the base law (in force 11 November 2011, čl. 190), not the amending act 31/24 that inserted them. Read literally the exemption reaches only mandates running in 2011 (practically none). Drafting slip for the linter; possibly a dead_rule question, not a conflict.
- čl. 187 (until chambers are set up the Department does the chambers' tasks of čl. 165 except t. i): dropped; a transitional allocation, no norm says otherwise.
- Director: no appeal (čl. 79 st. 6) yet the Basic Court (čl. 79 st. 7): REJECTED (recorded in F.json). Exclusion of an administrative appeal and judicial protection are compatible.

### Further pairs considered and dropped

FBiH Zakon o zdravstvenoj zaštiti
- čl. 173 st. 1–4, 6 vs čl. 229 st. 1 t. 8: CANDIDATE (F.json #1). Note the Brčko text (čl. 177 st. 1 t. g "suprotno članu 147") words the offence without the collision.
- čl. 208 st. 2 t. 2 vs čl. 209 st. 1–2: CANDIDATE (F.json #2).
- čl. 138 st. 5 "Izuzetno od odredbe stava 3., lica iz st. 1. i 2. … obavezna su … saopštiti": wrong paragraph in the exception (should depart from st. 1–2). The addressees make it plainly special to st. 1–2; mechanical, no collision.
- čl. 183 st. 2 (director approves supplementary work by concluding "ugovora iz člana 185. stav 3") vs čl. 185 st. 2 (the contract for alineja 2 and 3 is concluded under st. 2, with the other employer): mechanical; the reference should be "st. 2. i 3.".
- čl. 162 st. 1 t. 6 (private practice only if not employed) vs čl. 170 / čl. 183 st. 1 alineja 3: no overlap (a contract with an institution, or supplementary work at someone else's practice, is not running one's own practice while employed); čl. 175 st. 1 t. 5 and 173 st. 2 settle the public-office case expressly.
- čl. 207 st. 1 (burial 24–48 h) vs čl. 211–215 (faculty takes the body for teaching): dropped; čl. 207 st. 2 gives a way to comply with both (sanitary inspector's approval of a later burial).
- čl. 66 st. 3–5 (consent to the director's appointment by the federal / cantonal minister / mayor) for institutions co-founded by Federation and canton: both consents can be obtained; no collision.
- čl. 66 st. 8 and čl. 243 (management knowledge required only once the rulebook and training exist): same rule twice, consistent.
- čl. 237 st. 4 (former clinical institutions get the university-hospital name by law) vs čl. 104 (status granted by a public university for 5 years): transitional rule, plainly special.
- čl. 142 st. 3 / 145 st. 2 (Bologna graduates: no internship, exam at once) vs čl. 145 st. 1: express "izuzetno", settled.
- čl. 12 st. 2 t. 5 (vertical programmes at the expense of the federal solidarity fund) vs st. 4 (federal budget "u dijelu koji se odnosi na obaveze Federacije"): consistent with FZO čl. 13 st. 3 and 82 st. 4–5 (fund from contributions plus an equal amount from the federal budget).

FBiH Zakon o zdravstvenoj zaštiti vs FBiH Zakon o zdravstvenom osiguranju (law_vs_law)
- FZZ čl. 12 st. 2 t. 8–10, 14 (children to 26, pregnant women regardless of insurance, over 65 without insurance, social-assistance recipients) vs FZO čl. 22, 32 (children to 15 / end of schooling to 26; over 65 conditioned on income): dropped; every FZZ point says "u skladu sa propisima o zdravstvenom osiguranju", so FZZ defers to FZO for the insurance right; FZZ čl. 12 is the social-care level, financed also from cantonal budgets (st. 3).
- FZZ čl. 52 (contracts awarded by the federal or cantonal insurance institute via public procurement) vs FZO čl. 37 (cantonal institute contracts; federal institute for solidarity-fund services): consistent.
- FZZ čl. 179 st. 1 (private practitioner's income: contract with the cantonal institute; direct charge only to patients for whom he is not the chosen doctor) vs FZO čl. 37, 40, 64: no collision found.
- FZZ čl. 27–29 (patients' rights; detail left to a special law not in corpus, transitional čl. 247 st. 3): nothing to compare inside the corpus.

Brčko Zakon o zdravstvenoj zaštiti
- čl. 43 st. 1 t. c (patient must follow prescribed therapy) and st. 2 (worker may withdraw further non-emergency care) vs čl. 30 st. 3 (consent may be revoked in writing) and čl. 32 st. 1 (right to refuse treatment, even life-saving): dropped. A reconciling reading is available and natural: a therapy refused or whose consent was revoked is no longer a "propisana terapija" for that patient (and performing it would breach čl. 32 and be fined under čl. 176 st. 1 t. j). Worth a look only if a certifier wants a weak candidate.
- čl. 31 st. 3 (minor over 15 consents alone to treatment of an infectious disease or addiction, "i bez pristanka lica iz stava 1") vs čl. 32 st. 2 (legal representative may refuse proposed treatment of a minor): dropped; čl. 31 st. 3 is plainly special (age, disease, express dispensation of the representative).
- čl. 37 st. 2 (no disclosure without written consent "osim kada je na to obavezan posebnim zakonom") vs čl. 37 st. 5 (must disclose to an adult family member to avert their health risk) and čl. 117 st. 1 (professional secrecy, exception only on request of a competent authority, st. 5): dropped; st. 5 is plainly special inside the same article and is followed by čl. 117 read as general. A certifier might note that the express exception of st. 2 names only "posebni zakon".
- čl. 26 st. 5 (citizen must submit to measures against infectious diseases) vs čl. 32 st. 1 (right to refuse treatment, exception only for the mentally ill): dropped; čl. 26 st. 5 is special (measures of the infectious-diseases regulation) and čl. 29 already excepts conduct endangering others.
- čl. 34 (emergency treatment without consent) vs čl. 31 st. 1 / čl. 176 st. 1 t. i (fine for treatment without the representative's consent): dropped; čl. 34 is plainly special for emergencies.
- čl. 154 st. 1 (burial 24–48 h) vs čl. 155 (body handed to a faculty): dropped; st. 2 (ruling of the sanitary inspector or judge) gives a way to comply with both.
- čl. 59 st. 5 (commission appointed by the Mayor establishes fulfilment of conditions) vs čl. 62 st. 3 (Head of Department issues the ruling): consistent (finding vs ruling).
- čl. 64 st. 3 (Assembly decides abolition of public institutions) vs čl. 66 st. 4 (Head of Department decides cessation of work when conditions are not met): different acts (ukidanje vs prestanak rada); no collision.
- čl. 83 st. 1 t. d ("danom saznanja" the mandate ends) vs st. 3 (board must first hear the director for 8 days) and st. 4 (Government consent): odd timing (the mandate ends before the procedure), not a duty conflict.
- čl. 146 st. 3 (patient pays the lab diagnostics a private practice arranges) vs BZO čl. 17 st. 1, 21, 27 (Fund covers insured care at contracted providers, private practices included): dropped. BZZ (2011) is both later and more special than the BZO provisions (2002, consolidated 19/20), so it would prevail; and čl. 146 probably concerns non-contracted practice. Possible law_vs_law only if a certifier reads BZZ čl. 8 st. 4 / 21 st. 1 as deferring to BZO.
- čl. 98 st. 3 (first contact through the family-medicine team) and BZO čl. 83 st. 4 ("čak i kada se radi o hitnom slučaju") vs BZZ čl. 50 and BZO čl. 86 st. 2 (emergencies at hospital without referral): BZO čl. 83 st. 4 is an information duty of the Fund, not a bar; no collision.
- BZO čl. 79 st. 4 (care suspended, except emergency, to a contributor who has not paid) vs BZZ čl. 8 st. 2, 5 (groups of special importance; care not covered by insurance paid from the budget): dropped; the budget clause covers the gap.

### Mechanical slips and defects not lint-listed (for the linter / later sessions)

- FZZ čl. 138 st. 5 "Izuzetno od odredbe stava 3." (should depart from st. 1–2); same pattern in BZZ čl. 117 st. 5 ("stava 4").
- FZZ čl. 183 st. 2 cites "člana 185. stav 3." for all supplementary-work contracts (st. 2 governs alineja 2–3).
- FZZ čl. 64 st. 3 (board of institutions owned jointly by cantons and the Federation) gives the composition but no total number, unlike st. 2, 4, 5.
- FZZ čl. 12 st. 7–8: one sentence split across two paragraphs by the text layer ("(u daljnjem tekstu:" / "Parlament Federacije BiH), u roku od 15 dana …"); paragraph numbering after st. 6 is off by one in the corpus.
- FZZ čl. 248 st. 1: the list item 12 is split across paragraphs 1–2 and items 13–14 are separate paragraphs (text-layer split); the article also seems to say the 29/97 law ceases "izuzev propisa iz člana 236. stav 5." and then lists rulebooks.
- BZZ čl. 85 st. 4 points lettered c), d), c), d); čl. 188a cites "tačke d)" of it (ambiguous; see above).
- BZZ čl. 188a/188b "u momentu stupanja na snagu ovog zakona" inside the base law (see above).
- BZZ čl. 126 st. 3–4: "Pored uslova iz stava 3" (a licence) applied to zdravstveni saradnici, who get no licence under čl. 119 st. 2 / 123 st. 1. Read literally, the specialisation of a saradnik can never be approved (possible dead_rule, or st. 3 read as for workers only).
- BZZ čl. 85 st. 1: every public institution's director has two deputies, heads of secondary and of primary care; for a public institution with one level only (e.g. a public pharmacy, čl. 54 st. 5) one of them cannot exist (possible impossible_duty; in practice the District has one public institution covering both levels).
- BZZ čl. 176 st. 1 t. e cites čl. 24 for "slobodan izbor zdravstvene ustanove" (čl. 24 is the family doctor).

### Quotes

All 11 quotes in F.json verified mechanically (F-scripts/verify.py: article and paragraph from articles.jsonl, pieces joined by ' … ' in order, whitespace-normalised). None failed.

## Cluster G notes (MH-127): RS Zakon o zdravstvenoj zaštiti (ZZZ, 57/22, 62/25, 59/26) internally and against the RS Zakon o obaveznom zdravstvenom osiguranju (ZZO, 93/22, 132/22, 67/26)

Read first: ZZZ čl. 1, 15, 16, 17, 219–229 and the 62/25 / 59/26 edit list (scripts/corpus/amendments/rs-zakon-o-zdravstvenoj-zastiti.json); ZZO čl. 1, 3, 12. Both acts send unregulated questions to each other (ZZZ čl. 15, ZZO čl. 12). Then the leads, then patients' rights and consent (čl. 33–55), levels and institutions (56–104), network and licensing (105–112), organs and dismissal (113–118), work (126–137), specialisation (138–147a), referral, emergency, death (151–187), quality and certification (190–203), supervision and penalties (211–218), and ZZO čl. 28–47, 50–51, 57, 74, 98.

Candidates in G.json: 3, plus 1 rejected. Every quote checked by G-scripts/verify.py (pieces in order, whitespace-normalised, point checked): all OK.

### Leads weighed (documentation/leads/mh-125-health.md, RS ZZZ)

- čl. 217 st. 2–3 fine 'st. 1 tačka 12)': **dropped as a finding, but more than mechanical**. 62/25 čl. 66 inserted t. 10 into čl. 217 st. 1, so t. 12 (professional secrecy, čl. 169) became t. 13, and st. 2–3 now fine employees of the Agency, Fund and insurers (500–1,000 KM) and students and pupils (100–500 KM) for t. 12: not recording a patient's self-discharge or not notifying the guardian (čl. 161). That duty lies only on the responsible health worker and the institution (čl. 161 st. 1–3), and čl. 45 st. 3 gives access to medical records only to the responsible health worker. So (a) st. 2–3 can never apply as written: the offence presupposes the čl. 161 duty, which these persons never hold (a possible `dead_rule`, not in the kinds this brief asks for); (b) breaches of secrecy by the persons čl. 169 st. 2 binds lose their misdemeanour fine (only disciplinary liability, čl. 169 st. 3–4, is left). No two norms collide, so no conflict. Worth a `dead_rule` look by a later session.
- čl. 216 st. 1 stale references after 62/25: **mechanical**. t. 20 cites čl. 70 st. 3 (the samples rule is st. 4, and it is only a rulebook power); t. 21 čl. 76 st. 6 (now st. 7); t. 26 čl. 108 st. 13 (the duty to notify changes is st. 14); t. 29 čl. 110 st. 3 (čl. 110 has two paragraphs and the notice of closure is now the court's duty, st. 2, so t. 29 fines a legal person for a duty no provision gives it; same in čl. 215 st. 1 t. 11 'naloži osnivaču … u skladu sa članom 110'). t. 40 and čl. 217 st. 1 t. 14 'bez saglasnosti ministra (član 175. stav 3)': 62/25 replaced čl. 175; st. 3 now appoints the commission, the minister's act is a rješenje (st. 6). čl. 215 st. 1 t. 26 cites čl. 174 for the minister's consent. t. 25 'planovima mreže … (član 108. stav 2)': see candidate 1, it collides with čl. 222.
- čl. 223 st. 5 'rješenje iz člana 108. stav 7': mechanical (the rješenje is st. 8; st. 7 is the commission's record).
- čl. 226 (čl. 108 st. 14, 134 st. 7, 145 st. 7, 178 st. 11, 144 st. 9, 120 st. 3, 111 st. 3, 157 st. 13) and čl. 226a (čl. 134 st. 7, 175 st. 11, 198 st. 5): mechanical. Also čl. 226a st. 1 t. 22 cites čl. 198 st. 5 for the adverse-event reporting system (čl. 197 st. 5) and t. 23 cites the same paragraph again; čl. 226a st. 1 t. 17 'postupku' (case slip).
- čl. 218 t. 1–2 swap čl. 53 st. 2 and 3: mechanical (each point describes its conduct in words).
- čl. 226 vs čl. 226a different deadlines for the same rulebooks: **rejected** (in G.json): adopting within the shorter period honours both; on the likelier reading čl. 226's one-year periods (from 57/22, June 2022) ended before čl. 226a (62/25) was inserted.
- 'Rijetke bolesti' definition removed (čl. 16 t. 22 by 62/25) while used in čl. 28, 35, 79: **dropped**. No collision and no `definition_defect` (there is no longer any definition to fail); the status is fixed by the Centre's finding (čl. 79 st. 3, appeal st. 4–6; ZZO čl. 50 t. 5 relies on the same status). A drafting gap.
- 'Plan mreže' surviving in čl. 29 t. 5, 30 st. 4 t. 2, 78 st. 9, 89 st. 1, 216 t. 25: terminology, **dropped**, except čl. 216 t. 25, which now fines conduct čl. 222 and the amended čl. 108 st. 2 allow (**candidate 1**). čl. 29/30 (local self-government 'utvrđuje' / Odbor 'predlaže' the plan) agree in substance with čl. 106 st. 1 (assembly decides on the Odbor's proposal).
- čl. 113 st. 6 (bar on convicted persons only for the Republic's appointments, st. 2 and 4) vs čl. 114 st. 3 t. 3 and čl. 116 st. 2 t. 3 (dismissal in all public institutions): **dropped**. No situation where conduct honours one and breaks the other: the dismissal grounds cover only a conviction 'u toku trajanja mandata', the appointment bar only an earlier conviction. Local appointments simply have no statutory bar in the ZZZ (gap; the Zakon o sistemu javnih službi, which čl. 113 st. 3 and 5 cite, is not in corpus/).
- Cause of death and mortuaries: čl. 180 st. 1 (69, 76, 77, 78, 85, 86, 89) vs čl. 184 st. 1 (66, 76, 77, 78, 86, 89): **dropped**. Different questions (who determines the cause; from which institutions the body is collected after 12 hours and who keeps a mortuary). A death in a dom za zdravstvenu njegu (čl. 66) is certified by the local doctor (čl. 180 st. 2) and the body is collected from the home; a death in a dom zdravlja is certified by its doctor and no mortuary duty applies. No collision.
- Autopsy payer čl. 183 st. 3 t. 1 vs t. 2: **candidate 3** (in-hospital death of undetermined cause is both case 2 and case 5 of st. 2). The case 1 / case 6 overlap (suspected crime vs prosecutor's order: ministry vs local self-government) is described inside it, not proposed alone, because the criminal procedure law's cost rules (not in corpus/) may settle it.
- Child of 14 consenting alone (čl. 42 st. 10) vs doctor informing parents (čl. 45 st. 9): **dropped**. Different actions (consent to treatment vs disclosure of information); čl. 45 st. 9 itself says 'i pored zahtjeva djeteta starijeg od 14 godina'. Both can be honoured.

### Other pairs considered and dropped

- čl. 58 st. 6 vs čl. 224 st. 1–2: **candidate 2** (from 1 January 2031).
- čl. 45 st. 8 ('može biti oslobođeno samo na osnovu pismenog pristanka … ili na osnovu odluke suda') vs čl. 45 st. 5 (disclosure on a decision of the court **or prosecutor**, or where a special law obliges), čl. 169 st. 5 (no secrecy toward court, prosecutor, health inspector), čl. 41 st. 9, 45 st. 7, 45 st. 9, 48 st. 6, 48 st. 8, 170: dropped, each is a specific exception the general 'samo' clause yields to (lex specialis within the same article or act); a drafting slip in st. 8. If a certify session disagrees, the strongest pair is st. 8 vs st. 5 / čl. 169 st. 5 for a prosecutor's order.
- čl. 42 st. 1 (no service without consent) vs čl. 44 st. 1, 3, 5 (emergency care and extension of an operation without consent): settled, express exceptions and specialis.
- čl. 54 st. 6 (worker may stop care after a warning) vs st. 7 (not for mentally ill or infectious patients): settled, st. 7 is special.
- čl. 134 st. 2 (integrated pharmacy graduates do no internship) vs st. 3 (pharmacy graduates without six months' practice do six months): settled, st. 3 is special. Gap: graduates of a first-cycle academic (not strukovni) study with fewer than 240 ECTS fall under neither st. 1 nor st. 2.
- čl. 147a st. 6 (institutions must meet the additional-education condition within one year of 62/25) vs čl. 226a st. 2 t. 2 (the Programme may be adopted within two years): not impossible (the faculty organises the education and assesses equivalents, st. 2–3); dropped.
- čl. 144 st. 4 (minister sets the cost of recognising a diploma by rješenje) vs st. 5 (cost = average net wage): the minister can set the statutory amount; dropped. Mechanical: čl. 144 numbers its last paragraph '(12)' after '(10)' (no st. 11), while čl. 226 st. 2 t. 3 cites st. 9 and čl. 226a st. 1 t. 13 st. 12.
- čl. 145: st. 6 'Komisija iz stava 2' and st. 7–8 'iz stava 3' (the commission is st. 5): mechanical.
- čl. 203 st. 11 'Registar iz člana 10. ovog člana' (st. 10); st. 12 'donosi donosi' (repeated word; lint may have it).
- čl. 223 st. 4 (certification completed within three years) vs čl. 202 st. 11 t. 2 (an institution not yet reached by the Agency's plan may work uncertified): the duty depends on the Agency; no conflict between norms (possible `impossible_duty` for an institution the plan reaches late; not pursued).
- čl. 23 st. 3 (ministerial commissions unpaid) vs paid commissions of čl. 108 st. 6, 144 st. 3, 146 st. 7, 171 st. 7, 214 st. 5: specific commissions, settled.
- čl. 52 st. 11 (no clinical research in private institutions) vs st. 9 (right to take part in drug trials under the drugs law): the drugs law (state level) is not in this cluster; noted only.
- ZZZ čl. 151 st. 3 (primary-level psychiatrist, physiatrist, urgent medicine specialist, dentist may refer to secondary/tertiary level) vs ZZO čl. 32 st. 1 and 35 st. 1 (insured access to specialist and hospital care on the registered team's proposal, or the emergency doctor's or a secondary specialist's): no collision of conduct; the referral is allowed, insurance cover depends on ZZO. Divergence, not a conflict (cf. the MH-126 lead on the Pravilnik o postupku ostvarivanja prava čl. 19 st. 3).
- ZZZ čl. 76 st. 7 (life-threatened patient admitted without referral) vs ZZO čl. 35 st. 1: admission duty vs cover; ZZO čl. 46 st. 3 and 51 st. 1 t. 2 pay emergency care; dropped.
- ZZZ čl. 45 st. 3, 5 (access to and disclosure of records) vs ZZO čl. 47 st. 1–2 (Fund controllers' direct insight into medical documentation): settled by čl. 45 st. 5 'osim kada je na to obavezan posebnim zakonom'.
- ZZZ čl. 209 st. 2 (Fund contracts with private institutions in five cases) vs ZZO čl. 46 st. 1 (contracts 'prema mreži'): 'prema mreži' is not an exclusive 'samo'; ZZO čl. 32 st. 3 and ZZZ čl. 209 st. 2 t. 2 defer to each other; dropped. ZZZ čl. 209 st. 3 and ZZO čl. 45 st. 3 are identical (30 November, since 62/25).
- ZZZ čl. 34 st. 4–6 vs ZZO čl. 30 st. 3–5 (prevention programmes): same dates and bodies; consistent.
- ZZZ čl. 57 st. 2 t. 9 (primary level includes non-emergency patient transport) vs ZZO čl. 36 st. 4 ('Sanitetski prevoz se obezbjeđuje na sekundarnom i tercijarnom nivou'): allocation clauses, not exclusive duties (ZZO čl. 36 st. 2 itself puts 'druge vrste prevoza' on the primary level); dropped. The ZZO-internal tension st. 2 vs st. 4 belongs to the ZZO cluster.
- ZZZ čl. 168 st. 7 (Fund's board adopts the IZIS technical rulebook, no ministerial consent) vs ZZO čl. 98 st. 11 (Fund's board adopts IZIS standards with the information-society ministry's opinion and the minister's consent): different objects (technological and functional requirements vs methodology, standards, integration); dropped.
- ZZZ čl. 58 st. 6 vs ZZO čl. 31 st. 1 (diagnostics on the proposal of the family medicine **specialist** with whom the person is registered): a person registered in a team led by a non-specialist has no such specialist; divergence in cover, no collision of conduct; noted.
- ZZZ čl. 131 st. 5 (health workers may work full time up to 68) is a candidate pair against the RS Zakon o radu (termination by age), which is in corpus/ but outside this cluster.

### Mechanical slips noticed (beyond the leads)

- čl. 216 st. 1 t. 29 and čl. 215 st. 1 t. 11 (closure notice: since 62/25 only the court's duty, čl. 110 st. 2).
- čl. 216 st. 1 t. 40, čl. 217 st. 1 t. 14, čl. 215 st. 1 t. 26: 'saglasnost ministra' for complementary medicine, cited to čl. 175 st. 3 / čl. 174, after 62/25 replaced čl. 175.
- čl. 145 st. 6–8, čl. 144 paragraph numbering '(12)', čl. 203 st. 11 'člana 10.', čl. 203 st. 12 'donosi donosi', čl. 226a st. 1 t. 22 (čl. 198 for čl. 197).
- čl. 227 still applies bylaws of the repealed 106/09 'do donošenja podzakonskih akata iz čl. 226. i 226a.' — fine; čl. 227a and 223a (59/26) count 30 days from 59/26.
