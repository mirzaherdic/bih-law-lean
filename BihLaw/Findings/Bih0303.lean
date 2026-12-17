import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0303: unexcused absence over 26 lessons: the pupil's regular status ends of itself (RS Pravilnik o ocjenjivanju 24/19, čl. 26 st. 1 tač. 5) vs regular status lost only on the grounds of the law, expulsion only by the teachers' council's decision and the director's rješenje (Zakon o srednjem obrazovanju i vaspitanju čl. 86 st. 1, čl. 83 st. 1–4)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text) and the Minister's Правилник о
оцјењивању ученика у настави и полагању испита у средњој школи (Službeni glasnik Republike Srpske 24/19, the Ministry's
own copy; not amended), adopted under čl. 78 st. 11 of the law ('Ministar donosi pravilnik o ocjenjivanju učenika u
nastavi i polaganju ispita u srednjoj školi'). Formalized in MH-498.

Law čl. 86 st. 1: 'Učenik gubi status redovnog učenika: 1) završavanjem obrazovanja, 2) ispisivanjem iz škole,
3) isključenjem iz škole, 4) napuštanjem škole, 5) kada izgubi pravo na redovno školovanje.' St. 3: 'Postupak i uslovi
za utvrđivanje prestanka statusa redovnog učenika utvrđuju se aktima škole.'
Law čl. 70 st. 1 tač. 1: the pupil has the right to 'pohađanje nastave i izvršavanje školskih obaveza'.
Law čl. 83 st. 1: 'Isključenje iz škole kao vaspitno-disciplinska mjera može se izreći samo za težu povredu obaveze
učenika.' St. 2 tač. 11: a graver breach is 'neopravdano izostajanje sa nastave i drugih oblika obrazovno-vaspitnog
rada'. St. 3: 'Na osnovu odluke nastavničkog vijeća o isključenju učenika iz škole, direktor škole donosi rješenje o
isključenju učenika iz škole.' St. 4: appeal to the school board within eight days.
Rulebook čl. 26 st. 1 tač. 5: 'ако ученик неоправдано изостане са наставе више од 26 часова, престаје му статус
редовног ученика.'

Modelling choices.
* Situation: a regular pupil of a secondary school, the number of lessons he has missed without excuse in the school
  year, and which grounds of law čl. 86 st. 1 are established: completion (tač. 1), an ispisnica (tač. 2), the
  director's rješenje on expulsion on the council's decision (tač. 3, čl. 83 st. 3). Conduct: whether the school keeps
  him as a regular pupil (lets him attend as one).
