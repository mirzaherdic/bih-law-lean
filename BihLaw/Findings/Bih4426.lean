import BihLaw.Defeasible

/-!
# BIH-4426: an urgent decision of a centre for social care in Kanton 10: enforced without delay (law čl. 174 st. 1) vs review ex officio of a decision that grants a right postpones enforcement (čl. 174a st. 1, 5)

Formalized in MH-3759. Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23 (amendments applied in `corpus/`; 6/23 čl. 38 inserted čl. 174a).

* čl. 174 st. 1: 'Kad se radi o ostvarivanju socijalne skrbi, u iznimno žurnim slučajevima kao što je poduzimanje mjera radi otklanjanja neposredne opasnosti
  za život i zdravlje ljudi, posebice djece, odnosno radi podmirenja osnovnih životnih potreba samca ili obitelji ili radi osiguravanja javnog mira i sigurnosti,
  centar za socijalnu skrb može donijeti rješenje i usmeno i narediti izvršenje rješenja bez odgode.'
* čl. 174a st. 1: 'Rješenje doneseno u prvome stupnju, kojim je priznato pravo na temelju ovoga zakona, podliježe reviziji osim prava na jednokratnu pomoć.'
  St. 4: without an appeal the file goes to the reviewer within eight days after the time for appeal. St. 5: 'Revizija odgađa izvršenje rješenja.'
* čl. 180 st. 3: 'Žalba odgađa izvršenje prvostupanjskog rješenja, osim ako Zakonom nije drukčije određeno.' Čl. 174a has no such words.
* čl. 58 st. 2: home care also for who needs it for a passing change of health. Čl. 16 lists it among the rights.

**The witness is home care, not a placement**: čl. 89 st. 1 and 2 let a person be placed in an emergency before any decision, so review stops nothing there.

**What decides (two choices, no words for either).**
* What is compared. Whole (`narrow = false`), the conditions cross: čl. 174 also covers the one-off aid and measures that grant no right, čl. 174a also decisions
  that are not urgent. On decisions under review (`narrow = true`), čl. 174 is the strictly narrower rule.
* Whether 6/23 counts as a later act against the rest of the law. The method (`docs/method/formalizing.md`) says no: provisions of one consolidated act are not
  ordered by date.

| | one act | 6/23 as a later act |
|---|---|---|
| compared whole | genuine (`conflict`) | settled for čl. 174a (`settled_for_review_if_later_act`) |
| compared on decisions under review | settled for čl. 174 (`settled_for_urgency_if_narrower`) | genuine (`conflict_if_narrower_and_later`) |

**Another reading.** 'Podliježe reviziji' and st. 5 are taken to hold back enforcement from the decision until the review has ended. If only a review that has begun
postpones, nothing collides before the file reaches the reviewer (`no_collision_before_review_begins`).

Modelling choice: of the urgent cases only the three the article names are fields. 'Kao što je' leaves the list open; more cases would make čl. 174 wider and change no result.
-/

namespace BihLaw.Findings.Bih4426

open BihLaw

/-- What the decision grants. -/
inductive Grants where
  | oneOffAid
  /-- another right of the law: maintenance aid, home care, … -/
  | otherRight
  /-- a measure that grants no right -/
  | noRight
  deriving DecidableEq

/-- A first-instance decision of a centre for social care. -/
structure Situation where
  grants : Grants
  /-- čl. 174 st. 1, the named cases -/
  dangerToLifeOrHealth : Bool
  basicNeeds : Bool
  publicPeace : Bool
  reviewBegun : Bool
  reviewEnded : Bool

/-- Whether the decision is carried out now. -/
inductive Conduct where
  | enforceNow
  | wait
  deriving DecidableEq

def Urgent (s : Situation) : Prop := s.dangerToLifeOrHealth = true ∨ s.basicNeeds = true ∨ s.publicPeace = true

/-- Čl. 174a st. 1, 5: subject to a review that has not ended. -/
def UnderReview (s : Situation) : Prop := s.grants = .otherRight ∧ s.reviewEnded = false

