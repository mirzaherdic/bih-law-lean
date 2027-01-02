import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4431: unemployment benefit in Kanton 10 after exactly five years at work: three months ('od osam mjeseci do 5 godina') vs six ('od 5 do 10 godina') (K10 law 1/13 čl. 29 st. 1 tač. 1, 2)

Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije (Narodne novine Hercegbosanske županije 1/13). Formalized in MH-3761, on the endpoint reading of BIH-0804.

The texts.
* Čl. 29 st. 1: 'Novčana naknada iz članka 28. ovog Zakona isplaćuje se neuposlenoj osobi: 1. tri mjeseca-ako je provela na radu od osam mjeseci do 5 godina; 2. šest mjeseci-ako je provela na radu od 5 do 10 godina; 3. devet mjeseci-ako je provela na
  radu od 10 do 15 godina; 4. 12 mjeseci-ako je provela na radu od 15 do 25 godina; 5. 15 mjeseci-ako je provela na radu od 25 do 30 godina; 6. 18 mjeseci-ako je provela na radu od 30 do 35 godina; 7. 24 mjeseca-ako je provela na radu više 35 godina.'
* Čl. 27 st. 2: 'kao godinu dana smatra se vrijeme od 12 mjeseci'; st. 3: time at work is the time of compulsory insurance.

Readings the proof rests on.
* 'Od x do y' includes both ends. The list supports it for 'do': its last point is 'više 35 godina', so exactly 35 years have a point only if 'od 30 do 35' includes 35. Read 'do 5 godina' as below five and the collision disappears
  (`apart_if_exclusive`): the finding's doubt.
* A point fixes how long the benefit is paid; one person has one duration.

What does not decide it. One act and one paragraph; the points cross (four years: the first only; six: the second only). The act has no clause for the more favourable right here: 'ako je to za nju povoljnije' stands only in st. 3, on the rest of an
interrupted benefit. The federal law (čl. 30 st. 2) has the same list with the same shared ends.

Modelling choices. Time at work in whole months, since the first point begins at eight; the witness has not a day more than five years. Conduct: the months of benefit granted.
-/

namespace BihLaw.Findings.Bih4431

open BihLaw BihLaw.Patterns

/-- A person whose benefit is being fixed. -/
structure Person where
  /-- has the right to the benefit (čl. 27 st. 1, 32, 35) -/
  entitled : Bool
  /-- time at work that counts (čl. 27 st. 2 and 3, čl. 29 st. 2) -/
  atWork : Qty .month
  deriving Repr

/-- `n` years, in months (čl. 27 st. 2). -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

/-- A point 'od … do …' of čl. 29 st. 1, both ends included, and the months of benefit it gives. Condition besides the band: the right to the benefit. -/
def point (number : String) (lo hi : Qty .month) (months : Nat) : ClassRule Person .month .month :=
  { source :=
      { jurisdiction := .canton "10", rank := .law,
        act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
        gazette := "Narodne novine Hercegbosanske županije 1/13", article := "čl. 29 st. 1 tač. " ++ number }
    enacted := 20130122
    conditions := fun p => p.entitled = true
    measure := Person.atWork
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := ⟨months⟩ }

/-- Tač. 1: 'tri mjeseca-ako je provela na radu od osam mjeseci do 5 godina'. -/
def upToFive : ClassRule Person .month .month := point "1" ⟨8⟩ (years 5) 3

/-- Tač. 2: 'šest mjeseci-ako je provela na radu od 5 do 10 godina'. -/
def fiveToTen : ClassRule Person .month .month := point "2" (years 5) (years 10) 6

/-- Tač. 3: 'devet mjeseci-ako je provela na radu od 10 do 15 godina'. -/
def tenToFifteen : ClassRule Person .month .month := point "3" (years 10) (years 15) 9

/-- Tač. 4: '12 mjeseci-ako je provela na radu od 15 do 25 godina'. -/
def fifteenTo25 : ClassRule Person .month .month := point "4" (years 15) (years 25) 12

/-- Tač. 5: '15 mjeseci-ako je provela na radu od 25 do 30 godina'. -/
def from25To30 : ClassRule Person .month .month := point "5" (years 25) (years 30) 15

/-- Tač. 6: '18 mjeseci-ako je provela na radu od 30 do 35 godina'. -/
def from30To35 : ClassRule Person .month .month := point "6" (years 30) (years 35) 18

/-- A person with the right to the benefit and exactly `n` years at work. -/
def withYears (n : Nat) : Person := { entitled := true, atWork := years n }

/-- Two points that share an end and give different months collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x z : Qty .month} {n a b : Nat} (hx : x ≤ years n) (hz : years n ≤ z)
    (hne : a ≠ b) : Collide (point p₁ x (years n) a).toNorm (point p₂ (years n) z b).toNorm (withYears n) :=
  ClassRule.collide
    (ClassRule.applies_of rfl ⟨hx, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of rfl ⟨Nat.le_refl _, hz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

/-- The witness in words: a person with exactly five years of insurance loses the job and has the right to the benefit. Five years are 'od osam mjeseci do 5 godina', three months, and 'od 5 do 10 godina', six. One duration is fixed and it cannot be
both. One paragraph, neither point narrower than the other, no clause on priority. -/
theorem conflict : GenuineConflict upToFive.toNorm fiveToTen.toNorm :=
  genuine_of_one_act (collide_at_shared_end _ _ (by decide) (by decide) (by decide)) rfl
    (t₁ := withYears 4) (t₂ := withYears 6)
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two points meet at five years only. -/
theorem overlap_only_at_five (p : Person) (ha : upToFive.toNorm.scope p) (hb : fiveToTen.toNorm.scope p) :
    p.atWork = years 5 := by
  have h₁ : p.atWork.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ p.atWork.val := hb.2.1
  rw [Qty.ext_iff']
  show p.atWork.val = 12 * 5
  omega

/-- The same at the other shared ends: 10, 15, 25 and 30 years. -/
theorem other_shared_ends :
    Collide fiveToTen.toNorm tenToFifteen.toNorm (withYears 10) ∧
    Collide tenToFifteen.toNorm fifteenTo25.toNorm (withYears 15) ∧
    Collide fifteenTo25.toNorm from25To30.toNorm (withYears 25) ∧
    Collide from25To30.toNorm from30To35.toNorm (withYears 30) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 5 godina' read as below five years the two points never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast ⟨8⟩, .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 10)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih4431