* Law čl. 86 st. 1 with čl. 70 st. 1 tač. 1 is read as a permission: while none of the five grounds holds, the pupil
  keeps regular status and may attend. Tač. 4 ('napuštanjem škole') and tač. 5 ('kada izgubi pravo na redovno
  školovanje') are open terms: the law leaves the conditions to the school's acts (st. 3). The theorem takes as
  hypotheses that neither is met in the witness (the school's acts do not call 27 unexcused lessons abandonment or a loss
  of the right; nothing in the law does). Were the rulebook itself read as filling tač. 5, there would be no
  collision; that reading is not taken (the rulebook's mandate, čl. 78 st. 11, is assessment and examinations, and
  st. 3 names the school's acts), and the finding lists both terms in `open_terms`.
* Rulebook čl. 26 st. 1 tač. 5 is a rule on status, a duty: more than 26 unexcused lessons, the status has ended, so
  the school may not keep him as a regular pupil. It names no decision and no appeal.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0303

/-- A regular pupil of a secondary school in a school year. -/
structure Pupil where
  /-- Lessons missed without excuse ('неоправдано изостане са наставе … часова'). -/
  unexcusedLessons : Nat
  /-- Has completed his education (law čl. 86 st. 1 tač. 1). -/
  completed : Bool
  /-- Has left the school with an ispisnica (tač. 2, st. 2). -/
  deregistered : Bool
  /-- The director has issued the rješenje on expulsion on the teachers' council's decision (tač. 3, čl. 83 st. 3). -/
  expelled : Bool
  deriving Repr

/-- What the school does with the pupil's status. -/
structure Treatment where
  /-- Keeps him as a regular pupil, attending classes. -/
  keepsRegular : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article := "čl. 26 st. 1 tač. 5" }

/-- Law čl. 86 st. 1 tač. 4: 'napuštanjem škole'. -/
def abandoned : OpenTerm Pupil :=
  { term := "napuštanjem škole"
    source := lawSrc "čl. 86 st. 1 tač. 4"
    decidedBy := "the school, under its acts (čl. 86 st. 3), under review of the school board and the courts"
    why := "the law does not say when a pupil has abandoned school; st. 3 leaves the conditions to the school's acts" }

/-- Law čl. 86 st. 1 tač. 5: 'kada izgubi pravo na redovno školovanje'. -/
def lostRight : OpenTerm Pupil :=
  { term := "kada izgubi pravo na redovno školovanje"
    source := lawSrc "čl. 86 st. 1 tač. 5"
    decidedBy := "the school, under the law and its acts (čl. 86 st. 3), under review of the school board and the courts"
    why := "the law names some cases (čl. 77 st. 7, čl. 77 st. 11) but no closed list; st. 3 leaves the conditions to the school's acts" }

/-- Law čl. 86 st. 1: "Učenik gubi status redovnog učenika: 1) završavanjem obrazovanja, 2) ispisivanjem iz škole,
3) isključenjem iz škole, 4) napuštanjem škole, 5) kada izgubi pravo na redovno školovanje."; čl. 70 st. 1 tač. 1:
"Učenik ima pravo na: 1) pohađanje nastave i izvršavanje školskih obaveza"; čl. 83 st. 3 (expulsion by the director's
rješenje on the council's decision).

Conditions encoded: none of the five grounds holds (tač. 4 and 5 as open terms). Allows: the school keeps him as a
regular pupil. -/
def statusKept : Norm Pupil Treatment :=
  { source := lawSrc "čl. 86 st. 1"
    scope := fun p => p.completed = false ∧ p.deregistered = false ∧ p.expelled = false ∧
      ¬ abandoned.Holds p ∧ ¬ lostRight.Holds p
    deontic := .permission fun _ t => t.keepsRegular = true }

/-- Rulebook čl. 26 st. 1 tač. 5: "ако ученик неоправдано изостане са наставе више од 26 часова, престаје му статус
редовног ученика."

Conditions encoded: more than 26 lessons missed without excuse. Compliant: the school does not keep him as a regular
pupil. -/
def statusEnds : Norm Pupil Treatment :=
  { source := rulebookSrc
    enacted := 20190330
    scope := fun p => 26 < p.unexcusedLessons
    deontic := .duty fun _ t => t.keepsRegular = false }

/-- Witness: a second-grade pupil misses 30 lessons without excuse by March; the teachers' council imposes no
expulsion (or a reprimand, čl. 82 st. 2); he has not completed school or left with an ispisnica. -/
def witness : Pupil := { unexcusedLessons := 30, completed := false, deregistered := false, expelled := false }

theorem collide (hab : ¬ abandoned.Holds witness) (hlr : ¬ lostRight.Holds witness) :
    Collide statusKept statusEnds witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, hab, hlr⟩,
    Norm.applies_of_no_exceptions rfl (by decide : 26 < 30),
    ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: a second-grade pupil of an RS secondary school misses 30 lessons without excuse by March.
The school stepped up educational work at 15 lessons (law čl. 83 st. 9); the teachers' council has not decided to
expel him, so there is no rješenje on expulsion; he has not completed school, left with an ispisnica, and (on the
school's acts) neither abandoned school nor lost the right to regular schooling. Under law čl. 86 st. 1 he keeps
regular status and may attend (čl. 70 st. 1 tač. 1); under rulebook čl. 26 st. 1 tač. 5 his regular status has
ended. The rulebook takes away what the law allows; it is a bylaw of the law and neither yields, so no reconciling
rule decides (*lex superior* names the law). The conclusion rests on the two open terms of čl. 86 st. 1 tač. 4 and 5
not being met. -/
theorem conflict (hab : ¬ abandoned.Holds witness) (hlr : ¬ lostRight.Holds witness) :
    GenuineConflict statusKept statusEnds :=
  ⟨witness, collide hab hlr, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0303
