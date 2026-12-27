import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3534: grievous injury of a family member in a provoked rage: RS čl. 132 st. 5 (up to three years) against domestic violence, čl. 190 st. 3 (two to ten): two offences, no conflict

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* The injury of čl. 132 st. 5 is intended. For such an injury čl. 34 withholds the graver sentence of čl. 190 st. 3 as soon as it has the features of another offence,
  which it has: čl. 132 (`not_genuine_injury`). The FBiH pair certified as BIH-2232 lies inside one article and has no such question.
* What is left of čl. 190 st. 3 is the child victim. That description does not take in the intended grievous injury (čl. 34 leaves it to čl. 132), and čl. 132 does not
  take in the family tie, the child or the peace of the family. Each has a harm the other leaves out: two offences, and čl. 56 st. 1 has a sentence for each
  (`not_genuine_child`). This is an inference: čl. 34 speaks of the graver consequence, not of joinder. The other reading: `conflict_if_one_offence`.
-/

namespace BihLaw.Findings.Bih3534

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- An act against one person. -/
structure Case where
  /-- The victim is under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  /-- The victim is a member of the offender's family or family community (čl. 190 st. 6). -/
  family : Bool
  /-- By violence, a threat or insolent or reckless conduct the offender endangers the victim's peace, bodily integrity or mental health (čl. 190 st. 1). -/
  endangers : Bool
  /-- A grievous injury or grave harm to health came of it. -/
  grievous : Bool
  /-- The offender intended the injury. -/
  intended : Bool
  /-- At once, in a strong agitation caused without fault of their own by the victim's attack, grave ill-treatment or grave insult (čl. 132 st. 5). -/
  provoked : Bool

/-- The two offences a sentence can be fixed for. -/
inductive Offence where
  | injury
  | domesticViolence

/-- Conduct: a prison sentence, in months, fixed for one offence (čl. 56 st. 1: 'prethodno utvrditi kazne za svako od tih djela'). -/
structure Fixing where
  offence : Offence
  months : Nat

/-- Čl. 132 st. 5: 'Ko djelo iz st. 1, 2. i 3. ovog člana učini na mah, doveden bez svoje krivice u jaku razdraženost napadom, teškim zlostavljanjem ili
teškim vrijeđanjem od strane povrijeđenog, kazniće se za djela iz st. 1. i 2. ovog člana kaznom zatvora do tri godine …'. The injury is intended: the negligent one is in
st. 4. Death is left out. -/
def provokedInjury : Norm Case Fixing :=
  { source := kzSource "čl. 132 st. 5"
    scope := fun s => s.grievous = true ∧ s.intended = true ∧ s.provoked = true
    deontic := .duty fun _ f => f.offence = .injury → 3 ≤ f.months ∧ f.months ≤ 36 }

/-- Čl. 190 st. 3 with st. 1, its ground of the injury: 'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška tjelesna povreda … kaznom zatvora od dvije do
deset godina.' Exception, čl. 34: 'Kad je iz krivičnog djela proizašla teža posljedica zbog koje zakon propisuje težu kaznu, ta se kazna može izreći ako je u odnosu na tu
posljedicu učinilac postupao nehatno, a izuzetno i umišljajno ako time nisu ostvarena obilježja nekog drugog krivičnog djela.' An intended grievous injury has the
features of another offence, that of čl. 132. -/
def violenceByInjury : Norm Case Fixing :=
  { source := kzSource "čl. 190 st. 1, st. 3"
    scope := fun s => s.endangers = true ∧ s.family = true ∧ s.grievous = true
    exceptions := [{ source := kzSource "čl. 34", holds := fun s => s.grievous = true ∧ s.intended = true }]
    deontic := .permission fun _ f => f.offence = .domesticViolence ∧ 24 ≤ f.months ∧ f.months ≤ 120 }

/-- Čl. 190 st. 3, its ground of a child victim: '… ili su djela učinjena prema djetetu … kaznom zatvora od dvije do deset godina.' -/
def violenceAgainstChild : Norm Case Fixing :=
  { source := kzSource "čl. 190 st. 1, st. 3"
    scope := fun s => s.endangers = true ∧ s.family = true ∧ s.child = true
    deontic := .permission fun _ f => f.offence = .domesticViolence ∧ 24 ≤ f.months ∧ f.months ≤ 120 }

/-- The ground of the injury never meets čl. 132 st. 5: čl. 34 leaves the intended injury to čl. 132. -/
theorem injury_ground_displaced (s : Case) (h : provokedInjury.applies s) : ¬ violenceByInjury.applies s :=
  fun h' => h'.2 _ (List.mem_singleton.2 rfl) ⟨h.1.1, h.1.2.1⟩

/-- The finding on the ground of the injury: no genuine conflict. -/
theorem not_genuine_injury : ¬ GenuineConflict violenceByInjury provokedInjury :=
  fun ⟨s, h, _⟩ => injury_ground_displaced s h.2.1 h.1

/-- The finding on the ground of the child victim: the violence against the child and the intended injury are two offences, a sentence is fixed for each, and
each band bounds its own. -/
theorem not_genuine_child : ¬ GenuineConflict violenceAgainstChild provokedInjury := by
  intro ⟨_, ⟨_, _, _, ⟨h, _⟩, hn⟩, _⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

/-! ## The reading not taken: one offence, one sentence -/

/-- A son of seventeen attacks his father; when the attack is over the father, in the rage it causes, at once beats him and injures him grievously. -/
def witness : Case :=
  { child := true, family := true, endangers := true, grievous := true, intended := true, provoked := true }

/-- Čl. 190 st. 3, the child victim, bounding the one sentence for the whole act. -/
def violenceOneSentence : Norm Case Nat :=
  { source := kzSource "čl. 190 st. 1, st. 3"
    scope := violenceAgainstChild.scope
    deontic := .permission fun _ m => 24 ≤ m ∧ m ≤ 120 }

/-- Čl. 132 st. 5, bounding the one sentence for the whole act. -/
def injuryOneSentence : Norm Case Nat :=
  { source := kzSource "čl. 132 st. 5"
    scope := provokedInjury.scope
    deontic := .duty fun _ m => 3 ≤ m ∧ m ≤ 36 }

/-- Were the act one offence described twice, seven years would be allowed by čl. 190 and forbidden by čl. 132, and the conditions cross. -/
theorem conflict_if_one_offence : GenuineConflict violenceOneSentence injuryOneSentence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with provoked := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := { witness with family := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3534
