import BihLaw.Defeasible

/-!
# BIH-2782, cross-check (MH-2735)

A ban on the activity for misdemeanours under the Zeničko-dobojski weapons law: 'izreći će se' in every case (čl. 56 st. 5)
against the FBiH Zakon o prekršajima, under which the court may impose it (čl. 32 st. 3 and 4), on a natural person only if it
finds that new misdemeanours could follow.

Written from the claim and the articles only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2782CrossCheck

/-- The misdemeanours for which čl. 56 st. 5 orders the ban, and the rest. -/
inductive Item where
  /-- st. 1 m), r), s), t), v): legal persons. -/
  | st1mrstv
  /-- st. 2 a), b), c): craftsmen ('obrtnik'). -/
  | st2abc
  | other
  deriving DecidableEq

/-- One finding of liability by the misdemeanour court. -/
structure Situation where
  item : Item
  /-- The offender is a legal person; otherwise a natural person (a craftsman). -/
  legalPerson : Bool
  /-- The court finds the offender liable and imposes the fine ('Pored novčane kazne'). -/
  fined : Bool
  /-- The misdemeanour was committed in practising the activity (čl. 32 st. 3). -/
  inPractisingActivity : Bool
  /-- The court finds that letting the offender go on could lead to new misdemeanours (čl. 32 st. 3). -/
  dangerFound : Bool

/-- Months of the ban imposed; 0: none. -/
abbrev Conduct := Nat

/-- Čl. 56 st. 5: 'Pored novčane kazne, … za prekršaje iz stava (1) tačke m), r), s), t) i v) i stava (2) tačke a), b) i c),
izreći će se i zaštitna mjera zabrane vršenja djelatnosti do šest mjeseci.' No condition of danger, no choice. -/
def cantonal : Norm Situation Conduct where
  source := ⟨.canton "Zeničko-dobojski", .law, "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", "čl. 56 st. 5"⟩
  scope := fun s => s.fined = true ∧
    ((s.item = .st1mrstv ∧ s.legalPerson = true) ∨ (s.item = .st2abc ∧ s.legalPerson = false))
  deontic := .duty fun _ m => 0 < m ∧ m ≤ 6

/-- The laws of the Federation and its cantons that čl. 113 st. 2 sets aside: 'U slučaju da su drugi zakoni u Federaciji u
suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' It names the norm to apply; across legal orders it does not settle. -/
def otherLawsInFederation (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n)

/-- When the court may impose the ban, and for how long. St. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje …
djelatnosti … ako je počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje … moglo
rezultirati počinjenjem prekršaja u budućnosti … od tri mjeseca do jedne godine'. St. 4: 'Sud može zabraniti okrivljenom
pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci'. -/
def MayImpose (s : Situation) (m : Nat) : Prop :=
  (s.legalPerson = false ∧ s.inPractisingActivity = true ∧ s.dangerFound = true ∧ 3 ≤ m ∧ m ≤ 12) ∨
    (s.legalPerson = true ∧ 0 < m ∧ m ≤ 6)

/-- Čl. 32 st. 3 and 4 ('Sud može') with čl. 29 st. 1 ('Sud može … izreći'): the court is free not to impose the ban. Čl. 12
st. 2 binds the canton to these limits ('mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u granicama koje
određuje ovaj zakon'). -/
def discretion : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o prekršajima", "Službene novine Federacije BiH 63/14, 19/25", "čl. 32 st. 3 i 4"⟩
  scope := fun s => s.fined = true
  overrides := otherLawsInFederation
  deontic := .permission fun s m => m = 0 ∨ MayImpose s m

/-- A craftsman repaired a weapon without an oružni list (čl. 56 st. 2 c) and is fined; the court finds no danger that it happens
again. -/
def witness : Situation := ⟨.st2abc, false, true, true, false⟩

theorem unsettled : ¬ Settled discretion cantonal ∧ ¬ Settled cantonal discretion :=
  unsettled_of_order_ne (by simp [cantonal, discretion]) (by simp [discretion]) (by simp [cantonal])

/-- In the witness the federal law lets the court impose no ban, and the canton orders one. -/
theorem conflict : GenuineConflict discretion cantonal := by
  refine ⟨witness, ⟨?_, ?_, 0, Or.inl rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [discretion, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, witness])
  · intro h
    exact Nat.lt_irrefl 0 h.1

/-- The same for a legal person (st. 4), so the finding does not rest on the danger alone. -/
theorem conflict_legal_person :
    GenuineConflictAt discretion cantonal ⟨.st1mrstv, true, true, true, false⟩ := by
  refine ⟨⟨?_, ?_, 0, Or.inl rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [discretion])
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal])
  · intro h
    exact Nat.lt_irrefl 0 h.1

/-- Čl. 32 st. 3 as a limit on the power: without its conditions a natural person gets no ban. -/
def noPower : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o prekršajima", "Službene novine Federacije BiH 63/14, 19/25", "čl. 32 st. 3"⟩
  scope := fun s => s.fined = true ∧ s.legalPerson = false ∧ (s.inPractisingActivity = false ∨ s.dangerFound = false)
  overrides := otherLawsInFederation
  deontic := .duty fun _ m => m = 0

/-- Against the craftsman the collision is one of two duties too: no conduct of the court honours both. -/
theorem conflict_as_duties : GenuineConflict noPower cantonal := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [cantonal, noPower]) (by simp [noPower]) (by simp [cantonal])⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [noPower, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, witness])
  · intro m h
    have h1 : m = 0 := h.1
    have h2 : 0 < m ∧ m ≤ 6 := h.2
    exact absurd h2.1 (by rw [h1]; exact Nat.lt_irrefl 0)

/-- Control, the reading not taken: 'izreći će se' only within the federal conditions, the court keeping its choice. -/
theorem no_collision_if_within_federal_law (s : Situation) :
    ¬ Collide discretion { cantonal with deontic := .duty fun s m => m = 0 ∨ MayImpose s m } s := by
  intro ⟨_, _, m, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih2782CrossCheck
