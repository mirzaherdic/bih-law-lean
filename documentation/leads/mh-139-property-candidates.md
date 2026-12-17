# Candidates, property and inheritance sweep (MH-139): leads weighed and pairs dropped

Eight readers swept the property and inheritance acts in `corpus/`: 14 laws and 16 bylaws of FBiH, RS and Brčko District. Each read the scope, definition and transitional articles first. Each then weighed every lead in `mh-137-property.md` and `mh-138-property-bylaws.md` for its acts, and swept the acts itself. The state has no property or inheritance law in `corpus/`, and no state act binds the entity or District bodies in this field, so there is no entity-vs-state pair. FBiH/RS/Brčko differences are not recorded. The coordinator reread every recorded pair against `articles.jsonl` before it entered `findings/findings.json`. Every quote was checked verbatim with the rules of `scripts/check_findings.py`.

One change by the coordinator: the FBiH pair čl. 105 st. 2/3 (cluster A #2) was drafted as a candidate, while its Brčko twin (cluster G #3) was drafted as rejected by specialis. The coordinator follows G's reading. St. 3 (a doubt in a will that charges someone with an obligation) lies strictly inside st. 2 (any doubt about a provision), so both are rejected (BIH-0233, BIH-0250).

The notes below are the readers' records. In them, "#n" means the n-th draft of the cluster:

| Cluster | Acts | Draft | Finding |
|---|---|---|---|
| A | FBiH Zakon o nasljeđivanju (80/14) | #1 | BIH-0215 (candidate) |
|  |  | #2 | BIH-0233 (rejected) |
|  |  | #3 | BIH-0234 (rejected) |
|  |  | #4 | BIH-0235 (rejected) |
|  |  | #5 | BIH-0236 (rejected) |
| B | FBiH Zakon o stvarnim pravima (66/13, 100/13) | #1 | BIH-0216 (candidate) |
|  |  | #2 | BIH-0217 (candidate) |
|  |  | #3 | BIH-0237 (rejected) |
|  |  | #4 | BIH-0238 (rejected) |
|  |  | #5 | BIH-0239 (rejected) |
| C | FBiH and RS Zakon o zemljišnim knjigama with their Pravilnici o postupanju u zemljišnoknjižnim stvarima; RS Zakon o održavanju premjera i katastra zemljišta | #1 | BIH-0218 (candidate) |
|  |  | #2 | BIH-0219 (candidate) |
|  |  | #3 | BIH-0220 (candidate) |
|  |  | #4 | BIH-0240 (rejected) |
|  |  | #5 | BIH-0241 (rejected) |
| D | RS Zakon o nasljeđivanju (1/09 … 82/19), Pravilnik on the register of wills (6/26), Notary Chamber Odluka 35/26, Zakon o vanparničnom postupku | #1 | BIH-0221 (candidate) |
|  |  | #2 | BIH-0242 (rejected) |
|  |  | #3 | BIH-0243 (rejected) |
| E | RS Zakon o stvarnim pravima (124/08 … 21/26), Pravilnik on public tenders (20/12), books of deposited contracts; ZSP vs Zakon o premjeru i katastru RS | #1 | BIH-0222 (candidate) |
|  |  | #2 | BIH-0223 (candidate) |
|  |  | #3 | BIH-0224 (candidate) |
|  |  | #4 | BIH-0244 (rejected) |
|  |  | #5 | BIH-0245 (rejected) |
|  |  | #6 | BIH-0246 (rejected) |
| F | RS Zakon o premjeru i katastru RS (6/12 … 90/23), Zakon o premjeru i katastru nepokretnosti (34/06 …), six cadastre rulebooks | #1 | BIH-0225 (candidate) |
|  |  | #2 | BIH-0226 (candidate) |
|  |  | #3 | BIH-0227 (candidate) |
|  |  | #4 | BIH-0228 (candidate) |
|  |  | #5 | BIH-0229 (candidate) |
|  |  | #6 | BIH-0247 (rejected) |
|  |  | #7 | BIH-0248 (rejected) |
|  |  | #8 | BIH-0249 (rejected) |
| G | Brčko Zakon o nasljeđivanju (36/17), Pravilnik o Registru testamenata, Pravilnik o nagradi notara, Uputstvo | #1 | BIH-0230 (candidate) |
|  |  | #2 | BIH-0231 (candidate) |
|  |  | #3 | BIH-0250 (rejected) |
|  |  | #4 | BIH-0251 (rejected) |
|  |  | #5 | BIH-0252 (rejected) |
| H | Brčko Zakon o vlasništvu i drugim stvarnim pravima (8/24), Zakon o registru zemljišta i prava na zemljištu, Zakon o upisu stvarnih prava (26/04) | #1 | BIH-0232 (candidate) |
|  |  | #2 | BIH-0253 (rejected) |
|  |  | #3 | BIH-0254 (rejected) |
|  |  | #4 | BIH-0255 (rejected) |

## Cluster A notes (MH-139): FBiH Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine (80/14)

I read the whole act (277 articles) in `articles.jsonl`. I started with meta.json, the scope and general articles, and the transitional and final articles.
- meta.json: the act is the 80/14 original, taken from the Government of FBiH's register copy, not a gazette page. The act lists 2002–2026 show no amending act, so there is no amendment pair. It entered into force on the eighth day after publication and has applied three months after that (čl. 277).
- Bylaws: none in corpus/. INDEX.md lists no FBiH act made under this law. The Pravilnik on the Registar testamenata (23/15, čl. 124 st. 2) and the fee Pravilnik (čl. 268) are not ingested, so there is no law_vs_bylaw pair. The FBiH Zakon o notarima (45/02, cited in čl. 265 st. 5 and čl. 266 st. 1) and the Zakon o vanparničnom postupku (čl. 199 st. 2, čl. 269 st. 5) are not in corpus/ either.
- Scope: čl. 1 st. 1 says inheritance law in the Federation is exercised under this act. čl. 1 st. 2 adds the rules for courts, other bodies and authorised persons in inheritance matters. čl. 199 st. 2 makes the non-contentious and civil procedure laws subsidiary for the probate procedure, "ako ovim zakonom nije drukčije određeno".
- Definitions are spread through the act: ostavitelj and nasljednik (čl. 5), vanbračna zajednica (čl. 9 st. 2), nužni and raspoloživi dio (čl. 29), poklon (čl. 32), legat (čl. 106 st. 3), stranka (čl. 203), the authorised persons for an international will (čl. 96 st. 1).
- Transitional articles:
  - čl. 269: the substantive law at the opening of succession applies. The new procedure applies to cases started after the act began to apply, and to older cases where no procedural act was taken (st. 4). Pending cases with acts taken but no first-instance decision finish under the old ZVP (st. 5).
  - čl. 270: the form of wills, and the validity of earlier contracts, are judged under the Zakon o nasljeđivanju 7/80, 15/80, with st. 3 saving earlier notarial deeds.
  - čl. 272: courts keep probate cases where no notary is appointed.
  - čl. 273: running time limits.
  - čl. 275: repeals 7/80; special inheritance rules stay "ukoliko nisu u suprotnosti".
  - čl. 276: repeals ZVP čl. 91–145.
- Dates: none of the pairs below turns on a date. All provisions are of one act and one version.

### Leads weighed (mh-137-property.md, "FBiH Zakon o nasljeđivanju (80/14)")

| Lead | Verdict | Reason |
|---|---|---|
| Void and voidable will: čl. 62 st. 2, čl. 63 st. 1 "ništav(an)" vs čl. 64 st. 1 (legal interest, 1 and 10 years) | rejected (#3) | čl. 64 st. 1 names its object ("iz razloga utvrđenih u čl. 62. i 63.") and sets who may invoke those grounds and until when. It is the special rule for exactly these defects. "ništavan" is a terminology slip for relative nullity. No article lets anyone treat such a will as void outside čl. 64. Same pattern in Brčko čl. 66–68 and RS čl. 64–66 (checked; separate orders). |
| Witness exclusions: čl. 72 st. 2 "preci i usvojitelji" vs čl. 97 st. 2 "preci usvojitelji" | mechanical | A missing "i" in čl. 97 st. 2. The articles govern different forms (written will before witnesses and court will, against the international will). No witness is at once allowed and barred for one will. If an invalid international will is saved as another form (čl. 82 st. 2), that form's own witness rule applies. |
| Procedure: čl. 206 (judge with record-keeper receives renunciations) vs čl. 237 st. 6, čl. 257 st. 1 | dropped | čl. 206 says who in the court records statements. The notary does the court's acts as commissioner (čl. 200 st. 4, čl. 258 st. 1, čl. 262 st. 1). čl. 237 st. 6 requires notarial form for a written statement *submitted* to the court. An oral statement on the record stays allowed (čl. 163 st. 1, čl. 234 st. 3, čl. 237 st. 9). All can be honoured. |
| Procedure: čl. 257 st. 4 (no appeal) vs čl. 212 st. 1 | dropped | čl. 212 st. 1 yields expressly ("ako ovim zakonom nije drukčije određeno"). Settled by an express clause. |
| Procedure: čl. 269 st. 3 (all untouched cases to notaries within 30 days) vs čl. 272 (courts keep cases where no notaries are appointed) | dropped | čl. 269 st. 3 entrusts cases "u skladu sa odredbama člana 261", that is, to notaries seated in the court's area. Where there are none, it has nothing to act on, and čl. 272 is the special rule for that area. No collision. |
| Procedure: čl. 200 st. 2 (single judge) vs st. 3 (the court "will entrust" to a notary) | dropped | St. 2 says who in the court acts when the court acts. The court acts in every case where the act gives the work back to it: čl. 211 st. 3, 257 st. 2, 260 st. 2–4, 266 st. 2, 272. St. 3 is the general duty to entrust. Both can be honoured. |
| čl. 266 st. 2 "130 dana" (also Brčko čl. 270 st. 2) | dropped | The figure is unusual but collides with nothing in the act. The notary law it sits beside is not in corpus/. |
| Heir's claim against the municipality: čl. 160 st. 2 (10 years from handover) vs čl. 171 st. 1 (10 years from death or proclamation) | rejected (#4) | čl. 160 st. 2 is the special rule for an estate taken by the municipality after the notice procedure, with an express saving clause in the same sentence. čl. 171 is the general time bar against a bona fide possessor. Specialis settles it. Doubt: under čl. 7 the municipality may not be a "posjednik" at all. |

### Pairs I found myself

| Pair | Verdict | Reason |
|---|---|---|
| Spouse alone, with both parents dead before the deceased and no descendants of theirs: čl. 12 st. 2 gives the spouse half, čl. 13–14 have no taker, čl. 15 st. 1 bars grandparents when there is a spouse, čl. 21 needs "nema nasljednika" | candidate (#1, gap) | No article names who takes the parents' half. The RS (čl. 14) and Brčko (čl. 15) laws have the missing sentence: the spouse takes all. Doubt: čl. 12 st. 1 may be read as giving the whole estate to whichever of spouse and parents survive. |
| Doubtful will clause: čl. 105 st. 2 (favour the testamentary heir over the statutory heir) vs st. 3 (favour the person charged with an obligation) | candidate (#2); rejected by the coordinator (BIH-0233) | They clash when a statutory heir is charged in favour of a testamentary heir (čl. 106 st. 1, čl. 107 st. 3). Example: a payment of 200 KM, once or monthly. Neither paragraph is clearly special. Doubt: st. 2 may concern only testate against intestate succession. |
| čl. 244 st. 2 (final decision delivered to the land register) vs čl. 268 st. 3 (notary refuses delivery until paid) | rejected (#5) | čl. 244 reaches the notary only through čl. 258 st. 1 and čl. 262 st. 1, and čl. 262 st. 1 yields ("Ako ovim zakonom nije drukčije propisano"). čl. 268 st. 3 is also narrower. |
| čl. 10 st. 3 (no descendants: spouse not in first order) vs čl. 163 st. 5 (all others of the first order renounce: spouse stays in first order) | dropped | The renouncing descendants exist, so čl. 10 st. 3 does not apply on its words. Even if it did, čl. 163 st. 5 is the express special rule. |
| čl. 163 st. 5 first sentence (all heirs of the nearest order renounce: next order called) vs čl. 163 st. 2, čl. 170 (renunciation only in one's own name passes to descendants) | dropped | Descendants who would come by representation "pripadaju" the first order. While they do not renounce, the order is not exhausted. This reading fits čl. 163 st. 2 and 4 and čl. 170. |
| čl. 131 st. 2 (exclusion "u zakonom propisanoj formi" counts as revoking the inheritance contract) vs st. 3 (unilateral revocation only by notarial deed and notice, otherwise no effect) | dropped | Reconcilable. St. 3 can be read as supplying the form that st. 2 refers to. A doubtful pair, not a clear collision. |
| čl. 166 st. 3 and čl. 234 st. 3 (assignment to a co-heir by oral statement at the hearing) vs čl. 176 st. 2 (transfer contract must be notarised) | dropped | The statement in the probate is a unilateral act in the procedure. The transfer contract of čl. 176 (also čl. 270 st. 2) is another legal act. Too doubtful to record. |
| čl. 154 st. 2 (heirs who do not agree to continue maintenance: no compensation) vs st. 3 (heirs unable to take over: compensation) | dropped | St. 3 is the narrower case of inability and decides it (specialis). |
| čl. 214 (no extraordinary remedies) vs čl. 254 (lawsuit on grounds for reopening) | dropped | čl. 254 gives a lawsuit outside the probate, not a remedy within it. |
| čl. 209 (8-day objection to a notary's decision) vs čl. 212 st. 2 with čl. 262 st. 1 (15-day appeal) | dropped | čl. 262 st. 1 yields, and čl. 209 is the special rule for notaries' decisions. |
| čl. 48 st. 2 vs st. 4 (validity of depriving a descendant of the nužni dio) | dropped | St. 2 adds one condition for validity (descendants at the opening of succession). St. 4 adds another (the grounds still exist at death). Both can hold. |
| čl. 73 vs čl. 80 (nullity of dispositions to witnesses; čl. 80 wider for oral wills) | dropped | Both only nullify. Applying the wider rule honours both. |
| čl. 83, čl. 98 ("ovaj zakon" copied from the Uniform Law on the international will) | mechanical | Read literally, they would take the form of joint wills, and the interpretation of the whole act, under the convention rules. In context they mean the provisions on the international will (part C). |
| čl. 96 st. 3 (only "sudija" seals a deposited international will, though st. 2 allows deposit with a notary); čl. 27 st. 5 cites only st. 1–2 | mechanical | Wording; no collision. |
| čl. 269 st. 2, 4, 5: an old case with a first-instance decision and an appeal pending when the act began to apply | dropped | None of the three paragraphs covers it. But the general ZVP rules outside the repealed čl. 91–145 still govern appeals, which is a residual rule, so it is no `gap`. The ZVP is not in corpus/. |
| čl. 270 st. 3 dates (contracts "do dana stupanja na snagu", wills "do dana početka primjene") | dropped | The window between the two dates is left to st. 2 (old law). Judging it needs the Zakon o nasljeđivanju 7/80, which is not in corpus/. |
| FBiH vs RS vs Brčko wording (čl. 14–15 spouse rule, čl. 105, čl. 62–64) | divergence | Separate legal orders; cited only as drafting comparison in #1 and #2. |

Not read: the 23/15 Pravilnik on the Register, the notary fee Pravilnik, the FBiH Zakon o notarima, the ZVP, and the Zakon o nasljeđivanju 7/80. None is in corpus/.

## Cluster B notes (MH-139): FBiH Zakon o stvarnim pravima (66/13, 100/13)

Before the leads, I read meta.json and the whole of `articles.jsonl` (čl. 1–374), with `norms.jsonl` for values and the
"reference as printed" conditions.
- Scope (čl. 1): acquisition, use, disposal, protection and end of ownership, other real rights and possession. čl. 1 st. 3
  and many articles yield to other rules ('ako zakonom nije drugačije određeno').
- Definitions: things and immovables (čl. 5–14), co-ownership and joint ownership (čl. 25, 43), condominium (čl. 80–81),
  the real rights in their parts (čl. 139, 186, 198, 226, 241, 276, 298), possession (čl. 315–326).
- Dates: published 28 August 2013, in force on the eighth day (5 September 2013), applied six months later (čl. 374), so
  from 5 March 2014. 100/13 (in force 19 December 2013) replaced čl. 370, 371 and 372 only, moving them from entry into
  force to the start of application. It left čl. 359 and the conversions dated 'danom stupanja na snagu' (čl. 338, 339,
  347 st. 4, 349 st. 1) unchanged. That is the basis of #2.
- Transitional and final (čl. 338–374): conversions of social ownership, unity of land and building, transitional rules for
  condominium (čl. 352–357), temporal rules (čl. 359–362), disposal of public immovables (čl. 363–370), repeals (čl. 371),
  pending proceedings (čl. 372). čl. 352 st. 2 and čl. 371 st. 3 give this law priority over other regulations in a
  collision. That express clause settles pairs with the older Zakon o zemljišnim knjigama (19/03), together with posterior
  (#5).
- No bylaw made under this law is in `corpus/` (mh-138-property-bylaws.md has no FBiH ZSP section), so there is no
  law-vs-bylaw pair. Only one legal order is involved, so no divergences.
- I read the FBiH Zakon o zemljišnim knjigama only where ZSP touches it (čl. 2, 3, 5, 9, 28, 41, 52, 58, 87, 88, 95 and
  meta.json). Its internal leads are cluster C's.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| Pre-emption: čl. 27 st. 3–7 vs čl. 91 st. 3–5 | rejected (#3) | čl. 91 st. 4 imports čl. 27, so the deadlines of čl. 27 st. 7 fill the silence of čl. 91 st. 5. One written offer by registered mail or notary, with all the data, meets both form rules. 'nevaljanim' and 'poništi' name one remedy. Who holds the right: either čl. 91 is the 'drugačije određeno' of čl. 27 st. 2, or both circles get the offer. |
| Servitudes: non-exercise 20 years (čl. 269 st. 1, čl. 260 st. 3) vs 10 years (čl. 274 st. 1 tač. 4) | candidate (#1) | The bare 10 vs 20 years is probably settled by specialis (čl. 274 covers only real servitudes) and is only a sufficient condition. The core is čl. 274 st. 1 tač. 4 against čl. 269 st. 4 (no end while a device stays on the land) and st. 2 (rare exercise). In those cases neither scope contains the other. The doubt is written out: st. 4 may be read as an exception that also defeats čl. 274. |
| čl. 209 st. 1 (prescription 'na način kako je propisano posebnim zakonom') vs čl. 210 (20 years here) | mechanical | No special law on prescription of servitudes is in corpus or named. čl. 210 supplies the conditions, and no second rule collides. čl. 209 st. 2 'prava vlasništva' for the servitude is a slip. |
| Compensation: competent authority (čl. 220) vs court (čl. 205 st. 4, 206 st. 1) and rent level (čl. 238 st. 1) | dropped | 'nadležni organ' includes the court, which sets the compensation in its decision on a necessary passage or necessary lines. čl. 220 fixes no amount. čl. 238 st. 1 yields 'ako nije drugačije određeno ugovorom ili zakonom', and čl. 205 st. 4 (with čl. 206 st. 2) is such a rule. |
| Personal servitudes end at the holder's death (čl. 243) vs inheritable ones (čl. 244 st. 2–3) | dropped | Settled by the express clause of čl. 243 ('ako zakonom nije drugačije određeno'). čl. 272 st. 2–3 repeats both. Whether čl. 244 st. 3 'posljednjeg nasljednika' (last heir) means more than the one generation of čl. 272 st. 2 is a reading question, not a collision. |
| Usufruct ended for missing security: no compensation (čl. 251 st. 2) vs fair compensation (čl. 270 st. 3) | dropped | čl. 251 st. 2 is silent on compensation and does not exclude it. Ending the usufruct with fair compensation honours both. čl. 251 st. 3 and čl. 270 st. 4 duplicate each other. |
| Building right ending: čl. 313 st. 1 (third-party rights end), st. 2 (pledge moves to compensation), st. 3 (pledges remain) | dropped | St. 1 yields expressly ('ako nije drugačije određeno') to st. 2 and st. 3. St. 2 and st. 3 can both be honoured: the pledge attaches to the compensation and stays on the land with the building. Compensation exists only where there is a building (čl. 312 st. 3), which is st. 3's case too. Whether one pledge can sit on two objects is a doubt for a later reader. St. 3's 'ostaju kao služnosti i stvarni tereti', though it names pledges, is wording. |
| Unit owners: improvement by majority (čl. 99 st. 2) vs costs borne by all (čl. 101 st. 1) and the manager's extraordinary tasks only with everyone's consent (čl. 104 st. 4) | rejected (#4) | čl. 101 st. 1 yields expressly. čl. 104 st. 4 limits the manager. The majority can carry out the work itself, and unit owners manage the reserve too (čl. 102 st. 3). |
| Transitional: entry into force (čl. 359 st. 1; conversions čl. 338 st. 1, 339, 347 st. 4) vs application six months later (čl. 372 as amended, čl. 374) | candidate (#2) | 100/13 moved čl. 372 to the start of application and left čl. 359 st. 1 at entry into force. A proceeding begun in the window about an acquisition in the window falls under both. The earlier laws are not in corpus, so the outcome difference is a doubt for a certify session. Low severity, because the window is closed. |
| Harmonisation deadlines čl. 367 st. 3, čl. 370 st. 3, čl. 371 st. 2 | dropped | These are duties of legislators that can all be met. Six months from entry into force is the start of application, and the building-land rules have three months after that. čl. 367 st. 3 names no starting day (mechanical). |
| Wrong references: čl. 100 tač. 1 'člana 95.', čl. 125 st. 5 'stava 3', čl. 131 st. 5 'čl. 127. do 129.', čl. 349 st. 7 'stava 5.', čl. 168 st. 3 'Založni dužnik' | mechanical | For the linter. None changes who must do what in a way that collides with another rule. |

### Pairs found in the sweep

| Pair | Verdict | Reason |
|---|---|---|
| ZSP čl. 58 st. 1, čl. 52 st. 1 (ownership by prescription without registration) vs ZZK čl. 5 st. 1 (rights arise only upon registration) | rejected (#5) | A real collision, settled for ZSP by posterior (ZZK čl. 5 unchanged since 19/03) and by the express clause ZSP čl. 371 st. 3; specialis points the same way. ZSP čl. 52 st. 2 protects good-faith third parties. |
| ZSP čl. 55 st. 2 (good faith at the contract and at the application) vs ZZK čl. 9 st. 2, 4 (the application decides; gross negligence) | dropped | Settled as #5. The two rarely differ, since knowledge at the contract normally lasts to the application. |
| ZSP čl. 191 st. 4 (land-debt letter prevails over the register) vs čl. 55–56 and ZZK čl. 9 st. 1 | dropped | čl. 56 st. 2 yields ('osim ako zakonom nije drugačije određeno'). Against ZZK, the pair is settled as #5. |
| čl. 111 st. 5 (pledge in the registar zaloga presumed known) vs st. 6 (presumption does not hold for sales in the seller's ordinary business) | dropped | 'Navedena presumpcija' literally means st. 6's own presumption, so st. 5's presumption for pledges stands and the outcome is fixed. The only collision needs a non-literal reading, which leaves st. 6 sentence 3 with little effect for pledges. That is a drafting note. Narrow anyway: čl. 111 needs a seller who is not the owner. |
| čl. 360 (three-year periods for brisovna tužba run from entry into force) vs čl. 57 st. 2 (three years from the entry) | dropped | Read literally, every period would have ended in September 2016, even for entries made later. The article's place and heading make it a transitional rule for entries made before the law. |
| čl. 92–93 (contract on mutual relations: certified signatures, otherwise void; changes only with the consent of those affected) vs čl. 353 (written form; a majority contract binds all) | dropped | čl. 352 st. 1 makes the transitional chapter govern until the owners arrange their relations under the permanent rules. čl. 353 is the special, transitional instrument. |
| čl. 216 st. 1–2 (servitude indivisible; abolition on the other parts on request) vs čl. 275 st. 2 (after division it stays only where it was exercised) | dropped | čl. 216 st. 1 yields ('osim ako nije nešto drugo određeno zakonom'), and čl. 275 is narrower (real servitudes only). |
| čl. 265 st. 1, čl. 266 st. 2 (servitude revives) vs čl. 274 st. 1 tač. 2–3 (ends on merger, on perishing) | dropped | Revival is a later event that čl. 274 does not exclude. Unlike #1, the rules never require 'ended' and 'not ended' at the same moment. |
| čl. 168 st. 2 (realisation through the court) vs čl. 169 (out of court for movables) | dropped | Specialis: čl. 169 needs a movable and express written permission, or a commercial claim. |
| čl. 147 st. 4 (void: the creditor sells at will or at a preset price) vs čl. 169 st. 1 (out-of-court realisation by express permission) | dropped | Different things: who sets the terms, as against whether a court is involved. čl. 169 st. 2 prescribes public sale. |
| čl. 345 st. 2 (the building owner acquires the land) vs čl. 346 st. 3 (no unity before revision) | dropped | čl. 346 is the detailed rule, and st. 3 is narrower (land under revision). |
| čl. 62 st. 1 vs st. 2 (good-faith builder over the boundary; the owner objected promptly) | dropped | A builder who goes on after a prompt objection is no longer in good faith, so st. 2 governs. |
| čl. 352 st. 3 (five years to arrange relations) vs čl. 353 st. 5, čl. 355 st. 1 (one year for the contract and the manager) | dropped | Meeting the one-year duties also meets the five-year one. |
| čl. 27 st. 2 read with čl. 80 st. 1–2 (every unit owner is a co-owner of the building) | dropped | Used inside #3. Whether all unit owners have pre-emption over every unit is a policy question. |

### Mechanical slips (for the linter, not findings)

- čl. 61 st. 1 'na može' (for 'ne'); čl. 104 st. 2 'void' (for 'vodi').
- čl. 205 st. 4 'ako su se stranke … nisu'; čl. 141 st. 6 'dio nekretnine koji je manji od jedne petine tražbine'.
- čl. 194 st. 1 names 'imaocu zemljišnog pisma' (holder of the land-debt letter), though a book land debt has no letter (čl. 191 st. 1).
- čl. 65 st. 6 cites 'čl.60. do 65.'.
- čl. 209 st. 2 'prava vlasništva'; čl. 313 st. 3 (see above); čl. 367 st. 3 (no starting day).
- The wrong references of the leads.

### Not read

- The earlier laws repealed by čl. 371 st. 1 are not in corpus. #2 needs them for a witness with different outcomes.

## Cluster C notes (MH-139): FBiH Zakon o zemljišnim knjigama (19/03, 54/04, 61/22) with the FBiH Pravilnik o postupanju u zemljišnoknjižnim stvarima (5/03 … 101/23); RS Zakon o zemljišnim knjigama (67/03 … 119/08) with the RS Pravilnik o postupanju u zemljišnoknjižnim stvarima (105/03, 23/07); RS Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10)

Before the leads, I read the meta.json notes, the scope, definition and transitional articles of all five acts, and the repeal and keep clauses of the RS Zakon o premjeru i katastru RS (6/12 …), čl. 185–201.

- FBiH law. Scope (čl. 1): keeping, maintaining and establishing land registers and entries in them. Definitions in čl. 2. Composition of the register in čl. 15 (main book, collection of deeds, auxiliary registers) and čl. 22 (three auxiliary registers: owners, parcels, diary). Transitional articles čl. 84–95. The law entered into force on the eighth day after 13 May 2003 and applies six months later (čl. 95). 54/04 changed only čl. 84 st. 1 (two years) and čl. 93; 61/22 added čl. 88 st. 3. No transitional rule orders two provisions against each other.
- FBiH rulebook. Made by the Federal Minister of Justice under čl. 27 st. 2 and čl. 34 of the High Representative's law 58/02 (signed 27 December 2002, published 5/03, before 19/03). 58/02 is not in corpus, so every comparison is with 19/03, the law in force. The text is the Croatian version. 6/22 deleted čl. 16 and replaced čl. 13 st. 1 and čl. 25; 10/07 and 101/23 added čl. 41a–41d; 80/11 replaced čl. 21 st. 1.
- RS law. It applies only in part. 6/12 čl. 198 repealed it (in force on 3 February 2012), "osim odredaba … koje se odnose na korišćenje i održavanje evidencija iz člana 189". The Uprava took over the registers from the courts (čl. 190, 193, 199) and applies only those provisions (čl. 191 st. 2). Where the cadastre of real property begins to apply, the land register ends (čl. 187, 192). 6/12 treats establishment, renewal and maintenance as separate tasks (čl. 10 st. 1 tač. v). It defines maintenance as recording changes (čl. 120). So I read the establishment chapter of the RS law (čl. 63–72) as no longer applying. The courts named as keepers no longer keep the registers. 109/05 and 119/08 changed čl. 67 (places of publication, content, 30/60 days).
- RS rulebook. Made under 74/02 (signed 11 September 2003, after 67/03 had entered into force). Its scope is the work of courts' land register offices (čl. 1). The courts have held no registers since the handover under 6/12. Its čl. 16 copies the 60/90 days of 67/03, which 119/08 later cut to 30/60.
- RS Održavanje law. It applies only in part (6/12 čl. 189, 198). 34/06 čl. 51 repealed čl. 6 and 7. 15/10 deleted čl. 22, 27, 28 and 30, replaced čl. 24 and 25 by references to the Zakon o premjeru i katastru nepokretnosti (itself repealed by 6/12 save its čl. 198), and changed the fines to KM.

FBiH/RS differences are not recorded.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| mh-137 FBiH 1: čl. 67 st. 3 tač. 4 and st. 4 vs čl. 71 st. 1 (deadlines for claims at establishment) | candidate (#1) | Take a person known to the court who could have learned of the announcement, but in fact learned only from the čl. 71 notice. The notice typically comes later, because it states the planned entry. čl. 71 counts 60 days from learning; čl. 67 and 68 count from the announcement and then send him to ordinary proceedings. The classes overlap and neither contains the other, so specialis is not clear. The doubts are written out: an objection-stage reading, and a broad reading of "nisu bila u mogućnosti saznati". |
| mh-137 FBiH 2: čl. 40 st. 1 "odbacuje" vs čl. 43 st. 2 "odbijanje" | dropped | čl. 40 is the special rule for a removable defect not removed in time. čl. 43 st. 2 tač. 4 ("neka druga smetnja") is the general rule. The mixed terms elsewhere (čl. 25 st. 3 "odbijanju", čl. 44 and 47 "odbacivanju") are mechanical. |
| mh-137 FBiH 3: deadlines counted from entry into force (čl. 81 st. 2, 84 st. 1, 92) vs application six months later (čl. 95) | dropped | These are duties to prepare (bylaws, handover) that can be met before the law applies, so the two do not collide. A related point, also dropped: čl. 87 st. 3 ("nakon stupanja na snagu … prema pravilima ovog zakona") vs čl. 95. It concerns only requests filed between May and November 2003, and the 58/02 rules then in force are not in corpus. 54/04 extended the čl. 84 deadline after the one-year deadline had run out; that revives a deadline but is not a collision. |
| mh-137 FBiH 4: čl. 41 st. 6 "stavu 4." (st. 5 meant), čl. 5 st. 1 "članu 87." | mechanical | Wrong references. |
| mh-137 RS 1: ZK čl. 29 st. 5 (whole land only) vs čl. 57 st. 1–2 (servitude on a part) | dropped | čl. 29 st. 5 concerns only the building right (pravo korištenja). čl. 57 st. 1 has the part written off first, after which a whole body is encumbered, and st. 2 excepts servitudes. All three can be honoured. The FBiH law has the same text, with the same verdict. |
| mh-137 RS 2: ZK čl. 67 st. 3 tač. 2 (30 days, 119/08) vs čl. 71 st. 1; čl. 51 and 52 print the same rule | dropped; mechanical | These are establishment provisions, which no longer apply after 6/12 čl. 198 (see #4). Before 2012 it was the pair of #1 with 30 days. The duplicate čl. 51/52 is mechanical. |
| mh-137 RS 3: Održavanje čl. 26 st. 1 tač. 4 cites čl. 11 st. 1 (st. 3 meant); tač. 8–16 punish duties that čl. 24 and 25 no longer state since 15/10 | mechanical; dropped | Tač. 4 is a wrong reference. Tač. 8–16 name offences whose duties now stand in another law that 15/10 named (34/06, itself repealed save use and maintenance by 6/12). That is a reference defect, not a collision between two norms. Penal provisions are not "use and maintenance" in any case. Nothing fits `dead_rule`: the conditions of each offence can still hold. |
| mh-138 RS rulebook (read): čl. 16 (60 days, at least 90 more) vs ZK čl. 67 st. 3 tač. 2 (30, at least 60); places of publication | rejected (#4) | They collided only from 26 December 2008 (119/08) to 2 February 2012. The establishment provisions of the law are not "use and maintenance" and ceased under 6/12 čl. 198, and the rulebook's čl. 16 fell with them. The places and contents: publishing in all the places the law names, with the extra contents, honours both. |
| mh-138 RS rulebook: čl. 6 st. 3 (president's approval) vs ZK čl. 27 st. 1 | dropped | On the merits this is the FBiH pair #3. Since 6/12 čl. 190 and 199, though, the registers are held by the Uprava, not by courts. The court president's approval and the "arhiv suda" have no object, so no situation arises today. |
| mh-138 RS rulebook: čl. 24 st. 3 (return of deeds) vs ZK čl. 47 | dropped | Both are honoured by returning the deeds after finality, whether or not the applicant asks. The law does not forbid an unrequested return. "одбијен" vs "одбацивања" is mechanical. The FBiH pair is the same. |
| mh-138 RS rulebook: čl. 33 st. 1, čl. 29 st. 2 (head of office) vs ZK čl. 33 st. 2 (competent clerk); omission of čl. 33 st. 4 | dropped | The law does not say "only" the clerk. Who is the competent clerk follows from the head's division of work (rulebook čl. 3). For posted requests, the time of receipt the rulebook's note records is the one the law fixes (closing time), so the order is the same. An omission is not a collision. The FBiH pair is the same. |
| mh-138 RS rulebook: čl. 17 st. 2 vs ZK čl. 69 st. 2; čl. 27 st. 2 vs ZK čl. 23 st. 1; čl. 39 st. 1 vs ZK čl. 44 tač. 4 | dropped | čl. 17/69 concerns establishment and no longer applies (#4). Before 2012 it was the pair of #2. For the register of owners, recording both sets of data honours both. For the decision, the rulebook's list does not forbid stating reasons and legal basis. The FBiH pairs are the same, except čl. 17/69 (#2). |
| mh-138 RS rulebook: references čl. 6 st. 4, čl. 41 st. 3, čl. 32 st. 2; the enacting sentence cites 74/02 | mechanical | Wrong or loose references. |
| mh-138 FBiH rulebook (read): čl. 6 st. 3 vs Zakon čl. 27 st. 1 | candidate (#3) | The bylaw permits, with the president's approval, what the law forbids unless a law provides otherwise. Low severity. The doubt that "premještati" means relocation, not temporary removal, is written out. |
| mh-138 FBiH rulebook: čl. 33 st. 1 and čl. 29 st. 2 vs Zakon čl. 33 st. 2 and 4 | dropped | As for RS. |
| mh-138 FBiH rulebook: čl. 17 st. 2 vs Zakon čl. 69 st. 2–3 | candidate (#2) | The law has a right proved by any public deed or a certified private deed entered. The rulebook allows only public deeds whose content stems from the owner, or rights the owner acknowledges. Witness: a servitude established by a final administrative decision. The court-judgment witness carries a doubt (čl. 41 st. 3 analogy). |
| mh-138 FBiH rulebook: čl. 24 st. 3 vs Zakon čl. 47; čl. 39 st. 1 vs Zakon čl. 44 tač. 4; čl. 27 st. 2 vs Zakon čl. 23 st. 1 | dropped | As for RS. Rulebook čl. 21 st. 1 (80/11, JMBG in the entry) vs Zakon čl. 49 tač. 2 ("koje predviđa zakon") is also dropped: the law sets a content duty, not a ban on further data. |
| mh-138 FBiH rulebook: čl. 19 st. 4 (erroneous deletion cancelled with vertical black lines) vs Zakon čl. 61 (red underline and zabilježba, "Ispravka na drugi način je zabranjena") | dropped | čl. 61 governs correcting the content of an incorrect entry. A strike-through made by mistake, which carries out no ordered deletion, is not an entry: deletions are entries with their own numbers (čl. 50). So čl. 19 st. 4 governs a mark outside čl. 61, and the situations do not overlap. A later session could argue the literal reading, but the practical effect is nil now that the registers are electronic. |
| mh-138 FBiH rulebook: čl. 30 st. 2 (RZ files destroyed after five years) vs Zakon čl. 15 and čl. 27 st. 1 | rejected (#5) | The law's auxiliary registers are the three named in čl. 22. RZ correspondence by definition does not belong to a request for entry, so it is not part of the land register and the permanent-keeping duty does not reach it. |
| mh-138 FBiH rulebook: čl. 41c st. 3 (technical change despite a burden only with the pledgee's consent) vs Zakon čl. 88 st. 3 (61/22) | dropped | The law takes survey data over "ako … nije upisan teret koji predstavlja ograničenja za provođenje takve promjene". Whether a burden is such a restriction is for the office to decide. The rulebook reads a pledge as a restriction unless the pledgee consents, which is a reading the law's words allow, so both are honoured. For a burden with no pledgee (a lease, a servitude), the rulebook's condition literally cannot be met. Read with its own words ("založni vjerovnik"), st. 3 concerns pledges only, and other burdens go by st. 1. That is a drafting point, not a collision on the better reading. |
| mh-138 FBiH rulebook: čl. 25 st. 1 (legal interest to obtain files) vs Zakon čl. 77 | dropped | Different acts. The law makes inspection free (čl. 77) and gives extracts of folios (čl. 78). It grants no right to have files of the collection of deeds handed out. The RS rulebook čl. 25 (no issuing at all) is the same. |
| mh-138 FBiH rulebook: čl. 16 (najava) deleted by 6/22 while Zakon čl. 67 requires it | dropped | Not a `gap`. The law itself governs the announcement (čl. 67) and gives the outcome. |
| mh-138 FBiH rulebook: references čl. 6 st. 4 "članak 13. stavak 2.", čl. 5 st. 6 "stavka 1." | mechanical | Wrong references. |
| Own: FBiH Zakon čl. 41 st. 4 (correction without consent if incorrectness is proved) vs čl. 60 st. 4 (correction on consent or court decision) | dropped | Take an incorrectness proved by a non-court deed, with no consent. čl. 41 st. 4 is the narrower rule (correction, with proof), so specialis settles the pair. Not recorded as rejected: it was no lead. |
| Own: FBiH Zakon čl. 33 st. 1 (a request is "primljen" only if it meets čl. 3) vs čl. 40 (removable defects cured within a deadline) | dropped | čl. 34 registers every request that "prispio" (arrived), and order follows registration. So "primljen" in čl. 33 has no consequence that collides with čl. 40. |
| Own: FBiH rulebook čl. 19 st. 3 (rank by order of entry) vs Zakon čl. 53 st. 2 (same rank for entries in different sections on one day) | dropped | The rulebook repeats the law's general rule (čl. 45 st. 2), which the law's own čl. 53 st. 2 qualifies. Read as a restatement, the rulebook rule carries the same exception. |
| Own: FBiH rulebook čl. 10 st. 1 tač. 3 (concessions entered in C) vs Zakon čl. 28 st. 1 | dropped | čl. 2 st. 1 admits rights "zakonom predviđena za upis". A concession may be provided for by another law, which I did not read. |
| Own: RS ZK čl. 62 st. 2 (mortgages deemed deleted after 30 years) vs st. 4 (deleted on request five years after maturity) and st. 1 | dropped | One is a legal fiction and the other a procedure, so both apply. St. 4 is the special rule for mortgages against st. 1. These provisions are on maintenance and still apply. |
| Own: RS rulebook čl. 41b st. 1 ("до рока одређеног Законом о земљишним књигама", made in 2007 after the 2005 deadline of ZK čl. 84) | dropped | It still has cases (decisions made before the deadline). Since 6/12 čl. 187 and 192 it no longer applies in any case. |
| Own: RS Održavanje čl. 16 st. 1 "примљене од 31. августа" (do meant), čl. 16 vs 17, čl. 20 vs 21 | mechanical; dropped | The first is a slip. čl. 16 and 17 set the deadline for resolving and for carrying out, which fit together. čl. 21 is the special rule for dividing common property. |

I read every text I cite in `corpus/`. Nothing was unreadable. The FBiH law 58/02 and the RS 74/02 text, under which the two rulebooks were made, are not acts of their own in corpus. They were not needed, because each comparison is with the law in force.

## Cluster D notes (MH-139): RS Zakon o nasljeđivanju (1/09 … 82/19), RS Pravilnik o vođenju Upisnika testamenata (6/26), RS Odluka o visini naknade za vođenje Upisnika testamenata (35/26), and the inheritance and wills provisions of the RS Zakon o vanparničnom postupku (36/09 … 27/24)

Before the leads, I read the meta.json notes of the four acts and these articles:
- Zakon o nasljeđivanju (ZON), the whole act (173 articles). Scope (čl. 1): inheritance in Republika Srpska, legal heirs, wills, inheritance contracts, passing of the estate. It has no procedural part. Transitional and final articles: čl. 171 (inheritances opened earlier, and wills and contracts made earlier, follow the old rules), čl. 172 (repeals the SRBiH law 7/80, 15/80), čl. 173 (in force on the eighth day). Amendments (edit list): čl. 72 (its st. 2 applies from 1 June 2017), 73, 74, 75, 96, 145, 149, 150, 154, 158, 167 by 91/16, and čl. 30 by 82/19 after the Constitutional Court's U-24/18. The Ispravka 55/09 was not found, so the text keeps the 1/09 wording.
- Zakon o vanparničnom postupku (ZVP): glava IV "Raspravljanje zaostavštine" (čl. 91–150) and the wills articles of the parts on drawing up and keeping documents (čl. 186, 196–210). Base text 36/09; the amending laws 91/16, 16/23 and 27/24 changed, in this range, čl. 94, 114, 115, 119–123, 126, 132, 145, 146, 148, 151a, 153–156, 196 and 207; čl. 124 and 136 are 36/09 text.
- Pravilnik 6/26 (Minister of Justice, under ZVP čl. 207 st. 3 as of 36/09 … 27/24, the version in force): all 17 articles. čl. 16 repeals the rulebook 61/15 (not in corpus/); čl. 17 in force on the eighth day. It was made under the current text of the law, so no later amendment of the law can make it collide.
- Odluka 35/26 (Managing Board of the Notary Chamber, under Pravilnik čl. 15 st. 2 and the Chamber's Statute 83/23, not in corpus/): all 6 articles. čl. 5 repeals the decision of 2023.
- Brčko Zakon o nasljeđivanju čl. 128 (Brčko register of wills), read only to check the Brčko lead.

| Lead | Verdict | Reason |
|---|---|---|
| mh-137: ZON čl. 12 st. 3 "majčin dio" (Ispravka 55/09 may read "očev dio") | mechanical | A text doubt, not a conflict to record now. Read literally, paternal half-siblings take the mother's part, against čl. 12 st. 1 (the father's part goes to the father's children). But st. 3 ("U svim slučajevima", half-siblings only) is the narrower rule, so specialis would decide even in the uncorrected text, however absurd the result. The likely fix is 55/09, which was not read. If 55/09 turns out to keep "majčin dio", a later session can weigh st. 3 against st. 1 and st. 3's own second clause. |
| mh-137: estate without heirs, ZON čl. 151 st. 2 (municipal assembly) vs čl. 7, 8 st. 4, 20 (Republika Srpska) | candidate (#1) | Same situation (heirs unknown, a one-year notice, nobody comes forward, and in fact no heirs). čl. 151 st. 2 hands the estate to the municipal assembly; čl. 20 st. 3 and čl. 7 make it the property of Republika Srpska. ZVP čl. 136 sends the court to čl. 20 for exactly this case. Neither ZON scope is strictly narrower. Against the ZVP, specialis and posterior point opposite ways. Doubt: "predaje" may mean custody only. |
| mh-137: household items, ZON čl. 2 st. 3 vs čl. 38 st. 1 and čl. 169 st. 1 | rejected (#2) | No overlap once čl. 2 is read as the definition of the estate. čl. 38 ("Izdvajanje", "Tako izdvojeni") and čl. 169 ("Dioba") act on items still in the estate, and ZVP čl. 127 st. 2 tač. b says "iz zaostavštine izdvoje". čl. 2 st. 3 has already taken low-value items out of the estate. |
| mh-137: contract form, notarisation only (ZON čl. 129 st. 2, 139 st. 2, 145 st. 2) vs court certification or notarisation (čl. 158 st. 3, 167 st. 2) | dropped | Five different transactions: a distribution of property during life, a lifelong maintenance contract, consent to continue one, a renunciation of an unopened inheritance, and a transfer of a share to a co-heir. No situation is governed by two of these rules, so a different form is not a collision. |
| mh-137: temporary estate administrator, ZON čl. 152 (the court appoints; the guardianship authority "može postaviti drugog staraoca") | dropped | The court has a duty and the authority has a power to appoint a replacement, so both can be honoured. ZVP čl. 110 (the court appoints) agrees. ZVP čl. 109 st. 1 (the authority appoints a guardian of immovables at the court's request, and the court may change or cancel it) gives each body powers over the other's choice, and powers do not collide. The two paragraphs both numbered "(1)" in čl. 152 are mechanical. The Brčko čl. 166 in the lead is another legal order and is not compared. |
| mh-138: Odluka 35/26 čl. 4 exempts notaries seated in Brčko District from entering wills; Pravilnik 6/26 čl. 4 st. 1 has no exception | rejected (#3) | The RS Pravilnik binds notaries of the RS legal order. A Brčko-seated notary falls under the Brčko register (Brčko ZON čl. 128 st. 2–3), even as a member of the RS Chamber, so the exemption only states this. These are separate legal orders. The finding revives as a bylaw-against-parent conflict if the Pravilnik is held to reach such notaries. |
| mh-138: Pravilnik čl. 15 st. 2 leaves fees and payers to the Chamber's decision, which names no payer (Odluka čl. 1–3, passive "плаћа се") | dropped | Not a collision. Pravilnik čl. 4 st. 4 itself names the payers for entries (notaries, attorneys, other persons; not courts). The Odluka prices the items and lays no fee on anyone the Pravilnik exempts. Who pays for a request (čl. 15 st. 1 tač. 3) is left open. That is a failure to implement, not a `gap` in the method's sense. |
| Own: ZON čl. 151 st. 2 (an heir who appears within ten years keeps his claim; a later one, a contrario, does not) vs čl. 162 st. 1 (the right to claim the estate does not prescribe) | dropped | čl. 162 st. 2 keeps the rules on adverse possession and acquisition from a non-owner, which explain the ten-year line. Also, čl. 151 st. 2 is the narrower rule, so specialis settles it, and the a contrario reading is not express. |
| Own: ZON čl. 150 st. 3 (the court establishes unworthiness ex officio) vs ZVP čl. 127 st. 2 tač. g (disputed facts on unworthiness go to civil litigation) | dropped | Both can be honoured. The probate court takes unworthiness into account ex officio and refers the case when the facts are disputed. The litigation court then establishes it. |
| Own: ZON čl. 72 st. 2 (the notary keeps the notarial will's original in his archive) vs ZVP čl. 112 st. 2, 117 st. 2 (the will goes to the court, and the original is kept in court) | dropped | čl. 72 st. 2 says where the will is kept during the testator's life (archive, or handed to the testator). It does not forbid delivering it for proclamation, and Pravilnik čl. 10 has notaries proclaim wills. A ban on originals leaving the archive would come from the RS Zakon o notarima, which is not in corpus/. |
| Own: ZON čl. 74 st. 2 vs ZVP čl. 196 st. 1 (who may not be a witness of a will) | dropped | The same text in both acts: a duplicated rule, no collision. |
| Own: ZON čl. 154 st. 2 and čl. 157 st. 1 vs ZVP čl. 126 st. 4–5 (renunciation for oneself or for one's descendants; no partial renunciation; the statement names the basis of the share) | dropped | They are compatible. ZVP st. 4 requires the statement to name the basis of the share; it does not allow a partial renunciation. |
| Own: ZON čl. 2 st. 4 vs čl. 37 (property the co-resident descendants added) | dropped | The same result (outside the estate, not counted), reached ipso iure and on request. čl. 37 also names adoptees "iz člana 21. stav 2", a reference that looks wrong (st. 1 grants the rights): mechanical. |
| Own: ZON čl. 97 st. 2 "njegovi preci i usvojenici" (for "usvojioci"), čl. 166 st. 1 "Dijelom diobe" (for "Do diobe"), čl. 129 two paragraphs "(3)" | mechanical | Slips with no collision. |
| Own: Pravilnik vs ZVP čl. 207 st. 3–5 (who keeps the register, who delivers data, access before death) | dropped | Pravilnik čl. 2 st. 3, čl. 3 and čl. 11 repeat the law. čl. 12 (after death, only notaries and probate courts may ask) fills in what the law leaves open. |
| Own: Pravilnik čl. 8 st. 4 (a revocation gets a new evidence number) vs čl. 10 st. 1 tač. 2 (a revocation before a notary is recorded as a "return") | dropped | Both can be done. |
| Own: Odluka čl. 2 "враћања једног тестамента" vs Pravilnik čl. 15 st. 1 tač. 2 "упис враћања" | mechanical | The same item, worded differently. |

## Cluster E notes (MH-139): RS Zakon o stvarnim pravima (124/08 … 21/26), its Pravilnik o postupku javnog konkursa (20/12), the two books of deposited contracts (60/05 with 29/18; 45/01 with 6/02), and ZSP pairs with the RS Zakon o premjeru i katastru Republike Srpske (6/12 … 90/23)

Before the leads I read the meta.json notes of all five acts, the amendment record of the ZSP
(`scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json`) and the parts of the cadastre law's record that touch the
articles compared.
- ZSP scope and general rules: čl. 1–23. čl. 1 st. 3 applies the ownership rules to the other real rights "осим ако посебним
  законом није другачије прописано". čl. 344 st. 1 applies the ZSP to the acquisition and ending of real rights "ако посебним
  законом није друкчије одређено". čl. 345–357 are transitional and final: start of application (čl. 355 st. 1, 357 after
  U-105/20), pending procedures (čl. 355a st. 2, 356), deadlines tied to the cadastre (čl. 346, 356 st. 2), and state
  property (čl. 348, 348a, 349).
- Amendments: 95/11 put "јавна евиденција" in place of "земљишна књига" everywhere, but left the adjectives ("земљишнокњижни суд")
  unchanged. It also rewrote čl. 324, 326, 330, 346, 348 st. 2, 349a, 355 and 356. 60/15 added čl. 348 st. 7–11 and čl. 348a.
  U-27/14 (18/16) removed čl. 324 st. 2 and 326 st. 2. 107/19 changed čl. 324–330a and added čl. 355a. U-5/20 (1/21) and
  U-105/20 (119/21) removed further text. 21/26 replaced čl. 348a st. 2. The articles used in the drafts (čl. 53–57, 180–184,
  196, 218, 248, 257, 262, 348 st. 1, 3, 5) are 124/08 text, apart from 95/11's register term.
- Rulebook 20/12: made under ZSP "124/08, 58/09 и 95/11" (its preamble). It was never amended. čl. 3 st. 1 applies it to every
  sale or building right of Republic and municipal immovables.
- Books of deposited contracts: their parent laws (privatisation of flats and of business premises) are not in corpus/. The
  books cease when the cadastre is established (flats čl. 9; business čl. 9; ZPK čl. 187). ZPK čl. 189 keeps them in use
  until then.
- Cadastre law: in force 2012 (čl. 201). It moved every land book from the courts to the Uprava (čl. 190–192). Entries act
  from the filing of the request (čl. 58). ZPK čl. 58, 84, 95, 96 and 187–192 are 6/12 text.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| ZSP čl. 53 st. 4 vs ZPK čl. 58 st. 2 (court vs Uprava) | rejected (#5) | The filing moment is the same in both. Only the court can no longer receive requests (ZPK čl. 190), so "суду" is a stale word. Posterior and specialis point to the ZPK anyway. |
| ZSP čl. 54 st. 2 vs ZPK čl. 96 st. 2 (pre-registration effect) | rejected (#5) | Under ZPK čl. 58 st. 1–2 the entry acts from its filing, so the two moments coincide. Settled by posterior and specialis if not. |
| ZSP čl. 54 st. 3 ("у одређеном року") vs ZPK čl. 95 st. 4 (90 days) | dropped | The ZSP names no period and the ZPK supplies one. Both are honoured. |
| ZSP čl. 56 st. 3 vs čl. 57 st. 2 (and čl. 56 st. 4) | dropped | These are different actions against different defendants: deletion for an untrue predecessor entry, and suit against a bad-faith double buyer. čl. 56 st. 3 is the special period against the čl. 56 st. 1 acquirer, and st. 4 the general one (specialis). |
| ZSP čl. 57 st. 1 vs čl. 57 st. 3 | candidate (#2) | The first good-faith applicant gets ownership, but the possessor is "најјаче". The scopes cross. Doubt: st. 3 may only rank claims among buyers who have not applied. |
| ZSP čl. 22 st. 2 ("из става 1.") | mechanical | It means the immovables of the bodies listed in st. 1. |
| ZSP čl. 53 st. 3, čl. 54 st. 1 (land-register adjectives) | mechanical | 95/11 left these adjectives unchanged. They have no rule of their own. |
| ZSP čl. 32 st. 3 vs čl. 31 st. 2, čl. 34 st. 3 (type of proceedings) | dropped | St. 3 names no type of procedure. No collision; the procedural law decides. |
| ZSP čl. 85 st. 1, čl. 87 st. 1 (court), čl. 85 st. 2 (land-book mark) | mechanical | These are stale references to the court. The receiving body follows from ZPK čl. 190–192 (see #5). |
| ZSP čl. 90 st. 5 cites st. 3 | mechanical | It means st. 2–3. A seller who makes no offer also makes none "у складу с ... ставом 3". |
| ZSP čl. 87 st. 4 "продавац" | mechanical | The dividing owner of st. 1–3 is meant. |
| ZSP čl. 88 st. 1 tač. б (which use permit counts) | dropped | A drafting question, too vague to be a conflict. |
| ZSP čl. 69 st. 5 vs st. 6 | dropped | St. 6 bars only the participants, after six months. It is narrower than st. 5's "свако", so specialis applies within the act. |
| ZSP čl. 82 st. 3–4, čl. 86 st. 3 vs čl. 85 st. 4 (court and authority) | dropped | They decide different preconditions (useful areas; independent unit). Both must be met, and both can be. |
| ZSP čl. 63 (no reference) | dropped | No collision. |
| ZSP čl. 100 st. 1 tač. а (čl. 95), čl. 125 st. 5 (st. 3), čl. 131 st. 5 (čl. 127–129) | mechanical | Wrong references (čl. 98; st. 4; čl. 127–130). |
| ZSP čl. 111 st. 5 vs st. 6 | dropped | Both say only which rights survive. Knowledge at the contract (st. 6) implies knowledge at acquisition (st. 5), and neither says a known right ends. St. 6's regular-business proviso turns off only st. 6's own presumption. If it is read as reaching st. 5's pledge presumption, st. 6 is the narrower rule (specialis). |
| ZSP čl. 129 st. 4 "(корисни трошкови)" | mechanical | Term only; st. 3 and st. 4 use the same measure (increase in value). |
| ZSP čl. 122 st. 1, čl. 124 st. 1 (who publishes the notice) | dropped | A vague gap, not a `gap` in the method's sense: the authority keeping the thing acts under čl. 121. |
| ZSP čl. 124 st. 2 vs čl. 115–116 | dropped | Ownership exists only "у границама одређеним законом" (čl. 17 st. 1), so a statutory duty to return can coexist with it. Whether the duty outlives prescription is a matter of reading, not a collision. |
| ZSP čl. 168 st. 3, čl. 169 st. 2, čl. 185 st. 2, čl. 137 st. 3, čl. 141 st. 3, čl. 147 st. 2, čl. 181 st. 3 | mechanical | Slips of wording or reference, each with no second norm. |
| ZSP čl. 183–184 (land-register court) and "земљишнокњижно право" (čl. 137, 142, 149, 172, 189) | mechanical | Stale body names (see #5). For old mortgages against the ZPK, see #4. |
| ZSP čl. 182 st. 2 vs st. 1 | dropped | Different instruments with different starting events. No collision. |
| ZSP čl. 192 st. 3 vs čl. 195 st. 3 | dropped | čl. 192 st. 3 applies "ако није другачије одређено законом", and čl. 195 st. 3 is such a provision (express clause). |
| ZSP čl. 196 vs čl. 218 st. 4 | rejected (#6) | An entry acts from its request (čl. 53 st. 4 via čl. 1 st. 3; ZPK čl. 58), so the two cut-offs are the same moment. Specialis applies if read literally. |
| ZSP čl. 197 st. 2 "права својине" | mechanical | The servitude is meant. |
| ZSP čl. 197 st. 1 vs čl. 218 st. 1 | dropped | The lead itself finds no collision. The question it leaves open is not a defect kind. |
| ZSP čl. 208 vs čl. 193 st. 4, čl. 194 | dropped | An unnamed "надлежни орган" is vague. No collision. |
| ZSP čl. 210 st. 1 vs čl. 214 st. 3 | dropped | The rank of unregistered servitudes is unstated. That is not a collision, and not a `gap` in the method's sense. |
| ZSP čl. 234 st. 1 vs čl. 235 st. 1 | dropped | "Сав приход" with all costs on the usufructuary (čl. 235 st. 5–6) is the net income of čl. 234. Both are honoured. |
| ZSP čl. 220 st. 4 | dropped | Vague. |
| ZSP čl. 228 "капнице"/"кишнице" | mechanical | Terms only. |
| ZSP čl. 231 vs čl. 232 | dropped | čl. 231 applies "ако законом није другачије одређено", and čl. 232 st. 2–3 is such a law (express clause). |
| ZSP non-exercise: čl. 248 st. 2, čl. 257 st. 1, čl. 262 st. 1 tač. д | candidate (#3) | 10 vs 20 years alone is settled by specialis. The genuine part is čl. 262 against čl. 257 st. 4 (a device) and st. 2 (rare servitudes). Doubt: those paragraphs may be exceptions to čl. 262 too. |
| ZSP merger and destruction: čl. 262 st. 1 tač. б, г vs čl. 253 st. 1, čl. 254; deletion rules | dropped | Revival is a later event, so "ceases" and "is restored" both hold in sequence. čl. 254 st. 2's "прије брисања" fits the deletion rules. |
| ZSP čl. 258 st. 1 vs čl. 262 st. 2 | dropped | Two permissions for the servient owner. Both can be used. |
| ZSP čl. 253 st. 3 "плодоуживања", čl. 262 st. 1 lettering (no в) | mechanical | |
| ZSP čl. 301 st. 1–3 | dropped | St. 1 yields to "закон". Read together, st. 2 and st. 3 can both hold (a pledge on the compensation and on the land; paying the claim ends both, čl. 173). St. 3's predicate names only servitudes and real burdens, so "и заложна права" looks like a slip. |
| ZSP čl. 304 st. 2 "непосредног" | mechanical | |
| ZSP čl. 276 st. 2 / čl. 280 st. 2 / čl. 282 | dropped | The same rule twice, both honoured. čl. 282 is loose wording, not a collision. |
| ZSP čl. 266 st. 2 / čl. 293 st. 2 | dropped | Different rights, different form rules. |
| ZSP čl. 294 st. 1, čl. 298 st. 2, čl. 251 (land-register terms) | mechanical | |
| ZSP čl. 258 st. 3 (who pays) | dropped | A policy question. |
| ZSP čl. 284 st. 2 tač. б | mechanical | |
| ZSP čl. 337 st. 1 vs st. 2 | dropped | No regulation on co-owners' relations is in corpus/, so no witness can be built. St. 2 reads as priority for the rules that conflict, and st. 1 as filling matters the ZSP leaves open. Worth a look if such a regulation is ingested. |
| ZSP čl. 335 st. 3 (čl. 331), čl. 334 st. 2 (čl. 343), čl. 336 st. 2 ("овог закона") | mechanical | |
| ZSP čl. 355 st. 1 / čl. 357 (start of application) | dropped | A temporal reading of U-105/20 (meta.json). There is no second norm. |
| ZSP čl. 355a st. 1 ("ступањем на снагу овог закона") | dropped | Temporal. The 70/06 law is not in corpus/. Read as 107/19's entry into force. |
| ZSP čl. 348 st. 11, čl. 348a st. 4 (expired deadlines) | dropped | Deadlines to adopt regulations. A failure to implement is not a defect. |
| ZSP čl. 355a st. 2 vs čl. 356 (first paragraph) | dropped | čl. 355a st. 2 is the special rule for 70/06 proceedings (specialis within the act). Also doubtful whether a 70/06 transfer is a proceeding on acquiring real rights. |
| ZSP čl. 348 st. 1 vs čl. 349 st. 1–2 | dropped | The temporary-ban law is not in corpus/. The ZSP applies both cumulatively, and not disposing honours both. The rulebook (čl. 348 st. 2) is one of the regulations of čl. 349 st. 2. |
| ZSP čl. 346 st. 1–3, čl. 356 st. 2 vs ZPK čl. 115 st. 2 | dropped | The ZPK fixes the date for each cadastral municipality. No collision. |
| ZSP čl. 356 st. 4 vs čl. 355 st. 2 | dropped | A matter left to a future special law. Not a `gap` in the method's sense. |
| ZSP čl. 326 st. 3 (no subject after U-27/14) | mechanical | |
| ZSP čl. 329, čl. 334 st. 4 (court keeps the records) | mechanical | See #5. For čl. 334 st. 4 against the books, see the self-found pairs below. |
| Rulebook 20/12 čl. 12 st. 3, čl. 15 st. 2 vs ZSP čl. 348 st. 1, 3, 5 | candidate (#1) | The bylaw allows direct agreement outside the five purposes of st. 3; the law makes it null. Doubt: "на основу јавног конкурса" after a failed competition. |
| Rulebook čl. 3 st. 2, čl. 5 tač. в, čl. 6 tač. в cite ZSP čl. 324 st. 2 | mechanical | A dead reference since U-27/14. |
| Rulebook čl. 6 tač. в (legal person, "čl. 348 st. 3 и 4") | dropped | čl. 348 does not bind legal persons; čl. 349 st. 3 reaches mixed-ownership ones only through st. 1–2. No collision. |
| Rulebook čl. 20 tač. а, б references | mechanical | Already in meta.json. |
| Flats book čl. 6 st. 1 vs čl. 4 st. 2 (6/02) | mechanical | The dossier list is illustrative ("и др."). It holds what was filed, and čl. 10a still requires that proof. |

### Pairs found in the sweep

| Pair | Verdict | Reason |
|---|---|---|
| ZPK čl. 84 st. 2 (mortgages over 30 years not carried over) vs ZSP čl. 180, 183, 184 st. 1 | rejected (#4) | Express (ZSP čl. 180 "ако законом није другачије одређено"; čl. 344 st. 1), posterior (2012 vs 2009) and specialis all point to the ZPK. |
| Rulebook čl. 3 st. 1, 4, 7 tač. б (every sale by auction, not below market) vs ZSP čl. 348 st. 7 and čl. 348a (60/15: below market, free) | dropped | The rulebook's legal basis is the competition of čl. 348 st. 1 (its čl. 1; ZSP st. 2). St. 7 and čl. 348a dispose "изузетно од става 1" under a decree of the Government or a municipal regulation (st. 10, čl. 348a st. 3). The rulebook's čl. 3 st. 1, read within that basis, does not reach them. |
| ZSP čl. 334 st. 4 (deliver deposited contracts to the court within six months of 2009) vs book rulebooks čl. 2 st. 2, čl. 6 st. 2 and ZPK čl. 189 | dropped | The rulebooks keep the collection "у складу са законом", which defers to the law. The duty lapsed in 2009, and the ZPK (2012, later) keeps the books with the Uprava. |
| Business book čl. 1a (parking place is a garage) vs ZSP čl. 81 st. 2 | dropped | Consistent ("јасно омеђена мјеста у згради намијењена за остављање моторних возила"). |
| ZSP čl. 27 st. 2 vs čl. 90; čl. 32 st. 1 vs čl. 98 tač. ђ | dropped | Express clauses settle both: čl. 27 st. 2 "осим ако овим законом није другачије одређено", and čl. 97 st. 1 "ако овим законом није другачије одређено". |

Drafts in `E.json`: #1–#3 candidates, #4–#6 rejected. All quotes were checked with `check_drafts.py` (OK).

## Cluster F notes (MH-139): RS Zakon o premjeru i katastru Republike Srpske (6/12 … 90/23), RS Zakon o premjeru i katastru nepokretnosti (34/06, 110/08, 15/10), and six cadastre rulebooks of the Republic Administration for Geodetic and Property Affairs

**Read first.** For each act I read `meta.json`, and all 223 articles of the 6/12 law. I mapped which article each amending law changed (scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json). I read all 52 articles of the 34/06 law. For the rulebooks I read in full the cadastre of real property rulebook, the price register rulebook, the mass valuation rulebook and the financing rulebook. For the classification and utility-lines rulebooks I read the scope, definitions, transitional articles and every article a lead names.

- 6/12 law. Scope is čl. 1, definitions čl. 2. It entered into force on the eighth day after 26 January 2012. 110/16 entered into force on 30 December 2016, 62/18 on 18 July 2018 and 90/23 on 17 October 2023. Two Constitutional Court decisions bear on it: U-6/17 (law čl. 85b st. 1 tač. v and st. 3) and U-74/18 (čl. 185a, which 62/18 inserted; the initiative against 62/18 čl. 12 was not accepted). Transitional rules on bylaws:
  - čl. 179a st. 2 (110/16): earlier bylaws apply 'ukoliko nisu u suprotnosti sa ovim zakonom'.
  - čl. 179v st. 3 (90/23): existing bylaws apply until aligned, with no such proviso.
  - čl. 197 st. 3: the same proviso as čl. 179a st. 2.
- Older registers. Under 6/12 čl. 185, 187, 189 and 198, the 34/06 law still applies in two places. Its provisions on the use and maintenance of the old cadastre with a determined user apply until the new cadastre is established. Its rules for establishing the cadastre apply only to procedures begun before 2012 (čl. 185 st. 1; čl. 185a was annulled). Everything else in it is repealed: licensed surveyors, the cadastre of utility installations, misdemeanours, bylaw powers.
- Rulebooks: which version of the law each was made under, and what changed later.
  - Cadastre of real property (11/14, 25/14, 31/15). Made under 6/12 čl. 179 tač. ž. Later changes to the law that it now collides with: čl. 85b (110/16), čl. 87 st. 4 (110/16), čl. 71 st. 3 (deleted by 62/18) and čl. 89a (90/23).
  - Classification (74/14). Made under 6/12 čl. 179 tač. e. Law čl. 47 st. 2 is unchanged since 6/12, so that collision has existed since 2014.
  - Utility lines (11/14, 14/21, 33/26). Made under 6/12 čl. 179 tač. n (the amending rulebooks cite tač. i). 90/23 replaced čl. 148 and inserted čl. 148a. I found no collision.
  - Mass valuation (92/24, 81/26). Made under čl. 118d (90/23). No collision.
  - Price register (2/18). Made under čl. 118a st. 7 (110/16). 90/23 added the notary-certified questionnaire (čl. 103 st. 2 tač. d, čl. 131 st. 2). No collision.
  - Financing of commissions (25/14). Made under čl. 179 tač. n. It agrees with čl. 71 st. 6–7 (90/23) and čl. 76 st. 2 (110/16).
- Pairs between the 6/12 law and the Zakon o stvarnim pravima (cluster E), and pairs with the Zakon o zemljišnim knjigama and the Zakon o održavanju (cluster C), were skipped.

| Lead | Verdict | Reason |
|---|---|---|
| 6/12 čl. 99b st. 5 (no appeal, administrative dispute) vs čl. 127a st. 3 (appeal, no administrative dispute) | dropped | Different decisions: deletion of a note of dispute vs geodetic-technical changes ordered by a court or authority. They never govern one case. |
| 6/12 čl. 87 st. 1 (appeal to the Uprava, 15 days) vs čl. 89a st. 3 (appeal to the commission) | dropped | čl. 89a governs only decisions in the shortened procedure (specialis). The appeal is lodged with the commission, and if not upheld it goes on to the Uprava (st. 6), so both routes end at the Uprava. |
| 6/12 čl. 87 st. 3 and 85 st. 2 vs čl. 89 st. 1–2 (3 years, also after a missed deadline) | dropped | Two permissions to sue, in different periods. čl. 89 st. 2 extends the right expressly to whoever missed the 30 days of čl. 85 st. 1. Using one does not breach the other. |
| 6/12 čl. 104 vs čl. 105 st. 1 | rejected (#7) | čl. 105 st. 1 lists court and administrative decisions next to 'notarska isprava'. Notarial processing reaches only legal transactions; specialis within one act. |
| 6/12 čl. 195 st. 1 (5 years) vs st. 2 (1 year, 90/23) | mechanical | St. 2 says 'od dana stupanja na snagu ovog zakona' in a paragraph inserted in 2023. Read literally, both deadlines were past before st. 2 entered into force, so on no day do the two govern with different outcomes. It is a drafting slip in the reference date. |
| 6/12 čl. 183 tač. g fines the right holder for the investor's duty of čl. 127 st. 1 | mechanical | A sanction with the wrong addressee. It creates no duty that clashes with another. |
| 6/12 čl. 191 st. 1, 192 (čl. 71 st. 3, čl. 76 st. 3), čl. 89a st. 1 tač. a (title of the 19/96 law), čl. 11 st. 1 tač. a ('člana 71. stav 6.'), čl. 71 st. 5 ('stava 5.') | mechanical | References to renumbered or deleted paragraphs. čl. 191 and 192 are weighed in #2. |
| 6/12 čl. 185 st. 1 vs čl. 198 | dropped | A transitional rule that keeps the 34/06 law for pending procedures. It is the special rule against the general repeal in čl. 198. |
| 34/06 čl. 48 st. 1 tač. 6 cites čl. 6 st. 3 | mechanical | The cited paragraph states no such duty. It is repealed anyway (misdemeanours are not maintenance provisions). |
| 34/06 čl. 6 st. 3: 15 days from no event | mechanical | A vague start of the deadline. That is no conflict. |
| 34/06 čl. 49 st. 2–3: bylaw deadlines from no event | mechanical | Spent and repealed. |
| 34/06 čl. 48 st. 1 tač. 13 vs čl. 32 st. 4 | mechanical | The offence is wider than the duty. Repealed. |
| 34/06 čl. 48 st. 1 tač. 10–11, čl. 24–25: which body is competent for utility installations | dropped | The cadastre of utility installations is not among the registers of 6/12 čl. 189, so these articles are repealed. Unclear competence is not a defect kind of the method. |
| 34/06 čl. 15 st. 1 vs čl. 49 st. 1 tač. 4 (projection: Uprava or Government) | dropped | Repealed. 6/12 čl. 32 gives the projection to the Government. |
| 34/06 čl. 37 st. 2 vs čl. 49 st. 3 tač. 7 (seal) | dropped | The licensed surveyor regime is repealed. |
| 34/06 čl. 31 st. 3 vs čl. 49 st. 1 tač. 1 | dropped | A decree made under the law is 'in accordance with law', so the two are compatible. Repealed (6/12 čl. 194 names the decree). |
| 34/06 čl. 4 st. 3–4 vs čl. 46 st. 1 (staff conditions) | dropped | Repealed. čl. 46 is the special rule for enterprises. |
| 34/06 čl. 45 st. 1 (no conditions on equipment and premises) | dropped | Not a `gap` in the method's sense. Repealed. |
| 34/06 čl. 8 st. 2 cites the act by its own title | mechanical | |
| 34/06 čl. 19 st. 5 vs čl. 20 st. 1 (objection period) | dropped | It applies only to establishment procedures begun before February 2012 (6/12 čl. 185 st. 1), which may all be finished. It is also reconcilable: the exposure period can be read to include the 8-day written objection. |
| 34/06 čl. 39 st. 1 tač. 1 vs st. 2 tač. 2 (65 years vs old-age pension) | dropped | Repealed. Both outcomes end the service. |
| 34/06 čl. 42 st. 3 tač. 2 vs čl. 48 st. 4 (fine ranges) | dropped | Disciplinary and misdemeanour proceedings can both run. Repealed. |
| 34/06 čl. 6 st. 4 vs 6/12 čl. 124 st. 1 (reporting changes) | rejected (#6) | Each governs a different register (6/12 čl. 120, 187, 189, 198). A report to the regional unit of the Uprava within 30 days honours both. |
| Cadastre rulebook čl. 49 st. 1 tač. б (local self-government unit) vs law čl. 85b st. 1 tač. b (Republika Srpska) | candidate (#1) | One parcel, two different owners to enter. The law (110/16) is later than the rulebook (25/14). |
| Cadastre rulebook čl. 49 st. 2 'одмах' vs law čl. 85b st. 2 (seven days) | dropped | Notice given at once honours both. |
| Cadastre rulebook čl. 49 st. 1 tač. в (law has nothing like it) | dropped | The law's tač. v was annulled (U-6/17) and deleted (62/18). The law is now silent on that case, so there is no law norm to collide with. Noted in #1. |
| Cadastre rulebook čl. 2 st. 3, čl. 87a vs law čl. 71 st. 2 | candidate (#2) | 62/18 deleted the exception the rulebook cites. Permission conflict. |
| Cadastre rulebook čl. 48a st. 5 vs law čl. 89a st. 4–6 (90/23) | candidate (#4) | The rulebook copies the 110/16 law. Since 90/23 an appeal that is not upheld goes to the Uprava. |
| Cadastre rulebook čl. 51 st. 5 ('прекинути', enter the registered person) vs law čl. 87 st. 4 ('nastavlja', note of litigation) | candidate (#3) | Different persons are entered in the temporary sheet. The doubts are written in the explanation. |
| Cadastre rulebook čl. 40 st. 3 (agricultural expert) vs law čl. 83 st. 4 (90/23: the Uprava's unit) | dropped | Both opinions can be sought. Classification rulebook čl. 45 st. 2 already sends objections to the Uprava. |
| Cadastre rulebook čl. 34 (temporary representative) vs law čl. 80 (90/23) and rulebook čl. 32 st. 3 | dropped | Law čl. 80 says from whose ranks the representative of a person of unknown residence is drawn. Rulebook čl. 34 does not say, so it is compatible. St. 2 is a 'може' for a non-responding person and can be left unused. The deemed consent of law čl. 109 st. 4 and rulebook čl. 32 st. 3 still applies. |
| Cadastre rulebook čl. 80 vs law čl. 93 st. 1 | dropped | The rulebook defers ('у складу са Законом'). Law čl. 62 st. 3 and čl. 90 tač. v allow certain obligation rights to be entered. No ban is breached. |
| Cadastre rulebook čl. 75 st. 2 vs law čl. 135 st. 2 | dropped | The rulebook omits the second-instance decision. It does not contradict it. |
| Cadastre rulebook čl. 15 st. 1, 16 st. 1 cite 'члана 16.' | mechanical | |
| Classification rulebook čl. 15 st. 1 tač. 9, čl. 25 tač. 10, čl. 35 tač. 9 (fishpond) vs law čl. 47 st. 2 | candidate (#5) | The rulebook adds a culture to the law's closed list. Doubt: whether fish-farm land is agricultural land. |
| Classification rulebook čl. 45 st. 2 cites law čl. 83 st. 3 | mechanical | After 90/23 the opinion is in st. 4. |
| Classification rulebook čl. 48 st. 1 (land users, no deadline) vs law čl. 124 st. 1 (right holder, 30 days) | dropped | Different addressees. A user who is also the right holder honours both by reporting within 30 days. |
| Classification rulebook čl. 37 st. 2 (report start and completion) vs law čl. 18 st. 1 tač. v (start) | dropped | An additional duty. Both can be met. |
| Classification rulebook čl. 55 st. 3 vs law čl. 40 st. 2 ('može se vršiti') | dropped | 'врши се ... истовремено са катастарским класирањем' fixes when grading is done. It does not order that grading be done. |
| Classification rulebook: artificial lake in čl. 32 st. 3 tač. 4 and čl. 33 st. 1 tač. 16; black ink (čl. 37 st. 1) vs red ink (čl. 40 st. 2); čl. 35 tač. 10–11 references | dropped / mechanical | The lake: both classes get no culture (čl. 50), and only the abbreviation on the sketch differs; čl. 33 st. 2 sends the marking to the code list. The inks are two signatures at two different events. The references are mechanical. |
| Utility-lines rulebook čl. 29 st. 1, 3 (Uprava or geodetic organisation) vs law čl. 28 st. 2 | dropped | The rulebook gives no power to survey. It assigns data collection on rights to whoever performs the survey. Through rulebook čl. 35 st. 2 it also governs maintenance, where law čl. 149 st. 2 admits the Uprava. |
| Utility-lines rulebook čl. 44 (33/26) vs law čl. 146 st. 1, čl. 147 | dropped | 'Из базе података катастра водова издају се' does not forbid using the real property cadastre data. Rulebook čl. 45 st. 1 and čl. 46 st. 4 still put parcel data on the plan and sheet. |
| Utility-lines rulebook čl. 37 st. 2 vs law čl. 182 st. 1 tač. е, ж (legal persons only) | dropped | A duty to file a request is not contrary to the law. A court will apply the law's offences ('у складу са Законом'). |
| Utility-lines rulebook čl. 39 st. 3–4, čl. 40 st. 1 vs law čl. 151 st. 4, 6 | dropped | The control measurement deals with errors in the database, which are not deficiencies of the elaborate, so law st. 6 does not reach that case. Issuing the confirmation to the investor as well is compatible. |
| Utility-lines rulebook čl. 34, 43 vs law čl. 148a (90/23, Knjiga položenih isprava o vodovima) | dropped | Law čl. 148a applies only until the technical conditions for the electronic database exist. Where they do not exist, entry in the database cannot be made, so no conduct is forced against the law. |
| Utility-lines rulebook čl. 34 st. 2 (RS or the local unit as owner of last resort) vs law čl. 179 tač. i | dropped | This is a question of statutory basis. No law norm says who is entered where no owner is found, so there is no collision. Rulebook čl. 34 st. 1 tač. г–д vs law čl. 148 st. 5 with čl. 110 was weighed too: čl. 148 st. 5 reads as a rule on remedies (after st. 4), not on who owns a line. |
| Utility-lines rulebook čl. 8 st. 3 vs st. 4 (33/26); references čl. 2 st. 3, čl. 32 st. 2 tač. а | dropped / mechanical | Two compatible uses of the old data. |
| Mass valuation rulebook čl. 21 st. 1 cites law čl. 173; cites technical conditions of čl. 20 | mechanical | |
| Mass valuation rulebook čl. 19 st. 1 tač. 4, st. 2 vs law čl. 118g st. 5 | dropped | The law lists what must be published and does not forbid publishing more. Personal data rules bind both texts. |
| Mass valuation rulebook čl. 16v st. 3 vs law čl. 118v st. 8 | rejected (#8) | Different addressees, both can be honoured, and the rulebook yields expressly to the law. |
| Mass valuation rulebook čl. 16b st. 8 vs čl. 16a st. 1, 3 | mechanical | 'престанак радног односа' is used for engaged persons. It is a wording slip. |
| Price register rulebook čl. 26 st. 2, čl. 27 st. 1 vs law čl. 118a st. 5–6 | dropped | The law makes the market analysis public, and the rulebook publishes it (čl. 24–25). Access to detailed data follows čl. 157 and the personal data rules, to which law st. 6 itself defers. |
| Price register rulebook čl. 10 st. 2 vs law čl. 103 st. 2 tač. d, čl. 131 st. 2 (90/23) | dropped | The applicant fills in the questionnaire and a notary certifies it. Both can be done. |
| Own sweep: 6/12 čl. 28 st. 2 (geodetic bases for projects only by a geodetic organisation) vs čl. 170 st. 1 (the Uprava or a geodetic organisation) | dropped | čl. 28 st. 2 is an 'izuzetno' within works that need a main project (čl. 25 st. 1 tač. đ), so it is the narrower rule. čl. 170 st. 1 keeps the smaller works (čl. 25 st. 3). Specialis within one act. |
| Own sweep: 6/12 čl. 55 (everyone may get a property sheet) vs čl. 172 st. 3 (the sheet for a holder only to the holder and persons with a legal interest) | dropped | Specialis. čl. 172 st. 3 governs only the sheet per holder (čl. 70 st. 1 tač. b, st. 3). |
| Own sweep: 6/12 čl. 124 st. 1 (30 days) vs čl. 150 st. 1 (15 days) for a line that is also an object (čl. 2 tač. n) | dropped | Filing within 15 days honours both. |
| Own sweep: 6/12 čl. 140 st. 2 (errors corrected without time limit) vs čl. 89 st. 1 (3-year action) | dropped | Two different remedies, administrative correction and an action in court. They are compatible. |
| Own sweep: cadastre rulebook čl. 72 st. 2 (the owner files) vs law čl. 124 st. 1 (the right holder) | dropped | Both can file. The duties do not exclude each other. |
| Own sweep: financing rulebook (čl. 1–5) vs law čl. 71 st. 6–7, čl. 76 st. 2 | dropped | Consistent. |
| Own sweep: 34/06 čl. 23 st. 2 (licensed surveyor) vs 6/12 čl. 122 | dropped | Licensed surveyors are repealed. In the old cadastre the Uprava performs maintenance surveys in either case. |

## Cluster G notes (MH-139): Brčko Zakon o nasljeđivanju (36/17), Pravilnik o načinu vođenja Registra testamenata (13/18), Pravilnik o visini nagrade i naknade troškova notara kao povjerenika suda (2018), Uputstvo o primjeni Pravilnika o Registru (26. 4. 2018)

Before the leads, I read the meta.json of all four acts, the scope, definition and transitional articles, and the bylaws in full.
- Law, scope (čl. 1): inheritance law in Brčko District, and the rules by which the court, other bodies and authorised persons act in inheritance matters. Definitions are spread through the act. The ones I used are čl. 9 st. 2 (vanbračna zajednica: a union "koja je prestala ostaviočevom smrću") and čl. 207 (stranka).
- Law, dates: in force on the eighth day after publication in 36/17, and applied six months later (čl. 280). From the start of application, the 1980 Zakon o nasljeđivanju (7/80, 15/80) and čl. 88–141 of the Brčko ZVP 5/01 stopped applying (čl. 278, 279). There is no amending act. The text is the Assembly's PDF as adopted, not a gazette page.
- Law, transitional articles: čl. 273 (old or new procedure by stage of the case; čl. 273 st. 3 gives the court six months to entrust untouched cases to notaries); čl. 274 (forms of wills and contracts made before application; čl. 274 st. 3 saves notarial deeds); čl. 275 (the two Pravilniks within six months, the Register within two months of the first); čl. 276 (time limits already running).
- Pravilnik o Registru: made by the Judicial Commission under čl. 128 st. 2 with čl. 275 st. 1 of this same text of the law, on 26 March 2018, in 13/18, in force within eight days (čl. 38). It provides a manual Register until electronic keeping exists (čl. 3, čl. 10 st. 2–3), with the details left to the Uputstvo (čl. 34–36). Fees are set in čl. 28. No amendment is known.
- Uputstvo: made by the President of the Judicial Commission on 26 April 2018 under Zakon čl. 128 and Pravilnik čl. 35 (the Pravilnik provides for it in čl. 36). It consists of points, stored as "čl. N". It sets up the manual Register (R1–R3 books, request forms, extracts R6 and data R7), with fees and postage to be paid first (points 39–43). Its forms are not in the posted PDF.
- Pravilnik o nagradi notara: made under čl. 272 st. 1 with čl. 275 st. 2, on 26 March 2018. It sets one fee by the value of the estate (čl. 7), special fees (čl. 8–12) and costs under the notarial Tarifa (not in corpus/).

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| mh-137 no. 1: čl. 109 st. 2 (doubt resolved for the testamentary heir) vs st. 3 (for the person burdened) | rejected (#3) | They collide only where a statutory heir is burdened in favour of a testamentary heir. St. 3's scope (a doubt about a provision that imposes an obligation) lies strictly inside st. 2's (any doubt), so specialis settles it for st. 3. |
| mh-137 no. 2: čl. 26 st. 2 tač. c vs st. 3, with čl. 9 st. 1 | rejected (#4) | By čl. 9 st. 2, a partner whose union ended before the death is not a vanbračni partner, so the equality clause never reaches him. St. 3 is at most redundant. |
| mh-137 no. 3: čl. 264 st. 3 (notary decides čl. 174, 182, 183 cases only with everyone's consent) vs čl. 205 st. 4 | dropped | čl. 205 st. 4 gives the notary all of a judge's powers "osim odluka za koje je ovim zakonom drukčije određeno". That express clause settles it. Listing čl. 174 (accrual, which needs no decision of its own) looks like a slip (mechanical). |
| mh-137 no. 4: čl. 243 st. 4 (public or publicly certified documents) vs čl. 245 st. 2 (public documents only) | candidate (#2) | A dispute on the composition of the estate turns on a fact shown by a publicly certified private document. čl. 243 st. 4 forbids interrupting, while čl. 245 st. 1 requires it and its st. 2 does not apply. Neither scope contains the other. The systematic reading that limits čl. 243 to the inheritance right is written out as the main doubt. |
| mh-137 no. 5: transitional čl. 273 st. 2–5 and čl. 274 st. 1–3 (entry into force vs start of application) | dropped | čl. 273: st. 4 and st. 5 are disjoint (no step taken vs steps taken). The "Izuzetno od … stava 2" in st. 4 is a wrong reference (mechanical). St. 5 keeps the repealed ZVP articles applicable as a special transitional rule against čl. 279. A case where the first-instance decision was made before application and the appeal comes after falls under none of st. 2–5, but the general procedure law (čl. 204 st. 2) gives an outcome, so it is no `gap`. čl. 274: notarial contracts concluded between entry into force and start of application fall outside st. 3, whose cut-off is entry into force, so st. 2 sends them to the 1980 law. Whether that law voids them cannot be read, because 7/80 and the Brčko Zakon o notarima are not in corpus/. Either way it is a difference in cut-offs, not a collision of two norms. "stava 3 ovog zakona" in st. 4 and "člana 67 ranijeg Zakona" in st. 3 cannot be checked or are mechanical. |
| mh-138: Pravilnik čl. 5 st. 2 (keepers of a will may deliver data) vs Zakon čl. 128 st. 4 (those who drew it up) | dropped | The bylaw adds a permission the law does not forbid. Recording custody fits čl. 128 st. 1 ("pohranjen"). |
| mh-138: Pravilnik čl. 5 st. 1 tač. c ("predstavništva Bosne i Hercegovine") vs Zakon čl. 128 st. 3 tač. c ("… u Bosni i Hercegovini") | mechanical | The law's wording is a slip: BiH missions abroad are meant (čl. 75 st. 2, 78, 277). A duty in the bylaw where the law allows (čl. 128 st. 4) can be honoured, so there is no collision. Whether a Brčko act can bind BiH missions (`competence`) was not pursued. |
| mh-138: Pravilnik čl. 27 st. 1 (data to a person specially authorised) vs Zakon čl. 128 st. 5 (notarially certified power of attorney) | candidate (#1) | Permission conflict, law_vs_bylaw. Pravilnik čl. 18 has the same gap. Uputstvo point 31 ("propisno ovjeren") narrows it in practice, hence severity low. |
| mh-138: Pravilnik čl. 11 st. 1 (attorneys among users) vs čl. 32 st. 3 | dropped | Being told about the electronic Register is not the same as holding a user number. Attorneys are "users" only in the broad sense of čl. 8 st. 2 tač. d. Wording only. |
| mh-138: Pravilnik čl. 14 st. 1 (extracts only electronically, only to notaries and courts) vs čl. 18, 27 st. 1 | rejected (#5) | Taken with Zakon čl. 231 st. 2 and Uputstvo point 37. čl. 14 st. 1 governs only the electronic period, because it needs user numbers that exist only after čl. 31–32. "Izvod" (R6, for probate) is a different output from the testator's "ispis"/"podaci" (R7). |
| mh-138: Pravilnik čl. 32 st. 1 cites a "stav (2)" that does not exist | mechanical | The notice of čl. 31 is meant. |
| mh-138: Uputstvo point 37 (time to remedy a missing proof of payment) vs point 43 (rejection) | dropped | Both can be honoured in sequence: the Commission notifies, leaves time, and rejects if the proof is still missing. Point 43 sets no moment. For entry requests, only point 43 applies. |
| mh-138: Uputstvo point 39 cites Pravilnik "članu 16." for the fees | mechanical | čl. 28 is meant, which point 42 cites. |
| mh-138: Uputstvo point 54 cites "tačke 9." | mechanical | Point 7 is meant. |
| mh-138: Uputstvo point 49 (the Commission prescribes formats) vs Pravilnik čl. 10 st. 7 (its President) | dropped | The Uputstvo uses "Pravosudna komisija" for the institution throughout, including for acts its staff and President perform. The President made the Uputstvo itself. No conduct breaks either. |
| mh-138: Uputstvo point 51 (dailies "u Bosni i Hercegovini") vs Pravilnik čl. 31 st. 2 (dailies in Brčko District) | dropped | Two duties with a common compliant conduct: dailies appearing in Brčko District also appear in BiH. Whether two such dailies exist is a fact the corpus cannot show. |
| mh-138: Uputstvo point 52 (manual Register within 30 days of the Uputstvo) vs Pravilnik čl. 37 and Zakon čl. 275 st. 3 (two months from the Pravilnik) | dropped | Deadlines of the "within" kind: setting the Register up before the earlier date meets all three. The issue dates are unknown and the deadlines expired in 2018. |
| mh-138: Pravilnik o nagradi čl. 6 st. 4 cites a receipt "iz stava (2)" | mechanical | St. 2 names only the calculation sheet. |
| mh-138: RS Odluka 35/26 vs Pravilnik 6/26 | not this cluster | RS acts. |
| Own: Zakon čl. 231 st. 2 vs Pravilnik čl. 14 st. 1 during the manual period | rejected (#5) | See above. Pravilnik čl. 13 st. 3 and čl. 20 st. 1 (electronic entries and filings) against Uputstvo point 24 (post or in person) fail on the same temporal reading. |
| Own: Zakon čl. 128 st. 5 ("javni upisnik", closed only "prije smrti") vs Pravilnik čl. 14 st. 1 and Uputstvo point 29 (after the death, only the court and notaries) | dropped | The law grants no one a right of access after the death. Arguing a contrario from "prije smrti" is too weak, and the bylaws use "javni upisnik" for a register they keep closed (Uputstvo points 3, 42), so the term marks status, not open access. |
| Own: Pravilnik čl. 27 st. 2 (contract data to each party) vs Uputstvo points 29–30 (after the death, only the court and notaries) | dropped | "mogu se dati" is the Commission's discretion, which the Uputstvo structures. No right of the surviving party is taken. |
| Own: Zakon čl. 128 st. 1, 3 (facts "evidentira se"; court, notaries and missions must deliver) vs Uputstvo points 24, 39, 43 (no entry without proof of the fee) | dropped | The obliged bodies can comply with both by paying. čl. 128 st. 2 leaves the rules of keeping the Register to the Pravilnik. Whether a fee needs a statutory basis is a legality question, not a collision. |
| Own: Pravilnik čl. 8 st. 2 tač. d (attorneys and other keepers "dostavljaju" notices of return etc.) vs Zakon čl. 128 st. 4 ("mogu") | dropped | The law says nothing about keepers or returns ("vraćanje" is not among the facts of čl. 128 st. 1), so the duty collides with no norm of the law. Whether a Pravilnik may impose it is a delegation question. |
| Own: čl. 243 st. 1 vs čl. 244 st. 1 ("drugo pravo": refer without interrupting) | dropped | The heading ("o drugom pravu na ostavinu") and čl. 207 read "drugo pravo" as a right from the estate other than the inheritance right, and čl. 243 st. 2 lists the inheritance-right questions. Used as doubt (1) in #2. |
| Own: čl. 244 st. 1 (legacy right: no interruption) vs čl. 245 st. 1 tač. b (object of a legacy: interruption) | dropped | The right to a legacy and its object are different questions. Where one fact decides both, čl. 245 tač. b is the specific rule. |
| Own: čl. 165 st. 2 (heir keeps the claim for ten years from the handover to Brčko) vs čl. 176 st. 1 (one year from knowledge, ten years from the death) | dropped | čl. 165 st. 2 is the special rule for an estate handed to the District after a public notice. |
| Own: čl. 140 st. 1 (assignment valid only with all descendants' consent) vs čl. 143 st. 1 (without consent, the parts count as gifts) | dropped | čl. 143 is the act's own consequence of missing consent (conversion into gifts). That is the long-standing reading of the same pair in the 1980 law model. |
| Own: čl. 66 st. 2, 67 ("ništav") vs čl. 68 (annulment by an interested person within time limits) | mechanical | The wording is that of nullity, but the regime is voidability. That is a matter of terms, not a collision. |
| Own: čl. 272 st. 3 (notary withholds delivery to registers until paid) vs čl. 248 st. 2 (the final decision goes to the tax authority and registers) | dropped | Settled by specialis for the notary. Pravilnik o nagradi čl. 6 st. 5 repeats čl. 272 st. 3. |
| Own: Pravilnik o nagradi čl. 8–12 (special fees, some by the Tarifa) vs Zakon čl. 271 st. 1 (one fee per procedure) | dropped | čl. 271 st. 2 leaves the special fees to the Pravilnik ("i sl."). Whether amounts may be referred on to the Tarifa (čl. 272 st. 1) is a delegation question, and the Tarifa is not in corpus/. |
| Own: Uputstvo point 40 (postage on top of the fee) vs Pravilnik čl. 28 | dropped | Postage is reimbursement of a cost, and čl. 28 st. 4 leaves payment to the President. |
| Own, mechanical | mechanical | čl. 87 "Ovaj zakon ne primjenjuje se" copies the Convention's "this Law" (it means the international-will rules). čl. 164 st. 3 names "neprijateljsku djelatnost", which is not a ground in čl. 163. čl. 60 repeats čl. 38. čl. 205 st. 3 cites čl. 264 where čl. 265 is meant. The heading of čl. 115 does not fit its text. čl. 182 st. 3 has "lica iz stava 1". Uputstvo point 3 has a contract "proglašen". |

### Quote check

Every quote was copied from `articles.jsonl` (the Uputstvo's points as "čl. N"). `check_drafts.py` prints "OK: 5 drafts pass".

### Drafts (G.json)

1. Register data before the testator's death: only with a notarially certified power of attorney (Zakon čl. 128 st. 5) vs to anyone the testator "posebno ovlastio" (Pravilnik čl. 27 st. 1, with čl. 18). Candidate, permission_conflict, law_vs_bylaw, low.
2. Interrupting the probate: no interruption for facts provable by public or publicly certified documents (čl. 243 st. 4) vs interruption over the composition of the estate unless provable by public documents (čl. 245 st. 1 tač. a, st. 2). Candidate, duty_conflict, intra_act, low.
3. Doubtful will: for the testamentary heir (čl. 109 st. 2) vs for the person burdened (čl. 109 st. 3). Rejected (specialis).
4. Former extramarital partner: no right (čl. 26 st. 3) vs equal to a spouse (čl. 9 st. 1, čl. 26 st. 2 tač. c). Rejected (definition čl. 9 st. 2).
5. Register extracts in the manual period: "samo elektronskim pristupom" (Pravilnik čl. 14 st. 1) vs Zakon čl. 231 st. 2 and Uputstvo point 37. Rejected (temporal scope; izvod vs ispis).

## Cluster H notes (MH-139): Brčko Zakon o vlasništvu i drugim stvarnim pravima (8/24), Zakon o registru zemljišta i prava na zemljištu (11/01 … 2/08), Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta BiH (26/04)

Before the leads, I read each act's meta.json and articles.jsonl. For the Zakon o vlasništvu and the ZRZ (in force part), I read every article. The Zakon o upisu has five articles.
- **Zakon o vlasništvu (ZV), 8/24.** This is the official consolidated text (11/01, 8/03, 40/04, 19/07, 26/21, 44/22). It came into force on 14 October 2001 (čl. 211), and čl. 211 also dates the amendments. The amending acts are not in corpus/, so I cannot tell which amendment brought which article (čl. 29a, 142a, 210a and 105–112 look inserted).
  - Scope (čl. 1): real rights, possession, and foreigners' rights in the District.
  - Transitional articles: čl. 204–210a. čl. 205–206 transform social and state property. čl. 207 sets temporal rules for acquisition and periods. čl. 209 says District real property is sold only by public competition, 'ako zakonom nije drugačije određeno', with an exception in st. 3. čl. 210 lists the laws repealed. čl. 210a keeps pending procedures under the old rules.
  - Apartment-building chapter VII: two layers. čl. 91–104 hold the older rules, which include unanimity for repairs (čl. 100). čl. 105–112 set a majority regime for managing the whole property.
- **Zakon o registru zemljišta (ZRZ).** Not consolidated; the corpus applies 1/03, 14/03, 19/07 and 2/08.
  - čl. 161–224 (the whole cadastre part) were repealed by 2/12 čl. 90 from 1 July 2012.
  - Scope (čl. 1): land register, entries, procedure, cadastre, and the electronic Registar.
  - Principles: čl. 5 (replaced by 14/03) says entry is the 'pretpostavka sticanja'. čl. 15 st. 2 says rights are acquired 'samo upisom … ako zakonom nije drugačije određeno'. čl. 93 bars extending time limits 'ako ovim zakonom nije drugačije određeno'.
  - Register procedure: Treći dio (čl. 225–259). čl. 259 applies the land register procedure 'shodno'.
  - Transitional articles: čl. 260–274. čl. 260 says the Registar applies only from a Pravosudna komisija decision. čl. 265 closes the old books then. čl. 266–268 convert social-property entries.
- **Zakon o upisu (26/04).** Not amended. It came into force eight days after publication (čl. 5). Scope (čl. 1): how real rights are entered on property 'koje su vlasništvo Brčko distrikta'. čl. 2 registers the District as owner, ex officio, on all property recorded as non-private. čl. 3 deletes the management and use entries. čl. 4 applies both to the cadastre.

All three are acts of one legal order and the same rank. FBiH and RS differences are not considered.

### Leads weighed (mh-137-property.md; mh-138-property-bylaws.md has no lead for these acts)

| Lead | Verdict | Reason |
|---|---|---|
| ZV čl. 146 item 1 (3 years non-use with objection) vs item 4 (10 years non-use) | dropped | These are two alternative grounds for a servitude to end. Neither says the servitude continues. It ends on whichever ground is met first. With an objection, that is after 3 years. Item 1 cannot be read to mean that non-use without an objection never ends a servitude. |
| ZV čl. 140 st. 2–3 and čl. 141 st. 2–3 print the same rule; čl. 141 st. 3 says 'stavom 1' | mechanical | The rule is duplicated word for word, so nothing collides. St. 3 should refer to st. 2. |
| ZV wrong references: čl. 18 st. 3, 122 st. 2 ('člana 152', meant čl. 121), 169 st. 2, 172 st. 3, 183 st. 3; 'prava vlasništva' in čl. 84 st. 1 and 181 st. 3 | mechanical | These are reference and term slips for the linter. No norm is in doubt once the intended provision is read. |
| ZV čl. 209 st. 1 (public competition only) vs čl. 166 st. 6 (buying a District flat under a special law) | dropped | Settled by the express clause in čl. 209 st. 1, 'ako zakonom nije drugačije određeno'. čl. 166 st. 6 sends the purchase to 'posebni zakon', which is such a law. The question is the content of that special law (not in corpus/), not this act. |
| ZV čl. 207 st. 3 (running periods continue) vs st. 4 (possession before the law not counted) | rejected (#4) | Settled by specialis. St. 4 covers only adverse possession of real property. St. 3 governs every other period. |
| ZRZ čl. 93 (no extension unless the Law provides) vs čl. 60 st. 1 (the court may extend) | dropped | Settled by čl. 93's own clause, 'ako ovim zakonom nije drugačije određeno'. čl. 60 st. 1, 102 st. 4 and 103 st. 2 are the extensions the Law provides. |
| ZRZ čl. 124 st. 1 (15 days) vs čl. 256 st. 2, 257 st. 3 (8 days) with čl. 259 | dropped | Settled by specialis. čl. 256–257 govern appeals in the Register procedure. čl. 259 applies the land register rules only 'shodno', so only where the Register part is silent. The two procedures also serve different books: the land register is closed when the Registar opens (čl. 260, 265). |
| ZRZ čl. 237 st. 2 (mortgages over 30 years old not carried over) vs čl. 139–142 (amortisation on request after notice) | dropped | The two sets cover different situations and bodies. čl. 237 st. 2 binds the Vijeće when it sets up the Register (čl. 227–242), and čl. 240 and 242 give the creditor a lawsuit. čl. 139–142 give the owner a procedure in the ordinary land register. Neither says the other route is closed. Each can be honoured in its own procedure, and čl. 237 is the special rule for setting up the Register. |
| ZRZ čl. 229 st. 2–3 (gradonačelnik proposes Vijeće members) after 19/07 and 2/08 | dropped | No collision. 19/07 left the gradonačelnik in other provisions too (čl. 185, 187, 188 as amended), so the office still exists. 2/08 deleted only a definition in čl. 167, which was later repealed. At most it is mechanical: the term is now undefined. |
| ZRZ čl. 227 st. 1 tač. 1–2 cite čl. 182–200, repealed by 2/12 | mechanical | These are dead references. The cadastre work is now done under 2/12, which is not ingested. |

### Pairs I found myself

| Pair | Verdict | Reason |
|---|---|---|
| ZV čl. 100 st. 1 (repairs of common parts only by agreement of all unit owners) vs čl. 112 st. 4 with čl. 106 (the manager follows the majority in regular administration, which includes regular maintenance), and čl. 105 st. 1 / 58 st. 1 | candidate (#1) | Witness: a leaking roof, and a 60 % majority instructs the manager to repair it. No priority rule clearly settles it. The doubts are in the draft. |
| ZRZ čl. 5 st. 1 (entry is a prerequisite of acquisition) vs ZV čl. 29a, 35 st. 1, 40 (ownership outside the register) | rejected (#2) | Settled by specialis. The ZRZ's own čl. 15 st. 2, 41 st. 2 and 95 st. 3 assume ownership outside the register. |
| ZV čl. 205 st. 1 and 5, ZRZ čl. 266 st. 1 vs Zakon o upisu čl. 2–3 | rejected (#3) | čl. 205 st. 1 yields expressly to a special law. 26/04 is both special and later. Superior-law questions and the 40/04 amendment are left open in the record. |
| ZRZ čl. 266 st. 1 (management entries become ownership of the holders) vs ZV čl. 205 st. 1 second sentence, st. 3 (agricultural and forest land goes to the District) | dropped | Settled by specialis and by 'u skladu sa zakonom' in čl. 266 st. 1. 26/04 has since deleted such entries anyway. |
| ZRZ čl. 40 (entry only against the registered predecessor, with consent) vs Zakon o upisu čl. 2 (ex officio entry) | dropped | 26/04 is a later special law, and ZRZ čl. 92 st. 1 itself allows ex officio action 'kada je to zakonom određeno'. |
| ZRZ čl. 24 st. 2 (a sub-folio 'otvoriće se' for a share tied to unit ownership) vs čl. 20 st. 2, 143 st. 5 (sub-folio on request) | dropped | Both can be honoured. čl. 20 and 143 say a sub-folio opens on request. They do not forbid opening one otherwise. |
| ZRZ čl. 263 st. 2 (pending registrations under the new law) vs ZV čl. 210a (pending procedures under the old rules) | dropped | Settled by specialis: čl. 263 st. 2 covers registration requests only. The cases date from 2001. |
| ZRZ čl. 128 (cancellation action, no time limit against the registered person) vs ZV čl. 36 st. 3 (3 years) | dropped | Settled by čl. 128 st. 1's own clause, 'ako zakonom nije drukčije određeno'. Against later good-faith acquirers, both laws leave the čl. 128 st. 2 periods in place. |
| ZV čl. 60 st. 1 (leasing the whole thing needs all co-owners) vs čl. 106 last indent (leasing units in a building is regular management) | dropped | Settled by čl. 105 st. 1 ('ako ovim zakonom nije drugačije određeno') and specialis. |
| ZV čl. 99 st. 1 (a unit owner alters his own part) vs čl. 100 st. 1 ('prepravke na zgradi' need all) | dropped | Settled by specialis. čl. 99 st. 1 covers alterations that leave other parts and the common parts untouched. |
| ZV čl. 55 st. 2 (co-owners' statutory pre-emption) applied to the sale of a flat (čl. 91 st. 4, 93) | dropped | Odd in result, but no norm says flats pass free of it, so nothing collides. This is policy. |
| ZV čl. 55 st. 2 vs čl. 79 st. 4 (two pre-emption holders for one co-owned plot under a building right) | dropped | It is doubtful that selling a share is a 'prodaja zemljišta'. Even if it is, two rights to buy are claims, not duties on the seller that cannot both be met. |
| ZRZ čl. 116 st. 3 (if those sent to litigation do not sue, an agreement to the correction is presumed, for the side that asked for it) | dropped | A drafting slip, not a conflict. It fits none of the defect kinds (no express purpose clause for inverted_rule). |
| ZRZ čl. 61 st. 1 garbled ('Ako sea ne opravlice'); čl. 267 st. 2 cites čl. 259 | mechanical | Text and reference slips. |

Three things I could not read. First, the amending acts of the ZV (8/03 … 44/22), so I cannot say which amendment introduced čl. 29a, 105–112 or 207 st. 4. Second, the 1/03, 14/03, 19/07 and 2/08 texts themselves; I relied on the corpus build's application of them. Third, 2/12 (the cadastre law), which is not ingested.
