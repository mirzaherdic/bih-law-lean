import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2243: a taxpayer strikes a tax officer to stop an inspection and injures them slightly: six months to three years (čl. 277 st. 2) vs six months to five years (čl. 278 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1612.

The law: 'Ko silom ili prijetnjom upotrebe sile sprečava ili nastoji spriječiti poreznog službenika u obavljanju njegove službene dužnosti, ili ko ga na isti način
prisili ili nastoji prisiliti da službenu funkcija ne obavi …' (čl. 277 st. 1); 'Ako pri učinjenju krivičnog djela iz stava 1. ovog člana učinitelj poreznog službenika
uvrijedi ili zlostavi, ili ga lahko tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se kaznom zatvora od šest mjeseci do tri godine.' (st. 2).
'Ko napadne ili ozbiljno prijeti da će napasti poreznog službenika ili osobu koja poreznom službeniku pomaže …' (čl. 278 st. 1); 'Ako pri učinjenju krivičnog
djela iz stava 1. ovog člana učinitelj poreznog službenika ili osobu koja poreznom službeniku pomaže lahko tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se
kaznom zatvora od šest mjeseci do pet godina.' (st. 2).

Modelling choices.
* Situation: a tax officer on duty suffers a slight bodily injury from an act done against the officer or their work. The other alternatives of čl. 277 st. 2 (insult,
  ill-treatment, a threat with a weapon) and of čl. 278 st. 2 are different facts, compared one by one (MH-1247), and are left out of both norms alike: `slightInjury`
  is a condition of both. A grievous injury (čl. 278 st. 3) is another case.
* Is every force that injures the officer an attack ('napadne')? Read: no. Čl. 277 says 'silom' without naming its target, while the KZ says 'silu protiv neke osobe' where it
  means only force against a person (čl. 288 st. 1, 289 st. 1). Force on a thing, such as a door forced shut on the officer's hand or a file torn away, can
  prevent the inspection and injure without being directed at the officer. The KZ also keeps 'napad' and 'sila' apart (čl. 354: 'zajednički napadnu … ili da ih silom … prinude').
* On the other reading čl. 277 st. 2 is strictly narrower on the injury (it adds the aim to obstruct) and settles the case with its lower maximum:
  `settled_if_every_injuring_force_is_attack`. The text does not decide this expressly; the finding rests on the reading above.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month, and the general maximum of 20 years; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person, by the same blow, harms the same officer on duty. Čl. 277 adds only the aim to obstruct; the injury and the officer's duty are in both articles.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do). The conditions cross, so specialis does not order them either: čl. 277 needs obstruction but no attack on the person; čl. 278 needs an attack but no aim to obstruct.
-/

namespace BihLaw.Findings.Bih2243

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- An act by which a tax officer on duty is or may be injured. -/
structure Case where
  /-- The offender uses force, on a person or a thing (čl. 277 st. 1 'silom'). -/
  force : Bool
  /-- The offender threatens to use force (čl. 277 st. 1). -/
  threatOfForce : Bool
  /-- By it they prevent or try to prevent the officer's duty, or force or try to force the officer not to do it (čl. 277 st. 1). -/
  obstructs : Bool
  /-- The offender attacks the officer (čl. 278 st. 1 'napadne'). -/
  attacks : Bool
  /-- The offender seriously threatens to attack the officer (čl. 278 st. 1). -/
  seriousThreat : Bool
  /-- In doing so they injure the officer slightly (both articles, st. 2). -/
  slightInjury : Bool

/-- Čl. 278 st. 2 with st. 1, quoted above. The court may impose six months to five years. -/
def attack : Norm Case Punishment :=
  { source := kzSource "čl. 278 st. 1, 2"
    scope := fun s => (s.attacks = true ∨ s.seriousThreat = true) ∧ s.slightInjury = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 277 st. 2 with st. 1, quoted above. The court must stay within six months to three years. -/
def obstruction : Norm Case Punishment :=
  { source := kzSource "čl. 277 st. 1, 2"
    scope := fun s => (s.force = true ∨ s.threatOfForce = true) ∧ s.obstructs = true ∧ s.slightInjury = true
    deontic := .duty fun _ p => prisonFromTo 6 36 p }

/-- Witness: a taxpayer strikes the officer to stop an inspection; the officer has a slight injury. -/
def witness : Case :=
  { force := true, threatOfForce := false, obstructs := true, attacks := true, seriousThreat := false, slightInjury := true }

/-- A taxpayer forces the door of the archive shut to keep the officer out, and the door hurts the officer's hand: čl. 277 only. -/
def forceOnThing : Case := { witness with attacks := false }

/-- A taxpayer strikes the officer in anger over a finished inspection: čl. 278 only. -/
def attackInAnger : Case := { witness with obstructs := false }

theorem collide : Collide attack obstruction witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨.inl rfl, rfl, rfl⟩,
    .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific attack obstruction ∧ ¬ MoreSpecific obstruction attack :=
  ⟨not_moreSpecific_of (t := attackInAnger) ⟨.inl rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := forceOnThing) ⟨.inl rfl, rfl, rfl⟩
      (fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))⟩

/-- The witness in words: a taxpayer strikes a tax officer to stop an inspection, and the officer is slightly injured. By force they prevent the officer's duty and
injure them (čl. 277 st. 2); they attack the officer and injure them (čl. 278 st. 2). Four years of prison are allowed by the second and above the ceiling of the first. -/
theorem conflict : GenuineConflict attack obstruction :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken -/

/-- Čl. 277 st. 2 if every force or threat that injures the officer were an attack or a serious threat of one. -/
def obstructionByAttack : Norm Case Punishment :=
  { obstruction with scope := fun s => obstruction.scope s ∧ (s.attacks = true ∨ s.seriousThreat = true) }

/-- Then čl. 277 st. 2 is the special offence and prevails. -/
theorem settled_if_every_injuring_force_is_attack : Settled obstructionByAttack attack :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, h.1.2.2⟩, attackInAnger, ⟨.inl rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 278 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 278 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := attack.source
    scope := attack.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The band of čl. 277 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := obstruction.source
    scope := obstruction.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2243
