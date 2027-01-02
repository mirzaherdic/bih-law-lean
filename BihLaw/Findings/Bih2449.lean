import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2449: transfer of a BPK police officer who is a union representative, without consent: forbidden (KU čl. 63 tač. b) vs allowed for the needs of the service (ZPS čl. 70 st. 1 tač. c)

Formalized in MH-2275.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more (čl. 71, 73), čl. 63:
'Za vrijeme obavljanja sindikalne funkcije i aktivnosti u Ministarstvu i Upravi policije, bez saglasnosti sindikata čije je član, sindikalnom povjereniku ne može se: … b) izvršiti
premještaj na druge poslove bez njegove saglasnosti …'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"), 
* čl. 70 st. 1: 'Policijski službenik, po potrebi službe, može biti interno premješten na drugo radno mjesto istog čina u Upravi policije, bez internog oglasa: a) na lični zahtjev,
  b) na prijedlog policijskog komesara uz saglasnost policijskog službenika i c) na prijedlog policijskog komesara bez saglasnosti policijskog službenika.'
* čl. 70 st. 3: the transfer 'zasniva se na raspoloživosti upražnjenih radnih mjesta i ocjeni policijskog komesara o potrebi da se popuni upražnjeno radno mjesto, odnosno izvrši zamjena
  policijskih službenika'.
* čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih odnosa primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom.'

The reading the proof rests on: čl. 70 covers officers who hold a union office, so čl. 108 does not let the agreement in. An inference; the other reading is `no_collision_if_law_silent`.
* For it: čl. 70 speaks of every 'policijski službenik' and says in words 'bez saglasnosti'; where the law wants consent it says so (čl. 71 st. 1, 73 st. 2, 74 st. 2, 75 st. 3), and where it
  wants the union heard it says that too (čl. 75 st. 2). Silence on a group within the rule is not silence on the matter.
* Against it: the law does not mention union representatives, and their protection may be a matter of its own, which labour laws regulate apart (FBiH Zakon o radu čl. 103).

Readings.
* KU čl. 63 tač. b has two consents, the union's and the officer's. Whether one is enough is not clear. The norm is written in its narrowest form (forbidden only when both are missing);
  the stricter one collides too (`conflict_if_both_consents`).
* The need of the service is the commissioner's assessment ('ocjena policijskog komesara', čl. 70 st. 3): the field says that it was made.
* KU čl. 7 st. 1: matters of transfer 'ostvarit će se u skladu sa propisima koji regulišu ova pitanja, kolektivnim ugovorom i drugim pravnim aktima'. It names the agreement beside the
  laws, so it does not put čl. 63 aside. Read as sending transfers to the law alone, nothing collides (`not_genuine_if_reference`).
* FBiH Zakon o radu čl. 103 st. 1 tač. b asks for the consent of the federal ministry only where the transfer puts the representative in a worse position. In the witness it does not.

Modelling choices.
* Situation: who the officer is, the post, the need, the two consents. Conduct: whether the officer is transferred.

Priority (`docs/method/conflicts--pay-and-collective-agreements.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108 names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the case out of the agreement,
  nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act and settles nothing against a law.
-/

namespace BihLaw.Findings.Bih2449

open BihLaw

/-- A police officer whom the commissioner wants at another post. -/
structure Case where
  /-- 'sindikalni povjerenik', 'za vrijeme obavljanja sindikalne funkcije' -/
  unionRepresentative : Bool
  /-- 'na druge poslove': the work of the new post is other work -/
  otherWork : Bool
  /-- 'na drugo radno mjesto istog čina u Upravi policije' -/
  sameRank : Bool
  /-- a vacant post to fill or officers to exchange (ZPS čl. 70 st. 3) -/
  vacancyOrExchange : Bool
  /-- 'po potrebi službe', as the commissioner has assessed it -/
  serviceNeed : Bool
  officerConsents : Bool
  unionConsents : Bool
  deriving DecidableEq, Repr

/-- What the police commissioner does. -/
structure Act where
  transfers : Bool
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 63 tač. b (quoted above).

Conditions: the officer is a union representative in office; other work. Compliant: no transfer when both the union and the officer refuse. -/
def agreement : Norm Case Act :=
  { source := kuSource "čl. 63 tač. b"
    enacted := 20260204
    scope := fun s => s.unionRepresentative = true ∧ s.otherWork = true
    deontic := .duty fun s a => a.transfers = true → s.unionConsents = true ∨ s.officerConsents = true }

/-- ZPS čl. 70 st. 1 tač. c with st. 3 (quoted above).

Conditions: the need of the service; a post of the same rank in the Police Administration; a vacancy or an exchange. Allowed: the transfer, also without the officer's consent. -/
def law : Norm Case Act :=
  { source := zpsSource "čl. 70 st. 1 tač. c"
    enacted := 20191113
    scope := fun s => s.serviceNeed = true ∧ s.sameRank = true ∧ s.vacancyOrExchange = true
    deontic := .permission fun _ a => a.transfers = true }

/-- A union representative is needed at a vacant post of the same rank with other work; the officer and the union refuse. -/
def witness : Case :=
  { unionRepresentative := true, otherWork := true, sameRank := true, vacancyOrExchange := true, serviceNeed := true, officerConsents := false, unionConsents := false }

/-- A union representative is needed at a vacant post of the same rank with other work and refuses, as does the union: the law lets the commissioner make the transfer, the agreement
forbids it. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict law agreement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true⟩, rfl, fun h => (h rfl).elim Bool.noConfusion Bool.noConfusion⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- KU čl. 63 tač. b read as asking for both consents. -/
def agreementBoth : Norm Case Act :=
  { agreement with deontic := .duty fun s a => a.transfers = true → s.unionConsents = true ∧ s.officerConsents = true }

/-- The conflict does not depend on whether one consent is enough. -/
theorem conflict_if_both_consents : GenuineConflict law agreementBoth :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl).1⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with both consents nothing collides, on either reading. -/
theorem no_collision_with_consents (s : Case) (h₁ : s.unionConsents = true) (h₂ : s.officerConsents = true) :
    ¬ Collide law agreement s ∧ ¬ Collide law agreementBoth s :=
  ⟨fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h₁, fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h₁, h₂⟩⟩

/-- Control: a transfer to a post with the same work is not 'premještaj na druge poslove'. -/
theorem no_collision_same_work (s : Case) (h : s.otherWork = false) : ¬ Collide law agreement s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- Control, the other reading of ZPS čl. 70: it says nothing on union representatives. -/
def lawSilent : Norm Case Act :=
  { law with scope := fun s => s.serviceNeed = true ∧ s.sameRank = true ∧ s.vacancyOrExchange = true ∧ s.unionRepresentative = false }

theorem no_collision_if_law_silent (s : Case) : ¬ Collide lawSilent agreement s :=
  fun hc => Bool.noConfusion (hc.1.1.2.2.2.symm.trans hc.2.1.1.1)

/-- Control, KU čl. 7 st. 1 read as sending every transfer to the law alone. -/
def agreementReference : Norm Case Act :=
  { agreement with exceptions := [{ source := kuSource "čl. 7 st. 1", holds := fun _ => True }] }

theorem not_genuine_if_reference : ¬ GenuineConflict agreementReference law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Case Act :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2449
