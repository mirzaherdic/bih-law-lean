import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2602: written consent to the placement of a small child in a federal institution of social protection (FBiH 64/22 čl. 27 st. 3)

Proved in MH-2667 as an impossible duty on the literal reading; if the parent may sign for a child without a court's finding, the duty can be met (control).
The text does not decide between them.

Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine (Službene novine Federacije BiH 64/22):
* čl. 27 st. 3: 'S ciljem obezbjeđenja dosljedne primjene stava (2) ovoga člana federalne ustanove socijalne zaštite dužne su obezbijediti pisani pristanak lica
  koje se upućuje na smještaj, odnosno njegovog zakonskog zastupnika ukoliko je kroz postupak sudskog odlučivanja utvrđeno da lice nije sposobno iskazati
  svoju volju, odnosno shvatiti posljedice svoje odluke.'
* čl. 27 st. 2: the ban it serves, 's izuzetkom lica koja su upućena na smještaj u skladu s odredbama propisa o zaštiti i postupanju s djecom i
  maloljetnicima u krivičnom postupku'.
* čl. 3 tač. g: 'Zakonski zastupnik korisnika je roditelj djeteta, odnosno lice koje je … organ starateljstva … postavio za staratelja'.
* čl. 16 st. 2 tač. e: children are among the users in Pazarić; čl. 86 st. 15: family rules apply 'shodno … ako ovim zakonom nije drugačije određeno'.

What the legal order makes possible:
* Porodični zakon Federacije BiH čl. 157 st. 1, 5: 'Poslovna sposobnost stiče se punoljetstvom ili sklapanjem braka prije punoljetstva'; 'Maloljetnik sa
  navršenih 14 godina stiče ograničenu poslovnu sposobnost.' Below 14 there is none; čl. 137 st. 1: the parents represent the child.
* Zakon o vanparničnom postupku (FBiH) čl. 29: in the proceedings on legal capacity 'sud utvrđuje da li je punoljetna osoba zbog potupune ili djelomične
  nesposobnosti za rasuđivanje u stanju da se samo brine o svojim pravima i interesima'. They are for adults only; no proceedings that find a small child
  unable to express a will were found in the laws read.
-/

namespace BihLaw.Findings.Bih2602

open BihLaw

/-- A person who is being admitted to a federal institution of social protection. -/
structure Admission where
  age : Nat
  /-- sent under the law on juveniles in criminal proceedings (čl. 27 st. 2) -/
  sentUnderJuvenileLaw : Bool
  /-- can in fact express a will and grasp the consequences of the decision -/
  understands : Bool
  /-- has a parent or a guardian (čl. 3 tač. g) -/
  hasRepresentative : Bool
  deriving DecidableEq, Repr

inductive Signer where
  | person
  | representative
  deriving DecidableEq, Repr

/-- What the institution has in hand at admission: who signed, and whether a court has found the person unable (the institution may wait for it). -/
structure Consent where
  signer : Signer
  courtFinding : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- the representative signs only after a court's finding, as the words say -/
  | literal
  /-- the court's finding is asked only for those whose capacity the law presumes; for a child below 14 the parent signs under the family law -/
  | parentForSmallChild
  deriving DecidableEq, Repr

/-- Family law čl. 157 st. 1, 5: from 14 the law gives a person's own consent effect, if the person understands it. -/
def ownConsentValid (s : Admission) : Prop := 14 ≤ s.age ∧ s.understands = true

/-- Zakon o vanparničnom postupku čl. 29: only for an adult, and only one who is unable. -/
def courtCanFind (s : Admission) : Prop := 18 ≤ s.age ∧ s.understands = false

/-- What complying with čl. 27 st. 3 means, together with what the provisions above make possible. -/
def Complies (r : Reading) (s : Admission) (c : Consent) : Prop :=
  (c.courtFinding = true → courtCanFind s) ∧
  match c.signer with
  | .person => ownConsentValid s
  | .representative => s.hasRepresentative = true ∧ (c.courtFinding = true ∨ (r = .parentForSmallChild ∧ s.age < 14))

/-- Čl. 27 st. 3 (quoted above). Conditions encoded: a person being admitted to a federal institution (the situation type). Its exception: those sent under the
juvenile law (st. 2, which st. 3 serves). -/
def writtenConsent (r : Reading) : Norm Admission Consent :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 64/22", article := "čl. 27 st. 3" }
    enacted := 20220820
    scope := fun _ => True
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law,
                                 act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
                                 gazette := "Službene novine Federacije BiH 64/22", article := "čl. 27 st. 2" }
                     holds := fun s => s.sentUnderJuvenileLaw = true }]
    deontic := .duty (Complies r) }

/-- A child of five with an intellectual disability, placed in Pazarić by the parents. -/
def childOfFive : Admission := ⟨5, false, false, true⟩

theorem governs (r : Reading) : (writtenConsent r).applies childOfFive := by
  refine ⟨trivial, ?_⟩
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h
  | tail _ h' => cases h'

/-- The witness: the child's own signature has no effect below 14; the parent's counts only with a court's finding, and the proceedings that make such a finding
are for adults. No consent the institution can obtain meets čl. 27 st. 3 when it admits the child. -/
theorem defect : ImpossibleDuty (writtenConsent .literal) := by
  refine ⟨childOfFive, governs _, ?_⟩
  rintro ⟨signer, finding⟩ ⟨hf, h⟩
  cases signer with
  | person => exact absurd h.1 (by decide)
  | representative =>
    rcases h.2 with h' | ⟨h', _⟩
    · exact absurd (hf h').1 (by decide)
    · exact Reading.noConfusion h'

/-! ## Controls -/

/-- If the parent signs for a child below 14 without a court, the duty is met. -/
theorem met_if_parent_signs : Complies .parentForSmallChild childOfFive ⟨.representative, false⟩ :=
  ⟨fun h => Bool.noConfusion h, rfl, Or.inr ⟨rfl, by decide⟩⟩

/-- For adults with a guardian the literal rule works: either the person signs, or a court makes the finding and the guardian signs. -/
theorem met_for_adults (s : Admission) (ha : 18 ≤ s.age) (hr : s.hasRepresentative = true) : ∃ c, Complies .literal s c := by
  cases hu : s.understands with
  | true => exact ⟨⟨.person, false⟩, fun h => Bool.noConfusion h, by omega, hu⟩
  | false => exact ⟨⟨.representative, true⟩, fun _ => ⟨ha, hu⟩, hr, Or.inl rfl⟩

end BihLaw.Findings.Bih2602
