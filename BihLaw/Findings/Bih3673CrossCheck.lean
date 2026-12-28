import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3673, cross-check (MH-2717)

Second formalization, written without reading `BihLaw.Findings.Bih3673` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law** (Službeni glasnik Republike Srpske 13/10, 61/13, 68/20):

* čl. 36 st. 5: "Уз одлуку о упућивању у васпитни центар суд може изрећи и неку од мјера појачаног надзора."
* čl. 48 st. 1: "Ако је малољетник учинио више кривичних дјела у стицају, а суд одлучи да изрекне васпитну мјеру,
  цијени јединствено сва дјела и изриче само једну васпитну мјеру, осим у случају предвиђеном у члану 40. став 1. овог
  закона."; st. 2: the same when the court learns of another offence after the measure was imposed.
* čl. 40 st. 1: "При изрицању неке од васпитних мјера појачаног надзора из чл. 37, 38. и 39. овог закона, суд може
  малољетнику одредити једну или више посебних обавеза из члана 35. овог закона …"
* čl. 32 st. 1: the educational measures: "судски укор, посебне обавезе и упућивање у васпитни центар" (tač. а), the
  three kinds of "појачани надзор" (tač. б), the three "заводске мјере" (tač. в). So the centre and the supervision
  are
  two educational measures.

*Is čl. 48 a limit on the power of čl. 36 st. 5?* (`conflicts.md`, "A ban on using a power the same act gives".) Its
conditions are not all met: čl. 36 st. 5 names no listed grounds, and no other ban of the law on the same conduct
shows
how such bans are read. Čl. 48 st. 1 names one exception, čl. 40 st. 1, and passes over čl. 36 st. 5. Controls:
`no_collision_if_ban_limits_power` (the ban prevails in concurrence), and `no_collision_if_one_decision` ("само једну"
only against a measure for each offence, so that a combination the law allows for one offence stays allowed).
-/

namespace BihLaw.Findings.Bih3673CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Закон о заштити и поступању са дјецом и малољетницима у кривичном поступку",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- What the court has decided to impose. -/
inductive Sanction where
  /-- čl. 36: the educational centre -/
  | centre
  /-- another educational measure of čl. 32 st. 1 -/
  | otherEducational
  /-- juvenile prison (čl. 50), or no sanction -/
  | noEducational
  deriving Repr, DecidableEq

/-- A court decides on a juvenile. -/
structure Situation where
  /-- several offences in concurrence (čl. 48 st. 1), or another offence found after a measure was imposed (st. 2) -/
  concurrence : Bool
  sanction : Sanction
  deriving Repr, DecidableEq

/-- The educational measures in the court's decision, by the kinds of čl. 32 st. 1. -/
structure Decision where
  reprimand : Bool
  obligations : Bool
  centre : Bool
  supervision : Bool
  institution : Bool
  deriving Repr, DecidableEq

/-- How many educational measures the decision holds. -/
def Decision.count (d : Decision) : Nat :=
  d.reprimand.toNat + d.obligations.toNat + d.centre.toNat + d.supervision.toNat + d.institution.toNat

/-- The case of čl. 40 st. 1: special obligations beside supervision, and nothing else. -/
def Decision.IsCase40 (d : Decision) : Prop :=
  d = ⟨false, true, false, true, false⟩

/-- The centre and a measure of supervision, as čl. 36 st. 5 allows. -/
def centreAndSupervision : Decision := ⟨false, false, true, true, false⟩

/-- Čl. 36 st. 5: with the decision on the centre the court may also impose a measure of supervision. -/
def mayAddSupervision : Norm Situation Decision :=
  { source := zakon "čl. 36 st. 5",
    scope := fun s => s.sanction = .centre,
    deontic := .permission fun _ d => d = centreAndSupervision }

/-- Čl. 48 st. 1 (and 2): several offences and an educational measure: only one, except in the case of čl. 40 st. 1. -/
def onlyOne : Norm Situation Decision :=
  { source := zakon "čl. 48 st. 1",
    scope := fun s => s.concurrence = true ∧ s.sanction ≠ .noEducational,
    deontic := .duty fun _ d => d.count = 1 ∨ d.IsCase40 }

/-- Two offences in concurrence; the court sends the juvenile to the centre. -/
def witness : Situation := { concurrence := true, sanction := .centre }

def oneOffence : Situation := { witness with concurrence := false }

def otherMeasure : Situation := { witness with sanction := .otherEducational }

theorem centreAndSupervision_forbidden :
    ¬ (centreAndSupervision.count = 1 ∨ centreAndSupervision.IsCase40) := by
  intro h
  rcases h with h | h
  · exact absurd h (by decide)
  · exact absurd (show centreAndSupervision = ⟨false, true, false, true, false⟩ from h) (by decide)

/-- They collide for every juvenile with several offences who is sent to the centre. -/
theorem collide_of (s : Situation) (hc : s.concurrence = true) (hs : s.sanction = .centre) :
    Collide mayAddSupervision onlyOne s :=
  ⟨Norm.applies_of_no_exceptions rfl hs,
    Norm.applies_of_no_exceptions rfl ⟨hc, by rw [hs]; decide⟩,
    centreAndSupervision, rfl, centreAndSupervision_forbidden⟩

/-- A juvenile has committed two offences in concurrence and the court sends them to the centre. Čl. 36 st. 5 lets it
add a measure of supervision; čl. 48 st. 1 allows one educational measure and excepts only obligations beside
supervision. The conditions cross (one offence and the centre; several offences and another measure), so neither
article is the special rule. -/
theorem conflict : GenuineConflict mayAddSupervision onlyOne :=
  ⟨witness, collide_of witness rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := oneOffence) rfl (by simp [onlyOne, oneOffence]))
      (not_moreSpecific_of (t := otherMeasure) (by simp [onlyOne, otherMeasure, witness])
        (by simp [mayAddSupervision, otherMeasure]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: what čl. 48 excepts, obligations beside supervision, keeps it. -/
theorem case40_allowed (s : Situation) (hs : onlyOne.scope s) :
    onlyOne.applies s ∧ ((⟨false, true, false, true, false⟩ : Decision).count = 1 ∨
      Decision.IsCase40 ⟨false, true, false, true, false⟩) :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Or.inr rfl⟩

/-- Control: čl. 36 st. 5 if čl. 48 were a limit on it. -/
def mayAddUnlessConcurrence : Norm Situation Decision :=
  { mayAddSupervision with
    exceptions := [{ source := zakon "čl. 48 st. 1", holds := fun s => s.concurrence = true }] }

theorem no_collision_if_ban_limits_power : ¬ GenuineConflict mayAddUnlessConcurrence onlyOne := by
  intro ⟨s, hc, _⟩
  exact hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1.1

/-- Control: čl. 48 st. 1 if it only forbade a separate measure for each offence, and left the combinations the law
allows for one offence. -/
def oneDecision : Norm Situation Decision :=
  { onlyOne with
    deontic := .duty fun _ d => d.count = 1 ∨ d.IsCase40 ∨ d = centreAndSupervision }

theorem no_collision_if_one_decision : ¬ GenuineConflict mayAddSupervision oneDecision := by
  intro ⟨_, hc, _⟩
  obtain ⟨d, hd, hn⟩ := hc.2.2
  exact hn (Or.inr (Or.inr hd))

end BihLaw.Findings.Bih3673CrossCheck
