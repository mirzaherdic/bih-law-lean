import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0816: a photovoltaic plant used without a use permit (čl. 44 st. 9) and the inspector's duty to ban the use of a building without a use permit (čl. 85 tač. a): settled

Županija Zapadnohercegovačka, Zakon o građenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25; the amending
law applied in `corpus/`, no official consolidated text). Čl. 44 st. 9 to 11 were inserted by 23/25; čl. 63, 71, 85 and
87 are text of 7/24. Formalized in MH-810.

* čl. 44 st. 9: "Za postavljanje fotonaponskih elektrana čija površina ne prelazi površinu krova građevine koja ima
  uporabnu dozvolu, nisu potrebne lokacijska dozvola, građevna dozvola kao ni uporabna dozvola."
* čl. 63 st. 1: "Izgrađena građevina smije se početi koristiti, odnosno staviti u pogon nakon što nadležno tijelo donese
  dozvolu za njezinu uporabu (u daljnjem tekstu: uporabna dozvola)."
* čl. 63 st. 3: "Stavak (1) ovog članka ne odnosi se na građevine i radove za koje je to određeno člankom 44. ovog Zakona."
* čl. 85: "Inspektor ima pravo i dužnost rješenjem narediti zabranu uporabe građevine ili njenog dijela u slučaju: a) kada
  nije pribavljena uporabna dozvola za građevinu ili njen dio, b) ukoliko je uporaba građevine opasna po život i zdravlje
  ljudi ili životinja, c) ukoliko za nju nije pribavljena dozvola za probni rad ili je rok za probni rad istekao, a da nije
  pribavljena uporabna dozvola."

**The words.** Taken literally, čl. 85 tač. a reaches the plant (no use permit was obtained for it), and the two norms
collide (`collide`).

**Why it is settled.** What čl. 44 st. 9 with čl. 63 st. 3 allows is the use of the plant on no permit at all. Every such
use is one without a use permit, and čl. 85 tač. a governs it and others (a house nobody obtained a permit for). St. 9 is
strictly narrower in the same act, no clause points the other way, and *lex specialis* gives it the case (`settled`).
The same holds for tač. c read literally (`settled_trial`). The rest of the act agrees: čl. 63 st. 3 takes these works out
of the rule that a use permit comes before use, and the fine for use without a permit is tied to that rule (čl. 87 st. 1
tač. n: "koristi građevinu ili njezin dio bez uporabne dozvole (članak 63. stavak (1) ovog Zakona)"); čl. 71 st. 1 issues
no use permit for the works of čl. 44 st. 1 tač. a to f either, so a literal tač. a would ban the use of every fence and
well. On the reading "not obtained where one is required" the norms do not even collide (`systematic_no_collision`).

**What this rests on.** `UsedOn` holds the one permit, if any, on which the building is at present used. If st. 9 were read
as still governing a plant whose owner obtained a use permit all the same, the conditions would cross and the framework
would not order the norms; such a plant runs on its permit and needs no exemption.

