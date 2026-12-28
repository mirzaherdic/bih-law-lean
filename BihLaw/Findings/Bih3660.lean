import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3660: a drunk driver who by negligence endangers traffic and causes damage over 5,000 KM: up to three years (čl. 326 st. 3) vs a fine or up to one year (čl. 327 st. 2)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with 3/24 and 14/24 applied in corpus/). Formalized in MH-2646.

The law: 'Učesnik u saobraćaju na putevima koji se ne pridržava saobraćajnih propisa i time tako ugrozi javni saobraćaj da dovede u opasnost život ljudi ili imovinu većih razmjera, pa zbog toga
kod drugoga nastupi teška tjelesna ozljeda ili imovinska šteta preko 5000 KM, kaznit će se kaznom zatvora do pet godina.' (čl. 326 st. 1); by negligence, up to three years (st. 3). 'Ko pod
uticajem alkohola ili drugih omamljujućih sredstava upravlja motornim vozilom, iako je zbog toga očito nesposoban za sigurnu vožnju i time tako ugrozi javni saobraćaj na putevima da dovede
u opasnost život ili tijelo ljudi ili imovinu većeg obima, kaznit će se kaznom zatvora do tri godine.' (čl. 327 st. 1); by negligence, a fine or up to one year (st. 2).

Modelling choices.
* Situation: road traffic, so čl. 326 st. 2 is left out. Death and 'imovinska šteta velikih razmjera' are left out for both articles: čl. 330 gives one band there for both. The law gives
  no figure for such damage; 6,000 KM, just over the 5,000 KM of čl. 326 st. 1, cannot be meant, or that paragraph would have no case of its own.
* Grievous injury. Unlike the FBiH code, čl. 326 st. 1 has it in its basic form, while for čl. 327 it leads to čl. 330 st. 1 and 3 (six months to five years): an `Exception` of čl. 327. The
  witness hurts nobody.
* Driving drunk may itself be the breach of traffic rules čl. 326 asks for. The finding does not need that: the witness also runs a red light.
* Specialty. The conditions cross: čl. 326 needs the injury or the damage, čl. 327 the unfitness. Two readings would order them, neither in the text: čl. 327 takes every drunk driver out of
  čl. 326 (`not_genuine_if_drunk_special`), so that being drunk would lower the maximum; or čl. 326 takes in the danger of čl. 327 (`not_genuine_if_damage_consumes`). Čl. 330 lists the
  offences of both articles side by side and says neither.
* One offence: one drive, one danger to the same people. Only čl. 326 adds a harm (the damage); čl. 327 adds the driver's state.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment determined for the act. A statutory band is a permission for the court to choose within it and a duty to stay within it (čl. 49 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'), as in BIH-0096. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days and maximum of 20 years (čl. 43 st. 1), written as 1 and 240 months; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other.
-/

namespace BihLaw.Findings.Bih3660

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
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A driver of a motor vehicle endangers road traffic. Damage in KM. -/
structure Case where
  /-- 'ne pridržava saobraćajnih propisa' (čl. 326 st. 1), and the danger comes of it. -/
  breach : Bool
  /-- Plainly unfit for safe driving because of alcohol or another drug, and the danger comes of it (čl. 327 st. 1). -/
  drunk : Bool
  /-- The life of people, or property of larger extent, was endangered (both articles). -/
  dangerLifeOrProperty : Bool
  /-- The body of people was endangered (čl. 327 st. 1 only). -/
  dangerBody : Bool
  /-- Another person was grievously injured (čl. 326 st. 1; čl. 330 st. 1, 3 for čl. 327). -/
  grievousInjury : Bool
  /-- The property damage to another (čl. 326 st. 1). -/
  damageToOther : Nat
  /-- Done by negligence (čl. 326 st. 3, čl. 327 st. 2), otherwise with intent. -/
  negligent : Bool
  deriving DecidableEq, Repr

/-- The act of čl. 326 st. 1. -/
def Endangering (s : Case) : Prop :=
  s.breach = true ∧ s.dangerLifeOrProperty = true ∧ (s.grievousInjury = true ∨ 5000 < s.damageToOther)

/-- The act of čl. 327 st. 1. -/
def DrunkEndangering (s : Case) : Prop := s.drunk = true ∧ (s.dangerLifeOrProperty = true ∨ s.dangerBody = true)

/-- Čl. 330 st. 1 and 3: 'Ako je krivičnim djelom iz … člana 327 stava 2 … prouzrokovana teška tjelesna ozljeda nekog lica …, … od šest mjeseci do pet godina.' -/
def graver330 : Exception Case := { source := kzSource "čl. 330 st. 1, 3", holds := fun s => s.grievousInjury = true }

