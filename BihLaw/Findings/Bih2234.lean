import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2234: leaving a helpless family member in danger, with death or grievous harm: three months to three years (čl. 176 st. 2) vs one to eight years (čl. 221 st. 2). Rejected: čl. 221 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1615.

The law: 'Ko nemoćnu osobu koja mu je povjerena ili o kojoj se je inače dužan brinuti ostavi bez pomoći u prilikama opasnim za život ili zdravlje …' (čl. 176 st. 1); 'Ako je
krivičnim djelom iz stava 1. ovog člana prouzrokovana smrt ostavljene osobe ili je ona teško tjelesno ozlijeđena ili joj je zdravlje teško narušeno, učinitelj će se kazniti
kaznom zatvora od tri mjeseca do tri godine.' (st. 2). 'Ko grubim kršenjem svojih zakonskih porodičnih obaveza ostavi u teškom položaju člana obitelji koji nije u stanju sam o
sebi skrbiti …' (čl. 221 st. 1); 'Ako je krivičnim djelom iz stava 1. ovog člana prouzrokovana smrt člana koji je ostavljen u teškom položaju, ili je teško tjelesno ozlijeđen,
ili mu je zdravlje teško narušeno, učinitelj će se kazniti kaznom zatvora od jedne do osam godina.' (st. 2).

Modelling choices.
* Element by element, the graver form of čl. 221 lies within that of čl. 176: who cannot care for themselves is helpless; who has statutory family duties to them
  is 'inače dužan brinuti' about them; who leaves them in a hard position in breach of those duties leaves them without the help owed.
* 'U prilikama opasnim za život ili zdravlje' (čl. 176) against 'u teškom položaju' (čl. 221). The basic forms cross here, since a hard position need not be dangerous.
  The graver forms need death or grievous harm that came of the position, and circumstances from which that came were dangerous to life or health. So
  st. 2 of čl. 221 adds a statutory family duty and its gross breach to čl. 176 st. 2 and takes nothing away: it is strictly narrower.
* The two ladders agree with that: čl. 221 is the harsher at both steps (st. 1: three months to three years against a fine or up to one year).
* If a harm could come of circumstances that were not dangerous, the conditions would cross and the collision would be open: `conflict_if_harm_without_danger`.
* Conduct: the prison sentence for the act, in months. A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to
  stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Were they two offences (čl. 54), nothing would collide either: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih2234

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }
/-- Whence the offender's duty to care for the person. -/
inductive CareDuty where
  | none
  /-- 'zakonskih porodičnih obaveza' (čl. 221 st. 1). -/
  | statutoryFamily
  /-- Entrusted, or a duty of another kind: a nurse, a guide (čl. 176 st. 1). -/
  | other
  deriving DecidableEq, Repr

/-- A person leaves another in a hard position without help. -/
structure Case where
  /-- The person left is helpless, not able to care for themselves (čl. 176 st. 1, čl. 221 st. 1). -/
  helpless : Bool
  careDuty : CareDuty
  /-- The leaving is a gross breach of the duty (čl. 221 st. 1). -/
  grossBreach : Bool
  /-- The circumstances looked dangerous to life or health when the person was left. -/
  dangerousAtOnce : Bool
  /-- Death, grievous injury or grievous harm to health came of it (st. 2 of both articles). -/
  harm : Bool

/-- Circumstances dangerous to life or health (čl. 176 st. 1): seen at once, or shown by the harm that came of them. -/
def dangerous (s : Case) : Prop := s.dangerousAtOnce = true ∨ s.harm = true

/-- čl. 176 st. 2 with st. 1, quoted above. Conditions encoded: a helpless person the offender must care for, left in dangerous circumstances, with the harm of st. 2.
The court must stay within three months to three years. -/
def abandonment : Norm Case Months :=
  { source := kzSource "čl. 176 st. 1, st. 2"
    scope := fun s => s.helpless = true ∧ s.careDuty ≠ .none ∧ dangerous s ∧ s.harm = true
    deontic := .duty fun _ m => 3 ≤ m ∧ m ≤ 36 }

/-- čl. 221 st. 2 with st. 1, quoted above. Conditions encoded: a family member who cannot care for themselves, left in a hard position in gross breach of statutory family
duties, with the harm of st. 2. The court may impose any sentence from one to eight years. -/
def familyDuty : Norm Case Months :=
  { source := kzSource "čl. 221 st. 1, st. 2"
    scope := fun s => s.helpless = true ∧ s.careDuty = .statutoryFamily ∧ s.grossBreach = true ∧ s.harm = true
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 96 }

/-- Witness: a son leaves his helpless mother without care in the cold, and she dies. -/
def witness : Case :=
  { helpless := true, careDuty := .statutoryFamily, grossBreach := true, dangerousAtOnce := true, harm := true }

/-- A paid carer does the same: čl. 176 only. -/
def paidCarer : Case := { witness with careDuty := .other }

/-- Both articles govern the witness and their ranges differ: five years is within čl. 221 st. 2 and above čl. 176 st. 2. -/
theorem collide : Collide familyDuty abandonment witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => CareDuty.noConfusion h, Or.inl rfl, rfl⟩,
    60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every case of čl. 221 st. 2 is a case of čl. 176 st. 2, and the paid carer falls under čl. 176 alone: čl. 221 st. 2 is the special rule and prevails. -/
theorem settled : Settled familyDuty abandonment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, fun hn => CareDuty.noConfusion (h.2.1.symm.trans hn), Or.inr h.2.2.2, h.2.2.2⟩,
      paidCarer, ⟨rfl, fun h => CareDuty.noConfusion h, Or.inl rfl, rfl⟩, fun h => CareDuty.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two ranges are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict familyDuty abandonment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The other reading of the danger -/

/-- čl. 176 st. 2 if the circumstances had to be dangerous apart from the harm that came of them. -/
def abandonmentSeenDanger : Norm Case Months :=
  { abandonment with
    scope := fun s => s.helpless = true ∧ s.careDuty ≠ .none ∧ s.dangerousAtOnce = true ∧ s.harm = true }

/-- A son leaves his father in a position that seemed only hard, and harm came of it. -/
def hiddenDanger : Case := { witness with dangerousAtOnce := false }

/-- Not taken: on that reading the conditions cross and nothing orders the ranges. -/
theorem conflict_if_harm_without_danger : GenuineConflict familyDuty abandonmentSeenDanger :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => CareDuty.noConfusion h, rfl, rfl⟩,
      60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := hiddenDanger) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := paidCarer) ⟨rfl, fun h => CareDuty.noConfusion h, rfl, rfl⟩
        (fun h => CareDuty.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Months

/-- `familyDuty`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := familyDuty.source
    scope := familyDuty.scope
    deontic := .permission fun _ f => f.first = true ∧ 12 ≤ f.months ∧ f.months ≤ 96 }

/-- `abandonment`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := abandonment.source
    scope := abandonment.scope
    deontic := .duty fun _ f => f.first = false → 3 ≤ f.months ∧ f.months ≤ 36 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2234
