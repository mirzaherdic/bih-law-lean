# Norm conventions: contracts and obligations

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Obligations law (MH-2010, the FBiH Zakon o obligacionim odnosima čl. 16-261) uses these addressees, each with the act's own (ekavian) term in parentheses:
  contracts: `contracting party (ugovorna strana)`, `offeror (ponudilac)`, `offeree (ponuđeni)`, `negotiating party`, `creditor`, `debtor`, `person of limited
  legal capacity (…)`, `agent (zastupnik)` / `principal (zastupani)` (any representation), `proxy (punomoćnik)` / `grantor of the power of attorney (vlastodavac)`,
  `stipulator (ugovarač koristi za trećeg)` / `third-party beneficiary (treći)`; damage: `tortfeasor (štetnik)`, `person liable (odgovorno lice)` (who answers, also without
  having caused the damage), `injured party (oštećenik)`, `holder of the thing (imalac stvari)`, `parents (roditelji)`, `person obliged to supervise`; other sources of
  obligations: `acquirer without a ground (sticalac)`, `agent without mandate (poslovođa bez naloga)`, `person whose business it is (onaj čiji je posao)`,
  `promisor of the reward (obećavalac)`; securities: `issuer (izdavalac hartije od vrednosti)`, `holder of the security (imalac hartije od vrednosti)`, `endorser (indosant)`,
  `assignor (cedent)`; everywhere `court`, `any person`, `interested person (zainteresovano lice)`.
- Bills of exchange and cheques (MH-2066, the FBiH Zakon o mjenici and Zakon o čeku) use these addressees: `drawer (trasant)`, `drawee (trasat)`, `acceptor (akceptant)`, `endorser (indosant)`,
  `holder of the bill (imalac mjenice)` / `holder of the cheque (imalac čeka)` (compare with `holder of the security`), `guarantor by aval (avalista)`, `intervener (intervenijent)`,
  `bill debtor (mjenični obveznik)` (anyone bound by the bill), `issuer of the promissory note (izdavalac vlastite mjenice)`, `applicant for the annulment of a lost bill (predlagač amortizacije)`,
  `protest authority (protestno tijelo)`. An element the bill or cheque 'sadrži' is an `obligation` of the drawer or issuer, one norm for each, as čl. 235 of the Zakon o obligacionim odnosima is read;
  that a document without it is no bill or cheque is a `definition` of the document. 'Zastarijeva za …' is a `definition` with the claim as addressee, the period as `deadline_*` and its start as `deadline_from`.
  The act a right of recourse depends on (presentation, protest, notice) is an `obligation` of the holder although its omission only costs the right (čl. 54): say so in a finding. Where a right may be exercised only in one way
  ('samo preko banke', 'samo radnim danom'), the `permission` keeps the limit in `action`. A period of one or two working days is `deadline_working_days`, 'sutradan' is `deadline_days: 1`.
- Legal effects (MH-2010): what makes a contract concluded, void, voidable, without effect or terminated by law is a `definition` with the contract, offer, term or security as
  addressee; 'odgovara za štetu' is an `obligation` of the person liable, 'ne odgovara' a `definition`; 'može', 'ima pravo' a `permission`; 'ne može', 'nema pravo da
  zahteva' a `prohibition`, as is a right a person cannot rely on; 'samo ako' stays a `permission` with the limit in `conditions`. 'Sud može' is a `competence`, 'sud će' an `obligation` of the court.
