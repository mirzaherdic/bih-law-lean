import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0181: the charge for a replacement health card: a fixed 10 KM (card rulebook čl. 26 st. 4, 52/25) vs the actual cost of making the card (ZZO čl. 26 st. 3)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 26 is the 93/22 text, changed by neither
amending law) and the Fund's Правилник о поступку утврђивања својства осигураног лица, вођењу података у
матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(48/23 with 72/23, 11/24, 52/25 and 102/25; čl. 26 st. 4 inserted by 52/25 čl. 1, in force 1. 7. 2025),
adopted by the Fund's Management Board under ZZO čl. 26 st. 5 (its preamble). Formalized in MH-437.

ZZO čl. 26 st. 3: 'Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
zdravstvene kartice.' St. 5 empowers the rulebook to regulate 'postupak utvrđivanja svojstva osiguranog lica,
vođenje podataka u matičnoj evidenciji i izgled, sadržaj i postupak izdavanja i upotrebe zdravstvene kartice',
not the amount charged.

Rulebook čl. 26: st. 2 names the cases of a new card ('након поништавања оштећене, украдене или изгубљене картице
или у случају промјене личних података'); st. 3 repeats the law for the cards of st. 1 and 2 ('Трошкове издавања
здравствене картице из ст. 1. и 2. овог члана Фонд наплаћује у висини стварних трошкова израде здравствене
картице'); st. 4: 'Трошкове израде нове картице у случају из става 2. овог члана Фонд наплаћује у износу од 10 КМ.'

Modelling choices.
* Situation: the Fund issues a card to a person whose insured status is established (ZZO čl. 26 st. 1): whether
  it is a new card in a case of rulebook čl. 26 st. 2, and the actual cost of making that card, in fening. The
  actual cost is a fact of the Fund's costing that `corpus/` does not hold, so it is a field of the situation, not
  a constant: the theorems say for which costs the norms collide (`collide_iff`).
* A new card of st. 2 is 'izdavanje' in the sense of ZZO čl. 26 st. 3: the rulebook's own st. 3 calls the cards of
  st. 2 'издавање здравствене картице', and its čl. 27 st. 1 has one request 'за издавање или замјену'. ZZO
  čl. 106 ('usluge izdavanja/zamjene zdravstvene kartice iz člana 26.') places replacement within čl. 26 too.
* Conduct: the amount the Fund charges, in fening. Both provisions fix one amount (`exactly`).
* Inside the rulebook, st. 4 is the special rule over st. 3 (settled); only st. 4 against the law is modelled.
* No priority clause: the law does not leave the amount to the rulebook, and the rulebook names no derogation.
-/

namespace BihLaw.Findings.Bih0181

open BihLaw.Patterns

/-- An issue of an electronic health card by the Fund. -/
structure Issue where
  /-- The person's status as an insured person is established (ZZO čl. 26 st. 1). -/
  statusEstablished : Bool
  /-- The card is a new card after the cancellation of a damaged, stolen or lost card, or after a change of
  personal data (rulebook čl. 26 st. 2). -/
  newCardSt2 : Bool
  /-- The actual cost of making this card ('стварних трошкова израде', 'stvarnih troškova izrade'), in fening. -/
  actualCost : Qty .fening
  deriving Repr

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 3: "Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
zdravstvene kartice."

Conditions encoded: a card the Fund issues to a person whose insured status is established (st. 1); every card,
first or new (no condition on `newCardSt2`). Compliant: the amount charged is the actual cost of making the card. -/
def lawActualCost : Norm Issue (Qty .fening) :=
  { source := zzoSource "čl. 26 st. 3"
    scope := fun s => s.statusEstablished = true
    deontic := exactly fun s => s.actualCost }

/-- Rulebook čl. 26 st. 4: "Трошкове израде нове картице у случају из става 2. овог члана Фонд наплаћује у
износу од 10 КМ." with st. 2: "Трошкове израде нове картице након поништавања оштећене, украдене или изгубљене
картице или у случају промјене личних података сноси осигурано лице или његов законски заступник."

Conditions encoded: a new card in a case of st. 2, for a person whose insured status is established (the card
proves that status, čl. 26 st. 1 of the law). Compliant: the amount charged is 10 KM. -/
def rulebookTenKM : Norm Issue (Qty .fening) :=
  { source := rulebookSource "čl. 26 st. 4"
    scope := fun s => s.statusEstablished = true ∧ s.newCardSt2 = true
    deontic := exactly fun _ => km 10 }

/-- A new card of st. 2 falls under both norms, and they collide exactly when its actual cost is not 10 KM. -/
theorem collide_iff (s : Issue) (he : s.statusEstablished = true) (hn : s.newCardSt2 = true) :
    Collide rulebookTenKM lawActualCost s ↔ s.actualCost ≠ km 10 := by
  constructor
  · intro ⟨_, _, hc⟩ heq
    exact hc (km 10) ⟨rfl, heq.symm⟩
  · intro hne
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨he, hn⟩, Norm.applies_of_no_exceptions rfl he,
      clash_exactly (fun h => hne h.symm)⟩

/-- First cards and other cards outside st. 2 do not collide: st. 4 does not govern them. -/
theorem no_collision_outside_st2 (s : Issue) (hn : s.newCardSt2 = false) :
    ¬ Collide rulebookTenKM lawActualCost s := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  rw [hn] at h
  exact Bool.noConfusion h

/-- Witness: an insured person reports a lost card (rulebook čl. 28 st. 2) and asks for a new one; making the
card actually costs 7 KM. -/
def witness : Issue :=
  { statusEstablished := true, newCardSt2 := true, actualCost := km 7 }

theorem collide : Collide rulebookTenKM lawActualCost witness :=
  (collide_iff witness rfl rfl).2 (by decide)

/-- The witness in words: an insured person whose card was lost asks for a new one, and making the card costs the
Fund 7 KM. ZZO čl. 26 st. 3 has the Fund charge the actual cost, 7 KM; rulebook čl. 26 st. 4 has it charge 10 KM.
No amount honours both. The same holds for any actual cost other than 10 KM (`collide_iff`): above it, the Fund
charges less than the law requires. The rulebook is a bylaw of the law; neither yields to the other, and specialis
and posterior do not reach across ranks: the collision is genuine. Whether the Fund's actual cost differs from
10 KM is a fact not in `corpus/`; the conflict is in the rule (a flat amount where the law sets a measure). -/
theorem conflict : GenuineConflict rulebookTenKM lawActualCost :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Issue) (ha : lawActualCost.applies s) (hb : rulebookTenKM.applies s) :
    Prevails lawActualCost rulebookTenKM s :=
  (superior_beats_posterior (a := lawActualCost) (b := rulebookTenKM) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0181
