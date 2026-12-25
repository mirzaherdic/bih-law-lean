import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1996: an investor who is a natural person and provides no single site plan, fined 4.000 to 15.000 KM (FBiH Zakon o zaštiti na radu čl. 85 st. 1) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-1439.

**"ZP"**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014. Čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se
propisati za fizičko lice do 10.000,00 KM, …'; čl. 12 st. 2 and čl. 113 st. 2 ('U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom
primjenjivat će se ovaj zakon.'). How these meet the power to fine, and why čl. 22 st. 2 does not help, is in `BihLaw/Findings/Bih1995.lean`.

**"ZZNR"**: Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020.
* čl. 85 st. 1: 'Novčanom kaznom od 4.000,00 do 15.000,00 KM kaznit će se za prekršaj investitor ili glavni izvođač ako ne obezbijedi jedinstveni elaborat o
  uređenju radilišta u slučaju da dva ili više poslodavaca koriste isti prostor za radilište, član 13.'
* čl. 13: 'Ako dva ili više poslodavaca koriste isti prostor za radilište, svaki od njih provodi mjere zaštite na radu, a glavni izvođač odnosno investitor je
  obavezan da obezbijedi jedinstveni elaborat o uređenju radilišta.'
* čl. 85 st. 3: 'Za prekršaj iz st. (1) i (2) ovog člana kaznit će se i poslodavac fizičko lice novčanom kaznom od 500,00 do 1.000,00 KM.'
* čl. 3 st. 1 tač. a: an employer is a legal or natural person who employs one or more workers, also a farmer and a natural person who carries on an activity as the
  sole or main occupation.

**Whose duty.** 'Glavni izvođač odnosno investitor' does not say when the duty is the investor's. Where there is a main contractor it may be that contractor's
alone, so the duty of the investor is encoded only where there is none; then nobody else is left. The witness has no main contractor.

**Does čl. 85 st. 1 cover a natural person? Yes.** It says 'investitor' without more, and the law does not define the word. Building for oneself is a common case, and a
federal decree on building sites defines the investor as 'pravno ili fizičko lice' (25a/22 čl. 40 st. 1), though only for its own purposes. St. 3, on the offence
of st. 1 too, shows that the article reckons with natural persons.

**St. 3 is an exception for employers only** (`naturalEmployer`): it names the 'poslodavac fizičko lice'. A pensioner who has a house built and employs nobody is
no employer. If st. 3 were stretched to every natural person, or st. 1 meant legal persons only, nothing would collide
(`no_conflict_if_st3_covers_all`, `no_conflict_if_legal_persons_only`).

**Priority**: as in BIH-1995. The ZZNR is later, the clause of ZP čl. 113 st. 2 points to the ZP (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law").
Conduct: the amount of the fine, where one is imposed; 4.000 to 10.000 KM honours both.
-/

namespace BihLaw.Findings.Bih1996

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

inductive Role where
  | investor
  | mainContractor
  | other
  deriving DecidableEq, Repr

/-- A person fined in connection with a building site. -/
structure Offender where
  /-- 'fizičko lice', not fined as the responsible person in a legal person (ZZNR čl. 85 st. 4) -/
  naturalPerson : Bool
  /-- runs a trade ('obrt') and is fined as such (ZP čl. 22 st. 6) -/
  craftsman : Bool
  /-- 'poslodavac' (ZZNR čl. 3 st. 1 tač. a) -/
  employer : Bool
  role : Role
  /-- the site has a main contractor -/
  hasMainContractor : Bool
  /-- the number of employers that use the site -/
  employersOnSite : Nat
  /-- a single site plan was provided -/
  sitePlan : Bool
  deriving Repr

/-- The duty of ZZNR čl. 13 is this person's: the main contractor's, or the investor's where there is no main contractor. -/
def Offender.Owes (s : Offender) : Prop :=
  s.role = .mainContractor ∨ (s.role = .investor ∧ s.hasMainContractor = false)

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article := article }

