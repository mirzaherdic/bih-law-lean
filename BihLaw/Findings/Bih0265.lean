import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0265: fine on a preschool institution that obstructs supervision: 1.000–7.000 KM as a graver offence (čl. 87 st. 1 tač. v) vs 1.000–4.000 KM as a lighter one (čl. 88 st. 1 tač. c), settled by *lex specialis*

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26, the original text, not
amended; `corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju`). Formalized in MH-622.

The provisions.
* Čl. 87 st. 1 (heading 'Kazne za teže prekršaje predškolske ustanove'): "Novčanom kaznom u iznosu od 1.000,00 KM do
  7.000,00 KM kaznit će se za prekršaj predškolska ustanova ako: … v) ne omogući vršenje nadzora, u skladu sa članom
  37., 38., 39. i 40. ovog Zakona"; st. 2: the responsible person 1.000,00 to 5.000,00 KM.
* Čl. 88 st. 1 (heading 'Kazne za lakše prekršaje predškolske ustanove'): "Novčanom kaznom od 1.000,00 do 4.000,00 KM
  kaznit će se za prekršaj predškolska ustanova, ako: … c) onemogući nesmetano i potpuno obavljanje nadzora u skladu
  sa članom 37. ovog Zakona"; st. 2: the responsible person 500,00 to 1.000,00 KM.
* Čl. 37 st. 2: "Nadzor iz stava (1) ovog člana podrazumijeva: a) nadzor nad zakonitošću rada predškolskih ustanova,
  b) inspekcijski nadzor, c) stručni nadzor." Čl. 38, 39 and 40 regulate each of these three (the Ministry's
  supervision of legality, the inspectors' supervision, the Pedagogical Institute's professional supervision).

**The scopes.** Both points speak of the same supervision: čl. 37 st. 2 names the three kinds, and čl. 38 to 40
regulate the same three; citing čl. 37 alone or čl. 37 to 40 does not change which supervision is meant. They differ in
the conduct. 'Ne omogući vršenje nadzora' (tač. v) is not enabling the supervision to be carried out at all.
'Onemogući nesmetano i potpuno obavljanje nadzora' (tač. c) is making it impossible for the supervision to be carried
out unhindered and completely. A supervision that is not enabled at all is not carried out unhindered and completely,
so every case of tač. v is a case of tač. c; a supervision that is carried out but hindered or left incomplete (records
withheld, a part of the premises closed) is a case of tač. c only. Tač. v is strictly narrower (`more_specific`), and
the headings agree: the total refusal is the graver offence, the hindrance the lighter one.

**The collision and its settlement.** In a total refusal both points govern: tač. v allows a fine of 5.000 KM, which
tač. c's ceiling forbids (`collide`, the BIH-0096 shape: the graver range as a permission, the lighter as a duty).
One act, one rank, tač. v strictly narrower, no clause on priority: *lex specialis* settles the case for tač. v
(`settled`), and the collision is no genuine conflict (`not_genuine`). The responsible person's ranges (čl. 87 st. 2
and čl. 88 st. 2) follow the same points ('Za prekršaje iz stava (1) ovog člana'), so the same scopes and the same
settlement hold for them; they are not modelled separately.

Modelling choices.
* Situation: a preschool institution under one supervision of čl. 37 st. 2; whether the institution enabled the
  supervision to be carried out at all, and whether it was carried out unhindered and completely. The situation type
  carries the fact that a supervision not enabled is not carried out unhindered and completely (a restriction of the
  situations, so of both norms alike).
* Conduct: the fine on the institution, in whole KM.
-/

namespace BihLaw.Findings.Bih0265

/-- The kinds of supervision of čl. 37 st. 2. -/
inductive Supervision where
  /-- 'nadzor nad zakonitošću rada' (čl. 37 st. 2 tač. a, čl. 38) -/
  | legality
  /-- 'inspekcijski nadzor' (tač. b, čl. 39) -/
  | inspection
  /-- 'stručni nadzor' (tač. c, čl. 40) -/
  | professional
  deriving DecidableEq, Repr

/-- A preschool institution and one supervision of it. -/
structure Case where
  /-- the offender is a preschool institution -/
  preschoolInstitution : Bool
  /-- the supervision concerned -/
  supervision : Supervision
  /-- the institution enabled the supervision to be carried out -/
  enabled : Bool
  /-- the supervision was carried out unhindered and completely -/
  unhinderedComplete : Bool
  /-- a supervision the institution did not enable was not carried out unhindered and completely -/
  consistent : enabled = false → unhinderedComplete = false

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- Čl. 87 st. 1 tač. v: "Novčanom kaznom u iznosu od 1.000,00 KM do 7.000,00 KM kaznit će se za prekršaj predškolska
ustanova ako: … v) ne omogući vršenje nadzora, u skladu sa članom 37., 38., 39. i 40. ovog Zakona"

Conditions encoded: a preschool institution; any supervision of čl. 37 to 40; the institution did not enable it to be
carried out. Allowed: a fine from 1.000 to 7.000 KM. -/
def graver : Norm Case Nat :=
  { source := src "čl. 87 st. 1 tač. v"
    scope := fun s => s.preschoolInstitution = true ∧ s.enabled = false
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 7000 }

/-- Čl. 88 st. 1 tač. c: "Novčanom kaznom od 1.000,00 do 4.000,00 KM kaznit će se za prekršaj predškolska ustanova,
ako: … c) onemogući nesmetano i potpuno obavljanje nadzora u skladu sa članom 37. ovog Zakona"

Conditions encoded: a preschool institution; any supervision of čl. 37 (st. 2: all three kinds); the supervision was
not carried out unhindered and completely. Compliant: a fine from 1.000 to 4.000 KM. -/
def lighter : Norm Case Nat :=
  { source := src "čl. 88 st. 1 tač. c"
    scope := fun s => s.preschoolInstitution = true ∧ s.unhinderedComplete = false
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 4000 }

/-- Witness of the collision: a kindergarten refuses the education inspector entry and access to its records. -/
def refusal : Case :=
  { preschoolInstitution := true, supervision := .inspection, enabled := false, unhinderedComplete := false,
    consistent := fun _ => rfl }

/-- A case of tač. c only: the inspection is carried out, but the records are withheld. -/
def hindrance : Case :=
  { preschoolInstitution := true, supervision := .inspection, enabled := true, unhinderedComplete := false,
    consistent := fun h => Bool.noConfusion h }

/-- In a total refusal both points govern, and a fine of 5.000 KM is allowed by tač. v and above tač. c's ceiling. -/
theorem collide : Collide graver lighter refusal :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    5000, ⟨by decide, by decide⟩, fun ⟨_, h⟩ => absurd h (by decide)⟩

/-- Tač. v is strictly narrower than tač. c. -/
theorem more_specific : MoreSpecific graver lighter :=
  ⟨fun t ⟨hp, he⟩ => ⟨hp, t.consistent he⟩,
   ⟨hindrance, ⟨rfl, rfl⟩, fun ⟨_, h⟩ => Bool.noConfusion h⟩⟩

/-- *Lex specialis* within one act settles the collision for tač. v. -/
theorem settled : Settled graver lighter :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: no genuine conflict in any case. -/
theorem not_genuine : ¬ GenuineConflict graver lighter :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

end BihLaw.Findings.Bih0265
