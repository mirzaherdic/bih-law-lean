import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4117: the timetabler of a secondary school of Kanton 10 with exactly 25 classes: 3 hours a week ('od 17 do 25') against 4 ('od 25 do 30') (rulebook 7/06 čl. 8 st. 3)

Pravilnik o normi rada nastavnika i drugih djelatnika u srednjoškolskoj ustanovi (Narodne novine Hercegbosanske županije 7/06). Formalized in MH-3651, on the endpoint reading of BIH-0804 and BIH-4431.

The text, čl. 8 st. 3: "b) Tjedni poslovi satničara … b) u srednjoškolskim ustanovama s više od dva programa izobrazbe ili zanimanja, ovisno od broja razrednih odjela: do 16 razrednih odjela | 2 sat; od 17 do 25 razredna odjela | 3 sat;
od 25 do 30 razrednih odjela | 4 sat; iznad 30 razrednih odjela | 5 sat".

Readings the proof rests on.
* 'Do' includes its end. The table shows it twice: after 'do 16' comes 'od 17', and after 'do 30' comes 'iznad 30', so 16 and 30 classes have a row only if 'do' includes them (`sixteen_needs_inclusive`, `thirty_needs_inclusive`). Read 'do 25' alone as below 25 and
  the collision disappears (`apart_if_exclusive`), against the use of the word in the rows around it.
* A row fixes the hours. They are part of a week of 40 hours that the decision on each employee's duties adds up 'sukladno ovom Pravilniku' (čl. 2, 18). Read as a least number, 4 hours honour both rows (`both_met_if_minimum`).

What does not decide it. One paragraph of one act; the rows cross (20 classes: the first only; 28: the second only); no clause on priority. The other rows do not share a number, so '25' in the second row is probably a slip for '26'; then
nothing collides (`apart_if_slip`). The act has no corrected text, and the slip could as well be in the first row ('24').

Modelling choices. Situation: a secondary school institution with its number of classes and programmes. Conduct: the hours a week counted for the timetabler, in whole hours.
-/

namespace BihLaw.Findings.Bih4117

open BihLaw BihLaw.Patterns

/-- A secondary school institution of the canton. -/
structure School where
  /-- programmes of education or occupations -/
  programmes : Nat
  /-- number of classes ('razrednih odjela') -/
  classes : Qty .count
  deriving Repr

/-- A row of the table in čl. 8 st. 3 under b). Conditions: more than two programmes, and the band of the number of classes. Outcome: the hours a week (counted as items). -/
def row (band : Band .count) (hours : Nat) : ClassRule School .count .count :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw, act := "Pravilnik o normi rada nastavnika i drugih djelatnika u srednjoškolskoj ustanovi"
        gazette := "Narodne novine Hercegbosanske županije 7/06", article := "čl. 8 st. 3" }
    enacted := 20060712
    conditions := fun s => 2 < s.programmes
    measure := School.classes
    band := band
    outcome := ⟨hours⟩ }

/-- 'od 17 do 25 razredna odjela | 3 sat'. -/
def from17to25 : ClassRule School .count .count := row ⟨.atLeast ⟨17⟩, .atMost ⟨25⟩⟩ 3

/-- 'od 25 do 30 razrednih odjela | 4 sat'. -/
def from25to30 : ClassRule School .count .count := row ⟨.atLeast ⟨25⟩, .atMost ⟨30⟩⟩ 4

/-- A school with three programmes and `n` classes. -/
def withClasses (n : Nat) : School := ⟨3, ⟨n⟩⟩

theorem collide : Collide from17to25.toNorm from25to30.toNorm (withClasses 25) :=
  ClassRule.collide
    (ClassRule.applies_of (by decide : 2 < 3) ⟨(by decide : 17 ≤ 25), Nat.le_refl 25⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of (by decide : 2 < 3) ⟨Nat.le_refl 25, (by decide : 25 ≤ 30)⟩ (fun _ he => nomatch he))
    (by decide)

/-- The witness: a secondary school with three programmes and exactly 25 classes. 25 is 'od 17 do 25', three hours, and 'od 25 do 30', four. One number of hours is counted and it cannot be both. One paragraph, neither row narrower than the
other, no clause on priority. -/
theorem conflict : GenuineConflict from17to25.toNorm from25to30.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := withClasses 20) (t₂ := withClasses 28)
    ⟨(by decide : 2 < 3), (by decide : 17 ≤ 20), (by decide : 20 ≤ 25)⟩ (fun h => absurd h.2.1 (by decide : ¬ (25 ≤ 20)))
    ⟨(by decide : 2 < 3), (by decide : 25 ≤ 28), (by decide : 28 ≤ 30)⟩ (fun h => absurd h.2.2 (by decide : ¬ (28 ≤ 25)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rows meet at 25 classes only. -/
theorem overlap_only_at_25 (s : School) (ha : from17to25.toNorm.scope s) (hb : from25to30.toNorm.scope s) : s.classes.val = 25 := by
  have h₁ : s.classes.val ≤ 25 := ha.2.2
  have h₂ : 25 ≤ s.classes.val := hb.2.1
  omega

/-! ## The readings -/

/-- Were 'do' to leave out its end, 16 classes would be in neither the row 'do 16' nor the row 'od 17'. -/
theorem sixteen_needs_inclusive : ¬ (Upper.below (⟨16⟩ : Qty .count)).Admits ⟨16⟩ ∧ ¬ (Lower.atLeast (⟨17⟩ : Qty .count)).Admits ⟨16⟩ :=
  ⟨(by decide : ¬ (16 < 16)), (by decide : ¬ (17 ≤ 16))⟩

/-- So too 30 classes, between 'do 30' and 'iznad 30'. -/
theorem thirty_needs_inclusive : ¬ (Upper.below (⟨30⟩ : Qty .count)).Admits ⟨30⟩ ∧ ¬ (Lower.above (⟨30⟩ : Qty .count)).Admits ⟨30⟩ :=
  ⟨(by decide : ¬ (30 < 30)), (by decide : ¬ (30 < 30))⟩

/-- 'Do 25' read as below 25: the rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast ⟨17⟩, .below ⟨25⟩⟩ : Band .count) ⟨.atLeast ⟨25⟩, .atMost ⟨30⟩⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- 'Od 25' read as a slip for 'od 26': the rows never meet. -/
theorem apart_if_slip (s : School) : ¬ Collide from17to25.toNorm (row ⟨.atLeast ⟨26⟩, .atMost ⟨30⟩⟩ 4).toNorm s := by
  intro h
  have h₁ : s.classes.val ≤ 25 := h.1.1.2.2
  have h₂ : 26 ≤ s.classes.val := h.2.1.1.2.1
  omega

/-- The hours read as a least number: four honour both rows. -/
theorem both_met_if_minimum (s : School) :
    ¬ Deontic.Clash (atLeast fun _ : School => (⟨3⟩ : Qty .count)) (atLeast fun _ => ⟨4⟩) s :=
  not_clash_atLeast_atLeast _ _ s

end BihLaw.Findings.Bih4117