/-- ZZNR čl. 85 st. 3: a natural person who is an employer has a range of 500 to 1.000 KM instead. -/
def naturalEmployer : Exception Offender :=
  { source := src "čl. 85 st. 3", holds := fun s => s.naturalPerson = true ∧ s.employer = true }

/-- ZZNR čl. 85 st. 1. Conditions: two or more employers on one site, no single site plan, the duty is this person's (čl. 13). Exception: st. 3. Allowed: 4.000 to
15.000 KM. -/
def range : Norm Offender Fine :=
  { source := src "čl. 85 st. 1"
    enacted := 20201107
    scope := fun s => 2 ≤ s.employersOnSite ∧ s.sitePlan = false ∧ s.Owes
    exceptions := [naturalEmployer]
    deontic := .permission fun _ f => km 4000 ≤ f ∧ f ≤ km 15000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2. Conditions: a natural person, not a craftsman fined as such (st. 6). Compliant: at most 10.000 KM. It
overrides contrary laws of the Federation (čl. 113 st. 2). -/
def ceiling : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = false
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

/-- A pensioner who has a family house built by two building firms hired directly, without a main contractor and without a single site plan. -/
def owner : Offender :=
  { naturalPerson := true, craftsman := false, employer := false, role := .investor, hasMainContractor := false,
    employersOnSite := 2, sitePlan := false }

/-- The clause of čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law : PrevailsBy .express ceiling range :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZZNR. -/
theorem later_safety_law : PrevailsBy .posterior range ceiling :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rules point opposite ways, so neither norm is settled over the other. -/
theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_safety_law⟩

/-- St. 3 does not reach the owner, who is no employer. -/
theorem range_governs_owner : range.applies owner :=
  ⟨⟨by decide, rfl, Or.inr ⟨rfl, rfl⟩⟩, fun e he => by cases List.mem_singleton.1 he; exact fun h => Bool.false_ne_true h.2⟩

/-- The witness in words: a pensioner who employs nobody has a family house built by two building firms that share the site, provides no single site plan, and is
fined 12.000 KM. ZZNR čl. 85 st. 1 allows that amount; ZP čl. 22 st. 5 allows at most 10.000 KM for a natural person. -/
theorem conflict : GenuineConflict range ceiling :=
  ⟨owner,
    ⟨range_governs_owner, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 12000, ⟨by decide, by decide⟩, by show ¬ km 12000 ≤ km 10000; decide⟩,
    unsettled⟩

/-- An investor who is a natural person and an employer is under st. 3: no collision. -/
theorem no_collision_for_employer (s : Offender) (h : s.naturalPerson = true ∧ s.employer = true) : ¬ Collide range ceiling s :=
  not_collide_of_defeated_left ⟨naturalEmployer, List.Mem.head _, h⟩

/-! ## Readings not taken -/

/-- St. 3 stretched to every natural person. -/
def rangeSt3All : Norm Offender Fine :=
  { range with exceptions := [{ naturalEmployer with holds := fun s => s.naturalPerson = true }] }

theorem no_conflict_if_st3_covers_all : ¬ GenuineConflict rangeSt3All ceiling :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1.1

/-- Čl. 85 st. 1 for legal persons only. -/
def rangeLegalOnly : Norm Offender Fine :=
  { range with scope := fun s => range.scope s ∧ s.naturalPerson = false }

theorem no_conflict_if_legal_persons_only : ¬ GenuineConflict rangeLegalOnly ceiling :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.1.1.2.symm.trans h.2.1.1.1)

/-- The ceiling if it did not reach the power to fine (`reaches` false). -/
def ceilingIf (reaches : Bool) : Norm Offender Fine :=
  { ceiling with scope := fun s => ceiling.scope s ∧ reaches = true }

theorem no_conflict_if_ceiling_does_not_reach : ¬ GenuineConflict range (ceilingIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

end BihLaw.Findings.Bih1996
