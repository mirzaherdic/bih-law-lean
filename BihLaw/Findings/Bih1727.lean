import BihLaw.Defeasible

/-!
# BIH-1727: the passport of a displaced child: three or five years by age (state Zakon o putnim ispravama čl. 29 st. 1) or two years by status (čl. 29 st. 3)

Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 … 60/13), čl. 29 as 60/13 čl. 13 wrote it whole; paragraphs are
counted by position. Formalized in MH-1269.

* Čl. 29 st. 1: 'Pasoš za državljane Bosne i Hercegovine izdaje se sa rokom važenja od deset godina. Državljaninu koji nije navršio
  tri godine starosti pasoš se izdaje s rokom važenja od tri godine, a državljaninu u dobi od tri godine do osamnaest godina starosti s
  rokom važenja od pet godina.'
* Čl. 29 st. 3: 'Državljaninu koji ima status raseljenog lica i ima prijavljeno boravište pasoš se izdaje sa rokom važenja od dvije
  godine.'
* Čl. 29 st. 4: 'Državljaninu kojem se privremeno ne mogu uzeti otisci prstiju izdat će se pasoš s kraćim rokom važenja …'

**The rules cross.** Not every minor is displaced and not every displaced person is a minor, so neither the second sentence of st. 1 nor
st. 3 is the special one. Against the first sentence of st. 1 (ten years) st. 3 is special, and an adult's case is settled
(`settled_adult`). Nothing in the article ('osim', 'izuzetno', 'bez obzira na dob') says which prevails for a displaced child. That
st. 3 was meant for every displaced person whatever the age is possible, but it would have to be read into it; the same holds
for the rule by age.

Modelling choices.
* A situation is an application of a citizen for an ordinary passport; diplomatic and official ones have their own rule (st. 2).
* Age in completed years: 'nije navršio tri godine' is below 3, 'od tri godine do osamnaest godina' from 3 to below 18.
* St. 4 is an exception to both rules alike. A child under 12 gives no fingerprints at all (čl. 19c st. 4); that is no temporary obstacle.
* The conduct is the period of validity in years: a rule on the period fixes it, neither a floor nor a ceiling.
-/

namespace BihLaw.Findings.Bih1727

open BihLaw

/-- A citizen who applies for an ordinary passport. -/
structure Applicant where
  /-- completed years of age -/
  age : Nat
  /-- has the status of a displaced person -/
  displaced : Bool
  /-- has a registered temporary residence -/
  residenceRegistered : Bool
  /-- fingerprints temporarily cannot be taken (st. 4) -/
  fingerprintsTemporarilyImpossible : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- Čl. 29 st. 4 (quoted above). -/
def noFingerprints : Exception Applicant :=
  { source := src "čl. 29 st. 4", holds := fun s => s.fingerprintsTemporarilyImpossible = true }

/-- Čl. 29 st. 1, first sentence: a citizen's passport is valid for ten years. -/
def tenYears : Norm Applicant Nat :=
  { source := src "čl. 29 st. 1"
    scope := fun _ => True
    exceptions := [noFingerprints]
    deontic := .duty fun _ years => years = 10 }

/-- Čl. 29 st. 1, second sentence (quoted above). Condition encoded: a citizen under 18. Compliant: three years below the age of
three, otherwise five. -/
def byAge : Norm Applicant Nat :=
  { source := src "čl. 29 st. 1"
    scope := fun s => s.age < 18
    exceptions := [noFingerprints]
    deontic := .duty fun s years => years = if s.age < 3 then 3 else 5 }

/-- Čl. 29 st. 3 (quoted above). Conditions encoded: the status of a displaced person and a registered temporary residence.
Compliant: two years. -/
def byStatus : Norm Applicant Nat :=
  { source := src "čl. 29 st. 3"
    scope := fun s => s.displaced = true ∧ s.residenceRegistered = true
    exceptions := [noFingerprints]
    deontic := .duty fun _ years => years = 2 }

theorem not_excepted {s : Applicant} (h : s.fingerprintsTemporarilyImpossible = false) :
    ∀ e ∈ [noFingerprints], ¬ e.holds s := by
  intro e he hs
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hs)

/-- Every displaced minor with a registered residence is in the collision, at any age below 18. -/
theorem collide (s : Applicant) (hage : s.age < 18) (hd : s.displaced = true)
    (hr : s.residenceRegistered = true) (hf : s.fingerprintsTemporarilyImpossible = false) :
    Collide byAge byStatus s := by
  refine ⟨⟨hage, not_excepted hf⟩, ⟨⟨hd, hr⟩, not_excepted hf⟩, ?_⟩
  intro years ⟨h1, h2⟩
  have h1' : years = if s.age < 3 then 3 else 5 := h1
  have h2' : years = 2 := h2
  split at h1' <;> omega

/-- A child of ten, displaced, with a registered temporary residence. -/
def child : Applicant := ⟨10, true, true, false⟩

/-- The witness in words: a displaced child of ten with a registered temporary residence applies for a passport. By age it is valid for
five years, by status for two. The two rules cross and stand in one article. -/
theorem conflict : GenuineConflict byAge byStatus :=
  ⟨child, collide child (by decide) rfl rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨10, false, false, false⟩) (show 10 < 18 by decide)
        (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨40, true, true, false⟩) ⟨rfl, rfl⟩
        (show ¬ 40 < 18 by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: against the ten years of the first sentence the rule for displaced persons is the special one. -/
theorem settled_adult : Settled byStatus tenYears :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨40, false, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1727
