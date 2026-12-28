import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3651: a taxpayer strikes a tax officer to stop an inspection and injures them slightly: six months to three years (čl. 271 st. 2) vs six months to five years (čl. 272 st. 2)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with
both later acts applied in corpus/). Formalized in MH-2651. The FBiH twin is BIH-2243; the Brčko text was read on its own.

The law: 'Ko silom ili prijetnjom upotrebe sile sprečava ili nastoji spriječiti poreznog službenika u obavljanju njegove službene dužnosti, ili ko ga
na isti način prisili ili nastoji prisiliti da službenu dužnost ne obavi …' (čl. 271 st. 1); 'Ako pri počinjenju krivičnog djela iz stava 1 ovoga
člana učinilac poreznog službenika uvrijedi ili zlostavi, ili ga lako tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se kaznom zatvora od
šest mjeseci do tri godine.' (st. 2). 'Ko napadne ili ozbiljno prijeti da će napasti poreznog službenika ili lice koje poreznome službeniku pomaže u
otkrivanju i istrazi povrede poreznih propisa u Brčko distriktu …' (čl. 272 st. 1); 'Ako pri učinjenju krivičnog djela iz stava 1 ovoga člana
učinilac poreznog službenika ili lice koje poreznome službeniku pomaže lako tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se kaznom
zatvora od šest mjeseci do pet godina.' (st. 2).

Modelling choices.
* 'U otkrivanju i istrazi povrede poreznih propisa' may belong to the helper alone or to the officer too; the situation is such work, so this does not
  matter. Helpers and the officials of čl. 272 st. 5 are not modelled.
* The alternatives of the two second paragraphs are different facts, compared one by one: the injury alone in `conflict`, the paragraphs whole in
  `conflict_whole_even_then`.
* Is every force that injures the officer an attack ('napadne')? Read: no. Čl. 271 says 'silom' without naming its target, while the code says 'silu
  protiv nekog lica' where it means force against a person only (čl. 282 st. 1), and keeps 'napad' and 'sila' apart (čl. 348 st. 1: 'zajednički
  napadnu … ili da ih silom … prisile'). A door forced shut on the officer's hand obstructs by force and injures, but is not directed at the officer. The
  text does not say this expressly; on the other reading čl. 271 st. 2 prevails on the injury (`settled_if_every_injuring_force_is_attack`).
* Conduct: the punishment the court determines for the act. A statutory range bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one range
  is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping ranges would not collide.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one
  act is several. The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the
  same person, by the same blow, injures the same officer on duty; čl. 271 adds only the aim to obstruct.
  Were they two, each range would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 213, 264
  and 309 do); specialis: the conditions cross (obstruction without an attack; an attack
  without the aim to obstruct).
-/

namespace BihLaw.Findings.Bih3651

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
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- An act against a tax officer on duty, or against their work, during the discovery or investigation of a breach of tax rules; nobody provoked it
(čl. 271 st. 3, 272 st. 4). -/
structure Case where
  /-- The offender uses force, on a person or a thing (čl. 271 st. 1 'silom'). -/
  force : Bool
  /-- The offender threatens to use force (čl. 271 st. 1). -/
  threatOfForce : Bool
  /-- By it they prevent or try to prevent the officer's duty, or force or try to force the officer not to do it (čl. 271 st. 1). -/
  obstructs : Bool
  /-- The offender attacks the officer (čl. 272 st. 1 'napadne'). -/
  attacks : Bool
  /-- The offender seriously threatens to attack the officer (čl. 272 st. 1). -/
  seriousThreat : Bool
  /-- The officer is slightly injured (both articles, st. 2). -/
  slightInjury : Bool
  /-- The offender threatens with a weapon (both articles, st. 2). -/
  weaponThreat : Bool
  /-- The offender insults or ill-treats the officer (čl. 271 st. 2 only). -/
  insultsOrIllTreats : Bool
  /-- The officer is gravely injured (čl. 272 st. 3). -/
  graveInjury : Bool

/-- The offence of čl. 271 st. 1. -/
def Obstructing (s : Case) : Prop := (s.force = true ∨ s.threatOfForce = true) ∧ s.obstructs = true

/-- The offence of čl. 272 st. 1. -/
def Attacking (s : Case) : Prop := s.attacks = true ∨ s.seriousThreat = true

