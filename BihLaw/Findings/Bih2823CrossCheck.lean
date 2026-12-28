import BihLaw.Defeasible

/-!
# BIH-2823, second formalization (MH-2771)

Written from the claim and the texts in `corpus/`, without reading `BihLaw.Findings.Bih2823` or the finding's explanation
(`docs/method/cross-check.md`).

* Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (ZPDB), čl. 52 st. 1: "Novčanom kaznom do 50.000.00 KM
  kaznit će se pravno lice, a novčanom kaznom od 20.000.00 KM kaznit će se za prekršaj odgovorno lice u organu uprave, ustanovi ili
  javnom preduzeću ili drugom pravnom licu, ako: a) korisniku suprotno odredbama ovog zakona uskrati ili ograniči prava koja mu
  pripadaju".
* Zakon o prekršajima (ZoP), čl. 10: "Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice."

**Readings.**

* *The legal person is the municipality.* The 'nadležna općinska služba za boračko-invalidsku zaštitu' decides on the allowance at
  first instance (ZPDB čl. 23 st. 1) and ends the right (čl. 26 st. 4). A service is part of the municipality's administration; the
  unit of local self-government 'ima svojstvo pravnog lica' (Zakon o principima lokalne samouprave čl. 6). So what the service does
  is done by the legal person 'općina'.
* *Čl. 52 means it.* Its words have no limit, its second limb names the 'organ uprave' first and goes on 'ili drugom pravnom licu',
  and the bodies that can deny the allowance are above all municipal services. An inference; the reading that leaves
  municipalities out is the control `no_conflict_if_municipality_not_meant`.
* *'Korisnik'* may mean only a person whose right was already recognised (so čl. 26 uses 'korisnik prava'). The witness is such a
  person, so the conflict does not turn on it.
* *The responsible person* is another offender, whom čl. 10 does not name: no conflict there.

**Priority.** One legal order and rank. ZPDB is later (54/19), and ZoP has the clause of čl. 113 st. 2: "U slučaju da su drugi zakoni
u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon". The conditions cross. The two rules point opposite ways,
so nothing settles the pair (`docs/method/conflicts--fines-and-penalties.md`, 'Čl. 113').
-/

namespace BihLaw.Findings.Bih2823CrossCheck

open BihLaw

def zpdb (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article }

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Against whom the misdemeanour proceedings run. -/
inductive Accused where
  /-- 'općina' or 'grad', for what its service did -/
  | localUnit
  /-- 'Federacija', 'kanton', 'mjesna zajednica' -/
  | otherExempt
  /-- any other legal person: an institution, a public company -/
  | otherLegalPerson
  /-- 'odgovorno lice' -/
  | responsiblePerson
  deriving Repr, DecidableEq

/-- ZoP čl. 10: 'Federacija, kanton, grad, općina i mjesne zajednice'. -/
def Accused.Exempt : Accused → Prop
  | .localUnit | .otherExempt => True
  | _ => False

/-- One case before the misdemeanour court (or the body that issues a misdemeanour order). -/
structure Case where
  accused : Accused
  /-- 'korisniku … prava koja mu pripadaju': the person has the right under the ZPDB -/
  rightBelongs : Bool
  /-- 'uskrati ili ograniči' -/
  deniedOrRestricted : Bool
  /-- 'suprotno odredbama ovog zakona' -/
  contraryToLaw : Bool
  /-- unlawful and culpable, negligence being enough (ZoP čl. 2 st. 2, 3 and 5) -/
  culpable : Bool
  /-- `YYYYMMDD` -/
  committedOn : Nat
  deriving Repr, DecidableEq

inductive Ruling where
  /-- the accused is not held liable -/
  | notLiable
  /-- liable, fined so many KM -/
  | fined (amount : Nat)
  /-- liable, with a milder sanction (ZoP čl. 21 st. 1: 'uvjetna osuda', 'ukor') -/
  | milder
  deriving Repr, DecidableEq

/-- Čl. 52 st. 1 tač. a, the offender apart. 54/19 is of 31. 7. 2019 and in force on the eighth day after (čl. 55). -/
def Case.ItemA (k : Case) : Prop :=
  k.rightBelongs = true ∧ k.deniedOrRestricted = true ∧ k.contraryToLaw = true ∧ k.culpable = true ∧ 20190808 ≤ k.committedOn

