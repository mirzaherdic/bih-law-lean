import BihLaw.Defeasible

/-!
# BIH-3035, cross-check (MH-2764)

Second, blind formalization of BIH-3035: who adopts the rulebook on the content and keeping of the state
misdemeanour record. Written from the claim and the articles in `corpus/` only, before opening the first module
or the finding's explanation.

## The texts

**Zakon o prekršajima** (Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20):

* čl. 37 st. 6: "Pravilnik o sadržaju i načinu vođenja prekršajne evidencije donosi ministar pravde Bosne i
  Hercegovine."
* čl. 37 st. 1: courts and authorised bodies enter sanctions "u prekršajnu evidenciju": one record for all of them.
* čl. 37 st. 7: authorised bodies "mogu voditi vlastitu prekršajnu evidenciju, a sami propisuju sadržaj i način
  vođenja te evidencije": other records, with a rule of their own.
* Dates: st. 6 was st. 5 of 41/07 (published 4. 6. 2007, in force on the eighth day, 12. 6. 2007). 65/20 čl. 4 only
  renumbered it ("Dosadašnji st. (3), (4) i (5) postaju st. (4), (5) i (6)") and added st. 3 and 7; 18/12, 36/14 and
  81/15 do not touch čl. 37. A renumbering enacts nothing, so the provision is dated by 41/07.

**Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH** (Službeni glasnik BiH 56/08,
in force 22. 7. 2008):

* čl. 23 st. 1 tač. b: "Na prijedlog direktora Agencije, Vijeće ministara donijet će, u roku od šest mjeseci od dana
  stupanja na snagu ovog zakona, sljedeće akte: … b) Pravilnik o sadržaju i načinu vođenja evidencija".
* čl. 20 st. 1 tač. g: the Agency keeps "evidenciju o … registru novčanih kazni i prekršajnoj evidenciji".
* čl. 21 tač. b, h: "Na prijedlog direktora Agencije, za sve evidencije utvrđene članom 20. ovog zakona posebnom
  odlukom Vijeća ministara bit će definirano … sadržaj evidencije … druga pitanja značajna za vođenje evidencije".
* čl. 25 repeals the law on the central record (32/01 and amendments), not čl. 37; no clause of either law orders the
  two provisions.

## Readings

* *One record.* The record of čl. 37 st. 1 to 6 is the one the Agency keeps under čl. 20 st. 1 tač. g. The
  authorised bodies' own records (st. 7) are others: st. 7 calls them "vlastita" and they fall under neither rule.
* *One author.* "Donosi ministar" and "Vijeće ministara donijet će" each name who adopts the rulebook on this
  content. Two bodies each adopting one is not what either says; `no_collision_if_each_may_have_its_own` is the
  other reading.
* *The director's proposal* is a step in the adoption (čl. 19 st. 2 tač. a makes proposing the director's task), so
  it stands in the conduct. As a condition of the rule it would make the scopes cross:
  `settled_if_proposal_is_condition`.
* *The six months* are a time for the first adoption, not an end of the power (čl. 21 has none); not modelled.
* *What is compared under lex specialis.* The Agency law's rule as written covers all records of čl. 20, so čl. 37
  st. 6, on one of them, is strictly narrower. But čl. 20 names that very record in an item of its own. If the rule is
  taken for that item alone, the scopes are equal and the later law prevails: `settled_if_item_alone`.
-/

namespace BihLaw.Findings.Bih3035CrossCheck

open BihLaw

/-- The record a rulebook on content and keeping is about. -/
inductive Record where
  /-- the misdemeanour record (čl. 37 st. 1 to 6; Agency law čl. 20 st. 1 tač. g) -/
  | misdemeanour
  /-- the register of fines (Agency law čl. 20 st. 1 tač. g) -/
  | fines
  /-- another record of the Agency law's čl. 20 st. 1 (tač. a to f, h) -/
  | otherOfAgency
  /-- an authorised body's own misdemeanour record (čl. 37 st. 7) -/
  | ownOfAuthorisedBody
  /-- a record neither law governs -/
  | outside
  deriving DecidableEq, Repr

/-- A rulebook on the content and the manner of keeping of a record is to be adopted. -/
structure Situation where
  record : Record
  /-- the Agency's director has proposed it; used only by the reading `councilIfProposed` -/
  proposed : Bool

inductive Adopter where
  | ministerOfJustice
  | councilOfMinisters
  | other
  deriving DecidableEq, Repr

/-- How the rulebook is adopted. -/
structure Adoption where
  adopter : Adopter
  onDirectorsProposal : Bool

/-- The records of the Agency law's čl. 20 st. 1. -/
def OfAgency (r : Record) : Prop := r = .misdemeanour ∨ r = .fines ∨ r = .otherOfAgency

def misdemeanourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

def agencyLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

