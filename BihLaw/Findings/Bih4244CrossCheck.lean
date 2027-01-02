import BihLaw.Defeasible

/-!
# BIH-4244, cross-check (MH-3945)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`). Changed after the comparison
with the first module: 'zloupotreba' was a plain `Bool` here and is now an open term, as there; `conflict_whoever_bans` is new.

House rules of the prison in Zenica, čl. 67 st. 12: misuse of the telephone is sanctioned by a ban on using it for a time
the educator sets. FBiH law on the execution of criminal sanctions, čl. 96 st. 1, 2 and 97 st. 1: the disciplinary
penalties are four, and a commission imposes them.
-/

namespace BihLaw.Findings.Bih4244CrossCheck

/-- Law čl. 93 st. 3: 'Disciplinski prekršaji mogu biti teški i laki.' -/
inductive Grade where
  | light
  | severe
  deriving DecidableEq

/-- A breach by an adult serving a prison sentence in the prison in Zenica. (Juvenile prison has its own law first, house
rules čl. 194, 195, and is left out of the situation type for both norms.) -/
structure Breach where
  /-- Conduct against the law, the house rules or an order (law čl. 93 st. 1). -/
  againstRules : Bool
  /-- Severe under čl. 93 st. 4 (tač. 19: 'sve druge radnje koje su zabranjene pravilnikom o kućnom redu …'), light
  under the house rules (čl. 93 st. 5). The result does not depend on it. -/
  grade : Grade
  /-- One of the offences of čl. 93 st. 4 tač. 1 to 8, the only ones punished with solitary confinement (čl. 96 st. 4). -/
  amongFirstEight : Bool
  /-- 15% of the average monthly pay of prisoners in the month before, in fening (čl. 96 st. 3). -/
  fineCap : Nat

inductive Body where
  /-- 'komisija koju imenuje rukovodilac ustanove' (law čl. 97 st. 1). -/
  | commission
  /-- 'odgajatelj' (house rules čl. 67 st. 12). -/
  | educator
  deriving DecidableEq

inductive Kind where
  | reprimand
  | publicReprimand
  | fine (fening : Nat)
  | solitary (days : Nat)
  | telephoneBan (days : Nat)
  deriving DecidableEq

/-- A sanction imposed for the breach. -/
structure Sanction where
  kind : Kind
  by_ : Body
  deriving DecidableEq

/-- Everything imposed for the breach. -/
abbrev Response := List Sanction

def houseSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
  gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017"
  article := "čl. 67 st. 12"

def lawSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
  article := "čl. 96 st. 1, 2, čl. 97 st. 1"

/-- The house rules do not say which use of the telephone is a misuse. -/
def misuse : OpenTerm Breach where
  term := "Zloupotreba telefona i telefonske govornice"
  source := houseSource
  decidedBy := "the educator who sets the ban"
  why := "the house rules do not say which use of the telephone is a misuse"

/-- House rules čl. 67 st. 12: 'Zloupotreba telefona i telefonske govornice sankcioniše se zabranom korištenja telefona na
vrijeme koje odredi odgajatelj.' The educator sets the time, and no one else is named, so the ban is his. 'Sankcioniše
se' leaves no choice whether to ban. Neither čl. 2 st. 1 nor čl. 95 (disciplinary proceedings follow the Law and the
Minister's rulebook) is read as giving way: `settled_if_conformity_yields`. -/
def house : Norm Breach Response where
  source := houseSource
  scope := fun s => misuse.Holds s
  deontic := .duty fun _ c => ∃ days, 0 < days ∧ (⟨.telephoneBan days, .educator⟩ : Sanction) ∈ c

/-- Law čl. 96: 'Za lake disciplinske prekršaje mogu se izreći kazne: 1) ukor; 2) javni ukor. Za teške disciplinske
prekršaje mogu se izreći kazne: 1) novčana kazna; 2) upućivanje u samicu do 20 dana', with the ceiling of st. 3 and the
limit of st. 4. -/
def Listed (s : Breach) : Kind → Prop
  | .reprimand => s.grade = .light
  | .publicReprimand => s.grade = .light
  | .fine f => s.grade = .severe ∧ f ≤ s.fineCap
  | .solitary d => s.grade = .severe ∧ d ≤ 20 ∧ s.amongFirstEight = true
  | .telephoneBan _ => False

/-- Law čl. 93 st. 1, 2: conduct against the law, the house rules and orders is a disciplinary offence; čl. 96 st. 1, 2:
the penalties for it; čl. 97 st. 1: 'Disciplinski postupak i izricanje disciplinskih kazni vrši komisija koju imenuje
rukovodilac ustanove.'

