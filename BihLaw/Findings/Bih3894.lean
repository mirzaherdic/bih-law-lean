import BihLaw.Defeasible

/-!
# BIH-3894: minimum or guaranteed pension above 1.000 KM a month: enforcement up to two thirds of the part above 1.000 KM (FBiH Zakon o izvršnom postupku čl. 138 st. 4) vs at most one third of the pension (čl. 138 st. 2). Rejected

Formalized in MH-2632. Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25; čl. 138 as 19/25 čl. 16 wrote it anew.

* Čl. 138 st. 1: enforcement on salaries, what replaces them, pensions and some other income 'može se provesti do iznosa od jedne polovine'.
* Čl. 138 st. 2: 'Izuzetno od stava (1) ovog člana, izvršenje na minimalnoj i zagarantiranoj penziji može se provesti do iznosa od jedne trećine.'
* Čl. 138 st. 3: 'Kod odlučivanja o visini izvršenja iz st. (1) i (2) ovog člana, sud će uzeti u obzir materijalno i finansijsko stanje izvršenika.'
* Čl. 138 st. 4: 'Ograničenja izvršenja na novčanim potraživanjima izvršenika iz stava (1) ovog člana primjenjuju se samo ako potraživanja ne prelaze 1.000,00 KM mjesečno. Na dijelu potraživanja koji prelazi 1.000,00 KM mjesečno izvršenje se može provesti do iznosa od dvije trećine potraživanja.'

**Why nothing collides.** St. 4 replaces the limit of st. 1. The limit of a minimum or guaranteed pension is not that of st. 1: st. 2 takes these pensions out of it ('Izuzetno od stava (1)'). Where the article means both limits it names both, one paragraph earlier ('iz st. (1) i (2)', st. 3); st. 4 names st. 1 alone. So st. 2 is an exception of
st. 4 too, and such a pension keeps its third at any amount (`not_genuine`). In BIH-3888 and BIH-3889 the special limit is not written as an exception to st. 1 and no paragraph names both limits.

**This is an inference, not a clause.** Against it: 'iz stava (1)' can belong to 'potraživanjima', and a minimum pension is one of the pensions of st. 1; and st. 4 is the old st. 2 of 32/03, written when there was no other limit to name, although 19/25 wrote the whole article again. If st. 4 reaches these pensions, the conflict is genuine when the two
paragraphs are compared as written (`conflict_if_st4_reaches_st2`), and settled one way or the other when they are not (`settled_if_one_scheme`, `settled_if_only_minimum`). If 'do iznosa' only sets ceilings, nothing collides either (`no_collision_if_two_ceilings`).

**Amounts.** St. 4 does not say what can be taken of the first 1.000 KM. It is given the third of st. 2 there, not the half of st. 1: the reading that takes less. Nothing at all from the first 1.000 KM would still collide above 2.000 KM (`rest_alone_above_2000`). The 'dvije trećine potraživanja' are read as two thirds of the part above 1.000 KM.
No text in `corpus/` gives the amount of the lowest or guaranteed pension (Zakon o penzijskom i invalidskom osiguranju čl. 81 ties both to the average pension).
-/

namespace BihLaw.Findings.Bih3894

inductive Kind where
  | salary
  /-- a pension that is neither minimum nor guaranteed -/
  | otherPension
  /-- 'minimalna i zagarantirana penzija' -/
  | minimumPension
  deriving Repr, DecidableEq

/-- A debtor's monthly income of st. 1. -/
structure Income where
  kind : Kind
  /-- in fening -/
  monthly : Nat
  deriving Repr

/-- The amount enforcement takes each month, in fening. -/
abbrev Taken := Nat

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršnom postupku", gazette := "Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25", article }

/-- Čl. 138 st. 2 as the exception: these pensions are outside the limit of st. 1, the only one st. 4 replaces. -/
def ownLimit : Exception Income :=
  { source := law "čl. 138 st. 2", holds := fun i => i.kind = .minimumPension }

/-- Čl. 138 st. 4 read without the exception: any income of st. 1 above 1.000 KM; two thirds of the part above, and a third of the first 1.000 KM. -/
def aboveForAll : Norm Income Taken :=
  { source := law "čl. 138 st. 4"
    scope := fun i => 100000 < i.monthly
    deontic := .permission fun i c => 3 * c ≤ 2 * (i.monthly - 100000) + 100000 }

/-- Čl. 138 st. 4 (quoted above), with st. 2 as its exception. -/
def above : Norm Income Taken :=
  { aboveForAll with exceptions := [ownLimit] }

