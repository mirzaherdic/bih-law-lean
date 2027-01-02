import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0165, cross-check (MH-3701)

Second formalization, written without reading `BihLaw.Findings.Bih0165` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3701 and the text in
`corpus/brcko/zakon-o-zdravstvenom-osiguranju-brcko-distrikta-bosne-i-hercegovine/`.

**The texts.**

* Čl. 88: "Novčanom kaznom u iznosu od 2.000 KM do 5.000 KM biće kažnjeno pravno/fizičko lice za prekršaj …: 3.ako
  onemogući pregled i nadzor ili finansijsku kontrolu poslovanja (član 79, stav1)."
* Čl. 90: "Novčanom kaznom u iznosu od 500 KM do 1.000 KM kazniće se za prekršaj lice: 1. ako ne uplati doprinos za
  obavezno zdravstveno osiguranje koji je obavezno samo uplatiti, 2. ako onemogući inspekciju i nadzor ili finansijsku
  kontrolu poslovanja (član 79)."
* Čl. 79 st. 1: the inspection of the Direkcija za finansije looks through the books; st. 2: the Fund controls whether
  all payers pay regularly.
* Brčko Zakon o prekršajima (24/07 to 6/22) čl. 3 st. 1, čl. 12 st. 2, 3, čl. 14.

**Readings.** The two points punish the breach of one rule, so it is one misdemeanour described twice and both ranges
bound its one fine. Who is meant by 'lice' in čl. 90, and what '(član 79)' covers, is not said:

1. 'Lice' is an individual, since čl. 88 and 92 write 'pravno/fizičko lice' and čl. 89 'pravno lice' where others are
   meant. Then čl. 88 reaches legal persons too, čl. 90 also the control of the Fund, the conditions cross, and the
   conflict is genuine (`conflict`).
2. 'Lice' is anyone. Then čl. 88, which cites only st. 1, is narrower than čl. 90, which cites the whole article, and
   prevails (`settled_if_anyone`). With only the inspection of st. 1 compared the conditions are equal and the conflict
   genuine (`conflict_if_anyone_paragraph_alone`).
3. 'Lice' is whoever pays only for themselves (čl. 90 point 1, čl. 77 b), and 'pravno/fizičko lice' the employer, as
   elsewhere in the law (čl. 38, 45 to 52). Then no one is under both (`no_collision_if_divided`).

No words of the law choose between them.

The fine is set without especially mitigating circumstances, which would let the court go below either range (Zakon o
prekršajima čl. 12 st. 3); the condition is put in both norms alike.
-/

namespace BihLaw.Findings.Bih0165CrossCheck

open BihLaw

/-- The controls of čl. 79. -/
inductive Control where
  /-- st. 1: the inspection service looks through the books -/
  | inspection
  /-- st. 2: the Fund controls regular payment -/
  | fund
  deriving DecidableEq

structure Obstruction where
  legalPerson : Bool
  /-- pays contributions for its workers (čl. 77 a) -/
  employer : Bool
  control : Control
  /-- the person made the control impossible -/
  prevented : Bool
  /-- especially mitigating circumstances (Zakon o prekršajima čl. 12 st. 3) -/
  mitigated : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24", article := article }

def Punishable (s : Obstruction) : Prop := s.prevented = true ∧ s.mitigated = false

/-- Čl. 88 point 3: a legal or natural person who prevents the inspection of čl. 79 st. 1. The conduct is the fine in
KM. -/
def heavier : Norm Obstruction Nat where
  source := src "čl. 88 tač. 3"
  scope := fun s => Punishable s ∧ s.control = .inspection
  deontic := .duty fun _ c => 2000 ≤ c ∧ c ≤ 5000

/-- Čl. 90 point 2, 'lice' read as an individual: who prevents a control of čl. 79. -/
def lighter : Norm Obstruction Nat where
  source := src "čl. 90 tač. 2"
  scope := fun s => Punishable s ∧ s.legalPerson = false
  deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 1000

/-- A craftsman with workers who keeps the inspector from the books. -/
def witness : Obstruction :=
  { legalPerson := false, employer := true, control := .inspection, prevented := true, mitigated := false }

/-- A company that does the same. -/
def company : Obstruction := { witness with legalPerson := true }

/-- An individual who prevents the control of the Fund. -/
def fundCase : Obstruction := { witness with control := .fund }

/-- A craftsman with workers does not let the inspection service look through the books. As a 'pravno/fizičko lice' they
are fined at least 2.000 KM, as a 'lice' at most 1.000 KM. On reading 1 the conditions cross and nothing orders the two. -/
theorem conflict : GenuineConflict heavier lighter := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [heavier, Punishable, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [lighter, Punishable, witness])
  · rintro c ⟨⟨h1, _⟩, ⟨_, h2⟩⟩
    omega
  · exact not_moreSpecific_of (t := company) (by simp [heavier, Punishable, company, witness])
      (by simp [lighter, company, witness])
  · exact not_moreSpecific_of (t := fundCase) (by simp [lighter, Punishable, fundCase, witness])
      (by simp [heavier, fundCase, witness])

/-- Reading 2: 'lice' is anyone. -/
def lighterAnyone : Norm Obstruction Nat := { lighter with scope := Punishable }

/-- Control: compared with the whole of čl. 79, čl. 88 is then the special rule and prevails. -/
theorem settled_if_anyone : Settled heavier lighterAnyone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, fundCase, by simp [lighterAnyone, Punishable, fundCase, witness],
      by simp [heavier, fundCase, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_if_anyone : ¬ GenuineConflict heavier lighterAnyone :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_anyone) h

/-- Reading 2 with only the inspection of st. 1 compared. -/
def lighterAnyoneInspection : Norm Obstruction Nat :=
  { lighter with scope := fun s => Punishable s ∧ s.control = .inspection }

/-- Control: then the conditions are equal and the conflict is genuine. -/
theorem conflict_if_anyone_paragraph_alone : GenuineConflict heavier lighterAnyoneInspection := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [heavier, Punishable, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [lighterAnyoneInspection, Punishable, witness])
  · rintro c ⟨⟨h1, _⟩, ⟨_, h2⟩⟩
    omega

/-- Reading 3: čl. 88 for employers, čl. 90 for whoever pays only for themselves. -/
def heavierEmployer : Norm Obstruction Nat :=
  { heavier with scope := fun s => Punishable s ∧ s.control = .inspection ∧ s.employer = true }

def lighterSelf : Norm Obstruction Nat :=
  { lighter with scope := fun s => Punishable s ∧ s.legalPerson = false ∧ s.employer = false }

/-- Control: then no one falls under both. -/
theorem no_collision_if_divided (s : Obstruction) : ¬ Collide heavierEmployer lighterSelf s := by
  rintro ⟨⟨⟨_, _, h1⟩, _⟩, ⟨⟨_, _, h2⟩, _⟩, _⟩
  rw [h1] at h2; cases h2

end BihLaw.Findings.Bih0165CrossCheck
