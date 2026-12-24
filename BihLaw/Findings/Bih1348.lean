import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1348: fixed-term employment of an employee (namještenik) in Tuzlanski kanton without a public advertisement: TK čl. 81 st. 2, 3 vs FBiH Zakon o namještenicima čl. 30 st. 7

Formalized in MH-1008.

TK Zakon o državnoj službi:
* čl. 81 st. 1: 'У случају дуже одсутности намјештеника са посла (боловање, породиљско одсуство, суспензија и сл.) може се примити
  намјештеник у радни однос на одређено вријеме до повратка одсутног намјештеника на посао а најдуже три године.' St. 2: 'Пријем у
  радни однос из става (1) овог члана врши се без јавног огласа', the person meeting the conditions of the post.
* čl. 81 st. 3: where the work of a vacant post is urgent and its filling approved, the head may 'упражњено радно мјесто намјештеника,
  без јавног огласа, попунити на одређено вријеме најдуже до 12 мјесеци, уз обавезу да се истовремено покрене поступак јавног
  оглашавања'.

FBiH Zakon o namještenicima (ZN):
* čl. 30 st. 6: 'Radni odnos na određeno vrijeme može se zasnovati i u slučaju zamjene odsutnog namještenika'.
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog
  Zakona.' Čl. 23 st. 1: 'Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se popuna tog radnog
  mjesta vrši putem javnog oglašavanja'; čl. 25 st. 1: the head admits from the list of those who meet the public advertisement.
* čl. 74 st. 1 tač. 8: fines fixed-term employment contrary to čl. 30.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The situation is one fixed-term employment; the conduct is whether a public advertisement preceded the admission and whether
  one was started with it (the duty of čl. 81 st. 3).
* Čl. 81 st. 1 and 3 are two grounds, so two cantonal norms. 'и сл.' is left out: only the three absences the text names are used.
* Čl. 30 st. 7 sends to čl. 23, which opens with the failure of the internal advertisement. That condition is kept in the federal
  scope, though a replacement need not be a 'vacant post': the conflict holds on the stricter reading as well.
* The advertisement that čl. 81 st. 3 has started at the same time is for the post's regular filling; it does not precede the
  fixed-term admission, so it does not meet ZN čl. 25 st. 1.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1348

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The absences čl. 81 st. 1 names: 'боловање, породиљско одсуство, суспензија'. -/
inductive Absence where
  | sickLeave
  | maternityLeave
  | suspension
  deriving DecidableEq, Repr

/-- Why a person is employed for a fixed term. -/
inductive Ground where
  /-- 'дуже одсутности намјештеника' / 'zamjene odsutnog namještenika' -/
  | replacement (absence : Absence)
  /-- 'хитног обављања послова упражњеног радног мјеста', its filling being approved or not -/
  | urgentVacancy (approved : Bool)
  | other
  deriving DecidableEq, Repr

/-- One fixed-term employment of an employee. -/
structure Employment where
  /-- A body of the canton, its cities or municipalities. -/
  inCanton : Bool
  /-- The post is one of a 'namještenik'. -/
  employeePost : Bool
  ground : Ground
  /-- Length in months. -/
  months : Nat
  /-- The person meets the prescribed conditions of the post. -/
  meetsConditions : Bool
  /-- 'ne može popuniti putem internog oglasa' (ZN čl. 23 st. 1) -/
  internalAdvertisementFailed : Bool
  deriving DecidableEq, Repr

structure Admission where
  /-- The person is admitted from the candidates of a public advertisement. -/
  afterPublicAdvertisement : Bool
  /-- The public advertising of the post is started at the time of the admission. -/
  advertisingStarted : Bool
  deriving DecidableEq, Repr

/-- TK čl. 81 st. 2 with st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee post; a longer absence the text names; at most three years; the person meets the
conditions. Allows: admission without a public advertisement. -/
def cantonalReplacement : Norm Employment Admission :=
  { source := tkSource "čl. 81 st. 2"
    enacted := 20210511
    scope := fun e => e.inCanton = true ∧ e.employeePost = true ∧ (∃ a, e.ground = .replacement a) ∧ e.months ≤ 36 ∧
      e.meetsConditions = true
    deontic := .permission fun _ a => a.afterPublicAdvertisement = false }

/-- TK čl. 81 st. 3 (quoted above).

Conditions encoded: a body in the canton; an employee post, vacant, its work urgent, its filling approved; at most 12 months.
Allows: admission without a public advertisement, the advertising being started at the same time. -/
def cantonalUrgent : Norm Employment Admission :=
  { source := tkSource "čl. 81 st. 3"
    enacted := 20210511
    scope := fun e => e.inCanton = true ∧ e.employeePost = true ∧ e.ground = .urgentVacancy true ∧ e.months ≤ 12
    deontic := .permission fun _ a => a.afterPublicAdvertisement = false ∧ a.advertisingStarted = true }

/-- ZN čl. 30 st. 7 with čl. 1, 23 st. 1 and 25 st. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; a fixed-term employment of an employee, on any ground; the internal
advertisement failed. No exception for urgency or replacement. Compliant: admission from a public advertisement. -/
def federal : Norm Employment Admission :=
  { source := znSource "čl. 30 st. 7"
    enacted := 20050816
    scope := fun e => e.inCanton = true ∧ e.employeePost = true ∧ e.internalAdvertisementFailed = true
    deontic := .duty fun _ a => a.afterPublicAdvertisement = true }

/-- Witness: an employee of a cantonal body is on maternity leave; no employee of another body answered an internal advertisement;
the head employs a qualified person from outside for 12 months. -/
def witness : Employment :=
  { inCanton := true, employeePost := true, ground := .replacement .maternityLeave, months := 12, meetsConditions := true,
    internalAdvertisementFailed := true }

/-- In the witness the cantonal law has the admission made without a public advertisement; ZN has fixed-term admissions, the
replacement of an absent employee among them (čl. 30 st. 6), go through one. -/
theorem conflict : GenuineConflict cantonalReplacement federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨_, rfl⟩, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false, false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness of the second ground: a vacant post, urgent work, the filling approved, for 12 months. -/
def witnessUrgent : Employment :=
  { inCanton := true, employeePost := true, ground := .urgentVacancy true, months := 12, meetsConditions := true,
    internalAdvertisementFailed := true }

/-- The same conflict for urgent work: starting the advertising with the admission does not make the admission follow it. -/
theorem conflict_urgent : GenuineConflict cantonalUrgent federal :=
  ⟨witnessUrgent, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on any other ground čl. 81 allows no admission without a public advertisement. -/
theorem no_collision_other (e : Employment) (h : e.ground = .other) :
    ¬ Collide cantonalReplacement federal e ∧ ¬ Collide cantonalUrgent federal e := by
  constructor
  · intro hc
    obtain ⟨a, ha⟩ := hc.1.1.2.2.1
    exact Ground.noConfusion (h.symm.trans ha)
  · intro hc
    exact Ground.noConfusion (h.symm.trans hc.1.1.2.2.1)

end BihLaw.Findings.Bih1348
