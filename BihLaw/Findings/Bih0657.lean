import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0657: removal of a small dwelling by a registered craftsman: allowed as 'građenje' (čl. 99 st. 2 with čl. 2 st. 1 tač. 14) vs removal works only by a legal person (čl. 153 st. 6)

Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24; 6/16 with
the amending laws applied by hand in MH-163, no official consolidated text exists), čl. 2 st. 1 tač. 14, 26, 30, 31 and
47, čl. 99 st. 1–2, čl. 100 st. 6, čl. 153 st. 6. Formalized in MH-728.

**The reading the finding rests on** (`Reading.defined`): 'građenjem' in čl. 99 st. 2 has the meaning čl. 2 st. 1 gives
it: "Izrazi upotrijebljeni u ovom Zakonu imaju sljedeća značenja: … 14. Građenje je materijalizacija neke
građevinsko-tehničke zamisli u prostoru … Građenjem se smatraju i radovi rekonstrukcije, dogradnje, nadziđivanja /
nadgradnje, sanacije, rehabilitacije, konzervacije, izgradnje privremenih građevina i uklanjanje građevina." The
definition is given for the whole act without a reservation, and names removal. On the narrower reading, 'građenje
individualnih stambenih objekata' as putting such buildings up (`Reading.erectionOnly`), nothing collides
(`no_conflict_if_erection_only`).

Modelling choices.
* Situation: a work on a building and the person who is to carry it out. Conduct: whether that person carries it out.
* Čl. 153 st. 6 ends 'sukladno članku 99. ovog Zakona'. Read as naming the article under which the legal person is
  authorised as a contractor, not as giving way to čl. 99: the sentence says 'samo pravna osoba', which čl. 99 (natural
  persons too) does not. So `yields` is left at its default. Read as a reservation for čl. 99 st. 2, it would settle the
  pair for the craftsman; the finding's `explanation` states this doubt.
* Priority: one act; the conditions cross (`incomparable`): čl. 99 st. 2 takes every kind of building work on small
  dwellings, čl. 153 st. 6 the removal of every building.
-/

namespace BihLaw.Findings.Bih0657

open BihLaw

/-- The person who is to carry out the work. -/
inductive Person where
  /-- 'fizička osoba - obrtnik' -/
  | craftsman
  /-- 'pravna osoba' -/
  | legalPerson
  | otherNaturalPerson
  deriving DecidableEq

inductive Work where
  /-- putting a new building up -/
  | erection
  /-- reconstruction, extension, repair and the other works čl. 2 st. 1 tač. 14 lists beside removal -/
  | worksOnExisting
  /-- 'uklanjanje građevina': 'rušenje ili demontaža građevine ili njenog dijela' (čl. 2 st. 1 tač. 26) -/
  | removal
  deriving DecidableEq

inductive Building where
  /-- 'individualni stambeni objekat' (čl. 2 st. 1 tač. 30) -/
  | individualDwelling
  /-- 'individualni stambeno-poslovni objekat' (tač. 31) -/
  | dwellingWithBusiness
  | other
  deriving DecidableEq

structure Job where
  person : Person
  /-- 'registrirani za obavljanje djelatnosti građenja' -/
  registeredForBuilding : Bool
  /-- holds the 'ovlaštenje Ministarstva' (čl. 99 st. 1, čl. 100 st. 6) -/
  ministryAuthorisation : Bool
  work : Work
  building : Building
  /-- 'korisna površina', in m² -/
  usableArea : Nat
  /-- 'objekt za koji nije potrebno ishoditi odobrenje za građenje' -/
  permitFree : Bool

/-- What 'građenjem' in čl. 99 st. 2 means. -/
inductive Reading where
  /-- as čl. 2 st. 1 tač. 14 defines it, removal included -/
  | defined
  /-- putting buildings up -/
  | erectionOnly

/-- The works that are 'građenje' on each reading. -/
def IsBuilding : Reading → Work → Prop
  | .defined, _ => True
  | .erectionOnly, w => w = .erection

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- Čl. 99 st. 2: "Fizičke osobe - obrtnici, registrirani za obavljanje djelatnosti građenja mogu se baviti građenjem
individualnih stambenih objekata korisne površine do 300 m² i stambeno poslovnih objekata korisne površine do 300 m² i
svih objekata za koje nije potrebno ishoditi odobrenje za građenje."

