import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2236: kidnapping over 30 days, or with a death: six months to five years (FBiH Krivični zakon čl. 180 st. 1) vs two to eight years (čl. 179 st. 2), at least five (čl. 179 st. 3)

The Krivični zakon Federacije Bosne i Hercegovine (36/03 with the amending acts to 58/25 applied in corpus/; no official consolidated
text). Formalized in MH-1617; the grid of `BihLaw/Discovery/FbihKzSloboda.lean` found the pair.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. A range both bounds the court (čl. 49 st. 1) and leaves it the choice within
  the bounds (as in BIH-0096): čl. 180 st. 1 is the permission to impose six months to five years, čl. 179 st. 2 and 3 the duties to stay
  within two to eight and five to 20 years (čl. 43 st. 1). Read as duties only they have common sentences (`common_sentence`).
  Mitigation (čl. 50, 51) needs a ground; the witnesses have none, and čl. 180 st. 3 (release of the hostage) does not apply to them.
* One offence or two: one deprivation of liberty of one person. Čl. 179 st. 1 and čl. 180 st. 1 describe the act in the same words
  ('protupravno zatvori, drži zatvorena ili …'). The other reading is `no_collision_if_two`.
* Specialty. Čl. 180 st. 1 adds the aim of coercion to the act of čl. 179 st. 1, and prevails over that paragraph. Čl. 179 st. 2 and 3 add
  the length, the manner or the outcome, so against them the conditions cross, and no rule of the framework orders them.
* The reading that removes the conflict: čl. 180 displaces čl. 179 whole, graver forms included, because the offence of st. 1 they build on
  is no longer there. Modelled as an exception for kidnapping: `not_genuine_if_whole_article`, `not_genuine_death_if_whole_article`. Not
  taken: no words say so; st. 2 speaks of 'protupravno lišenje slobode', the fact, which a kidnapping is; and the graver aim would lower
  the sentence for the same 40 days. For st. 3 the reading is stronger, as it says 'krivičnog djela iz stava 1. ovog člana'; so `conflict`
  is the pair with st. 2 and the pair with st. 3 is a theorem of its own (`conflict_death`).
* 'Ograniči slobodu kretanja' (čl. 180 only) is less than depriving of it: `deprived` is asked for by čl. 179 only.
-/

namespace BihLaw.Findings.Bih2236

/-- An unlawful taking or restriction of one person's freedom of movement by a private person. -/
structure Case where
  /-- The victim is locked up, held locked up or otherwise deprived of the freedom of movement, not only restricted in it. -/
  deprived : Bool
  /-- 's ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi' (čl. 180 st. 1). -/
  aimCoerce : Bool
  /-- How long it lasted, in days. -/
  days : Nat
  /-- 'na okrutan način', or grave harm to health or other grave consequences (čl. 179 st. 2). -/
  cruelOrGrave : Bool
  /-- The victim lost their life because of it (čl. 179 st. 3). -/
  death : Bool
  /-- Against a child, with a threat to kill or gravely injure the hostage, or within a group (čl. 180 st. 2). -/
  graverKidnapping : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2: full years and months). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- Čl. 180 st. 1: "Ko drugog protupravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem
da njega ili koga drugog prisili da što učini, ne učini ili trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina"