/-- ZPDB čl. 52 st. 1 tač. a, first limb: 'Novčanom kaznom do 50.000.00 KM kaznit će se pravno lice'. Whether the circumstances allow a
milder sanction is left open in favour of the accused: the norm asks only that the offender be held liable, and that a fine
keep to the limit. -/
def fineLegalPerson : Norm Case Ruling :=
  { source := zpdb "čl. 52 st. 1 tač. a; čl. 23 st. 1"
    enacted := 20190808
    scope := fun k => k.accused ≠ .responsiblePerson ∧ k.ItemA
    deontic := .duty fun _ r =>
      match r with
      | .notLiable => False
      | .fined x => x ≤ 50000
      | .milder => True }

/-- ZoP čl. 10, for every misdemeanour of a federal, cantonal or municipal regulation (čl. 12 st. 1, čl. 15 st. 1). In force since 14 August
2014. `overrides`: čl. 113 st. 2, quoted above, over the other laws of the Federation. -/
def exemptNotLiable : Norm Case Ruling :=
  { source := zop "čl. 10; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.accused.Exempt ∧ 20140814 ≤ k.committedOn
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ r => r = .notLiable }

/-- The later law points to the fine. -/
theorem fine_posterior : PrevailsBy .posterior fineLegalPerson exemptNotLiable :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The clause of čl. 113 st. 2 points to the exemption. -/
theorem exemption_express : PrevailsBy .express exemptNotLiable fineLegalPerson :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

theorem unsettled : ¬ Settled fineLegalPerson exemptNotLiable ∧ ¬ Settled exemptNotLiable fineLegalPerson :=
  ⟨fun h => h.2 .express exemption_express, fun h => h.2 .posterior fine_posterior⟩

/-- Every such denial by a municipality or city collides, however mild the sanction. -/
theorem conflict_each {k : Case} (hm : k.accused = .localUnit) (h : k.ItemA) :
    GenuineConflictAt fineLegalPerson exemptNotLiable k := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨by rw [hm]; decide, h⟩,
    Norm.applies_of_no_exceptions rfl ⟨by rw [hm]; trivial, Nat.le_trans (by decide) h.2.2.2.2⟩, ?_⟩, unsettled⟩
  intro r ⟨hf, hn⟩
  have hn' : r = .notLiable := hn
  subst hn'
  exact hf

/-- A municipality whose veterans' service in September 2026 stops, contrary to čl. 26, the allowance of a demobilised veteran who has
it and still meets every condition. -/
def witness : Case :=
  { accused := .localUnit, rightBelongs := true, deniedOrRestricted := true, contraryToLaw := true, culpable := true
    committedOn := 20260915 }

/-- **BIH-2823**: čl. 52 st. 1 has the legal person, the municipality, fined for the misdemeanour, and ZoP čl. 10 says that it cannot be
liable for one. No ruling does both. -/
theorem conflict : GenuineConflict fineLegalPerson exemptNotLiable :=
  ⟨witness, conflict_each rfl ⟨rfl, rfl, rfl, rfl, by decide⟩⟩

/-! ## Controls -/

/-- Neither norm is the special one: čl. 52 reaches other legal persons, čl. 10 other misdemeanours. -/
theorem not_special :
    ¬ MoreSpecific fineLegalPerson exemptNotLiable ∧ ¬ MoreSpecific exemptNotLiable fineLegalPerson :=
  ⟨not_moreSpecific_of (t := { witness with accused := .otherLegalPerson })
      ⟨by decide, rfl, rfl, rfl, rfl, by decide⟩ (fun h => h.1),
    not_moreSpecific_of (t := { witness with deniedOrRestricted := false })
      ⟨trivial, by decide⟩ (fun h => by cases h.2.2.1)⟩

/-- The reading not taken: 'pravno lice' in čl. 52 leaves out those čl. 10 names. -/
def fineOthersOnly : Norm Case Ruling :=
  { fineLegalPerson with scope := fun k => k.accused ≠ .responsiblePerson ∧ ¬ k.accused.Exempt ∧ k.ItemA }

/-- Then no case falls under both. -/
theorem no_conflict_if_municipality_not_meant : ¬ GenuineConflict fineOthersOnly exemptNotLiable :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.1.2.1 hb.1.1

/-- The reading not taken: čl. 113 st. 2 speaks only of the laws in force in 2014. -/
def exemptWithoutClause : Norm Case Ruling := { exemptNotLiable with overrides := fun _ => False }

/-- Then the later law prevails and the pair is settled. -/
theorem settled_if_clause_not_prospective : Settled fineLegalPerson exemptWithoutClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- An institution or company that is a legal person of its own, and the responsible person, are in no conflict. -/
theorem no_conflict_for_others {k : Case} (h : ¬ k.accused.Exempt) :
    ¬ GenuineConflictAt fineLegalPerson exemptNotLiable k :=
  fun hg => h hg.1.2.1.1.1

end BihLaw.Findings.Bih2823CrossCheck
