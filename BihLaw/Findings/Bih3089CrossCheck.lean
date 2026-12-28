import BihLaw.Defeasible

/-!
# BIH-3089, cross-check (MH-2768)

The Administrative Commission of the Assembly of Srednjobosanski kanton adopted its decision on the flat payment and other
fees of the members on 21 January 2026 and gave it force from that day (čl. 4). It was published on 29 January 2026
(2/26). The Constitution of the canton lets no cantonal regulation enter into force before it is published in the canton's
gazette (čl. 34 st. 1).

Written from the text of the articles only, without the first formalization. **Corrected after the comparison** (only
this): the blind version (the first commit of MH-2768) took 'propis' as a plain fact, a general act of a body of the
canton, which the witness set to true. The Constitution does not define the word, so it is an open term here as in the
first module (`docs/method/formalizing.md`, "Open terms"), and `conflict` takes it as a hypothesis.

The question both norms answer is from which day the act is in force. The situation is a body that has to apply an act
of the canton's bodies, with the day the act was adopted and the day (if any) it came out in the canton's official
gazette; the conduct is the day from which the body treats the act as in force.
-/

namespace BihLaw.Findings.Bih3089CrossCheck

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

def actTitle : String := "Odluka o visini paušala i drugih naknada"

/-- Whether an act is one of the "Kantonalni propisi" of čl. 34 st. 1. For the decision: the Commission sets it under the
pay law (12/25 čl. 8 st. 2, čl. 17 st. 2); it fixes the rights of all members and of the outside members of commissions
(čl. 1 and 2) without naming anyone, ends the earlier acts on those rights (čl. 3) and orders its own publication in the
gazette (čl. 4). Against: a working body made it, and čl. 41 tač. c) has the Assembly adopt "zakon i ostale propise". -/
def regulation : OpenTerm Situation where
  term := "Kantonalni propisi"
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := "čl. 34 st. 1" }
  decidedBy := "the body or court that has to say whether the decision was in force before its publication, in the end the Constitutional Court of the Federation"
  why := "the Constitution does not define 'propis' and names 'zakon, drugi propis ili akt' side by side (čl. 38, 39)"

/-- Odluka o visini paušala i drugih naknada (Službene novine Srednjobosanskog kantona 2/26) čl. 4: "Ova Odluka slupa na snagu danom donošenja i objavit će se u
„Službenim novinama Srednjobosanskog kantona“." ('slupa' is printed for 'stupa'.)

Conditions: the act to be applied is this one; it speaks of no other act and has no exception. The clause fixes the
first day in force: the day of adoption, not an earlier or a later one. The gazette is named only as a place where the
act 'objavit će se' (will be published), not as a condition of its force. -/
def actClause : Duty Situation Conduct where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .bylaw
    act := actTitle
    gazette := "Službene novine Srednjobosanskog kantona 2/26"
    article := "čl. 4" }
  applies s := s.title = actTitle
  compliant s day := day = s.adopted

/-- Ustav Srednjobosanskog kantona čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali
ne prije nego što budu objavljeni u službenim novinama Kantona."

Condition: the act is a cantonal regulation (`regulation`, an open term). No article of the Constitution makes an exception (čl. 92 st. 3 concerns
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
  applies s := regulation.Holds s
  compliant s day := ∃ p, s.published = some p ∧ p ≤ day

def a : Norm Situation Conduct := actClause.toNorm
def b : Norm Situation Conduct := constitutionClause.toNorm

/-- The decision as it was adopted and printed: adopted by the Administrative Commission on 21 January 2026, published on 29 January 2026. -/
def witness : Situation :=
  { title := actTitle, issuer := .assemblyCommission, general := true, adopted := 20260121, published := some 20260129 }

/-- The witness: The decision as it was adopted and printed: adopted by the Administrative Commission on 21 January 2026, published on 29 January 2026. It falls under čl. 4 because it is this act, and under čl. 34 st. 1 if it is a
'propis' (the hypothesis `h`). čl. 4 has it in force on the day of adoption; čl. 34 st. 1 not before 29 January 2026.
No day is both. The ranks differ and neither text gives way to the other, so no rule reconciles them. -/
theorem conflict (h : Determined [regulation] witness) : GenuineConflict a b := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact Norm.applies_of_no_exceptions rfl (h regulation (by simp))
  · rintro day ⟨h, p, hp, hle⟩
    have h' : @Eq Nat day 20260121 := h
    have hp' : (20260129 : Nat) = p := Option.some.inj hp
    omega
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The Constitution's norm is the one to apply: the act is in force no earlier than its publication. -/
theorem constitution_prevails (h : regulation.Holds witness) : Prevails b a witness :=
  (superior_beats_posterior (a := b) (b := a) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl h)
    (Norm.applies_of_no_exceptions rfl (rfl : witness.title = actTitle))).2

/-- Control: an act that comes out on the day of its adoption (or before) can meet both norms, so the collision comes
from the late publication and not from the words 'danom donošenja' alone. -/
theorem no_collision_if_published_by_adoption {s : Situation} {p : Nat} (hp : s.published = some p)
    (hle : p ≤ s.adopted) : ¬ Collide a b s :=
  fun h => h.2.2 s.adopted ⟨rfl, p, hp, hle⟩

/-- Control: if the decision is no 'propis', čl. 34 st. 1 does not govern it and nothing collides. -/
theorem no_collision_if_not_regulation {s : Situation} (h : ¬ regulation.Holds s) : ¬ Collide a b s :=
  fun hc => h hc.2.1.1

/-- Control for the reading of 'propisi': were only acts of the Assembly and the Government themselves cantonal
regulations, čl. 34 st. 1 would not reach a decision of the Assembly's commission. -/
def constitutionNarrow : Norm Situation Conduct :=
  { b with scope := fun s => regulation.Holds s ∧ (s.issuer = .assembly ∨ s.issuer = .government) }

/-- On that narrower reading nothing collides in the case of this decision. The Constitution has no such limit. -/
theorem no_collision_on_narrow_reading {s : Situation} (h : s.issuer = .assemblyCommission) :
    ¬ Collide a constitutionNarrow s := by
  rintro ⟨_, ⟨⟨_, h' | h'⟩, _⟩, _⟩ <;> rw [h] at h' <;> cases h'

end BihLaw.Findings.Bih3089CrossCheck
