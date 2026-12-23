import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0902: an engineer who designs and builds his own individual house may supervise the building himself (Kanton 10 Zakon o građenju čl. 20 st. 9) and, as an investor who is also designer and contractor, must entrust the supervision to another person (čl. 20 st. 4)

Zakon o građenju (Narodne novine Hercegbosanske županije 3/16, as published):

* čl. 20 st. 4: "Investitor može biti ujedno projektant i izvođač, ali nadzor mora povjeriti drugoj pravnoj ili fizičkoj
  osobi koje ispunjava uvjete za nadzor prema ovom Zakonu."
* čl. 20 st. 9: "Fizička osoba koja je investitor individualnog stambenog objekta ili individualnog stambeno-poslovnog
  objekta za svoje potrebe može sama projektirati i obavljati nadzor građenja iz oblasti za koju ima visoku stručnu spremu
  ili višu stručnu spremu, ako je diplomirani inženjer s radnim iskustvom od pet godina ili inženjer s radnim iskustvom od
  deset godina i s položenim stručnim ispitom."

Formalized in MH-838.

**Designer and contractor.** In this act both are persons registered for the activity (čl. 21 st. 1, čl. 22 st. 1), and a
natural person may be either (čl. 21 st. 2 tač. b, čl. 22 st. 3); no clause forbids being both. The fields `designer` and
`contractor` mean that capacity.

**Priority.** One act, one date, and neither paragraph names the other. St. 4 is special by the investor's double role, for
any building and any investor; st. 9 by the person, the building, the purpose and the qualifications, whoever builds. Their
conditions cross, so *lex specialis* does not order them (`unsettled_within_act_of_incomparable`).

**What the theorem depends on.** Two other readings remove the conflict. Neither is what the words say, and each is proved
below so that a reader can see what turns on it:

1. *The duty of st. 4 binds every investor* (`settled_if_every_investor`): st. 9 would then be the narrower rule and prevail.
   But the duty stands in one sentence with the permission to be designer and contractor and limits it ("ali"); the duty of
   every investor to entrust supervision is already st. 2, and st. 4 adds to it only that the supervisor of an investor who
   designs and builds is *another* person. This is the difference from BIH-0778, whose duty is that of every investor.
2. *St. 9 is written for the investor who leaves the works to a contractor* (`no_collision_if_not_contractor`): it speaks of
   designing and supervising, not of building, and a builder who supervises himself defeats the purpose of supervision. But
   its conditions do not mention who builds, and no paragraph makes st. 4 an exception to it.
-/

namespace BihLaw.Findings.Bih0902

open BihLaw

/-- The investor's degree. -/
inductive Degree where
  /-- 'diplomirani inženjer' -/
  | graduateEngineer
  /-- 'inženjer' -/
  | engineer
  | none
  deriving DecidableEq

/-- An investor (čl. 20 st. 1) and the building. -/
structure Project where
  /-- 'fizička osoba' -/
  naturalPerson : Bool
  /-- 'individualni stambeni objekat ili individualni stambeno-poslovni objekat' -/
  individualHouse : Bool
  /-- 'za svoje potrebe' -/
  ownNeeds : Bool
  degree : Degree
  /-- the works supervised are in the field of the degree ('iz oblasti za koju ima visoku … ili višu stručnu spremu') -/
  inField : Bool
  /-- 'radno iskustvo', whole years -/
  years : Nat
  /-- 'položen stručni ispit' -/
  examPassed : Bool
  /-- the investor is the 'projektant' -/
  designer : Bool
  /-- the investor is the 'izvođač' -/
  contractor : Bool

/-- Who supervises the building. -/
inductive Supervision where
  /-- entrusted to another person who meets the act's conditions for supervision -/
  | another
  /-- the investor alone -/
  | self
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Hercegbosanske županije 3/16", article }

/-- Čl. 20 st. 9. Conditions encoded: natural person; individual residential or residential-business building; own needs;
supervision in the field of the degree; graduate engineer with five years or engineer with ten; exam passed (read as asked of
both). Allows: supervising alone. -/
def selfSupervision : Norm Project Supervision :=
  { source := src "čl. 20 st. 9"
    enacted := 20160517
    scope := fun p => p.naturalPerson = true ∧ p.individualHouse = true ∧ p.ownNeeds = true ∧ p.inField = true ∧
      ((p.degree = .graduateEngineer ∧ 5 ≤ p.years) ∨ (p.degree = .engineer ∧ 10 ≤ p.years)) ∧ p.examPassed = true
    deontic := .permission fun _ c => c = .self }

/-- Čl. 20 st. 4. Conditions encoded: the investor is at the same time ('ujedno') designer and contractor. Compliant: the
supervision is entrusted to another qualified person. -/
def entrustAnother : Norm Project Supervision :=
  { source := src "čl. 20 st. 4"
    enacted := 20160517
    scope := fun p => p.designer = true ∧ p.contractor = true
    deontic := .duty fun _ c => c = .another }

/-- A graduate civil engineer with six years of experience and the exam, registered for design and for building, designs and
builds a family house for himself. -/
def house : Project :=
  { naturalPerson := true, individualHouse := true, ownNeeds := true, degree := .graduateEngineer, inField := true,
    years := 6, examPassed := true, designer := true, contractor := true }

theorem house_permitted : selfSupervision.scope house :=
  ⟨rfl, rfl, rfl, rfl, Or.inl ⟨rfl, by decide⟩, rfl⟩

/-- The permission and the duty collide on every project under both paragraphs. -/
theorem collide_of (p : Project) (h9 : selfSupervision.scope p) (h4 : entrustAnother.scope p) :
    Collide selfSupervision entrustAnother p :=
  ⟨Norm.applies_of_no_exceptions rfl h9, Norm.applies_of_no_exceptions rfl h4, .self, rfl,
    fun h => Supervision.noConfusion h⟩

/-- The same engineer with the works left to a contractor: under st. 9 only. -/
def houseByContractor : Project := { house with contractor := false }

/-- An investor who designs and builds a building that is not an individual house: under st. 4 only. -/
def otherBuilding : Project := { house with individualHouse := false }

/-- The witness in words: a graduate civil engineer with six years of experience and the professional exam designs and builds
a family house for himself. Čl. 20 st. 9 lets him supervise the building himself; čl. 20 st. 4 obliges him, as investor,
designer and contractor in one, to entrust the supervision to another. One act, crossing conditions, no clause on
priority. -/
theorem conflict : GenuineConflict selfSupervision entrustAnother :=
  ⟨house, collide_of house house_permitted ⟨rfl, rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := houseByContractor) house_permitted (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := otherBuilding) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 20 st. 4 under the first reading **not** taken: its duty binds every investor. -/
def entrustEveryInvestor : Norm Project Supervision := { entrustAnother with scope := fun _ => True }

/-- Under that reading st. 9 is strictly narrower and prevails: he may supervise the house himself. -/
theorem settled_if_every_investor : Settled selfSupervision entrustEveryInvestor :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, otherBuilding, trivial, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 20 st. 9 under the second reading **not** taken: only for the investor who is not the contractor. -/
def selfIfNotContractor : Norm Project Supervision :=
  { selfSupervision with scope := fun p => selfSupervision.scope p ∧ p.contractor = false }

/-- Under that reading no project falls under both paragraphs. -/
theorem no_collision_if_not_contractor (p : Project) : ¬ Collide selfIfNotContractor entrustAnother p :=
  fun ⟨⟨h9, _⟩, ⟨h4, _⟩, _⟩ => Bool.noConfusion (h9.2.symm.trans h4.2)

end BihLaw.Findings.Bih0902
