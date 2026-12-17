import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0180, cross-check (MH-436)

Second formalization, written without reading `BihLaw.Findings.Bih0180` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-vodjenju-podataka-u-maticnoj-evidenciji-i-izgledu-sadrzaju-i-postupku-izdavanja-i-upotrebe-elektronske-zdravstvene-kartice/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 26 is as 93/22 enacted it, neither amending law
touches it):

* čl. 26 st. 1: "Licu kojem je utvrđeno svojstvo osiguranog lica u obaveznom zdravstvenom osiguranju
  Fond izdaje elektronsku zdravstvenu karticu".
* čl. 26 st. 3: "Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
  zdravstvene kartice."
* čl. 26 st. 4: "Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja
  zdravstvene kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice."
* čl. 26 st. 5: the Fund's Management Board, with the minister's consent, "pravilnikom propisuje
  postupak … izdavanja i upotrebe zdravstvene kartice" (not who pays).
* čl. 106: the Fund may earn income "po osnovu usluge izdavanja/zamjene zdravstvene kartice iz člana
  26."; čl. 113 st. 3: until the card is issued, an insured person without one uses the old insurance
  document. Neither makes an exception to st. 4.

**The bylaw.** Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној
евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25), adopted by the Fund's
Management Board under ZZO čl. 26 st. 5:

* čl. 2: "Осигураник" and "Осигурано лице" defined as in the law (the insured person is the osiguranik
  and his family members and others insured under the law).
* čl. 26 st. 1: "Трошкове издавања здравствене картице сноси осигураник, у случају издавања здравствене
  картице за осигураника и у случају издавања здравствене картице за осигурано лице, а трошкове
  издавања прве здравствене картице за сва осигурана лица сноси Фонд."
* čl. 26 st. 2–4: a new card after cancellation of a damaged, stolen or lost card or after a change of
  personal data is paid by the insured person (10 KM, st. 4); st. 3 charges the costs "из ст. 1. и 2."
  at actual cost.

**The collision.** The Fund issues an insured osiguranik his first electronic health card. ZZO čl. 26
st. 3–4 has the osiguranik bear the cost, charged at the actual cost of making the card; Pravilnik
čl. 26 st. 1 (second clause) has the Fund bear it. Who bears one cost is one conduct: no conduct
honours both. A bylaw against its law, neither yielding: genuine (`conflict`); the law is applied
(`law_prevails`). The same holds for a family member's first card (`conflict_familyMember`).

**Readings.**

* "прве здравствене картице за сва осигурана лица" is read as the first card issued to each insured
  person. Read as the initial issue of cards to everyone insured when the card system started, it
  still covers the witness (a person insured then, receiving a first card), so the conflict does not
  depend on the reading.
* The law's duty is "snosi osiguranik" with "naplaćuju u visini stvarnih troškova" (st. 3 with st. 4):
  compliance is the osiguranik paying the actual cost. The bylaw's duty is the Fund bearing the cost.
  The conduct records who pays and how much is charged.
* The law's st. 4 covers every issue of a card to a person whose status as insured was established
  (st. 1), for the osiguranik and for any other insured person; it has no first-card exception. The
  bylaw's replacement cases (st. 2) are not in issue: the witness is a first card.
* No clause of the law lets the rulebook depart from st. 4 (st. 5 delegates the procedure, not the
  cost), and the rulebook claims no priority: no `yields`/`overrides`.
-/

namespace BihLaw.Findings.Bih0180CrossCheck

open BihLaw

/-- For whom the card is issued. -/
inductive Holder where
  /-- the osiguranik himself -/
  | osiguranik
  /-- another insured person: a family member or member of the household of the osiguranik, or
  another person insured under the law (Pravilnik čl. 2 st. 2) -/
  | otherInsuredPerson
  deriving Repr, DecidableEq

/-- The Fund issues an electronic health card. -/
structure Situation where
  /-- the person's status as insured was established (ZZO čl. 26 st. 1) -/
  insuredStatusEstablished : Bool
  holder : Holder
  /-- it is the person's first health card -/
  firstCard : Bool
  /-- a new card after cancellation of a damaged, stolen or lost card, or after a change of personal
  data (Pravilnik čl. 26 st. 2) -/
  replacement : Bool
  deriving Repr, DecidableEq

/-- Who bears the cost of issuing the card. -/
inductive Payer where
  | fund
  | osiguranik
  | holderOrRepresentative
  deriving Repr, DecidableEq

/-- What is charged. -/
inductive Charge where
  | actualCost
  | flat10KM
  | nothing
  deriving Repr, DecidableEq

structure Conduct where
  payer : Payer
  charge : Charge
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 4 with st. 3 (and st. 1). Conditions: a card issued to a person "kojem je utvrđeno
svojstvo osiguranog lica", "u slučaju izdavanja zdravstvene kartice za osiguranika, i u slučaju
izdavanja zdravstvene kartice za osigurano lice" (every holder). Duty: "Troškove izdavanja zdravstvene
kartice snosi osiguranik", "naplaćuju u visini stvarnih troškova izrade". -/
def osiguranikPays : Norm Situation Conduct :=
  { source := zzoSrc "čl. 26 st. 4; čl. 26 st. 3",
    scope := fun s => s.insuredStatusEstablished = true ∧
      (s.holder = .osiguranik ∨ s.holder = .otherInsuredPerson),
    deontic := .duty fun _ c => c.payer = .osiguranik ∧ c.charge = .actualCost }

/-- Pravilnik čl. 26 st. 1, second clause. Conditions: "прве здравствене картице", "за сва осигурана
лица" (every holder whose status as insured was established). Duty: "трошкове … сноси Фонд". -/
def fundPaysFirst : Norm Situation Conduct :=
  { source := pravSrc "čl. 26 st. 1",
    scope := fun s => s.insuredStatusEstablished = true ∧ s.firstCard = true,
    deontic := .duty fun _ c => c.payer = .fund }

/-- The witness: the first card of an osiguranik whose status as insured was established. -/
def witness : Situation :=
  { insuredStatusEstablished := true, holder := .osiguranik, firstCard := true,
    replacement := false }

theorem clash (s : Situation) :
    Deontic.Clash osiguranikPays.deontic fundPaysFirst.deontic s := by
  intro c ⟨⟨h1, _⟩, h2⟩
  have : Payer.osiguranik = Payer.fund := h1.symm.trans h2
  cases this

theorem collide : Collide osiguranikPays fundPaysFirst witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash witness⟩

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled osiguranikPays fundPaysFirst ∧ ¬ Settled fundPaysFirst osiguranikPays :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails osiguranikPays fundPaysFirst witness :=
  (superior_beats_posterior (a := osiguranikPays) (b := fundPaysFirst) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The Fund issues an insured osiguranik his first electronic health card. ZZO čl. 26 st. 3–4 has
the osiguranik bear its cost, charged at actual cost; Pravilnik čl. 26 st. 1 has the Fund bear the
cost of every insured person's first card. -/
theorem conflict : GenuineConflict osiguranikPays fundPaysFirst :=
  ⟨witness, collide, unsettled⟩

/-- The same for the first card of a family member of the osiguranik. -/
theorem conflict_familyMember : GenuineConflict osiguranikPays fundPaysFirst :=
  ⟨{ witness with holder := .otherInsuredPerson },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash _⟩,
    unsettled⟩

/-- Control: for any card but the first the bylaw's clause does not govern, so there is no
collision. -/
theorem no_collision_not_first (s : Situation) (h : s.firstCard = false) :
    ¬ Collide osiguranikPays fundPaysFirst s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih0180CrossCheck
