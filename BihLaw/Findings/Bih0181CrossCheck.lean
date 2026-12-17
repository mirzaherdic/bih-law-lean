import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0181, cross-check (MH-442)

Second formalization, written without reading `BihLaw.Findings.Bih0181` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-vodjenju-podataka-u-maticnoj-evidenciji-i-izgledu-sadrzaju-i-postupku-izdavanja-i-upotrebe-elektronske-zdravstvene-kartice/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 26 as 93/22 enacted it, neither amending law
changes it):

* čl. 26 st. 1: "Licu kojem je utvrđeno svojstvo osiguranog lica u obaveznom zdravstvenom osiguranju
  Fond izdaje elektronsku zdravstvenu karticu (u daljem tekstu: zdravstvena kartica)".
* čl. 26 st. 3: "Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
  zdravstvene kartice."
* čl. 26 st. 5: the rulebook prescribes "postupak utvrđivanja svojstva osiguranog lica, vođenje podataka
  u matičnoj evidenciji i izgled, sadržaj i postupak izdavanja i upotrebe zdravstvene kartice" (the
  procedure, not the price).
* čl. 106: the Fund may earn income "po osnovu usluge izdavanja/zamjene zdravstvene kartice iz člana
  26. ovog zakona": the law counts the replacement of a card as a case of čl. 26.

**The bylaw.** Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној
евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25; not consolidated, amendments
applied in `corpus/`), adopted by the Fund's Management Board under ZZO čl. 26 st. 5:

* čl. 26 st. 2: "Трошкове израде нове картице након поништавања оштећене, украдене или изгубљене
  картице или у случају промјене личних података сноси осигурано лице или његов законски заступник."
* čl. 26 st. 3: "Трошкове издавања здравствене картице из ст. 1. и 2. овог члана Фонд наплаћује у
  висини стварних трошкова израде здравствене картице." (the bylaw itself counts the new card of st. 2
  as an "издавање").
* čl. 26 st. 4 (added by 52/25, in force 1 July 2025): "Трошкове израде нове картице у случају из става
  2. овог члана Фонд наплаћује у износу од 10 КМ."
* čl. 28 st. 1–2: a change of personal data, and theft, loss or damage of the card, are reported to the
  Fund; the card is cancelled and a new one requested.

**The collision.** An insured person's card is lost; it is cancelled and the Fund makes a new one. The
law has the Fund charge the actual cost of making the card; the bylaw has it charge 10 KM. Both fix
the one amount charged, so wherever the actual cost is not exactly 10 KM no charge honours both
(`conflict_iff`). A bylaw against its law, neither yielding: genuine (`conflict`); the law is applied
(`law_prevails`).

**Readings.**

* "Troškovi izdavanja zdravstvene kartice" (ZZO st. 3) covers every card the Fund issues under st. 1,
  the new card after cancellation included: st. 3 draws no line between a first and a later card,
  čl. 106 names "izdavanja/zamjene zdravstvene kartice iz člana 26.", and the bylaw's own st. 3 calls
  the costs of st. 2 costs of "издавања".
* "naplaćuju u visini stvarnih troškova" and "наплаћује у износу од 10 КМ" each fix the amount charged;
  the conduct is that amount, in fening.
* The actual cost of making a card is a fact the corpus does not give. The collision needs it to differ
  from 10 KM; the witness takes 12 KM only for illustration, and `conflict_iff` shows the collision is
  exactly the cases where the actual cost is not 1.000 fening. If the Fund's actual cost were exactly
  10 KM, the two would agree in fact.
* Inside the bylaw, st. 4 also departs from st. 3; that is one act's later special paragraph against
  its general one and is not the claim here.
* No clause of the law lets the bylaw set another price (st. 5 delegates the procedure; čl. 106 is about
  the use of the income), and the bylaw claims no priority: no `yields`/`overrides`.
