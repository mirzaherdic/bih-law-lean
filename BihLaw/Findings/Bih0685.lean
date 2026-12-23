import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0685: annual leave of a Tuzlanski kanton police officer with exactly five years of work experience: 24 working days ('од 2 до 5 година') vs 26 ('од 5 до 8 година') (Zakon o policijskim službenicima Tuzlanskog kantona čl. 107 st. 2)

Zakon o policijskim službenicima Tuzlanskog kantona (Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, with
17/23 and 10/26 applied in `corpus/`; not an official consolidation). The table is the text of 10/26 čl. 18 (Serbian
edition, Cyrillic), which replaced the whole paragraph. Formalized in MH-742.

The texts.
* Čl. 107 st. 1: 'Policijski službenici imaju pravo na najmanje 22, a najviše 36 radnih dana plaćenog godišnjeg odmora,
  ovisno od dužine radnog iskustva.'
* Čl. 107 st. 2: 'Годишњи одмор на који полицијски службеници имају право одређује се на сљедећи начин:' and the rows
  (years of work experience, working days) 'од 6 мјесеци до 2 године 22', 'од 2 до 5 година 24', 'од 5 до 8 година 26',
  'од 8 до 11 година 28', 'од 11 до 14 година 30', 'од 14 до 17 година 32', 'од 17 до 20 година 33', 'од 20 до 23
  година 34', 'од 23 до 26 година 35', 'преко 26 година 36'.

Readings the proof rests on.
* Endpoints: 'од x до y' includes both x and y (the ordinary meaning of 'od' and 'do', as in BIH-0270). The table
  itself supports it for 'до': its last row begins 'преко 26 година', above 26, so an officer with exactly 26 years is
  in the table only if 'од 23 до 26 година' includes 26. Read 'до 5 година' as below five years and the collision
  disappears; that is the finding's doubt.
* Each row fixes the leave ('одређује се'): the body that fixes it (čl. 107 st. 5) must give exactly the days of the
  officer's row. The rows answer one question for one officer, so two different numbers clash.

What does not decide it.
* One act and one paragraph: no *lex posterior*. The rows cross (three years: the first only; six: the second only).
* The act has no most-favourable-right clause such as the one that settled BIH-0392 (USK law čl. 97 st. 2). Its
  čl. 103 applies the federal Zakon o radu 'ukoliko nije drugačije određeno ovim zakonom'; čl. 19 st. 3 of that law
  gives the worker the most favourable right where a right is regulated differently 'ovim zakonom, kolektivnim ugovorom,
  pravilnikom o radu ili ugovorom o radu'. That clause chooses between those four sources; two rows of a cantonal law
  are neither, so it is not encoded as a `yields`.

Modelling choices.
* Situation: a police officer of the canton's Police Administration (čl. 2 st. 1) by the length of work experience when
  the leave is fixed, as a whole number of months (the first row starts at six months). The witness has exactly five
  years, not a day more. Leave below six months is not in the table and not modelled.
* Conduct: the working days of leave fixed (`Qty .workingDay`).
-/

namespace BihLaw.Findings.Bih0685

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Work experience ('радно искуство') when the leave is fixed. -/
  experience : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article }

/-- A row 'од … до …' of čl. 107 st. 2, both ends included, and the working days it gives. -/
def row (label : String) (lo hi : Qty .month) (leave : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 107 st. 2, " ++ label)
    measure := Officer.experience
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays leave }

/-- Čl. 107 st. 2: "Годишњи одмор на који полицијски службеници имају право одређује се на сљедећи начин: … од 2 до 5
година 24".

Conditions encoded: from two to five years of work experience, both included. Compliant: 24 working days. -/
def twoToFive : ClassRule Officer .month .workingDay := row "'од 2 до 5 година'" (years 2) (years 5) 24

/-- Čl. 107 st. 2: "… од 5 до 8 година 26".

Conditions encoded: from five to eight years of work experience, both included. Compliant: 26 working days. -/
def fiveToEight : ClassRule Officer .month .workingDay := row "'од 5 до 8 година'" (years 5) (years 8) 26

/-- Witness: an officer with exactly five years of work experience. -/
def witness : Officer := { experience := years 5 }

/-- Two rows that share an end and give different leave collide there. -/
theorem collide_at_shared_end (l₁ l₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row l₁ x y m).toNorm (row l₂ y z n).toNorm { experience := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide twoToFive.toNorm fiveToEight.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of work experience when the leave is fixed. Five years are
'од 2 до 5 година', which gives 24 working days, and 'од 5 до 8 година', which gives 26. One leave is fixed and no
number is both. One paragraph, neither row narrower than the other (three years are in the first only, six in the
second only), no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict twoToFive.toNorm fiveToEight.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { experience := years 3 }) (t₂ := { experience := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two rows meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : twoToFive.toNorm.scope s) (hb : fiveToEight.toNorm.scope s) :
    s.experience = years 5 := by
  have h₁ : s.experience.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.experience.val := hb.2.1
  rw [Qty.ext_iff']
  show s.experience.val = 12 * 5
  omega

/-- The same at every other shared end of the table: 2, 8, 11, 14, 17, 20 and 23 years. -/
theorem other_shared_ends :
    Collide (row "2" ⟨6⟩ (years 2) 22).toNorm (row "5" (years 2) (years 5) 24).toNorm ⟨years 2⟩ ∧
    Collide (row "8" (years 5) (years 8) 26).toNorm (row "11" (years 8) (years 11) 28).toNorm ⟨years 8⟩ ∧
    Collide (row "11" (years 8) (years 11) 28).toNorm (row "14" (years 11) (years 14) 30).toNorm ⟨years 11⟩ ∧
    Collide (row "14" (years 11) (years 14) 30).toNorm (row "17" (years 14) (years 17) 32).toNorm ⟨years 14⟩ ∧
    Collide (row "17" (years 14) (years 17) 32).toNorm (row "20" (years 17) (years 20) 33).toNorm ⟨years 17⟩ ∧
    Collide (row "20" (years 17) (years 20) 33).toNorm (row "23" (years 20) (years 23) 34).toNorm ⟨years 20⟩ ∧
    Collide (row "23" (years 20) (years 23) 34).toNorm (row "26" (years 23) (years 26) 35).toNorm ⟨years 23⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'до 5 година' read as below five years the rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 2), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 8)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih0685
