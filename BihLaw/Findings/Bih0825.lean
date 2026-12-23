import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0825: Board of a public school founded by a religious community or church: members chosen from staff, founder, local community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3) vs Kanton Sarajevo fixes four members, one each for the founder, the Ministry, the parents and the staff, with no member for the local community (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 106 st. 6)

Formalized in MH-813. The cantonal act is read as published in 27/24 (no amendment, corpus `meta.json`).

Okvirni zakon čl. 51 st. 1: 'Svaka škola ima školski odbor.' st. 3: 'Članovi školskog odbora biraju se iz reda osoblja
škole, osnivača škole, lokalne zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po principu
ravnopravne zastupljenosti predstavnika navedenih struktura.'

KS čl. 106 st. 6: 'Izuzetno iz st. (2), (3) i (4) ovog člana školski odbor škole, srednjoškolskog i školskog centra kao
javne ustanove koju je osnovala vjerska zajednica odnosno crkva samostalno ili sa drugim pravnim ili fizičkim licem broji
četiri člana i to: jedan predstavnik osnivača - predsjednik, jedan predstavnik Ministarstva, jedan predstavnik roditelja
učenika škole i jedan predstavnik radnika škole.' st. 2 to 4: the ordinary public school's board has a member for the
municipality or the City instead. st. 8: the Government appoints the members. čl. 11 st. 2: a religious community may
found a school as a public institution. st. 3: 'pitanja, koja se odnosi na izbor i imenovanje organa upravljanja i
rukovođenja, …' of such schools 'uređuje se posebnim ugovorom koji zaključuju Vlada i vjerska zajednica ili crkva'. st. 4:
the act's other provisions apply to them too, 'osim u dijelovima utvrđenim u stavu (3) ovog člana'.

Modelling choices.
* Situation: a public school of the Canton whose board is appointed, and who founded it. Conduct: the board's composition,
  and whether the Ministry's representative is a person from the local community where the school stands.
* 'po principu ravnopravne zastupljenosti' is read as MH-489 decided for these words (BIH-0259 and five others): as near
  equal as the board's size allows, every group represented and none more than one member ahead. On the stricter
  equal-numbers reading each group needs a member too, so the collision stays (`no_local_member`).
* **The reading of 'iz reda … lokalne zajednice'** (`Reading`, as in BIH-0785). On `representatives` the community needs a
  member who represents it: the paragraph speaks of 'predstavnika navedenih struktura'. On `drawnFrom` it is enough that a
  member comes from the community, whomever that member represents; then a Ministry representative who lives there fills
  the place and nothing collides (`no_conflict_drawnFrom`).
* **The contract of čl. 11 st. 3** is an `Exception` of čl. 106 st. 6: where it regulates the board's composition, st. 6
  gives way (st. 4). No such contract is in corpus. Čl. 11 st. 3 speaks of 'izbor i imenovanje', not of composition, and
  if every such school's composition were left to the contract, čl. 106 st. 6, written for these schools alone, would
  govern nothing. The witness is a school whose contract does not regulate the composition.
* Where a municipality or the City co-founded the school ('sa drugim pravnim … licem'), the founder's representative is
  counted for the local community too. This only weakens the framework norm (`no_collision_municipal_cofounder`).
* Framework čl. 31 st. 1 counts religious schools among the private ones; čl. 51 st. 1 covers 'Svaka škola', so the
  classification does not matter. An additional structure, the Ministry, is not taken as forbidden by itself.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0825

/-- Who founded the public school. -/
inductive Founder where
  /-- 'vjerska zajednica odnosno crkva samostalno', or with a partner that is no unit of local self-government. -/
  | religious
  /-- A religious community or church together with the municipality or the City. -/
  | religiousWithMunicipality
  /-- 'Skupština' (KS čl. 11 st. 2): the ordinary public school, čl. 106 st. 2 to 4. -/
  | cantonAssembly
  deriving Repr, DecidableEq

/-- A public school of Kanton Sarajevo whose board is appointed. -/
structure School where
  founder : Founder
  /-- The contract of KS čl. 11 st. 3 regulates the composition of the board. -/
  contractSetsComposition : Bool
  deriving Repr

/-- The board's composition: the members who represent each structure. -/
structure Board where
  ministry : Nat
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  /-- The Ministry's representative is a person from the local community. -/
  ministryMemberLocal : Bool
  deriving Repr

def Board.size (b : Board) : Nat := b.ministry + b.founder + b.staff + b.parents + b.community

/-- The two readings of 'biraju se iz reda … lokalne zajednice'. -/
inductive Reading where
  /-- A member represents the local community. -/
  | representatives
  /-- A member comes from the local community, whomever that member represents. -/
  | drawnFrom
  deriving Repr, DecidableEq

/-- The members who count for the local community: its own; a municipal co-founder's; on the `drawnFrom` reading also a
Ministry representative from the community. -/
def localMembers (r : Reading) (s : School) (b : Board) : Nat :=
  b.community + (if s.founder = .religiousWithMunicipality then b.founder else 0) +
    (if r = .drawnFrom ∧ b.ministryMemberLocal = true then b.ministry else 0)

