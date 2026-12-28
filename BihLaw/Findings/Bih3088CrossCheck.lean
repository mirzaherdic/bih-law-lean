import BihLaw.Defeasible

/-!
# BIH-3088, cross-check (MH-2768)

The Government of Srednjobosanski kanton adopted its decree on allowances and the supplement to pay on 19 January 2026 and
gave it force from that day (čl. 18). The decree was published on 29 January 2026 (2/26). The Constitution of the canton
lets no cantonal regulation enter into force before it is published in the canton's gazette (čl. 34 st. 1).

Written from the text of the articles only, without the first formalization.

The question both norms answer is from which day the act is in force. The situation is a body that has to apply an act
of the canton's bodies, with the day the act was adopted and the day (if any) it came out in the canton's official
gazette; the conduct is the day from which the body treats the act as in force.
-/

namespace BihLaw.Findings.Bih3088CrossCheck

/-- Whose act it is. -/
inductive Issuer where
  | assembly
  | government
  /-- A working body of the Assembly that a law authorises to decide (pay law 12/25 čl. 8 st. 2, čl. 17 st. 2). -/
  | assemblyCommission
  /-- A municipality, the Federation or anyone else who is not a body of the canton. -/
  | notCantonal
  deriving DecidableEq

/-- An act that has to be applied, and its dates (`YYYYMMDD`). -/
structure Situation where
  title : String
  issuer : Issuer
  /-- The act lays down rules for an open class of persons and cases, not a decision in one case. -/
  general : Bool
  adopted : Nat
  /-- The day of the issue of Službene novine Srednjobosanskog kantona that prints it; `none`: not printed there. -/
  published : Option Nat

/-- The day from which the body treats the act as in force. -/
abbrev Conduct := Nat

def actTitle : String := "Uredba o naknadama koje nemaju karakter plate i dodatku na platu"

/-- "Kantonalni propisi": acts of the canton's bodies that lay down general rules. The Constitution does not define the
word. The decree is one on any reading: the pay law it is issued under
(12/25) heads its čl. 39, 'utvrđuju se uredbom Vlade Kantona', with 'Propis o iznosu i načinu ostvarivanja prava na
naknade i dodatke na platu', and its čl. 40 st. 1 calls it 'propisom iz člana 39. ovog Zakona'. -/
def CantonalRegulation (s : Situation) : Prop := s.issuer ≠ .notCantonal ∧ s.general = true

/-- Uredba o naknadama koje nemaju karakter plate i dodatku na platu (Službene novine Srednjobosanskog kantona 2/26) čl. 18: "Ova Uredba stupa na snagu danom donošenja i objavit će se u
„Službenim novinama Srednjobosanskog kantona“."

Conditions: the act to be applied is this one; it speaks of no other act and has no exception. The clause fixes the
first day in force: the day of adoption, not an earlier or a later one. The gazette is named only as a place where the
act 'objavit će se' (will be published), not as a condition of its force. -/
def actClause : Duty Situation Conduct where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .bylaw
    act := actTitle
    gazette := "Službene novine Srednjobosanskog kantona 2/26"
    article := "čl. 18" }
  applies s := s.title = actTitle
  compliant s day := day = s.adopted

/-- Ustav Srednjobosanskog kantona čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali
ne prije nego što budu objavljeni u službenim novinama Kantona."

Condition: the act is a cantonal regulation. No article of the Constitution makes an exception (čl. 92 st. 3 concerns
only the Constitution itself; čl. 34 st. 2, "Kantonalni propisi mogu se objavljivati u "Službenim novinama Federacije"",
allows a further publication and does not replace the one st. 1 requires). 'Kao što je u njima utvrđeno' leaves the day
to the regulation only within the limit that follows it ('ali ne prije'), so it is no clause that gives way
(`yields`). An act not published in the canton's gazette is not in force on any day. -/
def constitutionClause : Duty Situation Conduct where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := "čl. 34 st. 1" }
  applies s := CantonalRegulation s
  compliant s day := ∃ p, s.published = some p ∧ p ≤ day

def a : Norm Situation Conduct := actClause.toNorm
def b : Norm Situation Conduct := constitutionClause.toNorm

/-- The decree as it was adopted and printed: adopted by the Government on 19 January 2026, published on 29 January 2026. -/
def witness : Situation :=
  { title := actTitle, issuer := .government, general := true, adopted := 20260119, published := some 20260129 }

/-- The witness: The decree as it was adopted and printed: adopted by the Government on 19 January 2026, published on 29 January 2026. It falls under čl. 18 because it is this act, and under čl. 34 st. 1 because it is a
general act of a body of the canton. čl. 18 has it in force on the day of adoption; čl. 34 st. 1 not before 29 January 2026.
No day is both. The ranks differ and neither text gives way to the other, so no rule reconciles them. -/
theorem conflict : GenuineConflict a b := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩
  · rintro day ⟨h, p, hp, hle⟩
    have h' : @Eq Nat day 20260119 := h
    have hp' : (20260129 : Nat) = p := Option.some.inj hp
    omega
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The Constitution's norm is the one to apply: the act is in force no earlier than its publication. -/
theorem constitution_prevails : Prevails b a witness :=
  (superior_beats_posterior (a := b) (b := a) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩)
    (Norm.applies_of_no_exceptions rfl (rfl : witness.title = actTitle))).2

/-- Control: an act that comes out on the day of its adoption (or before) can meet both norms, so the collision comes
from the late publication and not from the words 'danom donošenja' alone. -/
theorem no_collision_if_published_by_adoption {s : Situation} {p : Nat} (hp : s.published = some p)
    (hle : p ≤ s.adopted) : ¬ Collide a b s :=
  fun h => h.2.2 s.adopted ⟨rfl, p, hp, hle⟩

end BihLaw.Findings.Bih3088CrossCheck
