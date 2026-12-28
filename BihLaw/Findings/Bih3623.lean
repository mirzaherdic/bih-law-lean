import BihLaw.Defeasible

/-!
# BIH-3623: the fine of a legal person, ten or twenty times the gain (čl. 148) against 5,000,000 KM or twice the gain (čl. 136)

Brčko Krivični zakon (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2650, on the shape of the FBiH twin BIH-2168.

* čl. 148 st. 1: for offences punishable by a fine or up to three years of prison, 'novčanom kaznom do 850.000 KM ili do deseterostrukog iznosa štete prouzrokovane ili
  imovinske koristi pribavljene krivičnim djelom'; st. 2: for offences over three years, 'najmanje 2500.000 KM ili do dvadeseterostrukog iznosa' of the same. The amount
  of st. 2 is printed so and read as 2,500,000; no conflict here rests on it.
* čl. 136 st. 1: 'Novčana kazna koja se izriče pravnom licu ne može biti manja od 5.000 KM niti veća od 5.000.000 KM.' St. 2: where the offence caused damage or brought
  a gain, 'najveća mjera izrečene novčane kazne može iznositi dvostruki iznos te štete, odnosno koristi'.

**Is either the special rule?** Neither, on the reading taken. Every offence is punishable either by at most three years (or a fine) or by more, so čl. 148 st. 1 and 2
divide one class, all offences of legal persons, into its two parts. A class stated in parts is compared whole (`docs/method/conflicts--fines-and-penalties.md`, MH-1247).
Compared whole, čl. 148 and čl. 136 govern the same fines (`same_scope`), and *lex specialis* has nothing to choose by. Paragraph against paragraph the result is the same:
the conditions of čl. 148 st. 1 and čl. 136 st. 2 cross (`conflict_paragraphs`).

**The other reading.** One paragraph of čl. 148 taken alone against the whole of čl. 136 is narrower and would prevail as the special rule (`settled_if_paragraph_alone`). But
the same then holds of the other paragraph, and together they leave čl. 136 st. 2 without effect: every fine up to twice the gain is already within čl. 148
(`twofold_limit_idle`). The opposite preference, čl. 136 as the outer limit, leaves the multiples of čl. 148 without effect above twice the gain (`multiples_idle`).

Whether čl. 136 st. 2 raises the ceiling of st. 1, replaces it or adds to it does not matter: the witness exceeds both amounts (`conflict` holds for each `Ceiling`).
-/

namespace BihLaw.Findings.Bih3623

open BihLaw

/-- The punishment laid down for the offence: the two classes of čl. 148 st. 1 and 2. -/
inductive Class where
  /-- 's propisanom novčanom kaznom ili kaznom zatvora do tri godine' -/
  | upToThree
  /-- 's propisanom kaznom zatvora preko tri godine' -/
  | overThree
  deriving DecidableEq, Repr

/-- A legal person to be fined for an offence. Amounts in KM. -/
structure Case where
  /-- The legal person is one that chapter XIV makes liable (čl. 126 st. 1: not the State, an entity, canton, city, municipality …) on a ground of čl. 128. -/
  liable : Bool
  offence : Class
  /-- the damage caused or the gain obtained by the offence; 0 if none -/
  amount : Nat
  /-- confiscation of property is imposed beside the fine; half the property is then the limit (čl. 139 st. 2) -/
  withConfiscation : Bool
  /-- the fine is only fixed in a suspended sentence, up to 1,500,000 KM (čl. 140 st. 2) -/
  suspended : Bool
  /-- the legal person is bankrupt: 'pravnom licu u stečaju ne izriče kazna' (čl. 130 st. 1) -/
  bankrupt : Bool
  deriving Repr

/-- How čl. 136 st. 2 bears on the ceiling of st. 1. -/
inductive Ceiling where
  /-- up to 5,000,000 KM, or up to twice the amount if that is more -/
  | raises
  /-- twice the amount instead of 5,000,000 KM -/
  | replaces
  /-- both limits at once -/
  | adds
  deriving DecidableEq, Repr

/-- The consolidated text 19/20 with 3/24 and 14/24 applied in `corpus/`. -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
    article }

/-- The fines čl. 148 allows. St. 1: up to 850,000 KM or up to ten times the amount. St. 2: at least 2,500,000 KM or up to twenty times the amount. -/
def Scale (s : Case) (fine : Nat) : Prop :=
  match s.offence with
  | .upToThree => fine ≤ 850000 ∨ fine ≤ 10 * s.amount
  | .overThree => 2500000 ≤ fine ∨ fine ≤ 20 * s.amount

/-- The upper limit of čl. 136 st. 1 and 2, by reading. -/
def Limit : Ceiling → Case → Nat → Prop
  | .raises, s, fine => fine ≤ 5000000 ∨ fine ≤ 2 * s.amount
  | .replaces, s, fine => (s.amount = 0 → fine ≤ 5000000) ∧ (0 < s.amount → fine ≤ 2 * s.amount)
  | .adds, s, fine => fine ≤ 5000000 ∧ (0 < s.amount → fine ≤ 2 * s.amount)

/-- čl. 148 with the conditions `p` on the class of offence. Conditions: a liable legal person, an offence of the class. Exceptions: the narrower limits of čl. 139 st. 2 and
čl. 140 st. 2, and bankruptcy, where no penalty is imposed (čl. 130 st. 1). -/
def scaleFor (p : Class → Prop) (article : String) : Norm Case Nat :=
  { source := src article
    scope := fun s => s.liable = true ∧ p s.offence
    exceptions := [
      { source := src "čl. 139 st. 2", holds := fun s => s.withConfiscation = true },
      { source := src "čl. 140 st. 2", holds := fun s => s.suspended = true },
      { source := src "čl. 130 st. 1", holds := fun s => s.bankrupt = true }]
    deontic := .permission Scale }

