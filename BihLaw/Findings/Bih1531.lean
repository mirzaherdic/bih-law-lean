import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1531: a cantonal part of the Federation's employers' association: every condition deemed met (K10 čl. 128 st. 4) vs only registration and financing (ZR čl. 15 st. 3)

Formalized in MH-1060. The conflict rests on an open term: whether 'drugim zakonom' in čl. 1 of the cantonal law reaches the federal
special law. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o reprezentativnosti sindikata
i udruženja poslodavaca (Službene novine Federacije BiH 103/21; "ZR").

* K10 čl. 128 st. 1: an employers' association is representative 'a. ako je upisana u registar sukladno zakonu; b. ako ima potreban broj
  članova; c. ako se financira pretežno iz članarina i drugih vlastitih izvora'. St. 2: 'u smislu stavka 1.' it is one 'čiji članovi
  upošljavaju najmanje 20% ukupnog broja uposlenika u gospodarstvu na području županije'. St. 3: if none does, the largest. St. 4: a
  part of the Udruga poslodavaca Federacije: 'smatra se da ispunjava uvjete iz stavka 1. ovoga članka'.
* ZR čl. 15 st. 1: for the area of a canton, an association a) with the conditions of čl. 13 st. 1 tač. a (twelve months of registration)
  and b (own financing), b) 'ako njegovi članovi zapošljavaju najmanje 15% od ukupnog broja zaposlenih u privredi na području kantona iz
  najmanje tri područja djelatnosti', c) with the premises and means to work. St. 3: a part of a representative association of čl. 14
  st. 1 or 16: 'smatra se da ispunjava uvjete iz člana 13. stav (1) tač. a) i b)'. Čl. 17: if none meets them, the largest.
* ZR čl. 19: two or more associations can be representative at one level.

**What K10 čl. 128 st. 4 deems met.** 'Uvjete iz stavka 1.' are all three, 'potreban broj članova' (b) among them. St. 2 gives that number
'u smislu stavka 1.': it is the measure of item b, not a fourth condition. Were the 20 % still asked, st. 4 would not deem b met,
against its words. The federal law, where it means only registration and financing, names the two items. The control
`no_collision_if_share_stands` shows what the other reading does to the witness.

**'Ako su ispunjeni uvjeti'** (K10 čl. 130 st. 4, ZR čl. 21 st. 4): the ministry 'donosi rješenje o utvrđivanju reprezentativnosti … ako su ispunjeni
uvjeti utvrđeni ovim zakonom': it establishes representativeness when they are met and does not when they are not.

The common questions (K10 čl. 171 st. 2 and čl. 1 of both laws) are decided, or left open, as in `BihLaw/Findings/Bih1528.lean`.
Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a request for the area of the canton. Conduct: the ministry's decision. The conditions are those of BIH-1530 (the same
  articles); the witness and the difference it shows are not.
-/

namespace BihLaw.Findings.Bih1531

/-- A request of an employers' association for the area of Kanton 10. -/
structure Case where
  /-- A request to establish representativeness is before the cantonal ministry of labour. -/
  requested : Bool
  /-- 'upisana u registar sukladno zakonu' -/
  registered : Bool
  /-- Full months of registration before the request (ZR čl. 13 st. 1 tač. a). -/
  monthsRegistered : Nat
  /-- 'financira pretežno iz članarina i drugih vlastitih izvora' -/
  ownFinancing : Bool
  /-- Employees of its members in the economy of the canton. -/
  employedByMembers : Nat
  /-- All employees in the economy of the canton. -/
  employees : Nat
  /-- Areas of activity those employees come from (ZR čl. 15 st. 1 tač. b). -/
  activities : Nat
  /-- 'raspolaže potrebnim prostorom i drugim materijalnim uvjetima za rad' (ZR čl. 15 st. 1 tač. c) -/
  premises : Bool
  /-- Its members employ more than those of any other association (K10 čl. 128 st. 3, ZR čl. 17). -/
  largest : Bool
  /-- Another association reaches 20 % (K10 čl. 128 st. 2, 3). -/
  otherReaches20 : Bool
  /-- Another association meets the conditions of ZR čl. 15 (ZR čl. 17). -/
  otherMeetsZR : Bool
  /-- 'organizacijski dio Udruge poslodavaca Federacije' (K10 čl. 128 st. 4) -/
  partOfFederal : Bool
  /-- Part of, or joined in, a representative association of ZR čl. 14 st. 1 or 16 (ZR čl. 15 st. 3). -/
  partOfRepresentative : Bool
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

