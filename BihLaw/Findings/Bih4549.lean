import BihLaw.Findings.Bih4548

/-!
# BIH-4549: who changes the enrolment plan of private and church secondary schools in Kanton Sarajevo

Titles and gazettes of the law and the decision: `BihLaw/Findings/Bih4548.lean`.

* Law čl. 66 st. 2: 'Javni konkurs za upis učenika u prvi razred srednje škole sadrži: a) plan upisa u prvi razred srednje škole (broj kandidata po školama i
  zanimanjima) i b) kriterije za upis učenika u prvi razred.' St. 3: 'Elemente iz stava (2) ovog člana utvrđuje Vlada, na prijedlog Ministarstva … i isti se može mijenjati
  samo uz saglasnost Vlade.'
* Law čl. 11 st. 3: 'Status škole kao javne ustanove čiji je osnivač vjerska zajednica ili crkva, kao i pitanja, koja se odnosi na … kao i druga pitanja koja su
  specifična za ovu vrstu škola, uređuje se posebnim ugovorom koji zaključuju Vlada i vjerska zajednica ili crkva'. St. 4: 'Ostale odredbe ovog zakona odnose se i na
  škole kao javne ustanove čiji je osnivač vjerska zajednica ili crkva, osim u dijelovima utvrđenim u stavu (3) ovog člana.'
* Decision čl. 2 st. 3: 'Izmjene i dopune, odnosno proširenje Plana upisa iz stava (1) i (2) ovog člana može odobriti samo Vlada, osim za privatne srednje škole, Javnu
  ustanovu Gazi Husrev-begova medresa i Katolički školski centar (Opća-realna gimnazija i Srednja medicinska škola), čiju odluku donosi osnivač, a u skladu s kriterijima iz
  ove odluke i Pedagoškim standardima i normativima'.

**Readings.**
* The plan of the law covers private schools: 'broj kandidata po školama' has no limit to public ones, and čl. 1 st. 1 a) calls every primary and secondary school
  'škola'. Decision čl. 2 st. 1 speaks of the plan for 'srednje škole kao javne ustanove', yet st. 3 excepts private schools from it. If the plan covers public
  institutions only, nothing collides for a private school (`no_collision_if_public_only`), but a church school that is a public institution stays (`conflict_church`).
* 'Uz saglasnost Vlade' means consent to the change. If the decision itself is the Government's consent in advance to every change a founder makes within the
  standards, nothing collides (`no_collision_if_consent_in_advance`). Against it: consent to a change not yet known is no check on it, and the law has no words that
  let the Government pass the power on.
* Čl. 11 st. 3, 4 is an exception for church schools where their contract regulates the plan. No such contract is in the corpus. It does not touch private schools.
-/

namespace BihLaw.Findings.Bih4549

open BihLaw
open BihLaw.Findings.Bih4548 (law decision unsettled)

/-- Who founded the school. -/
inductive Founder where
  /-- A school as an institution of a private founder (law čl. 11 st. 1, 'škola kao ustanova'). -/
  | privatePerson
  /-- A public institution founded by a church or religious community (čl. 11 st. 2). -/
  | church
  /-- A public institution of the Canton. -/
  | canton
  deriving DecidableEq

/-- A secondary school in the Canton whose enrolment plan for the year the Government has adopted and somebody wants to change. -/
structure School where
  founder : Founder
  /-- The special contract of law čl. 11 st. 3 regulates the enrolment plan. -/
  contractRegulatesPlan : Bool

/-- A change of the plan. -/
structure Change where
  /-- The founder decided it. -/
  founderDecided : Bool
  /-- It keeps to the criteria of the decision and to the pedagogical standards. -/
  withinStandards : Bool
  /-- The Government consented to it. -/
  governmentConsent : Bool

/-- Decision čl. 2 st. 3 (quoted above). Conditions: a private school or one of the named church schools. Allowed: a change the founder decides within the criteria and
standards, with or without the Government. -/
def founderMayChange : Norm School Change :=
  { source := decision "čl. 2 st. 3"
    scope := fun s => s.founder = .privatePerson ∨ s.founder = .church
    deontic := .permission fun _ c => c.founderDecided = true ∧ c.withinStandards = true }

/-- Law čl. 66 st. 3 with st. 2 tač. a (quoted above). Exception: čl. 11 st. 3, 4. Compliant: a change only with the Government's consent. -/
def onlyWithConsent : Norm School Change :=
  { source := law "čl. 66 st. 3"
    scope := fun _ => True
    exceptions := [{ source := law "čl. 11 st. 3, 4", holds := fun s => s.founder = .church ∧ s.contractRegulatesPlan = true }]
    deontic := .duty fun _ c => c.governmentConsent = true }

/-- In June the founder adds one class of 24 pupils, within the standards, and does not ask the Government. -/
def addedClass : Change := { founderDecided := true, withinStandards := true, governmentConsent := false }

theorem consent_applies {s : School} (h : ¬ (s.founder = .church ∧ s.contractRegulatesPlan = true)) : onlyWithConsent.applies s :=
  ⟨trivial, fun e he => by
    simp only [onlyWithConsent, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h⟩

/-- Witness: a private gymnasium. Its founder adds the class; the decision leaves that to the founder, the law forbids it without the Government's consent. -/
theorem conflict : GenuineConflict founderMayChange onlyWithConsent :=
  ⟨{ founder := .privatePerson, contractRegulatesPlan := false },
    ⟨Norm.applies_of_no_exceptions rfl (.inl rfl), consent_applies (by decide), addedClass, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled rfl rfl (fun h => h) (fun h => h)⟩

/-- The law's rule with the plan read as that of public institutions only. -/
def consentPublicOnly : Norm School Change :=
  { onlyWithConsent with scope := fun s => s.founder ≠ .privatePerson }

/-- Control: on that reading nothing collides for a private school. -/
theorem no_collision_if_public_only (s : School) (h : s.founder = .privatePerson) : ¬ Collide founderMayChange consentPublicOnly s :=
  fun ⟨_, hb, _⟩ => hb.1 h

/-- Even on that reading a church school that is a public institution, and whose contract does not regulate the plan, remains. -/
theorem conflict_church : GenuineConflict founderMayChange consentPublicOnly := by
  refine ⟨{ founder := .church, contractRegulatesPlan := false },
    ⟨Norm.applies_of_no_exceptions rfl (.inr rfl), ⟨fun h => Founder.noConfusion h, ?_⟩, addedClass, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled rfl rfl (fun h => h) (fun h => h)⟩
  intro e he
  simp only [consentPublicOnly, onlyWithConsent, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h.2

/-- Control: where the contract with the church regulates the plan, čl. 66 st. 3 does not apply and nothing collides. -/
theorem no_collision_if_contract (s : School) (h : s.founder = .church ∧ s.contractRegulatesPlan = true) :
    ¬ Collide founderMayChange onlyWithConsent s :=
  not_collide_of_defeated_right ⟨_, .head _, h⟩

/-- The law's rule with the decision read as the Government's consent in advance to what founders decide within the standards. -/
def consentAlsoInAdvance : Norm School Change :=
  { onlyWithConsent with deontic := .duty fun s c =>
      c.governmentConsent = true ∨ (founderMayChange.scope s ∧ c.founderDecided = true ∧ c.withinStandards = true) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_consent_in_advance (s : School) : ¬ Collide founderMayChange consentAlsoInAdvance s :=
  fun ⟨ha, _, _, hp, hn⟩ => hn (.inr ⟨ha.1, hp⟩)

end BihLaw.Findings.Bih4549
