import BihLaw.Defeasible

/-!
# BIH-2458, second formalization (MH-2283)

Written from the claim and the articles alone. The rulebook on the disciplinary and material liability of the staff of the Indirect
Taxation Authority lets a member of staff sue against the final decision of the second-instance commission within 30 days of its delivery
(čl. 75, 103). Zakon o radu u institucijama BiH lets an employee sue before the Court of BiH for a violated employment right (čl. 83
st. 4), and the claim becomes time-barred one year after the delivery of the decision that violated it (st. 5).

What carries the result:

* **A bylaw against a law**: `unsettled_of_rank_ne`.
* **The person is an employee**, not a civil servant: Zakon o Upravi za indirektno oporezivanje čl. 34 st. 4 applies the labour law to them
  "osim ako nije drugačije propisano ovim zakonom ili Zakonom o sistemu indirektnog oporezivanja". Neither law sets a time for the lawsuit.
  Čl. 57 st. 4 leaves the disciplinary procedure and its time limits ("rokovi") to the rulebook; that is not a rule of 'this law' on the
  lawsuit. An inference: if it were, nothing would collide (`no_conflict_if_delegated`).
* **One year is a time in which the employee may sue.** St. 5 sets the only time limit the labour law knows for this lawsuit.
-/

namespace BihLaw.Findings.Bih2458CrossCheck

/-- Zakon o Upravi za indirektno oporezivanje čl. 34 st. 1: "Zaposleni u UIO su državni službenici i zaposlenici". -/
inductive Staff where
  | civilServant
  | employee
  deriving Repr, DecidableEq

/-- A disciplinary or damages decision on a staff member of the Authority. -/
structure Situation where
  staff : Staff
  /-- The procedure began after the rulebook entered into force (čl. 108). -/
  begunUnderRulebook : Bool
  /-- Given by the second-instance commission on an appeal, so final (čl. 74 st. 4, čl. 95 st. 5). -/
  finalOnAppeal : Bool
  delivered : Bool
  /-- The staff member sues because it violates their right from employment. -/
  claimsViolation : Bool
  deriving Repr, DecidableEq

/-- The day of filing, counted in calendar days from the delivery of the decision. -/
abbrev FilingDay := Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

def labour (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- Čl. 75: "Protiv odluke Drugostepene komisije donesene po žalbi … zaposleni može podnijeti tužbu nadležnom sudu u roku od 30 dana od
dana dostavljanja konačne odluke"; čl. 103 the same for the "Drugostepene komisije za štete". 'Zaposleni': čl. 2 tač. a, whatever the
status. The silence of the commission is not modelled. -/
def thirtyDays : Norm Situation FilingDay :=
  { source := rulebook "čl. 75; čl. 103", enacted := 20200205
    scope := fun s => s.begunUnderRulebook = true ∧ s.finalOnAppeal = true ∧ s.delivered = true
    deontic := .duty fun _ day => day ≤ 30 }

/-- Čl. 83 st. 4: "Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede prava iz radnog odnosa"; st. 5:
"Zastarjelost nastupa u roku od jedne godine od dana dostave odluke kojom je povrijeđeno njegovo pravo". The law governs employees who are
not civil servants (čl. 1 st. 2 tač. a; Zakon o Upravi čl. 34 st. 4). Whether it also reaches civil servants (čl. 1 st. 3) is left out: the
result does not need them. -/
def oneYear : Norm Situation FilingDay :=
  { source := labour "čl. 83 st. 4; čl. 83 st. 5"
    scope := fun s => s.staff = .employee ∧ s.delivered = true ∧ s.claimsViolation = true
    deontic := .permission fun _ day => day ≤ 365 }

/-- An employee of the Authority, held liable for damage; the second-instance commission rejected the appeal and its decision was delivered
to them. They hold that it violates their right from employment and sue on day 100. -/
def witness : Situation :=
  { staff := .employee, begunUnderRulebook := true, finalOnAppeal := true, delivered := true, claimsViolation := true }

theorem unsettled : ¬ Settled oneYear thirtyDays ∧ ¬ Settled thirtyDays oneYear :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-2458.** On day 100 the labour law lets the employee of the witness situation sue; under the rulebook the time is over. -/
theorem conflict : GenuineConflict oneYear thirtyDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    100, by show 100 ≤ 365; decide, by show ¬ 100 ≤ 30; decide⟩, unsettled⟩

/-- The reading not taken: the time limits that Zakon o Upravi čl. 57 st. 4 leaves to the rulebook as something 'otherwise laid down' by that
law (čl. 34 st. 4), wherever the rulebook sets a time for the lawsuit. -/
def oneYearDelegated : Norm Situation FilingDay :=
  { oneYear with
    exceptions := [{ source := { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje"
                                 gazette := "Službeni glasnik BiH 89/05", article := "čl. 34 st. 4; čl. 57 st. 4" }
                     holds := thirtyDays.scope }] }

theorem no_conflict_if_delegated : ¬ GenuineConflict oneYearDelegated thirtyDays :=
  fun ⟨_, h⟩ => h.1.1.2 _ (by simp [oneYearDelegated]; rfl) h.1.2.1.1

/-- Control: if the rulebook only granted a lawsuit and did not limit it, nothing would collide. -/
theorem no_conflict_if_only_a_grant :
    ¬ GenuineConflict oneYear { thirtyDays with deontic := .permission fun _ day => day ≤ 30 } :=
  fun ⟨_, h⟩ => h.1.2.2

end BihLaw.Findings.Bih2458CrossCheck
