import BihLaw.Findings.Bih1765

/-!
# BIH-1768: mandatory permanent ban on running adult education programmes (TK Zakon o obrazovanju odraslih čl. 58 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1284. This module also holds what its twins BIH-1769 (TK čl. 58a) and BIH-1770 (USK čl. 65) share: decisions with a permanent ban,
the federal limit on them, the shape of a mandatory ban and the general theorem. The federal provisions (čl. 32 st. 4, 12 st. 2, 28 and 113
st. 2) are quoted in the module of BIH-1765, with the reasons for reading the ban on programmes as no additional kind of measure (čl. 28 st. 3)
and the six months as covering it; they hold here unchanged, since a ban without end is still the ban on the same activity.

**The cantonal law.** Закон о образовању одраслих, Službene novine Tuzlanskog kantona 9/15, 5/22. Čl. 58 is as 5/22 (its čl. 24) replaced it.
* čl. 58 st. 3: 'Za prekršaje iz stavka (1) ovog članka organizatoru naobrazbe odraslih izriče se zaštitna mjera trajne zabrane izvođenja
  programa naobrazbe odraslih i briše se iz Registra organizatora naobrazbe odraslih.'
* čl. 58 st. 1 tač. e: 'realizira programe u trajanju kraćem od propisanog člankom 32.'; čl. 32 st. 3: retraining and additional qualification
  programmes last at least six months ('најмање шест мјесеци').
* čl. 10 st. 1 and 2: organisers are schools, centres, institutions, 'удружења грађана, привредни субјекти и друга правна лица'.
* čl. 13 st. 6: an organiser deleted from the Register may apply for accreditation again after five years.