/-- Čl. 326 st. 3 with st. 1, quoted above. The court may impose prison up to three years. -/
def traffic326 : Norm Case Punishment :=
  { source := kzSource "čl. 326 st. 1, 3"
    scope := fun s => Endangering s ∧ s.negligent = true
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- Čl. 327 st. 2 with st. 1, quoted above. The court must stay within a fine or up to one year. -/
def drunk327 : Norm Case Punishment :=
  { source := kzSource "čl. 327 st. 1, 2"
    scope := fun s => DrunkEndangering s ∧ s.negligent = true
    exceptions := [graver330]
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a driver plainly unfit through alcohol carelessly runs a red light, endangers lives and wrecks another's car: 6,000 KM of damage, nobody hurt. -/
def witness : Case :=
  { breach := true, drunk := true, dangerLifeOrProperty := true, dangerBody := true, grievousInjury := false, damageToOther := 6000, negligent := true }

/-- The same without damage: čl. 327 only. -/
def noDamage : Case := { witness with damageToOther := 0 }

/-- The same by a sober driver: čl. 326 only. -/
def sober : Case := { witness with drunk := false }

theorem not_graver {s : Case} (h : s.grievousInjury = false) : ∀ e ∈ [graver330], ¬ e.holds s := by
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (h.symm.trans hs)

/-- Without injury or damage over 5,000 KM the act of čl. 326 st. 1 is missing. -/
theorem noDamage_not (n : Bool) : ¬ Endangering { noDamage with negligent := n } :=
  fun h => h.2.2.elim (fun h => Bool.noConfusion h) (fun h => absurd (show 5000 < 0 from h) (by decide))

/-- The witness in words: a driver plainly unfit through alcohol carelessly runs a red light, endangers people's lives and damages another's car by 6,000 KM; nobody is hurt. Both
čl. 326 st. 3 and čl. 327 st. 2 describe it. Two years are allowed by the first and above the ceiling of the second. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict traffic326 drunk327 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, .inr (by decide)⟩, rfl⟩, ⟨⟨⟨rfl, .inl rfl⟩, rfl⟩, not_graver rfl⟩,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sober) ⟨⟨rfl, rfl, .inr (by decide)⟩, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := noDamage) ⟨⟨rfl, .inl rfl⟩, rfl⟩ (fun h => noDamage_not true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The intentional forms: up to five years (čl. 326 st. 1) against up to three (čl. 327 st. 1) -/

/-- Čl. 326 st. 1, quoted above. The court may impose prison up to five years. -/
def traffic326Intent : Norm Case Punishment :=
  { source := kzSource "čl. 326 st. 1"
    scope := fun s => Endangering s ∧ s.negligent = false
    deontic := .permission fun _ p => prisonFromTo 1 60 p }

/-- Čl. 327 st. 1, quoted above. The court must stay within three years. -/
def drunk327Intent : Norm Case Punishment :=
  { source := kzSource "čl. 327 st. 1"
    scope := fun s => DrunkEndangering s ∧ s.negligent = false
    exceptions := [graver330]
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- The witness, were the driver to accept the danger and the damage: four years are within čl. 326 st. 1 and above the ceiling of čl. 327 st. 1. -/
theorem conflict_intent : GenuineConflict traffic326Intent drunk327Intent :=
  ⟨{ witness with negligent := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, .inr (by decide)⟩, rfl⟩, ⟨⟨⟨rfl, .inl rfl⟩, rfl⟩, not_graver rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { sober with negligent := false }) ⟨⟨rfl, rfl, .inr (by decide)⟩, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := { noDamage with negligent := false }) ⟨⟨rfl, .inl rfl⟩, rfl⟩ (fun h => noDamage_not false h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Drunk driving as an exception to čl. 326. -/
def drunkDriver : Exception Case := { source := kzSource "čl. 327", holds := DrunkEndangering }

/-- Not taken: if čl. 327 displaced čl. 326 for every drunk driver, nothing would collide. -/
theorem not_genuine_if_drunk_special : ¬ GenuineConflict { traffic326 with exceptions := [drunkDriver] } drunk327 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨drunkDriver, List.mem_cons_self .., h.1.2.1.1.1⟩) h

/-- The offence with injury or damage as an exception to čl. 327. -/
def withDamage : Exception Case := { source := kzSource "čl. 326", holds := Endangering }

/-- Not taken: if the offence with damage took in the danger of čl. 327, nothing would collide. -/
theorem not_genuine_if_damage_consumes : ¬ GenuineConflict traffic326 { drunk327 with exceptions := [withDamage, graver330] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨withDamage, List.mem_cons_self .., h.1.1.1.1⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `traffic326`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `traffic326`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := traffic326.source
    scope := traffic326.scope
    exceptions := traffic326.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 1 36 f.punishment }

/-- `drunk327`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := drunk327.source
    scope := drunk327.scope
    exceptions := drunk327.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3660
