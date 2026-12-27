import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3477: the person responsible for safety at work who breaks the safety rules and endangers a worker's life: a fine or up to one year (čl. 214 st. 1) vs one to five years (čl. 396 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26; the text composed in corpus/ from the gazettes, no official consolidated text). Formalized in MH-2467.

The law: 'Lice odgovorno za preduzimanje mjera zaštite na radu koje se svjesno ne pridržava zakona ili drugih propisa o mjerama zaštite na radu usljed čega nastupi opasnost za život ili
zdravlje radnika, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.' (čl. 214 st. 1). 'Kaznom iz stava 1. ovog člana kazniće se i lice koje je odgovorno za preduzimanje
mjera zaštite na radu u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi, koje ne postavi zaštitne uređaje ili ih ne održava u ispravnom stanju, ili ih
u slučaju potrebe ne stavi u funkciju, ili uopšte ne postupa po propisima o mjerama zaštite na radu i tako prouzrokuje opasnost za život ljudi ili imovinu većih razmjera.' (čl. 396
st. 2; st. 1: 'kaznom zatvora od jedne do pet godina').

Modelling choices.
* Person: the same in both, the one responsible for measures of safety at work; the situation takes it as given.
* Intent. Čl. 396 st. 2 needs intent as to the danger too, since negligence is its st. 3 (čl. 28 st. 2). Čl. 214 asks for a knowing breach ('svjesno') and only for a danger that comes of it.
  The witness knows the rule, foresees the danger and accepts it (čl. 32 st. 3), so it meets both on any reading, and the comparison does not use the difference.
* Danger. Čl. 214: the life or health of a worker. Čl. 396 st. 2: the life of people, workers included, or property of large extent. The two dangers of čl. 214 are different facts; so are
  those of čl. 396. The conditions cross even when only the danger to life is compared (`conflict_life_only`): a visitor endangered at a site is a case of čl. 396 alone; a worker endangered
  where no works are carried out (a driver sent out in a van without brakes) is a case of čl. 214 alone.
* Place. 'Mjesta gdje se obavljaju radovi', after mines, factories and building sites, are read as places where works are carried out. The Zakon o zaštiti na radu (Službeni glasnik Republike
  Srpske 1/08, 13/10) čl. 2 tač. g reaches further with its 'radno mjesto' ('… objektima, uređajima, saobraćajnim sredstvima i sl.'), and čl. 214 has no words on the place at all.
  With every place of work inside čl. 396 and only danger to life compared, čl. 214 would be the narrower rule and prevail: `settled_if_life_only_everywhere`. This is the main doubt of the
  finding. Not taken: it needs both steps, and it would leave a worker's life on a building site with the mildest band while danger to machines there has one to five years.
* Grave injury, death or damage of very large extent has its own bands (čl. 396 st. 4, 5): an exception of čl. 396 st. 2.
* One offence: the same person, the same breach and the same danger to the same workers. Čl. 214 stands among the offences against rights from work, čl. 396 among those against general
  safety; the chapter decides nothing alone, and neither article names a harm present in the witness that the other leaves out.
