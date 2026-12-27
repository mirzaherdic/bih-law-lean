import BihLaw.Defeasible

/-!
# BIH-3691 (rejected): Brčko District Zakon o stečaju čl. 106: the reporting hearing not before the examination hearing 'niti 15 dana od' it (st. 2), and both 'istovremeno' (st. 5)

* St. 2: 'Skupština povjerilaca sazvana da sasluša izvještaj stečajnog upravnika (izvještajno ročište) ne može se održati prije ročišta za ispitivanje potraživanja, niti 15 dana od ročišta
  za ispitivanje potraživanja.'
* St. 5: 'Izvještajno i ispitno ročište mogu se održati istovremeno.'

Rejected in MH-2446. St. 2 is read here in the sense that favours the finding: no reporting hearing before the examination hearing or in the 15 days after it.

**St. 5 is the rule for one of the cases of st. 2 and prevails** (`settled`). A joint hearing always falls within the time st. 2 closes (`st5_never_usable_otherwise`), so if st. 2 held there too,
st. 5 would never apply to anything. Read as its exception, both keep a use: a separate reporting hearing three days after the examination hearing stays forbidden (`st2_keeps_a_use`). The law
builds the same pair once more in čl. 226: the hearing on the plan 'ne smije se održati prije ispitnog ročišta' (st. 1), and 'Ročišta iz stava 1 ovog člana mogu se spojiti' (st. 2).
That st. 5 is an exception is an inference: it does not say so. `conflict_if_side_by_side` proves the reading not taken.

If 'niti 15 dana od' is instead a time limit (at the latest 15 days after), a joint hearing meets st. 2 and nothing collides (`no_collision_if_time_limit`).
-/

namespace BihLaw.Findings.Bih3691

open BihLaw

/-- An article of the Zakon o stečaju. -/
def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju", gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- The hearings as the judge is about to set them, in hours from the opening of the proceedings. -/
structure Setting where
  /-- ispitno ročište -/
  examination : Nat
  /-- izvještajno ročište -/
  reporting : Nat
  deriving Repr

inductive Step where
  | holds
  | doesNotHold
  deriving DecidableEq, Repr

/-- 'istovremeno': one time for both. -/
def joint (s : Setting) : Prop := s.reporting = s.examination

/-- Before the examination hearing or within 15 days of it. -/
def closedTime (s : Setting) : Prop := s.reporting < s.examination + 15 * 24

/-- Čl. 106 st. 2 (quoted above): in the closed time the reporting hearing may not be held. -/
def notSoEarly : Norm Setting Step :=
  { source := law "čl. 106 st. 2"
    scope := closedTime
    deontic := .duty fun _ c => c ≠ .holds }

/-- Čl. 106 st. 5 (quoted above): the two may be held at the same time. No further condition. -/
def together : Norm Setting Step :=
  { source := law "čl. 106 st. 5"
    scope := joint
    deontic := .permission fun _ c => c = .holds }

theorem joint_is_closed (s : Setting) (h : joint s) : closedTime s := by
  unfold joint at h; unfold closedTime; omega

/-- St. 5 is strictly narrower. The other case: a separate hearing three days later. -/
theorem st5_specific : MoreSpecific together notSoEarly :=
  ⟨joint_is_closed, ⟨0, 72⟩, by show 72 < 0 + 15 * 24; decide, by show ¬ (72 = 0); decide⟩

/-- **St. 5 prevails over st. 2**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled together notSoEarly :=
  settled_specialis_within_act rfl rfl rfl st5_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3691 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict together notSoEarly :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: where st. 5 applies, st. 2 without an exception always forbids what it allows. -/
theorem st5_never_usable_otherwise (s : Setting) (h : together.applies s) : Collide together notSoEarly s :=
  ⟨h, Norm.applies_of_no_exceptions rfl (joint_is_closed s h.1), .holds, rfl, fun h => h rfl⟩

/-- With st. 5 as its exception st. 2 still forbids a separate hearing three days after the examination hearing. -/
theorem st2_keeps_a_use : ∃ s, notSoEarly.applies s ∧ ¬ together.applies s :=
  ⟨⟨0, 72⟩, Norm.applies_of_no_exceptions rfl (by show 72 < 0 + 15 * 24; decide), fun h => absurd h.1 (by show ¬ (72 = 0); decide)⟩

/-! ## The readings not taken -/

/-- The hearings to be set; the conduct is the pair of times (examination, reporting). -/
def notSoEarlyFlat : Norm Unit (Nat × Nat) :=
  { source := law "čl. 106 st. 2", scope := fun _ => True, deontic := .duty fun _ c => c.1 + 15 * 24 ≤ c.2 }

def togetherFlat : Norm Unit (Nat × Nat) :=
  { source := law "čl. 106 st. 5", scope := fun _ => True, deontic := .permission fun _ c => c.2 = c.1 }

/-- Read side by side, neither limiting the other, the two paragraphs collide: a joint hearing is allowed and forbidden. -/
theorem conflict_if_side_by_side : GenuineConflict togetherFlat notSoEarlyFlat :=
  ⟨(), ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, (0, 0), rfl,
      by show ¬ (0 + 15 * 24 ≤ 0); decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- 'niti 15 dana od' as a time limit: not before the examination hearing and at the latest 15 days after it. -/
def withinLimit : Norm Unit (Nat × Nat) :=
  { source := law "čl. 106 st. 2", scope := fun _ => True, deontic := .duty fun _ c => c.1 ≤ c.2 ∧ c.2 ≤ c.1 + 15 * 24 }

/-- On that reading a joint hearing meets st. 2. -/
theorem no_collision_if_time_limit (u : Unit) : ¬ Collide togetherFlat withinLimit u := by
  intro ⟨_, _, c, hp, hn⟩
  have hp : c.2 = c.1 := hp
  exact hn (show c.1 ≤ c.2 ∧ c.2 ≤ c.1 + 15 * 24 by omega)

end BihLaw.Findings.Bih3691