/-- Every group is represented and none is more than one member ahead of another (MH-489). -/
def balanced (xs : List Nat) : Prop := (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

instance (xs : List Nat) : Decidable (balanced xs) := by unfold balanced; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- Framework čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
roditelja … po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

Conditions encoded: every school (čl. 51 st. 1). Compliant: the four groups are represented in a balanced way. -/
def frameworkBoard (r : Reading) : Norm School Board :=
  { source := frameworkSource "čl. 51 st. 3"
    scope := fun _ => True
    deontic := .duty fun s b => balanced [b.staff, b.founder, localMembers r s b, b.parents] }

/-- KS čl. 11 st. 4 with st. 3: the act's other provisions apply to these schools 'osim u dijelovima utvrđenim u stavu
(3) ovog člana', which the contract regulates. -/
def contract : Exception School :=
  { source := ksSource "čl. 11 st. 4"
    holds := fun s => s.contractSetsComposition = true }

/-- KS čl. 106 st. 6: '… broji četiri člana i to: jedan predstavnik osnivača - predsjednik, jedan predstavnik
Ministarstva, jedan predstavnik roditelja učenika škole i jedan predstavnik radnika škole.'

Conditions encoded: a public school founded by a religious community or church, alone or with another person. Exception:
the contract. Compliant: four members, in that composition. -/
def ksBoard : Norm School Board :=
  { source := ksSource "čl. 106 st. 6"
    scope := fun s => s.founder ≠ .cantonAssembly
    exceptions := [contract]
    deontic := .duty fun _ b =>
      b.size = 4 ∧ b.founder = 1 ∧ b.ministry = 1 ∧ b.parents = 1 ∧ b.staff = 1 }

/-- Witness: a public secondary religious school (KS čl. 22 st. 2 tač. d) founded by a religious community alone, whose
contract with the Government does not regulate the composition of the board. -/
def witness : School := { founder := .religious, contractSetsComposition := false }

/-- On the `representatives` reading no board that meets the cantonal law has a member for the local community in the
witness school. So any reading of the principle that asks for one such member collides. -/
theorem no_local_member (b : Board)
    (h : b.size = 4 ∧ b.founder = 1 ∧ b.ministry = 1 ∧ b.parents = 1 ∧ b.staff = 1) :
    localMembers .representatives witness b = 0 := by
  obtain ⟨h4, hf, hm, hp, hs⟩ := h
  simp only [Board.size] at h4
  have hc : b.community = 0 := by omega
  simp [localMembers, witness, hc]

theorem ks_applies : ksBoard.applies witness := by
  refine ⟨(by intro h; cases h), ?_⟩
  intro e he
  simp only [ksBoard, List.mem_singleton] at he
  subst he
  simp [contract, witness]

theorem collide : Collide (frameworkBoard .representatives) ksBoard witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, ks_applies, ?_⟩
  intro b ⟨h1, h2⟩
  have h0 := no_local_member b h2
  have h3 := h1.1 (localMembers .representatives witness b) (by simp)
  omega

/-- The witness in words: the Government appoints the board of a public school a religious community founded. The cantonal
law gives its four seats to the founder, the Ministry, the parents and the staff. The framework law, on the
`representatives` reading, requires that the local community be represented too. No board honours both. Different legal
orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkBoard .representatives) ksBoard :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `drawnFrom` reading there is no conflict in any situation: a Ministry representative from the local community
fills its place. -/
theorem no_conflict_drawnFrom : ¬ GenuineConflict (frameworkBoard .drawnFrom) ksBoard := by
  intro ⟨s, ⟨_, ⟨hs, _⟩, hc⟩, _⟩
  obtain ⟨f, k⟩ := s
  refine hc ⟨1, 1, 1, 1, 0, true⟩ ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  cases f with
  | religious => show balanced [1, 1, 1, 1]; decide
  | religiousWithMunicipality => show balanced [1, 1, 2, 1]; decide
  | cantonAssembly => exact absurd rfl hs

/-- Control: where the contract regulates the composition, čl. 106 st. 6 is defeated. -/
theorem no_collision_contract (r : Reading) (s : School) (h : s.contractSetsComposition = true) :
    ¬ Collide (frameworkBoard r) ksBoard s :=
  not_collide_of_defeated_right ⟨contract, List.mem_singleton.mpr rfl, h⟩

/-- Control: with a municipal co-founder the founders' representative counts for the local community. -/
theorem no_collision_municipal_cofounder (r : Reading) (k : Bool) :
    ¬ Collide (frameworkBoard r) ksBoard ⟨.religiousWithMunicipality, k⟩ := by
  intro ⟨_, _, hc⟩
  refine hc ⟨1, 1, 1, 1, 0, false⟩ ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  cases r <;> (show balanced [1, 1, 1, 1]; decide)

/-- Control: čl. 106 st. 6 does not govern the ordinary public school, whose board has a member for the municipality or
the City (st. 2 to 4). -/
theorem no_collision_ordinary (r : Reading) (k : Bool) :
    ¬ Collide (frameworkBoard r) ksBoard ⟨.cantonAssembly, k⟩ := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact h rfl

end BihLaw.Findings.Bih0825
