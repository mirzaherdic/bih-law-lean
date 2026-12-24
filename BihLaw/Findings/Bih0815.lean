import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0815: a temporary montage object or kiosk of up to 20 m²: no building permit needed (čl. 44 st. 1 tač. i, st. 2) vs set up only on a building permit for temporary buildings (čl. 55 st. 1–2)

Zakon o građenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25; the amending law applied in MH-217, no official
consolidated text exists), čl. 43 st. 1, čl. 44 st. 1–4, čl. 47 st. 2, čl. 55 st. 1–3. Formalized in MH-809 (found by the
schedule `zzh-zg-44`, `BihLaw/Discovery/ZzhZg44.lean`); the shape of BIH-0750 (Bosansko-podrinjski kanton) and BIH-0653
(Županija Posavska), without their 90 days.

Modelling choices.
* Situation: an object to be set up, with the facts the two provisions test. Conduct: whether it is set up, and whether a
  building permit for temporary buildings was obtained.
* 'do 20 m²' is inclusive and stands with both the montage objects and the kiosks of finished construction. A kiosk of finished
  construction is taken as a montage object.
* **The reading the finding rests on**: tač. i covers temporary montage objects too. Its words set no limit to permanent ones,
  and st. 4 knows works of st. 1 'koje su privremenog karaktera'. St. 4 does not settle it: it could mean only the items that
  are temporary by their own words (tač. o 'za privremeni boravak stoke', tač. p 'objekta privremenog karaktera'). If tač. i
  meant permanent objects only, nothing would collide (`no_overlap_if_permanent_only`).
* St. 3 and 4 (proof of the right to build) are conditions of the location permit's issue, held in 'pravomoćna lokacijska
  dozvola'. St. 5 (rules of the profession) and st. 7 (use permit) govern how the works are done and used, not whether a building
  permit is needed; they are left out.
* Čl. 45 st. 1 (buildings against disasters) and čl. 54 (temporary buildings of a building site) have their own rules for the
  permit; they are exceptions to čl. 55 (added in the cross-check, MH-1142). The kiosk is neither.
* Priority: one act; the conditions cross (`incomparable`). Čl. 43 st. 1 makes čl. 44 an exception to its own general permit
  duty ('i slučajevima iz članka 44.'), not to čl. 55; čl. 44 and čl. 55 do not name each other.
-/

namespace BihLaw.Findings.Bih0815

open BihLaw

/-- An object an investor wants to set up. -/
structure Object where
  /-- 'montažni objekt' or 'kiosk gotove konstrukcije' -/
  montage : Bool
  /-- 'privremeni' -/
  temporary : Bool
  /-- 'građevina za potrebe sajmova i javnih manifestacija' -/
  forFairOrEvent : Bool
  /-- the area, in dm² (20 m² = 2000 dm²) -/
  areaDm2 : Nat
  /-- 'pravomoćna lokacijska dozvola' -/
  finalLocationPermit : Bool
  /-- 'za potrebe gradilišta' (čl. 54 st. 1) -/
  forBuildingSite : Bool
  /-- it serves to prevent or protect against a disaster or remove its consequences (čl. 45 st. 1) -/
  againstDisaster : Bool

/-- What the investor does. -/
structure Course where
  setUp : Bool
  /-- 'građevna dozvola za privremene građevine' obtained -/
  temporaryBuildingPermit : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- Čl. 44 st. 1 tač. i: "Građevna dozvola nije potrebna: … i) za montažne objekte do 20 m² i kioske gotove konstrukcije do
20 m²". St. 2: "Za građevine i zahvate iz stavka (1) ovog članka investitor može pristupiti građenju na temelju pravomoćne
lokacijske dozvole."

Conditions encoded: a montage object or kiosk, at most 20 m², a final location permit. Allows: setting it up without a building
permit. -/
def noPermitNeeded : Norm Object Course :=
  { source := src "čl. 44 st. 1 tač. i"
    scope := fun o => o.montage = true ∧ o.areaDm2 ≤ 2000 ∧ o.finalLocationPermit = true
    deontic := .permission fun _ c => c.setUp = true ∧ c.temporaryBuildingPermit = false }

