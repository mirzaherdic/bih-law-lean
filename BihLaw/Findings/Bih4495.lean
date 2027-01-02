import BihLaw.Defeasible

/-!
# BIH-4495: sick pay on the institute's account for a complication of pregnancy or childbirth or the donation of tissue or an organ, Kanton Sarajevo, illnesses begun before 1 November 2024: 80 % (Pravilnik 25/20 čl. 5) vs 100 % (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 2)

Formalized in MH-3808.

* Pravilnik 25/20 čl. 5: 'Naknada plaće obračunava se u visini od 80% od osnovice u slučajevima privremene spriječenosti za rad kada ta naknada tereti sredstva obaveznog
  zdravstvenog osiguranja.' Repealed on 1. 11. 2024, but illnesses begun before, with no request filed yet, and requests already received end under it (42/24 čl. 13).
* Law čl. 47 st. 1: at least 80 % of the base. St. 2: 'Naknada plaće iznosi 100% od osnovice za naknadu: … 2. … zbog bolesti i komplikacija prouzrokovanih trudnoćom i
  porođajem, 3. … zbog transplantacije živog tkiva i organa u korist druge osobe.' St. 3: 'Visinu naknade plaće i najviši iznos naknade plaće koja se isplaćuje na teret
  kantonalnog zavoda osiguranja utvrđuje upravni odbor kantonalnog zavoda osiguranja.'
* Law čl. 42 to 45: who has the right and when it is lost. Čl. 56 st. 1, 3: after 42 days (seven for a worker with a disability) the compensation is on the institute's
  account. Čl. 58: for an injury at work and an occupational disease the employer bears it, so these causes are not in the model (bankruptcy aside).

Modelling choices.
* Situation: a full month of sick leave. Conduct: the compensation worked out for it. The base is one sum for both (25/20 čl. 4 st. 1 has the words of law čl. 46 st. 1).
* Priority: a federal law and a cantonal bylaw.

Readings, each with a control.
* **The board's power (čl. 47 st. 3).** Taken: it works inside st. 1 and 2, as st. 1 leaves a range ('najmanje 80%') and st. 2 names a fixed share ('iznosi 100%').
  The institute's next rulebook repeats the 100 % cases (42/24 čl. 5 st. 3). Not taken: it lets the board go below st. 2; then nothing collides
  (`no_collision_if_board_may_lower`).
* **Čl. 12 of 25/20** admits for refund the compensation worked out 'u skladu sa članom 46. i 47. Zakona i odredbama ovog Pravilnika'. Taken: a clause asking for
  conformity with both. Not taken: a reference that puts čl. 47 st. 2 in place of čl. 5 in these cases (`no_collision_if_reference`).
* **Only the institute's share.** Taken: čl. 5 says how 'naknada plaće' is worked out, and a cap has its own article (čl. 8). Not taken: the 80 % is what the institute
  bears, beside 100 % paid by the employer (`no_collision_if_share`).
-/

namespace BihLaw.Findings.Bih4495

inductive Cause where
  | otherIllness
  /-- 'bolesti i komplikacije prouzrokovane trudnoćom i porođajem' -/
  | pregnancyComplication
  /-- 'transplantacija živog tkiva i organa u korist druge osobe' -/
  | tissueDonation
  deriving DecidableEq

/-- A full month of an insured worker's sick leave. -/
structure Month where
  /-- an insured employee with the right to sick pay for the days of the month (law čl. 19, 42, 43) -/
  entitled : Bool
  /-- the illness began before 1 November 2024 and is under 25/20 (42/24 čl. 13) -/
  underOldRulebook : Bool
  cause : Cause
  /-- after the 42nd (seventh) day: on the institute's account (law čl. 56 st. 3) -/
  onInstitute : Bool
  /-- one of the grounds of law čl. 45 on which the right is lost -/
  rightLost : Bool
  /-- the base, in fening -/
  base : Nat

