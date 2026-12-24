import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0759: annual leave of an SBK police officer with exactly five years of service: increased by 2 working days ('od 3 do 5 godina') vs by 4 ('od 5 do 7 godina') (Zakon o policijskim službenicima Kantona Središnja Bosna čl. 101 st. 2 tač. b podtač. 1, 2)

Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09,
with 9/18 and 7/24 applied in `corpus/`; Croatian edition, not an official consolidation). St. 1 and 2 are read as
7/24 čl. 28 left them (in force on 15 June 2024). Formalized in MH-776, on the readings of BIH-0710 (Zeničko-dobojski) and
BIH-0685 (Tuzlanski).

The texts.
* Čl. 101 st. 1: 'Policijski službenici imaju pravo na najmanje 18, a najviše 30 radnih dana plaćenoga godišnjeg
  odmora.'
* Čl. 101 st. 2: 'Polazna osnova za utvrđivanje trajanja godišnjeg odmora (najmanji broj radnih dana) iz stavka (1)
  ovoga članka za policijske službenike uvećava se prema sljedećim osnovama i kriterijima:' and, 'b) na osnovi radnog
  staža', 'za ostvareni radni staž od 3 do 5 godina – 2 radna dana' (1), 'od 5 do 7 godina – 4' (2), 'od 7 do 10 godina
  – 5' (3), 'od 10 do 12 godina – 6' (4), 'od 12 do 15 godina – 7' (5), 'od 15 do 20 godina – 9' (6), 'od 20 do 25 godina
  – 11' (7), 'preko 25 godina – 12' (8); beside them increases for education (a) and for health and social
  circumstances (c).

Readings the proof rests on.
* Endpoints: 'od x do y' includes both x and y (the ordinary meaning, as in BIH-0270). The list itself supports it for
  'do': its last band begins 'preko 25 godina', above 25, so an officer with exactly 25 years has an increase only if
  'od 20 do 25 godina' includes 25. Read 'do 5 godina' as below five years and the collision disappears
  (`apart_if_exclusive`); that is the finding's doubt.
* The bands for service are alternatives: the longer the service, the larger the one increase for it. They are not
  added to each other: no officer is in two bands except at a shared end.
  Increases on other grounds (tač. a, c) are added and are the same whichever band applies, so they are not modelled.
* The ceiling of 30 days (st. 1) does not hide the difference at five years: the base of 18, at most 4 days for
  education and 2 or 4 for service stay below it, unless many increases of tač. c are added. The same holds at 7, 10, 12
  and 15 years. At 20 years it always hides it (corrected in MH-1130): 18, at least 3 days for education and 9 for
  service are already 30, so the two increases differ and the leave does not
  (`BihLaw.Findings.Bih0759CrossCheck.no_collision_20`).

What does not decide it.
* One act and one paragraph: no *lex posterior*. The bands cross (four years: the first only; six: the second only).
* The act has no most-favourable-right clause such as the one that settled BIH-0392 (USK law čl. 97 st. 2). Its čl. 97
  applies the federal Zakon o radu, other laws and collective agreements 'ako nije drugačije određeno ovim zakonom';
  čl. 19 st. 3 of the Zakon o radu gives the worker the most favourable right where a right is regulated differently
  'ovim zakonom, kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu'. That clause chooses between those four
  sources; two bands of a cantonal law are neither, so it is not encoded as a `yields`.

Modelling choices.
* Situation: a police officer of the canton's Police Administration (čl. 2 st. 1) by length of service when the leave is
  fixed (čl. 101 st. 5), in whole months. The witness has exactly five years, not a day more.
* Conduct: the working days by which the base leave is increased for service (`Qty .workingDay`).
-/

namespace BihLaw.Findings.Bih0759

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Completed service ('ostvareni radni staž') when the leave is fixed. -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- A band 'za ostvareni radni staž od … do …' of čl. 101 st. 2 tač. b, both ends
included, and the working days it adds. -/
def band (point : String) (lo hi : Qty .month) (increase : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 101 st. 2 tač. b podtač. " ++ point)
    measure := Officer.service
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays increase }

/-- Čl. 101 st. 2 tač. b podtač. 1: "Polazna osnova za utvrđivanje trajanja godišnjeg odmora (najmanji broj
radnih dana) iz stavka (1) ovoga članka za policijske službenike uvećava se prema sljedećim osnovama i kriterijima: … b)
na osnovi radnog staža: 1) za ostvareni radni staž od 3 do 5 godina – 2 radna dana".

Conditions encoded: from three to five years of service, both included. Compliant: an increase of 2 working days. -/
def threeToFive : ClassRule Officer .month .workingDay := band "1" (years 3) (years 5) 2

/-- Čl. 101 st. 2 tač. b podtač. 2: "za ostvareni radni staž od 5 do 7 godina – 4 radna dana".

Conditions encoded: from five to seven years of service, both included. Compliant: an increase of 4 working days. -/
def fiveToSeven : ClassRule Officer .month .workingDay := band "2" (years 5) (years 7) 4

/-- Witness: an officer with exactly five years of service. -/
def witness : Officer := { service := years 5 }

/-- Two bands that share an end and give different increases collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (band p₁ x y m).toNorm (band p₂ y z n).toNorm { service := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide threeToFive.toNorm fiveToSeven.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of service when the leave for the year is fixed. Five years
are 'od 3 do 5 godina', which adds 2 working days, and 'od 5 do 7 godina', which adds 4. One increase for service is
fixed and no number is both. One paragraph, neither band narrower than the other (four years are in the first only, six
in the second only), no clause on priority: the collision is genuine. -/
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

/-- The increases differ in the same way at every other shared end of the list: 7, 10, 12, 15 and 20 years (at 20 the
ceiling of st. 1 makes the leave the same, see the module's introduction). -/
theorem other_shared_ends :
    Collide (band "2" (years 5) (years 7) 4).toNorm (band "3" (years 7) (years 10) 5).toNorm ⟨years 7⟩ ∧
    Collide (band "3" (years 7) (years 10) 5).toNorm (band "4" (years 10) (years 12) 6).toNorm ⟨years 10⟩ ∧
    Collide (band "4" (years 10) (years 12) 6).toNorm (band "5" (years 12) (years 15) 7).toNorm ⟨years 12⟩ ∧
    Collide (band "5" (years 12) (years 15) 7).toNorm (band "6" (years 15) (years 20) 9).toNorm ⟨years 15⟩ ∧
    Collide (band "6" (years 15) (years 20) 9).toNorm (band "7" (years 20) (years 25) 11).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 5 godina' read as below five years the bands never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih0759
