import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1529: a union of a branch in Kanton 10 registered for less than twelve months: representative (K10 čl. 122, 126, 130 st. 4) vs not (ZR čl. 5 st. 1 tač. a, 7 st. 2, 21 st. 4)

Formalized in MH-1060. The conflict rests on an open term: whether 'drugim zakonom' in čl. 1 of the cantonal law reaches the federal
special law. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o reprezentativnosti sindikata
i udruženja poslodavaca (Službene novine Federacije BiH 103/21; "ZR").

* K10 čl. 122: the union must 'a. biti registriran kod mjerodavnog tijela, sukladno zakonu; b. financirati se pretežno iz članarina i
  drugih vlastitih izvora; c. imati potreban postotak učlanjenosti'. Čl. 125 st. 4: without an agreement of the unions each may ask the ministry.
  Čl. 126: 'pored uvjeta iz članka 122. … najmanje 15% članova ukupnog broja uposlenika u području djelatnosti (grani) na području županije'.
* ZR čl. 7 st. 2: the union for an activity in a canton 'a) ispunjava uvjete iz člana 5. stav (1) tač. a) i b)', b) has at least 15 % of
  the employees there. Čl. 5 st. 1 tač. a: 'ako je najmanje 12 mjeseci prije podnošenja zahtjeva … registrovan'; b: financed mostly from
  dues and own sources.
* K10 čl. 127 and ZR čl. 10: a union that misses the percentage is representative if it has the most members. They replace the percentage only.

**'Ako su ispunjeni uvjeti'** (K10 čl. 130 st. 4, ZR čl. 21 st. 4): the ministry 'donosi rješenje o utvrđivanju reprezentativnosti … ako su ispunjeni
uvjeti utvrđeni ovim zakonom': it establishes representativeness when they are met and does not when they are not.

The common questions (K10 čl. 171 st. 2 and čl. 1 of both laws) are decided, or left open, as in `BihLaw/Findings/Bih1528.lean`.
Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a request of a union for one branch in the canton. ZR deems the registration condition met for parts of larger unions at an
  employer (čl. 6 st. 2) and for the whole canton (čl. 8 st. 3), not for a branch in a canton: no exception here.
* Both time limits for the decision (15 and 30 days) can be kept; they are left out.
-/

namespace BihLaw.Findings.Bih1529

