import BihLaw.Defeasible

/-!
# BIH-2159: a person who turns 23 before six months in the correctional home: the measure lasts at least six months (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 42 st. 3) vs the person may stay only until 23 (čl. 169 st. 4)

Službene novine Federacije BiH 7/14, 74/20. Formalized in MH-1607.

* Čl. 42 st. 3: "U odgojno-popravnom domu maloljetnik ostaje najkraće šest mjeseci a najduže četiri godine, s tim da sud svakih šest mjeseci
  razmatra da li postoji osnova za obustavu izvršenja ove mjere ili za zamjenu nekom drugom odgojnom mjerom prema članu 45. stav (2) tačka c) ovog
  zakona."
* Čl. 45 st. 2 tač. c: "mjera upućivanja u odgojno-popravni dom ne može se obustaviti od izvršenja prije isteka roka od šest mjeseci, a do isteka
  ovog roka može se zamijeniti samo mjerom iz člana 44. ovog zakona."
* Čl. 169 st. 4: "Osoba kojoj je izrečena zavodska mjera upućivanje u odgojno-popravni dom u njemu može ostati do navršene 23. godine."
* Čl. 163 st. 4 lifts čl. 169 st. 4 for a juvenile who is finishing school or training (st. 3).
* Čl. 69 st. 1: the measure may be imposed on an adult who offended as a juvenile and "u vrijeme suđenja nije imala navršene 23 godine života".
  The start may be put off by up to a year (čl. 160 st. 2). So entering the home shortly before 23 is possible.

Modelling choices.
* 'može ostati do' is an upper limit: čl. 163 st. 4 has to lift it, and it would say nothing otherwise.
* **The open point** is čl. 45 st. 1: the court may stop a measure when "nastupe druge okolnosti predviđene zakonom, a one bi bile od značaja za
  donošenje odluke"; the minimum of st. 2 does not bind it there ("Osim u slučajevima iz stava (1)"). Whether the 23rd birthday is such a
  circumstance is for the court. For it: the age limit is written in the law. Against it: the birthday is known when the measure is chosen, and st. 1
  is about the choice of the measure. It is an open term; `conflict` assumes that the ground is not met, `not_genuine_if_ground` shows what follows if it is.
* The educational institution (čl. 41 st. 2, 164 st. 6) is not claimed: there the court may always replace the measure within six months by the
  educational centre (čl. 45 st. 2 tač. b, čl. 36). For the home the only replacement is čl. 44, for a person impaired in development.
* A measure ended by a prison sentence (čl. 47) and conditional release (čl. 43 st. 1, itself only after six months) are left out for both norms.
-/

namespace BihLaw.Findings.Bih2159

open BihLaw

/-- A person and the measure. -/
structure Resident where
  /-- the measure of the correctional home ('odgojno-popravni dom') is being executed -/
  inHome : Bool
  /-- age on entering the home, in months -/
  ageAtEntry : Nat
  /-- in the last year of school or at the end of training, release would prevent finishing it, and the person asked to finish (čl. 163 st. 3) -/
  finishingSchool : Bool
  /-- the court replaced the measure by the special institution of čl. 44 (čl. 45 st. 2 tač. c) -/
  replaced : Bool
  deriving Repr

/-- Conduct: how many months the person spends in the home. -/
abbrev MonthsInHome := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- Čl. 45 st. 1 (quoted above): another circumstance provided by law lets the court stop the measure whatever time has passed. -/
def otherCircumstance : OpenTerm Resident :=
  { term := "druge okolnosti predviđene zakonom", source := src "čl. 45 st. 1"
    decidedBy := "the judge who imposed the measure (čl. 121 st. 1, 3)"
    why := "the law does not list the circumstances, nor say whether reaching the age limit of čl. 169 st. 4 is one" }

/-- Čl. 42 st. 3 (quoted above). Condition encoded: the measure is executed in the home. Exceptions: replacement under čl. 45 st. 2 tač. c; a
circumstance of čl. 45 st. 1. Compliant: at least six months. -/
def minimumStay : Norm Resident MonthsInHome :=
  { source := src "čl. 42 st. 3"
    scope := fun p => p.inHome = true
    exceptions :=
      [{ source := src "čl. 45 st. 2 tač. c", holds := fun p => p.replaced = true },
       { source := src "čl. 45 st. 1", holds := fun p => otherCircumstance.Holds p }]
    deontic := .duty fun _ t => 6 ≤ t }

/-- Čl. 169 st. 4 (quoted above). Condition encoded: the measure is executed in the home. Exception: finishing school (čl. 163 st. 3, 4).
Compliant: the stay ends by the 23rd birthday (276 months). -/
def ageLimit : Norm Resident MonthsInHome :=
  { source := src "čl. 169 st. 4"
    scope := fun p => p.inHome = true
    exceptions := [{ source := src "čl. 163 st. 4", holds := fun p => p.finishingSchool = true }]
    deontic := .duty fun p t => p.ageAtEntry + t ≤ 276 }

/-- Enters the home four months before turning 23, is not finishing school; the measure is not replaced. -/
def witness : Resident := { inHome := true, ageAtEntry := 272, finishingSchool := false, replaced := false }

theorem collide (h : ¬ otherCircumstance.Holds witness) : Collide minimumStay ageLimit witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp only [minimumStay, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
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

/-- The witness in words: a person who offended as a juvenile is sentenced to the correctional home at 22, the start is put off, and they enter it
four months before turning 23. They are not in the last year of a school and not impaired in development. On the birthday čl. 169 st. 4 no longer
lets them stay, while čl. 42 st. 3 wants two more months. If the court finds that the birthday is no ground of čl. 45 st. 1, no length of stay meets
both. Both paragraphs are of one act and govern the same persons, and no clause orders them. -/
theorem conflict (h : ¬ otherCircumstance.Holds witness) : GenuineConflict minimumStay ageLimit :=
  ⟨witness, collide h, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- If the court finds a ground of čl. 45 st. 1 in the situation, the minimum no longer binds and nothing collides. -/
theorem not_genuine_if_ground {p : Resident} (h : otherCircumstance.Holds p) : ¬ GenuineConflictAt minimumStay ageLimit p :=
  not_genuine_of_defeated (Or.inl ⟨{ source := src "čl. 45 st. 1", holds := fun p => otherCircumstance.Holds p }, by simp [minimumStay], h⟩)

/-- Whoever enters the home by 22 and a half can meet both. -/
theorem no_collision_if_early {p : Resident} (h : p.ageAtEntry ≤ 270) : ¬ Collide minimumStay ageLimit p :=
  fun hc => hc.2.2 6 ⟨Nat.le_refl 6, show p.ageAtEntry + 6 ≤ 276 by omega⟩

end BihLaw.Findings.Bih2159
