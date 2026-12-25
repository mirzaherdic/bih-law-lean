import BihLaw.Defeasible

/-!
# BIH-2014: the costs of the examination of a safety worker the employer registered: the employer 'may' bear them (FBiH rulebook 83/21 čl. 17 st. 1) vs protective measures may cause the workers no financial obligations (FBiH Zakon o zaštiti na radu čl. 31)

Formalized in MH-1442. The conflict rests on a reading the text leaves open, so `conflict` takes it as a hypothesis (`protectiveMeasure`): that having
the designated safety worker examined is one of the 'mjere zaštite koje provodi poslodavac' of čl. 31.

* Rulebook (Službene novine Federacije BiH 83/21, 78/23) čl. 17 st. 1: 'Troškovi polaganja stručnog ispita … iznose 200,00 KM. Troškove polaganja
  stručnog ispita snosi kandidat koji se sam prijavi. Ukoliko poslodavac prijavi kandidata za polaganje stručnog ispita, poslodavac može da snosi
  troškove polaganja stručnog ispita.' Čl. 8 st. 3: a candidate may sit the examination only with proof that the costs are paid.
* Law (79/20) čl. 31: 'Mjere zaštite koje provodi poslodavac i koje se odnose na sigurnost i zaštitu zdravlja na radu ne smiju radnicima prouzrokovati
  finansijske obaveze.' Čl. 85 st. 2 tač. 5 fines the employer 'ako od radnika zahtijeva sudjelovanje u troškovima provođenja mjera zaštite na
  radu, član 31.'

**The open reading.** For it: the employer must designate a safety worker (čl. 34 st. 1), who must have the examination (st. 4); both stand in part three
of the law, the employer's obligations, as čl. 31 does; and the employer needs the examination for its own duty. Against it: the examination is also a
qualification the worker keeps; čl. 34 st. 4 puts the condition on the worker; for the training of čl. 46 the law says separately that it may cause
the worker no costs (čl. 47 st. 3) and says nothing of the kind of the examination; and čl. 34 st. 6 leaves the 'troškove polaganja' to the rulebook.
The law does not define 'mjere zaštite'. On the narrow reading nothing collides (`no_conflict_narrow`).

**'Može da snosi' as a permission not to pay.** The sentence before makes the candidate who registers alone pay; this one only lets the registering employer
pay. The rulebook of the same day for authorised organisations says that such an employer pays ('snosi poslodavac koji je prijavio kandidata', čl. 13
st. 1). As somebody must pay before the examination, an employer that does not pay leaves the costs to the candidate. Read only as a power to pay,
silent on the employer that does not, it would not collide (`no_conflict_as_power_to_pay`).

**Čl. 34 st. 6** lets the minister prescribe the costs of the examination. It does not say that čl. 31 gives way, so it is no `yields` clause.

**Priority.** A bylaw against its law: not settled.
-/

namespace BihLaw.Findings.Bih2014

open BihLaw

/-- A candidate for the examination of a safety worker. -/
structure Candidate where
  /-- a worker of the employer (law čl. 3 st. 1 tač. b) -/
  isWorker : Bool
  /-- the employer has jobs with increased risk and has designated the worker for the safety work (law čl. 34 st. 1) -/
  designated : Bool
  /-- the employer registered the candidate (rulebook čl. 7 st. 1); otherwise the candidate registered alone -/
  registeredByEmployer : Bool
  deriving Repr

/-- Who pays the 200 KM. -/
inductive Payer where
  | employer
  | candidate
  deriving Repr, DecidableEq

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja stručnog ispita"
    gazette := "Službene novine Federacije BiH 83/21, 78/23", article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article }

/-- The disputed reading: `Holds` means that the candidate's examination is a protective measure carried out by the employer. -/
def protectiveMeasure : OpenTerm Candidate :=
  { term := "Mjere zaštite koje provodi poslodavac i koje se odnose na sigurnost i zaštitu zdravlja na radu"
    source := lawSrc "čl. 31"
    decidedBy := "the labour inspection, then the court in misdemeanour proceedings"
    why := "the law does not define the measures and does not say whether the examination of the designated safety worker is one of them" }

/-- Rulebook čl. 17 st. 1, third sentence (quoted above). Condition: the employer registered the candidate. Allowed: that the employer pays, and that it does
not, which leaves the costs to the candidate. -/
def employerMayPay : Norm Candidate Payer :=
  { source := rulebookSrc "čl. 17 st. 1"
    enacted := 20211016
    scope := fun s => s.registeredByEmployer = true
    deontic := .permission fun _ p => p = .employer ∨ p = .candidate }

/-- Law čl. 31 (quoted above). Conditions: the person is a worker; the examination is a protective measure carried out by the employer (open term).
Compliant: the worker does not pay. -/
def noCostForWorkers : Norm Candidate Payer :=
  { source := lawSrc "čl. 31"
    enacted := 20201107
    scope := fun s => s.isWorker = true ∧ protectiveMeasure.Holds s
    deontic := .duty fun _ p => p ≠ .candidate }

/-- A worker designated for the safety work and registered by the employer. -/
def witness : Candidate := { isWorker := true, designated := true, registeredByEmployer := true }

theorem unsettled : ¬ Settled employerMayPay noCostForWorkers ∧ ¬ Settled noCostForWorkers employerMayPay :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: a foundry designates one of its workers for the safety work, registers the worker for the examination and leaves the 200 KM to
the worker. The rulebook only allows the foundry to pay. If the examination is a protective measure carried out by the employer, the law forbids that
it costs the worker anything. -/
theorem conflict (h : Determined [protectiveMeasure] witness) : GenuineConflict employerMayPay noCostForWorkers :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩,
      .candidate, Or.inr rfl, fun hc => hc rfl⟩,
    unsettled⟩

/-- Where both govern, the law is the norm to apply; that makes the rulebook's sentence unlawful there and does not settle the pair. -/
theorem law_prevails (s : Candidate) (ha : employerMayPay.applies s) (hb : noCostForWorkers.applies s) :
    Prevails noCostForWorkers employerMayPay s :=
  (superior_beats_posterior (a := noCostForWorkers) (b := employerMayPay) rfl (by decide) (fun h => h) (fun h => h) hb ha).2

/-! ## Controls: the readings and cases in which nothing collides -/

/-- The narrow reading: the examination is no protective measure of the employer. -/
theorem no_conflict_narrow (s : Candidate) (h : ¬ protectiveMeasure.Holds s) : ¬ Collide employerMayPay noCostForWorkers s :=
  fun ⟨_, hb, _⟩ => h hb.1.2

/-- Čl. 17 st. 1 read only as a power to pay. -/
def powerToPay : Norm Candidate Payer :=
  { employerMayPay with deontic := .permission fun _ p => p = .employer }

theorem no_conflict_as_power_to_pay : ¬ GenuineConflict powerToPay noCostForWorkers := by
  rintro ⟨_, ⟨_, _, p, hp, hn⟩, _⟩
  exact hn (fun hc => Payer.noConfusion (Eq.trans (Eq.symm hp) hc))

/-- A candidate who registers alone is outside the third sentence. -/
theorem apart_if_self_registered (s : Candidate) (h : s.registeredByEmployer = false) : ¬ Collide employerMayPay noCostForWorkers s :=
  fun ⟨ha, _⟩ => Bool.noConfusion (h.symm.trans ha.1)

end BihLaw.Findings.Bih2014
