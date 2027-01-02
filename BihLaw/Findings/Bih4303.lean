import BihLaw.Defeasible

/-!
# BIH-4303: health care for a veteran already insured on another ground: a right (čl. 9 st. 1, last limb) vs none (čl. 45 st. 1), Unsko-sanski kanton

Law: Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23,
15/25, 13/26), consolidated by the project, not an official text. Formalized in MH-3740.

Rejected: no case falls under both. Čl. 9 st. 1 asks that the person cannot be insured on another ground 'ili da je ovo pravo već ostvarilo po drugom
osnovu'. The last limb has lost its negation. Grounds:
* Before 15/25 wrote the article again, the paragraph asked 'pod uslovom da pravo ne ostvaruje po drugom osnovu' (31/20).
* To the letter the ministry would pay the contribution for whoever is insured already and refuse it to whoever could be but is not yet.
* Čl. 45 st. 1 and čl. 47 b) ('koja su već ostvarila određeno pravo po … nekom drugom osnovu') shut out the same persons from every right of the law.
This is an inference from the law's own words and history, no clause. The letter of the limb is kept as a control: compared whole the conditions cross and
the conflict would be genuine (`genuine_if_letter`); the limb alone is the narrower rule and would prevail (`settled_if_limb_alone`).
-/

namespace BihLaw.Findings.Bih4303

/-- A provision of the cantonal law on the supplementary rights of veterans. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

inductive Right where
  | healthCare
  | other
  deriving DecidableEq, Repr

/-- A person of čl. 2 or 3, or a family member, who claims a right of the law. -/
structure Claimant where
  right : Right
  /-- The same right can be had on another ground (for health care: the status of an insured person). -/
  possibleElsewhere : Bool
  /-- It has already been obtained on another ground. -/
  obtainedElsewhere : Bool
  deriving Repr

inductive Decision where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- Čl. 9 st. 1: "Pravo na zdravstvenu zaštitu ostvaruje lice iz člana 2. i članovi njegove uže porodice, i lice iz člana 3. ovog Zakona na način
propisan ovim Zakonom, pod uslovom da ne mogu ostvariti status osiguranog lica po propisima iz oblasti zdravstvenog osiguranja po drugom osnovu
ili da je ovo pravo već ostvarilo po drugom osnovu." `cond` is the reading of the condition. -/
def healthRight (cond : Claimant → Prop) : Norm Claimant Decision :=
  { source := lawSrc "čl. 9 st. 1", scope := fun s => s.right = .healthCare ∧ cond s
    deontic := .permission fun _ c => c = .granted }

/-- The sense: neither possible nor already obtained elsewhere. -/
def Neither (s : Claimant) : Prop := s.possibleElsewhere = false ∧ s.obtainedElsewhere = false

/-- The letter: not possible, or already obtained. -/
def Letter (s : Claimant) : Prop := s.possibleElsewhere = false ∨ s.obtainedElsewhere = true

/-- Čl. 45 st. 1: "Prava utvrđena ovim Zakonom, ne mogu ostvariti osobe kojima je ostvarivanje istih omogućeno po drugom pravnom osnovu." Whoever
has obtained the right elsewhere was able to. -/
def bar : Norm Claimant Decision :=
  { source := lawSrc "čl. 45 st. 1", scope := fun s => s.possibleElsewhere = true ∨ s.obtainedElsewhere = true
    deontic := .duty fun _ c => c = .refused }

/-- No person falls under both. -/
theorem no_common_case (s : Claimant) : ¬ ((healthRight Neither).applies s ∧ bar.applies s) := by
  intro ⟨ha, hb⟩
  have h1 : s.possibleElsewhere = false := ha.1.2.1
  have h2 : s.obtainedElsewhere = false := ha.1.2.2
  cases hb.1 with
  | inl h => rw [h1] at h; cases h
  | inr h => rw [h2] at h; cases h

theorem not_genuine : ¬ GenuineConflict (healthRight Neither) bar :=
  fun ⟨s, h⟩ => no_common_case s ⟨h.1.1, h.1.2.1⟩

/-! ## Controls -/

/-- Insured through an employer. -/
def insured : Claimant := ⟨.healthCare, true, true⟩

/-- To the letter, compared whole, the conditions cross and the conflict would be genuine. -/
theorem genuine_if_letter : GenuineConflict (healthRight Letter) bar :=
  ⟨insured,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .granted, rfl,
      fun h => by cases h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.healthCare, false, false⟩) ⟨rfl, Or.inl rfl⟩
        (fun h => by cases h with | inl h => cases h | inr h => cases h))
      (not_moreSpecific_of (t := ⟨.other, true, true⟩) (Or.inl rfl) (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The last limb compared alone is the narrower rule and would prevail. -/
theorem settled_if_limb_alone : Settled (healthRight fun s => s.obtainedElsewhere = true) bar :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.2, ⟨.other, true, true⟩, Or.inl rfl, fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4303