/-- Čl. 138 st. 2 (quoted above): a minimum or guaranteed pension of any amount; at most a third of it. -/
def minimumLimit : Norm Income Taken :=
  { source := law "čl. 138 st. 2"
    scope := fun i => i.kind = .minimumPension
    deontic := .duty fun i c => 3 * c ≤ i.monthly }

/-- A minimum or guaranteed pension keeps the limit of st. 2 at any amount, and st. 2 reaches no other income: nothing collides. -/
theorem no_collision (i : Income) : ¬ Collide above minimumLimit i :=
  fun hc => hc.1.2 ownLimit (List.mem_singleton.2 rfl) hc.2.1.1

theorem not_genuine : ¬ GenuineConflict above minimumLimit :=
  fun ⟨i, h⟩ => no_collision i h.1

/-! ## Controls: the readings not taken -/

/-- St. 4 still governs every other income above 1.000 KM: the exception does not empty it. -/
theorem st4_keeps_other_income : above.applies ⟨.otherPension, 120000⟩ :=
  ⟨(by decide : (100000 : Nat) < 120000), fun e he h => by
    rw [List.mem_singleton.1 he] at h
    exact Kind.noConfusion h⟩

/-- If st. 4 reached these pensions, it would collide with st. 2 at every amount above 1.000 KM (from 1.000,03 KM, as amounts are whole fening). -/
theorem collides_above_1000 (i : Income) (hk : i.kind = .minimumPension) (hm : 100002 < i.monthly) :
    Collide aboveForAll minimumLimit i := by
  refine ⟨Norm.applies_of_no_exceptions rfl (show 100000 < i.monthly by omega), Norm.applies_of_no_exceptions rfl hk, (2 * (i.monthly - 100000) + 100000) / 3, ?_, ?_⟩
  · show 3 * ((2 * (i.monthly - 100000) + 100000) / 3) ≤ 2 * (i.monthly - 100000) + 100000
    omega
  · show ¬ 3 * ((2 * (i.monthly - 100000) + 100000) / 3) ≤ i.monthly
    omega

/-- A pension of 1.200 KM. -/
def witness : Income := ⟨.minimumPension, 120000⟩

/-- In words: of a guaranteed pension of 1.200 KM st. 2 lets 400 KM be taken; st. 4, if it reached that pension, 466,66 KM. The conditions cross (another pension above 1.000 KM; a minimum pension below), so nothing would order them. -/
theorem conflict_if_st4_reaches_st2 : GenuineConflict aboveForAll minimumLimit :=
  ⟨witness, collides_above_1000 witness rfl (by decide),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.otherPension, 120000⟩) (by decide : (100000 : Nat) < 120000) (fun h => Kind.noConfusion h))
      (not_moreSpecific_of (t := ⟨.minimumPension, 90000⟩) rfl (by decide : ¬ (100000 : Nat) < 90000))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With nothing taken from the first 1.000 KM, two thirds of the rest alone pass the third of st. 2 above 2.000 KM. -/
theorem rest_alone_above_2000 (m : Nat) (h : 200000 < m) : m < 2 * (m - 100000) := by omega

/-- St. 1 and 4 as one rule for all income of st. 1. -/
def oneScheme : Norm Income Taken :=
  { source := law "čl. 138 st. 1, 4"
    scope := fun _ => True
    deontic := .permission fun i c => 6 * c ≤ 4 * (i.monthly - 100000) + 3 * min i.monthly 100000 }

/-- Then st. 2 is narrower and prevails. -/
theorem settled_if_one_scheme : Settled minimumLimit oneScheme :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.salary, 0⟩, trivial, fun h => Kind.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 4 only as far as it would speak of minimum and guaranteed pensions. -/
def aboveForMinimum : Norm Income Taken :=
  { aboveForAll with scope := fun i => i.kind = .minimumPension ∧ 100000 < i.monthly }

/-- Then st. 4 is narrower and prevails. -/
theorem settled_if_only_minimum : Settled aboveForMinimum minimumLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.minimumPension, 0⟩, rfl, fun h => absurd h.2 (by decide : ¬ (100000 : Nat) < 0)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 4 as a ceiling only, for every income above 1.000 KM. -/
def ceiling : Norm Income Taken :=
  { aboveForAll with deontic := .duty fun i c => 3 * c ≤ 2 * (i.monthly - 100000) + 100000 }

/-- Two ceilings: whoever keeps the lower keeps both. -/
theorem no_collision_if_two_ceilings (i : Income) : ¬ Collide ceiling minimumLimit i :=
  fun hc => hc.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

end BihLaw.Findings.Bih3894
