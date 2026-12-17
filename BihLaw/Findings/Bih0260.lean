import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0260: board of a public secondary school: USK Zakon o srednjem obrazovanju čl. 142 st. 1 (5 members) vs members chosen from four groups 'po principu ravnopravne zastupljenosti' (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3)

Formalized in MH-489.

Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25), čl. 142 st. 1:
'Školski odbor javne srednje škole broji pet članova i to: jedan predstavnik osnivača kojeg predlaže Vlada,
jedan predstavnik lokalne zajednice kojeg predlaže načelnik / gradonačelnik, jedan predstavnik roditelja i dva
predstavnika zaposlenika škole.'
Text: USK Zakon o srednjem obrazovanju 29/25 (original); st. 2: the board of a private school has the number of members its founding act fixes.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 51 st. 3:
'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i roditelja, u skladu
sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

**The reading decides it (MH-489).** Read as equal numbers, čl. 51 st. 3 needs the same number of members from each of
the four groups, so a multiple of four, never 5: the USK board collides with it (`collide_strict`). Read as
the corpus uses the words, as near equal as the board's size allows (every group represented, none more than one member
ahead of another), the USK board, one member from the founder, two from the staff, one from the parents and one from the local community, honours both (`compatible`, `no_genuine`). The second is the
framework law's reading: the state Izborni zakon BiH takes 'ravnopravna zastupljenost' as reached in a body of three
when one sex holds one seat (čl. 2.14 st. 1, čl. 2.19 st. 13) and at 40 % of a list (čl. 4.19 st. 3); state law
says 'paritetna zastupljenost' where it means equal numbers (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36
st. 2); the same words are required in bodies of five and of an odd number of members; and every legislature that
applied čl. 51 st. 3 (Brčko District, Republika Srpska, Unsko-sanski kanton) fixed a board whose size four groups cannot
share equally, with the most even split. The finding is rejected with `compatible`; whether the framework law binds
the canton need not be decided.

Modelling choices.
* Situation: a secondary school in Unsko-sanski kanton; `isPublic` is the condition of čl. 142 st. 1 ('javne srednje škole').
  The framework law governs every school.
* Conduct: the board's composition, as the number of members from each of the four groups (staff, founder, local
  community, parents), the same for both norms.
* The procedure of appointment (čl. 51 st. 3 'u skladu sa zakonom propisanom procedurom') is left to the
  canton and not modelled; the ethnic composition (čl. 51 st. 4) is not part of the claim.
* No exception; different legal orders, so no priority rule is needed for compatibility.
-/

namespace BihLaw.Findings.Bih0260

/-- A secondary school in Unsko-sanski kanton whose board is appointed. -/
structure School where
  /-- A public school ('javne srednje škole'). -/
  isPublic : Bool
  deriving Repr

/-- The board's composition: members from each of the four groups. -/
structure Board where
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  deriving Repr

/-- The two readings of 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura'. -/
inductive Reading where
  /-- The same number of members from each group. -/
  | equalNumbers
  /-- As near equal as the board's size allows: each group represented, none more than one member above another. -/
  | balanced
  deriving Repr, DecidableEq

/-- What čl. 51 st. 3 asks of a composition, on each reading. -/
def Reading.equalRep : Reading → Board → Prop
  | .equalNumbers, b => b.founder = b.staff ∧ b.staff = b.parents ∧ b.parents = b.community
  | .balanced, b =>
      let xs := [b.founder, b.staff, b.parents, b.community]
      (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

/-- čl. 142 st. 1: the board of a public school, one member from the founder, two from the staff, one from the parents and one from the local community; appointed by the Government of the Canton (čl. 142 st. 5).

Conditions encoded: a public school. Compliant: exactly that composition. -/
def entityBoard : Norm School Board :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law,
        act := "Zakon o srednjem obrazovanju",
        gazette := "Službeni glasnik Unsko-sanskog kantona 29/25",
        article := "čl. 142 st. 1" },
    scope := fun s => s.isPublic = true,
    deontic := .duty fun _ b =>
      b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1 ∧ b.community = 1 }

/-- Okvirni zakon čl. 51 st. 3: members are chosen from the staff, the founder, the local community and the parents 'po
principu ravnopravne zastupljenosti predstavnika navedenih struktura'.

Conditions encoded: every school (čl. 51 st. 1 'Svaka škola ima školski odbor'). Compliant: the composition meets the
principle on reading `r`. -/
def framework (r : Reading) : Norm School Board :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 18/03",
        article := "čl. 51 st. 3" },
    scope := fun _ => True,
    deontic := .duty fun _ b => r.equalRep b }

/-- Witness for the strict reading: the board of a public secondary school. -/
def witness : School := { isPublic := true }

/-- Read as equal numbers, čl. 51 st. 3 cannot be honoured by the USK composition, the only one čl. 142 st. 1 allows a public
school. This is the candidate's collision; it rests on the reading the framework law does not bear. -/
theorem collide_strict : Collide entityBoard (framework .equalNumbers) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro b ⟨⟨h1, h2, h3, h4⟩, h5, h6, h7⟩
  omega

/-- On the framework law's reading the USK composition meets čl. 51 st. 3: no collision in any situation. -/
theorem compatible (s : School) : ¬ Collide entityBoard (framework .balanced) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨1, 2, 1, 1⟩ ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  show (∀ x ∈ [1, 2, 1, 1], 1 ≤ x) ∧ ∀ x ∈ [1, 2, 1, 1], ∀ y ∈ [1, 2, 1, 1], x ≤ y + 1
  decide

/-- So, on the framework law's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (s : School) : ¬ GenuineConflictAt entityBoard (framework .balanced) s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0260
