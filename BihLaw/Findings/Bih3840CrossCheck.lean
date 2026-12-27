import BihLaw.Defeasible

/-!
# BIH-3840, cross-check (MH-2585)

Second formalization, written from the claim in MH-2585 and the articles alone, without reading
`BihLaw.Findings.Bih3840` or the finding's explanation (`docs/method/cross-check.md`): Zakon o porezu na dobit of
Republika Srpska, čl. 22 st. 4 against čl. 7 st. 1 tač. 6.

**Read with them.** Čl. 2 tač. 8 (banks are financial institutions); čl. 3 (who the taxpayer is); čl. 5 and 6 (the base:
taxable income less deductible expenses; all income in the income statement 'osim prihoda koji u skladu sa ovim zakonom
imaju drugačiji tretman'); čl. 21 (receivables of taxpayers 'izuzev finansijskih institucija'; its st. 4 taxes the
collection only of receivables 'koja su priznata kao rashod'); čl. 22 st. 1 (a financial institution's write-off is an
expense only up to what the Banking Agency prescribes, and not for placements of the best quality, so part of it can go
unrecognised).

**Readings.**

* 'Sva … potraživanja za koja je izvršeno rezervisanje': all receivables with a provision made, whether or not the
  provision was recognised for tax. `recognised_only_fits` shows the narrower reading.
* 'ulaze u prihode koji se oporezuju u skladu sa ovim zakonom': the sum is taxed. If the words only sent to the whole
  law, its čl. 7 included, st. 4 would add nothing to čl. 6. This is an inference; `referral_no_conflict` shows the
  other reading.
* The receivable 'included in the base' earlier is for a bank accrued interest or a fee booked as income, not principal.
-/

namespace BihLaw.Findings.Bih3840CrossCheck

open BihLaw

/-- "otpisana, ispravljena i druga potraživanja" -/
inductive Kind where
  | writtenOff
  | corrected
  | other
  deriving DecidableEq

/-- One receivable of one taxpayer, of which a sum is collected in the tax period. Sums are in fening. -/
structure Situation where
  /-- 'poreski obveznik' (čl. 3) -/
  taxpayer : Bool
  /-- 'finansijska institucija' (čl. 2 tač. 8) -/
  financialInstitution : Bool
  kind : Kind
  /-- 'za koja je izvršeno rezervisanje' -/
  provisionMade : Bool
  /-- 'u prethodnim poreskim periodima bili uključeni u poresku osnovicu' -/
  includedEarlier : Bool
  /-- the part of the write-off recognised as an expense in the tax balance -/
  recognised : Nat
  /-- the sum now collected -/
  collected : Nat

/-- How the taxpayer draws up the base: how much of the collected sum it includes. -/
structure Base where
  included : Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

/-- Čl. 22 st. 4: 'Sva otpisana, ispravljena i druga potraživanja za koja je izvršeno rezervisanje, a koja se kasnije
naplate, u momentu naplate ulaze u prihode koji se oporezuju u skladu sa ovim zakonom.' The provision is a condition of
all three kinds. St. 1 to 3 speak of financial institutions only and čl. 21 has the rule for all others, so st. 4 is
read as a rule on financial institutions. It does not ask whether the expense was recognised. -/
def taxOnCollection : Norm Situation Base :=
  { source := src "čl. 22 st. 4",
    scope := fun s => s.taxpayer = true ∧ s.financialInstitution = true ∧ s.provisionMade = true ∧ 0 < s.collected,
    deontic := .duty fun s c => c.included = s.collected }

/-- Čl. 7 st. 1 tač. 6: 'Sljedeći prihodi se ne uključuju u obračun poreske osnovice: … prihodi od naplaćenih otpisanih
potraživanja, koji su u prethodnim poreskim periodima bili uključeni u poresku osnovicu, a nisu bili priznati kao rashod
u poreskom bilansu'. It holds for every taxpayer, with or without a provision. -/
def leftOut : Norm Situation Base :=
  { source := src "čl. 7 st. 1 tač. 6",
    scope := fun s => s.taxpayer = true ∧ s.kind = .writtenOff ∧ s.includedEarlier = true ∧ s.recognised = 0 ∧
      0 < s.collected,
    deontic := .duty fun _ c => c.included = 0 }

