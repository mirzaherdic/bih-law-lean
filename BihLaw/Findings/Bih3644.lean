import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3644: kidnapping over 30 days, or with a death: six months to five years (čl. 177 st. 1) vs two to eight years (čl. 176 st. 2), at least five (čl. 176 st. 3)

Krivični zakon Brčko distrikta Bosne i Hercegovine (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2648.

The law is quoted above each norm.

Modelling choices.
* Specialty. Čl. 177 st. 1 adds the aim of coercion to the act of čl. 176 st. 1 and prevails over that paragraph. Čl. 176 st. 2 and 3 add the length, the manner or the outcome, so against
  them the conditions cross.
* The reading that removes the conflict: čl. 177 displaces čl. 176 whole, graver forms included: `no_collision_if_whole_article`. Not taken for st. 2: no words say so; st. 2 speaks of
  'protivpravno oduzimanje slobode', the fact, which a kidnapping is; and the graver aim would lower the sentence for the same 40 days. For st. 3 the reading is stronger, as it says
  'krivičnog djela iz stava 1 ovoga člana'; so `conflict` is the pair with st. 2, and the pair with st. 3 is a theorem of its own (`conflict_death`).
* 'Ograniči slobodu kretanja' (čl. 177 only) is less than depriving of it: `deprived` is asked for by čl. 176 only.
* Čl. 177 st. 3 (the offender lets the hostage go of their own accord before the demand is met) does not apply to the witnesses.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling.
* One offence described twice, or two (čl. 54 st. 1)? The act has no test. Read as one (`docs/method/conflicts.md`, "Two penalty bands for one act"): one deprivation of liberty of one person, described in the same words in čl. 176 st. 1 and čl. 177 st. 1.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3644

/-- Conduct: the prison sentence the court fixes for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- An unlawful taking or restriction of one person's freedom of movement. -/
structure Case where
  /-- The victim is locked up, held locked up or otherwise deprived of the freedom of movement, not only restricted in it. -/
  deprived : Bool
  /-- 's ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi' (čl. 177 st. 1). -/
  aimCoerce : Bool
  /-- How long it lasted, in days. -/
  days : Nat
  /-- 'na svirep način', or grave harm to health or other grave consequences (čl. 176 st. 2). -/
  cruelOrGrave : Bool
  /-- The victim lost their life because of it (čl. 176 st. 3). -/
  death : Bool
  /-- Against a child, with a threat to kill or gravely injure the hostage, or within a group (čl. 177 st. 2). -/
  graverKidnapping : Bool

/-- Čl. 177 st. 1: 'Ko drugog protivpravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem da njega ili koga drugog prisili da što učini, ne učini ili
trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' Conditions encoded: the taking or restriction of liberty (every `Case`) and the aim. The graver form of st. 2 (one to ten years) is
an exception. The court must stay within the range. -/
def kidnapping : Norm Case Months :=
  { source := kzSource "čl. 177 st. 1"
    scope := fun s => s.aimCoerce = true
    exceptions := [{ source := kzSource "čl. 177 st. 2", holds := fun s => s.graverKidnapping = true }]
    deontic := .duty fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Čl. 176 st. 2: 'Ako je protivpravno oduzimanje slobode trajalo duže od trideset dana ili je počinjeno na svirep način ili je licu kome je protivpravno oduzeta sloboda zbog toga teško narušeno
zdravlje ili su nastupile druge teške posljedice, učinilac će se kazniti kaznom zatvora od dvije do osam godina.' Conditions encoded: deprivation of liberty; over 30 days, or cruelly, or with grave
consequences. A death has its own form in st. 3 (an exception). The court may impose two to eight years. -/
def longDeprivation : Norm Case Months :=
  { source := kzSource "čl. 176 st. 2"
    scope := fun s => s.deprived = true ∧ (30 < s.days ∨ s.cruelOrGrave = true)
    exceptions := [{ source := kzSource "čl. 176 st. 3", holds := fun s => s.death = true }]
    deontic := .permission fun _ c => 24 ≤ c ∧ c ≤ 96 }

/-- Čl. 176 st. 3: 'Ako je zbog krivičnog djela iz stava 1 ovoga člana lice kome je protivpravno oduzeta sloboda izgubilo život, učinilac će se kazniti kaznom zatvora najmanje pet godina.'
Conditions encoded: deprivation of liberty and the death it caused. The court may impose five to 20 years (čl. 43 st. 1). -/
def deadlyDeprivation : Norm Case Months :=
  { source := kzSource "čl. 176 st. 3"
    scope := fun s => s.deprived = true ∧ s.death = true
    deontic := .permission fun _ c => 60 ≤ c ∧ c ≤ 240 }

/-- Witness: one person alone holds an adult locked up for 40 days, without cruelty, grave harm or a threat, to make the family pay. -/
def witness : Case :=
  { deprived := true, aimCoerce := true, days := 40, cruelOrGrave := false, death := false, graverKidnapping := false }

/-- The same for five days, and the victim dies of it. -/
def deadHostage : Case := { witness with days := 5, death := true }

/-- Under čl. 177 st. 1 only: two days. -/
def shortKidnapping : Case := { witness with days := 2 }

/-- Under čl. 176 st. 2 only: 40 days with no aim of coercion. -/
def noAim : Case := { witness with aimCoerce := false }

theorem not_long_short : ¬ longDeprivation.scope shortKidnapping :=
  fun h => h.2.elim (fun h' => absurd h' (by decide)) (fun h' => Bool.noConfusion h')

/-- The witness in words: someone alone locks up an adult for 40 days to make the family pay, with no threat to kill or injure, no cruelty and no grave harm. The aim makes it a kidnapping
(čl. 177 st. 1: at most five years), the length a graver deprivation of liberty (čl. 176 st. 2: up to eight). Seven years are allowed by the second and forbidden by the first. The conditions cross
(a kidnapping of two days; 40 days with no aim). -/
theorem conflict : GenuineConflict longDeprivation kidnapping :=
  ⟨witness,
    ⟨⟨⟨rfl, .inl (by decide)⟩, by simp [longDeprivation, witness]⟩, ⟨rfl, by simp [kidnapping, witness]⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noAim) ⟨rfl, .inl (by decide)⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := shortKidnapping) rfl not_long_short)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The pair with čl. 176 st. 3: a hostage held for five days dies of it. Čl. 177 has no form for a death and ends at five years; čl. 176 st. 3 starts there and allows 15. -/
