import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1184, cross-check (MH-1237)

Second formalization, written without reading `BihLaw.Findings.Bih1184` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1237 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi/`,
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton čl. 6 st. 1: "Dječji vrtić mogu osnovati: 1. općine, 2. domaće pravne i fizičke osobe." St. 2: "Dječji vrtić
  mogu zajednički osnovati općine i domaća fizička i pravna osoba."
* State čl. 18 st. 3: "Privatnu predškolsku ustanovu mogu osnovati domaća i strana fizička i pravna lica, u skladu s
  principima utvrđenim ovim zakonom i ostalim uvjetima i kriterijima utvrđenim u propisima u oblasti odgoja i
  obrazovanja."

**Čl. 6 is a closed list.** It names who may found a kindergarten and marks the persons as 'domaće'; read as mere
examples the word would do nothing. The canton's general law confirms it: under Zakon o ustanovama čl. 5 an
institution may be founded by a "domaća i strana fizička i pravna osoba, ako … za određene ustanove nije zakonom
drukčije određeno", and čl. 6 is that different rule; under its čl. 7 st. 1 tač. 3 a person founds a public
institution only where a law expressly allows it, and cantonal čl. 1 st. 3 calls kindergartens public institutions.
So čl. 6 forbids a founder outside the list, and the general law gives way to it.

**The clause of čl. 18 st. 3.** 'Ostali uvjeti i kriteriji' are the *other* conditions of founding (premises, staff,
programme, funds: cantonal čl. 11). They do not reopen who may found: the sentence itself says 'domaća i strana', and
a canton that could strike out 'strana' by such a condition would leave the word without effect. They are encoded as a
condition of the permission (`otherConditionsMet`), and it is no `yields` clause.

**Same institution.** The cantonal law's 'dječji vrtić' founded by a person and the state law's private 'vrtić' (čl. 19)
are one thing: the state law calls private what a person founds, whatever the canton calls its service.

**The state law binds the canton.** Čl. 3: the education authorities of the cantons "obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom"; čl. 51: the cantons must within six months "donijeti svoje
zakone i uskladiti ih s ovim zakonom". That is a duty to align, not a clause by which the unaligned cantonal
provision gives way, so neither norm `yields`. The laws belong to two legal orders: *specialis* and *posterior*
do not reach across.

**Dates.** The cantonal law entered into force on the eighth day after 16 June 1998 (čl. 53), the state law on
the day after 20 November 2007 (čl. 55).
-/

namespace BihLaw.Findings.Bih1184CrossCheck

open BihLaw

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

inductive Founder where
  | municipality
  | domesticPerson
  | foreignPerson
  /-- a municipality with a domestic person (cantonal čl. 6 st. 2) -/
  | municipalityWithDomesticPerson
  deriving DecidableEq

/-- Somebody wants to found a kindergarten in the canton. -/
structure Situation where
  founder : Founder
  /-- the principles of the state law and the other conditions and criteria of the education regulations (premises,
  staff, programme, funds) are met; the founder's nationality is not one of them -/
  otherConditionsMet : Bool

structure Conduct where
  founds : Bool

/-- Cantonal čl. 6 st. 1 and 2: only the founders listed may found a kindergarten. -/
def cantonalFounders : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 6 st. 1"
    enacted := 19980624
    scope := fun _ => True
    deontic := .duty fun s c => c.founds = true →
      s.founder = .municipality ∨ s.founder = .domesticPerson ∨ s.founder = .municipalityWithDomesticPerson }

/-- State čl. 18 st. 3: domestic and foreign persons "mogu osnovati" a private institution, in accordance with the
law's principles and the other conditions and criteria. -/
def stateFounders : Norm Situation Conduct :=
  { source := stateLaw "čl. 18 st. 3"
    enacted := 20071121
    scope := fun s => (s.founder = .domesticPerson ∨ s.founder = .foreignPerson) ∧ s.otherConditionsMet = true
    deontic := .permission fun _ c => c.founds = true }

/-- A foreign person who meets every other condition. -/
def witness : Situation := { founder := .foreignPerson, otherConditionsMet := true }

theorem unsettled : ¬ Settled cantonalFounders stateFounders ∧ ¬ Settled stateFounders cantonalFounders :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a foreign person or company that meets every other condition founds a private kindergarten in the
canton. The state law allows it; the canton's list of founders has only municipalities and domestic persons. -/
theorem conflict : GenuineConflict cantonalFounders stateFounders := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨⟨Or.inr rfl, rfl⟩, ?_⟩, ⟨true⟩, rfl, fun h => ?_⟩, unsettled⟩
  · intro e he
    cases he
  · intro e he
    cases he
  · rcases h rfl with h | h | h <;> cases h

/-- The control: a domestic founder may found one under both laws. -/
theorem no_collision_domestic (s : Situation) (h : s.founder = .domesticPerson) :
    ¬ Collide cantonalFounders stateFounders s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (fun _ => Or.inr (Or.inl h))

end BihLaw.Findings.Bih1184CrossCheck
