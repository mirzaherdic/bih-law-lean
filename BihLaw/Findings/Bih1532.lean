import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1532: review of an established representativeness: only after one year (K10 čl. 132) vs after 30 days (ZR čl. 23)

Formalized in MH-1061. The conflict rests on an open term: whether 'drugim zakonom' in čl. 1 of the cantonal law reaches the federal
special law. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o reprezentativnosti sindikata
i udruženja poslodavaca (Službene novine Federacije BiH 103/21; "ZR").

* K10 čl. 132: 'Sindikat i poslodavci, odnosno njihove udruge, mogu podnijeti zahtjev za preispitivanje utvrđene reprezentativnosti, ukoliko
  smatraju da su promijenjene činjenice na temelju kojih je utvrđena reprezentativnost po isteku roka od jedne godine od dostave rješenja o
  utvrđivanju reprezentativnosti.'
* ZR čl. 23: the same words, but 'po isteku roka od 30 dana od dostave rješenja o utvrđivanju reprezentativnosti'.
* ZR čl. 24 st. 1: at an employer the request is made by 'zainteresovani sindikat'; čl. 25 st. 1: for a canton, branch or activity by a union
  or association 'istog nivoa organizovanja, istog područja ili oblasti djelatnosti'.

**The cantonal prohibition.** 'Mogu … po isteku roka od jedne godine' is read as barring a request before the year ends. The period can
have no other function: a request allowed at any time would leave it without effect. ZR čl. 23 has the same structure, so the federal law
itself bars a request in the first 30 days; from the 31st day it allows it.

**What does not remove the clash.** Waiting a year honours both, but the federal norm is a permission, and the cantonal law forbids its use
for eleven months. The body receiving the request (the employer, the cantonal ministry) is the same in both laws, and must take it up or not.

**K10 čl. 171 st. 2: the articles stand.** Čl. 122–136 'prestat će važiti donošenjem posebnog propisa'. ZR (in force 30. 12. 2021) is older than
K10 (adopted 29. 7. 2022, in force 21. 9. 2022). The words speak of an event after the cantonal law, and čl. 175 orders requests under
čl. 129 and 130 within six months of its entry into force: had ZR counted, that duty would have had no object on its first day. A
regulation adopted later is encoded as an exception (`ended`; control `no_collision_once_ended`).

**Čl. 1 of ZR: it does not yield.** As in MH-1001 (`BihLaw/Findings/Bih1320.lean`), a cantonal general labour law is no 'drugi zakon' for the
federal one: ZR sets the conditions for the area of a canton itself (čl. 7 st. 2, 8, 14 st. 2, 15) and leaves the cantonal ministry only the
decision (čl. 20 st. 7, 21 st. 2). A special law is an exception (`specialLaw`).

**Čl. 1 of K10: left open.** MH-1001 decided only that the federal *general* labour law is not a 'drugi zakon' there, and that the clause covers
special laws. ZR is a special law on this very subject. For the cantonal rule standing beside it: čl. 171 st. 2 is the law's own rule on
its relation to a special regulation and ends the articles only by a later one. Against: the words 'drugim zakonom' have no limit, and
čl. 171 shows the rules were meant to last only until a special regulation exists. The text does not decide it, so it is an `OpenTerm`
(the same decision as in the sibling batch, MH-1060, BIH-1528 to 1531). Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: one possible request about a representativeness established by a decision, at an employer or for the canton. Conduct:
  whether the applicant files it. A union deemed representative without a decision (K10 čl. 123, 125) has no decision to be served.
* A year is counted as 365 days; days run from the service of the decision.
-/

namespace BihLaw.Findings.Bih1532

