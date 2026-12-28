import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2602, cross-check (MH-2750)

Second formalization, written without reading `BihLaw.Findings.Bih2602` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2750 and the texts in `corpus/fbih/`:
`zakon-o-ustanovama-socijalne-zastite-federacije-bosne-i-hercegovine/`, `porodicni-zakon-federacije-bosne-i-hercegovine/`
and `zakon-o-vanparnicnom-postupku/`.

**The texts.**

* Institutions law čl. 27 st. 3: "S ciljem obezbjeđenja dosljedne primjene stava (2) ovoga člana federalne ustanove
  socijalne zaštite dužne su obezbijediti pisani pristanak lica koje se upućuje na smještaj, odnosno njegovog zakonskog
  zastupnika ukoliko je kroz postupak sudskog odlučivanja utvrđeno da lice nije sposobno iskazati svoju volju, odnosno
  shvatiti posljedice svoje odluke." St. 2 excepts persons sent under the rules on children in criminal proceedings.
* Čl. 3 tač. g: "Zakonski zastupnik korisnika je roditelj djeteta, odnosno lice koje je … organ starateljstva … postavio
  za staratelja". Čl. 16 st. 2: users in Pazarić are persons with a disability up to 30 years of age, children too.
* Non-contentious procedure law čl. 29 st. 1: the court establishes "da li je punoljetna osoba zbog potupune ili
  djelomične nesposobnosti za rasuđivanje u stanju da se samo brine o svojim pravima i interesima". The family law
  čl. 192 st. 1 and 2 also speaks only of a "punoljetna osoba".
* Family law čl. 157: capacity comes with majority or an earlier marriage (st. 1), by court decision to a minor over 16
  who became a parent (st. 3, 4), and "Maloljetnik sa navršenih 14 godina stiče ograničenu poslovnu sposobnost" (st. 5).
  Čl. 137 st. 1: "Dužnost i pravo roditelja je zastupanje djeteta, osim ako je ovim Zakonom drukčije određeno."

**The defect.** Read word for word, the representative signs only after a court has found the person unable, and no
procedure gives such a finding for a child; a child of five has no capacity to consent. No consent then meets st. 3.

**Readings the result depends on.** Three controls show other readings on which the duty can be met:

* `possible_if_parents_represent`: the parents' consent under čl. 137 st. 1 is the child's own consent, and the
  condition on a court is for persons whose capacity a court can decide on. Čl. 86 st. 15 of the institutions law
  applies the family rules "shodno … ako ovim zakonom nije drugačije određeno"; whether čl. 27 st. 3 provides otherwise
  for a child is the question. Čl. 91 takes the consent of "njihovi zakonski zastupnici" with no word on a court.
* `possible_if_refusal_complies`: st. 3 is a condition of admission, so that an institution without a consent complies by
  not admitting. The words order the consent of whoever "se upućuje", and čl. 37 does not list a missing consent
  among the grounds of refusal.
* `possible_if_any_court_finding`: any court proceeding could make the finding, also on a child.
-/

namespace BihLaw.Findings.Bih2602CrossCheck

open BihLaw

/-- A person sent for placement. -/
structure Situation where
  /-- referred for placement in one of the five institutions of čl. 4 ("lice koje se upućuje na smještaj") -/
  referredToFederalInstitution : Bool
  /-- sent under the rules on children and minors in criminal proceedings (čl. 27 st. 2) -/
  juvenileCriminalReferral : Bool
  /-- completed years of age -/
  age : Nat
  /-- married before majority (family law čl. 157 st. 1) -/
  married : Bool
  /-- given capacity by the court as a parent over 16 (family law čl. 157 st. 3, 4) -/
  emancipatedParent : Bool

/-- Family law čl. 157 st. 2: "Punoljetnom postaje osoba koja je navršila 18 godina života." -/
def Adult (s : Situation) : Prop := 18 ≤ s.age

/-- The person has at least a limited capacity (family law čl. 157 st. 1, 3 and 5). Taken widely, in favour of the
duty: whether a limited capacity is enough to consent to a placement is left aside. -/
def SomeCapacity (s : Situation) : Prop :=
  14 ≤ s.age ∨ s.married = true ∨ s.emancipatedParent = true

/-- Who signs. -/
inductive Signer where
  | person
  | representative
  deriving DecidableEq

/-- What the institution does. -/
structure Conduct where
  admits : Bool
  /-- a written consent is obtained -/
  written : Bool
  signer : Signer
  /-- a court finding that the person cannot express a will or grasp the consequences has been obtained first -/
  courtFinding : Bool

def institutionsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 64/22", article }