**Difference from BIH-0548 (USK) and BIH-0751 (BPK).** There the ban names one exempt group ("osim za građevine iz člana
…") and leaves out another, from which it can be argued that the other is not exempt. Čl. 85 lists no exception, so
nothing speaks against the special rule. This is the case of BIH-0723 (ZDK).

Tač. b (danger to life and health) is another ground, which st. 9 does not touch.
-/

namespace BihLaw.Findings.Bih0816

open BihLaw

/-- The permit on which the building is at present used. -/
inductive UsedOn where
  /-- no permit obtained -/
  | noPermit
  /-- "uporabna dozvola" -/
  | usePermit
  /-- "dozvola za probni rad", in force -/
  | trialPermit
  /-- "rok za probni rad istekao" -/
  | trialExpired
  deriving DecidableEq

/-- A building or plant in use. -/
structure Situation where
  /-- "fotonaponska elektrana" -/
  photovoltaic : Bool
  /-- the plant's area, dm² -/
  areaDm2 : Nat
  /-- the area of the roof of the building it is set on, dm² -/
  roofDm2 : Nat
  /-- "krova građevine koja ima uporabnu dozvolu" -/
  roofBuildingHasUsePermit : Bool
  usedOn : UsedOn

/-- What happens to the use. -/
structure Use where
  /-- the inspector's decision bans it ("rješenjem narediti zabranu uporabe") -/
  banned : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- The plants of čl. 44 st. 9. -/
def Situation.clan449 (s : Situation) : Prop :=
  s.photovoltaic = true ∧ s.areaDm2 ≤ s.roofDm2 ∧ s.roofBuildingHasUsePermit = true

/-- čl. 44 st. 9 with čl. 63 st. 3 (quoted above). Conditions encoded: a photovoltaic plant, its area not larger than the
roof, the building under it with a use permit, the plant used on no permit. Allows: the use goes on. -/
def usedWithoutPermit : Norm Situation Use :=
  { source := src "čl. 44 st. 9",
    enacted := 20251029,
    scope := fun s => s.clan449 ∧ s.usedOn = .noPermit,
    deontic := .permission fun _ u => u.banned = false }

/-- čl. 85 tač. a, literally. Conditions encoded: no use permit obtained for the building or its part. Compliant: the use is
banned. -/
def inspectorBans : Norm Situation Use :=
  { source := src "čl. 85 tač. a",
    enacted := 20240330,
    scope := fun s => s.usedOn ≠ .usePermit,
    deontic := .duty fun _ u => u.banned = true }

/-- čl. 85 tač. c, literally. Conditions encoded: no use permit, and a trial permit not obtained or expired. Compliant: the
use is banned. -/
def inspectorBansTrial : Norm Situation Use :=
  { source := src "čl. 85 tač. c",
    enacted := 20240330,
    scope := fun s => s.usedOn = .noPermit ∨ s.usedOn = .trialExpired,
    deontic := .duty fun _ u => u.banned = true }

/-- A plant of 60 m² on the 80 m² roof of a house that has its use permit. -/
def roofPlant : Situation :=
  { photovoltaic := true, areaDm2 := 6000, roofDm2 := 8000, roofBuildingHasUsePermit := true, usedOn := .noPermit }

/-- A house lived in with no permit obtained. -/
def houseWithoutPermit : Situation := { roofPlant with photovoltaic := false }

theorem roofPlant_scope : usedWithoutPermit.scope roofPlant := ⟨⟨rfl, by decide, rfl⟩, rfl⟩

/-- Taken literally the two norms collide on the roof plant. -/
theorem collide : Collide usedWithoutPermit inspectorBans roofPlant :=
  ⟨Norm.applies_of_no_exceptions rfl roofPlant_scope,
    Norm.applies_of_no_exceptions rfl (fun h => UsedOn.noConfusion h),
    ⟨{ banned := false }, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Every use on no permit is one without a use permit; the house without a permit shows the converse fails. -/
theorem moreSpecific : MoreSpecific usedWithoutPermit inspectorBans := by
  refine ⟨?_, houseWithoutPermit, fun h => UsedOn.noConfusion h, fun h => Bool.noConfusion h.1.1⟩
  intro s h
  have hs : s.usedOn = .noPermit := h.2
  show s.usedOn ≠ .usePermit
  rw [hs]
  exact fun h => UsedOn.noConfusion h

/-- *Lex specialis* within the act: čl. 44 st. 9 prevails over čl. 85 tač. a. -/
theorem settled : Settled usedWithoutPermit inspectorBans :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict usedWithoutPermit inspectorBans :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The same for tač. c. -/
theorem settled_trial : Settled usedWithoutPermit inspectorBansTrial :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.2, houseWithoutPermit, Or.inl rfl, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 85 tač. a read as "not obtained where one is required": the plants of čl. 44 st. 9 are excepted. -/
def inspectorBansSystematic : Norm Situation Use :=
  { inspectorBans with exceptions := [{ source := src "čl. 63 st. 3", holds := Situation.clan449 }] }

theorem systematic_no_collision (s : Situation) : ¬ Collide usedWithoutPermit inspectorBansSystematic s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1.1

end BihLaw.Findings.Bih0816
