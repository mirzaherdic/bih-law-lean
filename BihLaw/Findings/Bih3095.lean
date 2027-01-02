import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3095: the fee for sittings of a professional member of the Kolegij of the Srednjobosanski kanton Assembly: due (decision 2/26 čl. 2) vs due only to external members of commissions and non-professional deputies (pay law 12/25 čl. 17 st. 1)

Formalized in MH-2132.

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25):
* čl. 17 st. 1: 'Pravo na naknadu za prisutnost sjednici Skupštine Kantona, sjednici kluba zastupnika, odnosno sjednici kluba naroda te za učestvovanje u radu komisija i Kolegija Skupštine Srednjobosanskog kantona
  imaju vanjski članovi komisija i zastupnici koji nisu profesionalci u Skupštini Kantona.'
* čl. 17 st. 2: 'Iznos naknade na osnovu stava (1) ovog člana utvrđuje Administrativna komisija.'
* čl. 41 st. 2: 'Pravo na ostale naknade koje nisu utvrđene ovim Zakonom ostvaruju se na način i pod uslovima kako su propisane za određenu oblast.'

Odluka o visini paušala i drugih naknada (Službene novine Srednjobosanskog kantona 2/26), of the Assembly's Administrative Commission:
* čl. 2: 'Zastupnici koji nisu profesionalci u Skupštini Kantona te članovi Kolegija Skupštine Srednjobosanskog kantona … i vanjski članovi komisija u Skupštini Kantona imaju pravo na druge novčane naknade, i to: …'

Poslovnik Skupštine Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 3/04, 6/13, 16/20):
* čl. 15: the Kolegij is made up of 'a) predsjedavajući Skupštine i zamjenici predsjedavajućeg Skupštine b) predsjednici klubova zastupnika političkih stranaka zastupljenih u Skupštini c) sekretar Skupštine'.

Modelling choices.
* Situation: a person who has attended a sitting for which both texts give the fee (of the Assembly, a club, a commission or the Kolegij). Conduct: whether the Assembly's service pays the fee.
* The decision's 'imaju pravo' is taken as a permission to pay, the weaker sense; read as a duty to pay it collides too (`conflict_if_duty`).
* **The law's list is read as closed**: it names who has the right, st. 2 leaves the Commission the amount only, and no other ground of this fee was found in the law. An inference: the law does not say 'samo'. If it only
  grants and forbids nothing, nothing collides (`no_collision_if_list_open`).
* **Main objection**: the decision read with the law, so that a member of the Kolegij has the fee only as a non-professional deputy or an external member (`no_collision_if_read_with_law`). Against it: then the words on the
  Kolegij add nothing, and the secretary, a member by čl. 15 and a civil servant by the pay law (čl. 20), never has it.
-/

namespace BihLaw.Findings.Bih3095

open BihLaw

/-- A person who has attended a sitting of the Assembly, a club, a commission or the Kolegij. -/
structure Attendee where
  /-- 'zastupnik' -/
  deputy : Bool
  /-- 'profesionalac u Skupštini Kantona': holds the office professionally, for pay (pay law čl. 7 st. 1, 3) -/
  professional : Bool
  /-- 'vanjski član komisije' -/
  externalMember : Bool
  /-- 'član Kolegija Skupštine' (rules of procedure čl. 15) -/
  kolegij : Bool
  deriving Repr

/-- Conduct: the service pays the fee for the sitting (`true`) or not. -/
abbrev Paid := Bool

/-- Whom the law names: 'vanjski članovi komisija i zastupnici koji nisu profesionalci u Skupštini Kantona'. -/
def NamedByLaw (p : Attendee) : Prop := p.externalMember = true ∨ (p.deputy = true ∧ p.professional = false)

/-- Decision čl. 2 (quoted above): non-professional deputies, members of the Kolegij and external members of commissions. -/
def decision : Norm Attendee Paid :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Odluka o visini paušala i drugih naknada",
                gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 2" }
    enacted := 20260121
    scope := fun p => NamedByLaw p ∨ p.kolegij = true
    deontic := .permission fun _ c => c = true }

/-- Law čl. 17 st. 1 (quoted above), the list read as closed: whoever it does not name gets no fee for the sitting. -/
def law : Norm Attendee Paid :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 12/25", article := "čl. 17 st. 1" }
    enacted := 20251204
    scope := fun p => ¬ NamedByLaw p
    deontic := .duty fun _ c => c = false }