The list is read as closed: it is written without 'i druge', grades the penalties by offence and gives each its ceiling,
and čl. 2 limits a prisoner's rights only 'u skladu sa zakonom'. Čl. 100 leaves to the house rules the procedure and the
manner of carrying out penalties, not new ones. Misuse of the telephone is such an offence because the house rules
themselves treat it as conduct against them that is to be punished. The ban is read as a penalty because čl. 67 st. 12 says
'sankcioniše se' and ties it to a past misuse, not to a danger; the reading as a mere measure is
`no_collision_if_measure`. -/
def law : Norm Breach Response where
  source := lawSource
  scope := fun s => s.againstRules = true
  deontic := .duty fun s c => ∀ x ∈ c, x.by_ = .commission ∧ Listed s x.kind

/-- A prisoner lets another call a number that was not registered, on his own account. -/
def witness : Breach where
  againstRules := true
  grade := .light
  amongFirstEight := false
  fineCap := 3000

theorem unsettled : ¬ Settled house law ∧ ¬ Settled law house :=
  unsettled_of_rank_ne (by decide) id id

/-- Every misuse of the telephone collides, light or severe. -/
theorem conflict_at {s : Breach} (h : misuse.Holds s) (hb : s.againstRules = true) : GenuineConflictAt house law s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hb, ?_⟩, unsettled⟩
  intro c ⟨⟨_, _, hm⟩, hall⟩
  exact (hall _ hm).2

/-- A prisoner misuses the telephone. The house rules have the educator ban him from it for a time; the law lets only the
commission punish him, and only with a penalty of its list, where no such ban stands. Adding a listed penalty of the
commission does not help: the ban is there all the same. It rests on the educator finding a misuse. -/
theorem conflict (h : Determined [misuse] witness) : GenuineConflict house law :=
  ⟨witness, conflict_at (h _ (List.mem_singleton.2 rfl)) rfl⟩

/-- The body alone: even if the list were open to a ban, the educator is not the commission. -/
theorem conflict_by_body (h : misuse.Holds witness) : GenuineConflict house
    { law with deontic := .duty fun _ c => ∀ x ∈ c, x.by_ = .commission } := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨⟨_, _, hm⟩, hall⟩
  have h : Body.educator = Body.commission := hall _ hm
  cases h

/-- The list alone: even if anyone could impose a penalty, a ban is not one of the list. -/
theorem conflict_by_list (h : misuse.Holds witness) : GenuineConflict house
    { law with deontic := .duty fun s c => ∀ x ∈ c, Listed s x.kind } := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨⟨_, _, hm⟩, hall⟩
  exact hall _ hm

/-- St. 12 names the educator for the length only. If another body, even the commission, imposes the ban, it is still not on
the list. -/
theorem conflict_whoever_bans (h : misuse.Holds witness) : GenuineConflict
    { house with deontic := .duty fun _ c => ∃ days b, 0 < days ∧ (⟨.telephoneBan days, b⟩ : Sanction) ∈ c } law := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨⟨_, _, _, hm⟩, hall⟩
  exact (hall _ hm).2

/-- The reading not taken: the ban is a measure of treatment or order beside the penalties, which čl. 96 and 97 do not
reach. Then the educator's ban alone honours both. -/
def lawPenaltiesOnly : Norm Breach Response :=
  { law with deontic := .duty fun s c =>
      ∀ x ∈ c, (∃ d, x.kind = .telephoneBan d) ∨ (x.by_ = .commission ∧ Listed s x.kind) }

theorem no_collision_if_measure (s : Breach) : ¬ Collide house lawPenaltiesOnly s := by
  intro ⟨_, _, h⟩
  apply h [⟨.telephoneBan 30, .educator⟩]
  refine ⟨⟨30, by decide, by simp⟩, ?_⟩
  intro x hx
  have hx : x = ⟨.telephoneBan 30, .educator⟩ := by simpa using hx
  subst hx
  exact Or.inl ⟨30, rfl⟩

/-- The reading not taken: čl. 2 st. 1 or 95 of the house rules makes čl. 67 st. 12 give way to the law. -/
def houseYielding : Norm Breach Response :=
  { house with yields := fun src => src.act = lawSource.act }

theorem settled_if_conformity_yields : Settled law houseYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, law, houseSource, lawSource])
  | posterior => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, law, houseSource, lawSource])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4244CrossCheck
