import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2245: a person damages a cultural monument on a public square that belongs to a town: a fine or up to one year (čl. 293 st. 2) vs a fine or up to three years (čl. 321 st. 1)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1612.

The law: 'Ko ošteti, izobliči, uništi ili učini neupotrebljivom tuđu stvar koja služi za vjerske svrhe, kulturno dobro koje se nalazi na javnom mjestu, posebno
zaštićeni objekt prirode, umjetnički predmet, … ili stvar koja služi za javne potrebe ili koja uljepšava trgove, ulice ili parkove, kaznit će se novčanom kaznom ili kaznom zatvora do
jedne godine.' (čl. 293 st. 2). 'Ko ošteti ili uništi spomenik kulture ili zaštićeni objekt prirode, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 321 st. 1).

Modelling choices.
* Situation: a thing is damaged or destroyed on purpose. The graver form of čl. 321 st. 2 (a monument of special value, or considerable damage, 'znatna šteta') is left out by the type
  (`notGraver`), not by one norm.
* Is a 'spomenik kulture' a 'kulturno dobro'? Read: it can be. The KZ defines neither. 'Kulturno dobro' is the general name (also in čl. 287 st. 2 tač. c), 'spomenik kulture'
  the one for a good with a proclaimed status (čl. 292 st. 2: 'nekretninu koja je proglašena javnim dobrom, spomenikom kulture'). The model keeps the two facts apart and the
  witness has both. If no monument were a cultural good in the sense of čl. 293, the two would not meet on these words: `no_collision_if_monument_no_good`.
* The alternatives of čl. 293 st. 2 are different things and compared one by one (MH-1247); only the cultural good in a public place is taken. The heading of čl. 293
  ('Oštećenje tuđe stvari') and st. 1 make 'tuđa' a condition of all of them. Without that condition the public place still keeps the two apart: `conflict_if_own_thing_counts`.
* The protected objects of nature named by both articles are not modelled.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month, and the general maximum of 20 years; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person, by the same blow, damages the same monument, and both articles name the harm to the cultural good. Čl. 293 adds only that the thing is another's.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do). The conditions cross, so specialis does not order them either: čl. 293 also takes cultural goods that are not monuments, but only another's and in a public place; čl. 321 takes monuments anywhere, also the offender's own.
-/

namespace BihLaw.Findings.Bih2245

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A thing damaged or destroyed on purpose. -/
structure Case where
  /-- The thing belongs to another (čl. 293). -/
  anothers : Bool
  /-- It is a cultural good (čl. 293 st. 2 'kulturno dobro'). -/
  culturalGood : Bool
  /-- It stands in a public place (čl. 293 st. 2). -/
  publicPlace : Bool
  /-- It is a cultural monument (čl. 321 st. 1 'spomenik kulture'). -/
  monument : Bool
  /-- It has special value, or the damage is considerable (čl. 321 st. 2). -/
  graver : Bool
  /-- The cases of čl. 321 st. 2 are left out. -/
  notGraver : graver = false

/-- Čl. 321 st. 1, quoted above. The court may impose a fine or up to three years. -/
def monumentDamage : Norm Case Punishment :=
  { source := kzSource "čl. 321 st. 1"
    scope := fun s => s.monument = true
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 293 st. 2, quoted above. The court must stay within a fine or one year. -/
def propertyDamage : Norm Case Punishment :=
  { source := kzSource "čl. 293 st. 2"
    scope := fun s => s.anothers = true ∧ s.culturalGood = true ∧ s.publicPlace = true
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a person breaks a part off a monument on a square that belongs to the town. -/
def witness : Case :=
  { anothers := true, culturalGood := true, publicPlace := true, monument := true, graver := false, notGraver := rfl }

/-- A monument in a closed private yard: čl. 321 only. -/
def closedYard : Case := { witness with publicPlace := false }

/-- A cultural good on a square that is no monument: čl. 293 only. -/
def notMonument : Case := { witness with monument := false }

theorem collide : Collide monumentDamage propertyDamage witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific monumentDamage propertyDamage ∧ ¬ MoreSpecific propertyDamage monumentDamage :=
  ⟨not_moreSpecific_of (t := closedYard) rfl (fun h => Bool.noConfusion h.2.2),
    not_moreSpecific_of (t := notMonument) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h)⟩

/-- The witness in words: a person damages a cultural monument that stands on a public square and belongs to the town. It is another's cultural good in a public place
(čl. 293 st. 2) and a monument of culture (čl. 321 st. 1). Two years of prison are allowed by the second and above the ceiling of the first. -/
theorem conflict : GenuineConflict monumentDamage propertyDamage :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other readings -/

/-- Čl. 293 st. 2 if 'tuđu' belonged only to the things of religious use. -/
def anyOwner : Norm Case Punishment :=
  { propertyDamage with scope := fun s => s.culturalGood = true ∧ s.publicPlace = true }

/-- The conflict does not depend on that. -/
theorem conflict_if_own_thing_counts : GenuineConflict monumentDamage anyOwner :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := closedYard) rfl (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := notMonument) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 293 st. 2 if a monument of culture were never a 'kulturno dobro' in its sense. -/
def goodNotMonument : Norm Case Punishment :=
  { propertyDamage with scope := fun s => propertyDamage.scope s ∧ s.monument = false }

/-- Then nothing collides on these words. -/
theorem no_collision_if_monument_no_good (s : Case) : ¬ Collide monumentDamage goodNotMonument s :=
  fun h => Bool.noConfusion (h.2.1.1.2.symm.trans h.1.1)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 321 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 321 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := monumentDamage.source
    scope := monumentDamage.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 293 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := propertyDamage.source
    scope := propertyDamage.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2245
