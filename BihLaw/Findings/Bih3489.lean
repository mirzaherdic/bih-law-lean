import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3489: a member of a terrorist group who reveals it before committing any offence and so prevents the planned acts: up to three years (čl. 301 st. 4) vs up to two years (čl. 301 st. 5)

Krivični zakonik Republike Srpske (64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, composed in corpus/rs/krivicni-zakonik-republike-srpske).
Formalized in MH-2473.

The law: 'Pripadnik grupe ili terorističke organizacija koji otkrivanjem grupe ili terorističke organizacije ili na neki drugi način spriječi izvršenje planiranih djela, kazniće se kaznom
zatvora do tri godine, a može se i osloboditi od kazne.' (čl. 301 st. 4). 'Pripadnik grupe ili terorističke organizacija iz stava 1. ovog člana koji otkrije grupu ili terorističku
organizaciju prije nego što je u njihovom sastavu ili za njih izvršio neko drugo krivično djelo, kazniće se kaznom zatvora do dvije godine, a može se i osloboditi od kazne.' (st. 5).

Modelling choices.
* Both paragraphs soften st. 2 (membership: three to twenty years) and both name the member. The conditions cross: st. 4 asks that the planned acts be prevented, by revealing the group or
  otherwise, whatever the member did before; st. 5 asks that the member reveal the group before committing another offence, whatever comes of it. So *lex specialis* does not order them.
* The result: whoever only reveals the group early gets at most two years, whoever thereby also prevents the attack may get three. That speaks against the wording, but it is no rule of priority.
* Readings that would remove the collision, none of them written: st. 4 is meant only for a member who has already committed an offence (`no_collision_if_st4_after_offence`); of two
  milder forms the mildest applies (`no_collision_if_milder_prevails`); preventing the acts is the special rule (`no_collision_if_prevention_prevails`). The first two are the main doubt.
  Čl. 9 st. 2 (the mildest law) speaks of laws that follow one another, not of two paragraphs in force together.
* The court can satisfy both paragraphs by a sentence of up to two years or by a release (`both_met`). The bands are read as in BIH-0096: a permission to impose any sentence within the band and
  a duty to stay within it (čl. 52 st. 1). As two duties only they would not collide.
* 'Do tri godine' starts at three months (čl. 46 st. 1). Mitigation without limits, open where a release is (čl. 53 st. 2, 54 st. 4), lowers floors and lifts no ceiling.
* One membership is one offence, so čl. 56 st. 1 has nothing to join (`no_collision_if_two` shows the other case).
* St. 5 says 'iz stava 1. ovog člana', st. 4 does not. Both mean the groups the article is about; the witness's group is one of st. 1.
-/

namespace BihLaw.Findings.Bih3489

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: what the court gives for the membership. -/
inductive Outcome where
  /-- Prison, in months. -/
  | prison (months : Nat)
  /-- 'Osloboditi od kazne'. -/
  | release
  deriving DecidableEq, Repr

/-- Prison up to `hi` months (from three: čl. 46 st. 1), or a release from punishment. -/
def upTo (hi : Nat) : Outcome → Prop
  | .prison m => 3 ≤ m ∧ m ≤ hi
  | .release => True

/-- Someone in a group or terrorist organisation. -/
structure Case where
  /-- The group or organisation is one of st. 1. -/
  groupOfSt1 : Bool
  /-- The person is a member ('pripadnik'). -/
  isMember : Bool
  /-- They reveal the group or organisation. -/
  reveals : Bool
  /-- By that or in another way they prevent the planned acts from being carried out. -/
  prevents : Bool
  /-- Before that they had committed another offence in the group or for it. -/
  otherOffenceBefore : Bool
  deriving Repr

/-- čl. 301 st. 4, quoted above. Conditions: a member who prevents the planned acts. The court may impose any sentence of the band or release. -/
def prevention : Norm Case Outcome :=
  { source := kzSource "čl. 301 st. 4"
    scope := fun s => s.groupOfSt1 = true ∧ s.isMember = true ∧ s.prevents = true
    deontic := .permission fun _ => upTo 36 }

/-- čl. 301 st. 5, quoted above. Conditions: a member who reveals the group before committing another offence in it or for it. The court must stay within the band or release. -/
def earlyDisclosure : Norm Case Outcome :=
  { source := kzSource "čl. 301 st. 5"
    scope := fun s => s.groupOfSt1 = true ∧ s.isMember = true ∧ s.reveals = true ∧ s.otherOffenceBefore = false
    deontic := .duty fun _ => upTo 24 }

/-- Witness: a member who has committed no other offence tells the police of the group, and the attack it planned is prevented. -/
def witness : Case := { groupOfSt1 := true, isMember := true, reveals := true, prevents := true, otherOffenceBefore := false }

/-- A member who had already stolen a car for the group: st. 4 only. -/
def lateDisclosure : Case := { witness with otherOffenceBefore := true }

/-- The disclosure prevents nothing: st. 5 only. -/
def inVain : Case := { witness with prevents := false }

/-- The witness in words: a member who has done nothing else for the group reveals it to the police, who stop the attack it had planned. Two and a half years are within st. 4 (up to three years) and above
the ceiling of st. 5 (two years). -/
theorem conflict : GenuineConflict prevention earlyDisclosure :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := lateDisclosure) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := inVain) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Everything st. 5 allows, st. 4 allows too: the court can stay within both. -/
theorem both_met (c : Outcome) (h : upTo 24 c) : upTo 36 c := by
  cases c with
  | release => trivial
  | prison m => exact ⟨h.1, Nat.le_trans h.2 (by decide)⟩

/-! ## The readings not taken -/

/-- St. 4 only for a member who had already committed another offence. -/
def preventionAfterOffence : Norm Case Outcome :=
  { prevention with scope := fun s => prevention.scope s ∧ s.otherOffenceBefore = true }

theorem no_collision_if_st4_after_offence (s : Case) : ¬ Collide preventionAfterOffence earlyDisclosure s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2.2.2)

/-- St. 4 gives way where the milder st. 5 applies. -/
def preventionUnlessMilder : Norm Case Outcome :=
  { prevention with exceptions := [{ source := kzSource "čl. 301 st. 5", holds := earlyDisclosure.scope }] }

theorem no_collision_if_milder_prevails (s : Case) : ¬ Collide preventionUnlessMilder earlyDisclosure s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- St. 5 gives way where the acts were prevented. -/
def disclosureUnlessPrevention : Norm Case Outcome :=
  { earlyDisclosure with exceptions := [{ source := kzSource "čl. 301 st. 4", holds := prevention.scope }] }

theorem no_collision_if_prevention_prevails (s : Case) : ¬ Collide prevention disclosureUnlessPrevention s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-- Were they two offences (čl. 56 st. 1), each band would bound only its own sentence. -/
def ifTwo (mine : Bool) (n : Norm Case Outcome) : Norm Case (Bool × Outcome) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true prevention) (ifTwo false earlyDisclosure) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3489
