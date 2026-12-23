import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0885: a municipality may found general and special hospitals (Kanton 10 Zakon o zdravstvenoj zaštiti čl. 33 st. 4) vs a municipality may found a dom zdravlja, a spa, an institution for home care and a pharmacy (FBiH Zakon o zdravstvenoj zaštiti čl. 53 st. 5)

Formalized in MH-831.

Kanton 10 Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; čl. 33 is the 11/05 text),
čl. 33 st. 4: 'Općina može biti osnivačem: doma zdravlja, područne ambulante, ustanove za zdravstvenu njegu u domu,
ljekarne, lječilišta, opće i specijalne bolnice.'

FBiH Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 53:
* st. 1: 'Zdravstvenu djelatnost obavljaju zdravstvene ustanove koje osniva Federacija, kanton odnosno opština, te domaća i
  strana fizička ili pravna lica u svim oblicima svojine.'
* st. 2 the Federation, st. 3 cantons and the Federation together, st. 4 'Kanton može biti osnivač: bolnice, …', st. 5
  'Opština može biti osnivač doma zdravlja, lječilišta, ustanove za zdravstvenu njegu u kući i apoteke.', st. 6 private
  persons ('… opšte bolnice, specijalne bolnice, …').
* st. 7: 'Kantonalnim propisima može se bliže odrediti osnivanje zdravstvenih ustanova na primarnom nivou zdravstvene
  zaštite.'

**The reading (`Reading`).** St. 5 is worded as a permission; that a municipality may found nothing else is read a
contrario (`.exhaustive`):
* Čl. 53 divides the kinds of institution among the founders, each with its own list, and hospitals are in the lists of
  the canton (st. 4) and of private persons (st. 6), not in the municipality's.
* 75/13 čl. 1 amended st. 5 only to add 'lječilišta'. If the list were open, a municipality could have founded a spa
  before and the amendment would have changed nothing.
* St. 7 leaves to cantonal regulations the closer rules on founding at the primary level only; a hospital is secondary
  level (čl. 38 st. 1).
On the other reading (`.examples`) the federal law is silent on hospitals and nothing collides (`no_collision_examples`):
the finding rests on the first.

Modelling choices.
* Situation: a municipality of Kanton 10 founds a health institution in 2026. Conduct: the kind it founds. The further
  conditions of founding (opinion on justification, rješenje on conditions, čl. 56, 57) apply to every founder and are left
  out of both norms alike.
* St. 7 is written into what st. 5 leaves lawful: an institution at the primary level the cantonal law adds (the 'područna
  ambulanta') is no breach.
* A town ('grad') is not modelled; both texts name the municipality.
* Priority: two legal orders, so *specialis* and *posterior* do not order them. St. 7 gives way to cantonal rules only at
  the primary level, so it is no `yields` clause for hospitals; the cantonal law has none.
-/

namespace BihLaw.Findings.Bih0885

open BihLaw

/-- The kinds of institution in the two lists, and two neither gives a municipality. -/
inductive Kind where
  /-- 'dom zdravlja' -/
  | healthCentre
  /-- 'područna ambulanta' -/
  | localClinic
  /-- 'ustanova za zdravstvenu njegu u domu' / 'u kući' -/
  | homeCare
  /-- 'ljekarna' / 'apoteka' -/
  | pharmacy
  /-- 'lječilište' -/
  | spa
  /-- 'opća bolnica' -/
  | generalHospital
  /-- 'specijalna bolnica' -/
  | specialHospital
  /-- 'poliklinika' -/
  | polyclinic
  /-- 'zavod' -/
  | institute
  deriving DecidableEq, Repr

/-- The kinds at the primary level that only the cantonal list adds: the 'područna ambulanta' (Kanton 10 čl. 53, under
'Zdravstvene ustanove primarne zdravstvene zaštite'). -/
def Kind.addedPrimary : Kind → Bool
  | .localClinic => true
  | _ => false

/-- FBiH čl. 53 st. 5. -/
def Kind.inFederalList : Kind → Bool
  | .healthCentre | .spa | .homeCare | .pharmacy => true
  | _ => false

/-- Kanton 10 čl. 33 st. 4. -/
def Kind.inCantonalList : Kind → Bool
  | .healthCentre | .localClinic | .homeCare | .pharmacy | .spa | .generalHospital | .specialHospital => true
  | _ => false

inductive Founder where
  | federation
  | canton
  | municipality
  | privatePerson
  deriving DecidableEq, Repr

/-- The founding of a health institution in Kanton 10. -/
structure Founding where
  founder : Founder
  deriving DecidableEq, Repr

/-- What the municipality's list in FBiH čl. 53 st. 5 means for the kinds it does not name. -/
inductive Reading where
  /-- The list is complete, but for the primary level cantonal rules may specify (st. 7). -/
  | exhaustive
  /-- The list only names kinds a municipality may found and is silent on the others. -/
  | examples
  deriving DecidableEq, Repr

/-- Kanton 10 čl. 33 st. 4 (quoted above). Condition: the founder is a municipality. Allows: founding any listed kind. -/
def cantonal : Norm Founding Kind :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 33 st. 4" }
    enacted := 20051228
    scope := fun f => f.founder = .municipality
    deontic := .permission fun _ k => k.inCantonalList = true }

/-- FBiH čl. 53 st. 5 with st. 7 (quoted above), on a reading of the list. Condition: the founder is a municipality.
Compliant on `.exhaustive`: the kind is in the list, or is at the primary level and added by the cantonal rules st. 7
allows; on `.examples`: any kind. -/
def federal (r : Reading) : Norm Founding Kind :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 53 st. 5" }
    enacted := 20130928
    scope := fun f => f.founder = .municipality
    deontic := .duty fun _ k => r = .exhaustive → k.inFederalList = true ∨ k.addedPrimary = true }

/-- Witness: a municipality of Kanton 10 founds an institution in 2026. -/
def witness : Founding := { founder := .municipality }

/-- In 2026 the council of a municipality in Kanton 10 founds a municipal general hospital. Čl. 33 st. 4 of the cantonal
law allows it by name. The federal list for municipalities, read as complete, has no hospital, and a hospital is not at the
primary level cantonal rules may specify. The norms are of two legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict cantonal (federal .exhaustive) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    .generalHospital, rfl, fun h => (h rfl).elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The kinds that collide are exactly the two hospitals. -/
theorem colliding_kinds (k : Kind) :
    (k.inCantonalList = true ∧ ¬ (k.inFederalList = true ∨ k.addedPrimary = true)) ↔
      k = .generalHospital ∨ k = .specialHospital := by
  cases k <;> decide

/-- Control: if the federal list is not complete, nothing collides. -/
theorem no_collision_examples (f : Founding) : ¬ Collide cantonal (federal .examples) f :=
  fun ⟨_, _, _, _, hn⟩ => hn (fun h => Reading.noConfusion h)

/-- Control: another founder is outside both provisions. -/
theorem no_collision_other_founder (r : Reading) (f : Founding) (h : f.founder ≠ .municipality) :
    ¬ Collide cantonal (federal r) f :=
  fun ⟨hc, _, _⟩ => h hc.1

end BihLaw.Findings.Bih0885
