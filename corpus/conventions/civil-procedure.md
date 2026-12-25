# Norm conventions: civil procedure law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Civil procedure (MH-2019, the FBiH Zakon o parničnom postupku) names the **persons of the proceedings** so: `court (sud)`, `judge (sudija)`,
  `single judge (sudija pojedinac)`, `judicial associate (stručni saradnik)` (not the advocates' associate), `panel (vijeće)`, `first-instance court (prvostepeni sud)` and
  `second-instance court (drugostepeni sud)` only where the article says so, `cantonal court (kantonalni sud)`, `Supreme Court of the Federation (Vrhovni sud Federacije)`,
  `court to which the case was passed (sud kome je predmet ustupljen)`; `plaintiff (tužilac)`, `defendant (tuženi)`, `party (stranka)` (one of them), `parties (stranke)` (both, or
  whoever of them is concerned). `court (sud)` includes the first-instance court and the judge: compare their norms. A passive sentence only the court can carry out has `court (sud)`.
  `this Law` stands for definitions, fictions and effects.
- **Two vocabularies, one thing.** The text of 53/03 and the articles 98/15 wrote use different words. The norm has one English word for both and the quote keeps the printed one:
  'osoba' / 'lice' `person`; 'nije dopuštena' / 'nije dozvoljena' as below; 'neblagovremen' / 'nepravovremen' `late`; 'sudjelovati' / 'učestvovati' `take part`; 'dejstvo' / 'učinak' `effect`;
  'uvjeti' / 'uslovi' `conditions`. No difference in meaning, and no conflict, follows from the word alone.
- **First paragraph without a number** beside a printed "(2)" (98/15 added the second): it is cited `čl. 25`, id `#cl-25`, since `check_norms.py` finds no `st. 1` there; the second is `čl. 25 st. 2`. The
  law's own references call the first one 'stav 1.'. A `refs` entry to it is written `čl. 25`.
- **Appeals.** 'Nije dopuštena (dozvoljena) posebna žalba' is a `prohibition` for `parties (stranke)`: "bring a separate appeal (posebna žalba) against …"; the decision can still be challenged in the
  appeal against the final decision (čl. 233 st. 2). 'Nije dopuštena žalba' is "appeal (žalba) against …", with no such way left. Never write one for the other.
- **Jurisdiction** is a `competence` with the kind in the addressee: `court of general territorial jurisdiction (sud opće mjesne nadležnosti)`, `court of elective territorial jurisdiction (sud nadležan pored suda
  opće mjesne nadležnosti)`, `court of exclusive territorial jurisdiction (isključivo mjesno nadležan sud)`; the connecting fact is in `action`, the kind of dispute in `conditions`. An elective court beside
  the general one is no conflict; an exclusive one beside another is.
- **Modality.** 'Smatrat će se da' (a fiction) is a `definition` of `this Law`, the facts it follows from in `conditions`. 'Može … samo ako' for the court or a party is a `permission` with the conditions, 'ne može' a
  `prohibition` with "unless …". 'Nije vezan' is a `definition`, 'nije dužan' a `permission` not to act. What a submission or a decision contains, and each ground on which the court must reject the claim, is one
  `obligation` per list item (the lead-in has no norm of its own when its items carry its words); reasons listed for a permission are `definition`s on their items. A right with a last moment ('može … najkasnije') is a `permission`.
- **'U pravilu'** is always the condition "as a rule (u pravilu)": such a time limit is not strict, and passing it breaks no duty by itself.
- English words kept apart: `tužba` claim, `tužbeni zahtjev` / `zahtjev` request, `podnesak` submission, `odgovor na tužbu` reply to the claim, `protivtužba` counterclaim, `preinaka tužbe` amendment, `povlačenje` withdrawal, `odricanje`
  waiver, `priznanje` admission; `rješenje` decision, `presuda` judgment; `odbaciti` reject (inadmissible), `odbiti` refuse; `obustaviti` discontinue, `zastati` stay, `ukinuti` annul; `pripremno ročište` preparatory hearing, `glavna rasprava` main
  trial, `odgoda` postpone (before the hearing), `odlaganje` adjourn (once begun), `nastavak` continuation on the next working day; `stvarna` / `mjesna nadležnost` subject-matter / territorial jurisdiction; `sudska nagodba` court settlement.
- Value keys besides deadlines: `count`, `count_max`, `order` (the order of the main trial), `adjournment_days_max`, `duration_years_min` with `period_from`. `deadline_from` ends in "(counted back)" where the period runs before the event
  ('najkasnije osam dana prije ročišta'). A second, outer limit in one paragraph is `deadline_years` with `deadline_years_from` beside `deadline_months` with `deadline_from` (čl. 92 st. 3).
- Evidence, judgments and appeals (MH-2021, čl. 122–235 of the same law). More **persons**: `requested court (zamoljeni sud)` in `action`, `witness`, `expert witness`, `third person (treća osoba)`, `appellant (žalitelj)` (also 'žalilac', 'podnosilac žalbe'),
  `opposing party (protivna stranka)`, `reporting judge (sudija izvjestitelj)`, `president of the panel (predsjednik vijeća)`, `member of the panel (član vijeća)`, `judge of the first-instance court (sudija prvostepenog suda)`.
- **Grounds of appeal and powers on appeal.** Each absolutely essential breach (čl. 209 st. 2) is a `definition` of `this Law` with the breach in `conditions`; each ground for annulling or modifying the judgment (čl. 227 st. 1, 229) is an `obligation` of the
  second-instance court with the lead-in's conditions repeated on the item; the list of what it can do (čl. 224, 235) is a `permission` per item. 'Samo jednom' is a `prohibition` with "more than once" and `count_max`.
- **Appeal and enforcement.** 'Žalba … (ne) zadržava izvršenje' is a `definition` of `this Law`. A time limit that runs from giving the judgment or from its delivery gives two norms, told apart by the condition "the judgment is (not) delivered under the provisions on delivery".
- More English words: `ukinuti` annul, `preinačiti` modify, `potvrditi` confirm (a judgment); `odustati od žalbe` withdraw, `odreći se prava na žalbu` waive; `pravomoćna` final, `konačna odluka` final decision (the one that ends the instance: the Bosnian word is added);
  `uviđaj` inspection, `vještačenje` expert examination, `nalaz i mišljenje` finding and opinion, `osiguranje dokaza` securing evidence, `izreka` operative part, `presuda zbog propuštanja` default judgment, `presuda na osnovu priznanja` / `odricanja` judgment on the basis of admission / waiver.
- Revision, reopening, security measures, representatives, submissions and delivery (MH-2022, čl. 236–356 of the same law). More **persons**: `Supreme Court of the Federation (Vrhovni sud Federacije)` also for 'revizijski sud' (čl. 238), `proposer of the reopening (predlagač)`,
  `proposer of the security measure (predlagač osiguranja)`, `opponent of the security measure (protivnik osiguranja)` ("the proposer", "the opponent" in `action`), `statutory representative (zakonski zastupnik)`, `temporary representative (privremeni zastupnik)`,
  `proxy (punomoćnik)`, `advocate (advokat)`, `server of documents (dostavljač)`, `recipient (primalac)`, `submitter (podnositelj)`, `president of the court (predsjednik suda)`.
- **Extraordinary remedies.** Each ground of a revision or a reopening is a `permission` of the party on its item; each starting day of one time limit (čl. 257 st. 1) is an `obligation` with its own `deadline_from`. A value threshold under which a remedy is excluded is
  `amount_max_km` on the `prohibition`, one norm per threshold. A reference that seems wrong stays in `refs` as printed, beside the paragraph meant, and `conditions` says "(as printed; …)".
- **Security measures.** Each measure the court can order is a `permission` of the court on its item, with the kind of claim secured in `action`; the conditions of ordering are cumulative ('i') and each item says so.
- **Delivery.** What the server does on the spot has the server as addressee, a choice of the way of delivery the court. When delivery 'smatra se obavljenom' is a `definition` of `this Law` with `period_days` and `period_from`: never a deadline, so the 15 days of the notice board are
  not compared with a time limit for acting. A period that a duty lasts (a proxy after resigning) is `duration_days` with `period_from`; the limitation period of a claim is `limitation_years`.
- More English words: `revizija` revision, `ponavljanje postupka` reopening, `povrat u prijašnje stanje` restoration to the previous state, `mjera osiguranja` security measure, `jemstvo` guarantee, `predbilježba` preliminary entry, `punomoć` power of attorney (`opozvati` revoke, `otkazati` resign),
  `dostava` delivery, `dostavnica` delivery receipt, `oglasna ploča` notice board, `pretinac` box, `prekinuti` interrupt, `staviti van snage` set aside, `parnična sposobnost` litigation capacity.
