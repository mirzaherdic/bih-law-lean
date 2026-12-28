import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3652: a person damages a cultural monument on a public square that belongs to the District: a fine or up to one year (čl. 287 st. 2) vs a fine or up to three years (čl. 315 st. 1)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with
both later acts applied in corpus/). Formalized in MH-2651. The FBiH twin is BIH-2245; the Brčko text was read on its own.

The law: 'Ko ošteti, izobliči, uništi ili učini neupotrebljivom tuđu stvar koja služi za vjerske svrhe, kulturno dobro koje se nalazi na javnom mjestu,
posebno zaštićeni objekat prirode, umjetnički predmet, … ili stvar koja služi za javne potrebe ili koja uljepšava trgove, ulice ili parkove, kaznit će
se novčanom kaznom ili kaznom zatvora do jedne godine.' (čl. 287 st. 2). 'Ko ošteti ili uništi spomenik kulture ili zaštićeni objekat prirode, kaznit
će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 315 st. 1).

Modelling choices.
* Is a 'spomenik kulture' a 'kulturno dobro'? Read: it can be, and not every cultural good is a monument. The code defines neither. 'Kulturno dobro' is
  the general name (also in čl. 281 st. 2 tač. 3), 'spomenik kulture' the one for a good with a proclaimed status (čl. 286 st. 2: 'nekretninu koja je
  proglašena javnim dobrom, spomenikom kulture'). If no monument were a cultural good, nothing would collide on these words
  (`no_collision_if_monument_no_good`); if every cultural good were a monument, čl. 287 st. 2 would prevail (`settled_if_good_means_monument`).
* The alternatives of čl. 287 st. 2 are different things and compared one by one; only the cultural good in a public place is taken. The heading
  ('Oštećenje tuđe stvari') and st. 1 make 'tuđa' a condition of all of them; without it the result is the same (`conflict_if_own_thing_counts`).
* The protected objects of nature that both articles name are not modelled.
* Conduct: the punishment the court determines for the act. A statutory range bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one range
  is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping ranges would not collide.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one
  act is several. The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the
  same person, by the same blow, damages the same monument, and both articles name the harm to the cultural good. That they stand in different
  chapters (property; environment and natural goods) decides nothing alone.
  Were they two, each range would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 213, 264
  and 309 do); specialis: the conditions cross (cultural goods that are no monuments;
  monuments elsewhere, or the offender's own).
-/

namespace BihLaw.Findings.Bih3652

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A thing damaged or destroyed on purpose. -/
structure Case where
  /-- The thing belongs to another (čl. 287). -/
  anothers : Bool
  /-- It is a cultural good (čl. 287 st. 2 'kulturno dobro'). -/
  culturalGood : Bool
  /-- It stands in a public place (čl. 287 st. 2). -/
  publicPlace : Bool
  /-- It is a cultural monument (čl. 315 st. 1 'spomenik kulture'). -/
  monument : Bool
  /-- The monument has special value, or the damage is considerable (čl. 315 st. 2). -/
  graver : Bool
  /-- The act is done out of hatred (čl. 287 st. 3). -/
  hatred : Bool
  deriving Repr

/-- Čl. 315 st. 1, quoted above; the graver form has its own range (st. 2). The court may impose a fine or up to three years. -/
def monumentDamage : Norm Case Punishment :=
  { source := kzSource "čl. 315 st. 1"
    scope := fun s => s.monument = true
    exceptions := [{ source := kzSource "čl. 315 st. 2", holds := fun s => s.graver = true }]
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 287 st. 2, quoted above; an act out of hatred has its own range (st. 3). The court must stay with a fine or up to one year. -/
def propertyDamage : Norm Case Punishment :=
  { source := kzSource "čl. 287 st. 2"
    scope := fun s => s.anothers = true ∧ s.culturalGood = true ∧ s.publicPlace = true
    exceptions := [{ source := kzSource "čl. 287 st. 3", holds := fun s => s.hatred = true }]
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a person breaks a part off a monument on a square that belongs to the District. -/
def witness : Case :=
  { anothers := true, culturalGood := true, publicPlace := true, monument := true, graver := false, hatred := false }

/-- A monument in a closed private yard: čl. 315 only. -/
def closedYard : Case := { witness with publicPlace := false }

/-- A cultural good on a square that is no monument: čl. 287 only. -/
def notMonument : Case := { witness with monument := false }

theorem monument_applies : monumentDamage.applies witness :=
  ⟨rfl, fun e he h => by cases List.mem_singleton.1 he; exact Bool.noConfusion h⟩

theorem property_applies : propertyDamage.applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, fun e he h => by cases List.mem_singleton.1 he; exact Bool.noConfusion h⟩

theorem collide : Collide monumentDamage propertyDamage witness :=
  ⟨monument_applies, property_applies, .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a person damages a cultural monument that stands on a public square and belongs to the District, not out of hatred and without
considerable damage. It is another's cultural good in a public place (čl. 287 st. 2) and a monument of culture (čl. 315 st. 1). Two years of
prison are allowed by the second and above the ceiling of the first. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict monumentDamage propertyDamage :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := closedYard) rfl (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := notMonument) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other readings -/

/-- Čl. 287 st. 2 if 'tuđu' belonged only to the things of religious use. -/
def anyOwner : Norm Case Punishment :=
  { propertyDamage with scope := fun s => s.culturalGood = true ∧ s.publicPlace = true }

/-- The conflict does not depend on that. -/
theorem conflict_if_own_thing_counts : GenuineConflict monumentDamage anyOwner :=
  ⟨witness,
    ⟨monument_applies, ⟨⟨rfl, rfl⟩, property_applies.2⟩, .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := closedYard) rfl (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := notMonument) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If no monument were a 'kulturno dobro', nothing would collide on these words. -/
theorem no_collision_if_monument_no_good (s : Case) (h : s.monument = true → s.culturalGood = false) :
    ¬ Collide monumentDamage propertyDamage s :=
  fun hc => Bool.noConfusion ((h hc.1.1).symm.trans hc.2.1.1.2.1)

/-- Čl. 287 st. 2 if every 'kulturno dobro' were a 'spomenik kulture'. -/
def goodIsMonument : Norm Case Punishment :=
  { propertyDamage with scope := fun s => propertyDamage.scope s ∧ s.monument = true }

/-- Then čl. 287 st. 2, compared on the cultural good alone, would be the special rule and prevail with its lower ceiling. -/
theorem settled_if_good_means_monument : Settled goodIsMonument monumentDamage :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, closedYard, rfl, fun h => Bool.noConfusion h.1.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 315 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The range of čl. 315 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := monumentDamage.source
    scope := monumentDamage.scope
    exceptions := monumentDamage.exceptions
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The range of čl. 287 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := propertyDamage.source
    scope := propertyDamage.scope
    exceptions := propertyDamage.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3652
