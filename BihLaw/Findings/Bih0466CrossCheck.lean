import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0466, cross-check (MH-566)

Second formalization, written without reading `BihLaw.Findings.Bih0466` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-566 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (the Tax Administration's unofficial consolidation of 15/16 and 15/20)
and `corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (its unofficial consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 9 st. 1: "Porezno nepriznatim rashodima smatraju se: … e) porez po odbitku koji
  je obračunat i plaćen na vlastiti teret isplatioca;". The list has no condition and no exception: čl. 9 names
  no treaty, no state of the recipient. čl. 8 recognises the expenses in the books "ukoliko nije drugačije
  propisano ovim zakonom"; čl. 9 is such a provision. čl. 7 st. 2: the tax base is the profit "uvećana za porezno
  nepriznate rashode".
* Withholding tax (čl. 38): the payer, a resident of the Federation, computes and withholds it on the income of a
  non-resident (st. 4) and pays it (st. 5); where it is not withheld, "isplatilac prihoda je dužan platiti porez
  po odbitku koji duguje nerezident kao da je to njegova porezna obaveza" (čl. 40 st. 2). Tax paid so is "na
  vlastiti teret isplatioca".
* Pravilnik o primjeni Zakona o porezu na dobit čl. 27 st. 4: "Porez po odbitku koji je porezni obveznik
  obračunao i platio na svoj teret, a s državom primatelja prihoda ne postoji Ugovor o izbjegavanju dvostrukog
  oporezivanja, tako obračunat i plaćen porez po odbitku predstavlja porezno priznat rashod." (st. 3 makes it
  non-deductible where a treaty gave the payer the right not to withhold.)
* The Pravilnik is a bylaw of the Federal Minister of Finance under the law's čl. 60 st. 1 ("utvrđivanje porezne
  osnovice … i druga pitanja od značaja za primjenu ovog zakona"); nothing in čl. 9 lets a bylaw add deductible
  items, and nothing in čl. 27 st. 4 says it applies "bez obzira na" the law.

**Reading.** St. 4 is a permission: where its conditions hold, the taxpayer may treat the tax as a recognised
expense (deduct it in the tax balance). Čl. 9 st. 1 tač. e is a duty: the taxpayer must treat the same tax as
not recognised (add it back). "na vlastiti teret isplatioca" and "na svoj teret" (the taxpayer as payer) are the
same condition.

**The witness.** An FBiH company, payer of a fee to a non-resident from a state with which BiH has no double-tax
treaty, computes and pays the 10 % withholding tax at its own expense. Both norms govern the tax so paid: the
Pravilnik lets the company deduct it, the law forbids that.
-/

namespace BihLaw.Findings.Bih0466CrossCheck

open BihLaw

/-- A withholding tax in a taxpayer's tax balance. -/
structure Situation where
  /-- an obveznik poreza na dobit of the Federation -/
  taxpayer : Bool
  /-- the tax is "porez po odbitku" (čl. 38, 39) -/
  withholdingTax : Bool
  /-- the taxpayer, as payer, computed and paid it -/
  computedAndPaid : Bool
  /-- at its own expense ("na vlastiti teret isplatioca", "na svoj teret") -/
  ownExpense : Bool
  /-- BiH has a double-tax treaty with the recipient's state -/
  treatyWithRecipientState : Bool

/-- How the taxpayer treats the tax in its tax balance. -/
structure Conduct where
  /-- treated as a recognised (deductible) expense, not added back -/
  deducted : Bool

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 9 st. 1 tač. e: "Porezno nepriznatim rashodima smatraju se: … e) porez po
odbitku koji je obračunat i plaćen na vlastiti teret isplatioca;". Conditions: a taxpayer; withholding tax;
computed and paid by it; at its own expense. No exception is written. -/
def lawNonDeductible : Duty Situation Conduct :=
  { source := zpd "čl. 9 st. 1 tač. e"
    applies := fun s => s.taxpayer = true ∧ s.withholdingTax = true ∧ s.computedAndPaid = true ∧
      s.ownExpense = true
    compliant := fun _ c => c.deducted = false }

/-- Pravilnik čl. 27 st. 4: "Porez po odbitku koji je porezni obveznik obračunao i platio na svoj teret, a s
državom primatelja prihoda ne postoji Ugovor o izbjegavanju dvostrukog oporezivanja, tako obračunat i plaćen
porez po odbitku predstavlja porezno priznat rashod." Conditions: those of the law, and no treaty with the
recipient's state. -/
def bylawDeductible : Permission Situation Conduct :=
  { source := pravilnik "čl. 27 st. 4"
    applies := fun s => s.taxpayer = true ∧ s.withholdingTax = true ∧ s.computedAndPaid = true ∧
      s.ownExpense = true ∧ s.treatyWithRecipientState = false
    allows := fun _ c => c.deducted = true }

def a : Norm Situation Conduct := bylawDeductible.toNorm
def b : Norm Situation Conduct := lawNonDeductible.toNorm

/-- A company that paid at its own expense the withholding tax on a fee to a recipient from a state without a
double-tax treaty with BiH. -/
def witness : Situation :=
  { taxpayer := true, withholdingTax := true, computedAndPaid := true, ownExpense := true,
    treatyWithRecipientState := false }

theorem collision : PermissionConflict bylawDeductible lawNonDeductible :=
  ⟨witness, ⟨true⟩, ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl, fun h => Bool.noConfusion h⟩

/-- In the witness the Pravilnik allows deducting the tax and the law makes it non-deductible; a bylaw against
its law, neither yielding: no reconciling rule decides it. -/
theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- The law prevails (*lex superior*): the deduction is unlawful where they collide. -/
theorem law_prevails : Prevails b a witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨.superior, ?_⟩, ?_⟩
  · exact ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩
  · intro β h
    cases β with
    | specialis => exact absurd h.2.1 rank_ne
    | posterior => exact absurd h.2.1 rank_ne
    | superior =>
      rcases h.1 with ⟨_, h⟩ | h | h
      · exact absurd h (by decide)
      · exact absurd h.2.1 (by decide)
      · exact h
    | express =>
      rcases h with h | ⟨h, _⟩
      · exact h
      · exact h

end BihLaw.Findings.Bih0466CrossCheck
