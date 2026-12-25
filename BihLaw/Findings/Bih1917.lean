import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1917: an electronic submission in Zapadnohercegovački kanton: 'podnijeto' when recorded on the server (Pravilnik o uredskom poslovanju čl. 34 st. 3) vs 'dostavljen' when the body sent the confirmation of receipt (FBiH Zakon o upravnom postupku čl. 64 st. 2)

Rejected candidate, proved here (MH-1397).

ŽZH Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja (1/21):
* čl. 34 st. 3: 'Elektroničkim putem dostavljeno pismeno smatra se podnijetim obvezniku vođenja uredskog poslovanja u trenutku kad je
  zabilježeno na poslužitelju za primanje takvih poruka.' St. 4: receipt is confirmed to the sender 'bez odgode'.

FBiH Zakon o upravnom postupku (ZUP):
* čl. 64 st. 2: 'Podnesak koji je dostavljen elektronskim putem u skladu sa posebnim propisima smatra se dostavljenim u trenutku kad je
  organ stranci poslao potvrdu o prijemu podneska.'
* čl. 64 st. 6: 'Elektronski podnesci mogu se predati svakog dana u toku 24 sata. Smatra se da je takav podnesak blagovremen, ako je do isteka
  ostavljenog roka primljen u sistem za prijem elektronskih podnesaka.'
* čl. 216 st. 1: the time for deciding runs 'od dana predaje urednog zahtjeva'.

Reading: two facts, not one.
* The rulebook fixes when the item is handed in ('podnijeto'), ZUP st. 2 when it is delivered ('dostavljen').
* ZUP itself keeps them apart: in st. 6 an electronic submission is handed in ('predati se') at any hour and is in time if the system
  received it before the period ended, whenever the confirmation is sent. That is the rulebook's moment.
* The federal rulebook on office work (96/19, 91/23) čl. 14 st. 1 states both moments side by side with the same two words:
  'smatraju se podnesenim … u trenutku kad je zabilježen na poslužitelju', 'smatraju se dostavljenim u trenutku kad je organ stranci poslao potvrdu'.
`compatible` proves that all three rules are then honoured; `one_fact_genuine` records the reading not followed.

Modelling choices.
* Situation: one electronic submission, times in minutes from any fixed start. Conduct: the moments the body enters for it.
-/

namespace BihLaw.Findings.Bih1917

open BihLaw

/-- An electronic submission to a body in the canton. -/
structure Submission where
  /-- It is in an administrative matter, decided under ZUP (čl. 1). -/
  administrativeMatter : Bool
  /-- It was sent in accordance with the special regulations on electronic documents and signatures. -/
  underSpecialRules : Bool
  /-- When it was recorded on the receiving server. -/
  recordedAt : Nat
  /-- When the body sent the party the confirmation of receipt. -/
  confirmedAt : Nat
  /-- When the period for the submission ends. -/
  deadline : Nat
  deriving DecidableEq, Repr

/-- How the body treats the submission. -/
structure Treatment where
  /-- The moment it counts as handed in ('podnijeto', 'predato'). -/
  handedInAt : Nat
  /-- The moment it counts as delivered ('dostavljen'). -/
  deliveredAt : Nat
  /-- It is treated as in time ('blagovremen'). -/
  inTime : Prop

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Rulebook čl. 34 st. 3 (quoted above): every item sent electronically counts as handed in when recorded on the server. -/
def rulebook : Norm Submission Treatment :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
        act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 1/21",
        article := "čl. 34 st. 3" }
    scope := fun _ => True
    deontic := .duty fun s t => t.handedInAt = s.recordedAt }

/-- ZUP čl. 64 st. 2 (quoted above). Conditions encoded: an administrative matter; sent in accordance with the special regulations.
Compliant: it counts as delivered when the confirmation was sent. -/
def delivery : Norm Submission Treatment :=
  { source := zup "čl. 64 st. 2"
    scope := fun s => s.administrativeMatter = true ∧ s.underSpecialRules = true
    deontic := .duty fun s t => t.deliveredAt = s.confirmedAt }

/-- What ZUP čl. 64 st. 6 asks (quoted above): the submission is in time exactly if the system received it before the period ended. -/
def TimelyAsLawSays (s : Submission) (t : Treatment) : Prop := t.inTime ↔ s.recordedAt ≤ s.deadline

/-- One treatment honours the rulebook, ZUP čl. 64 st. 2 and st. 6 for every submission, and being in time is then the same as being
handed in, at the rulebook's moment, before the period ended. -/
theorem compatible (s : Submission) :
    ∃ t : Treatment, t.handedInAt = s.recordedAt ∧ t.deliveredAt = s.confirmedAt ∧ TimelyAsLawSays s t ∧
      (t.inTime ↔ t.handedInAt ≤ s.deadline) :=
  ⟨⟨s.recordedAt, s.confirmedAt, s.recordedAt ≤ s.deadline⟩, rfl, rfl, Iff.rfl, Iff.rfl⟩

/-- The rejection of BIH-1917, proved: the two rules never collide. -/
theorem no_genuine : ¬ GenuineConflict rulebook delivery :=
  fun ⟨s, ⟨_, _, h⟩, _⟩ =>
    let ⟨t, h₁, h₂, _⟩ := compatible s
    h t ⟨h₁, h₂⟩

/-- ZUP čl. 64 st. 2 on the candidate's reading: 'dostavljen' means handed in. -/
def deliveryAsHandingIn : Norm Submission Treatment :=
  { delivery with deontic := .duty fun s t => t.handedInAt = s.confirmedAt }

/-- On that reading a submission recorded two hours before midnight and confirmed ten hours later would have two moments of handing in,
and no rule would settle it. The rejection rests on reading the two words as two facts. -/
theorem one_fact_genuine : GenuineConflict rulebook deliveryAsHandingIn :=
  ⟨⟨true, true, 1320, 1920, 1440⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h'⟩ => absurd (h.symm.trans h') (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1917