/-- `act`: the name under which the provision counts as written (the law, or 6/23 as an act of its own). -/
def law (act article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act, gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def lawName : String := "Zakon o socijalnoj skrbi"
def amendmentName : String := "Zakon o izmjenama i dopunama Zakona o socijalnoj skrbi"

/-- Čl. 174 st. 1 (quoted above). `narrow`: only its decisions under review are compared. -/
def urgentEnforcement (narrow : Bool) : Norm Situation Conduct :=
  { source := law lawName "čl. 174 st. 1", enacted := 19980405
    scope := fun s => Urgent s ∧ (narrow = true → UnderReview s)
    deontic := .permission fun _ _ => True }

/-- Čl. 174a st. 1 and 5 (quoted above). `act`: see `law`. `onlyBegun`: only a review that has begun postpones. -/
def reviewPostpones (act : String) (onlyBegun : Bool) : Norm Situation Conduct :=
  { source := law act "čl. 174a st. 1 i 5", enacted := 20230802
    scope := fun s => UnderReview s ∧ (onlyBegun = true → s.reviewBegun = true)
    deontic := .duty fun _ c => c = .wait }

/-- On a Friday evening the centre grants home care to an old person who lives alone and, after a fall, can neither get up nor reach food or medicine. -/
def afterFall : Situation :=
  { grants := .otherRight, dangerToLifeOrHealth := true, basicNeeds := true, publicPeace := false, reviewBegun := false, reviewEnded := false }

theorem collide (narrow : Bool) (act : String) : Collide (urgentEnforcement narrow) (reviewPostpones act false) afterFall :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun _ => ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩, .enforceNow, trivial, fun h => Conduct.noConfusion h⟩

/-- Čl. 174 also covers an urgent one-off aid, which is not reviewed. -/
theorem urgency_not_narrower (act : String) : ¬ MoreSpecific (urgentEnforcement false) (reviewPostpones act false) :=
  not_moreSpecific_of (t := { afterFall with grants := .oneOffAid }) ⟨Or.inl rfl, fun h => Bool.noConfusion h⟩
    fun h => Grants.noConfusion h.1.1

/-- A decision under review that is not urgent. -/
def notUrgent : Situation := { afterFall with dangerToLifeOrHealth := false, basicNeeds := false }

theorem notUrgent_reviewed (act : String) : (reviewPostpones act false).scope notUrgent := ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

theorem notUrgent_outside (narrow : Bool) : ¬ (urgentEnforcement narrow).scope notUrgent := by
  intro ⟨h, _⟩
  rcases h with h | h | h <;> exact Bool.noConfusion h

theorem review_not_narrower (narrow : Bool) (act : String) : ¬ MoreSpecific (reviewPostpones act false) (urgentEnforcement narrow) :=
  not_moreSpecific_of (notUrgent_reviewed act) (notUrgent_outside narrow)

/-- On decisions under review, čl. 174 is strictly narrower. -/
theorem urgency_narrower (act : String) : MoreSpecific (urgentEnforcement true) (reviewPostpones act false) :=
  ⟨fun _ h => ⟨h.2 rfl, fun h' => Bool.noConfusion h'⟩, notUrgent, notUrgent_reviewed act, notUrgent_outside true⟩

/-- The centre grants the home care orally and orders it carried out at once, as čl. 174 allows. The decision grants a right other than the one-off aid, so čl. 174a
subjects it to review, and the review postpones its enforcement; no exception is made for urgent cases. The two articles stand in one act, their conditions cross, and no
clause orders them. -/
theorem conflict : GenuineConflict (urgentEnforcement false) (reviewPostpones lawName false) :=
  ⟨afterFall, collide false lawName,
    unsettled_within_act_of_incomparable rfl (urgency_not_narrower _) (review_not_narrower _ _) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Compared on decisions under review, čl. 174 is the special rule and prevails. -/
theorem settled_for_urgency_if_narrower : Settled (urgentEnforcement true) (reviewPostpones lawName false) :=
  settled_specialis_within_act rfl rfl rfl (urgency_narrower _) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem later (narrow : Bool) : PrevailsBy .posterior (reviewPostpones amendmentName false) (urgentEnforcement narrow) :=
  ⟨rfl, rfl, by show amendmentName ≠ lawName; decide, by show 0 < 19980405; decide, by show 19980405 < 20230802; decide⟩

/-- If 6/23 counted as a later act and the articles are compared whole, čl. 174a prevails. -/
theorem settled_for_review_if_later_act : Settled (reviewPostpones amendmentName false) (urgentEnforcement false) := by
  refine ⟨⟨.posterior, rfl, later false⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact urgency_not_narrower _ hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by show ¬ 20230802 < 19980405; decide)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by show ¬ Rank.Above .law .law; decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- With both, the special rule is the earlier one and the rules point opposite ways: the conflict is genuine again. -/
theorem conflict_if_narrower_and_later : GenuineConflict (urgentEnforcement true) (reviewPostpones amendmentName false) :=
  ⟨afterFall, collide true amendmentName, unsettled_specialis_posterior ⟨rfl, rfl, urgency_narrower _⟩ (later true)⟩

/-- If only a review that has begun postpones enforcement, nothing collides until the file reaches the reviewer. -/
theorem no_collision_before_review_begins (narrow : Bool) (act : String) (s : Situation) (h : s.reviewBegun = false) :
    ¬ Collide (urgentEnforcement narrow) (reviewPostpones act true) s := by
  intro ⟨_, hb, _⟩
  exact Bool.noConfusion (h.symm.trans (hb.1.2 rfl))

/-- The one-off aid is never reviewed, so nothing collides there. -/
theorem no_collision_for_one_off_aid (narrow b : Bool) (act : String) (s : Situation) (h : s.grants = .oneOffAid) :
    ¬ Collide (urgentEnforcement narrow) (reviewPostpones act b) s := by
  intro ⟨_, hb, _⟩
  exact Grants.noConfusion (h.symm.trans hb.1.1.1)

end BihLaw.Findings.Bih4426
