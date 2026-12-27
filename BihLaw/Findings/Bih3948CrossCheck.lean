import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3948, cross-check (MH-2641)

Second formalization, written without reading `BihLaw.Findings.Bih3948` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.** Закон о парничном поступку (Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13,
109/21, 27/24, 29/26):

* čl. 336 st. 1: "Ако је поднесак неразумљив или не садржи све што је потребно да би се по њему могло поступити, суд
  ће подносиоцу поднесак вратити ради исправке или допуне, … и одредити рок …"; st. 3: "Сматраће се да је поднесак
  повучен ако не буде враћен суду у одређеном року, а ако буде враћен без исправке, односно допуне, одбациће се."
* čl. 66: "Кад утврди да је тужба неразумљива или да не садржи елементе прописане одредбом члана 53. овог закона
  (непотпуна тужба), или да постоје недостаци који се тичу способности …, законског заступања …, или … овлашћење
  заступника …, суд ће ради отклањања ових недостатака предузети потребне радње предвиђене одредбама чл. 295. и 336.
  овог закона."
* čl. 67 st. 1 tač. 8: "По претходном испитивању тужбе суд доноси рјешење којим се тужба одбацује ако утврди: … 8) да
  тужилац у року који је суд одредио није отклонио недостатке из члана 66. овог закона."
* čl. 334 st. 1: the claim is a "поднесак".

*The two outcomes exclude each other*: a withdrawn claim counts "као да није ни била поднијета" (čl. 59 st. 8), so
nothing is left to reject; čl. 336 st. 3 itself sets the two against each other, and čl. 73 st. 2 ("одбачен или
повучен") keeps them apart.

*Readings.*

* A claim that is not sent back has not had its defects removed: tač. 8 makes no difference between a claimant who
  sends nothing and one who sends the claim back unchanged. `no_collision_if_only_sent_back` is the reading that limits
  tač. 8 to the second (and to the defects of čl. 295), so that it says what čl. 336 st. 3 says. No words do so.
* The rules are compared as written: čl. 336 for every submission, čl. 67 for every defect of čl. 66.
  `settled_if_claims_compared_alone` shows that čl. 336 st. 3 would be the special rule if it were cut down to claims.

*Other provisions.* A party who missed the time for good reasons may have it restored (čl. 328): the time is then not
missed. Čl. 295 st. 4 has its own outcome for the defects of capacity and representation, which the witness lacks.
-/

namespace BihLaw.Findings.Bih3948CrossCheck

open BihLaw

/-- What came back within the time set by the court (time restored under čl. 328 included). -/
inductive Response where
  /-- the submission was not sent back -/
  | nothing
  /-- it was sent back without correction or addition -/
  | unchanged
  /-- it was sent back corrected -/
  | corrected
  deriving Repr, DecidableEq

/-- A submission before the court, at the preliminary examination if it is a claim. -/
structure Situation where
  /-- the submission is a claim; otherwise another "поднесак" of čl. 334 st. 1 -/
  claim : Bool
  /-- it is unintelligible or lacks what it must contain (čl. 336 st. 1; for a claim čl. 53, "непотпуна тужба") -/
  incomplete : Bool
  /-- the court returned it for correction, said what to correct and set a time (čl. 336 st. 1) -/
  returnedWithTime : Bool
  response : Response
  /-- a defect of capacity, legal representation or authorization (čl. 66, čl. 295) not removed in the time the court
  set for it (čl. 295 st. 3) -/
  partyDefectLeft : Bool
  deriving Repr, DecidableEq

/-- What the court does with the submission when the time has passed. -/
inductive Outcome where
  /-- treats it as withdrawn -/
  | withdrawn
  /-- rejects it by a ruling ("одбацује") -/
  | rejected
  /-- goes on with it -/
  | proceeds
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26",
    article }

/-- Čl. 336 st. 3 (first rule) with st. 1: "Сматраће се да је поднесак повучен ако не буде враћен суду у одређеном
року". Every submission. -/
def deemedWithdrawn : Norm Situation Outcome :=
  { source := zakon "čl. 336 st. 3",
    scope := fun s => s.incomplete = true ∧ s.returnedWithTime = true ∧ s.response = .nothing,
    deontic := .duty fun _ o => o = .withdrawn }