/-- A request of a trade union of one branch in Kanton 10. -/
structure Case where
  /-- A request to establish representativeness is before the cantonal ministry of labour. -/
  requested : Bool
  /-- More than one union works in the branch (K10 čl. 125 st. 2, 4). -/
  severalUnions : Bool
  /-- The unions reached the written agreement of K10 čl. 125 st. 2. -/
  agreement : Bool
  /-- 'registriran kod mjerodavnog tijela' -/
  registered : Bool
  /-- Full months of registration before the request (ZR čl. 5 st. 1 tač. a). -/
  monthsRegistered : Nat
  /-- 'financirati se pretežno iz članarina i drugih vlastitih izvora' -/
  ownFinancing : Bool
  /-- Members of the union among the employees of the branch in the canton. -/
  members : Nat
  /-- Employees of the branch in the canton. -/
  employees : Nat
  /-- It is representative in place of the percentage, as the union with the most members (K10 čl. 127, ZR čl. 10). -/
  largestInstead : Bool
  /-- A special regulation on representativeness was adopted after the cantonal law (K10 čl. 171 st. 2). -/
  laterSpecialRegulation : Bool
  /-- A special law regulates the representativeness of the applicant otherwise (ZR čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- What the cantonal ministry does with the request. -/
inductive Decision where
  /-- 'donosi rješenje o utvrđivanju reprezentativnosti' -/
  | established
  | refused
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def zrSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- K10 čl. 1: the law governs 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'. Held to be met when the federal
special law 103/21 is not such another law, so that the cantonal rules on representativeness apply beside it. -/
def notOtherwiseProvided : OpenTerm Case :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10Src "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- K10 čl. 171 st. 2: 'Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog propisa o reprezentativnosti
sindikata i udruge poslodavaca.' Read as a regulation adopted after the cantonal law (reasons in `BihLaw/Findings/Bih1528.lean`). -/
def ended : Exception Case := { source := k10Src "čl. 171 st. 2", holds := fun s => s.laterSpecialRegulation = true }

/-- ZR čl. 1: 'ako drugim zakonom nije drugačije određeno', read as a special law, not as a cantonal general labour law. -/
def specialLaw : Exception Case := { source := zrSrc "čl. 1", holds := fun s => s.specialLaw = true }

/-- At least 15 % of the employees of the branch, or the largest union in place of the percentage (K10 čl. 126, 127; ZR čl. 7 st. 2 tač. b, 10). -/
def Share (s : Case) : Prop := 15 * s.employees ≤ 100 * s.members ∨ s.largestInstead = true

/-- K10 čl. 122 and 126, 127. -/
def CantonalConditions (s : Case) : Prop := s.registered = true ∧ s.ownFinancing = true ∧ Share s

/-- ZR čl. 7 st. 2 with čl. 5 st. 1 tač. a and b, and čl. 10. -/
def FederalConditions (s : Case) : Prop := (s.registered = true ∧ 12 ≤ s.monthsRegistered) ∧ s.ownFinancing = true ∧ Share s

/-- K10 čl. 130 st. 4 with čl. 122, 125 st. 4, 126 and 127 (quoted above).

Conditions encoded: a request, several unions and no agreement among them (čl. 125 st. 4); čl. 1 (open term). Exception: čl. 171 st. 2. -/
def cantonalDecision : Norm Case Decision :=
  { source := k10Src "čl. 130 st. 4"
    enacted := 20220921
    scope := fun s => (s.requested = true ∧ s.severalUnions = true ∧ s.agreement = false) ∧ notOtherwiseProvided.Holds s
    exceptions := [ended]
    deontic := .duty fun s c => c = .established ↔ CantonalConditions s }

/-- ZR čl. 21 st. 4 with čl. 5 st. 1, 7 st. 2 and 10 (quoted above).

Conditions encoded: a request. Exception: čl. 1. -/
def federalDecision : Norm Case Decision :=
  { source := zrSrc "čl. 21 st. 4"
    enacted := 20211230
    scope := fun s => s.requested = true
    exceptions := [specialLaw]
    deontic := .duty fun s c => c = .established ↔ FederalConditions s }

/-- The two laws collide on a request exactly where their conditions differ: general form of the collision. -/
theorem collide_of_differ (s : Case) (hk : cantonalDecision.applies s) (hf : federalDecision.applies s)
    (hd : ¬ (CantonalConditions s ↔ FederalConditions s)) : Collide cantonalDecision federalDecision s :=
  ⟨hk, hf, fun _ ⟨h₁, h₂⟩ => hd (h₁.symm.trans h₂)⟩

/-- Control: where the conditions of both laws are met, or of neither, one decision honours both. -/
theorem no_collision_if_same (s : Case) (h : CantonalConditions s ↔ FederalConditions s) :
    ¬ Collide cantonalDecision federalDecision s := by
  intro ⟨_, _, hc⟩
  by_cases hk : CantonalConditions s
  · exact hc .established ⟨⟨fun _ => hk, fun _ => rfl⟩, ⟨fun _ => h.1 hk, fun _ => rfl⟩⟩
  · exact hc .refused ⟨⟨(fun e => nomatch e), fun e => absurd e hk⟩, ⟨(fun e => nomatch e), fun e => absurd (h.2 e) hk⟩⟩

/-- One of two unions of a branch, registered six months ago, with 400 of its 1000 employees. -/
def witness : Case :=
  { requested := true, severalUnions := true, agreement := false, registered := true, monthsRegistered := 6, ownFinancing := true,
    members := 400, employees := 1000, largestInstead := false, laterSpecialRegulation := false, specialLaw := false }

theorem collision (h : Determined [notOtherwiseProvided] witness) : Collide cantonalDecision federalDecision witness := by
  refine collide_of_differ witness ⟨⟨⟨rfl, rfl, rfl⟩, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩ ⟨rfl, ?_⟩ ?_
  · simp [cantonalDecision, ended, witness]
  · simp [federalDecision, specialLaw, witness]
  · simp [CantonalConditions, FederalConditions, Share, witness]

/-- A union of one branch in the canton, registered six months ago and financed from dues, has 40 % of the branch's employees; there is
a second union and no agreement. It asks the cantonal ministry for a decision. **If** the federal special law is no 'drugi zakon' in čl. 1
of the cantonal law, the cantonal law requires the decision and the federal law, for want of twelve months, does not let it be made. -/
theorem conflict (h : Determined [notOtherwiseProvided] witness) : GenuineConflict cantonalDecision federalDecision :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after twelve months of registration the two laws agree on every request. -/
theorem no_collision_after_twelve_months (s : Case) (h : 12 ≤ s.monthsRegistered) : ¬ Collide cantonalDecision federalDecision s :=
  no_collision_if_same s (by simp [CantonalConditions, FederalConditions, h])

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal rule gives way and nothing collides. -/
theorem compatible_if_other_law (s : Case) (h : ¬ notOtherwiseProvided.Holds s) : ¬ Collide cantonalDecision federalDecision s :=
  fun hc => h hc.1.1.2

/-- Control, the reading of K10 čl. 171 st. 2 not taken: after a special regulation that counts, nothing collides. -/
theorem no_collision_once_ended (s : Case) (h : s.laterSpecialRegulation = true) : ¬ Collide cantonalDecision federalDecision s :=
  not_collide_of_defeated_left ⟨ended, by simp [cantonalDecision], h⟩

end BihLaw.Findings.Bih1529