- Default rules (MH-2010): most of these rules yield to the contract or to a special law. The words that say so ('ako nije što drugo ugovoreno', 'ako posebnim zakonom nije drukčije
  određeno') are always a condition ('unless …'); compare a special law with such a norm only after reading it. A rule without these words has no such condition.
- Value keys of obligations laws (MH-2010), besides `deadline_*` with `deadline_from`: `age_years_min` / `age_years_below` (an age completed / not yet completed), `deadline_working_days`,
  `multiple` (the earnest money returned twofold), `interval_months`, `count_witnesses`. The end of a right after a period is a `definition` with the period as `deadline_*`.
- Securities market laws (MH-2067, the FBiH Zakon o tržištu vrijednosnih papira čl. 1-131) use, with the act's own term in parentheses: `issuer (izdavatelj)`, `foreign issuer`, `holder of the security (vlasnik
  vrijednosnog papira)` (the owner, where the obligations law has 'imalac'), `Securities Commission of FBiH (Komisija za vrijednosne papire)`, `Securities Registry (Registar vrijednosnih papira)`, `authorised participant
  (ovlašteni sudionik)`, `professional intermediary (profesionalni posrednik)` (also a bank doing securities business), `depositary bank (banka depozitar)`, `depositary (depozitar)`, `custodian bank (banka skrbnik)`, `client
  (klijent)`, `broker, investment manager or investment adviser`, `holder of a qualifying holding`, `pledgee (zalogoprimatelj)`, `holder of the call option (imatelj prava otkupa)`.
- Securities market laws (MH-2067): each mandatory element of a security, a decision on issue, an application or a prospectus is an `obligation` of the issuer on its own item; 'Komisija bliže uređuje' and 'Komisija može' are a `competence`,
  'Komisija će' an `obligation`. A licence or consent given 'pod uvjetom' a), b) … is one norm per item with the condition 'together with the other items …': no item is enough alone. 'X može … samo' is a `prohibition` of the
  rest, or a `permission` with 'only' in `action`. Values: `capital_km_min`, `percent_1` … `percent_4` (thresholds of a qualifying holding), `deadline_days_before`, `waiting_period_days` (a right that arises only after the
  days have passed), `inactivity_months_min`, `retention_years_min`.
- Markets, registry and supervision of securities (MH-2068, čl. 133-272) add: `stock exchange (burza)`, `other regulated public market (drugo uređeno javno tržište)`, both together where the text names both, `member of the Registry (član Registra)`,
  `professional association of authorised participants (strukovna udruga)`, `persons of Article 224 (bound by the rules on inside information)`. What a statute, rules or general acts 'uređuju' in a list is one norm with every item in `action`; each element of a
  report or publication is a norm on its item. The fined conduct is a `prohibition` that opens `action` with '(fined)', the article breached in `refs`; a criminal offence one that opens with 'criminal offence:', with `prison_min_days` / `prison_max_years`.
  Values: `share_1` … `share_6` (fractions of the voting shares, as strings, čl. 248), `percent_above`, `period_days_max`, `inactivity_days_min`, `deadline_days_before`.
- Effects, end and change of obligations (MH-2026, čl. 262-453) adds these addressees: `assignor (ustupilac)` / `assignee (prijemnik)` of a claim and `debtor of the assigned claim`,
  `new debtor (preuzimalac)` / `former debtor`, `surety (jemac)`, `person fulfilling (ispunilac)` (who fulfils another's obligation), `joint and several debtor (solidarni dužnik)` /
  `joint and several creditor (solidarni poverilac)`, `parties` (both sides, where the act names none).
- Limitation (MH-2026): 'zastareva za N godina' is a `definition` with the claim as addressee, the period as `deadline_*` and its start as `deadline_from` (left out where the paragraph names none:
  čl. 361 st. 1 then gives it). One paragraph with two periods (life and other insurance, čl. 380) gives one norm for each. Suspension, interruption and running anew are `definition`s of `limitation (zastarevanje)`.
  A ban on changing limitation by contract is a `prohibition` of the parties, 'sud se ne može obazirati' one of the court.
- Refs (MH-2026): `refs` also names the article a rule points to by its subject ('pravila koja važe za uračunavanje ispunjenja', čl. 343: čl. 312, 313), where only one place of the act fits.
- Single contracts (MH-2027, the FBiH Zakon o obligacionim odnosima čl. 456-685) adds these addressees: sale: `seller (prodavac)`, `buyer (kupac)`, `manufacturer`, `seller or manufacturer (prodavac, odnosno
  proizvođač)`, `contracting party faithful to the contract` ('ugovoru verna strana'); sales order: `agent under a sales order (nalogoprimac)` / `principal under a sales order (nalogodavac)`; loan: `lender (zajmodavac)` /
  `borrower (zajmoprimac)`; lease: `lessor (zakupodavac)` / `lessee (zakupac)`, `acquirer of the leased thing (pribavilac)` / `transferor of the leased thing (prenosilac)`; work: `contractor for work (poslenik)` / `customer (naručilac)`;
  construction: `building contractor (izvođač)` / `customer (naručilac)`, `designer (projektant)`; carriage: `carrier (prevozilac)`, `consignor (pošiljalac)`, `consignee (primalac)`, `passenger (putnik)`, `authorised person (ovlašćeno lice)`
  (who may dispose of the consignment).
- Rules of single contracts (MH-2027): who bears a risk is a `definition` with the risk (or its bearer) as addressee; 'snosi troškove' an `obligation`; 'nije dužan' a `definition`; a right of pledge a `definition`. 'Inače gubi pravo' after a duty is a
  condition of the duty ('otherwise it loses …'), not a norm of its own. What a contract or document must contain, listed in one sentence without items (čl. 544, 655), is one `obligation` of the parties with the list in `action`. A period for ordinary contracts and
  another 'kod ugovora u privredi' give one norm each, the second with the condition `the contract is one in the economy (u privredi)`.
- Value keys (MH-2027): `percent_above` (a change of price counts only above it), `share_min` (a fraction as a string, `1/8`), `count_min` / `count_max` of instalments, `deadline_months_min` (a period not shorter than).
- Services, travel and allotment (MH-2028, the FBiH Zakon o obligacionim odnosima čl. 686-896) adds these addressees: licence: `licensor (davalac licence)` / `licensee (sticalac licence)`; deposit: `depositary (ostavoprimac)` / `depositor (ostavodavac)`,
  `hotel keeper (ugostitelj)` / `guest (gost)`; storage: `warehouse keeper (skladištar)`, `recipient of the goods (primalac robe)`, `holder of the warehouse warrant (imalac skladišnice)`, `holder of the receipt (imalac priznanice)`,
  `holder of the pledge certificate (imalac založnice)`; mandate: `mandatary (nalogoprimac)` / `mandator (nalogodavac)`; commission: `commission agent (komisionar)` / `principal of the commission (komitent)`; `commercial agent (trgovinski zastupnik)`,
  `intermediary (posrednik)` and `forwarder (otpremnik)`, each with `principal (nalogodavac)`; control: `controller of goods (vršilac kontrole)` / `customer of the control (naručilac kontrole)`; travel: `travel organiser (organizator putovanja)` /
  `traveller (putnik)`, `travel intermediary (posrednik)`; allotment: `hotel keeper (ugostitelj)` / `travel agency (turistička agencija)`. The act's 'nalogodavac' and 'posrednik' are different parties in different chapters: compare by chapter, not by word.
- Reading them (MH-2028): 'jemči' and 'garantuje' are an `obligation`; 'odgovara samo za izbor' an `obligation` with the limit in `action`; 'shodno se primenjuju pravila o …' a `definition` with empty `refs` where a whole chapter is meant.
  A notice counted back from a day ('pre isteka tromesečja', 'pre dana kad …') has that day with `counted back` in `deadline_from`; a period of at least N is `deadline_days_min` / `deadline_months_min`. `share_max` is a fraction as a string (`1/2`).
- Insurance, pledge, surety, assignation, bank contracts and settlement (MH-2029, the FBiH Zakon o obligacionim odnosima čl. 898-1109) add these addressees: insurance: `insurer (osiguravač)`, `policyholder (ugovarač osiguranja)` (concludes the contract and pays the
  premium; `policyholder of life insurance (ugovarač osiguranja života)` only in čl. 955 to 957), `insured (osiguranik)` (whose property, liability or life is insured), `beneficiary of the insurance (korisnik osiguranja)`, `injured party (oštećeno lice)`; pledge: `pledgor (zalogodavac)` /
  `pledgee (zalogoprimac)`, also where the act says 'poverilac' or 'založni poverilac'; surety: `surety (jemac)`, `principal debtor (glavni dužnik)`, `surety and payer (jemac platac)`; assignation (uput): `person giving the order (uputilac)`, `person instructed (upućenik)`, `recipient of
  the order (primalac uputa)`, not to be read with the assignment of claims (`assignor`, `assignee`); bank contracts: `bank`, `depositor (deponent)`, `user of the current account`, `user of the safe`, `borrower under the credit contract (korisnik kredita)`, `bank opening the letter of credit
  (akreditivna banka)`, `principal of the letter of credit` / `principal of the guarantee` (both 'nalogodavac'), `beneficiary of the letter of credit`, `beneficiary of the guarantee`.
- Reading them (MH-2029): the opening article of a contract ('Ugovorom o … obavezuje se') gives one `obligation` for each party with the condition that the contract is concluded, a `definition` where it only says what the contract is (čl. 1020, 1035, 1089). 'Osiguravač se oslobađa obaveze', 'nije dužan' and
  'ne odgovara' are `definition`s, as is a clause that is void; 'odgovara samo' an `obligation` with the limit in `action`. 'Inače odgovara za štetu' after a duty of notice stays in the `action` of the duty. Where a last paragraph takes life insurance out of an article (čl. 913, 922), every norm of the article has
  that condition and the paragraph in `refs`. Values: `notice_days` / `notice_months` (otkazni rok), `duration_years_above`, `deadline_days_max` (an agreed period not longer than), `count_min` (yearly premiums paid), `period_years_min`.