* Mitigation (čl. 53, 54) lowers floors only; the sentence of the witness is above a ceiling.
* Conduct: the punishment determined for the act. A band is read as a permission for the court to choose within it and a duty to stay within it (čl. 52 st. 1:
  'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* One offence described twice, or two (čl. 56 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two,
  each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two, and neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3477

/-- Conduct: the main punishment determined for the act (one only, čl. 44 st. 4). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The person responsible for measures of safety at work acts with intent. -/
structure Case where
  /-- Protective devices are not put up, kept in order or used when needed, or other rules on safety at work are not followed (čl. 396 st. 2; čl. 214 st. 1 'zakona ili drugih propisa'). -/
  safetyBreach : Bool
  /-- The breach is knowing ('svjesno', čl. 214 st. 1). -/
  knowing : Bool
  /-- 'u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi' (čl. 396 st. 2). -/
  placeOfWorks : Bool
  /-- Danger to a worker's life. -/
  workerLife : Bool
  /-- Danger to a worker's health (čl. 214 st. 1 only). -/
  workerHealth : Bool
  /-- Danger to the life of others than workers (čl. 396 st. 2 only). -/
  otherLife : Bool
  /-- Danger to property of large extent (čl. 396 st. 2 only). -/
  largeProperty : Bool
  /-- Grave injury, death or property damage of very large extent came of it (čl. 396 st. 4, 5). -/
  graverOutcome : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 214 st. 1. -/
def WorkerEndangered (s : Case) : Prop :=
  s.safetyBreach = true ∧ s.knowing = true ∧ (s.workerLife = true ∨ s.workerHealth = true)

/-- The conditions of čl. 396 st. 2. -/
def UnsafeWorks (s : Case) : Prop :=
  s.safetyBreach = true ∧ s.placeOfWorks = true ∧ ((s.workerLife = true ∨ s.otherLife = true) ∨ s.largeProperty = true)

/-- Čl. 396 st. 4 and 5: 'nastupila teška tjelesna povreda jednog ili više lica ili imovinska šteta velikih razmjera', 'nastupila smrt jednog ili više lica'. -/
def graver : Exception Case := { source := kzSource "čl. 396 st. 4, 5", holds := fun s => s.graverOutcome = true }

/-- Čl. 396 st. 2, quoted above. The court may impose the penalty of st. 1: one to five years. -/
def works396 : Norm Case Punishment :=
  { source := kzSource "čl. 396 st. 2, st. 1"
    scope := UnsafeWorks
    exceptions := [graver]
    deontic := .permission fun _ p => prisonFromTo 12 60 p }

/-- Čl. 214 st. 1, quoted above. The court must stay with a fine or up to one year. -/
def worker214 : Norm Case Punishment :=
  { source := kzSource "čl. 214 st. 1"
    scope := WorkerEndangered
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: the person responsible for safety on a building site knowingly sends workers into a deep trench without support and accepts that it may bury them; nobody is hurt. -/
def witness : Case :=
  { safetyBreach := true, knowing := true, placeOfWorks := true, workerLife := true, workerHealth := true, otherLife := false, largeProperty := false,
    graverOutcome := false }

/-- A driver is sent out in a van known to have no brakes: čl. 214 only. -/
def driver : Case := { witness with placeOfWorks := false }

/-- An open pit at the site endangers visitors and no worker: čl. 396 only. -/
def visitors : Case := { witness with workerLife := false, workerHealth := false, otherLife := true }

theorem applies396 : works396.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl (Or.inl rfl)⟩, ?_⟩
  simp [works396, graver, witness]

theorem collide : Collide works396 worker214 witness :=
  ⟨applies396, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: the person responsible for safety on a building site knowingly has workers dig a deep trench without support, so that their lives are in danger; nobody is hurt.
It is a knowing breach of the rules on safety at work that endangers workers (čl. 214 st. 1), at a building site (čl. 396 st. 2). Three years are allowed by čl. 396 and above the
ceiling of čl. 214. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict works396 worker214 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := visitors) ⟨rfl, rfl, Or.inl (Or.inr rfl)⟩ (fun h => h.2.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (not_moreSpecific_of (t := driver) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Only the danger to life compared -/

/-- Čl. 396 st. 2 for danger to life. -/
def works396Life : Norm Case Punishment :=
  { works396 with scope := fun s => s.safetyBreach = true ∧ s.placeOfWorks = true ∧ (s.workerLife = true ∨ s.otherLife = true) }

/-- Čl. 214 st. 1 for danger to life. -/
def worker214Life : Norm Case Punishment :=
  { worker214 with scope := fun s => s.safetyBreach = true ∧ s.knowing = true ∧ s.workerLife = true }

/-- The conditions still cross, by the place and by whose life is in danger. -/
theorem conflict_life_only : GenuineConflict works396Life worker214Life :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, applies396.2⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := visitors) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := driver) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 396 st. 2 for danger to life, at any place where someone works. -/
def works396LifeEverywhere : Norm Case Punishment :=
  { works396 with scope := fun s => s.safetyBreach = true ∧ (s.workerLife = true ∨ s.otherLife = true) }

/-- Not taken, the main doubt: with only the danger to life compared and every place of work inside čl. 396 st. 2, čl. 214 st. 1 is the special rule and prevails. -/
theorem settled_if_life_only_everywhere : Settled worker214Life works396LifeEverywhere :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2.2⟩, visitors, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za
svako od tih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `works396`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `works396`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := works396.source
    scope := works396.scope
    exceptions := works396.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 60 f.punishment }

/-- `worker214`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := worker214.source
    scope := worker214.scope
    exceptions := worker214.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3477
