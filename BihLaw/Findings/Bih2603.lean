import BihLaw.Defects

/-!
# BIH-2603 (rejected): the consolidation plan of an institution whose expenditure is above 10 % of its income but below the income (čl. 69 st. 8)

FBiH Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine, Službene novine Federacije BiH 64/22. Decided in MH-3069.

* Čl. 69 st. 5 governs the 'Višak prihoda nad rashodima'. St. 6: 'Višak rashoda nad prihodima federalne ustanove socijalne zaštite pokrivaju …' St. 7: 'Odluku o načinu pokrivanja rashoda koji su
  do 10% viši od ukupno ostvarenih prihoda donosi … upravni odbor'.
* St. 8: 'U slučajevima kada rashodi prelaze 10% ukupno ostvarenih prihoda, federalna ustanova socijalne zaštite dužna je u roku od 30 dana od dana sačinjavanja završnog obračuna izraditi prijedlog
  plana finansijskog konsolidovanja kojim će utvrditi način pokrivanja viška rashoda nad prihodima.'
* Čl. 83 tač. j fines the institution that 'ne bude donijela plan pokrivanja viška rashoda nad prihodima na način kako je to utvrđeno članom 69.'

**The candidate** took the first words alone: an institution with a surplus whose expenditure is 96 % of its income has expenditure above 10 % of it, and would owe a plan to cover an excess it does not have.

**The duty is owed where there is an excess to cover.** St. 8 names it as what the plan is for, st. 6 and 7 are about nothing else, a surplus has its own rule in st. 5, and čl. 83 tač. j calls the plan one
'pokrivanja viška rashoda nad prihodima'. So read the duty can always be met (`not_defect`), also if the threshold is what the drafter plainly meant, expenditure more than 10 % higher than the income
(`not_defect_over_110`). This is an inference, no clause: the words 'prelaze 10%' are a slip that stays in the text. `impossible_if_surplus_governed` proves the reading not taken.
-/

namespace BihLaw.Findings.Bih2603

open BihLaw

/-- The final account of one year, in KM. -/
structure Account where
  income : Nat
  expenditure : Nat
  deriving Repr

/-- The proposed plan: the day after the final account on which it is made, and the excess it covers. -/
structure Plan where
  day : Nat
  covered : Nat
  deriving Repr

/-- 'rashodi prelaze 10% ukupno ostvarenih prihoda', to the letter -/
def OverTenPercent (s : Account) : Prop := s.income < 10 * s.expenditure

/-- 'višak rashoda nad prihodima' -/
def Excess (s : Account) : Prop := s.income < s.expenditure

/-- Čl. 69 st. 8 (quoted above) for the accounts in `governed`. Compliant: within 30 days, a plan that covers the excess of expenditure, which must exist. -/
def plan (governed : Account → Prop) : Norm Account Plan :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 64/22", article := "čl. 69 st. 8" }
    enacted := 20220820
    scope := governed
    deontic := .duty fun s p => p.day ≤ 30 ∧ 0 < p.covered ∧ s.income + p.covered = s.expenditure }

theorem meetable_with_excess {governed : Account → Prop} (h : ∀ s, governed s → Excess s) : ¬ ImpossibleDuty (plan governed) := by
  refine not_impossibleDuty_of_meetable (n := plan governed) rfl fun s hs => ?_
  have he : s.income < s.expenditure := h s hs.1
  exact ⟨⟨0, s.expenditure - s.income⟩, Nat.zero_le _, Nat.sub_pos_of_lt he, Nat.add_sub_cancel' (Nat.le_of_lt he)⟩

/-- **BIH-2603 is no defect**: the threshold as printed, in the field of the paragraph, an excess of expenditure to cover. -/
theorem not_defect : ¬ ImpossibleDuty (plan fun s => OverTenPercent s ∧ Excess s) :=
  meetable_with_excess fun _ h => h.2

/-- The same with the threshold plainly meant, expenditure more than 10 % higher than the income, the continuation of st. 7. -/
theorem not_defect_over_110 : ¬ ImpossibleDuty (plan fun s => 11 * s.income < 10 * s.expenditure) :=
  meetable_with_excess fun s h => by
    have h : 11 * s.income < 10 * s.expenditure := h
    show s.income < s.expenditure
    omega

/-- Control, the reading not taken: the printed threshold alone. Income 5.000.000 KM, expenditure 4.800.000 KM. -/
theorem impossible_if_surplus_governed : ImpossibleDuty (plan OverTenPercent) := by
  refine ⟨⟨5000000, 4800000⟩, Norm.applies_of_no_exceptions rfl (by show 5000000 < 10 * 4800000; omega), fun p hp => ?_⟩
  have h : 5000000 + p.covered = 4800000 := hp.2.2
  omega

end BihLaw.Findings.Bih2603
