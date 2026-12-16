import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0097, cross-check (MH-335)

Second formalization, written without reading `BihLaw.Findings.Bih0097` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine/` (Službene novine
Federacije BiH 75/17; no amending law, per the act's `meta.json`).

**The texts.**

* Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine čl. 26 st. 2 ("Nastavak mandata"):
  "Ako se do isteka mandata imenovanih članova Upravnog odbora, direktora ili zamjenika direktora
  Agencije ne izvrše nova imenovanja, postojeći članovi Upravnog odbora, direktor ili zamjenik
  direktora Agencije nastavit će obavljati svoje dužnosti do momenta kada Parlament izvrši novo
  imenovanje ovih članova u skladu sa ovim zakonom."
* čl. 29 st. 2 (heading of čl. 29: "Razrješenje dužnosti prije isteka mandata"): "U slučaju
  podnošenja ostavke člana Upravnog odbora, direktor i zamjenik direktora ostaje na dužnosti do
  razrješenja, a najduže tri mjeseca od dana podnošenja ostavke."
* Read with them: čl. 18 st. 3–4 (five Board members appointed by Parliament for five years),
  čl. 22 st. 2 (director and deputy appointed by Parliament for four years), čl. 28 tač. b (a
  resignation is a ground for dismissal before the end of the term), čl. 29 st. 1 (a successor to
  one dismissed early is chosen for the rest of the term). No definition in čl. 2 and no
  transitional article (čl. 51–54) touches mandates or resignations.

**The collision.** The director resigns one month before the four-year term ends. Parliament
neither dismisses the director nor appoints a successor. Three months after the resignation (two
months after the term ended) the term has run out with no new appointment, so čl. 26 st. 2 obliges
the director, still the incumbent ("postojeći") when the term ended, to go on performing the
office until Parliament appoints; and čl. 29 st. 2 has the director stay in office "najduže tri
mjeseca od dana podnošenja ostavke", so the director may no longer perform it. Two provisions of
one act whose conditions cross (expiry of the term in one, resignation in the other), with no
clause giving either priority: genuine (`conflict`).

**Readings.**

* *Who "ostaje na dužnosti".* As printed, čl. 29 st. 2 says that on a Board member's resignation
  "direktor i zamjenik direktora" stay in office, which makes no sense; read with čl. 29 st. 1 and
  čl. 28 ("Član Upravnog odbora, direktor ili zamjenik direktora …") it is a case slip for "člana
  Upravnog odbora, direktora i zamjenika direktora": whichever of them resigned stays. Both norms
  are written for all three offices alike (`holder`); the witness is the director.
* *The three-month limit as a duty.* "ostaje na dužnosti … najduže tri mjeseca" ends the
  resigner's tenure by law at the latest three months after the resignation; after that the person
  may not perform the office (`resignationCap`). Only that part of st. 2 is modelled; the part
  "ostaje na dužnosti do razrješenja" (stay until dismissed, within the three months) collides with
  nothing.
* *Resignation before the term ends.* The heading of čl. 29 limits it to the time before the
  mandate expires, so the cap is given the condition that the resignation was submitted before the
  term ended (`resignedBeforeExpiry`). A resignation submitted during the continuation of čl. 26
  st. 2 is left out; it would only widen the collision.
* *"postojeći".* Only the person still holding the office when the term expires continues under
  čl. 26 st. 2 (`inOfficeAtExpiry`), and only while not dismissed (`dismissed`); a resigner whose
  three months had run out before the term ended is not "postojeći" and is out of the witness.
* *Specialis.* The resignation rule could be thought the special one, but neither set of
  conditions contains the other: čl. 29 st. 2 governs resignations long before the term ends, čl.
  26 st. 2 terms that end with no resignation. Nothing in the text says the three months also bind
  after the term ended, or that the continuation rule yields to a resignation; so the act leaves
  the case undecided.
-/

namespace BihLaw.Findings.Bih0097CrossCheck

open BihLaw

/-- A member of the Agency's Board (Upravni odbor), its director or deputy director, at some
moment after appointment. -/
structure Situation where
  /-- the person is a Board member, the director or the deputy director of the Agency -/
  holder : Bool
  /-- čl. 26 st. 2: "isteka mandata" — the term (čl. 18 st. 4, čl. 22 st. 2) has ended -/
  mandateExpired : Bool
  /-- čl. 26 st. 2: "Parlament izvrši novo imenovanje" — Parliament has appointed a successor -/
  successorAppointed : Bool
  /-- čl. 26 st. 2: "postojeći" — the person held the office when the term ended -/
  inOfficeAtExpiry : Bool
  /-- čl. 28, čl. 29 st. 2: "razrješenje" — Parliament has dismissed the person -/
  dismissed : Bool
  /-- čl. 29 st. 2: "podnošenja ostavke" — the person has submitted a resignation -/
  resigned : Bool
  /-- čl. 29 (heading "prije isteka mandata"): the resignation was submitted before the term ended -/
  resignedBeforeExpiry : Bool
  /-- čl. 29 st. 2: "tri mjeseca od dana podnošenja ostavke" have passed -/
  threeMonthsSinceResignation : Bool
  deriving Repr, DecidableEq

/-- What the person does. -/
structure Conduct where
  /-- performs the duties of the office ("obavljati svoje dužnosti", "na dužnosti") -/
  performsDuties : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

/-- čl. 26 st. 2. Conditions: a Board member, director or deputy director; the term has ended
("do isteka mandata"); no new appointment made ("ne izvrše nova imenovanja", "do momenta kada
Parlament izvrši novo imenovanje"); the person is the incumbent ("postojeći"), in office when the
term ended and not dismissed. Duty: "nastavit će obavljati svoje dužnosti". -/
def continuation : Norm Situation Conduct :=
  { source := src "čl. 26 st. 2",
    enacted := 20171012,
    scope := fun s => s.holder = true ∧ s.mandateExpired = true ∧ s.successorAppointed = false ∧
      s.inOfficeAtExpiry = true ∧ s.dismissed = false,
    deontic := .duty fun _ c => c.performsDuties = true }

/-- čl. 29 st. 2, the limit. Conditions: a Board member, director or deputy director who submitted
a resignation ("U slučaju podnošenja ostavke"), before the term ended (heading of čl. 29,
"Razrješenje dužnosti prije isteka mandata"), and three months have passed since ("najduže tri
mjeseca od dana podnošenja ostavke"). Duty: no longer in office, so not to perform it. -/
def resignationCap : Norm Situation Conduct :=
  { source := src "čl. 29 st. 2",
    enacted := 20171012,
    scope := fun s => s.holder = true ∧ s.resigned = true ∧ s.resignedBeforeExpiry = true ∧
      s.threeMonthsSinceResignation = true,
    deontic := .duty fun _ c => c.performsDuties = false }

/-- The director resigned one month before the term ended; three months after the resignation
Parliament has neither dismissed the director nor appointed a successor. -/
def witness : Situation :=
  { holder := true, mandateExpired := true, successorAppointed := false, inOfficeAtExpiry := true,
    dismissed := false, resigned := true, resignedBeforeExpiry := true,
    threeMonthsSinceResignation := true }

theorem collide : Collide continuation resignationCap witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.performsDuties = true := h1
  have h2' : c.performsDuties = false := h2
  rw [h1'] at h2'
  cases h2'

/-- A term that ends with no resignation: under čl. 26 st. 2, not čl. 29 st. 2. -/
def expiredOnly : Situation :=
  { witness with resigned := false, resignedBeforeExpiry := false,
                 threeMonthsSinceResignation := false }

/-- A resignation three months old, long before the term ends: under čl. 29 st. 2, not čl. 26
st. 2. -/
def resignedOnly : Situation :=
  { witness with mandateExpired := false, inOfficeAtExpiry := false }

/-- One act, conditions that cross, no clause on priority: no reconciling rule decides it. -/
theorem unsettled : ¬ Settled continuation resignationCap ∧ ¬ Settled resignationCap continuation :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := expiredOnly) ⟨rfl, rfl, rfl, rfl, rfl⟩
      (fun ⟨_, h, _⟩ => Bool.noConfusion h))
    (not_moreSpecific_of (t := resignedOnly) ⟨rfl, rfl, rfl, rfl⟩
      (fun ⟨_, h, _⟩ => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director who resigned a month before the term ended, with no successor appointed and no
dismissal three months later, must go on performing the office under čl. 26 st. 2 (the term ended
with no new appointment and the director was then the incumbent) and is out of office under čl. 29
st. 2 (at most three months from the resignation). -/
theorem conflict : GenuineConflict continuation resignationCap :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0097CrossCheck
