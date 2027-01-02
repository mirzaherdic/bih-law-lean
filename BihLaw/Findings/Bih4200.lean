import BihLaw.Defeasible

/-!
# BIH-4200: no complaint of a tenant of temporarily confiscated real estate (RS rulebook 91/20 čl. 78 st. 3) and the lessor's liability for defects

Formalized in MH-3676. Result: no collision (`not_genuine`, `not_genuine_general`).

* **The rulebook** (Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom, 91/20), čl. 78 st. 3: 'Привремено одузета непокретна имовина даје се у закуп у виђеном стању, што искључује све
  накнадне рекламације и приговоре закупца о питању квалитета и евентуалних недостатака предмета давања у закуп.'
* **The lease chapter of the law on obligations** (ZOO), čl. 573 st. 1, 574 st. 1, 576 st. 2: the lessor answers for defects, and a contract clause that excludes this is void for a defect the lessor knew and
  deliberately kept silent about, or one that prevents the use.
* **Čl. 568, in the same chapter**: 'Odredbe ove glave neće se primenjivati na zakupe uređene posebnim propisima.' The lease of temporarily confiscated real estate is regulated by the confiscation law (65/18) čl. 52
  (with whom, on what terms, notice, eviction, what happens to the rent) and by chapter XI of the rulebook. So čl. 573 and 576 do not reach it.
* **The general rule**, čl. 121: who contracts for consideration answers for defects of their performance (st. 1), and the rules on the seller's liability, čl. 486 st. 2 on void exclusions among them, apply
  'ako za određeni slučaj nije što drugo propisano' (st. 3). For this case the rulebook prescribes something else. Without čl. 486 st. 2, čl. 121 st. 1 can be excluded by contract (čl. 20, 486 st. 1), as the
  Agency's terms do (rulebook čl. 81 st. 1 tač. 10, čl. 94 st. 10: 'у виђеном стању').

**The inference** (`Reservation`): 'propisi' and 'propisano' take in a bylaw. ZOO writes 'zakon' where it means a law (čl. 20, 23: 'ovim zakonom', 'drugim saveznim zakonima'). If only what a *law* says about
defects counted, both clauses would leave the liability standing, and the collision would be genuine (`conflict_if_only_laws_count`, `conflict_general_if_only_laws_count`).
-/

namespace BihLaw.Findings.Bih4200

/-- A lease of a thing that turns out to have a defect. -/
structure Lease where
  /-- The Agency lets temporarily confiscated real estate (law 65/18 čl. 52; rulebook čl. 76 to 94). -/
  agencyLease : Bool
  /-- The defect interferes with the agreed or ordinary use (čl. 573 st. 1). -/
  interferes : Bool
  /-- The defect is of minor importance (čl. 573 st. 2). -/
  minor : Bool
  /-- The tenant knew the defect at the conclusion, or could not have failed to know it (čl. 574 st. 1). -/
  knownToTenant : Bool
  /-- The defect makes the use impossible (čl. 576 st. 2). -/
  preventsUse : Bool
  /-- The lessor knew the defect and deliberately did not tell the tenant (čl. 576 st. 2; for čl. 486 st. 2: knew and did not tell). -/
  concealed : Bool
  /-- The contract excludes the liability. -/
  excluded : Bool

/-- Whether the lessor answers for the defect when the tenant complains (`true`) or turns the complaint away. -/
abbrev Answers := Bool

/-- What counts as a special regulation (čl. 568) and as something else 'propisano' (čl. 121 st. 3). -/
inductive Reservation where
  /-- every regulation, a bylaw too (taken) -/
  | anyRegulation
  /-- only what a law says about defects; law 65/18 says nothing about them -/
  | onlyLawOnDefects
  deriving Repr, DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04", article }

/-- Čl. 568 and čl. 121 st. 3 (quoted above): the lease is regulated by special regulations, which for defects say something else. -/
def reserved (r : Reservation) (article : String) : Exception Lease :=
  { source := zoo article, holds := fun s => r = .anyRegulation ∧ s.agencyLease = true }

