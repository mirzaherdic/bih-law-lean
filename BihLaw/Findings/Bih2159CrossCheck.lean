import BihLaw.Defeasible

/-!
# BIH-2159, cross-check (MH-1945)

Second formalization, written without reading `BihLaw.Findings.Bih2159` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1945 and the text in `corpus/`.

**The minimum.** FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 42 st. 3: "U
odgojno-popravnom domu maloljetnik ostaje najkraće šest mjeseci a najduže četiri godine, …". Čl. 45 st. 2 tač. c: the
measure "ne može se obustaviti od izvršenja prije isteka roka od šest mjeseci, a do isteka ovog roka može se zamijeniti
samo mjerom iz člana 44. ovog zakona". Conditional release also needs six months in the institution (čl. 43 st. 1).

**The age limit.** Čl. 169 st. 4: "Osoba kojoj je izrečena zavodska mjera upućivanje u odgojno-popravni dom u njemu može
ostati do navršene 23. godine."

**Who is covered.** The measure may be imposed on an adult who offended as a juvenile and was under 23 at the trial
(čl. 69 st. 1), so also on one a few months short of 23; the provisions on execution apply to adults too (čl. 126). No
article ties the measure to the time left until 23.

**Provisions that take cases out**, each an exception below: čl. 45 st. 1 (the court ends or replaces the measure for
new circumstances), čl. 45 st. 2 tač. c with čl. 44 (replacement by the institution for treatment), čl. 47 (a prison
sentence served), čl. 163 st. 3 and 4 (finishing school). An interruption (čl. 161 st. 4) does not count towards the
measure, so it only moves the six months further off. For a person who offended as an adult čl. 71 st. 3 repeats the age limit; the
witness offended as a juvenile.

**Changed after the comparison with the first module.** The version committed blind stated `conflict` without a hypothesis,
for the cases in which the court has not acted under čl. 45 st. 1. The first module is right to ask more: if reaching 23 is
itself one of the 'druge okolnosti predviđene zakonom', the court can end the measure on the birthday and both rules are
kept. The law does not say whether it is, so the term is open here too (`otherCircumstance`) and `conflict` assumes
that it is not met.
-/

namespace BihLaw.Findings.Bih2159CrossCheck

open BihLaw

/-- One person's measure of sending to a correctional home (odgojno-popravni dom), from admission to its end. -/
structure Situation where
  /-- the measure imposed is 'upućivanje u odgojno-popravni dom' and the person has been admitted -/
  inHome : Bool
  /-- whole months from admission until the person turns 23 -/
  monthsUntil23 : Nat
  /-- the court ended or replaced the measure under čl. 45 st. 1 -/
  endedForNewCircumstances : Bool
  /-- the court replaced it by the measure of čl. 44 (čl. 45 st. 2 tač. c) -/
  replacedByTreatment : Bool
  /-- the person began serving a prison sentence that ends the measure (čl. 47) -/
  prisonBegun : Bool
  /-- the institution allowed the person, at their request, to finish the final school year or training (čl. 163 st. 3) -/
  finishingSchool : Bool
  deriving DecidableEq, Repr

/-- The conduct is the number of months the person is kept in the home. -/
abbrev Months := Nat

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službene novine Federacije BiH 7/14, 74/20"
    article }

def newCircumstances : Exception Situation where
  source := law "čl. 45 st. 1"
  holds s := s.endedForNewCircumstances = true

/-- Čl. 45 st. 1: "ili nastupe druge okolnosti predviđene zakonom, a one bi bile od značaja za donošenje odluke, sud može
obustaviti izvršenje". -/
def otherCircumstance : OpenTerm Situation where
  term := "druge okolnosti predviđene zakonom"
  source := law "čl. 45 st. 1"
  decidedBy := "the judge who imposed the measure (čl. 121 st. 1, 3)"
  why := "the law does not list the circumstances, nor say whether reaching the age limit of čl. 169 st. 4 is one"

/-- Such a circumstance lets the court end the measure before six months. -/
def groundToEnd : Exception Situation where
  source := law "čl. 45 st. 1"
  holds s := otherCircumstance.Holds s

def treatment : Exception Situation where
  source := law "čl. 45 st. 2 tač. c"
  holds s := s.replacedByTreatment = true

def prison : Exception Situation where
  source := law "čl. 47"
  holds s := s.prisonBegun = true

def school : Exception Situation where
  source := law "čl. 163 st. 4"
  holds s := s.finishingSchool = true

/-- Čl. 42 st. 3: the person stays in the home at least six months and at most four years. -/
def minimumStay : Norm Situation Months where
  source := law "čl. 42 st. 3"
  scope s := s.inHome = true
  exceptions := [newCircumstances, groundToEnd, treatment, prison]
  deontic := .duty fun _ m => 6 ≤ m ∧ m ≤ 48

/-- Čl. 169 st. 4: the person on whom the measure was imposed may stay in the home until they turn 23, not longer. -/
def ageLimit : Norm Situation Months where
  source := law "čl. 169 st. 4"
  scope s := s.inHome = true
  exceptions := [school]
  deontic := .duty fun s m => m ≤ s.monthsUntil23

/-- Offended at 17, tried at 22 (čl. 69 st. 1), admitted four months before turning 23; no court decision has ended or
replaced the measure, no prison sentence, no schooling to finish. -/
def witness : Situation := ⟨true, 4, false, false, false, false⟩

/-- The person of `witness` must stay six months and may stay only four. Both rules speak of every person in the home
under this measure, stand in one act, and no clause orders them. Holds if the birthday is no ground of čl. 45 st. 1 for the court to end the measure. -/
theorem conflict (h : ¬ otherCircumstance.Holds witness) : GenuineConflict minimumStay ageLimit := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [minimumStay, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl
    · exact Bool.noConfusion
    · exact h
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro e he
    simp only [ageLimit, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion
  · intro m hm
    have h1 : 6 ≤ m := hm.1.1
    have h2 : m ≤ 4 := hm.2
    exact absurd (Nat.le_trans h1 h2) (by decide)

/-- Nothing collides for a person admitted six months or more before turning 23. -/
theorem no_collision_with_six_months_left {s : Situation} (h : 6 ≤ s.monthsUntil23) :
    ¬ Collide minimumStay ageLimit s :=
  fun hc => hc.2.2 6 ⟨⟨by decide, by decide⟩, h⟩

/-- If the birthday, or anything else in the situation, is such a circumstance, nothing collides. -/
theorem no_conflict_if_ground {s : Situation} (h : otherCircumstance.Holds s) :
    ¬ GenuineConflictAt minimumStay ageLimit s :=
  not_genuine_of_defeated (Or.inl ⟨groundToEnd, List.Mem.tail _ (List.Mem.head _), h⟩)

/-- Where the court has ended or replaced the measure under čl. 45 st. 1, the minimum no longer binds. -/
theorem no_conflict_after_decision {s : Situation} (h : s.endedForNewCircumstances = true) :
    ¬ GenuineConflictAt minimumStay ageLimit s :=
  not_genuine_of_defeated (Or.inl ⟨newCircumstances, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih2159CrossCheck