/-- The month's compensation as worked out and paid to the worker, and the part the institute bears, in fening. -/
structure Payment where
  compensation : Nat
  borne : Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo (25/20)"
    gazette := "Službene novine Kantona Sarajevo 25/20", article := article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := article }

/-- Rulebook 25/20 čl. 5 (quoted above). Conditions: sick pay due, under this rulebook, on the institute's account; any cause. Exception: the right is lost (law
čl. 45, named in 25/20 čl. 3 st. 3). Compliant: the compensation is 80 % of the base. -/
def eighty : Norm Month Payment :=
  { source := rulebook "čl. 5"
    scope := fun m => m.entitled = true ∧ m.underOldRulebook = true ∧ m.onInstitute = true
    exceptions := [{ source := rulebook "čl. 3 st. 3", holds := fun m => m.rightLost = true }]
    deontic := .duty fun m p => 100 * p.compensation = 80 * m.base }

/-- Law čl. 47 st. 2 tač. 2 and 3 (quoted above). Conditions: sick pay due for one of the named causes, whoever bears it. Exception: the right is lost (čl. 45).
Compliant: the compensation is the whole base. -/
def whole : Norm Month Payment :=
  { source := law "čl. 47 st. 2"
    enacted := 19980102
    scope := fun m => m.entitled = true ∧ m.cause ≠ .otherIllness
    exceptions := [{ source := law "čl. 45", holds := fun m => m.rightLost = true }]
    deontic := .duty fun m p => p.compensation = m.base }

/-- Wherever both govern and the base is not nil, they collide. -/
theorem collide_of_base (m : Month) (ha : eighty.applies m) (hb : whole.applies m) (h : 0 < m.base) : Collide eighty whole m := by
  refine ⟨ha, hb, fun p ⟨h1, h2⟩ => ?_⟩
  have h1 : 100 * p.compensation = 80 * m.base := h1
  have h2 : p.compensation = m.base := h2
  omega

/-- Witness: a worker ill from a complication of pregnancy since August 2024; a month after the 42nd day; base 1.500 KM. -/
def witness : Month := ⟨true, true, .pregnancyComplication, true, false, 150000⟩

theorem eighty_governs : eighty.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [eighty, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

theorem whole_governs : whole.applies witness := by
  refine ⟨⟨rfl, by decide⟩, fun e he => ?_⟩
  simp only [whole, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- In the witness the rulebook has the compensation worked out at 1.200 KM, the law at 1.500 KM. -/
theorem conflict : GenuineConflict eighty whole :=
  ⟨witness, collide_of_base witness eighty_governs whole_governs (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 47 st. 3 read as letting the board set another rate also in the cases of st. 2, on the institute's account. -/
def wholeUnlessBoard : Norm Month Payment :=
  { whole with exceptions := { source := law "čl. 47 st. 3", holds := fun m => m.onInstitute = true } :: whole.exceptions }

/-- Control: then nothing collides. -/
theorem no_collision_if_board_may_lower (m : Month) : ¬ Collide eighty wholeUnlessBoard m :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self ..) ha.1.2.2

/-- Čl. 12 of 25/20 read as putting law čl. 47 st. 2 in place of čl. 5 for the named causes. -/
def eightyUnlessReference : Norm Month Payment :=
  { eighty with exceptions := { source := rulebook "čl. 12", holds := fun m => m.cause ≠ .otherIllness } :: eighty.exceptions }

/-- Control: then nothing collides. -/
theorem no_collision_if_reference (m : Month) : ¬ Collide eightyUnlessReference whole m :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_cons_self ..) hb.1.2

/-- Čl. 5 read as setting only what the institute bears. -/
def eightyShare : Norm Month Payment :=
  { eighty with deontic := .duty fun m p => p.borne = 80 * m.base / 100 }

/-- Control: then the worker can be paid in full and nothing collides. -/
theorem no_collision_if_share (m : Month) : ¬ Collide eightyShare whole m :=
  fun ⟨_, _, h⟩ => h ⟨m.base, 80 * m.base / 100⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4495
