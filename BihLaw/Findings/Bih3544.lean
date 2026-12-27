import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3544: the person responsible for a building site who breaks safety rules and endangers lives: six months to five years (čl. 395 st. 1) vs one to five years (čl. 396 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26; the text composed in corpus/ from the gazettes, no official consolidated text). Formalized in MH-2467.

The law: 'Odgovorno lice koje pri projektovanju, rukovođenju, nadzoru ili izvođenju građevinskih radova, gradnji mostova ili puteva ili kakvoj drugoj gradnji, postupi suprotno propisima ili
opštepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg obima, kazniće se kaznom zatvora od šest mjeseci do pet godina.' (čl. 395 st. 1).
'Kaznom iz stava 1. ovog člana kazniće se i lice koje je odgovorno za preduzimanje mjera zaštite na radu u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi,
koje ne postavi zaštitne uređaje ili ih ne održava u ispravnom stanju, ili ih u slučaju potrebe ne stavi u funkciju, ili uopšte ne postupa po propisima o mjerama zaštite na radu i tako
prouzrokuje opasnost za život ljudi ili imovinu većih razmjera.' (čl. 396 st. 2; st. 1: 'kaznom zatvora od jedne do pet godina').

Modelling choices (the like pair of the FBiH code is BIH-2264; there the floors lie the other way round).
* Person. Čl. 395 names the 'odgovorno lice' (čl. 123 st. 1 tač. 6), čl. 396 st. 2 the one responsible for measures of safety at work. They need not be one person; the witness is both.
* Intent as to the breach and the danger: negligence has its own bands (čl. 395 st. 2, čl. 396 st. 3).
* The rule broken. The finding does not rest on 'propisi' in čl. 395 taking in every rule on safety at work: the witness breaks rules of building that are themselves such measures. The Zakon o
  uređenju prostora i građenju (Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19) čl. 117 st. 1 tač. đ
  orders the contractor to take measures 'за безбједност радника', and čl. 137 st. 7 that temporary structures and equipment of a site 'морају бити стабилни и одговарати прописаним условима …
  заштите на раду'. A structure against the collapse of deep trenches is a means of work under the Zakon o zaštiti na radu čl. 2 tač. đ (4).
* Specialty. The conditions cross: čl. 395 covers only building, but every rule of it, the design included, and danger to the body; čl. 396 st. 2 every place of works, but only safety at work.
  If only breaches of safety at work were compared, čl. 395 would be the narrower rule and prevail (`settled_if_only_site_safety`). Not taken: a mistake in a design breaks no measure of
  safety at work. Čl. 396 st. 2 names building sites itself, so building is no unwritten exception of it.
