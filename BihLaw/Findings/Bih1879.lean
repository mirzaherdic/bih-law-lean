import BihLaw.Defeasible

/-!
# BIH-1879: seizure of the passport of a person who renounces citizenship: decided by the authority that issues it (state Zakon o putnim ispravama čl. 23 st. 2) vs carried out by the official who hands over the decision on citizenship (instruction 55/09, 103/13 čl. 2 st. 3). REJECTED

Examined in MH-1382. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Uputstvo o načinu oduzimanja i poništavanja putnih isprava
(55/09, 103/13; čl. 2 st. 3 in force 7. 1. 2014) and Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16).

* ZPI čl. 23 st. 1 tač. c, st. 2: the passport is seized 'ako je prestao biti državljanin'; 'O oduzimanju putne isprave … odlučuje nadležni organ koji izdaje
  putnu ispravu.' Čl. 25 st. 1 tač. a: the ministry prescribes the 'način oduzimanja i poništavanja'.
* Instruction čl. 2 st. 3: 'nadležni službenik prilikom uručenja rješenja o odricanju od državljanstva oduzima važeću putnu ispravu. O oduzetoj putnoj ispravi
  izdaje se odgovarajuća potvrda. Uz rješenje o prestanku državljanstva … oduzeta putna isprava se dostavlja nadležnom organu radi poništenja.'
* Instruction čl. 3 st. 3: the authority that issued the document (or that of the residence) 'donosi rješenje o oduzimanju ili poništavanju putne isprave'.
* Citizenship law čl. 24 st. 1: citizenship ends 'danom dostavljanja rješenja'.

**Why rejected.** The two provisions speak of two acts. The law says who *decides*; the instruction says who *takes* the document from the holder's hands,
against a receipt ('potvrda'), and sends it to the issuing authority. The instruction keeps the words apart: a receipt records a taking (also čl. 4 st. 1, 2),
a 'rješenje' decides (čl. 3 st. 3), and that is left to the issuing authority. So both are honoured when the official takes the passport and the issuing authority
then decides (`both_honoured`, `not_genuine`). Čl. 4 st. 2 works in the same way for urgent cases.

**What the rejection rests on.** ZPI čl. 23 st. 2 does not say that the decision must come before the taking. If it did, the pair would collide
(`conflict_if_decision_must_come_first`): citizenship ends only with the service of the decision, so at that moment the issuing authority can hardly have
decided yet on that ground. Nor does čl. 2 st. 3 say that the official's act replaces the decision; it sends the document 'radi poništenja', and a practice that
omitted the decision, and with it the appeal of ZPI čl. 24, would breach the law without being ordered by the instruction.
-/

namespace BihLaw.Findings.Bih1879

open BihLaw

/-- The service of a decision on renunciation. -/
structure Service where
  /-- the person holds a valid passport of BiH -/
  holdsValidPassport : Bool
  deriving DecidableEq, Repr

/-- When the issuing authority decides on the seizure. -/
inductive Timing where
  | beforeTaking
  | afterTaking
  | never
  deriving DecidableEq, Repr

/-- What happens to the passport. -/
structure Handling where
  /-- the serving official takes it when handing over the decision -/
  officialTakesAtService : Bool
  issuerDecides : Timing
  deriving DecidableEq, Repr

/-- ZPI čl. 23 st. 1 tač. c, st. 2 (quoted above). Condition: a person whose citizenship ends (every situation; citizenship law čl. 24 st. 1) holds a
valid passport. Compliant: the issuing authority decides on the seizure. -/
def issuerDecides : Norm Service Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 23 st. 1 tač. c, st. 2" }
    enacted := 19971231
    scope := fun s => s.holdsValidPassport = true
    deontic := .duty fun _ h => h.issuerDecides ≠ .never }

/-- Instruction čl. 2 st. 3 (quoted above). Condition: the person holds a valid passport. Compliant: the official takes it at the service. -/
def officialTakes : Norm Service Handling :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu oduzimanja i poništavanja putnih isprava",
        gazette := "Službeni glasnik BiH 55/09, 103/13", article := "čl. 2 st. 3" }
    enacted := 20140107
    scope := fun s => s.holdsValidPassport = true
    deontic := .duty fun _ h => h.officialTakesAtService = true }

/-- The official takes the passport at the service, and the issuing authority decides afterwards: both provisions are followed. -/
theorem both_honoured (s : Service) : ¬ Collide issuerDecides officialTakes s :=
  fun ⟨_, _, h⟩ => h { officialTakesAtService := true, issuerDecides := .afterTaking } ⟨Timing.noConfusion, rfl⟩

theorem not_genuine : ¬ GenuineConflict issuerDecides officialTakes := fun ⟨s, h, _⟩ => both_honoured s h

/-- The reading **not** taken: the issuing authority must have decided before anyone takes the passport, and (since citizenship ends only with the
service) it cannot have done so when the official takes it at the service. -/
def issuerDecidesFirst : Norm Service Handling :=
  { issuerDecides with
    deontic := .duty fun _ h => h.issuerDecides = .beforeTaking ∧ h.officialTakesAtService = false }

theorem conflict_if_decision_must_come_first : GenuineConflict issuerDecidesFirst officialTakes :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by simp [issuerDecidesFirst, issuerDecides, officialTakes]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1879