Modelling choices.
* 'Izriče se' is mandatory: the court has no choice of measure or length, where other cantons write 'može se izreći' (USK čl. 66 st. 3 'mogu se
  izreći' beside čl. 65 st. 3 'izriče se'). So the cantonal norm is a duty. If it only allowed the ban, the conflict would remain
  (`conflict_if_only_allowed`).
* 'Trajna' has no end. Even if čl. 13 st. 6 is taken to end the ban after five years, it is over six months (`conflict_if_five_years`).
* The deletion from the Register is an administrative consequence and is not modelled.

**Priority.** As in BIH-1765: two legal orders, no cantonal clause yields, and čl. 113 st. 2 does not settle the pair (`docs/method/conflicts.md`).
-/

namespace BihLaw.Findings.Bih1768

open BihLaw Bih1765

/-- What the court does about running the programmes, a permanent ban included. -/
inductive Measure where
  | noBan
  | ban (months : Nat)
  | permanentBan
  deriving Repr, DecidableEq

/-! ## The federal limit -/

/-- The measure keeps the federal limit: no ban, or one of at most six months ('u periodu do šest mjeseci'). A permanent ban does not. -/
def WithinSixMonths : Measure → Prop
  | .noBan => True
  | .ban m => m ≤ 6
  | .permanentBan => False

/-- ZP čl. 32 st. 4 with čl. 12 st. 2, the norm of BIH-1765 with a permanent ban among the decisions. Condition: the accused found responsible is a
legal person. -/
def limitWithPermanent : Norm Case Measure :=
  { source := limit.source
    enacted := limit.enacted
    scope := limit.scope
    overrides := limit.overrides
    deontic := .duty fun _ d => WithinSixMonths d }

/-- A decision of BIH-1765 as a measure. -/
def ofDecision : Decision → Measure
  | .noBan => .noBan
  | .ban m => .ban m

/-- On the decisions of BIH-1765 the limit is the same. -/
theorem same_limit (d : Decision) : (∀ m, d = .ban m → m ≤ 6) ↔ WithinSixMonths (ofDecision d) := by
  cases d with
  | noBan => exact ⟨fun _ => trivial, fun _ _ h => Decision.noConfusion h⟩
  | ban n => exact ⟨fun h => h n rfl, fun h m e => by cases e; exact h⟩

/-! ## The shape of the cantonal ban -/

/-- 'Za prekršaje iz stava … organizatoru … izriče se zaštitna mjera … zabrane izvođenja programa'. Conditions: an organiser of adult education, an
offence of paragraph `p`. Compliant: the measures in `required`. -/
def mandatoryBan (src : Source) (inForce : Nat) (p : Nat) (required : Measure → Prop) : Norm Case Measure :=
  { source := src
    enacted := inForce
    scope := fun c => c.organiser = true ∧ c.paragraph = p
    deontic := .duty fun _ d => required d }

/-- A legal person that organises adult education and committed an offence of paragraph `p`. -/
def offender (p : Nat) : Case := { legalPerson := true, organiser := true, paragraph := p }

/-- A cantonal duty to impose a ban, none of which keeps the federal limit, is in genuine conflict with it: no measure honours both. -/
theorem genuine_of_mandatory {src : Source} {inForce p : Nat} {required : Measure → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (h : ∀ d, required d → ¬ WithinSixMonths d) :
    GenuineConflict (mandatoryBan src inForce p required) limitWithPermanent :=
  ⟨offender p,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, fun d hd => h d hd.1 hd.2⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-! ## Tuzlanski kanton, čl. 58 -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о образовању одраслих",
    gazette := "Službene novine Tuzlanskog kantona 9/15, 5/22", article := "čl. 58 st. 3" }

/-- TK čl. 58 st. 3 (quoted above). Conditions: an organiser of adult education, an offence of st. 1. Compliant: the permanent ban only. The day
5/22 entered into force is not recorded in `corpus/`, so `enacted` is left 0; between two legal orders it has no effect. -/
def cantonal : Norm Case Measure := mandatoryBan cantonalSource 0 1 (· = .permanentBan)

/-- The witness in words: a centre for adult education, a legal person, runs a retraining programme in four months instead of at least six (čl. 58
st. 1 tač. e with čl. 32 st. 3). Retraining is formal education (čl. 15 st. 2 tač. e), which čl. 10 st. 1 leaves to institutions, so an association
could not be the organiser here (corrected in MH-1582). TK čl. 58 st. 3 orders the court to ban it from running programmes permanently; ZP čl. 32 st. 4 allows a ban of at most six
months. No ban at all breaches the first, a ban of some months too, and the permanent ban breaches the second. -/
theorem conflict : GenuineConflict cantonal limitWithPermanent :=
  genuine_of_mandatory "Tuzlanski" rfl fun d (hd : d = .permanentBan) h => by subst hd; exact h

/-! ## Controls -/

/-- If čl. 58 st. 3 only allowed the permanent ban, the canton would still allow what the federal law forbids. -/
theorem conflict_if_only_allowed :
    GenuineConflict { cantonal with deontic := .permission fun _ d => d = .noBan ∨ d = .permanentBan } limitWithPermanent :=
  ⟨offender 1,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .permanentBan, Or.inr rfl, id⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-- If the ban were taken to end after the five years of čl. 13 st. 6, it would still be over the federal limit. -/
theorem conflict_if_five_years : GenuineConflict (mandatoryBan cantonalSource 0 1 (· = .ban 60)) limitWithPermanent :=
  genuine_of_mandatory "Tuzlanski" rfl fun d (hd : d = .ban 60) h => by subst hd; exact absurd h (by decide : ¬ 60 ≤ 6)

/-- The federal limit under a reading of BIH-1765 (`Reading`). -/
def limitUnder (r : Reading) : Norm Case Measure :=
  { limitWithPermanent with scope := (Bih1765.limitUnder r).scope }

/-- On either reading not taken (the ban as an additional kind of measure, čl. 28 st. 3; the six months for the other restrictions only) nothing
would collide. -/
theorem no_conflict_on_other_readings (r : Reading) (hr : r.listedKind = false ∨ r.limitCoversBan = false) (n : Norm Case Measure) :
    ¬ GenuineConflict n (limitUnder r) := by
  intro ⟨_, h, _⟩
  have hs := h.2.1.1
  cases hr with
  | inl e => exact Bool.false_ne_true (e.symm.trans hs.2.1)
  | inr e => exact Bool.false_ne_true (e.symm.trans hs.2.2)

end BihLaw.Findings.Bih1768
