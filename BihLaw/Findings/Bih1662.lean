import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1662: assessing preschool staff: the existing bylaws apply until new ones are adopted (Zakon o predškolskom odgoju i obrazovanju čl. 79 st. 2 with čl. 48 st. 1) vs the rulebook 9/13 ceases to have effect (Pravilnik o ocjenjivanju 7/21 čl. 40)

Formalized in MH-1227. Srednjobosanski kanton.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona 10/17, 11/21):
* čl. 79 st. 2: 'Postojeći podzakonski akti primjenjivat će se do donošenja novih, u dijelu koji nije u suprotnosti s ovim zakonom.'
* čl. 48 st. 1: 'Rad zaposlenika ocjenjuje se na osnovu Pravilnika o ocjenjivanju i napredovanju odgajatelja i stručnih saradnika u
  predškolskim ustanovama te učitelja, nastavnika / profesora i stručnih saradnika u osnovnim i srednjim školama …'

Pravilnik o ocjenjivanju … u osnovnim i srednjim školama (Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25):
* čl. 40: 'Stupanjem na snagu ovoga pravilnika prestaje važiti Pravilnik o ocjenjivanju („Službene novine Srednjobosanskog kantona“, broj
  9/13).'
* čl. 1: it governs the staff 'u osnovnim i srednjim školama'.

The rulebook 9/13 is not in corpus. That it covers preschool staff and existed in 2017 is taken from the title čl. 48 st. 1 gives it, which
the Croatian edition of 7/21 čl. 40 repeats for the repealed act.

**The reading that decides it** (`Reading`).
* `.untilReplaced` (taken): čl. 79 st. 2 says itself how long the existing bylaws apply: 'do donošenja novih'. Their application ends with a
  new bylaw on the matter, not with a repeal that puts nothing in their place, and čl. 48 st. 1 orders the assessment on that rulebook.
* `.carryOverOnly`: čl. 79 st. 2 only keeps the old bylaws from falling with the law of 2001; the body that adopts them may repeal
  them at any time. Then nothing collides (`no_collision_carryOverOnly`).

Modelling choices.
* Situation: the assessment of a member of staff on a day, and whether a new bylaw on assessing that kind of staff has been adopted.
  The rulebook 7/21 is not one for preschool staff (its čl. 1). For primary and secondary staff it is.
* Conduct: whether the rulebook 9/13 is applied to the assessment. Čl. 40 ends its validity whole, so it may not be applied.
* Priority: a bylaw against a law of the same legal order; neither yields. The rulebook is not issued under the preschool law, but a bylaw of
  the canton stands below every law of the canton.
-/

namespace BihLaw.Findings.Bih1662

inductive Staff where
  | preschool
  | primarySchool
  | secondarySchool
  deriving Repr, DecidableEq

/-- An assessment of a member of staff. -/
structure Assessment where
  staff : Staff
  /-- The day, as `YYYYMMDD`. -/
  day : Nat
  /-- A bylaw on assessing this kind of staff was adopted after the law of 2017. -/
  newBylaw : Bool
  /-- The part of the rulebook 9/13 to be applied is contrary to the law of 2017. -/
  contraryToLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the rulebook 9/13 is applied. -/
inductive Conduct where
  | applied
  | notApplied
  deriving Repr, DecidableEq

/-- Two readings of čl. 79 st. 2. -/
inductive Reading where
  | untilReplaced
  | carryOverOnly
  deriving Repr, DecidableEq

/-- Law čl. 79 st. 2 with čl. 48 st. 1 (quoted above). Conditions encoded: preschool staff; from the law's entry into force (16 August 2017,
čl. 80); no new bylaw adopted; the part applied not contrary to the law; on `.carryOverOnly`, also only until the rulebook 9/13 is
repealed (10 June 2021). Compliant: the rulebook 9/13 is applied. -/
def existingApply (r : Reading) : Norm Assessment Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju",
        gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article := "čl. 79 st. 2" }
    enacted := 20170816
    scope := fun a => a.staff = .preschool ∧ 20170816 ≤ a.day ∧ a.newBylaw = false ∧ a.contraryToLaw = false ∧
      (r = .carryOverOnly → a.day < 20210610)
    deontic := .duty fun _ c => c = .applied }

/-- Rulebook čl. 40 (quoted above). Condition encoded: from its entry into force, the day of its adoption (10 June 2021, čl. 41), for all
the staff the rulebook 9/13 covered. Compliant: the rulebook 9/13 is not applied. -/
def ceases : Norm Assessment Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
        gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article := "čl. 40" }
    enacted := 20210610
    scope := fun a => 20210610 ≤ a.day
    deontic := .duty fun _ c => c = .notApplied }

def witness : Assessment := { staff := .preschool, day := 20261201, newBylaw := false, contraryToLaw := false }

theorem collide : Collide (existingApply .untilReplaced) ceases witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, show 20170816 ≤ 20261201 by decide, rfl, rfl, fun h => Reading.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl (show 20210610 ≤ 20261201 by decide),
    fun _ ⟨h1, h2⟩ => Conduct.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: a kindergarten assesses an educator on 1 December 2026. No bylaw on assessing preschool staff has been adopted
since 2017. If it applies the rulebook 9/13, it applies an act čl. 40 has ended; if it does not, it breaks čl. 79 st. 2, which keeps the
existing bylaws in application until new ones are adopted. -/
theorem conflict : GenuineConflict (existingApply .untilReplaced) ceases :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (a : Assessment) (ha : (existingApply .untilReplaced).applies a) (hb : ceases.applies a) :
    Prevails (existingApply .untilReplaced) ceases a :=
  (superior_beats_posterior (a := existingApply .untilReplaced) (b := ceases) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

/-- On the reading not taken nothing collides: the law's rule ends with the repeal. -/
theorem no_collision_carryOverOnly (a : Assessment) : ¬ Collide (existingApply .carryOverOnly) ceases a := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h1' : a.day < 20210610 := h1.2.2.2.2 rfl
  have h2' : 20210610 ≤ a.day := h2
  omega

/-- Control: once a new bylaw on the staff in question is adopted, the old one is no longer kept. This is also the result if the rulebook
7/21 itself were read as the new bylaw for preschool staff. -/
theorem no_collision_new_bylaw (r : Reading) (a : Assessment) (h : a.newBylaw = true) :
    ¬ Collide (existingApply r) ceases a :=
  fun ⟨⟨hs, _⟩, _, _⟩ => Bool.noConfusion (h.symm.trans hs.2.2.1)

end BihLaw.Findings.Bih1662