/-- The share of K10 čl. 128 st. 2, or st. 3 where no association reaches it. -/
def CantonalShare (s : Case) : Prop :=
  20 * s.employees ≤ 100 * s.employedByMembers ∨
    (¬ 20 * s.employees ≤ 100 * s.employedByMembers ∧ s.otherReaches20 = false ∧ s.largest = true)

/-- K10 čl. 128: registration, financing and the share, all deemed met for a part of the Federation's association (st. 4). -/
def CantonalConditions (s : Case) : Prop :=
  s.partOfFederal = true ∨ (s.registered = true ∧ s.ownFinancing = true ∧ CantonalShare s)

/-- ZR čl. 15 st. 1 with čl. 13 st. 1 tač. a and b, those two deemed met in the case of čl. 15 st. 3. -/
def MeetsZR15 (s : Case) : Prop :=
  ((s.registered = true ∧ 12 ≤ s.monthsRegistered ∧ s.ownFinancing = true) ∨ s.partOfRepresentative = true) ∧
    (15 * s.employees ≤ 100 * s.employedByMembers ∧ 3 ≤ s.activities) ∧ s.premises = true

/-- ZR čl. 15, or čl. 17 where no association meets it. -/
def FederalConditions (s : Case) : Prop :=
  MeetsZR15 s ∨ (¬ MeetsZR15 s ∧ s.otherMeetsZR = false ∧ s.largest = true)

/-- K10 čl. 130 st. 4 with čl. 128 (quoted above).

Conditions encoded: a request; čl. 1 (open term). Exception: čl. 171 st. 2. -/
def cantonalDecision : Norm Case Decision :=
  { source := k10Src "čl. 130 st. 4"
    enacted := 20220921
    scope := fun s => s.requested = true ∧ notOtherwiseProvided.Holds s
    exceptions := [ended]
    deontic := .duty fun s c => c = .established ↔ CantonalConditions s }

/-- ZR čl. 21 st. 4 with čl. 13, 15 and 17 (quoted above).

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

/-- The cantonal part of the Federation's association: 500 of 10000 employees; another association has 40 %. -/
def witness : Case :=
  { requested := true, registered := true, monthsRegistered := 60, ownFinancing := true, employedByMembers := 500, employees := 10000,
    activities := 4, premises := true, largest := false, otherReaches20 := true, otherMeetsZR := true, partOfFederal := true,
    partOfRepresentative := true, laterSpecialRegulation := false, specialLaw := false }

theorem collision (h : Determined [notOtherwiseProvided] witness) : Collide cantonalDecision federalDecision witness := by
  refine collide_of_differ witness ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩ ⟨rfl, ?_⟩ ?_
  · simp [cantonalDecision, ended, witness]
  · simp [federalDecision, specialLaw, witness]
  · simp [CantonalConditions, FederalConditions, MeetsZR15, witness]

/-- The cantonal part of the Udruga poslodavaca Federacije, whose members employ 5 % of the employees in the canton's economy, asks for a
decision; another association has 40 %. **If** the federal special law is no 'drugi zakon' in čl. 1 of the cantonal law, the cantonal law
deems every condition met and requires the decision; the federal law deems only registration and financing met, still asks for 15 %, and does
not let it be made. -/
theorem conflict (h : Determined [notOtherwiseProvided] witness) : GenuineConflict cantonalDecision federalDecision :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- K10 čl. 128 on the reading not taken: st. 4 deems registration and financing met and leaves the share of st. 2 and 3 to be shown. -/
def cantonalShareStands : Norm Case Decision :=
  { cantonalDecision with
    deontic := .duty fun s c => c = .established ↔
      ((s.partOfFederal = true ∨ (s.registered = true ∧ s.ownFinancing = true)) ∧ CantonalShare s) }

/-- Control: on that reading both laws refuse the witness, and the finding would fall. -/
theorem no_collision_if_share_stands : ¬ Collide cantonalShareStands federalDecision witness := by
  intro ⟨_, _, hc⟩
  refine hc .refused ⟨?_, ?_⟩ <;>
    simp [cantonalDecision, CantonalShare, FederalConditions, MeetsZR15, witness]

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal rule gives way and nothing collides. -/
theorem compatible_if_other_law (s : Case) (h : ¬ notOtherwiseProvided.Holds s) : ¬ Collide cantonalDecision federalDecision s :=
  fun hc => h hc.1.1.2

/-- Control, the reading of K10 čl. 171 st. 2 not taken: after a special regulation that counts, nothing collides. -/
theorem no_collision_once_ended (s : Case) (h : s.laterSpecialRegulation = true) : ¬ Collide cantonalDecision federalDecision s :=
  not_collide_of_defeated_left ⟨ended, by simp [cantonalDecision], h⟩

end BihLaw.Findings.Bih1531
