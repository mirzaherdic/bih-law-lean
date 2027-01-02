import BihLaw.Patterns.Numeric

/-!
# BIH-4401: subsistence allowance in Kanton Sarajevo when the money is short: the lowered amount not below last year's (čl. 59 st. 4) vs the year's total within the budget line (čl. 61 st. 3)

Formalized in MH-3755. Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (31/22 with 8/24 and 13/25, consolidated by the project).

* Čl. 59 st. 1, 2: 5 KM for each month in the armed forces, adjusted 'na način kako je regulisano usklađivanje penzija'. St. 3: the Government sets the amount at least once a year; it 'može biti po potrebi i veći uz primjenu koeficijenta'.
* Čl. 59 st. 4 (13/25): 'Ukoliko dođe do umanjenja iznosa mjesečne novčane egzistencijalne naknade isti ne može biti manji od onog koji je ostvaren u prethodnoj godini.'
* Čl. 61 st. 2: 'Ukoliko iznos pojedinačne naknade iz člana 59. ovog zakona, pomnožen sa brojem korisnika, bude zahtjevao veći iznos sredstava obezbjeđenih za te namjene u Budžetu Kantona, primjenjivaće se koeficijent za obračun.'
* Čl. 61 st. 3 (8/24): the Government 'nakon usvajanja budžeta … donosi odluku kojom se utvrđuje koeficijent za obračun i iznos … na način da ukupan iznos potrebnih sredstava na nivou fiskalne godine ne prelazi iznos u Budžetu Kantona za te namjene.'

**When an amount is lowered.** Only by the coefficient of čl. 61. Čl. 59 st. 3 speaks of a higher amount, and the adjustment cannot lower it: the law on pensions has 'penzije se ne usklađuju' where the result would be negative (FBiH Zakon o
penzijskom i invalidskom osiguranju čl. 79 st. 3). So st. 4 is written for the case of čl. 61 st. 2, and both norms have the same condition. 13/25 wrote this on purpose: until then st. 4 (8/24) was a floor 'u slučaju negativnog
kretanja potrošačkih cijena i realnog bruto društvenog proizvoda', for the adjustment.

**BIH-2818 and BIH-2983 differ.** There the floor is on the adjusted amount or base and the coefficient works on the payment. Here the floor is on the lowered amount itself. The other reading is `no_collision_if_before_coefficient`.

**Priority.** One act, the same conditions: no rule decides.

**What the words leave open**, each proved below:
* Čl. 6 st. 2: all rights of st. 1, this allowance among them (item cc), 'ostvaruju se u skladu sa raspoloživim budžetskim sredstvima'. If that puts the money above the floor, the budget line prevails (`settled_if_within_funds`), and the floor
  only keeps the Government from lowering more than it must (`floor_useful_within_funds`). For it: čl. 47 st. 2 and 55 st. 4 have the same floor beside these words. Against it: čl. 59 does not repeat them, and the floor is the later text.
* Were an amount also lowered in other cases, the budget rule would be the narrower one (`settled_if_lowered_otherwise_too`); were čl. 61 st. 3 compared for every year, the floor would be (`settled_if_cap_every_year`).

The Assembly can raise the budget line; čl. 61 st. 3 binds the Government after the budget is adopted, and it has no power over the line. Amounts in KM; the numbers of the witness are invented.
-/

namespace BihLaw.Findings.Bih4401

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine"
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- A year after one in which the allowance was paid; the budget is adopted and the Government sets the amount. All users have equal service. -/
structure Year where
  /-- the monthly amount of čl. 59 st. 1 and 2 for a user, before any coefficient -/
  base : Nat
  /-- what a user was paid monthly last year ('ostvaren u prethodnoj godini') -/
  last : Nat
  users : Nat
  /-- the budget line for the year -/
  budget : Nat
  deriving Repr

/-- Čl. 61 st. 2: the amount times the users needs more than the line has. -/
def short (s : Year) : Prop := s.budget < s.base * (s.users * 12)

/-- Čl. 59 st. 4 (quoted above). Condition: a year in which the coefficient lowers the amount. Compliant: an amount below that of čl. 59 st. 1 and 2 is not below last year's. -/
def floor : Norm Year Nat :=
  { source := law "čl. 59 st. 4", scope := short, deontic := .duty fun s c => c < s.base → s.last ≤ c }

