import BihLaw.Defeasible

/-!
# BIH-2632: foster care in the home of the person in care: allowed exceptionally (law čl. 16) vs the carer's home and the space for that person must be one building unit (rulebook čl. 3 st. 4)

Formalized in MH-3069. FBiH Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 19/17; Pravilnik o stambenim i materijalnim uslovima za obavljanje hraniteljstva
u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 31/18, issued under čl. 17 st. 1 tač. i) and čl. 58 st. 1 of the law.

**The text.**
* Law čl. 16: 'Hranitelj se stara o hranjeniku u svom stambenom prostoru, a izuzetno u stambenom prostoru hranjenika kada je to u najboljem interesu hranjenika.'
* Rulebook čl. 1: it lays down the 'stambeni i materijalni uslovi koje mora ispunjavati hranitelj za obavljanje hraniteljstva'. Čl. 3 st. 4: 'Stambeni prostor koji hranitelj koristi za stanovanje i
  prostor za smještaj hranjenika moraju predstavljati jednu građevinsku cjelinu sa zajedničkim ulazom.'
* Law čl. 17 st. 1 tač. i): a carer must have the prescribed housing conditions; čl. 55 tač. a fines fostering without them.

**Modelling choices.**
* Situation: a carer with a decision and a contract, the building the carer lives in and the building of the person's own home. Conduct: in which of the two the person is cared for.
* 'Prostor za smještaj hranjenika' is the place where the person in care lives while cared for. In the case of čl. 16 that is the person's own home.
* 'U najboljem interesu hranjenika' is an open term, a hypothesis of the theorem.
* Čl. 16 does not ask the carer to move. If the carer does, the flat of the person is the space the carer 'koristi za stanovanje' and both are kept (`no_collision_if_moved_in`).

**Readings on which nothing collides**, each a control. No clause decides.
* Fostering presupposes one household ('odgovarajući porodični smještaj … u hraniteljskoj porodici', law čl. 2 tač. d; the person becomes 'ravnopravni član hraniteljske porodice', čl. 4 st. 2), so čl. 16
  allows care in the person's home only to a carer who lives there: `no_conflict_if_household_required`. Against it: čl. 16 sets the carer's home against the person's as two places, and fostering
  'tokom dana' exists (čl. 12 st. 2).
* Čl. 3 is about the carer's own home (its st. 1 to 3 are) and leaves the exception of čl. 16 alone: `no_conflict_if_only_carers_home`. Against it: st. 4 speaks of two spaces, the one the carer lives in
  and the one for the person in care, and makes no exception, while st. 2 of the same article writes one ('Izuzetno od stava (1)').
-/

namespace BihLaw.Findings.Bih2632

open BihLaw

/-- A carer and a person in care. Buildings are numbered: one number is one building unit with a shared entrance. -/
structure Case where
  /-- a decision of čl. 25 and a contract of čl. 30 are in place -/
  isCarer : Bool
  /-- the building unit the carer lives in ('koristi za stanovanje') -/
  carerLivesIn : Nat
  /-- the building unit of the person's own home -/
  personsHome : Nat
  deriving DecidableEq, Repr

/-- Where the person is accommodated and cared for. -/
inductive Place where
  | carersHome
  | personsHome
  deriving DecidableEq, Repr

def unitOf (s : Case) : Place → Nat
  | .carersHome => s.carerLivesIn
  | .personsHome => s.personsHome

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o stambenim i materijalnim uslovima za obavljanje hraniteljstva u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 31/18", article }

def bestInterest : OpenTerm Case :=
  { term := "u najboljem interesu hranjenika"
    source := law "čl. 16"
    decidedBy := "the centre for social work, under review of the cantonal ministry"
    why := "the law gives no test for when care in the person's own home serves them best" }

/-- Law čl. 16, second part (quoted above). Conditions: a foster carer; care in the person's home is in that person's best interest. Allowed: care in the person's home. -/
def careAtPersonsHome : Norm Case Place :=
  { source := law "čl. 16"
    enacted := 20170323
    scope := fun s => s.isCarer = true ∧ bestInterest.Holds s
    deontic := .permission fun _ c => c = .personsHome }

/-- Rulebook čl. 3 st. 4 (quoted above). Condition: a foster carer. Compliant: the space for the person in care is in the unit the carer lives in. -/
def oneUnit : Norm Case Place :=
  { source := rulebook "čl. 3 st. 4"
    enacted := 20180503
    scope := fun s => s.isCarer = true
    deontic := .duty fun s c => unitOf s c = s.carerLivesIn }

/-- The carer lives in building 1; the old person cared for lives in their own flat in building 2. -/
def neighbours : Case := { isCarer := true, carerLivesIn := 1, personsHome := 2 }

/-- Neither text gives way to the other, and a bylaw is never settled over its law or the law over it. -/
theorem unsettled : ¬ Settled careAtPersonsHome oneUnit ∧ ¬ Settled oneUnit careAtPersonsHome :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-2632.** The centre has found that an old person is best cared for in their own flat; the carer goes on living in another building. Law čl. 16 allows it. The space for the person in care and the
space the carer lives in are then two buildings, which rulebook čl. 3 st. 4 does not allow any carer. -/
theorem conflict (h : Determined [bestInterest] neighbours) : GenuineConflict careAtPersonsHome oneUnit :=
  ⟨neighbours,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl rfl, .personsHome, rfl,
      fun e => absurd (show (2 : Nat) = 1 from e) (by decide)⟩, unsettled⟩

/-- The law is the norm to apply there (*lex superior*). -/
theorem law_prevails (h : Determined [bestInterest] neighbours) : Prevails careAtPersonsHome oneUnit neighbours :=
  (superior_beats_posterior (a := careAtPersonsHome) (b := oneUnit) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control: a carer who moves into the person's home keeps both. -/
theorem no_collision_if_moved_in (s : Case) (h : s.carerLivesIn = s.personsHome) : ¬ Collide careAtPersonsHome oneUnit s := by
  rintro ⟨_, _, c, hc, hn⟩
  have hc : c = .personsHome := hc
  subst hc
  exact hn h.symm

/-- Čl. 16 read as allowing care in the person's home only to a carer who lives there. -/
def careInSharedHousehold : Norm Case Place :=
  { careAtPersonsHome with deontic := .permission fun s c => c = .personsHome ∧ s.carerLivesIn = s.personsHome }

/-- Control: then the two never collide. -/
theorem no_conflict_if_household_required : ¬ GenuineConflict careInSharedHousehold oneUnit := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  obtain ⟨hc, he⟩ : c = .personsHome ∧ s.carerLivesIn = s.personsHome := hc
  subst hc
  exact hn he.symm

/-- Čl. 3 st. 4 read as a condition of the carer's own home, for care given there. -/
def oneUnitInCarersHome : Norm Case Place :=
  { oneUnit with deontic := .duty fun s c => c = .carersHome → unitOf s c = s.carerLivesIn }

/-- Control: then the two never collide. -/
theorem no_conflict_if_only_carers_home : ¬ GenuineConflict careAtPersonsHome oneUnitInCarersHome := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  have hc : c = .personsHome := hc
  subst hc
  exact hn fun e => nomatch e

end BihLaw.Findings.Bih2632
