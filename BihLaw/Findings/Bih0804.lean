import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0804: annual leave of a ŽZH police officer with exactly five years of working experience: 21 working days ('Od 3 do 5 godina') vs 22 ('Od 5 do 7 godina') (Zakon o policijskim službenicima Županije Zapadnohercegovačke čl. 101 st. 2)

Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, with the
amending laws to 2/25 applied in `corpus/`; Croatian, no official consolidation). The rows of the table are those of 8/07,
the days those set by 21/21 čl. 6. Formalized in MH-805, on the readings of BIH-0759 (Srednjobosanski), BIH-0742
(Bosansko-podrinjski), BIH-0710 (Zeničko-dobojski) and BIH-0685 (Tuzlanski).

The texts.
* Čl. 101 st. 1: 'Policijski službenici imaju pravo na najmanje 20 a najviše 30 radnih dana plaćenoga godišnjeg odmora,
  ovisno od dužine radnog iskustva.'
* Čl. 101 st. 2: 'Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:', by 'Godine
  radnog iskustva' and 'Radni dani': 'Od 6 mjeseci do 3 godine | 20', 'Od 3 do 5 godina | 21', 'Od 5 do 7 godina | 22',
  'Od 7 do 10 godina | 23', 'Od 10 do 12 godina | 24', 'Od 12 do 15 godina | 25', 'Od 15 do 20 godina | 27', 'Od 20 do 25
  godina | 29', 'Preko 25 godina | 30'.

Readings the proof rests on.
* Endpoints: 'Od x do y' includes both x and y (the ordinary meaning, as in BIH-0270). The table itself supports it for
  'do': its last row is 'Preko 25 godina', above 25, so an officer with exactly 25 years has a row only if 'Od 20 do 25
  godina' includes 25. Read 'do 5 godina' as below five years and the collision disappears (`apart_if_exclusive`); that is
  the finding's doubt.
* A row fixes the whole leave ('određen je kako slijedi'), not an increase, and an officer has one leave for the year:
  21 and 22 cannot both be given. The row is not a minimum: st. 1 makes the leave depend on the length of experience,
  between 20 and 30 days, and st. 2 says which number it is.

What does not decide it.
* One act and one paragraph: no *lex posterior* (21/21 replaced the days of the rows together). The rows cross (four
  years: the first only; six: the second only).
* The act has no most-favourable-right clause such as the one that settled BIH-0392 (USK law čl. 97 st. 2). Its čl. 97
  applies the labour law, other laws and collective agreements 'ukoliko nije drugačije određeno ovim Zakonom'; čl. 19 st. 3
  of the federal Zakon o radu chooses between that law, a collective agreement, a work rulebook and an employment
  contract. Two rows of a cantonal law are none of these, so nothing is encoded as a `yields`.

Modelling choices.
* Situation: a police officer of the canton's Police Administration (čl. 2 st. 1) by working experience when the leave is
  fixed (čl. 101 st. 5), in whole months, so that the first row, which begins at six months, can be written too. The
  witness has exactly five years, not a day more.
* Conduct: the working days of leave fixed for the year (`Qty .workingDay`).
-/

namespace BihLaw.Findings.Bih0804

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Working experience ('radno iskustvo') when the leave is fixed. -/
  experience : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    article }

/-- A row 'Od … do …' of the table of čl. 101 st. 2, both ends included, and the working days of leave it fixes. -/
def row (name : String) (lo hi : Qty .month) (days : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 101 st. 2, row '" ++ name ++ "'")
    measure := Officer.experience
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays days }

/-- Čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli: … Od 3 do 5
godina | 21".

Conditions encoded: from three to five years of working experience, both included. Compliant: 21 working days. -/
def threeToFive : ClassRule Officer .month .workingDay := row "Od 3 do 5 godina" (years 3) (years 5) 21

/-- Čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli: … Od 5 do 7
godina | 22".

Conditions encoded: from five to seven years of working experience, both included. Compliant: 22 working days. -/
def fiveToSeven : ClassRule Officer .month .workingDay := row "Od 5 do 7 godina" (years 5) (years 7) 22

/-- Witness: an officer with exactly five years of working experience. -/
def witness : Officer := { experience := years 5 }

/-- Two rows that share an end and fix different days collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row p₁ x y m).toNorm (row p₂ y z n).toNorm { experience := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide threeToFive.toNorm fiveToSeven.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of working experience when the leave for the year is fixed.
Five years are 'Od 3 do 5 godina', 21 working days, and 'Od 5 do 7 godina', 22. One leave is fixed and no number is both.
One paragraph, neither row narrower than the other (four years are in the first only, six in the second only), no clause
on priority: the collision is genuine. -/
theorem conflict : GenuineConflict threeToFive.toNorm fiveToSeven.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { experience := years 4 }) (t₂ := { experience := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two rows meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : threeToFive.toNorm.scope s) (hb : fiveToSeven.toNorm.scope s) :
    s.experience = years 5 := by
  have h₁ : s.experience.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.experience.val := hb.2.1
  rw [Qty.ext_iff']
  show s.experience.val = 12 * 5
  omega

/-- The same at every other shared end of the table: 3, 7, 10, 12, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "Od 6 mjeseci do 3 godine" ⟨6⟩ (years 3) 20).toNorm (row "Od 3 do 5 godina" (years 3) (years 5) 21).toNorm
      ⟨years 3⟩ ∧
    Collide (row "Od 5 do 7 godina" (years 5) (years 7) 22).toNorm (row "Od 7 do 10 godina" (years 7) (years 10) 23).toNorm
      ⟨years 7⟩ ∧
    Collide (row "Od 7 do 10 godina" (years 7) (years 10) 23).toNorm
      (row "Od 10 do 12 godina" (years 10) (years 12) 24).toNorm ⟨years 10⟩ ∧
    Collide (row "Od 10 do 12 godina" (years 10) (years 12) 24).toNorm
      (row "Od 12 do 15 godina" (years 12) (years 15) 25).toNorm ⟨years 12⟩ ∧
    Collide (row "Od 12 do 15 godina" (years 12) (years 15) 25).toNorm
      (row "Od 15 do 20 godina" (years 15) (years 20) 27).toNorm ⟨years 15⟩ ∧
    Collide (row "Od 15 do 20 godina" (years 15) (years 20) 27).toNorm
      (row "Od 20 do 25 godina" (years 20) (years 25) 29).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 5 godina' read as below five years the rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih0804
