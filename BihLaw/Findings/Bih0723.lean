import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0723: a building used on its completion decision (čl. 133 st. 2) and the inspector's duty to stop the use of a building without a use permit (čl. 159 st. 3): settled

Zeničko-dobojski kanton, Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23,
12/26; the articles below are text of 17/23):

* čl. 133 st. 1: "Svaka izgrađena građevina za koju se izdaje odobrenje za građenje može se početi koristiti odnosno
  staviti u pogon nakon što nadležni organ izda odobrenje za upotrebu te građevine …"
* čl. 133 st. 2: "Izuzetno od prethodnog stava, za građevine i zahvate u prostoru utvrđene članom 114. stav (1) ovog
  zakona izdaje se rješenje o završetku građevine nakon izvršenog pregleda izvedenih radova …"
* čl. 159 st. 3: "U provođenju inspekcijskog nadzora inspektor ima pravo i dužnost da rješenjem naredi obustavu upotrebe
  građevine, ukoliko za nju nije pribavljeno odobrenje za upotrebu, odnosno odobrenje za probni rad, ili je istekao rok
  odobrenja."
* čl. 162 st. 1 tač. a: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog dijela u
  slučaju: a) da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, odnosno rješenje o završetku
  građevine"
* čl. 142 st. 1: "Prije početka korištenja postojeće građevine sa promijenjenom namjenom … potrebno je pribaviti
  odobrenje za upotrebu za novu namjenu."

**The words.** The act keeps 'odobrenje za upotrebu' and 'rješenje o završetku građevine' apart (čl. 138 st. 11, čl. 143
st. 1, čl. 162 st. 1 tač. a, čl. 169), so čl. 159 st. 3 is taken literally here: a building with a completion decision
only has no use permit, and the two norms collide (`collide`).

**Why it is settled.** A building is used on one act at a time: čl. 133 st. 2 puts the completion decision in the place of
the use permit ("izuzetno od prethodnog stava"), and a trial-operation permit is an earlier step (čl. 141). After a
change of purpose the new use rests on the use permit of čl. 142 and no longer on st. 2. So every use čl. 133 st. 2
allows is one without a use permit, and čl. 159 st. 3 governs it and others (a building with no act at all). St. 2 is
strictly narrower in the same act, no clause points the other way, and *lex specialis* gives it the case (`settled`).
Čl. 162 st. 1 tač. a, the act's own list of the cases where use is banned, says the same: only where neither act exists
(`ban_agrees`).

**What this rests on.** `ActOfUse` holds one act for the present use. If st. 2 were read as still governing a building that
later got a use permit too, the conditions would cross and the framework would not order the two norms.

**Difference from BIH-0548 (USK).** There the ban itself names one exempt group ("osim za građevine iz člana 140. stav
(1)") and leaves out the other; here the ban of čl. 162 names the completion decision, and čl. 159 st. 3 lists no
exception from which one could argue that the others are excluded.
-/

namespace BihLaw.Findings.Bih0723

open BihLaw

/-- The act on which the building is at present used. -/
inductive ActOfUse where
  /-- no act obtained -/
  | none
  /-- "rješenje o završetku građevine" (čl. 133 st. 2, čl. 140) -/
  | completionDecision
  /-- "odobrenje za upotrebu" (čl. 133 st. 1, čl. 142), in force -/
  | usePermit
  /-- "odobrenje za probni rad" (čl. 141), in force -/
  | trialPermit
  /-- "istekao rok odobrenja" -/
  | expired
  deriving DecidableEq

structure Situation where
  /-- "građevine i zahvate u prostoru utvrđene članom 114. stav (1)" -/
  clan1141 : Bool
  act : ActOfUse

/-- What happens to the building's use. -/
structure Use where
  /-- the inspector's decision orders the use stopped or banned -/
  stopped : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

/-- čl. 133 st. 2, read as an exception to st. 1. Conditions encoded: a building of čl. 114 st. 1, used on its completion
decision. Allows: the use goes on. -/
def usedOnCompletionDecision : Norm Situation Use :=
  { source := src "čl. 133 st. 2",
    scope := fun s => s.clan1141 = true ∧ s.act = .completionDecision,
    deontic := .permission fun _ u => u.stopped = false }

/-- čl. 159 st. 3, literally. Conditions encoded: neither a use permit nor a trial-operation permit in force (not
obtained, or its term expired). Compliant: the use is ordered stopped. -/
def inspectorStops : Norm Situation Use :=
  { source := src "čl. 159 st. 3",
    scope := fun s => s.act ≠ .usePermit ∧ s.act ≠ .trialPermit,
    deontic := .duty fun _ u => u.stopped = true }

/-- čl. 162 st. 1 tač. a. Conditions encoded: no use permit "odnosno" completion decision obtained. Compliant: the use is
banned. (Trial operation has its own point, c.) -/
def inspectorBans : Norm Situation Use :=
  { source := src "čl. 162 st. 1 tač. a",
    scope := fun s => s.act = .none,
    deontic := .duty fun _ u => u.stopped = true }

/-- A family house of 180 m2 built on an urban planning consent, lived in on its completion decision. -/
def house : Situation := { clan1141 := true, act := .completionDecision }

/-- Taken literally the two norms collide on the house. -/
theorem collide : Collide usedOnCompletionDecision inspectorStops house :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨fun h => ActOfUse.noConfusion h, fun h => ActOfUse.noConfusion h⟩,
    ⟨{ stopped := false }, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Every use on a completion decision is one without a use permit; a building with no act shows the converse fails. -/
theorem moreSpecific : MoreSpecific usedOnCompletionDecision inspectorStops := by
  refine ⟨?_, { clan1141 := true, act := .none },
    ⟨fun h => ActOfUse.noConfusion h, fun h => ActOfUse.noConfusion h⟩, fun h => ActOfUse.noConfusion h.2⟩
  intro s h
  have hs : s.act = .completionDecision := h.2
  constructor <;> (rw [hs]; exact fun h => ActOfUse.noConfusion h)

/-- *Lex specialis* within the act: čl. 133 st. 2 prevails over čl. 159 st. 3. -/
theorem settled : Settled usedOnCompletionDecision inspectorStops :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict usedOnCompletionDecision inspectorStops :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The act's own list of bans never reaches a building used on its completion decision. -/
theorem ban_agrees (s : Situation) : ¬ Collide usedOnCompletionDecision inspectorBans s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.act = .completionDecision := ha.1.2
  have h2 : s.act = .none := hb.1
  rw [h1] at h2
  exact ActOfUse.noConfusion h2

end BihLaw.Findings.Bih0723
