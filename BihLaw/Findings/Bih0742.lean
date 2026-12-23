import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0742: annual leave of a BPK Goražde police officer with exactly five years of service: increased by 2 working days ('od 3 do 5 godina') vs by 4 ('od 5 do 7 godina') (Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde čl. 112 st. 2 tač. e, f)

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde
(Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21;
the corrections and 11/21 applied in `corpus/`, not an official consolidation; čl. 112 st. 2 is the text of 13/19).
Formalized in MH-769; the counterpart of BIH-0685 (Tuzlanski).

The texts.
* Čl. 112 st. 1: 'Policijski službenik ima pravo na najmanje 20, a najviše 36 radnih dana plaćenog godišnjeg odmora.'
* Čl. 112 st. 2: 'Dužina trajanja godišnjeg odmora utvrđuje se na način da se polazni osnov godišnjeg odmora (najmanji
  broj radnih dana) iz stava 1.ovog člana uvećava prema sljedećim osovama i mjerilima:' and, for service, 'e) za
  ostvareni radni staž od 3 do 5 godina 2 radna dana', 'f) … od 5 do 7 godina 4 radna dana', 'g) … od 7 do 10 godina 5
  radnih dana', 'h) … od 10 do 12 godina 6', 'i) … od 12 do 15 godina 7', 'j) … od 15 do 20 godina 9', 'k) … od 20 do 25
  godina 11', 'l) … preko 25 godina 12 radnih dana'. Tač. a–d (education) and m–o (invalids, war decorations, mothers)
  are other grounds, which add to the one for service.

Readings the proof rests on.
* Endpoints: 'od x do y' includes both x and y (the ordinary meaning of 'od' and 'do', as in BIH-0270 and BIH-0685). The
  list itself supports it for 'do': its last band begins 'preko 25 godina', above 25, so an officer with exactly 25 years
  has an increase for service only if 'od 20 do 25 godina' includes 25. Read 'do 5 godina' as below five years and the
  collision disappears; that is the finding's doubt.
* The bands for service are alternatives: each says by how much the base 'uvećava' for one fact, the length of service,
  and they rise with it. Adding tač. e and f at five years would give 6 days, more than an officer with eight years gets
  (5). So the body that fixes the leave must grant exactly the days of the officer's band.

What does not decide it.
* One act and one paragraph: no *lex posterior*. The bands cross (four years: the first only; six: the second only).
* The act has no most-favourable-right clause. Its čl. 108 applies the federal Zakon o radu 'ukoliko nije drugačije
  određeno ovim Zakonom'; čl. 19 st. 3 of that law chooses between the law, a collective agreement, a work rulebook and an
  employment contract, not between two items of a cantonal law, so it is not encoded as a `yields` (as in BIH-0685).
* The ceiling of 36 days (st. 1) does not remove the difference: an officer with the highest increase for education and
  none of tač. m–o has 26 days (20 + 4 + 2) or 28 (20 + 4 + 4).

Modelling choices.
* Situation: a police officer of the canton's Police Administration (čl. 2) by the length of service when the leave is
  fixed, as a whole number of months. The witness has exactly five years, not a day more. Below three years there is no
  increase for service; not modelled.
* Conduct: the working days added to the base for service (`Qty .workingDay`), the other grounds being the same whichever
  band is taken.
-/

namespace BihLaw.Findings.Bih0742

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Service ('ostvareni radni staž') when the leave is fixed. -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- An item 'za ostvareni radni staž od … do …' of čl. 112 st. 2, both ends included, and the working days it adds. -/
def row (item : String) (lo hi : Qty .month) (added : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 112 st. 2 tač. " ++ item)
    measure := Officer.service
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays added }

/-- Čl. 112 st. 2 tač. e: "Dužina trajanja godišnjeg odmora utvrđuje se na način da se polazni osnov godišnjeg odmora …
uvećava prema sljedećim osovama i mjerilima: … za ostvareni radni staž od 3 do 5 godina 2 radna dana".

Conditions encoded: from three to five years of service, both included. Compliant: 2 working days are added. -/
def threeToFive : ClassRule Officer .month .workingDay := row "e" (years 3) (years 5) 2

/-- Čl. 112 st. 2 tač. f: "… za ostvareni radni staž od 5 do 7 godina 4 radna dana".

Conditions encoded: from five to seven years of service, both included. Compliant: 4 working days are added. -/
def fiveToSeven : ClassRule Officer .month .workingDay := row "f" (years 5) (years 7) 4

/-- Witness: an officer with exactly five years of service. -/
def witness : Officer := { service := years 5 }

/-- Two bands that share an end and add different leave collide there. -/
theorem collide_at_shared_end (l₁ l₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row l₁ x y m).toNorm (row l₂ y z n).toNorm { service := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide threeToFive.toNorm fiveToSeven.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of service when the leave is fixed. Five years are 'od 3 do 5
godina', which adds 2 working days, and 'od 5 do 7 godina', which adds 4. One increase for service is fixed and no number
is both. One paragraph, neither band narrower than the other (four years are in the first only, six in the second only),
no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict threeToFive.toNorm fiveToSeven.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { service := years 4 }) (t₂ := { service := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two bands meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : threeToFive.toNorm.scope s) (hb : fiveToSeven.toNorm.scope s) :
    s.service = years 5 := by
  have h₁ : s.service.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.service.val := hb.2.1
  rw [Qty.ext_iff']
  show s.service.val = 12 * 5
  omega

/-- The same at every other shared end of the list: 7, 10, 12, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "f" (years 5) (years 7) 4).toNorm (row "g" (years 7) (years 10) 5).toNorm ⟨years 7⟩ ∧
    Collide (row "g" (years 7) (years 10) 5).toNorm (row "h" (years 10) (years 12) 6).toNorm ⟨years 10⟩ ∧
    Collide (row "h" (years 10) (years 12) 6).toNorm (row "i" (years 12) (years 15) 7).toNorm ⟨years 12⟩ ∧
    Collide (row "i" (years 12) (years 15) 7).toNorm (row "j" (years 15) (years 20) 9).toNorm ⟨years 15⟩ ∧
    Collide (row "j" (years 15) (years 20) 9).toNorm (row "k" (years 20) (years 25) 11).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 5 godina' read as below five years the bands never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih0742
