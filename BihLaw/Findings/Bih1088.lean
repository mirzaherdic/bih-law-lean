import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1088 (rejected): a child over 15 without finished primary school in primary education for adults in Srednjobosanski kanton: participants' funds as a source of finance (Zakon o obrazovanju odraslih osoba čl. 40 st. 2, 41 st. 1 tač. a) vs free primary education for every child under 18 (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5–6)

Formalized in MH-924. Adult education law: Službene novine Srednjobosanskog kantona 5/17, 10/21 (10/21 changes none of the
articles used).

Framework law (Službeni glasnik BiH 18/03) čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje
osigurava se svoj djeci.' st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života.' čl. 1:
the cantonal authorities and the institutions registered for adult education too 'obavezni su primjenjivati i poštivati
principe i norme utvrđene ovim zakonom'. čl. 20 st. 3: cantonal laws regulate adult education 'u skladu s principima i
standardima definiranim ovim zakonom'.

Adult education law čl. 40 st. 2: 'Sredstva za finansiranje obrazovanja odraslih osoba mogu biti osigurana iz javnih
sredstava, sredstava poslodavaca, polaznika i drugih izvora u skladu sa zakonom.' čl. 41 st. 1 tač. a: the budget must hold
funds 'za troškove izvođenja programa osnovnog obrazovanja odraslih za osobe koje imaju neprekidno mjesto prebivališta na
području Kantona najmanje godinu dana prije raspisivanja javnoga poziva'. čl. 19 st. 3: a participant may be 'osoba starija od
15 godina koja nije završila osnovno obrazovanje'. čl. 21 tač. c: the contract has provisions 'o iznosu školarine'.

**Why the finding is rejected.** The claim needs a cantonal norm that allows a child to be charged. There is none:
* čl. 40 st. 2 lists the sources of finance of adult education as a whole and lets funds come from them 'u skladu sa
  zakonom'. The words close the sentence and go with 'mogu biti osigurana', so participants' funds are allowed only as far as
  the law allows them (`Clause.boundsAll`). The framework law, which binds the canton and the provider, does not allow
  them for the primary education of a child.
* čl. 41 st. 1 tač. a is a minimum the budget must hold; it does not forbid funding others.
* čl. 21 tač. c asks the contract to state the tuition and does not say that it is above zero.

So a provider that charges the child breaches the framework law without a cantonal permission (`no_collision`). Only if the
closing words are tied to 'drugih izvora' alone (`Clause.otherSourcesOnly`) and the list is read as a permission to charge
each participant does a collision appear (`collide_if_unbounded`); that reading was not taken.

The twin BIH-0988 (Zeničko-dobojski kanton) was proved on another text: čl. 46 there lets the costs that public funds do not
cover be paid by the participants and has no such clause.
-/

namespace BihLaw.Findings.Bih1088

/-- What 'u skladu sa zakonom' in čl. 40 st. 2 goes with. -/
inductive Clause where
  /-- The whole sentence: funds from every listed source. -/
  | boundsAll
  /-- Only the last item, 'drugih izvora'. -/
  | otherSourcesOnly
  deriving DecidableEq

/-- A person in adult education in Srednjobosanski kanton. -/
structure Participant where
  /-- In a programme of primary education for adults (čl. 14 st. 2 tač. a). -/
  adultPrimary : Bool
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- Months of uninterrupted 'prebivalište' in the canton before the public call. -/
  residenceMonths : Nat
  /-- Public funds other than those čl. 41 st. 1 tač. a obliges the canton to hold cover the costs. -/
  otherPublicFunds : Bool
  /-- The costs of the person's place in the programme, in fening. -/
  cost : Nat

/-- The framework law's rule for this person: a child's primary education costs the child nothing. -/
def FrameworkAllows (p : Participant) (paid : Nat) : Prop :=
  p.adultPrimary = true ∧ p.ageMonths < 216 → paid = 0

/-- Framework čl. 16 st. 5–6 (quoted above). Conditions: primary education; under 18. Compliant: nothing is paid. -/
def frameworkFree : Norm Participant Nat :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }
    scope := fun p => p.adultPrimary = true ∧ p.ageMonths < 216
    deontic := .duty fun _ paid => paid = 0 }

/-- Adult education law čl. 40 st. 2 with čl. 41 st. 1 tač. a and čl. 19 st. 3 (quoted above).

Conditions: a participant (over 15, primary school not finished) in the primary programme, whose costs public funds do not
cover: fewer than 12 months of residence and no other public funds. Allowed: that the participant pays up to the costs and,
where the closing clause reaches participants' funds, only what the framework law allows. -/
def participantPays (c : Clause) : Norm Participant Nat :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
        gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article := "čl. 40 st. 2" }
    scope := fun p => p.adultPrimary = true ∧ 180 < p.ageMonths ∧ p.finishedPrimary = false ∧
      p.residenceMonths < 12 ∧ p.otherPublicFunds = false
    deontic := .permission fun p paid => paid ≤ p.cost ∧ (c = .boundsAll → FrameworkAllows p paid) }

/-- With participants' funds allowed only 'u skladu sa zakonom', nothing the canton allows is forbidden by the framework. -/
theorem no_collision (p : Participant) : ¬ Collide frameworkFree (participantPays .boundsAll) p := by
  intro ⟨⟨hf, _⟩, _, paid, hp, hn⟩
  exact hn (hp.2 rfl hf)

/-- The rejection of BIH-1088. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt frameworkFree (participantPays .boundsAll) p :=
  fun p h => no_collision p h.1

/-- The candidate's witness: a person of 16 who left school in the seventh grade moves from Zenica to Travnik in June and
enrols in September. The costs of 500 KM are an assumed figure. -/
def witness : Participant :=
  { adultPrimary := true, ageMonths := 195, finishedPrimary := false, residenceMonths := 3, otherPublicFunds := false,
    cost := 50000 }

/-- Both norms govern the witness (the theorem above is not vacuous). -/
theorem both_apply (c : Clause) : frameworkFree.applies witness ∧ (participantPays c).applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, by decide, rfl⟩⟩

/-- Čl. 40 st. 2 still lets an adult participant be charged: the clause does not empty the permission. -/
theorem adult_may_pay (p : Participant) (h : 216 ≤ p.ageMonths) :
    p.cost ≤ p.cost ∧ (Clause.boundsAll = .boundsAll → FrameworkAllows p p.cost) :=
  ⟨Nat.le_refl _, fun _ hc => absurd hc.2 (Nat.not_lt.mpr h)⟩

/-- The reading not taken: with the clause tied to 'drugih izvora' only, the canton would allow what the framework forbids. -/
theorem collide_if_unbounded : Collide frameworkFree (participantPays .otherSourcesOnly) witness :=
  ⟨(both_apply .otherSourcesOnly).1, (both_apply .otherSourcesOnly).2, 50000,
    ⟨Nat.le_refl _, fun h => Clause.noConfusion h⟩, fun h => absurd (show (50000 : Nat) = 0 from h) (by decide)⟩

end BihLaw.Findings.Bih1088