/-- A bank's 1,000 KM of accrued interest, taxed as income when booked, then provisioned and written off with no part
recognised as an expense, and now collected. -/
def witness : Situation := ⟨true, true, .writtenOff, true, true, 0, 100000⟩

/-- The same receivable with the write-off recognised in full: only čl. 22 st. 4 governs. -/
def recognisedInFull : Situation := ⟨true, true, .writtenOff, true, true, 100000, 100000⟩

/-- The same receivable of a trading company: only čl. 7 st. 1 tač. 6 governs. -/
def trader : Situation := ⟨true, false, .writtenOff, true, true, 0, 100000⟩

theorem taxOnCollection_applies : taxOnCollection.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩

theorem leftOut_applies : leftOut.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩

/-- The conditions cross: a recognised write-off is under st. 4 alone, a trader's receivable under tač. 6 alone. -/
theorem unsettled : ¬ Settled taxOnCollection leftOut ∧ ¬ Settled leftOut taxOnCollection :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := recognisedInFull) ⟨rfl, rfl, rfl, by decide⟩
      (fun h => absurd h.2.2.2.1 (by decide)))
    (not_moreSpecific_of (t := trader) ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A bank booked 1,000 KM of interest as income and was taxed on it, made a provision and wrote it off, no part of the
write-off was recognised as a tax expense, and the debtor now pays. Čl. 22 st. 4 has the 1,000 KM enter taxable income;
čl. 7 st. 1 tač. 6 keeps it out of the base. No clause says which gives way. -/
theorem conflict : GenuineConflict taxOnCollection leftOut := by
  refine ⟨witness, ⟨taxOnCollection_applies, leftOut_applies, ?_⟩, unsettled⟩
  intro c h
  have h1 : c.included = 100000 := h.1
  have h2 : c.included = 0 := h.2
  omega

/-! ## Controls -/

/-- St. 4 read as a rule for every taxpayer: the pair still collides and stays unsettled. -/
def taxOnCollectionAll : Norm Situation Base :=
  { taxOnCollection with scope := fun s => s.taxpayer = true ∧ s.provisionMade = true ∧ 0 < s.collected }

theorem conflict_all_taxpayers : GenuineConflict taxOnCollectionAll leftOut := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, leftOut_applies, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := recognisedInFull) ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.1 (by decide)))
      (not_moreSpecific_of (t := ⟨true, true, .writtenOff, false, true, 0, 100000⟩) ⟨rfl, rfl, rfl, rfl, by decide⟩
        (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c h
  have h1 : c.included = 100000 := h.1
  have h2 : c.included = 0 := h.2
  omega

/-- 'u skladu sa ovim zakonom' read as sending to čl. 7 too: tač. 6 is then an exception of st. 4. -/
def taxOnCollectionReferring : Norm Situation Base :=
  { taxOnCollection with exceptions := [{ source := leftOut.source, holds := leftOut.scope }] }

/-- On that reading nothing collides: the finding rests on st. 4 taxing the sum itself. -/
theorem referral_no_conflict : ¬ GenuineConflict taxOnCollectionReferring leftOut :=
  fun ⟨_, hg⟩ => hg.1.1.2 _ (List.mem_singleton.2 rfl) hg.1.2.1.1

/-- St. 4 read, as čl. 21 st. 4 is worded, only for receivables recognised as an expense. -/
def taxOnCollectionRecognised : Norm Situation Base :=
  { taxOnCollection with scope := fun s => taxOnCollection.scope s ∧ 0 < s.recognised }

/-- On that reading the two never govern one receivable. St. 4 does not have the words of čl. 21 st. 4. -/
theorem recognised_only_fits : ¬ GenuineConflict taxOnCollectionRecognised leftOut := by
  intro ⟨s, hg⟩
  have h1 : 0 < s.recognised := hg.1.1.1.2
  have h2 : s.recognised = 0 := hg.1.2.1.1.2.2.2.1
  omega

end BihLaw.Findings.Bih3840CrossCheck
