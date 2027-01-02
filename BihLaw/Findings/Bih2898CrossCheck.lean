import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2898, cross-check (MH-3689)

Second formalization, written without reading `BihLaw.Findings.Bih2898` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-zapadnohercegovacki/zakon-o-javnom-redu-i-miru/`. The general
rules of `docs/method/conflicts--two-fine-ranges.md`, read before this module as the method asks, name this finding
and which readings to prove; the first module itself was not opened.

**The texts** (Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09).

* čl. 9 st. 1 tač. c: "Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: … tko na javnom mjestu postavlja plakate,
  objave, oglase i osmrtnice protivno propisima jedinice lokalne samouprave".
* čl. 11 st. 1 tač. d: "Novčanom kaznom u iznosu od 400,00 do 800,00 KM …: tko neovlašteno ukloni, pocijepa ili na drugi način
  ošteti javno istaknute plakate, objave, oglase, ili predmete tijela vlasti, gospodarskih društava i drugih pravnih osoba
  ili spriječi njihovo isticanje, ili ističe te objave i oglase protivno propisima jedinice lokalne samouprave".
* čl. 2 tač. a: a public place is one with free access for persons not individually determined; a part of a house or flat in
  view counts only 'iznimno', when the act done there has also disturbed public order.
* čl. 15 fines legal persons for tač. b, e and f of čl. 11, not for tač. d: both items speak to the natural person.

**Reading.** Both items end in the same rule, the municipality's rules on putting up notices, and one display breaks it
once: one misdemeanour, so one fine (FBiH Zakon o prekršajima čl. 24 joins fines only for several misdemeanours). 'Te objave i
oglase' points back to the notices just named: publicly displayed, and those of authorities, companies and other legal
persons. The display item does not say 'na javnom mjestu', as its neighbours do.

**Priority.** One act, no *posterior*, no clause. The conditions cross: a private advertisement in the square is only under the
lighter item; a company's notice on a garden fence, in view of everyone but in no place open to everyone, only under the
heavier one. That a notice can be publicly displayed outside a public place is an inference from the definition.
-/

namespace BihLaw.Findings.Bih2898CrossCheck

open BihLaw

/-- What is put up, torn down or hindered. -/
inductive Kind where
  | poster | notice | advertisement | deathNotice | object
  deriving Repr, DecidableEq

/-- Whose it is. -/
inductive Issuer where
  /-- an authority, a company or another legal person -/
  | body
  | privatePerson
  deriving Repr, DecidableEq

/-- What the offender does with it. -/
inductive Act where
  | putsUp | removesOrDamages | preventsDisplay
  deriving Repr, DecidableEq

/-- One natural person's conduct, judged in one misdemeanour procedure. -/
structure Situation where
  kind : Kind
  issuer : Issuer
  act : Act
  /-- the place is open to persons not individually determined ('javno mjesto') -/
  publicPlace : Bool
  /-- it is displayed so that the public sees it ('javno istaknute') -/
  publiclyDisplayed : Bool
  /-- contrary to the rules of the unit of local self-government -/
  againstMunicipalRules : Bool
  /-- removal or damage without authority -/
  unauthorised : Bool
  /-- the conditions of FBiH Zakon o prekršajima čl. 19 for a milder fine are met -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine the court fixes, in whole KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

/-- A range `[lo, hi]` with FBiH Zakon o prekršajima (63/14, 19/25) čl. 19: without graver consequences and with mitigating
circumstances the fine may go below `lo`, not below the least statutory fine of a natural person (30 KM, čl. 22 st. 4). -/
def within (lo hi : Nat) (mitigated : Bool) (f : Fine) : Prop :=
  (lo ≤ f.km ∨ (mitigated = true ∧ 30 ≤ f.km)) ∧ f.km ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- čl. 9 st. 1 tač. c: 'na javnom mjestu'; puts up posters, notices, advertisements or death notices, whoever issued them; 'protivno'
(suprotno) the municipality's rules. The fine is fixed: 50 KM. -/
def anyNotice : Norm Situation Fine :=
  { source := src "čl. 9 st. 1 tač. c"
    scope := fun s => s.act = .putsUp ∧ s.kind ≠ .object ∧ s.publicPlace = true ∧ s.againstMunicipalRules = true
    deontic := .duty fun s f => within 50 50 s.mitigated f }

/-- The last limb of čl. 11 st. 1 tač. d: 'ističe te objave i oglase' against the municipality's rules. -/
def displays (s : Situation) : Prop :=
  s.act = .putsUp ∧ (s.kind = .notice ∨ s.kind = .advertisement) ∧ s.issuer = .body ∧ s.publiclyDisplayed = true ∧
    s.againstMunicipalRules = true

/-- The other limbs of čl. 11 st. 1 tač. d: tears down or damages without authority what is publicly displayed, or prevents its display. -/
def attacks (s : Situation) : Prop :=
  s.issuer = .body ∧ s.kind ≠ .deathNotice ∧
    ((s.act = .removesOrDamages ∧ s.publiclyDisplayed = true ∧ s.unauthorised = true) ∨ s.act = .preventsDisplay)

/-- čl. 11 st. 1 tač. d, the whole item. The fine is 400 to 800 KM. -/
def bodiesNotice : Norm Situation Fine :=
  { source := src "čl. 11 st. 1 tač. d"
    scope := fun s => displays s ∨ attacks s
    deontic := .duty fun s f => within 400 800 s.mitigated f }

/-- A person sticks a company's notice on a wall in the town square, where the municipality's rules forbid it; nothing in
mitigation. -/
def witness : Situation :=
  { kind := .notice, issuer := .body, act := .putsUp, publicPlace := true, publiclyDisplayed := true,
    againstMunicipalRules := true, unauthorised := false, mitigated := false }

/-- A private person's advertisement in the same place. -/
def privateAd : Situation := { witness with kind := .advertisement, issuer := .privatePerson }

/-- The company's notice on a garden fence, seen from the street; the garden is not open to everyone. -/
def onFence : Situation := { witness with publicPlace := false }

theorem witness_displays : displays witness := ⟨rfl, Or.inl rfl, rfl, rfl, rfl⟩

theorem no_fine_meets_both (f : Fine) : ¬ (within 50 50 false f ∧ within 400 800 false f) := by
  intro ⟨⟨_, h1⟩, ⟨h2, _⟩⟩
  rcases h2 with h2 | ⟨h2, _⟩
  · omega
  · cases h2

theorem witness_anyNotice : anyNotice.scope witness := ⟨rfl, by decide, rfl, rfl⟩

theorem collide : Collide anyNotice bodiesNotice witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_anyNotice,
    Norm.applies_of_no_exceptions rfl (Or.inl witness_displays), no_fine_meets_both⟩

/-- Whoever puts up a company's notice in the square against the municipality's rules puts up a notice in a public place
(čl. 9 st. 1 tač. c: exactly 50 KM) and displays one of 'te objave i oglase' (čl. 11 st. 1 tač. d: at least 400 KM). Neither item is
narrower (`privateAd`, `onFence`); no clause orders them. -/
theorem conflict : GenuineConflict anyNotice bodiesNotice := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := privateAd) ⟨rfl, by decide, rfl, rfl⟩ ?_
    intro h
    rcases h with h | h
    · cases h.2.2.1
    · cases h.1
  · refine not_moreSpecific_of (t := onFence) (Or.inl ⟨rfl, Or.inl rfl, rfl, rfl, rfl⟩) ?_
    intro h
    cases h.2.2.1

/-- Only the limb on putting up. -/
def displayLimb : Norm Situation Fine := { bodiesNotice with scope := displays }

/-- The conflict stands on that limb alone: tearing down and hindering are not needed for the conditions to cross. -/
theorem conflict_display_limb : GenuineConflict anyNotice displayLimb := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl witness_displays, no_fine_meets_both⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := privateAd) ⟨rfl, by decide, rfl, rfl⟩ ?_
    intro h
    cases h.2.2.1
  · refine not_moreSpecific_of (t := onFence) ⟨rfl, Or.inl rfl, rfl, rfl, rfl⟩ ?_
    intro h
    cases h.2.2.1

/-! ## Controls: the other readings -/

/-- The limb on putting up, if a notice could be publicly displayed only in a public place. -/
def displayInPublicPlace : Norm Situation Fine :=
  { bodiesNotice with scope := fun s => displays s ∧ s.publicPlace = true }

/-- Then the limb is the narrower rule and its heavier range prevails. Not taken: the item has no 'na javnom mjestu', and the
act's definition does not take in every place the public can see. -/
theorem settled_if_every_display_is_in_public_place : Settled displayInPublicPlace anyNotice := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, privateAd, ⟨rfl, by decide, rfl, rfl⟩, fun h => by cases h.1.2.2.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro s h
  refine ⟨h.1.1, ?_, h.2, h.1.2.2.2.2⟩
  intro hk
  rcases h.1.2.1 with h' | h' <;> (rw [hk] at h'; cases h')

/-- The heavier item, if 'te objave i oglase' meant those of any issuer. -/
def anyIssuer : Norm Situation Fine :=
  { bodiesNotice with
    scope := fun s => s.act = .putsUp ∧ (s.kind = .notice ∨ s.kind = .advertisement) ∧ s.publiclyDisplayed = true ∧
      s.againstMunicipalRules = true }

/-- A death notice in the square: only under the lighter item. -/
def deathNotice : Situation := { witness with kind := .deathNotice }

/-- Even then the conditions cross while the list of the lighter item is compared whole. -/
theorem conflict_if_any_issuer : GenuineConflict anyNotice anyIssuer := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩, no_fine_meets_both⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := deathNotice) ⟨rfl, by decide, rfl, rfl⟩ ?_
    intro h
    rcases h.2.1 with h | h <;> cases h
  · refine not_moreSpecific_of (t := onFence) ⟨rfl, Or.inl rfl, rfl, rfl⟩ ?_
    intro h
    cases h.2.2.1

/-- The lighter item cut down to notices and advertisements. -/
def noticesAlone : Norm Situation Fine :=
  { anyNotice with
    scope := fun s => s.act = .putsUp ∧ (s.kind = .notice ∨ s.kind = .advertisement) ∧ s.publicPlace = true ∧
      s.publiclyDisplayed = true ∧ s.againstMunicipalRules = true }

/-- With both changes the lighter item is the narrower one (it asks for a public place) and prevails. -/
theorem settled_if_any_issuer_and_list_divided : Settled noticesAlone anyIssuer :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.2.1, h.2.2.2.2⟩, onFence, ⟨rfl, Or.inl rfl, rfl, rfl⟩, fun h => by cases h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With mitigating circumstances (čl. 19) the collision is gone. -/
theorem no_collision_if_mitigated : within 50 50 true ⟨50⟩ ∧ within 400 800 true ⟨50⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩⟩

/-- If the one display were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Fine, within 50 50 false f ∧ within 400 800 false g :=
  ⟨⟨50⟩, ⟨400⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2898CrossCheck