/-- Čl. 61 st. 3 with st. 2 (quoted above). Condition: the line does not suffice for the amounts. Compliant: the year's total is within the line. -/
def cap : Norm Year Nat :=
  { source := law "čl. 61 st. 3", scope := short, deontic := .duty fun s c => c * (s.users * 12) ≤ s.budget }

/-- The two clash in every short year whose line would not pay last year's amount to all users. -/
theorem clash_of (s : Year) (h : short s) (hl : s.budget < s.last * (s.users * 12)) (c : Nat) :
    ¬ ((c < s.base → s.last ≤ c) ∧ c * (s.users * 12) ≤ s.budget) := by
  intro ⟨hf, hc⟩
  have h1 : c < s.base := Nat.lt_of_mul_lt_mul_right (Nat.lt_of_le_of_lt hc h)
  exact absurd hl (Nat.not_lt.mpr (Nat.le_trans (Nat.mul_le_mul_right _ (hf h1)) hc))

/-- Last year 100 users had 100 KM a month and the line of 120,000 KM was used up; this year there are 120 users and the same line. -/
def witness : Year := { base := 100, last := 100, users := 120, budget := 120000 }

theorem witness_short : short witness := by unfold short; decide

/-- The witness in words: not below 100 KM takes 144,000 KM; within 120,000 KM leaves 83 KM each. No amount does both. One act, the same conditions, no clause: no rule decides. -/
theorem conflict : GenuineConflict floor cap :=
  genuine_of_one_act_same_scope (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl witness_short, Norm.applies_of_no_exceptions rfl witness_short,
      fun c hc => clash_of witness witness_short (by decide) c hc⟩
    rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Where the line still pays last year's amount, the two are kept together: 120 KM after adjustment, 80 KM last year, 100 KM possible. -/
theorem both_met_if_last_year_affordable :
    let s : Year := { base := 120, last := 80, users := 100, budget := 120000 }
    short s ∧ ¬ Collide floor cap s :=
  ⟨by unfold short; decide, fun h => h.2.2 100 ⟨fun _ => by decide, by decide⟩⟩

/-- What the Government sets, if the amount and the payment were two things. -/
structure Setting where
  amount : Nat
  paid : Nat
  deriving Repr

/-- The reading not taken: the floor speaks of the amount before the coefficient, the line of the payment after it. Nothing collides, as in BIH-2818. -/
theorem no_collision_if_before_coefficient (s : Year) :
    ¬ Collide
      ({ source := law "čl. 59 st. 4", scope := short, deontic := .duty fun s c => c.amount < s.base → s.last ≤ c.amount } : Norm Year Setting)
      { source := law "čl. 61 st. 3", scope := short, deontic := .duty fun s c => c.paid * (s.users * 12) ≤ s.budget } s :=
  fun h => h.2.2 ⟨s.base, 0⟩ ⟨fun h' => absurd h' (Nat.lt_irrefl _), by simp⟩

/-- Čl. 59 st. 4 giving way to the budget line because čl. 6 st. 2 has every right realised 'u skladu sa raspoloživim budžetskim sredstvima'. -/
def floorWithinFunds : Norm Year Nat := { floor with yields := fun src => src = cap.source }

/-- If čl. 6 st. 2 is such a clause, the budget line prevails. -/
theorem settled_if_within_funds : Settled cap floorWithinFunds := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h1, h2⟩ => h2 h1
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with h | h | h
    · exact Nat.lt_irrefl _ h.2
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The floor would keep a use then: čl. 61 st. 3 alone also allows 50 KM where the line pays 100 KM, and the floor of 80 KM does not. -/
theorem floor_useful_within_funds :
    let s : Year := { base := 120, last := 80, users := 100, budget := 120000 }
    50 * (s.users * 12) ≤ s.budget ∧ ¬ (50 < s.base → s.last ≤ 50) := by decide

/-- Control: if amounts were lowered in other cases too, the rule on a short line would be the narrower one and prevail. -/
theorem settled_if_lowered_otherwise_too : Settled cap { floor with scope := fun _ => True } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with budget := 200000 }, trivial, fun h => absurd (show short _ from h) (by unfold short; decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if čl. 61 st. 3 is compared for every year, short or not, the floor is the narrower one and prevails. -/
theorem settled_if_cap_every_year : Settled floor { cap with scope := fun _ => True } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with budget := 200000 }, trivial, fun h => absurd (show short _ from h) (by unfold short; decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4401
