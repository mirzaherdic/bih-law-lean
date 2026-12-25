import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2261: an official who takes over 50 000 KM for themselves at a search: one to ten years (čl. 392) vs at least three years (čl. 383 st. 3). Rejected: čl. 392 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1621.

The law: 'Službena osoba u Federaciji koja pri pretresanju stana, prostorija ili osoba ili pri izvršenju, oduzme pokretninu s ciljem da njenim prisvajanjem pribavi sebi ili drugom
protupravnu imovinsku korist, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 392). 'Službena ili odgovorna osoba u Federaciji koja iskorišćavanjem svog službenog
položaja ili ovlašćenja, prekoračivši granice svoje službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist, drugome nanese kakvu štetu ili
teže povrijedi prava drugog, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 383 st. 1); 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska
korist koja prelazi 10.000 KM …' one to ten years (st. 2), '… 50.000 KM …' at least three years (st. 3).

Modelling choices.
* Every case of čl. 392 is a case of čl. 383 st. 1: an official who at a search or enforcement takes a thing to keep it uses the powers of the office, goes beyond them, and
  harms whoever loses the thing ('kakvu štetu', of any size). This is derived in `Abuse`, not assumed of the witness.
* St. 2 and 3 of čl. 383 are no offences of their own: they grade 'krivično djelo iz stava 1.' by the gain. So čl. 383 is one rule with a band that depends on the gain, and
  čl. 392, strictly narrower than st. 1, displaces it at every amount. Čl. 392 has its own single band, for a movable of any value; the value then weighs within it (čl. 49).
* Not taken: st. 3 compared alone, as if it did not build on st. 1. Then the conditions would cross: `conflict_if_st3_alone`.
* The result, a milder ceiling for a large sum taken at a search than for other abuse, is a matter for the legislator, not a contradiction.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay
  within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51) lowers floors and is left out: the witness has no mitigating circumstances, and the result does not depend on it.
-/

namespace BihLaw.Findings.Bih2261

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- When the official acts. -/
inductive Occasion where
  | search
  | enforcement
  | other
  deriving DecidableEq

/-- An official acts in office. Amounts in KM. -/
structure Case where
  /-- An official in the Federation. -/
  official : Bool
  occasion : Occasion
  /-- Takes away a movable, to obtain an unlawful gain by appropriating it (čl. 392). -/
  takesToKeep : Bool
  /-- Uses position or powers and breaks their limits, or omits a duty, in another way (čl. 383 st. 1). -/
  otherAbuse : Bool
  /-- The property gain obtained. -/
  gain : Nat
  /-- Another harm, benefit or graver violation of a right (čl. 383 st. 1). -/
  otherResult : Bool

/-- Taking a movable to keep it at a search or enforcement (čl. 392). -/
def Taking (s : Case) : Prop := s.official = true ∧ s.occasion ≠ .other ∧ s.takesToKeep = true

/-- The offence of čl. 383 st. 1: powers used beyond their limits (which taking for oneself at a search always is), with a gain, a harm (the thing taken) or another result. -/
def Abuse (s : Case) : Prop :=
  s.official = true ∧ (s.otherAbuse = true ∨ (s.occasion ≠ .other ∧ s.takesToKeep = true)) ∧
    (0 < s.gain ∨ s.takesToKeep = true ∨ s.otherResult = true)

/-- Čl. 392: the court may impose one to ten years. -/
def taking : Norm Case Nat :=
  { source := kzSource "čl. 392"
    scope := Taking
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 120 }

/-- The band of čl. 383 by the gain: st. 3, st. 2, st. 1. Mitigation is left out: the witness has none. -/
def band383 (gain m : Nat) : Prop :=
  if 50000 < gain then 36 ≤ m ∧ m ≤ 240 else if 10000 < gain then 12 ≤ m ∧ m ≤ 120 else 6 ≤ m ∧ m ≤ 60

/-- Čl. 383 st. 1 to 3: the court must stay within the band for the gain. -/
def abuse : Norm Case Nat :=
  { source := kzSource "čl. 383 st. 1, 2, 3"
    scope := Abuse
    deontic := .duty fun s m => band383 s.gain m }

/-- Witness: a police officer finds 60 000 KM in cash at the search of a flat and keeps it. -/
def witness : Case :=
  { official := true, occasion := .search, takesToKeep := true, otherAbuse := false, gain := 60000, otherResult := false }

/-- An official who abuses powers at a desk for the same gain: čl. 383 only. -/
def atTheDesk : Case := { witness with occasion := .other, takesToKeep := false, otherAbuse := true }

/-- The bands do collide for the witness: two years are allowed by čl. 392 and below the floor of čl. 383 st. 3. -/
theorem collide : Collide taking abuse witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Occasion.noConfusion h, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨fun h => Occasion.noConfusion h, rfl⟩, Or.inl (by decide)⟩,
    24, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- Every case of čl. 392 is a case of čl. 383, and the abuse at a desk falls under čl. 383 alone: čl. 392 is the special rule and prevails. -/
theorem settled : Settled taking abuse :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inr h.2, Or.inr (Or.inl h.2.2)⟩,
      atTheDesk, ⟨rfl, Or.inl rfl, Or.inl (by decide)⟩, fun h => h.2.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict taking abuse :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The reading not taken -/

/-- Čl. 383 st. 3 as a rule of its own, apart from the offence it grades. -/
def abuse3Alone : Norm Case Nat :=
  { source := kzSource "čl. 383 st. 3"
    scope := fun s => Abuse s ∧ 50000 < s.gain
    deontic := .duty fun _ m => 36 ≤ m ∧ m ≤ 240 }

/-- Then the conditions would cross (500 KM taken at a search; the abuse at a desk) and nothing would order the bands. -/
theorem conflict_if_st3_alone : GenuineConflict taking abuse3Alone :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨collide.2.1.1, by decide⟩,
      24, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with gain := 500 }) ⟨rfl, fun h => Occasion.noConfusion h, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := atTheDesk) ⟨⟨rfl, Or.inl rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => h.2.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Nat

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := taking.source
    scope := taking.scope
    exceptions := taking.exceptions
    deontic := .permission fun _ f => f.first = true ∧ 12 ≤ f.punishment ∧ f.punishment ≤ 120 }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := abuse.source
    scope := abuse.scope
    exceptions := abuse.exceptions
    deontic := .duty fun s f => f.first = false → band383 s.gain f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2261
