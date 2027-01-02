import BihLaw.Findings.Bih4104

/-!
# BIH-4110 (rejected): permit of an institution in Kanton Sarajevo whose request for accreditation is refused: withdrawn on the day the refusal becomes legally binding (accreditation rulebook 48/23 čl. 29 st. 2) vs by a ruling within 15 days of the refusal (čl. 34)

Formalized in MH-3649. Act: Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa (Službene novine Kantona Sarajevo 48/23).

* čl. 29 st. 2: 'visokoškolskoj ustanovi danom pravomoćnosti rješenja kojim se odbija zahtjev za akreditaciju visokoškolske ustanove ili obnovu akreditacije, oduzima se dozvola za
  rad/licenca.'
* čl. 34: where the institution does not file in time, 'zahtjev za akreditaciju bude odbijen' or no plan is adopted, 'Ministarstvo će u roku od 15 dana od dana nastupanja ovih
  slučajeva donijeti rješenje' that withdraws the permit.
* čl. 26 st. 2: no appeal, but a lawsuit 'u roku od 30 dana od dana prijema'. FBiH Zakon o upravnom postupku čl. 13: a ruling is 'pravomoćno' when neither an appeal nor a lawsuit
  can be brought any more.

**The reading taken.** Čl. 29 says from when a refusal costs the permit: from the day it is binding. Čl. 34 says by what act and how fast, and leaves open which refusal its case is. Read
with čl. 29 it is the binding one. A ruling on that day honours both (`not_genuine`).

**Why.** The refusal is never binding before the 30 days for the lawsuit have passed. If čl. 34 meant any refusal, the permit would always be gone by the fifteenth day, and čl. 29 st. 2 would
never find one to withdraw (`literal_reading_empties_art29`). This is an inference from the act's structure, not a clause.

**The reading not taken**: čl. 34 counts from the service of the refusal and the withdrawal works at once. Then the two collide if only its item on refusals is compared
(`conflict_if_any_refusal`); čl. 34 compared whole, with its other cases, is the wider rule and čl. 29 prevails (`settled_if_whole_article`); and nothing collides if the ruling may put off
its effect (`no_collision_if_effect_deferred`).
-/

namespace BihLaw.Findings.Bih4110

open BihLaw

/-- The cases in which čl. 34 has the Ministry act. -/
inductive Ground where
  | requestNotFiled
  /-- The accreditation of the institution, or its renewal, is refused. -/
  | institutionRefused
  | noPlan
  deriving DecidableEq

/-- A case before the Ministry. Days are numbered. -/
structure Case where
  ground : Ground
  /-- The day the case arose; for a refusal, the day its ruling was served. -/
  arose : Nat
  /-- For a refusal: the day it became 'pravomoćno'. -/
  binding : Nat

/-- The ruling that withdraws the permit. -/
structure Withdrawal where
  ruled : Nat
  effective : Nat

def src (article : String) : Source := Bih4104.rulebookSource article

/-- Čl. 29 st. 2, quoted above. Condition: the institution's accreditation or its renewal is refused. Compliant: the permit goes on the day the refusal is binding. -/
def onBindingDay : Norm Case Withdrawal :=
  { source := src "čl. 29 st. 2"
    enacted := 20231117
    scope := fun s => s.ground = .institutionRefused
    deontic := .duty fun s c => c.effective = s.binding }

/-- The day from which čl. 34 counts, on the reading taken: for a refusal, the day it is binding. -/
def countedFrom (s : Case) : Nat := if s.ground = .institutionRefused then s.binding else s.arose

/-- Čl. 34, quoted above, all its cases. Compliant: a ruling within 15 days of the case. -/
def withinFifteenDays : Norm Case Withdrawal :=
  { source := src "čl. 34"
    enacted := 20231117
    scope := fun _ => True
    deontic := .duty fun s c => countedFrom s ≤ c.ruled ∧ c.ruled ≤ countedFrom s + 15 }

/-- A ruling made and effective on the day the refusal is binding honours both. -/
theorem no_collision (s : Case) : ¬ Collide onBindingDay withinFifteenDays s := by
  rintro ⟨⟨hg, _⟩, _, h⟩
  have hg' : s.ground = .institutionRefused := hg
  refine h ⟨s.binding, s.binding⟩ ⟨rfl, ?_⟩
  show countedFrom s ≤ s.binding ∧ s.binding ≤ countedFrom s + 15
  simp [countedFrom, hg']

theorem not_genuine : ¬ GenuineConflict onBindingDay withinFifteenDays :=
  fun ⟨s, h, _⟩ => no_collision s h

/-! ## The reading not taken -/

/-- Čl. 34's item on refusals alone, counted from the service, with a withdrawal that works within the 15 days. -/
def anyRefusal : Norm Case Withdrawal :=
  { withinFifteenDays with
    scope := fun s => s.ground = .institutionRefused
    deontic := .duty fun s c => c.ruled ≤ c.effective ∧ c.effective ≤ s.arose + 15 }

/-- On that reading čl. 29 st. 2 has no case left: a refusal is binding only after the 30 days for the lawsuit, and the permit would be gone before. -/
theorem literal_reading_empties_art29 {s : Case} {c : Withdrawal} (hb : s.arose + 30 ≤ s.binding) (h : c.effective ≤ s.arose + 15) :
    c.effective < s.binding := by omega

/-- A refusal served on day 0 that is binding on day 31, since nobody sues. -/
def refusal : Case := { ground := .institutionRefused, arose := 0, binding := 31 }

theorem conflict_if_any_refusal : GenuineConflict onBindingDay anyRefusal := by
  refine ⟨refusal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro c ⟨h1, _, h3⟩
  have h1' : c.effective = 31 := h1
  have h3' : c.effective ≤ 0 + 15 := h3
  omega

/-- The same with all of čl. 34's cases: čl. 29 st. 2 is strictly narrower and prevails. -/
def wholeArticle : Norm Case Withdrawal := { anyRefusal with scope := fun _ => True }

theorem settled_if_whole_article : Settled onBindingDay wholeArticle :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { ground := .noPlan, arose := 0, binding := 0 }, trivial, fun h => Ground.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The ruling is made within 15 days of the service, but its effect may be put off. -/
def deferrable : Norm Case Withdrawal :=
  { anyRefusal with deontic := .duty fun s c => c.ruled ≤ s.arose + 15 }

theorem no_collision_if_effect_deferred (s : Case) : ¬ Collide onBindingDay deferrable s :=
  fun h => h.2.2 ⟨s.arose, s.binding⟩ ⟨rfl, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih4110
