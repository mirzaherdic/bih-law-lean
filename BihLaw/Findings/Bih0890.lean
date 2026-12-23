import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0890: annual leave of a Kanton 10 police officer with exactly four years of service: 22 working days ('od 2 do 4 godine') vs 24 ('od 4 do 6 godina') (Zakon o policijskim službenicima Kantona 10 čl. 101 st. 2)

Zakon o policijskim službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, as published; Croatian; no amending act found).
Formalized in MH-833, on the readings of BIH-0804 (Zapadnohercegovački), BIH-0759 (Srednjobosanski), BIH-0742
(Bosansko-podrinjski), BIH-0710 (Zeničko-dobojski) and BIH-0685 (Tuzlanski).

The texts.
* Čl. 101 st. 1: 'Policijski službenici imaju pravo na najmanje 20, a najviše 36 dana plaćenog godišnjeg odmora, ovisno od
  dužine radnog staža.'
* Čl. 101 st. 2: 'Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:', by 'Godine
  radnog staža' and 'Radni dani': 'od 6 mjeseci do 2 godine 20', 'od 2 do 4 godine 22', 'od 4 do 6 godina 24', 'od 6 do 8
  godina 25', 'od 8 do 10 godina 26', 'od 10 do 12 godina 27', 'od 12 do 15 godina 28', 'od 15 do 18 godina 29', 'od 18 do
  20 godina 30', 'od 20 do 23 godina 32', 'od 23 do 25 godina 34', 'preko 25 godina 36'. The corpus text has the table as
  one run of cells, split here into its rows.

Readings the proof rests on.
* Endpoints: 'od x do y' includes both x and y (the ordinary meaning, as in BIH-0270). The table itself supports it for
  'do': its last row is 'preko 25 godina', above 25, so an officer with exactly 25 years has a row only if 'od 23 do 25
  godina' includes 25. Read 'do 4 godine' as below four years and the collision disappears (`apart_if_exclusive`); that is
  the finding's doubt.
* A row fixes the whole leave ('određen je kako slijedi'), not an increase, and an officer has one leave for the year:
  22 and 24 cannot both be given. The row is not a minimum: st. 1 makes the leave depend on the length of service,
  between 20 and 36 days, and st. 2 says which number it is.

What does not decide it.
* One act and one paragraph: no *lex posterior*. The rows cross (three years: the first only; five: the second only).
* The act has no most-favourable-right clause such as the one that settled BIH-0392 (USK law čl. 97 st. 2). Its čl. 97
  applies the federal and the cantonal labour law, other laws and collective agreements 'ukoliko nije drukčije određeno
  ovim Zakonom'. Čl. 19 st. 3 of the cantonal Zakon o radu (Narodne novine Hercegbosanske županije 10/22) chooses the
  right most favourable to the worker between that law, a collective agreement, a work rulebook and an employment
  contract; two rows of the police law are none of these, so nothing is encoded as a `yields`.

Modelling choices.
* Situation: a police officer of the canton's Police Administration (čl. 2 st. 1) by service when the leave is
  fixed (čl. 101 st. 5), in whole months, so that the first row, which begins at six months, can be written too. The
  witness has exactly four years, not a day more.
* Conduct: the working days of leave fixed for the year (`Qty .workingDay`).
-/

namespace BihLaw.Findings.Bih0890

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Length of service ('radni staž') when the leave is fixed. -/
  experience : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23",
    article }

/-- A row 'od … do …' of the table of čl. 101 st. 2, both ends included, and the working days of leave it fixes. -/
def row (name : String) (lo hi : Qty .month) (days : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 101 st. 2, row '" ++ name ++ "'")
    measure := Officer.experience
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays days }

/-- Čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli: … od 2 do 4
godine 22".

Conditions encoded: from two to four years of service, both included. Compliant: 22 working days. -/
def twoToFour : ClassRule Officer .month .workingDay := row "od 2 do 4 godine" (years 2) (years 4) 22

/-- Čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli: … od 4 do 6
godina 24".

