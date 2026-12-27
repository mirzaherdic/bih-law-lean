import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3567: procuring means for four offences: one to ten years (čl. 161 st. 2, 162 st. 3, 162a st. 4, 163 st. 5) vs at least three years for any offence of the chapter (čl. 170). Rejected: the four are special

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15,
40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2450.

The law: 'Ko osnuje udruženje u cilju učinjenja krivičnih djela iz ove glave ovog zakona, ili ko nabavi sredstva za učinjenje krivičnih djela iz ove glave ovog zakona, kaznit će se
kaznom zatvora najmanje tri godine.' (čl. 170; 'od jedne do deset godina' until 8/10 čl. 65). 'Ko nabavlja sredstva za učinjenje krivičnog djela iz stava 1. ovog člana, kaznit će se
kaznom zatvora od jedne do deset godina.' (čl. 161 st. 2, undermining the defence; čl. 162 st. 3, armed rebellion). The same for the offence of čl. 162a st. 1, unlawful forming of a
military force (st. 4), and of čl. 163 st. 1 and 2, espionage (st. 5).

Modelling choices.
* All these offences stand in chapter XVI, the chapter of čl. 170. The act is the same, procuring means; the four paragraphs name the offence the means are for, čl. 170 takes every offence of
  the chapter. Each of the four is strictly narrower, and *lex specialis* within one act settles it.
* Čl. 170 keeps cases: founding an association for any offence of the chapter, and means for the offences without a paragraph of their own (čl. 156 to 160, 164 to 168): `left_for_170`.
* Did 8/10 mean to raise the four as well? It changed čl. 170 only, and left all of them, though it touched čl. 162a too (čl. 63). And 47/14 čl. 1, four years
  later, wrote one to ten years again for procuring means in the new čl. 162b st. 3, of the same chapter. So the lower band beside čl. 170 is no leftover. An inference: the materials were not read.
* An amendment is part of the act it amends, so *posterior* does not order the two. Were čl. 170 dated by 8/10 as an act of its own, the later general rule would stand against the earlier special
  ones and the conflict would be genuine: `conflict_if_amendment_were_an_act_of_its_own`, for any two such dates.
* One offence: both rules describe the same procuring for the same purpose. If two, nothing collides (`no_collision_if_two`).
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within
  it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison runs from 30 days to 20 years (čl. 42 st. 1),
  written as 1 to 240 months.
-/

namespace BihLaw.Findings.Bih3567

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The offence of chapter XVI for which the means are procured. -/
inductive Target where
  /-- Čl. 161 st. 1. -/
  | undermining
  /-- Čl. 162 st. 1. -/
  | rebellion
  /-- Čl. 162a st. 1. -/
  | unlawfulForce
  /-- Čl. 163 st. 1 or 2. -/
  | espionage
  /-- An offence of the chapter with no paragraph of its own on procuring means (čl. 156 to 160, 164 to 168). -/
  | other
  deriving DecidableEq, Repr

/-- Someone acts towards an offence of chapter XVI. -/
structure Case where
  /-- Procures means for it. -/
  procures : Bool
  /-- Founds an association for it (čl. 170, first limb). -/
  foundsAssociation : Bool
  target : Target
  deriving DecidableEq, Repr

/-- The special paragraph for each named offence. -/
def paragraphOf : Target → String
  | .undermining => "čl. 161 st. 2"
  | .rebellion => "čl. 162 st. 3"
  | .unlawfulForce => "čl. 162a st. 4"
  | .espionage => "čl. 163 st. 5"
  | .other => "none"

/-- The four special paragraphs, quoted above: procuring means for the offence `t`. The court may impose any sentence of the band. Used only for `t ≠ .other`. -/
def special (t : Target) : Norm Case Punishment :=
  { source := kzSource (paragraphOf t)
    scope := fun s => s.procures = true ∧ s.target = t
    deontic := .permission fun _ p => prison 12 120 p }

/-- Čl. 170, quoted above: founding an association, or procuring means, for any offence of the chapter. The court must stay within the band. -/
def general170 : Norm Case Punishment :=
  { source := kzSource "čl. 170"
    scope := fun s => s.procures = true ∨ s.foundsAssociation = true
    deontic := .duty fun _ p => prison 36 240 p }

/-- Someone procures means for the offence `t`; for `.rebellion`: weapons for an armed rebellion. -/
def procuring (t : Target) : Case := { procures := true, foundsAssociation := false, target := t }

/-- Someone founds an association for the offence `t` and procures nothing. -/
def founding (t : Target) : Case := { procures := false, foundsAssociation := true, target := t }

/-- The bands do collide for each of the four: two years are allowed by the special paragraph and below the floor of čl. 170. -/
theorem collide (t : Target) : Collide (special t) general170 (procuring t) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨24⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

theorem moreSpecific (t : Target) : MoreSpecific (special t) general170 :=
  ⟨fun _ h => Or.inl h.1, founding t, Or.inr rfl, fun h => Bool.noConfusion h.1⟩

/-- Each special paragraph is strictly narrower than čl. 170 and prevails. -/
theorem settled (t : Target) : Settled (special t) general170 :=
  settled_specialis_within_act rfl rfl rfl (moreSpecific t) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So none of the four is in a genuine conflict with čl. 170. -/
theorem no_conflict (t : Target) : ¬ GenuineConflict (special t) general170 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled t)) h

/-- Čl. 170 keeps cases of procuring means that none of the four takes. -/
theorem left_for_170 : general170.applies (procuring .other) ∧ ∀ t, t ≠ .other → ¬ (special t).applies (procuring .other) :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), fun _ ht h => ht h.1.2.symm⟩

/-! ## The reading not taken -/

/-- A special paragraph dated by the act that wrote it. -/
def specialDated (t : Target) (d : Nat) : Norm Case Punishment := { special t with enacted := d }

/-- Čl. 170 taken as a norm of the amending act 8/10, dated by it. -/
def general170Of2010 (d : Nat) : Norm Case Punishment :=
  { general170 with
    enacted := d
    source := { kzSource "čl. 170" with act := "Zakon o izmjenama i dopunama Krivičnog zakona Bosne i Hercegovine (8/10)" } }

/-- Then the later general rule stands against the earlier special one and nothing decides. -/
theorem conflict_if_amendment_were_an_act_of_its_own (t : Target) (d e : Nat) (hd : 0 < d) (hde : d < e) :
    GenuineConflict (specialDated t d) (general170Of2010 e) :=
  ⟨procuring t,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨24⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, moreSpecific t⟩ ⟨rfl, rfl, by simp [general170Of2010, specialDated, special, kzSource], hd, hde⟩⟩

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne
za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `special .rebellion`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `special .rebellion`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := (special .rebellion).source
    scope := (special .rebellion).scope
    deontic := .permission fun _ f => f.first = true ∧ prison 12 120 f.punishment }

/-- `general170`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := general170.source
    scope := general170.scope
    deontic := .duty fun _ f => f.first = false → prison 36 240 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3567
