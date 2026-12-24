import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1472 (rejected): a new contract offered to a worker with changed working capacity (Kanton 10 Zakon o radu čl. 73) vs public-sector admission only after a public notice (Uredba o postupku prijema čl. 4 st. 1, čl. 5 tač. a)

Formalized in MH-1046. Zakon o radu: Narodne novine Hercegbosanske županije 10/22; the decree: 4/23; both as published.

**Why the finding is rejected.** Čl. 73 can be met without any 'prijem u radni odnos', the only thing the decree regulates (čl. 1
st. 1, čl. 4 st. 1).

* In the law an employment relation is what is founded ('zasniva se') when a contract is concluded and work begins (čl. 4 st. 1,
  čl. 20 st. 3), and the notice of čl. 20 st. 4 belongs to that founding. The person of čl. 73 is a 'radnik' (čl. 6: already
  employed), whose relation goes on. The new contract changes the work done in it.
* Čl. 73 asks for an offer of a new contract, not for a dismissal. Dismissing such a worker is a separate step with its own
  conditions (čl. 74).
* Čl. 5 tač. a of the decree does not say otherwise. It names 'otkaza s ponudom izmijenjenog ugovora o radu' (law čl. 107). There
  the contract is terminated (čl. 94 tač. f), so what follows can be called a new admission, and the limiting words (the same
  education and experience) keep their effect for that case. They say nothing on a contract changed without a dismissal.

So an employer who offers the new contract during the employment honours both (`no_collision`). Only one who chooses to dismiss first
comes under the decree, and the law does not ask for that. The FBiH decree led BIH-0050 to the same view of its tač. a.

The candidate's reading, that every new contract with the employer is an admission, does collide (`collide_if_every_contract`); it
is shown and not taken.

Modelling choices. Situation: a worker the competent institution found to have a changed working capacity (category II), at an
employer of the decree. Conduct: how the worker is offered other work, and whether a notice was published. The case of čl. 5 tač. a
depends on the way chosen (a dismissal), so it is part of the decree's compliance condition, not an `Exception` on situations.
-/

namespace BihLaw.Findings.Bih1472

/-- A worker employed by an employer of the decree (čl. 1 st. 1). -/
structure Case where
  /-- The employer is under a special admission regime (decree čl. 1 st. 1 and 2). -/
  specialRegime : Bool
  /-- 'promijenjena radna sposobnost (invalid II. kategorije)', found by the competent institution. -/
  changedCapacity : Bool
  /-- Work the worker can do exists, or the worker can be moved to other work after retraining. -/
  suitableWork : Bool
  /-- The new post has the same conditions of education and experience, and the worker meets them (decree čl. 5 tač. a). -/
  sameConditionsMet : Bool
  /-- If a notice were published, the worker would be the first on the list (decree čl. 12 st. 5). -/
  wouldBeFirst : Bool
  deriving Repr

/-- How the worker is offered the other work. -/
inductive Way where
  /-- A new contract in writing during the employment, without a dismissal. -/
  | duringEmployment
  /-- A dismissal with an offer of a changed contract (law čl. 107). -/
  | dismissalWithOffer
  | noOffer
  deriving Repr, DecidableEq

structure Conduct where
  way : Way
  notice : Bool
  deriving Repr

/-- Two readings of 'prijem u radni odnos' in the decree. -/
inductive Reading where
  /-- The founding of an employment relation, a new contract after a dismissal included. Taken here. -/
  | foundsRelation
  /-- Every new contract with the employer. Not taken. -/
  | everyContract
  deriving Repr, DecidableEq

/-- Law čl. 73: "Ako mjerodavna ustanova za medicinsko vještačenje zdravstvenog stanja ocijeni da kod radnika postoji promijenjena
radna sposobnost (invalid II. kategorije), poslodavac mu je dužan u pisanoj formi ponuditi novi ugovor o radu za obavljanje poslova
za koje je radnik sposoban, ako takvi poslovi postoje, odnosno ako uz prekvalifikaciju i dokvalifikaciju postoji mogućnost
rasporeda radnika na druge poslove." Čl. 1: it yields to another law or a treaty. -/
def newContract : Norm Case Conduct :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
                gazette := "Narodne novine Hercegbosanske županije 10/22", article := "čl. 73" }
    enacted := 20220921
    scope := fun s => s.changedCapacity = true ∧ s.suitableWork = true
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ c => c.way ≠ .noOffer }

/-- The conduct is an admission that needs a notice: on the reading `r` it is a 'prijem u radni odnos', and it is not the case of
čl. 5 tač. a (given on the wide reading to a contract without a dismissal too, the more lenient choice). -/
def NeedsNotice (r : Reading) (s : Case) : Way → Prop
  | .noOffer => False
  | .dismissalWithOffer => s.sameConditionsMet = false
  | .duringEmployment => r = .everyContract ∧ s.sameConditionsMet = false

/-- Decree čl. 4 st. 1: "Postupak prijema u radni odnos … vrši se na temelju provedene procedure obveznog javnog oglašavanja za
prijem u radni odnos." Čl. 5 tač. a excepts "otkaza s ponudom izmijenjenog ugovora o radu za radno mjesto koje podrazumijeva iste
uvjete glede stručne spreme i radnog iskustva, ukoliko radnik za to novo radno mjesto ispunjava navedene uvjete, osim izmjene u
pogledu trajanja ugovora o radu". Čl. 12 st. 5: the first on the list is admitted. Čl. 1: not under a special regime. -/
def noticeFirst (r : Reading) : Norm Case Conduct :=
  { source := { jurisdiction := .canton "10", rank := .bylaw,
                act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji",
                gazette := "Narodne novine Hercegbosanske županije 4/23", article := "čl. 4 st. 1, čl. 5 tač. a, čl. 12 st. 5" }
    enacted := 20230420
    scope := fun s => s.specialRegime = false
    yields := fun src => src.act ≠ "Zakon o radu"
    deontic := .duty fun s c => NeedsNotice r s c.way → c.notice = true ∧ s.wouldBeFirst = true }

/-- A new contract offered during the employment honours both norms, whatever the new post. -/
theorem no_collision (s : Case) : ¬ Collide newContract (noticeFirst .foundsRelation) s :=
  fun ⟨_, _, h⟩ => h ⟨.duringEmployment, false⟩ ⟨fun h => Way.noConfusion h, fun h => Reading.noConfusion h.1⟩

/-- The rejection of BIH-1472. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt newContract (noticeFirst .foundsRelation) s :=
  fun s h => no_collision s h.1

/-- The candidate's witness: a driver of a municipal public utility who may no longer drive; the only other work is a doorkeeper's,
a post with other conditions, and another candidate would be first on the list. -/
def driver : Case :=
  { specialRegime := false, changedCapacity := true, suitableWork := true, sameConditionsMet := false, wouldBeFirst := false }

/-- Both norms govern the driver's case (the rejection is not vacuous). -/
theorem both_apply (r : Reading) : newContract.applies driver ∧ (noticeFirst r).applies driver :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl⟩

/-- On the reading not taken the norms collide in the driver's case. -/
theorem collide_if_every_contract : Collide newContract (noticeFirst .everyContract) driver := by
  refine ⟨(both_apply .everyContract).1, (both_apply .everyContract).2, ?_⟩
  intro ⟨w, n⟩ ⟨ho, hd⟩
  cases w with
  | noOffer => exact ho rfl
  | dismissalWithOffer => exact Bool.false_ne_true (hd rfl).2
  | duringEmployment => exact Bool.false_ne_true (hd ⟨rfl, rfl⟩).2

end BihLaw.Findings.Bih1472
