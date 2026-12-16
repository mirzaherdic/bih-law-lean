import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0127, cross-check (MH-333)

Second formalization, written without reading `BihLaw.Findings.Bih0127` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/` (13/24, no
amendment) and `corpus/state/pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(8/26, no amendment).

**The texts.**

* Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH
  13/24) čl. 44: "Notari, advokati i advokatska društva dužni su FOO-u u roku od osam dana od dana
  ovjere ili obrade, u skladu s članom 46. ovog zakona, dostaviti informacije i podatke: a) za svaki
  sačinjeni kupoprodajni ugovor o prometu nekretnina u vrijednosti od 30.000 KM ili više; b) za svaki
  sačinjeni ugovor o pozajmici u vrijednosti od 30.000 KM ili više; c) za svaku ispravu sačinjenu s
  ciljem prijenosa prava upravljanja i raspolaganja imovinom."
* čl. 5 st. 1 tač. o) 4): notaries, lawyers and law firms are obliged entities "ako učestvuju, bilo
  da djeluju u ime svog klijenta bilo za svog klijenta, u bilo kojoj vrsti finansijskih transakcija
  ili transakcija koje uključuju nekretnine ili pružaju pomoć u planiranju ili provođenju transakcija
  za svoje klijente u vezi s: … 2. upravljanjem novcem, vrijednosnim papirima ili drugom imovinom
  klijenta, …".
* Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti
  (Službeni glasnik BiH 8/26; Council of Ministers, under čl. 101 st. 1 of the Law) čl. 34 st. 1:
  "Pored isprava iz člana 44. tač. a) i b) Zakona, notari, advokati i advokatska društva su dužni, u
  smislu člana 44. tačka c), dostaviti FOO sve isprave sačinjene s ciljem prenosa prava upravljanja i
  raspolaganja imovinom i to: a) isprave kojima je cilj poklon novca u iznosu ili protivvrijednosti
  od 30.000 KM ili više; b) isprave kojima je cilj prenos članskog udjela u privrednim društvima bez
  obzira na visinu kapitala društva; c) isprave kojima je cilj prenos prava upravljanja ili
  raspolaganja imovinom privrednog društva."
* čl. 34 st. 2: where there is suspicion of money laundering or terrorist financing, "notar je dužan
  FOO dostaviti informacije i podatke prilikom preduzimanja notarske obrade isprava … i u svim drugim
  situacijama".

**The collision.** A lawyer, acting for a client, draws up a contract by which the client gives
9 000 KM in money to another person. It is a document "sačinjena s ciljem prijenosa prava upravljanja
i raspolaganja imovinom": the Pravilnik itself counts a gift of money among such documents (st. 1
tač. a, "u smislu člana 44. tačka c)"). The Law requires the lawyer to report it to the FIU within
eight days ("za svaku ispravu"); the Pravilnik, which lists "i to" the documents of tač. c to be
delivered, takes in gifts of money only from 30 000 KM, so it leaves the lawyer free not to report
this one. A bylaw against its law (different ranks, no clause either way): genuine (`conflict`).

**Readings.**

* *"i to" closes the list.* "sve isprave … i to: a) … b) … c) …" names which documents of tač. c are
  to be delivered; read so, a document outside a) to c) need not be delivered under the Pravilnik,
  which is a permission not to report (`pravilnik`). Read as examples, the Pravilnik would add
  nothing to tač. c and there would be no collision; but then the threshold "od 30.000 KM ili više"
  in tač. a would be pointless, since every gift of money would be reported anyway.
* *Who is bound.* Both texts name "notari, advokati i advokatska društva"; the conditions on which
  they are obliged entities (čl. 5 st. 1 tač. o) 4)) are encoded in both norms alike
  (`participates`). The witness's lawyer drafts the gift for the client, taking part in a financial
  transaction connected with the management of the client's money.
* *St. 2 of čl. 34.* It binds notaries only and only on suspicion, an open term (`suspicion`); it is
  an `Exception` to the permission for notaries. The witness is a lawyer, so the theorem does not
  rest on it. čl. 45 of the Law (lawyers representing clients in proceedings) exempts from čl. 42,
  not from čl. 44.
* *Documents of tač. a and b.* The Pravilnik's permission does not reach them ("Pored isprava iz
  člana 44. tač. a) i b)"); they are kept out of its scope (`pointAOrB`).
-/

namespace BihLaw.Findings.Bih0127CrossCheck

open BihLaw

/-- A document drawn up, certified or processed by a notary, lawyer or law firm. -/
structure Situation where
  /-- made by a notary, a lawyer or a law firm -/
  professional : Bool
  /-- made by a notary (čl. 34 st. 2 binds notaries only) -/
  notary : Bool
  /-- čl. 5 st. 1 tač. o) 4): it takes part, for or on behalf of its client, in a transaction of the
  kinds listed there -/
  participates : Bool
  /-- čl. 44: the document was drawn up ("sačinjena"), certified or processed by it -/
  madeByIt : Bool
  /-- čl. 44 tač. c: "s ciljem prijenosa prava upravljanja i raspolaganja imovinom" -/
  transferAim : Bool
  /-- čl. 44 tač. a or b: a sale contract of real property or a loan contract of 30 000 KM or more -/
  pointAOrB : Bool
  /-- Pravilnik čl. 34 st. 1 tač. a: its aim is a gift of money -/
  moneyGift : Bool
  /-- the gift's amount or counter-value, in KM -/
  giftKM : Nat
  /-- tač. b: its aim is the transfer of a share in a company -/
  shareTransfer : Bool
  /-- tač. c: its aim is the transfer of the right to manage or dispose of a company's property -/
  companyPropertyTransfer : Bool
  deriving Repr, DecidableEq