/-- Čl. 37 st. 6: "Pravilnik o sadržaju i načinu vođenja prekršajne evidencije donosi ministar pravde Bosne i
Hercegovine." Condition: the rulebook is on the misdemeanour record. Compliant: the Minister of Justice adopts it. -/
def minister : Norm Situation Adoption :=
  { source := misdemeanourLaw "čl. 37 st. 6"
    enacted := 20070612
    scope := fun s => s.record = .misdemeanour
    deontic := .duty fun _ c => c.adopter = .ministerOfJustice }

/-- Čl. 23 st. 1 tač. b with čl. 20 st. 1 and 21: "Na prijedlog direktora Agencije, Vijeće ministara donijet će …
Pravilnik o sadržaju i načinu vođenja evidencija". Condition: the rulebook is on a record of čl. 20. Compliant: the
Council of Ministers adopts it, on the director's proposal. -/
def council : Norm Situation Adoption :=
  { source := agencyLaw "čl. 23 st. 1 tač. b"
    enacted := 20080722
    scope := fun s => OfAgency s.record
    deontic := .duty fun _ c => c.adopter = .councilOfMinisters ∧ c.onDirectorsProposal = true }

/-- The witness: after 22. 7. 2008 the rulebook on the content and keeping of the misdemeanour record is to be
adopted, and the Agency's director has proposed it. -/
def witness : Situation := { record := .misdemeanour, proposed := true }

theorem collide : Collide minister council witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  rintro c ⟨h, h', _⟩
  exact absurd (h.symm.trans h') (by decide)

/-- *Lex specialis* points to čl. 37 st. 6: one record out of those of čl. 20. -/
theorem specialis : PrevailsBy .specialis minister council :=
  ⟨rfl, rfl, fun _ h => Or.inl h, { witness with record := .fines }, Or.inr (Or.inl rfl),
    fun h => Record.noConfusion h⟩

/-- *Lex posterior* points to the Agency law. -/
theorem posterior : PrevailsBy .posterior council minister :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rulebook on the misdemeanour record falls under both rules: under čl. 37 st. 6 by its subject, under čl. 23
st. 1 tač. b because the record is one the Agency keeps (čl. 20 st. 1 tač. g). It cannot be the Minister's and the
Council's. The earlier law is the narrower and the later one the broader, so no rule settles the pair. -/
theorem conflict : GenuineConflict minister council :=
  ⟨witness, collide, unsettled_specialis_posterior specialis posterior⟩

/-! ## Controls: the other readings -/

/-- The posterior rule alone settles two such norms when the earlier one is not strictly narrower. -/
theorem settled_of_not_narrower {b : Norm Situation Adoption} (hord : SameOrder b minister)
    (hrank : SameRank b minister) (hact : b.source.act ≠ minister.source.act)
    (hdate : minister.enacted < b.enacted) (hspec : ¬ MoreSpecific minister b)
    (hy : ¬ b.yields minister.source) : Settled b minister := by
  refine ⟨⟨.posterior, rfl, hord, hrank, hact, by decide, hdate⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hspec hp.2.2
  | posterior => exact Nat.lt_asymm hdate hp.2.2.2.2
  | express => exact hp.elim hy (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · have e : b.source.rank = minister.source.rank := hrank
      rw [e] at h
      exact Nat.lt_irrefl _ h
    · exact Rank.noConfusion h
    · exact h

/-- The Agency law's rule taken for the item of čl. 20 st. 1 that names the misdemeanour record alone. -/
def councilItem : Norm Situation Adoption :=
  { council with
    source := agencyLaw "čl. 23 st. 1 tač. b with čl. 20 st. 1 tač. g"
    scope := fun s => s.record = .misdemeanour }

/-- On that comparison the scopes are equal and the later law prevails. -/
theorem settled_if_item_alone : Settled councilItem minister :=
  settled_of_not_narrower rfl rfl (by decide) (by decide)
    (fun h => h.2.elim fun _ h => h.2 h.1) (fun h => h)

/-- The Agency law's rule with the director's proposal as its condition. -/
def councilIfProposed : Norm Situation Adoption :=
  { council with scope := fun s => OfAgency s.record ∧ s.proposed = true }

/-- Then the conditions cross and the later law prevails. -/
theorem settled_if_proposal_is_condition : Settled councilIfProposed minister :=
  settled_of_not_narrower rfl rfl (by decide) (by decide)
    (fun h => Bool.noConfusion (h.1 { witness with proposed := false } rfl).2) (fun h => h)

/-- If each law only asked that its body adopt a rulebook, whatever the other adopts, both could be honoured: a
conduct is then the list of adoptions. -/
theorem no_collision_if_each_may_have_its_own :
    ∃ cs : List Adoption, (∃ c ∈ cs, c.adopter = .ministerOfJustice) ∧
      (∃ c ∈ cs, c.adopter = .councilOfMinisters ∧ c.onDirectorsProposal = true) :=
  ⟨[⟨.ministerOfJustice, false⟩, ⟨.councilOfMinisters, true⟩],
    ⟨⟨.ministerOfJustice, false⟩, by simp, rfl⟩, ⟨⟨.councilOfMinisters, true⟩, by simp, rfl, rfl⟩⟩

end BihLaw.Findings.Bih3035CrossCheck