theorem conflict_death : GenuineConflict deadlyDeprivation kidnapping :=
  ⟨deadHostage,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, by simp [kidnapping, deadHostage, witness]⟩,
      180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { deadHostage with aimCoerce := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := shortKidnapping) rfl (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 177 st. 1 as what the court may impose, and čl. 176 st. 2 as what it must keep, without mitigation. -/
def kidnappingMay : Norm Case Months := { kidnapping with deontic := .permission fun _ c => 6 ≤ c ∧ c ≤ 60 }
def longDeprivationMust : Norm Case Months := { longDeprivation with deontic := .duty fun _ c => 24 ≤ c ∧ c ≤ 96 }

/-- The other way round: one year is allowed by čl. 177 st. 1 and forbidden by čl. 176 st. 2. -/
theorem conflict_lower : GenuineConflict kidnappingMay longDeprivationMust :=
  ⟨witness,
    ⟨⟨rfl, by simp [kidnappingMay, kidnapping, witness]⟩,
      ⟨⟨rfl, .inl (by decide)⟩, by simp [longDeprivationMust, longDeprivation, witness]⟩,
      12, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := shortKidnapping) rfl not_long_short)
      (not_moreSpecific_of (t := noAim) ⟨rfl, .inl (by decide)⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading on which čl. 177 displaces the whole of čl. 176 -/

/-- A paragraph of čl. 176 with kidnapping taken out of it. -/
def unlessKidnapping (n : Norm Case Months) : Norm Case Months :=
  { n with exceptions := { source := kzSource "čl. 177", holds := fun s => s.aimCoerce = true } :: n.exceptions }

/-- On that reading nothing collides, with st. 2 or with st. 3. -/
theorem no_collision_if_whole_article (n : Norm Case Months) (s : Case) : ¬ Collide (unlessKidnapping n) kidnapping s :=
  fun h => h.1.2 _ (List.Mem.head _) h.2.1.1

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true longDeprivation) (ifTwo false kidnapping) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3644
