import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0785: Board of a public primary school: members chosen from staff, founder, local community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3) vs Županija Zapadnohercegovačka fixes five members, one each for the Government, the founder and the parents and two for the teachers' council, with no member for the local community (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 93 st. 1, 3)

Formalized in MH-798. The cantonal act is read in 20/17 with 11/24 applied (corpus `meta.json`).

Okvirni zakon čl. 51 st. 1: 'Svaka škola ima školski odbor.' st. 3: 'Članovi školskog odbora biraju se iz reda osoblja
škole, osnivača škole, lokalne zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po principu
ravnopravne zastupljenosti predstavnika navedenih struktura.'

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 93 st. 1: 'Školski odbor osnovne škole ima pet članova.' st. 3: 'Sastav
školskog odbora je: a) jedan član – predstavnik Vlade b) jedan član – predstavnik osnivača c) dva člana – predstavnici
učiteljskog vijeća d) jedan član – predstavnik roditelja učenika škole.' st. 8: the board of a private school, two
members of which its founder appoints. čl. 15 st. 1: 'Osnovnu školu mogu osnovati Skupština Županije i općinska/gradska
vijeća …'.

Modelling choices.
* Situation: a primary school of the canton whose board is appointed, public or private, and its founder. Conduct: the
  board's composition, the number of members who represent each structure, and whether the Government's representative is
  a person from the local community where the school stands.
* 'po principu ravnopravne zastupljenosti' is read as MH-489 decided for these words (BIH-0259, 0260, 0296, 0297, 0343,
  0351): as near equal as the board's size allows, every group represented and none more than one member ahead. On the
  stricter equal-numbers reading each group needs a member too, so the collision stays (`no_local_member`).
* **The reading of 'iz reda … lokalne zajednice'** (`Reading`). On `representatives` the community needs a member who
  represents it: the paragraph itself speaks of 'predstavnika navedenih struktura'. On `drawnFrom` it is enough that a
  member comes from the community, whomever that member represents; then a Government representative who lives there
  fills the place and nothing collides (`no_conflict_drawnFrom`).
* Where a municipal or city council founded the school, the founder's representative is counted for the local community
  too. The framework does not say so; counting so only weakens its norm, and limits the finding to schools the
  canton's Assembly founded (`no_collision_municipal`).
* An additional structure, the Government, is not taken as forbidden by itself: the framework norm here only asks that
  its four groups be represented. čl. 51 st. 3 leaves 'procedura' to the laws, not the groups.
* čl. 93 st. 1 and st. 3 are one rule on the composition, cited as st. 3. čl. 93 st. 13 (national composition, equality of
  the sexes) does not give the local community a member.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0785

/-- Who founded the school. -/
inductive Founder where
  /-- 'Skupština Županije' (ŽZH čl. 15 st. 1). -/
  | cantonAssembly
  /-- 'općinska/gradska vijeća' (ŽZH čl. 15 st. 1). -/
  | municipalCouncil
  | privateFounder
  deriving Repr, DecidableEq

/-- A primary school of Županija Zapadnohercegovačka whose board is appointed. -/
structure School where
  founder : Founder
  deriving Repr

/-- The board's composition: the members who represent each structure. -/
structure Board where
  government : Nat
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  /-- A representative of the Government is a person from the local community. -/
  governmentMemberLocal : Bool
  deriving Repr

def Board.size (b : Board) : Nat := b.government + b.founder + b.staff + b.parents + b.community

/-- The two readings of 'biraju se iz reda … lokalne zajednice'. -/
inductive Reading where
  /-- A member represents the local community. -/
  | representatives
  /-- A member comes from the local community, whomever that member represents. -/
  | drawnFrom
  deriving Repr, DecidableEq

/-- The members who count for the local community: its own; a municipal founder's; on the `drawnFrom` reading also a
Government representative from the community. -/
def localMembers (r : Reading) (s : School) (b : Board) : Nat :=
  b.community + (if s.founder = .municipalCouncil then b.founder else 0) +
    (if r = .drawnFrom ∧ b.governmentMemberLocal = true then b.government else 0)