/-- Čl. 573 st. 1: 'Zakupodavac odgovara zakupcu za sve nedostatke zakupljene stvari koji smetaju njenoj ugovorenoj ili redovnoj upotrebi, bez obzira na to da li je znao za njih ili ne'.

Conditions encoded: the defect interferes with the use; not minor (st. 2); not known to the tenant (čl. 574 st. 1; st. 2, a defect missed by gross negligence, is left out and the witness does not touch it); the
liability is not validly excluded (čl. 576 st. 1, 2). Exception: čl. 568. -/
def lessorAnswers (r : Reservation) : Norm Lease Answers :=
  { source := zoo "čl. 573 st. 1, čl. 576 st. 2"
    scope := fun s => s.interferes = true ∧ s.minor = false ∧ s.knownToTenant = false ∧
      (s.excluded = true → s.preventsUse = true ∨ s.concealed = true)
    exceptions := [reserved r "čl. 568"]
    deontic := .duty fun _ c => c = true }

/-- Čl. 121 st. 1, 3: 'Kod ugovora sa naknadom svaki ugovarač odgovara za materijalne nedostatke svog ispunjenja', with čl. 486 st. 2 on the exclusion for a defect the other side knew and did not mention.
Exception: the last words of čl. 121 st. 3. -/
def generalLiability (r : Reservation) : Norm Lease Answers :=
  { source := zoo "čl. 121 st. 1, 3, čl. 486 st. 2"
    scope := fun s => s.interferes = true ∧ s.minor = false ∧ s.knownToTenant = false ∧ (s.excluded = true → s.concealed = true)
    exceptions := [reserved r "čl. 121 st. 3"]
    deontic := .duty fun _ c => c = true }

/-- Rulebook čl. 78 st. 3 (quoted above). Condition: temporarily confiscated real estate let by the Agency. 'Све' and 'евентуалних' leave no defect out. -/
def noComplaint : Norm Lease Answers :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 78 st. 3" }
    scope := fun s => s.agencyLease = true
    deontic := .duty fun _ c => c = false }

/-- Every lease the rulebook governs is one čl. 568 leaves out of the lease chapter, so the two norms never meet. -/
theorem not_genuine : ¬ GenuineConflict (lessorAnswers .anyRegulation) noComplaint := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (.inl ⟨reserved .anyRegulation "čl. 568", List.mem_singleton.mpr rfl, rfl, hg.1.2.1.1⟩) hg

/-- The same for the general rule of čl. 121. -/
theorem not_genuine_general : ¬ GenuineConflict (generalLiability .anyRegulation) noComplaint := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (.inl ⟨reserved .anyRegulation "čl. 121 st. 3", List.mem_singleton.mpr rfl, rfl, hg.1.2.1.1⟩) hg

/-- The Agency lets a business space whose installations have a hidden defect that makes it unusable; the Agency knew and said nothing. -/
def witness : Lease :=
  { agencyLease := true, interferes := true, minor := false, knownToTenant := false, preventsUse := true, concealed := true, excluded := true }

theorem not_reserved (article : String) :
    ∀ e ∈ [reserved .onlyLawOnDefects article], ¬ e.holds witness := by
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  exact Reservation.noConfusion hh.1

/-- Control: if only a law's own rule on defects counted under čl. 568, the lease chapter would reach the witness and collide with the rulebook; the ranks differ, so nothing would settle it. -/
theorem conflict_if_only_laws_count : GenuineConflict (lessorAnswers .onlyLawOnDefects) noComplaint :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, fun _ => .inl rfl⟩, not_reserved _⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- Control: the same for čl. 121 st. 3. -/
theorem conflict_general_if_only_laws_count : GenuineConflict (generalLiability .onlyLawOnDefects) noComplaint :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, fun _ => rfl⟩, not_reserved _⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- The lease chapter keeps its cases: an ordinary lease with the same defect. -/
theorem keeps_cases : (lessorAnswers .anyRegulation).applies { witness with agencyLease := false } := by
  refine ⟨⟨rfl, rfl, rfl, fun _ => .inl rfl⟩, ?_⟩
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  exact Bool.noConfusion hh.2

end BihLaw.Findings.Bih4200
