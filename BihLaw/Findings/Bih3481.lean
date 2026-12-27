import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3481: hunting without authorisation in a hunting ground: six months to three years (čl. 392 st. 3) vs two to eight years for hunting without the permit for the species (čl. 392 st. 5)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2470.

The law: 'Ko neovlašteno lovi u ustanovljenom lovištu, ubije ili rani divljač ili je uhvati živu, kazniće se kaznom zatvora od šest mjeseci do tri godine.' (čl. 392 st. 3). 'Ko lovi stalno zaštićenu
ili privremeno zaštićenu divljač čiji lov je zabranjen ili ko lovi bez dozvole za lov određenu vrstu divljači za čiji je lov potrebna takva dozvola ili ko lovi na način ili sredstvima kojima se divljač masovno
uništava, kazniće se kaznom zatvora od dvije do osam godina.' (st. 5).

Modelling choices.
* St. 5 has three different facts; only the second, hunting without the permit for the species, is compared. The witness is no protected game, no closed season and no means of mass killing.
* For which species a permit is needed, the RS law on hunting says; it is not in `corpus/` and was not read. St. 5 itself takes it that there are such species. The witness is a hunt for one of them, whichever they are.
* St. 3 is read as asking for an unauthorised hunt in an established ground in which game is killed, wounded or caught. If the comma made the killing an offence of its own, or hunting alone were enough, the witness meets it too.
* Graver form or special offence? Where a graver form of čl. 392 builds on another paragraph the code says so ('djelo iz stava 1. ovog člana', st. 4). St. 5 describes an act of its own ('ko lovi …'). The conditions cross: st. 3
  also covers species for which no such permit is needed; st. 5 also hunting outside an established ground, and hunting in which nothing is caught. So specialis does not order them.
  If only successful hunts in established grounds were compared, st. 5 would be the narrower and prevail (`settled_if_only_kills_in_grounds`). St. 3 names the ground as a condition, so the code reckons with hunting elsewhere. If a court
  let the graver paragraph take the case, nothing would collide (`no_collision_if_graver_takes`): an unwritten priority, and the main doubt.
* One offence or two? One hunt, one animal, one missing authority. St. 5 does not name another harm. If two, `no_collision_if_two`.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it. One act, so čl. 57 st. 5 (a continued offence, half
  above the ceiling) does not reach it.
-/

namespace BihLaw.Findings.Bih3481

/-- Conduct: the main punishment determined for the act; prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prisonBand (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Someone hunts game. No protected game, no closed season, no means of mass killing. -/
structure Case where
  /-- In an established hunting ground ('u ustanovljenom lovištu', st. 3). -/
  inGround : Bool
  /-- With authority to hunt there; without it the hunt is 'neovlašteno' (st. 3). -/
  authorised : Bool
  /-- The game is killed, wounded or caught alive (st. 3). -/
  gameTaken : Bool
  /-- A permit is needed to hunt this species (st. 5). -/
  permitNeeded : Bool
  /-- The person has that permit (st. 5). -/
  hasPermit : Bool

/-- St. 3: the court must stay within six months to three years. -/
def poaching : Norm Case Punishment :=
  { source := kzSource "čl. 392 st. 3"
    scope := fun s => s.inGround = true ∧ s.authorised = false ∧ s.gameTaken = true
    deontic := .duty fun _ p => prisonBand 6 36 p }

/-- St. 5, hunting without the permit for the species: the court may impose two to eight years. -/
def noPermit : Norm Case Punishment :=
  { source := kzSource "čl. 392 st. 5"
    scope := fun s => s.permitNeeded = true ∧ s.hasPermit = false
    deontic := .permission fun _ p => prisonBand 24 96 p }

/-- Witness: a person without any authority shoots, in an established ground, an animal of a species that may be hunted only with a permit. -/
def witness : Case := { inGround := true, authorised := false, gameTaken := true, permitNeeded := true, hasPermit := false }

/-- The same with a species that needs no such permit: st. 3 only. -/
def freeSpecies : Case := { witness with permitNeeded := false }

/-- The same outside an established ground: st. 5 only. -/
def outsideGround : Case := { witness with inGround := false }

/-- The witness in words: a poacher with no authority and no permit shoots in an established ground an animal of a species that needs a permit. It is an unauthorised hunt (st. 3) and a hunt without the permit for the species (st. 5).
Six years are within the band of st. 5 and above the ceiling of st. 3, three years. -/
theorem conflict : GenuineConflict noPermit poaching :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .prison 72, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outsideGround) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := freeSpecies) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- St. 5 looked at only for unauthorised, successful hunts in established grounds. -/
def noPermitInGround : Norm Case Punishment :=
  { noPermit with scope := fun s => poaching.scope s ∧ noPermit.scope s }

/-- Then it would be the special rule. -/
theorem settled_if_only_kills_in_grounds : Settled noPermitInGround poaching :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, freeSpecies, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 3 if the graver paragraph took every case it describes. -/
def poachingIfGraverTakes : Norm Case Punishment :=
  { poaching with exceptions := [{ source := kzSource "čl. 392 st. 5", holds := noPermit.scope }] }

theorem no_collision_if_graver_takes (s : Case) : ¬ Collide noPermit poachingIfGraverTakes s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 392 st. 5. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 392 st. 5, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := noPermit.source, scope := noPermit.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonBand 24 96 f.punishment }

/-- The band of čl. 392 st. 3, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := poaching.source, scope := poaching.scope
    deontic := .duty fun _ f => f.first = false → prisonBand 6 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3481
