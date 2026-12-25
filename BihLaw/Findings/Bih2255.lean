import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2255: stopping a public authority's computer system by unauthorised access: a fine or up to three years (čl. 396) vs three months to five years (čl. 393 st. 4). Rejected: čl. 396 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1622.

The law: 'Ko neovlašćenim pristupom u sustav ili mrežu elektronske obrade podataka izazove zastoj ili poremeti rad tog sustava ili mreže, kaznit će se novčanom kaznom ili kaznom
zatvora do tri godine.' (čl. 396). 'Kaznom iz stava 2. ovog člana kaznit će se ko onemogući ili oteža rad ili korišćenje računalnog sustava …' (čl. 393 st. 3); 'Ako je krivično
djelo iz st. od 1. do 3. ovog člana učinjeno u odnosu na računalni sustav, podatak ili program organa vlasti, javne službe, javne ustanove ili privrednog društva od
posebnog javnog interesa, ili je prouzrokovana znatna šteta, kaznit će se kaznom zatvora od tri mjeseca do pet godina.' (st. 4).

Modelling choices.
* 'Izazove zastoj ili poremeti rad' (čl. 396) and 'onemogući ili oteža rad' (čl. 393 st. 3) are read as the same result.
* Every case of čl. 396 is a case of čl. 393 st. 3: who stops or disturbs a system by unauthorised access prevents or hinders its work. Čl. 393 st. 3 asks for no
  means, so it also reaches one who floods the system from outside.
* St. 4 of čl. 393 is no offence of its own: it grades 'krivično djelo iz st. od 1. do 3. ovog člana' by whose system it is and by the damage. So čl. 393 is one rule here
  with a band that rises, and čl. 396, strictly narrower than st. 3, displaces it also over a public system. Čl. 396 has its own single band; whose system it was
  weighs within it (čl. 49). BIH-2261 is decided the same way on the same words ('krivičnim djelom iz stava 1.').
* Not taken: st. 4 compared alone, as if it did not build on st. 3. Then the conditions would cross: `conflict_if_st4_alone`, `conflict_fine_if_st4_alone`.
* The result, a milder ceiling for an intruder who stops an authority's system than for one who floods it, is a matter for the legislator, not a contradiction.
* One offence described twice, or two? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person by the
  same act stops the same system. Unauthorised access is in čl. 396 the means, not a second harm; the public system in čl. 393 st. 4 is the same object, more closely
  described. Were they two, nothing would collide either: `no_collision_if_two`.
* Damage over 500,000 KM done with the aim of čl. 398 falls under that article, special to both; left out of the situation.
* Mitigation (čl. 50, 51 st. 1 tač. e) lowers the floor of čl. 393 st. 4 to 30 days of prison, never to a fine, and lifts no ceiling.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide. Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence.
-/

namespace BihLaw.Findings.Bih2255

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

/-- A person interferes with a computer system or network; not a case of čl. 398. -/
structure Case where
  /-- The interference is by unauthorised access to the system or network (čl. 396). -/
  byUnauthorisedAccess : Bool
  /-- Its work is stopped or disturbed (čl. 396; čl. 393 st. 3). -/
  workStoppedOrDisturbed : Bool
  /-- It is a system of an authority, a public service or institution or a company of special public interest (čl. 393 st. 4). -/
  publicSystem : Bool
  /-- Substantial damage was caused (čl. 393 st. 4). -/
  substantialDamage : Bool
  deriving Repr

/-- Čl. 396, quoted above. The court must stay with a fine or up to three years. -/
def stoppageByAccess : Norm Case Punishment :=
  { source := kzSource "čl. 396"
    scope := fun s => s.byUnauthorisedAccess = true ∧ s.workStoppedOrDisturbed = true
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 393 st. 3 and 4, quoted above: hindering the work of a system, with a band that rises in the cases of st. 4. The court may choose within it. -/
def hindering : Norm Case Punishment :=
  { source := kzSource "čl. 393 st. 3, st. 4"
    scope := fun s => s.workStoppedOrDisturbed = true
    deontic := .permission fun s p =>
      ((s.publicSystem = true ∨ s.substantialDamage = true) ∧ prisonFromTo 3 60 p) ∨
        (s.publicSystem = false ∧ s.substantialDamage = false ∧ fineOrPrisonTo 36 p) }

/-- Witness: an intruder brings a municipality's system to a stop. -/
def witness : Case :=
  { byUnauthorisedAccess := true, workStoppedOrDisturbed := true, publicSystem := true, substantialDamage := false }

/-- The same in a bakery's system, with slight damage: čl. 396 only (beside the basic form of čl. 393 st. 3). -/
def privateSystem : Case := { witness with publicSystem := false }

/-- The municipality's system is flooded with requests from outside, without access: čl. 393 only. -/
def floodedFromOutside : Case := { witness with byUnauthorisedAccess := false }

/-- Both articles govern the witness and their bands differ: four years are within čl. 393 st. 4 and above čl. 396. -/
theorem collide : Collide hindering stoppageByAccess witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 48, Or.inl ⟨Or.inl rfl, by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every case of čl. 396 is a case of čl. 393 st. 3, and the flood from outside falls under čl. 393 alone: čl. 396 is the special rule and prevails. -/
theorem settled : Settled stoppageByAccess hindering :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, floodedFromOutside, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict hindering stoppageByAccess :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken: st. 4 compared alone -/

/-- Čl. 393 st. 4 as a rule of its own, apart from the offence it grades. The court may impose three months to five years. -/
def graverHindering : Norm Case Punishment :=
  { source := kzSource "čl. 393 st. 3, st. 4"
    scope := fun s => s.workStoppedOrDisturbed = true ∧ (s.publicSystem = true ∨ s.substantialDamage = true)
    deontic := .permission fun _ p => prisonFromTo 3 60 p }

theorem not_narrower : ¬ MoreSpecific graverHindering stoppageByAccess ∧ ¬ MoreSpecific stoppageByAccess graverHindering :=
  ⟨not_moreSpecific_of (t := floodedFromOutside) ⟨rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := privateSystem) ⟨rfl, rfl⟩
      (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))⟩

/-- Then the conditions would cross (a private system; a flood from outside) and nothing would order the bands. -/
theorem conflict_if_st4_alone : GenuineConflict graverHindering stoppageByAccess :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 396 as what the court may impose. -/
def stoppageMay : Norm Case Punishment := { stoppageByAccess with deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 393 st. 4 as the band the court must keep, its floor brought to 30 days as mitigation allows. -/
def graverMust : Norm Case Punishment := { graverHindering with deontic := .duty fun _ p => prisonFromTo 1 60 p }

/-- A fine is allowed by čl. 396 and never by čl. 393 st. 4, even with mitigation. -/
theorem conflict_fine_if_st4_alone : GenuineConflict stoppageMay graverMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 393 st. 4. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 393 st. 4, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := graverHindering.source
    scope := graverHindering.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 60 f.punishment }

/-- The band of čl. 396, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := stoppageByAccess.source
    scope := stoppageByAccess.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2255
