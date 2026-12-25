import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1915: a submission handed in without the fee: may be refused (FBiH Pravilnik o kancelarijskom poslovanju čl. 11 st. 7) vs must be received (FBiH Zakon o upravnom postupku čl. 65 st. 1)

Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (96/19, 91/23):
* čl. 11 st. 7: 'Ovlašteni zaposlenik pisarnice koji prima poštu neposredno od stranke ne smije odbiti njen prijem, osim ako je
  podnesak netaksiran ili nedovoljno taksiran, a utvrđeno je da podliježe plaćanju takse. U ovom slučaju zaposlenik je dužan postupiti
  na način da ukaže stranci na te nedostatke i da joj objasni kako će ih otkloniti. O tome je dužan da sačini službenu zabilješku.'
* čl. 12 st. 1, on other formal defects: 'Ako stranka i pored upozorenja, zahtijeva da se akt (podnesak) primi, zaposlenik će ga primiti'.
* čl. 20 st. 2: for unpaid submissions 'treba postupiti po važećim propisima o taksama'.

Zakon o upravnom postupku (ZUP):
* čl. 1 st. 1: bodies of the Federation, cantons, cities and municipalities act under it 'kad u upravnim stvarima … rješavaju o pravima,
  obavezama ili pravnim interesima'.
* čl. 65 st. 1: 'Organ koji je nadležan za prijem podneska, odnosno usmenog priopćenja, dužan je primiti podnesak koji mu se predaje'.
* čl. 67 st. 1: a formal defect is put right afterwards; the submission 'ne može se samo zbog toga odbaciti'.

Reading.
* 'Ne smije odbiti …, osim ako' tells the clerk when they may refuse. Čl. 12 st. 1 confirms it: for every other defect the submission is
  received if the party insists, and čl. 11 st. 7 has no such sentence. `no_collision_if_silent` proves the other reading (the clause
  only ends the rulebook's own ban and allows nothing): then nothing collides.
* The reference in čl. 20 st. 2 does not supply a refusal by law for federal bodies: the federal law on administrative fees (6/98, 8/00,
  45/10, 43/13, 98/17) has none (čl. 11: a fee not paid is collected by force; čl. 17a: a tax misdemeanour).
* No provision of ZUP makes the duty of čl. 65 st. 1 depend on the fee, and by čl. 2 only a special federal law may depart from ZUP.

Modelling choices.
* Situation: one submission handed over at the registry. Conduct: whether it is received, and what the clerk does about the defect.
* `enacted` is left at its default: between a law and a bylaw the date decides nothing.
-/

namespace BihLaw.Findings.Bih1915

open BihLaw

/-- A submission brought to a body. -/
structure Submission where
  /-- It is in an administrative matter, decided under ZUP (čl. 1). -/
  administrativeMatter : Bool
  /-- The body is competent to receive it. -/
  bodyCompetent : Bool
  /-- The party hands it over in person ('neposredno od stranke'). -/
  handedInDirectly : Bool
  /-- It has been established that it is subject to the fee ('utvrđeno je da podliježe plaćanju takse'). -/
  subjectToFee : Bool
  /-- The fee is paid in full (false: 'netaksiran ili nedovoljno taksiran'). -/
  feePaid : Bool
  deriving DecidableEq, Repr

/-- What the clerk does. -/
structure Handling where
  /-- The submission is received. -/
  received : Bool
  /-- The defect and its cure are explained to the party. -/
  explained : Bool
  /-- An official note is made. -/
  noted : Bool
  deriving DecidableEq, Repr

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23",
    article := "čl. 11 st. 7" }

/-- Rulebook čl. 11 st. 7 (quoted above): the case after 'osim ako'.

Conditions encoded: handed over by the party in person; established to be subject to the fee; the fee unpaid or too low. Allowed: to
refuse the submission or to receive it, as long as the defect is explained and a note made. -/
def mayRefuse : Norm Submission Handling :=
  { source := rulebookSource
    scope := fun s => s.handedInDirectly = true ∧ s.subjectToFee = true ∧ s.feePaid = false
    deontic := .permission fun _ h => h.explained = true ∧ h.noted = true }

/-- ZUP čl. 65 st. 1 with čl. 1 st. 1 (quoted above).

Conditions encoded: an administrative matter; the body competent to receive the submission. Compliant: it is received. -/
def mustReceive : Norm Submission Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22",
        article := "čl. 65 st. 1" }
    scope := fun s => s.administrativeMatter = true ∧ s.bodyCompetent = true
    deontic := .duty fun _ h => h.received = true }

/-- Witness: on the last day for an appeal a party brings it in person to the federal body competent to receive it. A fee is due on it
and is not paid. The clerk explains this, makes a note and refuses the appeal: čl. 11 st. 7 allows that; čl. 65 st. 1 has the
competent body receive it. A bylaw does not displace its law, so no rule settles the pair. -/
theorem conflict : GenuineConflict mayRefuse mustReceive :=
  ⟨⟨true, true, true, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨false, true, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of čl. 11 st. 7: only a ban on refusing, which the unpaid fee ends, with no permission to refuse. -/
def banOnRefusal : Norm Submission Handling :=
  { source := rulebookSource
    scope := fun s => s.handedInDirectly = true
    exceptions := [⟨rulebookSource, fun s => s.subjectToFee = true ∧ s.feePaid = false⟩]
    deontic := .duty fun _ h => h.received = true }

/-- On that reading nothing collides, in any situation: receiving the submission honours both. The finding rests on reading 'ne smije
odbiti …, osim ako' as leave to refuse. -/
theorem no_collision_if_silent (s : Submission) : ¬ Collide banOnRefusal mustReceive s :=
  fun ⟨_, _, h⟩ => h ⟨true, true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1915
