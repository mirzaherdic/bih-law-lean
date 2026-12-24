import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1598 (rejected): the craft that ends when the transfer after retirement is not requested in time (FBiH Zakon o obrtu i srodnim djelatnostima čl. 33) vs a pensioner may perform a craft (čl. 7 st. 3)

Formalized in MH-1166. The act: Službene novine Federacije BiH 75/21, no amendment.

* Čl. 33: 'Ako lica koja vrše prenos obrta uslijed smrti, gubitka poslovne sposobnosti ili ostvarivanja prava na penziju obrtnika u
  propisanom roku ne podnesu zahtjev za prenos obrta, gube pravo na prenos i nastavak vođenja obrta, a obrt prestaje po sili zakona.'
* Čl. 7 st. 3: 'Fizičko lice koje ispunjava opšte uslove i koje je ostvarilo pravo na penziju, može obavljati obrt kao dopunsko zanimanje,
  u kojem slučaju se ne primjenjuje vremensko ograničenje iz stava (2) ovog člana.'

**Why the finding is rejected.** The two articles speak of different things.

* Čl. 7 st. 3 says **who** may perform a craft and in which kind of occupation. Čl. 5 st. 1, on which it builds ('opšti uslovi'), gives that
  right to a natural person 'u skladu sa odredbama ovog zakona'. Those provisions ask for an approval: a craft is founded on a request (čl. 11
  st. 1) and a decision (čl. 12 st. 1), a craftsman may perform only the crafts the decision covers (čl. 18 st. 1), and performing one without
  a decision is an offence (čl. 80 st. 1). Čl. 7 st. 3 does not say that a given approval goes on.
* Čl. 33 ends **that craft**, the one whose transfer was not requested. It does not bar the person: the general conditions (čl. 5) ask for
  citizenship, legal capacity and no ban, and an ended craft is no obstacle. The pensioner may ask for a new approval at once; it is due in
  seven days (čl. 12 st. 1).

So whatever čl. 7 st. 3 allows, čl. 33 leaves lawful (`not_genuine`), and the pensioner has a way to use the right (`right_kept`). The reading
not taken, čl. 7 st. 3 as a right to go on under the old approval, would be a genuine conflict (`genuine_if_old_approval_protected`).

**'Lica koja vrše prenos'** are those of čl. 31 st. 1–2 'koja žele prenijeti obrt na sebe' (čl. 32 st. 1). Where nobody wants the transfer,
čl. 33 does not govern (`free_without_transferee`): a craftsman who retires and goes on alone keeps the craft, and čl. 37 names no retirement
among the grounds for its end. The model gives čl. 33 its widest effect otherwise: the end of the craft binds the retired craftsman too.
-/

namespace BihLaw.Findings.Bih1598

/-- A craftsman who became entitled to a pension. -/
structure Retirement where
  /-- The 'opšti uslovi' of čl. 5. -/
  generalConditions : Bool
  /-- The decision on the pension is final (čl. 32 st. 1). -/
  pensioner : Bool
  /-- A person of čl. 31 st. 1–2 wants to take the craft over. -/
  transfereeWants : Bool
  /-- That person filed the request within 30 days (čl. 32 st. 1). -/
  requestInTime : Bool
  deriving Repr

/-- How the pensioner performs a craft after the time limit. -/
inductive Conduct where
  /-- under the approval of the craft they had -/
  | underOldApproval
  /-- under a new approval (čl. 11, 12) -/
  | underNewApproval
  | withoutApproval
  | notAtAll
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article }

/-- The conditions of čl. 33 with čl. 32 st. 1 in the case of a pension. -/
def EndedByLaw (s : Retirement) : Prop :=
  s.pensioner = true ∧ s.transfereeWants = true ∧ s.requestInTime = false

/-- Čl. 33 (quoted above). Compliant: nobody goes on with the ended craft. -/
def craftEnds : Norm Retirement Conduct :=
  { source := source "čl. 33"
    enacted := 20210930
    scope := EndedByLaw
    deontic := .duty fun _ c => c ≠ .underOldApproval }

/-- Čl. 7 st. 3 (quoted above) with čl. 5 st. 1 'u skladu sa odredbama ovog zakona' and čl. 18 st. 1. Allowed: a craft under an approval in
force, the old one only where the craft has not ended. -/
def pensionerMay : Norm Retirement Conduct :=
  { source := source "čl. 7 st. 3"
    enacted := 20210930
    scope := fun s => s.generalConditions = true ∧ s.pensioner = true
    deontic := .permission fun s c => c = .underNewApproval ∨ (c = .underOldApproval ∧ ¬ EndedByLaw s) }

/-- The rejection of BIH-1598: the articles collide in no situation. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt pensionerMay craftEnds s := by
  intro s h
  obtain ⟨_, hd, c, hp, hn⟩ := h.1
  apply hn
  intro hc
  rcases hp with h1 | h2
  · rw [hc] at h1
    exact Conduct.noConfusion h1
  · exact h2.2 hd.1

/-- The case of the candidate: a hairdresser retires, their child means to take the craft over and files no request in time. -/
def hairdresser : Retirement :=
  { generalConditions := true, pensioner := true, transfereeWants := true, requestInTime := false }

/-- Both articles govern the case, and a craft under a new approval is allowed by the one and lawful under the other. -/
theorem right_kept :
    pensionerMay.applies hairdresser ∧ craftEnds.applies hairdresser ∧
      (Conduct.underNewApproval = .underNewApproval ∨
        (Conduct.underNewApproval = .underOldApproval ∧ ¬ EndedByLaw hairdresser)) ∧
      Conduct.underNewApproval ≠ .underOldApproval :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Or.inl rfl, by decide⟩

/-- Where nobody wants the transfer, čl. 33 does not govern. -/
theorem free_without_transferee (s : Retirement) (h : s.transfereeWants = false) : ¬ craftEnds.applies s := by
  intro ha
  have ht : s.transfereeWants = true := ha.1.2.1
  rw [h] at ht
  exact Bool.false_ne_true ht

/-- The reading not taken: čl. 7 st. 3 lets the pensioner go on under the approval they had. -/
def oldApprovalProtected : Norm Retirement Conduct :=
  { pensionerMay with deontic := .permission fun _ c => c = .underNewApproval ∨ c = .underOldApproval }

/-- On that reading the conflict is genuine: one act, conditions that cross, no clause on priority. -/
theorem genuine_if_old_approval_protected : GenuineConflict oldApprovalProtected craftEnds :=
  ⟨hairdresser,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .underOldApproval, Or.inr rfl, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { hairdresser with requestInTime := true }) ⟨rfl, rfl⟩
        (fun h => Bool.false_ne_true h.2.2.symm))
      (not_moreSpecific_of (t := { hairdresser with generalConditions := false }) ⟨rfl, rfl, rfl⟩
        (fun h => Bool.false_ne_true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1598
