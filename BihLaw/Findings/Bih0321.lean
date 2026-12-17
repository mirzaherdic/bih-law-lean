import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0321: the governing board of a public university in Republika Srpska: at least one third of the members appointed by the founder (Okvirni zakon o visokom obrazovanju čl. 15 st. 1) vs 11 members of whom only three represent the founder and the senate appoints the other eight (RS Zakon o visokom obrazovanju čl. 50 st. 2, 4–6)

Formalized in MH-519.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 14 st. 1:
'Odgovornost za poslovanje licencirane javne visokoškolske ustanove nosi upravni odbor univerziteta ili visoke škole
(u daljnjem tekstu: upravni odbor).' čl. 15 st. 1: 'Upravni odbor ima između sedam i jedanaest članova od kojih
najmanje jednu trećinu imenuje osnivač, a ostale imenuje senat te visokoškolske ustanove u skladu sa statutom.'
Text: 59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 50 st. 2: 'Upravni odbor javnog
univerziteta ima 11 članova i čine ga četiri predstavnika akademskog osoblja, jedan predstavnik administrativnog
osoblja, jedan predstavnik studenata, dva predstavnika privrednika i tri predstavnika osnivača.' st. 4: academic and
administrative members 'bira i imenuje senat'; st. 5: 'Članove upravnog odbora koji su predstavnici osnivača za javne
visokoškolske ustanove imenuje Vlada, nakon sprovedenog javnog konkursa.'; st. 6: the student and business members
'imenuje senat'. čl. 34 st. 2: 'Osnivač javne visokoškolske ustanove je Narodna skupština Republike Srpske … u ime
Republike.' 107/24 changed none of these.

Modelling choices.
* Situation: a higher education institution in Republika Srpska whose governing board is being constituted:
  `licensed` and `isPublic` (framework čl. 14 st. 1, which defines the 'upravni odbor' čl. 15 speaks of) and
  `university` (RS čl. 50 st. 2: 'javnog univerziteta').
* Conduct: the board's composition: the number of members and the number appointed by the founder.
* Reading of 'imenuje osnivač' for RS: the founder is the Narodna skupština (čl. 34 st. 2), and the Government
  appoints the founder's representatives (čl. 50 st. 5); the senate appoints the other eight (st. 4, 6). Whether the
  Government's appointments count as the founder's or not, the founder appoints at most three of the 11 members (three
  if the Government acts for the founder, none otherwise). The RS norm says only that, so it holds under both readings.
* Framework čl. 15 st. 2 ('Senat univerziteta imenuje i razrješava članove upravnog odbora …') is read with st. 1, the
  special rule on the founder's share, not as giving the senate every seat.
* Binding force: framework čl. 63 st. 1 (RS laws on higher education to be harmonised with it). Whether the State could
  bind the entities in higher education at all is a constitutional question this module does not decide; no clause of
  either act orders the norms, so no reconciling priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0321

/-- A higher education institution in Republika Srpska whose governing board is being constituted. -/
structure Institution where
  /-- Licensed ('licencirane', framework čl. 14 st. 1). -/
  licensed : Bool
  /-- Public ('javne', framework čl. 14 st. 1; RS čl. 34 st. 1). -/
  isPublic : Bool
  /-- A university, not a college ('univerziteta', RS čl. 50 st. 2; 'visoke škole', st. 3). -/
  university : Bool
  deriving Repr

/-- The board's composition. -/
structure Composition where
  /-- The number of members. -/
  members : Nat
  /-- The number of members appointed by the founder. -/
  byFounder : Nat
  deriving Repr

/-- Framework čl. 15 st. 1 with čl. 14 st. 1: 'Upravni odbor ima između sedam i jedanaest članova od kojih najmanje
jednu trećinu imenuje osnivač'.

Conditions encoded: the board of a licensed public higher education institution. Compliant: seven to eleven members,
and the founder appoints at least one third of them (`3 · byFounder ≥ members`). -/
def framework : Norm Institution Composition :=
  ({ source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 59/07, 59/09",
        article := "čl. 15 st. 1" }
     applies := fun s => s.licensed = true ∧ s.isPublic = true
     compliant := fun _ c => 7 ≤ c.members ∧ c.members ≤ 11 ∧ c.members ≤ 3 * c.byFounder } :
    Duty Institution Composition).toNorm

/-- RS čl. 50 st. 2, 4–6: 'Upravni odbor javnog univerziteta ima 11 članova …, dva predstavnika privrednika i tri
predstavnika osnivača'; the founder's representatives appointed by the Government (st. 5), the eight others by the
senate (st. 4, 6).

Conditions encoded: the board of a public university. Compliant: 11 members, of whom the founder appoints at most
three (see the reading above). -/
def rsLaw : Norm Institution Composition :=
  ({ source :=
      { jurisdiction := .rs, rank := .law,
        act := "Zakon o visokom obrazovanju",
        gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
        article := "čl. 50 st. 2" }
     applies := fun s => s.isPublic = true ∧ s.university = true
     compliant := fun _ c => c.members = 11 ∧ c.byFounder ≤ 3 } :
    Duty Institution Composition).toNorm

/-- Witness: a licensed public university in Republika Srpska constituting its governing board. -/
def witness : Institution := { licensed := true, isPublic := true, university := true }

/-- In the witness both norms govern. The RS law fixes 11 members with at most three appointed by the founder; one
third of 11 needs at least four (`3 · 3 = 9 < 11`). No composition honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict framework rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨⟨_, _, h3⟩, h11, hf⟩ => by omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With 11 members, the framework is honoured only if the founder appoints at least four. -/
theorem framework_needs_four (c : Composition) (h : c.members = 11) (hc : c.members ≤ 3 * c.byFounder) :
    4 ≤ c.byFounder := by omega

end BihLaw.Findings.Bih0321