Conditions encoded: a craftsman registered for building, with the Ministry's authorisation (st. 1: "uz uvjet da posjeduje
ovlaštenje Ministarstva"; čl. 100 st. 6), a work that is 'građenje' on the reading, on a dwelling or a dwelling with
business space of up to 300 m² (inclusive) or an object that needs no building permit. Allows: carrying it out. -/
def craftsmenMayBuild (r : Reading) : Norm Job Bool :=
  { source := src "čl. 99 st. 2"
    enacted := 20160726
    scope := fun j => j.person = .craftsman ∧ j.registeredForBuilding = true ∧ j.ministryAuthorisation = true ∧
      IsBuilding r j.work ∧
      ((j.building = .individualDwelling ∧ j.usableArea ≤ 300) ∨
        (j.building = .dwellingWithBusiness ∧ j.usableArea ≤ 300) ∨ j.permitFree = true)
    deontic := .permission fun _ carriesOut => carriesOut = true }

/-- Čl. 153 st. 6: "Poslove uklanjanja može da radi samo pravna osoba ovlaštena za poslove izvođača građevinskih radova,
sukladno članku 99. ovog Zakona."

Conditions encoded: a removal, of any building. Compliant: whoever carries it out is a legal person registered and
authorised as a contractor (čl. 99 st. 1). -/
def removalByLegalPerson : Norm Job Bool :=
  { source := src "čl. 153 st. 6"
    enacted := 20160726
    scope := fun j => j.work = .removal
    deontic := .duty fun j carriesOut => carriesOut = true →
      j.person = .legalPerson ∧ j.registeredForBuilding = true ∧ j.ministryAuthorisation = true }

/-- A registered and authorised craftsman is to demolish a dilapidated family house of 150 m². -/
def house : Job :=
  { person := .craftsman, registeredForBuilding := true, ministryAuthorisation := true, work := .removal,
    building := .individualDwelling, usableArea := 150, permitFree := false }

theorem house_small : (craftsmenMayBuild .defined).scope house :=
  ⟨rfl, rfl, rfl, trivial, Or.inl ⟨rfl, by decide⟩⟩

theorem collide : Collide (craftsmenMayBuild .defined) removalByLegalPerson house :=
  ⟨Norm.applies_of_no_exceptions rfl house_small, Norm.applies_of_no_exceptions rfl rfl,
    true, rfl, fun h => Person.noConfusion (h rfl).1⟩

/-- The conditions cross: the craftsman putting the same house up is under čl. 99 st. 2 only, the removal of another
building of 1.000 m² under čl. 153 st. 6 only. -/
theorem incomparable :
    ¬ MoreSpecific (craftsmenMayBuild .defined) removalByLegalPerson ∧
      ¬ MoreSpecific removalByLegalPerson (craftsmenMayBuild .defined) := by
  constructor
  · exact not_moreSpecific_of (t := { house with work := .erection })
      ⟨rfl, rfl, rfl, trivial, Or.inl ⟨rfl, by decide⟩⟩ (fun h => Work.noConfusion h)
  · refine not_moreSpecific_of (t := { house with building := .other, usableArea := 1000 }) rfl ?_
    rintro ⟨_, _, _, _, ⟨h, _⟩ | ⟨h, _⟩ | h⟩
    · exact Building.noConfusion h
    · exact Building.noConfusion h
    · exact Bool.noConfusion h

/-- The witness in words: the owner of a dilapidated family house of 150 m² of usable area, with a removal permit,
engages a craftsman registered for building and authorised by the Ministry to demolish it. Removal is 'građenje' by the
act's definition and the house an individual dwelling of up to 300 m², so čl. 99 st. 2 allows the craftsman to do it;
the work is a removal, so čl. 153 st. 6 leaves it to a legal person only. One act, crossing conditions, no clause on
priority: the collision is genuine on the defined reading. -/
theorem conflict : GenuineConflict (craftsmenMayBuild .defined) removalByLegalPerson :=
  ⟨house, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: if 'građenjem' in čl. 99 st. 2 means putting buildings up only, no work is under both. -/
theorem no_conflict_if_erection_only : ¬ GenuineConflict (craftsmenMayBuild .erectionOnly) removalByLegalPerson := by
  rintro ⟨j, ⟨h, h', _⟩, _⟩
  have e : j.work = .erection := h.1.2.2.2.1
  have r : j.work = .removal := h'.1
  rw [e] at r
  cases r

end BihLaw.Findings.Bih0657