/-- A possible request for review of a representativeness established in Kanton 10. -/
structure Case where
  /-- A decision established the representativeness and was served ('od dostave rješenja'). -/
  decisionServed : Bool
  /-- Days since it was served. -/
  daysSinceService : Nat
  /-- The applicant is a trade union, an employer or an association of them (K10 čl. 132, ZR čl. 23). -/
  unionOrEmployer : Bool
  /-- The applicant is an interested union (ZR čl. 24 st. 1), or one of the same level and branch (ZR čl. 25 st. 1). -/
  entitledLevel : Bool
  /-- 'smatraju da su promijenjene činjenice' (both). -/
  considersFactsChanged : Bool
  /-- A special regulation on representativeness was adopted after the cantonal law (K10 čl. 171 st. 2). -/
  laterSpecialRegulation : Bool
  /-- A special law regulates the review otherwise (ZR čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- Whether the applicant files the request for review. -/
inductive Conduct where
  | files
  | doesNot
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
sindikata i udruge poslodavaca.' Read as a regulation adopted after the cantonal law (reasons above). -/
def ended : Exception Case := { source := k10Src "čl. 171 st. 2", holds := fun s => s.laterSpecialRegulation = true }

/-- ZR čl. 1: 'ako drugim zakonom nije drugačije određeno', read as a special law, not as a cantonal general labour law. -/
def specialLaw : Exception Case := { source := zrSrc "čl. 1", holds := fun s => s.specialLaw = true }

/-- ZR čl. 23 with čl. 24 st. 1 and 25 st. 1 (quoted above).

Conditions encoded: a served decision, more than 30 days, an entitled applicant who considers the facts changed. Exception: čl. 1.
Allowed: filing the request. -/
def federalReview : Norm Case Conduct :=
  { source := zrSrc "čl. 23"
    enacted := 20211230
    scope := fun s => s.decisionServed = true ∧ 30 < s.daysSinceService ∧ s.unionOrEmployer = true ∧ s.entitledLevel = true ∧
      s.considersFactsChanged = true
    exceptions := [specialLaw]
    deontic := .permission fun _ c => c = .files }

/-- K10 čl. 132 (quoted above), read as barring a request before the year ends.

Conditions encoded: čl. 1 (open term), a served decision, the year not over, an applicant named in the article. Exception: čl. 171 st. 2.
Compliant: no request. -/
def cantonalBar : Norm Case Conduct :=
  { source := k10Src "čl. 132"
    enacted := 20220921
    scope := fun s => notOtherwiseProvided.Holds s ∧ s.decisionServed = true ∧ s.daysSinceService ≤ 365 ∧ s.unionOrEmployer = true
    exceptions := [ended]
    deontic := .duty fun _ c => c = .doesNot }

/-- Three months after the decision was served, a rival union of the same branch. -/
def witness : Case :=
  { decisionServed := true, daysSinceService := 90, unionOrEmployer := true, entitledLevel := true, considersFactsChanged := true,
    laterSpecialRegulation := false, specialLaw := false }

theorem collision (h : Determined [notOtherwiseProvided] witness) : Collide federalReview cantonalBar witness := by
  refine ⟨⟨⟨rfl, by decide, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨h _ (List.mem_singleton.2 rfl), rfl, by decide, rfl⟩, ?_⟩, .files, rfl, ?_⟩
  · simp [federalReview, specialLaw, witness]
  · simp [cantonalBar, ended, witness]
  · intro h'; cases h'

/-- Three months after the decision on a branch union in the canton was served, half its members have left. A rival union of the same branch
wants to ask the cantonal ministry for a review. The federal law allows the request, since 30 days have passed. **If** the federal special
law is no 'drugi zakon' in čl. 1 of the cantonal law, the cantonal law bars it until a year has passed. -/
theorem conflict (h : Determined [notOtherwiseProvided] witness) : GenuineConflict federalReview cantonalBar :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after the year both laws allow the request. -/
theorem no_collision_after_a_year (s : Case) (h : 365 < s.daysSinceService) : ¬ Collide federalReview cantonalBar s :=
  fun hc => Nat.not_le_of_lt h hc.2.1.1.2.2.1

/-- Control: in the first 30 days the federal law allows nothing that the cantonal law forbids. -/
theorem no_collision_in_first_30_days (s : Case) (h : s.daysSinceService ≤ 30) : ¬ Collide federalReview cantonalBar s :=
  fun hc => Nat.not_lt_of_le h hc.1.1.2.1

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal rule gives way and nothing collides. -/
theorem compatible_if_other_law (s : Case) (h : ¬ notOtherwiseProvided.Holds s) : ¬ Collide federalReview cantonalBar s :=
  fun hc => h hc.2.1.1.1

/-- Control, the reading of K10 čl. 171 st. 2 not taken: after a special regulation that counts, nothing collides. -/
theorem no_collision_once_ended (s : Case) (h : s.laterSpecialRegulation = true) : ¬ Collide federalReview cantonalBar s :=
  not_collide_of_defeated_right ⟨ended, by simp [cantonalBar], h⟩

end BihLaw.Findings.Bih1532