/-- Every group is represented and none is more than one member ahead of another (MH-489). -/
def balanced (xs : List Nat) : Prop := (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

instance (xs : List Nat) : Decidable (balanced xs) := by unfold balanced; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := article }

/-- Framework čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
roditelja … po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

Conditions encoded: every school (čl. 51 st. 1). Compliant: the four groups are represented in a balanced way. -/
def frameworkBoard (r : Reading) : Norm School Board :=
  { source := frameworkSource "čl. 51 st. 3"
    scope := fun _ => True
    deontic := .duty fun s b => balanced [b.staff, b.founder, localMembers r s b, b.parents] }

/-- ŽZH čl. 93 st. 3 with st. 1: 'Školski odbor osnovne škole ima pet članova.'; 'Sastav školskog odbora je: a) jedan
član – predstavnik Vlade b) jedan član – predstavnik osnivača c) dva člana – predstavnici učiteljskog vijeća d) jedan
član – predstavnik roditelja učenika škole.'

Conditions encoded: a public school (a private school's board: st. 8). Compliant: five members, in that composition. -/
def zzhBoard : Norm School Board :=
  { source := zzhSource "čl. 93 st. 3"
    scope := fun s => s.founder ≠ .privateFounder
    deontic := .duty fun _ b =>
      b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1 }

/-- Witness: a public primary school founded by the Skupština Županije Zapadnohercegovačke, whose board is appointed. -/
def witness : School := { founder := .cantonAssembly }

/-- On the `representatives` reading no board that meets the cantonal law has a member for the local community in a
school the canton's Assembly founded. So any reading of the principle that asks for one such member collides. -/
theorem no_local_member (b : Board)
    (h : b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1) :
    localMembers .representatives witness b = 0 := by
  obtain ⟨h5, hg, hf, hs, hp⟩ := h
  simp only [Board.size] at h5
  have hc : b.community = 0 := by omega
  simp [localMembers, witness, hc]

theorem collide : Collide (frameworkBoard .representatives) zzhBoard witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (by intro h; cases h), ?_⟩
  intro b ⟨h1, h2⟩
  have h0 := no_local_member b h2
  have h3 := h1.1 (localMembers .representatives witness b) (by simp)
  omega

/-- The witness in words: the board of a school the canton's Assembly founded is appointed. The cantonal law gives its
five seats to the Government, the founder, the teachers' council (two) and the parents. The framework law, on the
`representatives` reading, requires that the local community be represented too. No board honours both. Different legal
orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkBoard .representatives) zzhBoard :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `drawnFrom` reading there is no conflict in any situation: a Government representative from the local
community fills its place. -/
theorem no_conflict_drawnFrom : ¬ GenuineConflict (frameworkBoard .drawnFrom) zzhBoard := by
  intro ⟨s, ⟨_, ⟨hs, _⟩, hc⟩, _⟩
  obtain ⟨f⟩ := s
  refine hc ⟨1, 1, 2, 1, 0, true⟩ ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  cases f with
  | cantonAssembly => show balanced [2, 1, 1, 1]; decide
  | municipalCouncil => show balanced [2, 1, 2, 1]; decide
  | privateFounder => exact absurd rfl hs

/-- Control: in a school a municipal or city council founded, the founder's representative counts for the local
community, and the cantonal composition honours both. -/
theorem no_collision_municipal (r : Reading) :
    ¬ Collide (frameworkBoard r) zzhBoard { founder := .municipalCouncil } := by
  intro ⟨_, _, hc⟩
  refine hc ⟨1, 1, 2, 1, 0, false⟩ ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  cases r <;> (show balanced [2, 1, 1, 1]; decide)

/-- Control: the composition of čl. 93 st. 3 does not govern a private school's board (st. 8). -/
theorem no_collision_private (r : Reading) :
    ¬ Collide (frameworkBoard r) zzhBoard { founder := .privateFounder } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact h rfl

end BihLaw.Findings.Bih0785
