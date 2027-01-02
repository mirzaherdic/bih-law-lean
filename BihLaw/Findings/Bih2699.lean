import BihLaw.Defeasible

/-!
# BIH-2699 (rejected): a new percentage after four years, and rights that lapse after three (FBiH Zakon o pravima branilaca čl. 49 st. 1 vs čl. 35 st. 1)

Formalized in MH-3075 from the project's consolidation of 33/04 to 6/26; neither paragraph has been amended (56/05 corrected only čl. 35 st. 2).

Modelling choices.
* **What lapses under čl. 35 st. 1** are rights 'koja se stiču po osnovu rane, povrede, oboljenja, odnosno pogoršanja oboljenja'. Those four words are the grounds on which čl. 3 and 4 give the status, and čl. 35 st. 2
  uses them for the 'zahtjev za priznavanje svojstva' of a peacetime invalid. 'Pogoršanje' there is an older illness that the service made worse. Čl. 49 has another word ('promjene koje utiču na prava utvrđena
  konačnim rješenjem') and times of its own. So čl. 35 governs the first claim, čl. 49 the percentage of a right already settled, and no case falls under both (`not_genuine`). An inference from the words, no clause.
* **If čl. 35 covered later changes too**, čl. 49 would be the narrower rule of the same act and prevail (`settled_if_every_right_lapses`).
* **The reading not taken**: the lapse as a ban whose condition is that three years have passed since the change. Then the conditions cross and the conflict is genuine (`genuine_if_ban_after_three_years`).
-/

namespace BihLaw.Findings.Bih2699

open BihLaw

inductive Ground where
  | woundOrInjury
  | illness
  deriving DecidableEq, Repr

/-- What the person asks for. -/
inductive Aim where
  /-- The status and the rights that come with it, for the first time. -/
  | firstRecognition
  /-- 'utvrđivanje novog procenta vojnog invaliditeta u vezi sa nastalom promjenom', after a final decision -/
  | newPercentage
  deriving DecidableEq, Repr

structure Request where
  aim : Aim
  ground : Ground
  /-- Months since 'donošenja konačnog rješenja'; without meaning for a first claim. -/
  sinceDecision : Nat
  /-- Months since the wound, injury, illness, worsening or change arose. -/
  sinceEvent : Nat
  deriving Repr

inductive Act where
  | takeUp
  | refuseAsLapsed
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

/-- Čl. 49 st. 1: 'Ako kod ratnog vojnog invalida nastupe promjene koje utiču na prava utvrđena konačnim rješenjem, ratni vojni invalid može po isteku dvije godine od dana donošenja konačnog rješenja,
podnijeti zahtjev za utvrđivanje novog procenta …, ukoliko to pravo koristi po osnovu rane ili povrede; po isteku roka od četiri godine ukoliko to pravo koristi po osnovu oboljenja.' The damages of st. 2,
which need no waiting time, are another permission. -/
def newAssessment : Norm Request Act :=
  { source := src "čl. 49 st. 1"
    enacted := 20040620
    scope := fun s => s.aim = .newPercentage ∧
      ((s.ground = .woundOrInjury ∧ 24 < s.sinceDecision) ∨ (s.ground = .illness ∧ 48 < s.sinceDecision))
    deontic := .permission fun _ a => a = .takeUp }

/-- Čl. 35 st. 1: 'Prava, prema ovom Zakonu, koja se stiču po osnovu rane, povrede, oboljenja, odnosno pogoršanja oboljenja zastarijevaju u roku od tri godine od dana stupanja na snagu ovog Zakona, odnosno od
dana nastanka rane, povrede, oboljenja ili pogoršanja oboljenja.' Read for the first claim. The other start, the law's entry into force, only adds time for older events. -/
def lapse : Norm Request Act :=
  { source := src "čl. 35 st. 1"
    enacted := 20040620
    scope := fun s => s.aim = .firstRecognition
    deontic := .duty fun s a => a = .takeUp → s.sinceEvent ≤ 36 }

theorem apart (s : Request) : ¬ Collide newAssessment lapse s := by
  intro h
  have h1 : s.aim = .newPercentage := h.1.1.1
  have h2 : s.aim = .firstRecognition := h.2.1.1
  rw [h1] at h2
  exact Aim.noConfusion h2

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict newAssessment lapse := fun ⟨s, h⟩ => apart s h.1

/-! ## Other readings -/

/-- Final decision through an illness; it worsened three months later; the request comes after fifty months. -/
def worsenedSoon : Request := { aim := .newPercentage, ground := .illness, sinceDecision := 50, sinceEvent := 47 }

/-- Čl. 35 st. 1 as a rule for every right under the law, later changes included. -/
def lapseOfEveryRight : Norm Request Act := { lapse with scope := fun _ => True }

/-- Then the two collide on that request, -/
theorem collide_if_every_right_lapses : Collide newAssessment lapseOfEveryRight worsenedSoon :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, Norm.applies_of_no_exceptions rfl trivial,
    .takeUp, rfl, fun h => absurd (h rfl) (by decide)⟩

/-- and čl. 49 st. 1 is the narrower rule of the same act and prevails. -/
theorem settled_if_every_right_lapses : Settled newAssessment lapseOfEveryRight :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { worsenedSoon with aim := .firstRecognition }, trivial, fun h => Aim.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: a ban on every request that comes more than three years after the event. -/
def banAfterThreeYears : Norm Request Act :=
  { lapse with
    scope := fun s => 36 < s.sinceEvent
    deontic := .duty fun _ a => a = .refuseAsLapsed }

/-- Then the conditions cross within one act and the conflict is genuine. -/
theorem genuine_if_ban_after_three_years : GenuineConflict newAssessment banAfterThreeYears :=
  ⟨worsenedSoon,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, Norm.applies_of_no_exceptions rfl (by decide : 36 < 47),
      .takeUp, rfl, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { worsenedSoon with sinceEvent := 10 }) ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩ (by decide : ¬ 36 < 10))
      (not_moreSpecific_of (t := { worsenedSoon with aim := .firstRecognition }) (by decide : 36 < 47) (fun h => Aim.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2699
