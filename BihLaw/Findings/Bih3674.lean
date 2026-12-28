import BihLaw.Defeasible

/-!
# BIH-3674: a person who turns 23 before six months in the correctional home (Brčko law on children and juveniles in criminal proceedings čl. 42 st. 3 against čl. 168 st. 4)

Formalized in MH-2656. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11):
* čl. 42 st. 3: 'U vaspitno-popravnom domu maloljetnik ostaje najmanje šest mjeseci, a najduže četiri godine, …'
* čl. 45 st. 2 tač. c: the measure 'ne može [se] obustaviti prije isteka roka od šest mjeseci, a do isteka ovog roka može se zamijeniti samo mjerom iz člana 44 ovog zakona'
* čl. 168 st. 4: 'Lice kome je izrečena zavodska mjera upućivanja u vaspitno-popravni dom, u njemu može ostati do navršene 23 godine.'
* čl. 162 st. 3, 4: čl. 168 st. 4 does not apply to a person the home lets finish the last year of school or a training.
* čl. 69 st. 1: the measure may be imposed on an adult who offended as a juvenile and had not turned 23 at the trial. So entering the
  home shortly before 23 is possible.
* čl. 45 st. 1: the court may stop a measure, without the minimum of st. 2, when new circumstances appear, when the decision cannot
  be executed because the juvenile or the parents refuse to follow it, or 'druge okolnosti predviđene zakonom' occur that would matter for the decision.

**The open point** is whether the 23rd birthday is one of those other circumstances. For it: the age limit is written in the law. Against it: the
birthday is known when the measure is chosen, st. 1 is about the choice of the measure, and čl. 162 st. 1, which lists when a person is released,
does not name it. It is an open term: `conflict` assumes that the birthday is no such ground, `not_genuine_if_ground` shows what follows if it is.

Modelling choices.
* 'može ostati do' is an upper limit: čl. 162 st. 4 has to lift it, and would say nothing otherwise.
* The longest stay of four years (čl. 42 st. 3) is left out: the theorem needs only the shortest.
* A measure ended by a prison sentence (čl. 47) and release on condition (čl. 43 st. 1, itself only after six months) are left out for both norms.
-/

namespace BihLaw.Findings.Bih3674

open BihLaw

/-- A person and the measure. -/
structure Resident where
  /-- the measure of the correctional home is being executed -/
  inHome : Bool
  /-- age on entering the home, in months -/
  ageAtEntry : Nat
  /-- the home lets the person finish the last year of school or a training (čl. 162 st. 3) -/
  finishingSchool : Bool
  /-- the court replaced the measure by the special institution of čl. 44 (čl. 45 st. 2 tač. c) -/
  replaced : Bool
  /-- new or unknown circumstances, or a refusal that keeps the decision from being executed (čl. 45 st. 1, first two grounds) -/
  newCircumstance : Bool
  deriving Repr

/-- Conduct: how many months the person spends in the home. -/
abbrev MonthsInHome := Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- Čl. 45 st. 1 (quoted above): another circumstance provided by law lets the court stop the measure whatever time has passed. -/
def otherCircumstance : OpenTerm Resident :=
  { term := "druge okolnosti predviđene zakonom", source := src "čl. 45 st. 1"
    decidedBy := "the judge who imposed the measure (čl. 121 st. 1, 3)"
    why := "the law does not list the circumstances, nor say whether reaching the age limit of čl. 168 st. 4 is one" }

/-- Čl. 42 st. 3 (quoted above). Condition: the measure is executed in the home. Exceptions: replacement under čl. 45 st. 2 tač. c and the grounds
of čl. 45 st. 1. Compliant: at least six months. -/
def minimumStay : Norm Resident MonthsInHome :=
  { source := src "čl. 42 st. 3"
    scope := fun p => p.inHome = true
    exceptions :=
      [{ source := src "čl. 45 st. 2 tač. c", holds := fun p => p.replaced = true },
       { source := src "čl. 45 st. 1", holds := fun p => p.newCircumstance = true },
       { source := src "čl. 45 st. 1", holds := fun p => otherCircumstance.Holds p }]
    deontic := .duty fun _ t => 6 ≤ t }

/-- Čl. 168 st. 4 (quoted above). Condition: the measure is executed in the home. Exception: finishing school (čl. 162 st. 4). Compliant: the stay
ends by the 23rd birthday (276 months). -/
def ageLimit : Norm Resident MonthsInHome :=
  { source := src "čl. 168 st. 4"
    scope := fun p => p.inHome = true
    exceptions := [{ source := src "čl. 162 st. 4", holds := fun p => p.finishingSchool = true }]
    deontic := .duty fun p t => p.ageAtEntry + t ≤ 276 }

/-- Enters the home four months before turning 23; no exception on the facts. -/
def witness : Resident :=
  { inHome := true, ageAtEntry := 272, finishingSchool := false, replaced := false, newCircumstance := false }

theorem collide (h : ¬ otherCircumstance.Holds witness) : Collide minimumStay ageLimit witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp only [minimumStay, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact h
  · intro e he
    simp only [ageLimit, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.false_ne_true
  · intro t ht
    have h1 : 6 ≤ t := ht.1
    have h2 : 272 + t ≤ 276 := ht.2
    exact absurd (Nat.le_trans (Nat.add_le_add_left h1 272) h2) (by decide)

/-- The witness is a person who offended as a juvenile, is sentenced to the correctional home at 22 and a half and enters it four months before turning
23, not in the last year of a school and not impaired in development. On the birthday čl. 168 st. 4 no longer lets them stay, while čl. 42 st. 3 wants
two more months. If the birthday is no ground of čl. 45 st. 1, no length of stay meets both. Both paragraphs are of one act and govern the same
persons, and no clause orders them. -/
theorem conflict (h : ¬ otherCircumstance.Holds witness) : GenuineConflict minimumStay ageLimit :=
  ⟨witness, collide h, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- If the court finds such a ground in the situation, the minimum no longer binds and nothing collides. -/
theorem not_genuine_if_ground {p : Resident} (h : otherCircumstance.Holds p) : ¬ GenuineConflictAt minimumStay ageLimit p :=
  not_genuine_of_defeated (Or.inl ⟨{ source := src "čl. 45 st. 1", holds := fun p => otherCircumstance.Holds p }, by simp [minimumStay], h⟩)

/-- Whoever enters the home by 22 and a half can meet both. -/
theorem no_collision_if_early {p : Resident} (h : p.ageAtEntry ≤ 270) : ¬ Collide minimumStay ageLimit p :=
  fun hc => hc.2.2 6 ⟨Nat.le_refl 6, show p.ageAtEntry + 6 ≤ 276 by omega⟩

end BihLaw.Findings.Bih3674