* Exceptions: čl. 395 st. 3 to 5 (grave injury, death, a gain or damage over 10 000 KM), čl. 396 st. 4, 5 (grave injury, death, damage of very large extent).
* Mitigation (čl. 53; čl. 54 st. 1 tač. 6) brings the floor of one year down to three months: the witness has no ground for it.
* Only the floors differ: a sentence of one year or more meets both. The conflict is about sentences from six months to under one year.
* One offence: the same person, the same omission, the same danger to the same workers, in one chapter.
* Conduct: the punishment determined for the act. A band is read as a permission for the court to choose within it and a duty to stay within it (čl. 52 st. 1:
  'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* One offence described twice, or two (čl. 56 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two,
  each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two, and neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3544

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

/-- A person answers for building works or for safety at work and breaks rules with intent, causing danger. -/
structure Case where
  /-- 'Odgovorno lice' in the design, direction, supervision or carrying out of building works (čl. 395 st. 1). -/
  answersForBuilding : Bool
  /-- 'Lice koje je odgovorno za preduzimanje mjera zaštite na radu' (čl. 396 st. 2). -/
  answersForSafety : Bool
  /-- Regulations or generally recognised technical rules of building are broken in it (čl. 395 st. 1). -/
  buildingRuleBreach : Bool
  /-- 'u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi' (čl. 396 st. 2). -/
  placeOfWorks : Bool
  /-- Protective devices are not put up, kept in order or used, or other rules on safety at work are not followed (čl. 396 st. 2). -/
  safetyBreach : Bool
  /-- Danger to the life of people or to property of large extent (both articles). -/
  dangerLifeOrProperty : Bool
  /-- Danger to the body of people (čl. 395 st. 1 only). -/
  dangerBody : Bool
  /-- Grave injury or death came of it (čl. 395 st. 3, 4; čl. 396 st. 4, 5). -/
  injuryOrDeath : Bool
  /-- The gain obtained or damage caused, in KM (čl. 395 st. 5). -/
  gainOrDamage : Nat
  /-- 'imovinska šteta velikih razmjera' (čl. 396 st. 4). -/
  veryLargeDamage : Bool
  /-- A ground for mitigation (čl. 53). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 395 st. 1. -/
def UnsafeBuilding (s : Case) : Prop :=
  s.answersForBuilding = true ∧ s.buildingRuleBreach = true ∧ (s.dangerLifeOrProperty = true ∨ s.dangerBody = true)

/-- The conditions of čl. 396 st. 2. -/
def UnsafeWorks (s : Case) : Prop :=
  s.answersForSafety = true ∧ s.placeOfWorks = true ∧ s.safetyBreach = true ∧ s.dangerLifeOrProperty = true

/-- Čl. 395 st. 3 and 4: grave injury, death. -/
def injury395 : Exception Case := { source := kzSource "čl. 395 st. 3, 4", holds := fun s => s.injuryOrDeath = true }

/-- Čl. 395 st. 5: 'protivpravna imovinska korist ili je prouzrokovana šteta koja prelazi iznos od 10.000 KM'. -/
def amount395 : Exception Case := { source := kzSource "čl. 395 st. 5", holds := fun s => 10000 < s.gainOrDamage }

/-- Čl. 396 st. 4 and 5: grave injury, damage of very large extent, death. -/
def graver396 : Exception Case := { source := kzSource "čl. 396 st. 4, 5", holds := fun s => s.injuryOrDeath = true ∨ s.veryLargeDamage = true }

/-- Čl. 395 st. 1, quoted above. The court may impose six months to five years. -/
def building395 : Norm Case Punishment :=
  { source := kzSource "čl. 395 st. 1"
    scope := UnsafeBuilding
    exceptions := [injury395, amount395]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 396 st. 2, quoted above. The court must stay within the penalty of st. 1, one to five years; with mitigation the floor is three months. -/
def works396 : Norm Case Punishment :=
  { source := kzSource "čl. 396 st. 2, st. 1"
    scope := UnsafeWorks
    exceptions := [graver396]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 3 else 12) 60 p }

/-- Witness: the manager of a small site, who also answers for safety at work there, knowingly has a deep trench dug without support; nobody is hurt, nothing is damaged, no mitigation. -/
def witness : Case :=
  { answersForBuilding := true, answersForSafety := true, buildingRuleBreach := true, placeOfWorks := true, safetyBreach := true, dangerLifeOrProperty := true,
    dangerBody := true, injuryOrDeath := false, gainOrDamage := 0, veryLargeDamage := false, mitigated := false }

/-- A factory runs a press without its guard: čl. 396 only. -/
def factory : Case := { witness with answersForBuilding := false, buildingRuleBreach := false }

/-- A designer miscalculates a roof against the technical rules: čl. 395 only. -/
def design : Case := { witness with answersForSafety := false, placeOfWorks := false, safetyBreach := false }

theorem collide : Collide building395 works396 witness := by
  refine ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, .prison 8, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩
  · simp [building395, injury395, amount395, witness]
  · simp [works396, graver396, witness]

/-- The witness in words: the manager of a building site, who also answers for safety at work there, knowingly has a deep trench dug without support, so that the workers' lives are in
danger; nobody is hurt and there are no mitigating circumstances. Building works are directed against the regulations (čl. 395 st. 1), and measures of safety at work are not taken at a
building site (čl. 396 st. 2). Eight months are allowed by the first and below the floor of the second. -/
theorem conflict : GenuineConflict building395 works396 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := design) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := factory) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading that would order the two articles -/

/-- Čl. 395 st. 1 cut down to breaches of safety at work on the site by the one who answers for it. -/
def siteSafetyOnly : Norm Case Punishment :=
  { building395 with scope := fun s => UnsafeBuilding s ∧ UnsafeWorks s }

/-- Not taken: so cut down, čl. 395 st. 1 is the special rule and prevails. -/
theorem settled_if_only_site_safety : Settled siteSafetyOnly works396 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, factory, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za
svako od tih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `building395`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `building395`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := building395.source
    scope := building395.scope
    exceptions := building395.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- `works396`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := works396.source
    scope := works396.scope
    exceptions := works396.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 3 else 12) 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3544