Conditions encoded: from four to six years of service, both included. Compliant: 24 working days. -/
def fourToSix : ClassRule Officer .month .workingDay := row "od 4 do 6 godina" (years 4) (years 6) 24

/-- Witness: an officer with exactly four years of service. -/
def witness : Officer := { experience := years 4 }

/-- Two rows that share an end and fix different days collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row p₁ x y m).toNorm (row p₂ y z n).toNorm { experience := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide twoToFour.toNorm fourToSix.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly four years of service when the leave for the year is fixed.
Four years are 'od 2 do 4 godine', 22 working days, and 'od 4 do 6 godina', 24. One leave is fixed and no number is both.
One paragraph, neither row narrower than the other (three years are in the first only, five in the second only), no clause
on priority: the collision is genuine. -/
theorem conflict : GenuineConflict twoToFour.toNorm fourToSix.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { experience := years 3 }) (t₂ := { experience := years 5 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two rows meet at four years only. -/
theorem overlap_only_at_four (s : Officer) (ha : twoToFour.toNorm.scope s) (hb : fourToSix.toNorm.scope s) :
    s.experience = years 4 := by
  have h₁ : s.experience.val ≤ 12 * 4 := ha.2.2
  have h₂ : 12 * 4 ≤ s.experience.val := hb.2.1
  rw [Qty.ext_iff']
  show s.experience.val = 12 * 4
  omega

/-- The same at every other shared end of the table: 2, 6, 8, 10, 12, 15, 18, 20 and 23 years. -/
theorem other_shared_ends :
    Collide (row "od 6 mjeseci do 2 godine" ⟨6⟩ (years 2) 20).toNorm
      (row "od 2 do 4 godine" (years 2) (years 4) 22).toNorm ⟨years 2⟩ ∧
    Collide (row "od 4 do 6 godina" (years 4) (years 6) 24).toNorm
      (row "od 6 do 8 godina" (years 6) (years 8) 25).toNorm ⟨years 6⟩ ∧
    Collide (row "od 6 do 8 godina" (years 6) (years 8) 25).toNorm
      (row "od 8 do 10 godina" (years 8) (years 10) 26).toNorm ⟨years 8⟩ ∧
    Collide (row "od 8 do 10 godina" (years 8) (years 10) 26).toNorm
      (row "od 10 do 12 godina" (years 10) (years 12) 27).toNorm ⟨years 10⟩ ∧
    Collide (row "od 10 do 12 godina" (years 10) (years 12) 27).toNorm
      (row "od 12 do 15 godina" (years 12) (years 15) 28).toNorm ⟨years 12⟩ ∧
    Collide (row "od 12 do 15 godina" (years 12) (years 15) 28).toNorm
      (row "od 15 do 18 godina" (years 15) (years 18) 29).toNorm ⟨years 15⟩ ∧
    Collide (row "od 15 do 18 godina" (years 15) (years 18) 29).toNorm
      (row "od 18 do 20 godina" (years 18) (years 20) 30).toNorm ⟨years 18⟩ ∧
    Collide (row "od 18 do 20 godina" (years 18) (years 20) 30).toNorm
      (row "od 20 do 23 godina" (years 20) (years 23) 32).toNorm ⟨years 20⟩ ∧
    Collide (row "od 20 do 23 godina" (years 20) (years 23) 32).toNorm
      (row "od 23 do 25 godina" (years 23) (years 25) 34).toNorm ⟨years 23⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 4 godine' read as below four years the rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 2), .below (years 4)⟩ : Band .month)
    ⟨.atLeast (years 4), .atMost (years 6)⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- Control for the reading of 'do': an officer with exactly 25 years is in the row 'od 23 do 25 godina' only because it
includes its end; the last row starts above 25. -/
theorem twenty_five_needs_inclusive_end :
    ({ lower := .atLeast (years 23), upper := .atMost (years 25) } : Band .month).Contains (years 25) ∧
    ¬ ({ lower := .above (years 25), upper := .none } : Band .month).Contains (years 25) := by
  decide

end BihLaw.Findings.Bih0890
