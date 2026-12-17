import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0329: ECTS per semester, of the third cycle and of medicine: a semester carries 30 ECTS, the third cycle 180, first-cycle medicine up to 360 (Okvirni zakon o visokom obrazovanju čl. 5 st. 1–3) vs at least 30, at least 180, and integrated medicine and dentistry at least 360 (RS Zakon o visokom obrazovanju čl. 16 st. 1, 6, 7)

Formalized in MH-536. Proved for the third cycle and the semester only; the medicine part of the claim is not
formalized (see the finding's explanation). The heading keeps the claim as filed in MH-146; MH-556 moved the
medicine pair to its own candidate, BIH-0540, and the finding's title now names the semester and the third cycle only.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; 59/09 changed only
čl. 6 and čl. 61), čl. 5 st. 1, third indent: 'treći ciklus vodi do akademskog zvanja doktora ili ekvivalenta, traje
tri godine i vrednuje se sa 180 ECTS bodova.' st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'
čl. 63 st. 1: harmonisation of RS laws with the framework.

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 did not change čl. 15 or 16),
čl. 16 st. 1: 'Jedan semestar studija vrednuje se sa najmanje 30 ECTS bodova u svakom ciklusu.' st. 7: 'Studije trećeg
ciklusa izvode se nakon akademskog studija drugog ciklusa, odnosno integrisanog studija, traju tri godine i vrednuju se
sa najmanje 180 ECTS bodova.' čl. 15 st. 2: 'jedan ECTS bod predstavlja, po pravilu, 30 sati ukupnog prosječnog
angažovanja studenta'; st. 3: 'Zbir od 60 ECTS bodova odgovara prosječnom ukupnom angažovanju studenta u okviru
40-časovne radne sedmice tokom jedne akademske godine …'.

Modelling choices.
* Situation: a third-cycle (doctoral) study programme in Republika Srpska that lasts `years` years (three, as both
  articles say) and follows a second cycle or an integrated study (the situation type).
* Conduct: the programme's credits, the ECTS of each semester (`perSemester`, every semester alike) and in all
  (`total`).
* The framework is a duty with fixed values: 30 per semester (st. 2) and 180 for the three-year third cycle (st. 1).
* The RS norm: 'najmanje' makes each value a floor, read as a permission of every value at or above it. Reading taken:
  čl. 15 st. 2–3 calibrate the credit (one ECTS 'po pravilu' 30 hours, 60 ECTS a full-time year) and do not cap the
  credits of a semester; čl. 16 st. 1 is the act's express rule on that value and names no ceiling. On the other reading
  (čl. 15 st. 3 caps a year at 60 ECTS) RS čl. 16 st. 1 and st. 7 allow nothing above 30 and 180 and there is no
  collision; that reading would leave 'najmanje' without effect.
* Binding force: framework čl. 63 st. 1. Whether the State could bind RS in higher education is a constitutional
  question this module does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0329

/-- A third-cycle study programme in Republika Srpska. -/
structure Programme where
  /-- Length in years. -/
  years : Nat
  deriving Repr

/-- The programme's credits: ECTS per semester (every semester alike) and in all. -/
structure Credits where
  perSemester : Nat
  total : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Framework čl. 5 st. 1, third indent, and st. 2: 'treći ciklus … traje tri godine i vrednuje se sa 180 ECTS
bodova'; 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'

Conditions encoded: a three-year third cycle. Compliant: 30 ECTS per semester and 180 in all. -/
def frameworkThirdCycle : Norm Programme Credits :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun p => p.years = 3
    deontic := .duty fun _ c => c.perSemester = 30 ∧ c.total = 180 }

/-- RS čl. 16 st. 1 and st. 7: 'Jedan semestar studija vrednuje se sa najmanje 30 ECTS bodova u svakom ciklusu.';
'Studije trećeg ciklusa izvode se nakon akademskog studija drugog ciklusa, odnosno integrisanog studija, traju tri
godine i vrednuju se sa najmanje 180 ECTS bodova.'

Conditions encoded: a three-year third cycle after a second cycle or an integrated study (the situation type).
Allowed: at least 30 ECTS per semester and at least 180 in all. -/
def rsThirdCycle : Norm Programme Credits :=
  ({ source := rsSource "čl. 16 st. 7"
     applies := fun p => p.years = 3
     allows := fun _ c => 30 ≤ c.perSemester ∧ 180 ≤ c.total } : Permission Programme Credits).toNorm

/-- Witness: a university in Republika Srpska adopts a three-year doctoral programme of six semesters of 35 ECTS
each, 210 ECTS in all. -/
def witness : Programme := { years := 3 }

def heavier : Credits := { perSemester := 35, total := 210 }

/-- In the witness both norms govern. The RS law allows 35 ECTS a semester and 210 in all (at least 30 and at least
180). The framework requires 30 a semester and 180 in all. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkThirdCycle rsThirdCycle :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨heavier, ⟨by decide, by decide⟩, fun ⟨h, _⟩ => by simp [heavier] at h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the credits the framework requires (30 a semester, 180 in all) are allowed by the RS law, so a
university can honour both; the collision is only with what the RS law allows beyond them. -/
theorem framework_credits_allowed_by_rs :
    match rsThirdCycle.deontic with
    | .permission p => p witness { perSemester := 30, total := 180 }
    | .duty _ => False :=
  ⟨by decide, by decide⟩

end BihLaw.Findings.Bih0329