/-- Čl. 45 st. 1: in a disaster or war destruction "bez građevne dozvole mogu se graditi one građevine koje služe sprječavanju
ili zaštiti od djelovanja tih događaja, odnosno uklanjanju štetnih posljedica". -/
def disaster : Exception Object :=
  { source := src "čl. 45 st. 1", holds := fun o => o.againstDisaster = true }

/-- Čl. 54 st. 1: "Privremene građevine i pripremni radovi za potrebe gradilišta izvode se na temelju građevne ili načelne
građevne dozvole složene građevine" (st. 2: a permit of their own for dangerous ones). -/
def buildingSite : Exception Object :=
  { source := src "čl. 54 st. 1, 2", holds := fun o => o.forBuildingSite = true }

/-- Čl. 55 st. 1: "Objekti za koje se izdaje privremena građevna dozvola su građevine za potrebe sajmova i javnih manifestacija
i privremeni montažni objekti." St. 2: "Objekti iz stavka (1) ovog članka mogu se postavljati samo na temelju građevne dozvole
za privremene građevine."

Conditions encoded: a building for fairs or public events, or a temporary montage object. Compliant: it is not set up without
the permit. -/
def onlyWithPermit : Norm Object Course :=
  { source := src "čl. 55 st. 2"
    scope := fun o => o.forFairOrEvent = true ∨ (o.temporary = true ∧ o.montage = true)
    exceptions := [disaster, buildingSite]
    deontic := .duty fun _ c => c.setUp = true → c.temporaryBuildingPermit = true }

/-- A temporary kiosk of 15 m² with a final location permit. -/
def kiosk : Object :=
  { montage := true, temporary := true, forFairOrEvent := false, areaDm2 := 1500, finalLocationPermit := true
    forBuildingSite := false, againstDisaster := false }

theorem kiosk_not_excepted : ∀ e ∈ onlyWithPermit.exceptions, ¬ e.holds kiosk := by
  intro e he
  simp [onlyWithPermit] at he
  rcases he with he | he <;> subst he <;> simp [disaster, buildingSite, kiosk]

theorem collide : Collide noPermitNeeded onlyWithPermit kiosk :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    ⟨Or.inr ⟨rfl, rfl⟩, kiosk_not_excepted⟩,
    { setUp := true, temporaryBuildingPermit := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩

/-- The conditions cross: a permanent montage object of 15 m² is under čl. 44 only, a temporary one of 50 m² under čl. 55
only. -/
theorem incomparable :
    ¬ MoreSpecific noPermitNeeded onlyWithPermit ∧ ¬ MoreSpecific onlyWithPermit noPermitNeeded := by
  constructor
  · refine not_moreSpecific_of (t := { kiosk with temporary := false }) ⟨rfl, by decide, rfl⟩ ?_
    rintro (h | ⟨h, _⟩)
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h
  · refine not_moreSpecific_of (t := { kiosk with areaDm2 := 5000 }) (Or.inr ⟨rfl, rfl⟩) ?_
    rintro ⟨_, h, _⟩
    exact absurd h (by decide)

/-- The witness in words: an investor with a final location permit sets up a kiosk of finished construction of 15 m² on leased
land for two summer seasons. It is a kiosk of up to 20 m², so under čl. 44 st. 1 tač. i and st. 2 no building permit is needed;
it is a temporary montage object, so under čl. 55 st. 1–2 it may be set up only on a building permit for temporary buildings.
One act, crossing conditions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict noPermitNeeded onlyWithPermit :=
  ⟨kiosk, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: were tač. i limited to permanent objects, no montage object (not for a fair or event) would fall under
both provisions. -/
theorem no_overlap_if_permanent_only (o : Object) (hf : o.forFairOrEvent = false) (hp : o.temporary = false) :
    ¬ onlyWithPermit.scope o := by
  rintro (h | ⟨h, _⟩)
  · rw [hf] at h; cases h
  · rw [hp] at h; cases h

end BihLaw.Findings.Bih0815