/-- Every member of the Kolegij whom the law does not name is a case of the collision. -/
theorem collide_of_rule (p : Attendee) (hk : p.kolegij = true) (hn : ¬ NamedByLaw p) : Collide decision law p :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr hk), Norm.applies_of_no_exceptions rfl hn, true, rfl, fun h => by cases (show true = false from h)⟩

/-- A deputy chair of the Assembly who holds the office professionally, for pay, attends a sitting of the Assembly. -/
def witness : Attendee := { deputy := true, professional := true, externalMember := false, kolegij := true }

theorem witness_not_named : ¬ NamedByLaw witness := by
  rintro (h | ⟨_, h⟩) <;> cases h

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The deputy chair is a member of the Kolegij (rules of procedure čl. 15 a), so the decision gives the fee; as a professional deputy and no external member they are not among those the law names. The decision stands
below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl witness_not_named, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl witness_not_named
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## The secretary of the Assembly -/

/-- The secretary: a member of the Kolegij (rules of procedure čl. 15 c) who is no deputy and no external member. -/
def secretary : Attendee := { deputy := false, professional := false, externalMember := false, kolegij := true }

theorem secretary_not_named : ¬ NamedByLaw secretary := by
  rintro (h | ⟨h, _⟩) <;> cases h

theorem conflict_secretary : GenuineConflictAt decision law secretary :=
  ⟨collide_of_rule secretary rfl secretary_not_named, unsettled⟩

/-- The decision with only the professional deputies left out of the members of the Kolegij: it still gives the fee to the secretary. -/
def decisionWithoutProfessionals : Norm Attendee Paid :=
  { decision with scope := fun p => NamedByLaw p ∨ (p.kolegij = true ∧ ¬ (p.deputy = true ∧ p.professional = true)) }

theorem conflict_secretary_if_professionals_left_out : GenuineConflict decisionWithoutProfessionals law :=
  ⟨secretary, ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, fun h => by cases h.1⟩), Norm.applies_of_no_exceptions rfl secretary_not_named,
      true, rfl, fun h => by cases (show true = false from h)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 41 st. 2 read as leaving room for a fee of those who are no deputies (the secretary): the professional deputy chair still collides. -/
def lawOtherFees : Norm Attendee Paid :=
  { law with exceptions := [{ source := { law.source with article := "čl. 41 st. 2" }, holds := fun p => p.deputy = false }] }

theorem conflict_if_other_fees : GenuineConflict decision lawOtherFees :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl),
      ⟨witness_not_named, fun e he h => by rw [List.mem_singleton.1 he] at h; cases (show true = false from h)⟩,
      true, rfl, fun h => by cases (show true = false from h)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- For a member of the Kolegij whom the law names (the head of a club who is no professional) nothing collides. -/
theorem no_collision_if_named (p : Attendee) (h : NamedByLaw p) : ¬ Collide decision law p :=
  fun hc => hc.2.1.1 h

/-- The decision read as a duty to pay. -/
def decisionDuty : Norm Attendee Paid :=
  { decision with deontic := .duty fun _ c => c = true }

theorem conflict_if_duty : GenuineConflict decisionDuty law :=
  ⟨witness, ⟨(collide_of_rule witness rfl witness_not_named).1, (collide_of_rule witness rfl witness_not_named).2.1,
      fun c ⟨(h1 : c = true), (h2 : c = false)⟩ => by rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The main objection: the decision read with the law, a member of the Kolegij having the fee only as one of those the law names. -/
def decisionReadWithLaw : Norm Attendee Paid :=
  { decision with scope := NamedByLaw }

theorem no_collision_if_read_with_law (p : Attendee) : ¬ Collide decisionReadWithLaw law p :=
  fun h => h.2.1.1 h.1.1

/-- The reading not taken: the law only grants the fee to those it names, and says nothing of others. -/
def lawOpen : Norm Attendee Paid :=
  { law with scope := NamedByLaw, deontic := .duty fun _ c => c = true }

theorem no_collision_if_list_open (p : Attendee) : ¬ Collide decision lawOpen p := by
  rintro ⟨_, _, c, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih3095
