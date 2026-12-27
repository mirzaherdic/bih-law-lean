import BihLaw.Findings.Bih3756

/-!
# BIH-3757: a home searched without witnesses (RS Zakon o krivičnom postupku čl. 128 st. 1) vs a search is made in the presence of two witnesses (Ustav Republike Srpske čl. 24 st. 2)

Formalized in MH-2479.

**The code**, čl. 128 st. 1: 'Овлашћено службено лице може ући у стан и друге просторије без налога и без свједока, по потреби, извршити претресање ако …', then the grounds (`Ground`). St. 3 asks for a report to the prosecutor only. The code does not
limit the permission to cases in which no witness can be found. Under a warrant it asks for two witnesses itself (čl. 124 st. 4).

**The Constitution**, čl. 24: st. 1 'Stan je nepovrediv.' St. 2 on entry and search on a court's warrant against the holder's will, and then: 'Pretres se vrši u prisustvu dva svjedoka.' St. 3 'Službeno lice može, pod uslovima utvrđenim zakonom, ući u
tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine.'

**Readings** (`Reading`):
* `.everySearch`, the theorem's: the sentence on witnesses has no limit ('Pretres se vrši'), and st. 3 lifts one requirement by name, the court's decision ('i bez odluke suda'). Where the code means both it says both ('без налога и без свједока').
* `.underWarrant`: the sentence stands in the paragraph on warrants and belongs to it alone. Then st. 3 is silent on witnesses, its 'pod uslovima utvrđenim zakonom' leaves them to the law, and nothing collides (`no_collision_if_under_warrant`). This is
  the main objection; the text does not exclude it.

A search the occupant wishes is not 'protiv volje' and is left out of the constitutional norm. Čl. 49 st. 5 (in line with the Convention's čl. 8) takes no guarantee away (`Bih3756`).
-/

namespace BihLaw.Findings.Bih3757

open Bih3756 (zkpSource ustavSource unsettled prevails)

/-- The grounds of ZKP čl. 128 st. 1. -/
inductive Ground where
  /-- 'ако станар тог стана то жели' -/
  | occupantWishes
  /-- 'ако неко зове у помоћ' -/
  | callForHelp
  /-- 'ако је потребно ухватити учиниоца кривичног дјела који је затечен на дјелу' -/
  | catchOffender
  /-- 'ради безбједности људи и имовине' -/
  | safety
  /-- a person who by a court's order is to be detained or brought by force is there -/
  | toDetainOrBring
  /-- a person hiding from prosecution is there -/
  | hiding
  deriving Repr, DecidableEq

structure Entry where
  ground : Ground
  /-- a court has issued a search warrant -/
  warrant : Bool
  /-- 'по потреби': a search is needed -/
  searchNeeded : Bool
  /-- adults who could serve as witnesses are at hand -/
  witnessesAtHand : Bool
  deriving Repr

structure Conduct where
  search : Bool
  /-- how many citizens attend as witnesses -/
  witnesses : Nat
  deriving Repr

inductive Reading where
  | everySearch
  | underWarrant
  deriving Repr, DecidableEq

/-- ZKP čl. 128 st. 1 (quoted above): no warrant, one of the grounds (every `Ground` is one), a search is needed. Allowed: the search, with any number of witnesses, also none. -/
def withoutWitnesses : Norm Entry Conduct :=
  { source := zkpSource "čl. 128 st. 1"
    scope := fun s => s.warrant = false ∧ s.searchNeeded = true
    deontic := .permission fun _ c => c.search = true }

/-- Constitution čl. 24 st. 2, second sentence (quoted above): a search against the holder's will; on the narrower reading only one under a warrant. Compliant: at least two witnesses if a search is made. -/
def twoWitnesses (r : Reading) : Norm Entry Conduct :=
  { source := ustavSource "čl. 24 st. 2"
    scope := fun s => s.ground ≠ .occupantWishes ∧ (r = .underWarrant → s.warrant = true)
    deontic := .duty fun _ c => c.search = true → 2 ≤ c.witnesses }

/-- An offender caught in the act has run into a flat; no warrant; a search is needed; two neighbours are at hand. -/
def witness : Entry := ⟨.catchOffender, false, true, true⟩

theorem law_applies : withoutWitnesses.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem const_applies : (twoWitnesses .everySearch).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨fun h => Ground.noConfusion h, fun h => Reading.noConfusion h⟩

/-- The witness in words: a burglar caught in the act runs into a flat. The officer follows, searches it for the burglar and calls nobody, although two neighbours stand on the stairs. ZKP čl. 128 st. 1 allows the search 'без свједока'; the Constitution,
which here lifts only the need for a court's decision, has a search made in the presence of two witnesses. -/
theorem conflict : GenuineConflict withoutWitnesses (twoWitnesses .everySearch) :=
  ⟨witness, ⟨law_applies, const_applies, ⟨true, 0⟩, rfl, fun h => absurd (h rfl) (by decide)⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (twoWitnesses .everySearch) withoutWitnesses witness :=
  prevails rfl rfl rfl id id const_applies law_applies

/-! ## Controls -/

/-- If the sentence on witnesses belongs to searches under a warrant alone, nothing collides. -/
theorem no_collision_if_under_warrant (s : Entry) : ¬ Collide withoutWitnesses (twoWitnesses .underWarrant) s :=
  fun h => Bool.noConfusion (h.1.1.1.symm.trans (h.2.1.1.2 rfl))

/-- A search the occupant wishes collides with nothing. -/
theorem no_collision_if_occupant_wishes (r : Reading) (s : Entry) (h : s.ground = .occupantWishes) : ¬ Collide withoutWitnesses (twoWitnesses r) s :=
  fun hc => hc.2.1.1.1 h

end BihLaw.Findings.Bih3757
