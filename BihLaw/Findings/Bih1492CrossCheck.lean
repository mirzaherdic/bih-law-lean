import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Patterns.Numeric

/-!
# BIH-1492, cross-check (MH-1362)

Second formalization, written without reading `BihLaw.Findings.Bih1492` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1362 and the text in
`corpus/canton-tuzlanski/zakon-o-placama-i-naknadama-u-organima-vlasti-tuzlanskog-kantona/` (2/25, as published).

**The texts.**

* čl. 5 st. 1: "Visina osnovice i boda za obračun plaća utvrđuje se Zakonom o izvršenju Proračuna Kantona, odnosno Odlukom o
  privremenom financiranju Kantona, a na temelju prethodno postignutog dogovora između Vlade … i reprezentativnog sindikata, i
  primjenjuje se od 01.01. za svaku narednu godinu."
* čl. 5 st. 2: "Ukoliko se ne postigne dogovor o visini osnovice i boda za obračun plaće, Vlada Kantona će utvrditi osnovicu i
  bod, pri čemu visina osnovice ne može biti niža od prethodno dogovorene, odnosno važeće, niti veća od osnovice utvrđene za
  federalne organe državne službe."
* čl. 2 tač. i): the base is "novčani iznos u konvertibilnim markama".

**Readings.** 'niža od prethodno dogovorene, odnosno važeće': the text does not say which counts where the agreed base and the
base in force differ. The duty below asks only that the base be not lower than *one* of them, the weakest reading, so the
proof holds on every other. 'ne može biti niža … niti veća': both limits bind together. St. 1 sets no upper limit on the base the
Government and the union agree, so a base in force above the federal one is a case the article itself admits.

**What complying means.** Setting a base within both limits, and a point ('bod'). Setting none does not comply ('će utvrditi').
The act has no exception to st. 2 and no rule on which limit gives way.
-/

namespace BihLaw.Findings.Bih1492CrossCheck

open BihLaw BihLaw.Patterns

/-- The Government of the Canton before a new year. -/
structure Situation where
  /-- st. 2: "Ukoliko se ne postigne dogovor o visini osnovice i boda" -/
  agreementReached : Bool
  /-- "prethodno dogovorene": the base agreed before -/
  agreedBefore : Qty .fening
  /-- "odnosno važeće": the base in force -/
  inForce : Qty .fening
  /-- "osnovice utvrđene za federalne organe državne službe" -/
  federalBase : Qty .fening

/-- What the Government does: the base and the point it sets, if it sets them. -/
structure Conduct where
  base : Option (Qty .fening)
  pointSet : Bool

/-- čl. 5 st. 2. The one condition is that no agreement is reached. -/
def setBase : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona"
        gazette := "Službene novine Tuzlanskog kantona 2/25"
        article := "čl. 5 st. 2" }
    enacted := 20250130
    scope := fun s => s.agreementReached = false
    deontic := .duty fun s c => c.pointSet = true ∧
      ∃ b, c.base = some b ∧ (s.agreedBefore ≤ b ∨ s.inForce ≤ b) ∧ b ≤ s.federalBase }

/-- Without an agreement, whenever the base agreed before and the base in force are both above the federal one, no conduct
complies. -/
theorem impossibleAt {s : Situation} (hs : s.agreementReached = false) (h1 : s.federalBase < s.agreedBefore)
    (h2 : s.federalBase < s.inForce) : ImpossibleDutyAt setBase s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, b, _, hlow, hhigh⟩
  simp only [Qty.le_def, Qty.lt_def] at *
  omega

/-- No agreement for the next year; the base agreed before is still in force and is 400 KM, the federal one 380 KM (assumed
figures). -/
def witness : Situation :=
  { agreementReached := false, agreedBefore := km 400, inForce := km 400, federalBase := km 380 }

/-- The Government must set a base of at least 400 KM and at most 380 KM. -/
theorem defect : ImpossibleDuty setBase :=
  ⟨witness, impossibleAt rfl (by decide) (by decide)⟩

/-- The duty can be met wherever the base in force is not above the federal one: the defect is exactly the crossed limits. -/
theorem meetable_of_not_above {s : Situation} (h : s.inForce ≤ s.federalBase) : ¬ ImpossibleDutyAt setBase s := by
  intro ⟨_, hno⟩
  exact hno ⟨some s.inForce, true⟩ ⟨rfl, s.inForce, rfl, Or.inr (Nat.le_refl _), h⟩

end BihLaw.Findings.Bih1492CrossCheck