* Both norms govern together from 1 July 2025 (52/25 čl. 2, "ступа на снагу 1. јула 2025. године"); the
  law's čl. 26 has governed unchanged since 93/22 entered into force. Not dated in Lean: one witness day
  after 1 July 2025 lies in both windows.
-/

namespace BihLaw.Findings.Bih0181CrossCheck

open BihLaw

/-- The Fund issues an electronic health card to a person. -/
structure Situation where
  /-- the person's status as insured was established (ZZO čl. 26 st. 1) -/
  insuredStatusEstablished : Bool
  /-- a new card after cancellation of a damaged, stolen or lost card, or after a change of personal
  data (Pravilnik čl. 26 st. 2) -/
  newCardAfterCancellationOrDataChange : Bool
  /-- the actual cost of making the card ("стварних трошкова израде"), in fening -/
  actualCostFening : Nat
  deriving Repr, DecidableEq

/-- What the Fund charges for the card, in fening. -/
structure Conduct where
  chargedFening : Nat
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 3, with st. 1. Condition: a card the Fund issues to a person "kojem je utvrđeno
svojstvo osiguranog lica" (first or new card alike). Duty: "se naplaćuju u visini stvarnih troškova
izrade zdravstvene kartice". -/
def actualCost : Norm Situation Conduct :=
  { source := zzoSrc "čl. 26 st. 3; čl. 26 st. 1",
    scope := fun s => s.insuredStatusEstablished = true,
    deontic := .duty fun s c => c.chargedFening = s.actualCostFening }

/-- Pravilnik čl. 26 st. 4, with st. 2. Conditions: "нове картице у случају из става 2.": a new card
"након поништавања оштећене, украдене или изгубљене картице или у случају промјене личних података",
for an insured person. Duty: "Фонд наплаћује у износу од 10 КМ". -/
def flatTen : Norm Situation Conduct :=
  { source := pravSrc "čl. 26 st. 4; čl. 26 st. 2",
    scope := fun s => s.insuredStatusEstablished = true ∧
      s.newCardAfterCancellationOrDataChange = true,
    deontic := .duty fun _ c => c.chargedFening = 1000 }

/-- The witness: the new card of an insured person whose card was lost and cancelled; its actual cost
taken as 12 KM for illustration (any amount but 10 KM serves, `conflict_iff`). -/
def witness : Situation :=
  { insuredStatusEstablished := true, newCardAfterCancellationOrDataChange := true,
    actualCostFening := 1200 }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled actualCost flatTen ∧ ¬ Settled flatTen actualCost :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide actualCost flatTen witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by simp [witness] at h1; omega⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails actualCost flatTen witness :=
  (superior_beats_posterior (a := actualCost) (b := flatTen) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- An insured person's lost card is cancelled and the Fund makes a new one costing 12 KM to make.
ZZO čl. 26 st. 3 has the Fund charge the actual cost (12 KM); Pravilnik čl. 26 st. 4 has it charge
10 KM. No charge is both. -/
theorem conflict : GenuineConflict actualCost flatTen :=
  ⟨witness, collide, unsettled⟩

/-- For a new card after cancellation or a change of data, the two collide exactly when the actual
cost of making the card is not 10 KM. -/
theorem conflict_iff (n : Nat) :
    GenuineConflictAt actualCost flatTen
      { insuredStatusEstablished := true, newCardAfterCancellationOrDataChange := true,
        actualCostFening := n } ↔ n ≠ 1000 := by
  constructor
  · intro ⟨⟨_, _, hc⟩, _⟩ hn
    exact hc ⟨1000⟩ ⟨by simp [hn], rfl⟩
  · intro hn
    exact ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun c ⟨h1, h2⟩ => hn (by simp at h1 h2; omega)⟩, unsettled⟩

/-- Control: a first card is not a case of the bylaw's st. 4, so there is no collision. -/
theorem no_collision_first_card (s : Situation) (h : s.newCardAfterCancellationOrDataChange = false) :
    ¬ Collide actualCost flatTen s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih0181CrossCheck
