import BihLaw.Defeasible

/-!
# BIH-2060 (rejected): subspecialisation of radiologists in 'Interventna radiologija', 26 months (FBiH Pravilnik o specijalizacijama Prilog 2, 75/20), and in 'Intervencijska neuroradiologija', 24 months (Prilog 2, 53/26)

* Prilog 2, row of 75/20: 'INTERVENTNA RADIOLOGIJA | Uvjeti za subspecijalizaciju Završena specijalizacija: - neurohirurgija ili - dijagnostička (klinička)
  radiologija | Naziv … Subspecijalist - endovaskularne neurohirurgije (spec.neurohirurgije) ili - interventne neuroradiologije (spec.radiologije) |
  Trajanje subspecijalizacije 26 mjeseci'.
* Prilog 2, row of 53/26 (in force 23. 7. 2026): 'INTERVENCIJSKA NEURORADIOLOGIJA | … Trajanje specijalizacije: 2 godine (24 mjeseca) | Uvjeti …
  Klinička radiologija … | Zvanje … Subspecijalist intervencijske neuroradiologije.'
* 53/26 adds this row in a group 'SUBSPECIJALIZACIJE KLINIČKE RADIOLOGIJE', with another one named 'INTERVENCIJSKA RADIOLOGIJA' (24 months), and
  neither changes nor repeals the row of 75/20.
* Čl. 2 st. 5: the plan and programme of the subspecialisations 'kao i njihovo trajanje' are in Prilog 2. Čl. 10 st. 2 ('iz određene grane') and čl. 25 st. 1
  ('utvrđenog za tu vrstu specijalizacije, odnosno subspecijalizacije') attach approval and programme to a named branch.

Formalized in MH-1487.

**Is the pair settled by the later rule?** 53/26 is later and does not repeal. As parts of one annex the rows are not ordered by lex posterior. The question need not be
answered, because the rows do not meet.

**No collision.** Each row fixes the duration of its own branch. The minister approves a subspecialisation in a named branch; a radiologist approved for
'Interventna radiologija' trains 26 months under that programme, one approved for 'Intervencijska neuroradiologija' 24 under the other. No approval falls
under both rows (`no_common_case`). That the two titles for radiologists mean the same in two language versions shows a duplicate offer, not two durations for one
training. The rulebook knows such pairs: branches that are both a specialisation and a subspecialisation.

**What the rejection rests on.** Were the two rows one branch, a radiologist would owe 24 and 26 months, and with the limb for radiologists compared alone
nothing would settle it (`genuine_if_one_branch`). The programmes, which would show how far the contents agree, are not in the corpus; that could show how useless the
duplicate is, not that one approval is governed by both.
-/

namespace BihLaw.Findings.Bih2060

open BihLaw

inductive Specialist where
  | neurosurgeon
  | radiologist
  deriving DecidableEq, Repr

/-- The branch named in the approval. -/
inductive Branch where
  /-- row of 75/20 -/
  | interventnaRadiologija
  /-- row of 53/26 -/
  | intervencijskaNeuroradiologija
  deriving DecidableEq, Repr

structure Approval where
  specialist : Specialist
  branch : Branch
  deriving Repr

def src : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article := "Prilog 2" }

/-- Row of 75/20. Conditions: that branch; a specialist of neurosurgery or radiology. The conduct is the length of the training in months. -/
def row75 : Norm Approval Nat :=
  { source := src
    enacted := 20201027
    scope := fun a => a.branch = .interventnaRadiologija ∧ (a.specialist = .neurosurgeon ∨ a.specialist = .radiologist)
    deontic := .duty fun _ months => months = 26 }

/-- Row of 53/26. Conditions: that branch; a specialist of clinical radiology. -/
def row53 : Norm Approval Nat :=
  { source := src
    enacted := 20260723
    scope := fun a => a.branch = .intervencijskaNeuroradiologija ∧ a.specialist = .radiologist
    deontic := .duty fun _ months => months = 24 }

theorem no_common_case (a : Approval) : ¬ (row75.applies a ∧ row53.applies a) :=
  fun ⟨h, k⟩ => Branch.noConfusion (h.1.1.symm.trans k.1.1)

/-- **BIH-2060 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict row75 row53 :=
  fun ⟨a, h⟩ => no_common_case a ⟨h.1.1, h.1.2.1⟩

/-- The two rows as one branch, for radiologists. -/
def merged75 : Norm Approval Nat := { row75 with scope := fun a => a.specialist = .radiologist }

def merged53 : Norm Approval Nat := { row53 with scope := fun a => a.specialist = .radiologist }

/-- The other reading: one branch with two durations, in one act and with equal conditions. -/
theorem genuine_if_one_branch : GenuineConflict merged75 merged53 :=
  ⟨⟨.radiologist, .intervencijskaNeuroradiologija⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun m h => by have h1 : m = 26 := h.1; have h2 : m = 24 := h.2; omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2060
