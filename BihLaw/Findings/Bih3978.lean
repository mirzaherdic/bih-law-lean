import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3978: transport of a primary school pupil with developmental difficulties enrolled outside the school area in Unsko-sanski kanton: the founder need not pay (Zakon o osnovnom odgoju i obrazovanju čl. 107 st. 2) vs the founder must pay it whatever the school (Pedagoški standardi i normativi za osnovno obrazovanje čl. 50 st. 2)

Formalized in MH-3213. Law: Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26), čl. 107.
Bylaw: Pedagoški standardi i normativi za osnovno obrazovanje (20/24), čl. 50, adopted by the Government under čl. 38 of the law.

* Law čl. 107 st. 1: 'Učenici osnovne škole koji stanuju na udaljenosti više od tri kilometra od škole koju pohađaju imaju pravo na besplatan
  prijevoz do škole.' (three kilometres since 5/26)
* st. 2: 'Ako se učenik iz stava (1) ovog člana upiše u školu izvan školskog područja, osnivač nije dužan snositi troškove prijevoza učenika.'
* st. 3: 'Ako učenik ima veće probleme sa kretanjem ili ima veće onesposobljenje, škola će osigurati sredstva za prijevoz neovisno o udaljenosti između
  kuće i škole.'
* Standards čl. 50 st. 2: 'Za učenike sa teškoćama u razvoju besplatan prijevoz organizira i potrebna sredstva osigurava osnivač, neovisno od
  njihovog mjesta stanovanja i škole koju pohađaju.'

**Readings.**
* 'Nije dužan snositi' is read as leaving the founder free to pay or not (`.freedom`): st. 2 takes the case out of the right of st. 1, and st. 5 leaves
  a subsidy to the founder's choice ('Osnivač može … subvencionirati'). The other reading (`.noDutyHere`): the sentence only says that čl. 107 creates
  no duty, and leaves room for one from another act; then nothing collides (`no_collision_if_room_left`).
* st. 3 speaks of distance and of the school, but the founder provides the funds (st. 8), so it is written as an `Exception` of st. 2, in favour of no
  conflict.
* čl. 38 st. 2 tač. l of the law has the standards set norms on 'učeničkog standarda'. It is a power to regulate, no clause by which čl. 107 gives way.

**Priority.** A law and a bylaw of one legal order: the bylaw is narrower in persons and later, but neither rule reaches across ranks
(`unsettled_of_rank_ne`). The law is the norm to apply (`law_prevails`), and the bylaw gives a pupil a right the law lets the founder refuse.
-/

namespace BihLaw.Findings.Bih3978

structure Pupil where
  /-- Metres from home to the school attended. -/
  metres : Nat
  /-- Enrolled 'u školu izvan školskog područja'. -/
  outsideArea : Bool
  /-- 'učenik sa teškoćama u razvoju'. -/
  difficulties : Bool
  /-- 'veće probleme sa kretanjem ili … veće onesposobljenje'. -/
  greaterDisability : Bool
  deriving Repr

inductive Founder where
  | pays
  | refuses
  deriving DecidableEq, Repr

inductive Reading where
  | freedom
  | noDutyHere
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

/-- čl. 107 st. 3, quoted above. -/
def greaterNeed : Exception Pupil :=
  { source := lawSrc "čl. 107 st. 3", holds := fun p => p.greaterDisability = true }

/-- čl. 107 st. 2. Conditions: a pupil 'iz stava (1)', who lives more than three kilometres from the school attended, enrolled outside the
school area. On `.freedom` the founder may refuse the cost. -/
def law (r : Reading) : Norm Pupil Founder :=
  { source := lawSrc "čl. 107 st. 2"
    enacted := 20230926
    scope := fun p => 3000 < p.metres ∧ p.outsideArea = true
    exceptions := [greaterNeed]
    deontic := .permission fun _ c => r = .freedom ∧ c = .refuses }

/-- Standards čl. 50 st. 2. Condition: a pupil with developmental difficulties; home and school make no difference. -/
def standards : Norm Pupil Founder :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
                gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article := "čl. 50 st. 2" }
    enacted := 20240619
    scope := fun p => p.difficulties = true
    deontic := .duty fun _ c => c = .pays }

/-- A pupil with a speech disorder, without mobility problems or a greater disability, lives five kilometres from a school outside the
school area and attends it. -/
def witness : Pupil := { metres := 5000, outsideArea := true, difficulties := true, greaterDisability := false }

theorem law_applies (r : Reading) : (law r).applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he h
  simp only [law, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion h

/-- The law lets the founder refuse the cost of the witness's transport; the standards order the founder to pay it. -/
theorem conflict : GenuineConflict (law .freedom) standards :=
  ⟨witness,
    ⟨law_applies _, Norm.applies_of_no_exceptions rfl rfl, .refuses, ⟨rfl, rfl⟩, fun h => Founder.noConfusion h⟩,
    unsettled_of_rank_ne (by simp [law, standards, lawSrc]) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply, whatever the later and narrower bylaw says. -/
theorem law_prevails : Prevails (law .freedom) standards witness :=
  (superior_beats_posterior (a := law .freedom) (b := standards) (s := witness) rfl (by decide) (fun h => h) (fun h => h) (law_applies _)
    (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control, the reading not taken: čl. 107 st. 2 only says that this article creates no duty. -/
theorem no_collision_if_room_left (p : Pupil) : ¬ Collide (law .noDutyHere) standards p :=
  fun ⟨_, _, _, h, _⟩ => Reading.noConfusion h.1

/-- Control: for a pupil with a greater disability st. 3 takes the case out of st. 2. -/
theorem no_collision_greater_disability (r : Reading) (p : Pupil) (h : p.greaterDisability = true) :
    ¬ Collide (law r) standards p :=
  not_collide_of_defeated_left ⟨greaterNeed, by simp [law], h⟩

/-- Control: a pupil without developmental difficulties is outside the standards' rule. -/
theorem no_collision_without_difficulties (r : Reading) (p : Pupil) (h : p.difficulties = false) :
    ¬ Collide (law r) standards p :=
  fun ⟨_, hs, _⟩ => Bool.noConfusion (h.symm.trans hs.1)

end BihLaw.Findings.Bih3978
