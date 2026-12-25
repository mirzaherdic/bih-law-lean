import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1662, cross-check (MH-1499)

Second formalization, written without reading `BihLaw.Findings.Bih1662` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1499 and the articles in `corpus/`.

**The old rulebook.** 9/13 was the rulebook on assessing and advancing preschool educators and professional associates and the
teachers and professional associates of primary and secondary schools. That it covered preschool staff is known from its full title, which
the Croatian edition of 7/21 čl. 40 prints (`meta.json` of the rulebook 7/21) and the Ministry's archived copy bears
(`corpus/sources/canton-srednjobosanski--education.md`); its text is not in `corpus/`.

**What is 'new'.** The preschool law keeps existing bylaws "do donošenja novih" (čl. 79 st. 2). For the assessment of staff it says itself
which act is meant: a rulebook on educators and professional associates in preschool institutions and on school staff, adopted by the
Government of the canton (čl. 48 st. 1). The rulebook 7/21, of the Ministry, regulates primary and secondary schools only (čl. 1), so it
is not the new bylaw for preschool staff. If it were, čl. 79 st. 2 would have stopped working and nothing would collide
(`no_collision_once_replaced`).

**Not contrary to the law.** Čl. 79 st. 2 keeps old bylaws "u dijelu koji nije u suprotnosti s ovim zakonom". Čl. 48 st. 1 names another
adopting body (the Government, not the minister) for the future rulebook; that is a rule on competence to adopt, not on the content of
the existing one, which čl. 79 st. 2 keeps because it was adopted under earlier rules. The part in question is a field of the situation.
-/

namespace BihLaw.Findings.Bih1662CrossCheck

open BihLaw

inductive Staff where
  /-- odgajatelj -/
  | educator
  /-- stručni saradnik in a preschool institution -/
  | preschoolAssociate
  /-- teacher or professional associate of a primary or secondary school -/
  | schoolStaff
  deriving DecidableEq, Repr

/-- The question which rules govern an employee's assessment on a day. -/
structure Case where
  staff : Staff
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- a new rulebook that covers this employee's assessment has been adopted (for preschool staff, that of čl. 48 st. 1) -/
  newRulesForStaff : Bool
  /-- the provision of 9/13 in question is contrary to the preschool law -/
  contraryToLaw : Bool
  deriving DecidableEq, Repr

/-- Whether the assessment follows the rulebook 9/13 as an act in force. -/
structure Conduct where
  appliesOldRulebook : Bool
  deriving DecidableEq, Repr

def preschoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

/-- The rulebook of the Ministry of education, adopted under čl. 64 of the primary-school law and čl. 90 of the
secondary-school law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw
    act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu"
    gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article }

def PreschoolStaff (c : Case) : Prop := c.staff = .educator ∨ c.staff = .preschoolAssociate

/-- Law čl. 79 st. 2: "Postojeći podzakonski akti primjenjivat će se do donošenja novih, u dijelu koji nije u suprotnosti s ovim
zakonom." In force from 16. 8. 2017 (čl. 80). With čl. 48 st. 1: "Rad zaposlenika ocjenjuje se na osnovu Pravilnika o ocjenjivanju i
napredovanju odgajatelja i stručnih saradnika u predškolskim ustanovama te učitelja, nastavnika / profesora i stručnih saradnika u
osnovnim i srednjim školama, koji donosi Vlada Kantona". The existing bylaw on that matter is 9/13. -/
def keepExisting : Norm Case Conduct :=
  { source := preschoolLaw "čl. 79 st. 2"
    enacted := 20170816
    scope := fun c => PreschoolStaff c ∧ 20170816 ≤ c.day ∧ c.newRulesForStaff = false ∧ c.contraryToLaw = false
    deontic := .duty fun _ x => x.appliesOldRulebook = true }

/-- Rulebook čl. 40: "Stupanjem na snagu ovoga pravilnika prestaje važiti Pravilnik o ocjenjivanju („Službene novine
Srednjobosanskog kantona“, broj 9/13)." No part of 9/13 is kept. In force on the day of adoption, 10. 6. 2021 (čl. 41). -/
def endsOld : Norm Case Conduct :=
  { source := rulebook "čl. 40"
    enacted := 20210610
    scope := fun c => 20210610 ≤ c.day
    deontic := .duty fun _ x => x.appliesOldRulebook = false }

/-- An educator of a kindergarten to be assessed on 1. 9. 2021: no rulebook under čl. 48 st. 1 has been adopted, and the rules of 9/13
in question are not contrary to the law. -/
def witness : Case := { staff := .educator, day := 20210901, newRulesForStaff := false, contraryToLaw := false }

/-- **The conflict.** The law has the existing rulebook applied to the educator until a new one for them is adopted; the later
bylaw ends it with none in its place. -/
theorem conflict : GenuineConflict keepExisting endsOld :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl (by decide : 20210610 ≤ 20210901),
      fun _ ⟨h, h'⟩ => Bool.noConfusion (h.symm.trans h')⟩,
    unsettled_of_rank_ne (by simp [keepExisting, endsOld, preschoolLaw, rulebook]) id id⟩

/-- Control: once a new rulebook covers preschool staff (or if 7/21 is taken as one), čl. 79 st. 2 no longer keeps 9/13. -/
theorem no_collision_once_replaced {c : Case} (h : c.newRulesForStaff = true) : ¬ Collide keepExisting endsOld c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

/-- Control: for school staff the preschool law keeps nothing, and čl. 40 collides with nothing. -/
theorem no_collision_for_school_staff {c : Case} (h : c.staff = .schoolStaff) : ¬ Collide keepExisting endsOld c :=
  fun hc => hc.1.1.1.elim (fun e => Staff.noConfusion (h.symm.trans e)) fun e => Staff.noConfusion (h.symm.trans e)

end BihLaw.Findings.Bih1662CrossCheck
