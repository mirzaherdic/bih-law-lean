import BihLaw.Findings.Bih3756

/-!
# BIH-3777 (rejected): strikers may not gather outside the workplace (RS Zakon o štrajku čl. 5 st. 2) vs freedom of assembly (Ustav Republike Srpske čl. 30)

Formalized in MH-2479.

**The strike law** (111/08, 23/20), čl. 5: st. 1 the decision to strike names among other things 'mjesto održavanja štrajka'; st. 2 'Ako se štrajk ispoljava okupljanjem radnika, mjesto okupljanja učesnika u štrajku ne može biti van radne sredine
poslodavca.' No fine follows from a breach (čl. 23, 24 list other articles). What follows is čl. 16 st. 6: participants in a strike not organised under the law lose the protection of čl. 16 st. 1, 3 and 5.

**The Constitution**: čl. 30 st. 1 'Građani imaju pravo na mirno okupljanje i javni protest.' St. 2 'Sloboda okupljanja može se zakonom ograničiti samo radi zaštite bezbjednosti ljudi i imovine.' Čl. 42 'Zaposleni imaju pravo na štrajk, pod uslovima
utvrđenim zakonom.'

**The assembly law** (118/08): čl. 8 st. 1 a peaceful assembly and public protest is 'svako organizovano okupljanje građana koje se održava radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa'; čl. 3 where; čl. 9 with a notice;
čl. 5 'Samo ovim zakonom mogu se propisati ograničenja prava na javno okupljanje …'; čl. 11 names gatherings of trade unions among those it covers. It has no rule against strikers. It entered into force on 24 December 2008, the strike law on
6 December 2008, and 23/20 left čl. 5 st. 2 as it was.

**What čl. 5 st. 2 does** (`Reading`):
* `.condition`, taken here: it says which strike is one under the law. It stands in the article on the strike decision, speaks of the strike ('ako se štrajk ispoljava'), is one of the 'uslovi utvrđeni zakonom' of čl. 42, and its only consequence is the
  loss of the strike's protection. Workers who gather in the square use their right under čl. 30 and the assembly law; that gathering is not part of a protected strike. Čl. 30 gives no such protection. Nothing collides (`not_genuine`).
* `.ban`: it forbids the gathering itself. Then
  - in a public place, with notice, the later assembly law allows what the strike law forbids and prevails, since the conditions cross (`assembly_law_prevails`): so the case of the claim, the public square, is settled between the two laws;
  - elsewhere, as on private land, the ban would collide with čl. 30 (`conflict_if_ban`, the control).

This is an inference from the acts' structure, no clause.
-/

namespace BihLaw.Findings.Bih3777

open Bih3756 (ustavSource unsettled)

structure Gathering where
  /-- a strike shows itself in this gathering of workers -/
  ofStrikers : Bool
  /-- outside the employer's working environment -/
  outsideWorkplace : Bool
  peaceful : Bool
  /-- a danger to the safety of people or property -/
  danger : Bool
  /-- in a place suitable for public gatherings (assembly law čl. 3, 12), with the notice of čl. 9 -/
  publicWithNotice : Bool
  deriving Repr

structure Conduct where
  gather : Bool
  /-- the gathering is held as part of a strike protected by the strike law -/
  asProtectedStrike : Bool
  deriving Repr

inductive Reading where
  | condition
  | ban
  deriving Repr, DecidableEq

def strikeSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o štrajku", gazette := "Službeni glasnik Republike Srpske 111/08, 23/20", article := "čl. 5 st. 2" }

def assemblySource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju", gazette := "Službeni glasnik Republike Srpske 118/08", article := "čl. 8 st. 1, čl. 3, čl. 5, čl. 9" }

/-- Strike law čl. 5 st. 2 (quoted above). Compliant: on `.ban` no gathering; on `.condition` no gathering as part of a protected strike. -/
def strikePlace (r : Reading) : Norm Gathering Conduct :=
  { source := strikeSource
    enacted := 20081206
    scope := fun s => s.ofStrikers = true ∧ s.outsideWorkplace = true
    deontic := .duty fun _ c => c.gather = true → r = .condition ∧ c.asProtectedStrike = false }

/-- Constitution čl. 30 (quoted above): a peaceful gathering without danger to people or property. Allowed: to gather; the article gives no protection as a strike. -/
def assemblyRight : Norm Gathering Conduct :=
  { source := ustavSource "čl. 30"
    scope := fun s => s.peaceful = true ∧ s.danger = false
    deontic := .permission fun _ c => c.gather = true ∧ c.asProtectedStrike = false }

/-- Assembly law čl. 8 st. 1 with čl. 3 and 9 (quoted above). Allowed: the same. -/
def assemblyLaw : Norm Gathering Conduct :=
  { source := assemblySource
    enacted := 20081224
    scope := fun s => s.peaceful = true ∧ s.danger = false ∧ s.publicWithNotice = true
    deontic := .permission fun _ c => c.gather = true ∧ c.asProtectedStrike = false }

/-- Čl. 5 st. 2 as a condition of a protected strike collides with the freedom of assembly nowhere. -/
theorem not_genuine : ¬ GenuineConflict (strikePlace .condition) assemblyRight := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  exact hn fun _ => ⟨rfl, hc.2⟩

/-- Even as a ban, čl. 5 st. 2 gives way to the later assembly law, whose conditions cross with it (strikers may gather on private land; others may gather in a square). -/
theorem assembly_law_prevails : Settled assemblyLaw (strikePlace .ban) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Bool.noConfusion (h.2.2.1 ⟨true, true, true, false, false⟩ ⟨rfl, rfl⟩).2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The control, the reading not taken: if čl. 5 st. 2 forbids the gathering itself, strikers who meet peacefully on a colleague's private land collide with čl. 30, and no rule reconciles the two. -/
theorem conflict_if_ban : GenuineConflict (strikePlace .ban) assemblyRight :=
  ⟨⟨true, true, true, false, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, ⟨rfl, rfl⟩,
    fun h => Reading.noConfusion (h rfl).1⟩, unsettled rfl rfl id id⟩

end BihLaw.Findings.Bih3777