/-- čl. 148 st. 1 and 2 as one scale: an offence of either class. -/
def scale : Norm Case Nat := scaleFor (fun c => c = .upToThree ∨ c = .overThree) "čl. 148 st. 1 i 2"

/-- čl. 136 st. 1 and 2. Conditions: a fine imposed on a liable legal person, whatever the offence. Compliant: at least 5,000 KM and within the limit. -/
def bounds (r : Ceiling) : Norm Case Nat :=
  { source := src "čl. 136 st. 1 i 2"
    scope := fun s => s.liable = true
    exceptions := [{ source := src "čl. 130 st. 1", holds := fun s => s.bankrupt = true }]
    deontic := .duty fun s fine => 5000 ≤ fine ∧ Limit r s fine }

/-- The two paragraphs of čl. 148 cover every offence, so both articles govern the same fines. -/
theorem same_scope (r : Ceiling) (s : Case) : scale.scope s ↔ (bounds r).scope s := by
  refine ⟨fun h => h.1, fun h => ⟨h, ?_⟩⟩
  cases s.offence
  · exact Or.inl rfl
  · exact Or.inr rfl

/-- An offence punishable by up to three years that brought a company 1,000,000 KM. -/
def company : Case := ⟨true, .upToThree, 1000000, false, false, false⟩

/-- Witness: the company above is fined 8,000,000 KM. Čl. 148 st. 1 allows up to ten times the gain, 10,000,000 KM. Čl. 136 forbids more than 5,000,000 KM (st. 1) and more than
twice the gain, 2,000,000 KM (st. 2). -/
theorem conflict (r : Ceiling) : GenuineConflict scale (bounds r) := by
  refine ⟨company, ⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨rfl, ?_⟩, 8000000, ?_, ?_⟩, ?_⟩
  · intro e he
    simp only [scale, scaleFor, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> exact Bool.false_ne_true
  · intro e he
    simp only [bounds, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.false_ne_true
  · show 8000000 ≤ 850000 ∨ 8000000 ≤ 10 * 1000000
    omega
  · intro ⟨_, h⟩
    cases r
    · have h : 8000000 ≤ 5000000 ∨ 8000000 ≤ 2 * 1000000 := h
      omega
    · have h : 8000000 ≤ 2 * 1000000 := h.2 (by decide)
      omega
    · have h : 8000000 ≤ 5000000 := h.1
      omega
  · exact unsettled_within_act rfl rfl (same_scope r) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 136 st. 2 by its own conditions: a liable legal person, and damage or a gain. -/
def twofold (r : Ceiling) : Norm Case Nat :=
  { bounds r with source := src "čl. 136 st. 2", scope := fun s => s.liable = true ∧ 0 < s.amount }

/-- Paragraph against paragraph: čl. 148 st. 1 also covers an offence without damage or gain, čl. 136 st. 2 also one punishable by over three years. The conditions cross, and
the same fine of 8,000,000 KM is allowed by the one and forbidden by the other. -/
theorem conflict_paragraphs (r : Ceiling) : GenuineConflict (scaleFor (· = .upToThree) "čl. 148 st. 1") (twofold r) := by
  obtain ⟨_, hs⟩ := (show ¬ Settled (scaleFor (· = .upToThree) "čl. 148 st. 1") (twofold r) ∧ ¬ Settled (twofold r) (scaleFor (· = .upToThree) "čl. 148 st. 1") from
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, .upToThree, 0, false, false, false⟩) ⟨rfl, rfl⟩ (fun h => Nat.lt_irrefl _ h.2))
      (not_moreSpecific_of (t := ⟨true, .overThree, 1, false, false, false⟩) ⟨rfl, Nat.one_pos⟩ (fun h => Class.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h))
  refine ⟨company, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, 8000000, ?_, ?_⟩, by assumption, hs⟩
  · intro e he
    simp only [scaleFor, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> exact Bool.false_ne_true
  · intro e he
    simp only [twofold, bounds, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.false_ne_true
  · exact Or.inr (by decide)
  · intro ⟨_, h⟩
    cases r
    · have h : 8000000 ≤ 5000000 ∨ 8000000 ≤ 2 * 1000000 := h
      omega
    · have h : 8000000 ≤ 2 * 1000000 := h.2 (by decide)
      omega
    · have h : 8000000 ≤ 5000000 := h.1
      omega

/-- The reading not taken: čl. 148 st. 1 compared alone is strictly narrower than čl. 136 and prevails as the special rule. -/
theorem settled_if_paragraph_alone (r : Ceiling) : Settled (scaleFor (· = .upToThree) "čl. 148 st. 1") (bounds r) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ⟨true, .overThree, 0, false, false, false⟩, rfl, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  cases h.2

/-- If čl. 148 prevailed, the limit of čl. 136 st. 2 would never matter: a fine up to twice the amount is always within the scale. -/
theorem twofold_limit_idle (s : Case) (fine : Nat) (h : fine ≤ 2 * s.amount) : Scale s fine := by
  unfold Scale
  split <;> omega

/-- If čl. 136 st. 2 prevailed as the only ceiling where there is damage or a gain, no fine above twice the amount could use the multiples of čl. 148. -/
theorem multiples_idle (s : Case) (fine : Nat) (hd : 0 < s.amount) (h : 2 * s.amount < fine) : ¬ Limit .replaces s fine :=
  fun hl => absurd (hl.2 hd) (Nat.not_le_of_lt h)

end BihLaw.Findings.Bih3623