/-- čl. 27 st. 3 complied with, word for word: a written consent, either of a person who has the capacity to give one,
or of the legal representative after a court finding, which the law makes available for adults only (non-contentious
procedure law čl. 29 st. 1). -/
def Compliant (s : Situation) (c : Conduct) : Prop :=
  c.written = true ∧
    ((c.signer = .person ∧ SomeCapacity s) ∨
      (c.signer = .representative ∧ c.courtFinding = true ∧ Adult s))

/-- čl. 27 st. 3 with another compliance condition, for the readings below. The exception is that of st. 2, for
whose application st. 3 is written. -/
def consentDuty (compliant : Situation → Conduct → Prop) : Norm Situation Conduct :=
  { source := institutionsLaw "čl. 27 st. 3"
    enacted := 20220820
    scope := fun s => s.referredToFederalInstitution = true
    exceptions := [{ source := institutionsLaw "čl. 27 st. 2",
                     holds := fun s => s.juvenileCriminalReferral = true }]
    deontic := .duty compliant }

/-- A child of five with an intellectual disability, brought to Pazarić by the parents. -/
def witness : Situation :=
  { referredToFederalInstitution := true, juvenileCriminalReferral := false, age := 5, married := false,
    emancipatedParent := false }

/-- For every referred child without any capacity (under 14, čl. 157), no written consent meets the words of
čl. 27 st. 3: the child's has no effect, and the parents' needs a finding that no procedure gives. -/
theorem impossible_without_capacity (s : Situation) (hr : s.referredToFederalInstitution = true)
    (hj : s.juvenileCriminalReferral = false) (hc : ¬ SomeCapacity s) :
    ImpossibleDutyAt (consentDuty Compliant) s := by
  refine ⟨⟨hr, ?_⟩, ?_⟩
  · intro e he
    simp only [consentDuty, List.mem_singleton] at he
    subst he
    simp [hj]
  · intro c h
    rcases h.2 with h | h
    · exact hc h.2
    · exact hc (Or.inl (Nat.le_trans (by decide) h.2.2))

/-- The child of five is referred to a federal institution, outside criminal proceedings, so čl. 27 st. 3 governs, and
no consent complies on the reading word for word. -/
theorem defect : ImpossibleDuty (consentDuty Compliant) :=
  ⟨witness, impossible_without_capacity witness rfl rfl (by simp [SomeCapacity, witness])⟩

/-- Control: for an adult the duty can be met. -/
theorem possible_for_adult (s : Situation) (h : Adult s) :
    Compliant s ⟨true, true, .person, false⟩ ∧ Compliant s ⟨true, true, .representative, true⟩ :=
  ⟨⟨rfl, Or.inl ⟨rfl, Or.inl (Nat.le_trans (by decide) h)⟩⟩, ⟨rfl, Or.inr ⟨rfl, rfl, h⟩⟩⟩

/-- Reading: the parents represent a child without capacity by law (family law čl. 137 st. 1, institutions law čl. 86
st. 15), and their consent is the child's. -/
def CompliantRepresented (s : Situation) (c : Conduct) : Prop :=
  Compliant s c ∨ (c.written = true ∧ c.signer = .representative ∧ ¬ SomeCapacity s)

theorem possible_if_parents_represent : ¬ ImpossibleDuty (consentDuty CompliantRepresented) :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    (Classical.em (SomeCapacity s)).elim
      (fun h => ⟨⟨true, true, .person, false⟩, Or.inl ⟨rfl, Or.inl ⟨rfl, h⟩⟩⟩)
      (fun h => ⟨⟨true, true, .representative, false⟩, Or.inr ⟨rfl, rfl, h⟩⟩)

/-- Reading: st. 3 is a condition of admission, met also by not admitting. -/
def CompliantOrRefuses (s : Situation) (c : Conduct) : Prop :=
  c.admits = false ∨ Compliant s c

theorem possible_if_refusal_complies : ¬ ImpossibleDuty (consentDuty CompliantOrRefuses) :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨false, false, .person, false⟩, Or.inl rfl⟩

/-- Reading: any court proceeding can make the finding, also on a child. -/
def CompliantAnyFinding (s : Situation) (c : Conduct) : Prop :=
  c.written = true ∧
    ((c.signer = .person ∧ SomeCapacity s) ∨ (c.signer = .representative ∧ c.courtFinding = true))

theorem possible_if_any_court_finding : ¬ ImpossibleDuty (consentDuty CompliantAnyFinding) :=
  not_impossibleDuty_of_meetable rfl fun _ _ =>
    ⟨⟨true, true, .representative, true⟩, rfl, Or.inr ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih2602CrossCheck
