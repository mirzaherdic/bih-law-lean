import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2642 (rejected): first application of a war invalid after 10 September 2021: the rulebook 41/04 with its military List (čl. 2) vs the Lista invaliditeta 63/21 (čl. 1 st. 3)

Rejected in MH-3072.

* Rulebook 41/04 čl. 2: 'Procenat vojnog invaliditeta utvrđuje se na osnovu odredaba ovog pravilnika i Liste procenta vojnog invaliditeta …'
* List 63/21 čl. 1 st. 3: 'Za lica koja prvi put podnose zahtjev za ostvarivanje prava u bilo kojoj oblasti invaliditeta primjenjuje se ova Lista
  invaliditeta.'
* List 63/21 čl. 1 st. 1: for persons who acquired their rights before, 'u primjeni ostaju svi pravilnici koji su bili na snazi do donošenja ove
  Liste invaliditeta i to: Pravilnik o utvrđivanju procentu vojnog invaliditeta ("Službene novine Federacije BiH", br. 41/04, 17/13 i 34/18),
  Lista vojnog invaliditeta ("Službene novine Federacije BiH", broj 41/04), …'.

Two bylaws of one legal order, neither issued under the other. The List is the later one, and it speaks of the rulebook 41/04 by name: it leaves it
in use for earlier beneficiaries (st. 1) and puts itself in its place for first applicants in any field (st. 3). That is read as a clause that
overrides the older rulebook (`overrides`), an inference from st. 1 and 3 together, not a clause 'bez obzira na'. So the pair is settled for the
List (`settled`). The later date alone gives the same, since the rulebook also covers new assessments of recognised invalids (its čl. 16) and is
not the narrower rule (`settled_by_date`). Were the rulebook compared for first applicants only, and the List's words on it left out, the earlier
special rule would stand against the later general one and the conflict would be genuine (`conflict_if_only_first_applicants`).

The amendments 17/13 and 34/18 of the rulebook are not in the corpus. Both are older than the List, which names them, so they do not
change which of the two acts is later or what the List says of the rulebook.
-/

namespace BihLaw.Findings.Bih2642

/-- A request to have a percentage of disability set. -/
structure Request where
  /-- For military disability under the law on the rights of veterans. -/
  military : Bool
  /-- The person applies for the first time (else: had acquired the right before the List entered into force). -/
  first : Bool
  deriving Repr, DecidableEq

/-- The list by which the percentage is set. -/
inductive UsedList where
  | military4104
  | list6321
  deriving Repr, DecidableEq

def militaryRulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o utvrđivanju procenta vojnog invaliditeta"
    gazette := "Službene novine Federacije BiH 41/04 (17/13, 34/18 not included)", article := "čl. 2" }

def newListSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := "čl. 1 st. 3" }

/-- Rulebook 41/04 čl. 2 (quoted above). Condition encoded: military disability (čl. 1), at a first request or a later one (čl. 16). In force on
the day after 31 July 2004 (čl. 19). -/
def military : Norm Request UsedList :=
  { source := militaryRulebook
    enacted := 20040801
    scope := fun r => r.military = true
    deontic := .duty fun _ c => c = .military4104 }

/-- List čl. 1 st. 3 (quoted above), without what st. 1 says of the older rulebook. Condition encoded: a first request, in any field. In force 30
days after 11 August 2021 (čl. 14). -/
def newListAlone : Norm Request UsedList :=
  { source := newListSource
    enacted := 20210910
    scope := fun r => r.first = true
    deontic := .duty fun _ c => c = .list6321 }

/-- List čl. 1 st. 3 read with st. 1, which names the rulebook 41/04 and keeps it for earlier beneficiaries only. -/
def newList : Norm Request UsedList :=
  { newListAlone with overrides := fun src => src.act = militaryRulebook.act }

/-- The rulebook is not the narrower rule: it also covers an invalid recognised before the List. -/
theorem military_not_narrower : ¬ MoreSpecific military newListAlone :=
  not_moreSpecific_of (t := { military := true, first := false }) rfl (fun h => Bool.noConfusion h)

theorem nothing_for_military : ∀ β, ¬ PrevailsBy β military newListAlone := by
  intro β hp
  cases β with
  | specialis => exact military_not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The later act prevails, also without the clause. -/
theorem settled_by_date : Settled newListAlone military :=
  ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, nothing_for_military⟩

/-- The List prevails by its own words on the rulebook. -/
theorem settled : Settled newList military := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nothing_for_military .specialis hp
  | posterior => exact nothing_for_military .posterior hp
  | superior => exact nothing_for_military .superior hp
  | express => exact nothing_for_military .express hp

theorem not_genuine : ¬ GenuineConflict newList military :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The rulebook compared for first applicants only. -/
def militaryFirst : Norm Request UsedList :=
  { military with scope := fun r => r.military = true ∧ r.first = true }

/-- Control: an earlier special rule against a later general one, with the List's words on the rulebook left out. -/
theorem conflict_if_only_first_applicants : GenuineConflict militaryFirst newListAlone :=
  ⟨{ military := true, first := true },
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => UsedList.noConfusion (h.1.symm.trans h.2)⟩,
   unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { military := false, first := true }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2642
