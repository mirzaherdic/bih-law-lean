import BihLaw.Defeasible

/-!
# BIH-3097 (rejected): the responsible person of a holder of archival material that is a legal person: 800–2.000 KM (Zakon o arhivskoj građi Bosansko-podrinjskog kantona Goražde čl. 42) vs 100–1.000 KM (čl. 43 st. 2)

Zakon o arhivskoj građi Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 11/03). Formalized in MH-2133.

* Čl. 42 st. 1: 'Novčanom kaznom od 1.400 KM do 2.000 KM kaznit će se za prekršaj odgovorno lice stvaraoca i imaoca registraturne i arhivske
  građe: 1. ako ne čuva …; 2. ako proda …; 3. ako bez odobrenja iznese …'; st. 2 the same words with 800 to 1.400 KM; st. 3 with 800 to 1.000 KM.
* Čl. 43 st. 1: 'Za radnje iz člana 42. ovog Zakona, kaznit će se za prekršaj pravno lice stvaralac i imalac registraturne i arhivske građe
  novčanom kaznom od 3.000 KM do 10.000 KM.' St. 2: 'Za radnje iz člana 42. ovog Zakona, kaznit će se i odgovorno lice u pravnom licu novčanom
  kaznom u iznosu od 100 do 1.000 KM.'
* Čl. 2: creators and holders are the Assembly, the Premier and the Government of the Canton, cantonal administration bodies and establishments,
  'općinskih službi za upravu', associations and 'drugih pravnih i fizičkih lica'.

**One misdemeanour.** Čl. 43 st. 2 punishes 'radnje iz člana 42' themselves, so the breach is one and the ranges bound one fine
(`docs/method/conflicts.md`, "Two fine ranges for one act"). For the acts of čl. 42 st. 1 they do not meet at all (`collide`).

**Why it is no defect.** Čl. 42 speaks of the responsible person of any creator or holder. Čl. 43 st. 2 speaks of the same acts by the responsible
person of one that is a legal person. Creators that are no legal persons remain: a municipal administration service is part of the municipality, and
the Premier is named apart from the legal persons. So čl. 43 st. 2 is strictly narrower and prevails (`settled`): 100 to 1.000 KM in a legal
person, čl. 42 elsewhere.

**What the rejection rests on.** Some creator without legal personality has a responsible person. If every one of them were a legal person, the two
provisions would cover the same cases and nothing would order them (`genuine_if_all_legal_persons`).

Modelling choices.
* The offence is given by the paragraph of čl. 42 that lists it. Conduct is the fine in KM.
* The offender is the responsible person of the creator or holder; čl. 43 st. 1 (the legal person itself) and čl. 44 (natural persons) are not modelled.
-/

namespace BihLaw.Findings.Bih3097

open BihLaw

/-- The paragraph of čl. 42 that lists the act. -/
inductive Group where
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- An act of the responsible person of a creator or holder of čl. 2. -/
structure Case where
  /-- the act, if čl. 42 lists it -/
  act : Option Group
  /-- the creator or holder is a legal person ('pravno lice stvaralac i imalac', čl. 43 st. 1) -/
  legalPerson : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o arhivskoj građi Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/03", article }

/-- The ranges of čl. 42 st. 1, 2 and 3. -/
def range : Option Group → Nat → Prop
  | some .first, c => 1400 ≤ c ∧ c ≤ 2000
  | some .second, c => 800 ≤ c ∧ c ≤ 1400
  | some .third, c => 800 ≤ c ∧ c ≤ 1000
  | none, _ => True

/-- Čl. 42 (quoted above). Conditions encoded: the responsible person of any creator or holder, for an act the article lists. Compliant: a fine in
the range of its paragraph. -/
def general : Norm Case Nat :=
  { source := src "čl. 42"
    scope := fun s => s.act.isSome = true
    deontic := .duty fun s c => range s.act c }

/-- Čl. 43 st. 2 (quoted above). Conditions encoded: an act of čl. 42, by the responsible person in a legal person that is the creator or holder.
Compliant: 100 to 1.000 KM. -/
def inLegalPerson : Norm Case Nat :=
  { source := src "čl. 43 st. 2"
    scope := fun s => s.act.isSome = true ∧ s.legalPerson = true
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 1000 }

/-- The director of a cantonal institution that is a legal person sells archival material owned by the Canton (čl. 42 st. 1 t. 2). -/
def director : Case := { act := some .first, legalPerson := true }

/-- The head of a municipal administration service does the same. -/
def serviceHead : Case := { act := some .first, legalPerson := false }

/-- The two ranges do not meet for the acts of čl. 42 st. 1: at least 1.400 KM against at most 1.000 KM. -/
theorem collide : Collide inLegalPerson general director :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨h1, h2⟩ => by
      have h1' : 100 ≤ c ∧ c ≤ 1000 := h1
      have h2' : 1400 ≤ c ∧ c ≤ 2000 := h2
      omega⟩

theorem moreSpecific : MoreSpecific inLegalPerson general :=
  ⟨fun _ h => h.1, serviceHead, rfl, fun h => absurd h.2 (by decide)⟩

/-- *Lex specialis* within the act: in a legal person čl. 43 st. 2 sets the fine. -/
theorem settled : Settled inLegalPerson general :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict inLegalPerson general :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The reading not taken: every creator with a responsible person is a legal person -/

/-- Čl. 42 on that reading. -/
def generalLegalOnly : Norm Case Nat :=
  { general with scope := fun s => s.act.isSome = true ∧ s.legalPerson = true }

/-- On that reading both provisions have the same conditions, and the collision would be genuine. -/
theorem genuine_if_all_legal_persons : GenuineConflict inLegalPerson generalLegalOnly :=
  ⟨director,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3097
