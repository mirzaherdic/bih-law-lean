# Norm conventions: misdemeanour law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Misdemeanour law (MH-939, the FBiH Zakon o prekršajima) uses these addressees: `body that lays down misdemeanours (organ ovlašten za
  donošenje propisa o prekršajima)`, `court (sud)` (the municipal court, čl. 3), `second-instance court (drugostepeni sud)` (the cantonal
  court), `authorized body (ovlašteni organ)` (police, inspection or another body with public powers), `court or authorized body (…)`,
  `defendant (okrivljeni)`, `punished person (kažnjenik)`, `injured party (oštećeni)`, `appellant (žalitelj)`, `applicant for
  proceedings`, `party to the proceedings (defendant or authorized body)`, `person punished without justification (neopravdano kažnjena
  osoba)`, `this Law` for definitions, grounds and consequences.
- **Limits on fines are norms for the body that lays them down, not for the offender.** One norm per kind of offender, named in `action`:
  a lowest fine is a `prohibition` with `fine_min_km`, a highest fine a `permission` with `fine_max_km`; the condition says whether a law
  or a decree or decision lays the misdemeanour down. A fine that is only a condition (reprimand, discontinuance, limitation, panel of
  the court) has the same keys (`fine_max_km`, or `fine_over_km` for 'more than') on the court's norm: read `addressee` and `action`
  before comparing amounts.
- Other value keys: `limitation_years`, `ban_min_days`, `ban_min_months`, `ban_max_months`, `ban_max_years`, `detention_days_max`,
  `discount_percent`, `hours_min`, `hours_max`, `hours_per_day_max`, `age_min`, `age_under`, `copies_min`.
- State misdemeanour law (MH-1475, `state/zakon-o-prekrsajima`): the same addressees and value keys. Here `court (sud)` is a court of the
  Federation, Republika Srpska or Brčko District (čl. 3 st. 1 tač. e, čl. 9), not a municipal court alone, and `body that lays down
  misdemeanours` is the BiH legislature or the Council of Ministers (čl. 4). New keys: `limitation_years_max` (the longest limitation period a
  law may set, čl. 22 st. 2; on the legislature's norm, not on a prosecution) and `deadline_working_days_abroad` (delivery by post outside
  BiH, čl. 29 st. 3, next to `deadline_working_days` for delivery in BiH).
- Cantonal public order laws (MH-1646, the Zakon o javnom redu i miru of USK, ZDK and TK). **Each listed conduct is a `prohibition` that carries its fine**: the norm on
  the list (USK čl. 7 st. 1, ZDK and TK čl. 3 st. 1) opens `action` with `(item N)`, has the fine of the penal article in `values` and names that provision in `refs`
  (the quote holds the conduct only). An item with separate kinds of conduct (refusing an order, obstructing an official) has one norm each. The offender's penal article
  has one norm per range, naming its items; articles that fine a legal person and its responsible person for listed items (USK čl. 13, TK čl. 10, ZDK čl. 9) one norm per
  item and kind of offender, the conduct repeated in `action`.
  Addressees: `any person`, `parent, adoptive parent or guardian (…)`, `organizer of the event (priređivač)`, `police directorate (policijska uprava)`, `police officer
  (policijski službenik)`, `shop owner (imalac radnje)`, `person entrusted with running the shop (…)`, `responsible person in the legal person (…)`, `mayor of the
  municipality …`, `court (sud)`. A protective measure 'može se izreći' is a `permission` for the court with the condition 'the text names no actor (passive)'.
  'In a public place' is a condition, `in a public place (na javnom mjestu)`: an item without the words has none.
  Value keys: `fine_min_km`, `fine_max_km`, `fine_km` (a fixed fine), `deadline_days_before` and `deadline_hours_before` (before the event), `start_hour` / `end_hour`
  (ZDK item 26 prints 24), `age_under`, `age_from`, `age_years_max`, `ban_min_months`, `ban_max_months`, `ban_max_years`, `period_years`, `days_after_publication`.
  Citing: TK čl. 2 prints its three terms as paragraphs '1.' to '3.': all on `čl. 2`, `(item N)` in `action`. USK čl. 8 st. 5 letters its items a), b), a), b): on the paragraph.
- Cantonal public order laws that fine the conduct in the list itself (MH-1672, the Zakon o prekršajima protiv javnog reda i mira of Kanton Sarajevo and Bosansko-podrinjski kanton): as MH-1646, but the
  fine stands in the opening words of the paragraph that lists the conduct, so one norm carries both, its quote is the item's words, and there is no norm on a range alone. Legal persons (KS čl. 9, BPK čl. 8):
  one norm per item and kind of offender. KS cites items as `tač.`; the Cyrillic items of BPK have no such form: on the paragraph, `(item a)` to `(item k)` for а, б, ц, д, е, ф, г, х, и, ј, к.
  BPK čl. 9 prints its first paragraph '1.' among '(2)' to '(5)': `čl. 9`. New value: `deadline_hours` with `deadline_from`.
- Public order laws of Županija Posavska and Županija Zapadnohercegovačka (MH-1667): the conventions of MH-1646, with these differences. The list of conducts is itself the penal article, so each item norm has its
  own unit (ŽP `čl. 8 st. 3 tač. a`, ŽZH `čl. 10 tač. h`), carries the fine of the list's opening words and needs no norm per range; the quote holds the conduct only. ŽP items `lj)` have no `tač.` form: on
  the paragraph, `(item lj)` in `action`. ŽZH čl. 9 to 13 number no paragraph, though the law cites them as 'stavka (1)': `refs` name them without `st.`. Articles that fine legal persons (ŽP čl. 9, ŽZH čl. 14 to 18)
  have one norm per item and kind of offender, ŽZH also for `person carrying on an independent business activity (osoba koja obavlja samostalnu poslovnu djelatnost)`. ŽP čl. 8 st. 5 prints its range without a currency
  ('od 300,00 do 900,00'); it is read as KM, as in the other paragraphs.
- Public order laws of Srednjobosanski kanton, Kanton 10 and Hercegovačko-neretvanski kanton (MH-1678): the conventions of MH-1646 and MH-1667, with these differences. SBK čl. 8 mixes items `ć)`, `č)`, `dž)`, `lj)` … with plain
  letters, so all are on `čl. 8`, `(item ć)` in `action`; the fine is that of čl. 9, named in `refs`, and čl. 9 has one norm per range. HNK čl. 5 and K10 čl. 4 to 35 are themselves the penal provisions: no norm per range. K10 čl. 2 items
  `aa)` to `ff)` are on `čl. 2 st. 1`; its čl. 35 prints two paragraphs (2), the second is on `čl. 35`. K10 aggravated forms ('u sastavu grupe', a mask, the reason or the victim) are one norm per paragraph, the alternatives in one
  condition. K10 fines a legal person and a person carrying on an independent business activity in the same sentence: one norm each.
  Misprinted amounts: a reading is in `values` only when the gazette's digits allow one, and `conditions` quotes the print (K10 čl. 11 st. 2, čl. 13 st. 2, the 30 days of čl. 42 st. 2); K10 čl. 6 st. 2 has `fine_max_km` alone. Other
  keys: `period_hours_max` (K10 čl. 39, seizure of sound equipment), `period_days_max` (HNK čl. 8 st. 8, closing of premises), `period_days_min` (K10 čl. 42 and 44, keeping recordings).
- Cantonal laws on public gatherings and public events (MH-1998: USK Zakon o slobodi mirnog okupljanja and Zakon o javnim priredbama, ZDK Zakon o mirnom okupljanju and Zakon o javnim priredbama, TK Zakon o javnom okupljanju): the
  conventions of MH-1646, with these differences. Duties stand in their own articles, so **the fine is only on the penal article's norm**, whose `refs` name the duty; the duty's norm has no fine. The penal articles have one norm per item
  and kind of offender (legal person on the item; natural person and responsible person on their own paragraph, `(item N)` in `action`). An item that lists several omissions (USK assembly law čl. 31 st. (1) c) and čl. 32, USK events law
  čl. 21 st. (1) d), TK čl. 38 st. (1) g)) has one norm for each, read as alternatives although the gazette joins some with 'i'; an item that only cites an article ('postupi suprotno članu …') has one norm.
  Every list item has its own norm; its paragraph's opening words are carried by the items' norms, and a ban's grounds are the `conditions` of one norm each.
  Addressees: `organizer of the gathering (organizator mirnog okupljanja)`, `leader of the gathering (voditelj)`, `steward (redar)`, `participant of the gathering (…)`, `observer (posmatrač)`, `media representative (predstavnik medija)`,
  `organizer of the event (organizator javne priredbe)`, `manager of the event (rukovodilac javne priredbe)`, `participant of the event (…)`, `person moving towards the place of the gathering`. USK 'nadležni organ' (assembly law čl. 2 d) is
  `police directorate (policijska uprava)`; ZDK and TK have `police station (policijska stanica)`. 'Može se ograničiti' is a `competence` of that body with the condition 'the text names no actor (passive)'; TK čl. 17 names no actor, čl. 18 does.
  Values: `deadline_days_before` and `deadline_hours_before` (before the gathering), `deadline_hours` with `deadline_from`, `deadline_hours_min` (the shortest period the police may set), `start_hour` / `end_hour` (TK čl. 13a), `distance_m`.
  Misprinted references: `refs` name the article that holds the duty and the one printed (USK assembly law čl. 31 st. (1) c): čl. 20, printed čl. 19 st. (1); USK events law čl. 21 st. (1) d): čl. 11 st. 1, printed st. (2)); USK events law
  čl. 12 st. (2) prints 'stava (2) tačke b)' for st. (1) b). USK assembly law čl. 33 cites čl. 27 alone, also for the symbols of čl. 23 st. (1). ZDK assembly law čl. 12 prints '(1)' twice: the second paragraph is on `čl. 12`. TK čl. 13: the
  unnumbered sentence is on `čl. 13`. USK events law čl. 20 and TK čl. 34 and 37 apply articles to other gatherings: read them with every norm on čl. 6 to 18 (USK) or 16 to 28 (TK).
- Laws on public gatherings and public events of Kanton 10, Srednjobosanski and Zapadnohercegovački kanton (MH-2031: each a Zakon o mirnom okupljanju and a Zakon o javnim priredbama): the conventions of MH-1998, with these differences.
  Who acts, as each law words it: SBK `police station (policijska stanica)`; the K10 and ŽZH assembly laws `competent police unit (nadležna ustrojbena jedinica)`, `competent police body (nadležno policijsko tijelo)`, `police (policija)` and
  `police directorate (policijska uprava)`, all of them the bodies of čl. 2 i); K10 events law `police station (policijska postaja)`, ŽZH events law `police directorate (policijska uprava)`. 'Može se ograničiti' (K10 čl. 7 and 10, ŽZH čl. 8 and 11)
  is a `competence` of the competent police unit, which čl. 10 (ŽZH 11) st. (4) names. The yearly report is owed by the ministry in K10 and ŽZH, by the police station in SBK. 'Policijska uprava može naložiti' is a `competence`, unlike the duty of ZDK.
  Drinks at an event (K10 and ŽZH events laws čl. 15 st. (2), (3)): a `prohibition` for `any person` to sell or distribute them otherwise, with `alcohol_percent_max`; the fine item on both kinds of drinks (čl. 17 st. (1) f) has one norm for each.
  Misprinted references, both named in `refs`: K10 assembly law čl. 11 st. (4) (the term is in st. (2), printed st. 1), čl. 13 st. (3) and 14 st. (1) (contents in čl. 11 st. (3), printed st. 2); ŽZH assembly law čl. 12 st. (3) (term in st. (1), printed
  st. (2)); SBK events law čl. 17 (places in čl. 6, printed čl. 5). Read as printed, with a note in `action`: SBK assembly law čl. 12 st. (2) (items b) and c)), SBK events law čl. 19 st. (1) d) (čl. 12 st. (2), the manager's duties; addressee `legal person`, as
  the paragraph does not say organizer), ŽZH events law čl. 17 st. (1) d) ('policijske postaje'). SBK events law čl. 11 prints '(2)' twice: the third paragraph is on `čl. 11`. SBK fines no breach of čl. 25 of its assembly law: no norm for it.
  The annexed forms (`Prilog`) have no norms; `refs` name them.
- Laws on public gatherings and public events of Kanton Sarajevo, Bosansko-podrinjski, Hercegovačko-neretvanski and Posavski kanton (MH-2032): the conventions of MH-1998, with these differences.
  The body that decides: KS `competent police body (nadležni policijski organ)` (a police directorate, or the Police Administration for an assembly in the area of several, čl. 10 st. (3)); BPK and HNK `police directorate (policijska uprava)`; ŽP
  `police station (policijska stanica)`, with `second-instance commission (drugostupanjsko povjerenstvo)` for appeals. Other new addressees: `police commissioner (policijski komesar)` (BPK), `leader of the gathering (rukovodilac javnog okupljanja)` and
  `authorized official of the police directorate (…)` (HNK), `religious community (vjerska zajednica)` (HNK), `person banned from public appearance` (KS, HNK), `natural person banned from attending public gatherings` (BPK), `foreign natural or legal person`.
  Citing: the items of BPK are Cyrillic, all on the paragraph, `(item a)` to `(item n)` for а, б, ц, д, е, ф, г, х, и, ј, к, л, м, н. HNK numbers no paragraph: `st. P` by position; the items '1.' to '9.' of its čl. 17 and '1.' to '4.' of čl. 18 are
  on the paragraph, `(item 1)`; the items '1)' of čl. 3 st. 2 and čl. 16 are `tač.`.
  A steward's 'ima pravo i dužan je' (KS and BPK čl. 21 st. (5)) is an `obligation` whose `action` opens with `(right and duty)`. Two forms of conduct joined by 'ili' or 'odnosno' (organise or appear) are one norm each in the penal articles. ŽP
  events law čl. 18 st. (1) fines a legal and a natural person alike: one norm each on the item. BPK čl. 30 st. (4) a) applies st. (1) and (3) to natural persons: one norm per item, `(item a; čl. 30 st. (1) item b)`.
  Values: `hours_before` and `hours_after` (the ban on alcohol 'tri sata prije i po završetku', read as three hours before and three hours after: KS čl. 28, BPK čl. 26), `fine_km` (HNK čl. 17 st. 3 to 5).
  Misprints and gaps, each named in the norm's `conditions`: BPK čl. 10 st. (1) f) forbids an assembly 'najmanje 20 metara od' secured buildings, read as nearer than 20 m; BPK čl. 29 cites 'čl. 9 st. (1), (10) i (11)', read as čl. 9 st. (1), 10 and 11; HNK
  čl. 7 st. 2 cites čl. 15 for the ban on weapons of čl. 14; ŽP assembly law čl. 33 cites čl. 22 st. (2) and a st. (3) that does not exist, so no norm fines the symbols of st. (1); ŽP assembly law čl. 28 st. (5) breaks off after 'aktivnost'; ŽP events law
  čl. 19 b) cites čl. 14 st. (3) for st. (4), and čl. 20 c) fines alcoholic drinks that čl. 12 st. (3) does not name. KS čl. 31 and 34 and BPK čl. 25 and 29 apply articles to events and other gatherings: read them with every norm on those articles.
- State customs misdemeanours (MH-2203, `state/zakon-o-carinskim-prekrsajima-bosne-i-hercegovine`): the lists of conduct are the penal provisions, as in MH-1667. Each item of st. 1 is a `prohibition` with the fine of its paragraph for
  `legal person or other person (pravno lice ili drugo lice)`; st. 2 to 4 have one norm each, `commit an act of st. 1 (…)`, for `responsible person in the legal person (…)`, `person carrying on an independent business activity (…)` and
  `natural person (fizičko lice)`, with their own ranges: join them with every item of st. 1. `refs` name the articles of the customs policy law or its implementing decision that the item cites in brackets, as printed. Čl. 25 (dealing in
  the goods) has no amounts: the fine is that of the misdemeanour committed with them. Protective measures are norms for `court (sud)` with the condition 'the text names no actor (passive)': 'bit će oduzeta' an `obligation`, 'može' a
  `permission`. Limitation: `limitation_years` on both čl. 39 (starting proceedings) and čl. 40 st. 2 (absolute); read `action` before comparing.
- Laws on public assembly of Republika Srpska and the Brčko District (MH-2332): the conventions of MH-1998, with these differences. The body that decides is `competent police unit (nadležni organ)` (RS čl. 9 st. 3) and `Police of the Brčko District (…)`. RS čl. 13 and 27
  ('će zabraniti') are an `obligation`, one norm for each ground; RS čl. 21 ('ovlašćena su da') is a `permission`, Brčko čl. 23 ('sprečava odnosno prekida') an `obligation`. Other public gatherings of RS čl. 30 have `organizer of another public gathering (…)`.
  In both laws a paragraph that fines the same items for another kind of offender (RS čl. 31 st. 2 and 32, Brčko čl. 29 st. 2 and 3) has one norm for each item, the conduct repeated.
- Misdemeanour laws of Brčko and Republika Srpska (MH-100, `brcko/zakon-o-prekrsajima-brcko-distrikta-bih`, `rs/zakon-o-prekrsajima-republike-srpske`): the conventions of MH-939 and MH-1475, with these differences. `court (sud)` is the Basic Court in Brčko and
  a basic court in RS (čl. 110), `second-instance court` the Appellate Court and the district court; `body that lays down misdemeanours` is the District's Assembly in Brčko, and in RS the National Assembly, the Government and the city and municipal assemblies
  (čl. 4). RS words its highest fines as a ban ('ne može se propisati … u iznosu većem od', čl. 43 st. 3 and 4); they are still a `permission` with `fine_max_km`, as in the other three laws, so that they compare. A sanction or act 'može se izreći' /
  'izriče se' has the condition 'the text names no actor (passive)'. An item list that gives the cases of one act (grounds for discontinuing, rejecting, reopening) has one norm per item with the item as its condition; one that lists contents or definitions, one
  norm per item in `action`. RS other parties: `applicant for proceedings (podnosilac zahtjeva)`, `guardianship authority (organ starateljstva)`, `person serving documents (dostavljač)`.
  Values: imprisonment for a misdemeanour (RS only) `prison_min_days`, `prison_max_days`, `prison_over_days`; `detention_hours_max` (RS čl. 170, 171) and `deadline_hours` (Brčko čl. 8, bringing before the court); `limitation_multiple` (absolute limitation as a
  multiple of the period); `fine_multiple_max`, `penalty_multiple_max`; `amount_km_per_day` (RS čl. 235, 50 KM for a day of imprisonment). A second, later limit of the same deadline is `deadline_days_max` or `deadline_months_max`, and `deadline_from` names both
  events (RS čl. 131a, 134).
- Bylaws on the misdemeanour record, the form of the request to open proceedings and *ne bis in idem* (MH-2891, state 43/18, 5/10, 66/21 and FBiH 105/14): the addressees of MH-939 and MH-1475. In 43/18 'nadležni organ' (čl. 2 st. 1 b) takes in police, administrative
  bodies, legal persons with public powers and the courts: `court or authorized body (…)`, and `authorized body` alone where the text sets it beside the court. Who gives data: `authority keeping the misdemeanour records`, with `(internal affairs body of the residence)` for
  natural and `(competent registration court)` for legal persons where the text splits them. `Agency (Agencija za identifikacione dokumente)` runs the record. Each item of data to enter (43/18 čl. 4) or to state in the request (5/10 and 105/14 čl. 3) is an `obligation`, worded as the
  norms on čl. 35 st. 1 (FBiH čl. 62 st. 1) of the law, so that they compare. Forms 1 to 8 of 43/18: one norm for the identifying data, one for the content of the record, one for each instruction ('obrazložiti zakonski osnov', the note on deleted sanctions), with `form_number`.
  In 66/21 `authorized official of the organisational unit competent for misdemeanour proceedings (…)` is also the official who submits the notice and who discovered the misdemeanour; `law enforcement section of the regional centre (…)` and its `authorized official` stand beside it.
  Periods without a limit in the text (čl. 5 st. 3) have a condition that says so. 43/18 čl. 9 st. 1: the three years are a `definition` with `deadline_years`, not `limitation_years`.
- Public order laws of Republika Srpska and the Brčko District (MH-2925, `rs/zakon-o-javnom-redu-i-miru`, `brcko/zakon-o-javnom-redu-i-miru-brcko-distrikta-bih`): the conventions of MH-1646 and MH-1667, with these differences. Each article is itself the penal provision:
  one norm per kind of conduct and per kind of offender, the conduct repeated for legal persons, responsible persons and entrepreneurs. **Fine or prison as alternatives** (RS čl. 11, 12, 16, 23, 24, 26 st. 2) are on one norm: `fine_min_km`, `fine_max_km` and `prison_max_days`, with
  'as alternatives' in `action`. RS čl. 31 (group or mask) has one norm for each misdemeanour it doubles: `fine_multiple` 2, the doubled range in `fine_min_km` / `fine_max_km` (computed, a condition says so) and `prison_days` 60, printed 'od 60 dana'. RS čl. 15 st. 1 has one norm
  for each period of the day; its st. 2 to 4 name both in a condition. RS čl. 19 st. 4 fines the responsible person for st. 1, though st. 3 fines the legal person for st. 2: as printed. Brčko čl. 36 fines a legal person for every misdemeanour without a penalty of its own for legal persons
  (all but čl. 15, 24, 35): join it with the norms on the other articles. Brčko čl. 38 st. 2 counts eight days 'od dana kada je planirano prikupljanje': `deadline_days` with `deadline_from` as printed, not `deadline_days_before`. Addressees: `competent police unit (nadležni organ)` (RS),
  `Police of the Brčko District (…)`, `collector of voluntary contributions (…)`, `caterer as an entrepreneur (…)`. Brčko '1)', '2)' of čl. 14 and 34 are `st.`.
