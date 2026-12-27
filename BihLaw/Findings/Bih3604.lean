import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3604: judge of a Brčko court who causes damage in office through gross negligence: the District may claim the compensation back (Zakon o sudovima čl. 67 st. 2) vs no civil liability for acts and opinions in office (Statut Brčko distrikta čl. 74)

Formalized in MH-2439.

* Zakon o sudovima čl. 67 st. 1: the District answers for damage that 'u vršenju službe svojim nezakonitim ili nepravilnim radom predsjednik,
  sudije, službenici i namještenici suda nanesu fizičkoj ili pravnoj osobi tokom obavljanja svojih službenih dužnosti'. St. 2: 'Brčko distrikt
  BiH može zahtijevati da predsjednik, sudije, službenici i namještenici izvrše naknadu plaćenog iznosa za štetu samo ukoliko je šteta
  prouzrokovana namjerno ili iz krajnje nepažnje.' St. 3: 'Regresni zahtjev … zastarijeva u toku od šest mjeseci računajući od dana isplaćene
  naknade.'
* Statut čl. 74: 'Sudije, advokati Kancelarije za pravnu pomoć, pravobranioci i tužioci ne mogu biti krivično ni građanskopravno odgovorni za
  djela počinjena i mišljenja izražena u vršenju svojih dužnosti.'

Modelling choices.
* Situation: damage the District has paid for. Conduct: the person is made to repay it to the District (`Bool`).
* **Civil liability.** Repaying damages one caused by fault is civil liability by its content: the same damage, fault and causation. The
  text does not name the internal claim. Read as liability to the injured person only, čl. 74 leaves the claim alone
  (`no_collision_if_external_only`).
* **Decisions and other acts.** Zakon o sudovima čl. 38 st. 1 refers 'imunitet u vršenju funkcije' to the state law on the Council, whose čl. 87
  st. 1 covers opinions and decisions only. If čl. 67 st. 2 gives way so far (BIH-3605), other acts in office stay under it, while
  the Statute covers every 'djela počinjena'. So the witness is no decision: a judge loses an original document from the file
  (`conflict_beside_reference`).
* The Statute has no exception for intent or gross negligence.
* The Statute stands above the laws of the District (čl. 40 st. 1); neither text gives way (`unsettled_of_rank_ne`). The Statute's norm is the one to
  apply (`statute_prevails`).
* Court staff are not named in čl. 74: for them čl. 67 st. 2 meets nothing (`no_collision_staff`).
-/

namespace BihLaw.Findings.Bih3604

inductive Person where
  /-- A judge, the president of the court included. -/
  | judge
  /-- An official or employee of the court. -/
  | staff
  deriving Repr, DecidableEq

inductive Fault where
  | intent
  | grossNegligence
  | lesser
  deriving Repr, DecidableEq

/-- Damage done to someone by unlawful or improper work in office. -/
structure Damage where
  person : Person
  fault : Fault
  /-- It was done by a decision or an opinion, not by another act in office. -/
  byDecision : Bool
  /-- The District has paid the injured person. -/
  paid : Bool
  /-- Days since the payment. -/
  daysSincePaid : Nat
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

/-- Čl. 67 st. 2 with st. 1 and 3 (quoted above). Conditions encoded: damage in office by a judge or court staff; paid by the District; intent or
gross negligence; within six months (here at most 180 days, which every six months contain). Permitted: the person is made to repay. -/
def reimbursement : Norm Damage Bool :=
  { source := courts "čl. 67 st. 2"
    enacted := 20070717
    scope := fun d => d.paid = true ∧ d.fault ≠ .lesser ∧ d.daysSincePaid ≤ 180
    deontic := .permission fun _ repay => repay = true }

/-- Statut čl. 74 (quoted above). Condition encoded: a judge, for an act or opinion in office. Compliant: no repayment is imposed. -/
def immunity : Norm Damage Bool :=
  { source :=
      { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
        gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
        article := "čl. 74" }
    scope := fun d => d.person = .judge
    deontic := .duty fun _ repay => repay = false }

/-- Through gross negligence a judge loses an original document from the file; the District paid the party's loss a month ago. -/
def lostDocument : Damage :=
  { person := .judge, fault := .grossNegligence, byDecision := false, paid := true, daysSincePaid := 30 }

theorem collide : Collide reimbursement immunity lostDocument :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Fault.noConfusion h, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
   true, rfl, Bool.noConfusion⟩

/-- The lost document: the law lets the District claim the money back from the judge, the Statute excludes the judge's civil liability. -/
theorem conflict : GenuineConflict reimbursement immunity :=
  ⟨lostDocument, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Statute's norm is the one to apply. -/
theorem statute_prevails : Prevails immunity reimbursement lostDocument := by
  refine ⟨collide.2.1, collide.1, ⟨.superior, .inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 38 st. 1 of the law on courts read as taking decisions and opinions out of čl. 67 st. 2 (BIH-3605). -/
def stateImmunity : Exception Damage :=
  { source := courts "čl. 38 st. 1", holds := fun d => d.person = .judge ∧ d.byDecision = true }

/-- Control: the conflict stands beside that exception. -/
theorem conflict_beside_reference : GenuineConflict { reimbursement with exceptions := [stateImmunity] } immunity := by
  refine ⟨lostDocument, ⟨⟨collide.1.1, ?_⟩, collide.2.1, collide.2.2⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he h
  have : e = stateImmunity := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion h.2

/-- Control: čl. 74 read as excluding only liability to the injured person says nothing on repayment to the District. -/
theorem no_collision_if_external_only (d : Damage) :
    ¬ Collide reimbursement { immunity with deontic := .duty fun _ _ => True } d :=
  fun ⟨_, _, _, _, h⟩ => h trivial

/-- Control: court staff are outside čl. 74. -/
theorem no_collision_staff (d : Damage) (h : d.person = .staff) : ¬ Collide reimbursement immunity d :=
  fun hc => Person.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih3604