/-- The defects of čl. 66 the claimant has not removed in the time the court set. -/
def DefectsLeft (s : Situation) : Prop :=
  (s.incomplete = true ∧ s.returnedWithTime = true ∧ s.response ≠ .corrected) ∨ s.partyDefectLeft = true

/-- Čl. 67 st. 1 tač. 8 with čl. 66: "суд доноси рјешење којим се тужба одбацује ако утврди … да тужилац у року који је
суд одредио није отклонио недостатке из члана 66." -/
def reject : Norm Situation Outcome :=
  { source := zakon "čl. 67 st. 1 tač. 8",
    scope := fun s => s.claim = true ∧ DefectsLeft s,
    deontic := .duty fun _ o => o = .rejected }

/-- A claim without the value of the dispute, returned with a time of eight days, never sent back. -/
def witness : Situation :=
  { claim := true, incomplete := true, returnedWithTime := true, response := .nothing, partyDefectLeft := false }

theorem collide : Collide deemedWithdrawn reject witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, by decide⟩⟩,
    fun _ h => Outcome.noConfusion (h.1.symm.trans h.2)⟩

/-- The conditions cross (an answer to the claim; a claim sent back unchanged), so *lex specialis* picks neither. -/
theorem unsettled : ¬ Settled deemedWithdrawn reject ∧ ¬ Settled reject deemedWithdrawn :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with claim := false }) (by simp [deemedWithdrawn, witness])
      (by simp [reject, witness]))
    (not_moreSpecific_of (t := { witness with response := .unchanged }) (by simp [reject, DefectsLeft, witness])
      (by simp [deemedWithdrawn, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: a claim does not state the value of the dispute (čl. 53 st. 2 tač. 4). The court returns it and sets
eight days; the claimant sends nothing. Čl. 336 st. 3 says that the claim counts as withdrawn; čl. 67 st. 1 tač. 8 says
that the court rejects it by a ruling, for the claimant has not removed a defect of čl. 66 in time. One act, no clause
on priority, neither rule narrower. -/
theorem conflict : GenuineConflict deemedWithdrawn reject := ⟨witness, collide, unsettled⟩

/-- The two collide in every case of an incomplete claim not sent back in time, and in no other. -/
theorem collide_iff (s : Situation) : Collide deemedWithdrawn reject s ↔
    s.claim = true ∧ s.incomplete = true ∧ s.returnedWithTime = true ∧ s.response = .nothing := by
  constructor
  · intro h
    exact ⟨h.2.1.1.1, h.1.1⟩
  · intro ⟨hc, hi, hr, hn⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hr, hn⟩,
      Norm.applies_of_no_exceptions rfl ⟨hc, Or.inl ⟨hi, hr, by rw [hn]; decide⟩⟩,
      fun _ h => Outcome.noConfusion (h.1.symm.trans h.2)⟩

/-- Control: if tač. 8 reached an incomplete claim only when it came back unchanged, nothing would collide for a claim
without a defect of čl. 295. -/
theorem no_collision_if_only_sent_back (s : Situation) (hp : s.partyDefectLeft = false) :
    ¬ Collide deemedWithdrawn { reject with scope := fun s => s.claim = true ∧
        ((s.incomplete = true ∧ s.returnedWithTime = true ∧ s.response = .unchanged) ∨
          s.partyDefectLeft = true) } s := by
  intro h
  rcases h.2.1.1.2 with ⟨_, _, hu⟩ | hd
  · exact Response.noConfusion (h.1.1.2.2.symm.trans hu)
  · exact Bool.noConfusion (hp.symm.trans hd)

/-- Čl. 336 st. 3 cut down to claims. -/
def withdrawnClaimsOnly : Norm Situation Outcome :=
  { deemedWithdrawn with scope := fun s => s.claim = true ∧ deemedWithdrawn.scope s }

/-- Control: compared for claims alone, čl. 336 st. 3 is the narrower rule and would prevail. -/
theorem settled_if_claims_compared_alone : Settled withdrawnClaimsOnly reject :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl ⟨h.2.1, h.2.2.1, by rw [h.2.2.2]; decide⟩⟩,
      { witness with response := .unchanged }, by simp [reject, DefectsLeft, witness],
      by simp [withdrawnClaimsOnly, deemedWithdrawn, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3948CrossCheck