Conditions encoded: the taking or restriction of liberty (every `Case`) and the aim. The graver form of st. 2 (a child, a threat to kill or
gravely injure, a group: one to ten years) is an exception. Allowed: any sentence from six months to five years. -/
def range180 : Norm Case Months :=
  { source := kzSource "čl. 180 st. 1"
    scope := fun s => s.aimCoerce = true
    exceptions := [{ source := kzSource "čl. 180 st. 2", holds := fun s => s.graverKidnapping = true }]
    deontic := .permission fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Čl. 179 st. 2: "Ako je protupravno lišenje slobode trajalo duže od trideset dana ili je učinjeno na okrutan način ili je osobi kojoj
je protupravno lišena slobode zbog toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinitelj će se kazniti kaznom
zatvora od dvije do osam godina."

Conditions encoded: deprivation of liberty; over 30 days, or cruelly, or with grave consequences. A death has its own form in st. 3 (an
exception). Compliant: two to eight years. -/
def range179_2 : Norm Case Months :=
  { source := kzSource "čl. 179 st. 2"
    scope := fun s => s.deprived = true ∧ (30 < s.days ∨ s.cruelOrGrave = true)
    exceptions := [{ source := kzSource "čl. 179 st. 3", holds := fun s => s.death = true }]
    deontic := .duty fun _ c => 24 ≤ c ∧ c ≤ 96 }

/-- Čl. 179 st. 3: "Ako je zbog krivičnog djela iz stava 1. ovog člana osoba kojoj je protupravno lišena slobode izgubila život, učinitelj
će se kazniti kaznom zatvora najmanje pet godina."

Conditions encoded: deprivation of liberty (st. 1) and the death it caused. Compliant: five to 20 years (čl. 43 st. 1). -/
def range179_3 : Norm Case Months :=
  { source := kzSource "čl. 179 st. 3"
    scope := fun s => s.deprived = true ∧ s.death = true
    deontic := .duty fun _ c => 60 ≤ c ∧ c ≤ 240 }

/-- Witness: one person alone holds an adult locked up for 40 days, without cruelty or grave harm, to make the family pay. -/
def witness : Case :=
  { deprived := true, aimCoerce := true, days := 40, cruelOrGrave := false, death := false, graverKidnapping := false }

/-- The same for five days, and the victim dies of it. -/
def deadHostage : Case := { witness with days := 5, death := true }

/-- Under čl. 180 st. 1 only: the family pays after two days. -/
def shortKidnapping : Case := { witness with days := 2 }

/-- Under čl. 179 st. 2 only: 40 days with no aim of coercion. -/
def noAim : Case := { witness with aimCoerce := false }

/-- Under čl. 179 st. 3 only: a death with no aim of coercion. -/
def deathNoAim : Case := { deadHostage with aimCoerce := false }

theorem applies180 {s : Case} (h : s.aimCoerce = true) (hg : s.graverKidnapping = false) : range180.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [range180, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl
  simp [hg]

theorem applies179_2 : range179_2.applies witness := by
  refine ⟨⟨rfl, .inl (by decide)⟩, ?_⟩
  intro e he
  simp only [range179_2, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl
  simp [witness]

theorem collide : Collide range180 range179_2 witness :=
  ⟨applies180 rfl rfl, applies179_2, 12, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: someone alone locks up an adult for 40 days to make the family pay, with no threat to kill or injure, no cruelty
and no grave harm. The aim makes it a kidnapping (čl. 180 st. 1: six months to five years), the length a graver deprivation of liberty
(čl. 179 st. 2: two to eight years). There is no ground for mitigation. One year is allowed by čl. 180 st. 1 and forbidden by čl. 179
st. 2. Neither article names the other and the conditions cross (a kidnapping of two days; 40 days with no aim). -/
theorem conflict : GenuineConflict range180 range179_2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := shortKidnapping) rfl
        (fun h => h.2.elim (fun h' => absurd h' (by decide)) (fun h' => Bool.noConfusion h')))
      (not_moreSpecific_of (t := noAim) ⟨rfl, .inl (by decide)⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The pair with čl. 179 st. 3: a hostage held for five days dies of it. Čl. 180 has no form for a death and allows one year; čl. 179 st. 3
asks for at least five. -/
theorem conflict_death : GenuineConflict range180 range179_3 :=
  ⟨deadHostage,
    ⟨applies180 rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 12, ⟨by decide, by decide⟩,
      fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := shortKidnapping) rfl (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := deathNoAim) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 180 st. 1 as the duty to stay within its range. -/
def range180Duty : Norm Case Months :=
  { range180 with deontic := .duty fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Read as duties only, čl. 180 st. 1 shares sentences with čl. 179 st. 2 (three years is one) and with st. 3 (five years, the only
one), and nothing collides. -/
theorem common_sentence (s : Case) : ¬ Collide range180Duty range179_2 s ∧ ¬ Collide range180Duty range179_3 s :=
  ⟨fun h => h.2.2 36 ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩,
    fun h => h.2.2 60 ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩⟩

/-! ## The reading on which čl. 180 displaces the whole of čl. 179 -/

/-- Kidnapping as an exception to čl. 179, were čl. 180 to displace the whole article. -/
def kidnapping : Exception Case := { source := kzSource "čl. 180", holds := fun s => s.aimCoerce = true }

/-- On that reading nothing collides with čl. 179 st. 2. -/
theorem not_genuine_if_whole_article :
    ¬ GenuineConflict range180 { range179_2 with exceptions := kidnapping :: range179_2.exceptions } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨kidnapping, List.mem_cons_self .., h.1.1.1⟩) h

/-- Nor with čl. 179 st. 3. -/
theorem not_genuine_death_if_whole_article :
    ¬ GenuineConflict range180 { range179_3 with exceptions := [kidnapping] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨kidnapping, List.mem_cons_self .., h.1.1.1⟩) h

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela … sud će najprije utvrditi kazne za
svako od tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

/-- The offence a sentence is fixed for, were they two. -/
inductive Offence where
  | first
  | second
  deriving DecidableEq, Repr

/-- A sentence fixed for one of two offences in concurrence. -/
structure Fixing where
  offence : Offence
  months : Months
  deriving DecidableEq, Repr

/-- `range180`, allowing sentences for its own offence only. -/
def range180IfTwo : Norm Case Fixing :=
  { source := range180.source, scope := range180.scope
    deontic := .permission fun _ f => f.offence = .first ∧ 6 ≤ f.months ∧ f.months ≤ 60 }

/-- `range179_2`, bounding only the sentence for its own offence. -/
def range179_2IfTwo : Norm Case Fixing :=
  { source := range179_2.source, scope := range179_2.scope
    deontic := .duty fun _ f => f.offence = .second → 24 ≤ f.months ∧ f.months ≤ 96 }

/-- On the reading not taken (two offences, each with its own sentence) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range180IfTwo range179_2IfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2236
