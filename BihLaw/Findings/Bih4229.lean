import BihLaw.Findings.Bih4228

/-!
# BIH-4229: a prisoner who stopped work without a good reason for more than three days: the six months start again (house rules of the prison in Sarajevo čl. 61 st. 8) vs six months of work in all (FBiH law on the execution of sanctions čl. 79 st. 1)

Formalized in MH-3682. The situation, the law's norm and the shape of the collision are those of BIH-4228 (`BihLaw/Findings/Bih4228.lean`).

**The law**, čl. 79 st. 1: '… koji su proveli na redovnom radu ukupno šest mjeseci …'.

**The house rules**, čl. 61 st. 8: 'Ako je osuđena osoba neopravdano prekidala rad (bjekstvo, disciplinski kažnjavanje, odbijanje da radi i sl.) u
kumulativnom trajanju dužine od tri dana, rokovi za godišnji odmor računaju se od dana kada je posljednji put ponovo počela rad.' St. 7: the six
months are 'neprekidan rad koji nije neopravdano prekidan … duže od tri dana'.

**The doubts.**
* *'Dužine od tri dana'* is read as more than three days, as in st. 7 (the reading with fewer cases); the witness has five.
* *'Redovni rad'* could mean work without such breaks. Not taken: then 'ukupno' would say nothing. `no_collision_if_uninterrupted` is that reading.
* *Is it left to the house rules?* Čl. 79 st. 3 leaves them the length and the way of using the rest, not the condition of the right.
  `no_conflict_if_left` is the other reading.
-/

namespace BihLaw.Findings.Bih4229

open BihLaw BihLaw.Patterns.HouseRules BihLaw.Findings.Bih4228

/-- Čl. 61 st. 8 with st. 7 (quoted above). Conditions: interruptions without a good reason of more than three days added up, and less than six
months of work, treatment included, since work was last resumed. Then there is no right to the rest yet. -/
def startAgain : Norm Prisoner Nat :=
  noRest "čl. 61 st. 8" fun s => 3 < s.interruption ∧ s.workedSince + s.treatment < 6

/-- Witness: four months of work, five days of refusing to work, three months of work. The sentence is two years, so čl. 61 st. 12 plays no part. -/
def witness : Prisoner :=
  { sentence := 24, workedBefore := 4, interruption := 5, workedSince := 3, treatment := 0, restUsed := false }

theorem collide : Collide lawRest startAgain witness :=
  collide_noRest (by decide) (by decide) (show 3 < 5 ∧ 3 + 0 < 6 by decide)

/-- A prisoner works for four months, refuses to work for five days and works for three months more. That is seven months of regular work in all,
so the law gives the rest; the house rules count only the last three months and give none yet. -/
theorem conflict : GenuineConflict lawRest startAgain :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails lawRest startAgain witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

/-- The reading not taken: only work since the last such interruption is 'redovni rad'. -/
def lawRestIfUninterrupted : Norm Prisoner Nat :=
  { lawRest with scope := fun s => (3 < s.interruption → 6 ≤ s.workedSince + s.treatment) ∧ lawRest.scope s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_uninterrupted : ¬ GenuineConflict lawRestIfUninterrupted startAgain :=
  fun ⟨_, h⟩ => Nat.not_le.2 h.1.2.1.1.2 (h.1.1.1.1 h.1.2.1.1.1)

/-- Control, the reading not taken: the law leaves the condition of the right to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftToHouseRules lawRest) startAgain :=
  not_genuine_if_left rfl rfl rfl (fun h => h)

/-- Control: interruptions of up to three days change nothing. -/
theorem no_collision_up_to_three_days (s : Prisoner) (h : s.interruption ≤ 3) : ¬ Collide lawRest startAgain s :=
  fun hc => Nat.not_lt.2 h hc.2.1.1.1

/-- Control: after six months of work since the interruption both give the rest. -/
theorem no_collision_after_six_months (s : Prisoner) (h : 6 ≤ s.workedSince) : ¬ Collide lawRest startAgain s :=
  fun hc => Nat.not_le.2 hc.2.1.1.2 (Nat.le_trans h (Nat.le_add_right _ _))

end BihLaw.Findings.Bih4229
