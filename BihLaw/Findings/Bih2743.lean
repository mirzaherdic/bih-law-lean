import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2743 (rejected): a water permit unused for two years with a good reason: čl. 118 st. 1 tač. 3 gives no right to keep it against čl. 137 tač. 5

Decided in MH-1975. FBiH Zakon o vodama, Službene novine Federacije BiH 70/06 (no amendment found).

**The text.**
* čl. 118 st. 1: 'Vodna dozvola prestaje važiti: … 3. nekorištenjem prava iz vodne dozvole bez opravdanih razloga duže od dvije godine.' St. 2: the body that issued it
  'donosi' the 'rješenje o utvrđivanju prestanka prava'.
* čl. 135 st. 1: 'Pravnom licu može se trajno ili privremeno oduzeti vodni akt.' čl. 137: 'Vodni akt oduzima se trajno, ako: … 5. aktivnost se ne vrši u periodu od dvije uzastopne
  godine'. čl. 107 st. 1: a water permit is a water act.

**Why it is no finding.** Čl. 118 says when a permit ends by itself. It does not say that it lasts in every other case, and the act shows that it does not: čl. 129 st. 3 (the user does not
answer in the review), čl. 131 st. 4 and čl. 137 tač. 1 to 4 and 6 end a permit on grounds that čl. 118 does not name. So with a good reason čl. 118 is silent and čl. 137 alone governs
(`not_genuine`). This is an inference from the act's words, no clause.

**'Bez opravdanih razloga' keeps an effect.** Čl. 135 lets a water act be taken away only from a legal person; permits are also given to natural persons (čl. 107 st. 1, čl. 108 tač. 1,
čl. 170 st. 2). A natural person with a good reason keeps the permit (`reason_counts_for_natural_person`).

**The reading not taken** (control): čl. 118 a contrario as a right to keep the permit. It collides with čl. 137 (`collide_a_contrario`). Compared among legal persons it is the narrower rule
and prevails (`settled_a_contrario_legal_persons`); only with natural persons counted in do the conditions cross and is the conflict genuine (`conflict_a_contrario`).
-/

namespace BihLaw.Findings.Bih2743

open BihLaw

structure Case where
  /-- The holder is a legal person (čl. 135 st. 1). -/
  legalPerson : Bool
  /-- The act is a water permit; otherwise one of the two consents (čl. 107 st. 1). -/
  permit : Bool
  /-- Days without any use, in one stretch. -/
  unusedDays : Nat
  /-- 'opravdani razlozi'. The result does not depend on how it is determined: the theorems hold for each value. -/
  goodReason : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | endPermit
  | leaveInForce
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama",
    gazette := "Službene novine Federacije BiH 70/06", article }

/-- Two years, in days. -/
def twoYears : Nat := 730

/-- čl. 118 st. 1 tač. 3 with st. 2 (quoted above), as written: the body declares the end of the permit. -/
def endsUnused : Norm Case Conduct :=
  { source := src "čl. 118 st. 1 tač. 3, st. 2"
    scope := fun s => s.permit = true ∧ twoYears < s.unusedDays ∧ s.goodReason = false
    deontic := .duty fun _ c => c = .endPermit }

/-- čl. 137 tač. 5 with čl. 135 st. 1 (quoted above): any water act of a legal person. -/
def withdrawn : Norm Case Conduct :=
  { source := src "čl. 137 tač. 5, čl. 135 st. 1"
    scope := fun s => s.legalPerson = true ∧ twoYears ≤ s.unusedDays
    deontic := .duty fun _ c => c = .endPermit }

/-- As written both end the permit wherever both apply. -/
theorem not_genuine : ¬ GenuineConflict endsUnused withdrawn :=
  fun ⟨_, h, _⟩ => h.2.2 .endPermit ⟨rfl, rfl⟩

/-- A company's small hydropower plant stands still for 26 months after a flood. -/
def witness : Case := { legalPerson := true, permit := true, unusedDays := 790, goodReason := true }

/-- In the case of the finding čl. 118 does not apply and čl. 137 does. -/
theorem only_withdrawal_governs : ¬ endsUnused.applies witness ∧ withdrawn.applies witness :=
  ⟨fun h => Bool.noConfusion h.1.2.2, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩⟩

/-- A natural person with a good reason loses the permit under neither article; without one, under čl. 118. -/
theorem reason_counts_for_natural_person (s : Case) (hn : s.legalPerson = false) :
    ¬ withdrawn.applies s ∧ (s.goodReason = true → ¬ endsUnused.applies s) :=
  ⟨fun h => Bool.noConfusion (hn.symm.trans h.1.1), fun hg h => Bool.noConfusion (hg.symm.trans h.1.2.2)⟩

/-! ## Controls: the reading not taken -/

/-- čl. 118 st. 1 tač. 3 a contrario: unused for more than two years with a good reason, the permit may stay. -/
def mayKeep : Norm Case Conduct :=
  { source := src "čl. 118 st. 1 tač. 3 (a contrario)"
    scope := fun s => s.permit = true ∧ twoYears < s.unusedDays ∧ s.goodReason = true
    deontic := .permission fun _ c => c = .leaveInForce }

theorem collide_a_contrario : Collide mayKeep withdrawn witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, only_withdrawal_governs.2,
    .leaveInForce, rfl, fun h => Conduct.noConfusion h⟩

/-- The same right, compared for the holders čl. 137 can reach. -/
def mayKeepLegalPerson : Norm Case Conduct :=
  { mayKeep with scope := fun s => s.legalPerson = true ∧ s.permit = true ∧ twoYears < s.unusedDays ∧ s.goodReason = true }

/-- It is then the narrower rule and prevails for the holder. -/
theorem settled_a_contrario_legal_persons : Settled mayKeepLegalPerson withdrawn :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Nat.le_of_lt h.2.2.1⟩, { witness with goodReason := false }, ⟨rfl, by decide⟩,
      fun h => Bool.noConfusion h.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With natural persons counted in, the conditions cross and the conflict would be genuine. -/
theorem conflict_a_contrario : GenuineConflict mayKeep withdrawn :=
  ⟨witness, collide_a_contrario,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with legalPerson := false }) ⟨rfl, by decide, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with goodReason := false }) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2743