/-- What the professional does with the document. -/
structure Conduct where
  /-- delivers the document, or the information and data on it, to the FIU (within eight days) -/
  reported : Bool
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def bylaw (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- Pravilnik čl. 34 st. 2. -/
def suspicion : OpenTerm Situation :=
  { term := "Ako postoji sumnja da se radi o pranju novca ili finansiranju terorističkih aktivnosti ili finansiranju širenja oružja za masovno uništenje",
    source := bylaw "čl. 34 st. 2",
    decidedBy := "the notary, under the FIU's and the supervisors' review",
    why := "suspicion is the notary's own assessment (helped by the list of indicators, Law čl. 42); no formal test" }

/-- Pravilnik čl. 34 st. 2: a notary with a suspicion must report "u svim drugim situacijama". -/
def notarySuspicion : Exception Situation :=
  { source := bylaw "čl. 34 st. 2", holds := fun s => s.notary = true ∧ suspicion.Holds s }

/-- Law čl. 44 tač. c (with čl. 5 st. 1 tač. o) 4)). Conditions: a notary, lawyer or law firm that is
an obliged entity, a document it drew up, certified or processed, "s ciljem prijenosa prava
upravljanja i raspolaganja imovinom". Duty: "dužni su FOO-u … dostaviti informacije i podatke …
za svaku ispravu". -/
def lawDuty : Norm Situation Conduct :=
  { source := law "čl. 44 tač. c",
    enacted := 20240227,
    scope := fun s => s.professional = true ∧ s.participates = true ∧ s.madeByIt = true ∧
      s.transferAim = true,
    deontic := .duty fun _ c => c.reported = true }

/-- Pravilnik čl. 34 st. 1, read as a closed list ("i to"). Conditions: the same professional and
document as čl. 44 tač. c, not one of tač. a or b of the Law ("Pored isprava iz člana 44. tač. a) i
b)"), and none of the Pravilnik's a) (a gift of money of 30 000 KM or more), b) (a share transfer),
c) (a transfer of a company's property). Permission: not to deliver it. Exception: st. 2. -/
def pravilnik : Norm Situation Conduct :=
  { source := bylaw "čl. 34 st. 1",
    enacted := 20260211,
    scope := fun s => s.professional = true ∧ s.participates = true ∧ s.madeByIt = true ∧
      s.transferAim = true ∧ s.pointAOrB = false ∧
      ¬ (s.moneyGift = true ∧ 30000 ≤ s.giftKM) ∧ s.shareTransfer = false ∧
      s.companyPropertyTransfer = false,
    exceptions := [notarySuspicion],
    deontic := .permission fun _ c => c.reported = false }

/-- A lawyer drafts, for a client, a contract giving 9 000 KM in money. -/
def witness : Situation :=
  { professional := true, notary := false, participates := true, madeByIt := true,
    transferAim := true, pointAOrB := false, moneyGift := true, giftKM := 9000,
    shareTransfer := false, companyPropertyTransfer := false }

theorem collide : Collide pravilnik lawDuty witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl, ?_, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨false⟩, rfl, ?_⟩⟩
  · intro ⟨_, h⟩
    exact absurd h (by decide)
  · intro e he
    simp [pravilnik] at he
    subst he
    intro ⟨h, _⟩
    cases h
  · intro h
    cases h

/-- A bylaw against its law: different ranks, neither yields, so no reconciling rule decides it. -/
theorem unsettled : ¬ Settled pravilnik lawDuty ∧ ¬ Settled lawDuty pravilnik :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The lawyer who drafted a 9 000 KM gift of money for a client must report it under čl. 44 tač. c
of the Law (the Pravilnik itself counts gifts of money among the documents of tač. c), and the
Pravilnik, which takes in gifts of money only from 30 000 KM, leaves the lawyer free not to. -/
theorem conflict : GenuineConflict pravilnik lawDuty :=
  ⟨witness, collide, unsettled⟩

/-- The Law is applied where they collide (*lex superior*): the Pravilnik is unlawful there. -/
theorem law_prevails : Prevails lawDuty pravilnik witness := by
  refine ⟨collide.2.1, collide.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion (hp.2.1 : Rank.bylaw = Rank.law)
  | posterior => exact Rank.noConfusion (hp.2.1 : Rank.bylaw = Rank.law)
  | express =>
    rcases hp with h | h
    · exact h
    · exact Rank.noConfusion (h.2.2 : Rank.bylaw = Rank.law)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih0127CrossCheck