/-- Čl. 272 st. 2 with st. 1, quoted above, on the injury; a grave injury has its own range (st. 3). The court may impose six months to five years. -/
def attack : Norm Case Punishment :=
  { source := kzSource "čl. 272 st. 1, 2"
    scope := fun s => Attacking s ∧ s.slightInjury = true
    exceptions := [{ source := kzSource "čl. 272 st. 3", holds := fun s => Attacking s ∧ s.graveInjury = true }]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 271 st. 2 with st. 1, quoted above, on the injury. The court must stay within six months to three years. -/
def obstruction : Norm Case Punishment :=
  { source := kzSource "čl. 271 st. 1, 2"
    scope := fun s => Obstructing s ∧ s.slightInjury = true
    deontic := .duty fun _ p => prisonFromTo 6 36 p }

/-- Witness: a taxpayer strikes the officer to stop an inspection; the officer has a slight injury. -/
def witness : Case :=
  { force := true, threatOfForce := false, obstructs := true, attacks := true, seriousThreat := false, slightInjury := true,
    weaponThreat := false, insultsOrIllTreats := false, graveInjury := false }

/-- A taxpayer forces the door of the archive shut to keep the officer out, and the door hurts the officer's hand: čl. 271 only. -/
def forceOnThing : Case := { witness with attacks := false }

/-- A taxpayer strikes the officer in anger over a finding already written down: čl. 272 only. -/
def attackInAnger : Case := { witness with obstructs := false }

theorem no_grave_injury : ¬ (Attacking witness ∧ witness.graveInjury = true) := fun h => Bool.noConfusion h.2

theorem collide : Collide attack obstruction witness :=
  ⟨⟨⟨.inl rfl, rfl⟩, fun e he h => by cases List.mem_singleton.1 he; exact no_grave_injury h⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨.inl rfl, rfl⟩, rfl⟩,
    .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific attack obstruction ∧ ¬ MoreSpecific obstruction attack :=
  ⟨not_moreSpecific_of (t := attackInAnger) ⟨.inl rfl, rfl⟩ (fun h => Bool.noConfusion h.1.2),
    not_moreSpecific_of (t := forceOnThing) ⟨⟨.inl rfl, rfl⟩, rfl⟩
      (fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))⟩

/-- The witness in words: a taxpayer strikes a tax officer to stop an inspection, and the officer is slightly injured. By force they prevent the
officer's duty and injure them (čl. 271 st. 2); they attack the officer and injure them (čl. 272 st. 2). Four years of prison are allowed by the
second and above the ceiling of the first. -/
theorem conflict : GenuineConflict attack obstruction :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken: every force that injures the officer is an attack -/

/-- Čl. 271 st. 2 on the injury, if every force or threat that injures the officer were an attack or a serious threat of one. -/
def obstructionByAttack : Norm Case Punishment :=
  { obstruction with scope := fun s => obstruction.scope s ∧ Attacking s }

/-- Then čl. 271 st. 2, compared on the injury alone, is the special offence and prevails with its lower ceiling. -/
theorem settled_if_every_injuring_force_is_attack : Settled obstructionByAttack attack :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, h.1.2⟩, attackInAnger, ⟨.inl rfl, rfl⟩, fun h => Bool.noConfusion h.1.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 272 st. 2 whole: injury or a threat with a weapon. -/
def attackWhole : Norm Case Punishment :=
  { attack with scope := fun s => Attacking s ∧ (s.slightInjury = true ∨ s.weaponThreat = true) }

/-- Čl. 271 st. 2 whole, if every force that injures were an attack: insult and ill-treatment are left as they are. -/
def obstructionWhole : Norm Case Punishment :=
  { obstruction with
    scope := fun s => Obstructing s ∧ (s.slightInjury = true ∨ s.weaponThreat = true ∨ s.insultsOrIllTreats = true) ∧
      (s.slightInjury = true → Attacking s) }

/-- The offender forces the door shut, which hurts nobody, and insults the officer outside: čl. 271 st. 2 only. -/
def insulted : Case := { witness with attacks := false, slightInjury := false, insultsOrIllTreats := true }

/-- Compared whole, the paragraphs cross even then, because čl. 272 st. 2 knows no insult. -/
theorem conflict_whole_even_then : GenuineConflict attackWhole obstructionWhole :=
  ⟨witness,
    ⟨⟨⟨.inl rfl, .inl rfl⟩, fun e he h => by cases List.mem_singleton.1 he; exact no_grave_injury h⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨.inl rfl, rfl⟩, .inl rfl, fun _ => .inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := attackInAnger) ⟨.inl rfl, .inl rfl⟩ (fun h => Bool.noConfusion h.1.2))
      (not_moreSpecific_of (t := insulted) ⟨⟨.inl rfl, rfl⟩, .inr (.inr rfl), fun h => Bool.noConfusion h⟩
        (fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 272 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The range of čl. 272 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := attack.source
    scope := attack.scope
    exceptions := attack.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The range of čl. 271 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := obstruction.source
    scope := obstruction.scope
    exceptions := obstruction.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3651
