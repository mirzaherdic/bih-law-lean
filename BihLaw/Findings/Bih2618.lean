import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2618 (rejected): 30 days to sue after no agreement was reached (KU čl. 55 st. 2) vs one year for the employee's lawsuit (ZoR čl. 83 st. 4, 5)

Formalized in MH-2664.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"):
* čl. 40 st. 1: 'Ugovorne strane su dužne … eventualne sporove po osnovu ovog ugovora rješavati dogovorom ili medijacijom.' St. 2: without a solution within 60 days 'svaka od ugovornih strana ima pravo
  pokrenuti postupak pred Sudom Bosne i Hercegovine'.
* čl. 51 st. 4: 'Zaposleni mogu pred Sudom Bosne i Hercegovine tražiti zaštitu prava koja su im zagarantovana ovim kolektivnim ugovorom.' No time limit.
* čl. 55 st. 1: 'Sporovi u vezi primjene ovog ugovora, koji nisu riješeni dogovorom ili medijacijom, rješit će se u postupku pred Sudom Bosne i Hercegovine.' St. 2: 'Spor pred Sudom Bosne i
  Hercegovine može se pokrenuti u roku od 30 dana, od dana nepostizanja dogovora iz stava (1) ovog člana.'

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23; unofficial consolidated text; "ZoR"):
* čl. 83 st. 4: 'Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede prava iz radnog odnosa …' St. 5: 'Zastarjelost nastupa u roku od jedne godine od dana dostave odluke
  kojom je povrijeđeno njegovo pravo, odnosno od dana saznanja za povredu prava iz radnog odnosa.'
* čl. 83 st. 3: a request to the employer does not stop the employee from going to court.

Reading: the disputes of čl. 55 are those of the contracting parties. 'Dogovorom ili medijacijom' are the words of čl. 40 st. 1, which binds the parties alone; no provision sends an employee to an agreement or a
mediation before a suit, so 'dan nepostizanja dogovora' has no meaning for one; and the employee's suit has its own provision, čl. 51 st. 4, without a time limit. This is an inference: čl. 55 does not name who
disputes. Read for every dispute, the clash with the law is genuine (`conflict_if_every_dispute`).

Conduct: whether the Court hears the suit (`true`) or dismisses it as late. A year is 365 days; days are counted from one origin.
-/

namespace BihLaw.Findings.Bih2618

open BihLaw

inductive Claimant where
  /-- the Council of Ministers or a union that signed or joined KU -/
  | contractingParty
  /-- an employee ('zaposlenik', ZoR čl. 2 b) -/
  | employee
  deriving DecidableEq, Repr

/-- A suit before the Court of BiH over the application of KU. -/
structure Suit where
  claimant : Claimant
  /-- the claim is a breach of a right from employment -/
  claimsBreach : Bool
  /-- day the decision was delivered or the breach became known -/
  known : Nat
  /-- an agreement or mediation was tried and failed -/
  talksFailed : Bool
  /-- day no agreement was reached -/
  failedOn : Nat
  filed : Nat
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- KU čl. 55 st. 2 with st. 1 and čl. 40 (quoted above).

Conditions: a dispute of the contracting parties that no agreement or mediation solved. Compliant: the Court hears the suit only if it was filed within 30 days of that. -/
def agreement : Norm Suit Bool :=
  { source := kuSource "čl. 55 st. 2"
    scope := fun s => s.claimant = .contractingParty ∧ s.talksFailed = true
    deontic := .duty fun s heard => heard = true → s.filed ≤ s.failedOn + 30 }

/-- ZoR čl. 83 st. 4, 5 (quoted above).

Conditions: an employee's suit over a breach of a right from employment, within a year. Allowed: the Court hears it. -/
def law : Norm Suit Bool :=
  { source := zorSource "čl. 83 st. 4, 5"
    scope := fun s => s.claimant = .employee ∧ s.claimsBreach = true ∧ s.known ≤ s.filed ∧ s.filed < s.known + 365
    deontic := .permission fun _ heard => heard = true }

/-- No suit falls under both: one speaks of the contracting parties' disputes, the other of the employee's suit. -/
theorem not_genuine : ¬ GenuineConflict agreement law := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact Claimant.noConfusion (ha.1.1.symm.trans hl.1.1)

/-- Control, the reading not taken: čl. 55 speaks of every dispute over the application of KU. -/
def agreementEveryDispute : Norm Suit Bool :=
  { agreement with scope := fun s => s.talksFailed = true }

def witness : Suit := { claimant := .employee, claimsBreach := true, known := 0, talksFailed := true, failedOn := 20, filed := 80 }

/-- An employee refused a payment talks with the employer for 20 days without result and sues 60 days later: in time by the law, late by the agreement so read. -/
theorem conflict_if_every_dispute : GenuineConflict agreementEveryDispute law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    true, rfl, fun h => absurd (h rfl) (by decide)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2618
