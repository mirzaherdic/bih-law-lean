import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2257: a drunk driver who by negligence endangers traffic and causes damage over 5 000 KM: up to three years (čl. 332 st. 3) vs a fine or up to one year (čl. 333 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1623.

The law: 'Učesnik u prometu na putevima koji se ne pridržava prometnih propisa i time tako ugrozi javni promet da dovede u opasnost život ljudi ili imovinu većih razmjera, pa zbog
toga kod drugoga nastupi imovinska šteta preko 5.000 KM, kaznit će se kaznom zatvora do pet godina.' (čl. 332 st. 1); 'Ko krivično djelo iz st. 1. i 2. ovog člana učini iz
nehata, kaznit će se kaznom zatvora do tri godine.' (st. 3). 'Ko pod uticajem alkohola ili drugih omamljujućih sredstava upravlja prijevoznim sredstvom, iako je zbog toga očito
nesposoban za sigurnu vožnju i time tako ugrozi javni promet na putevima da dovede u opasnost život ili tijelo ljudi ili imovinu većeg opsega, kaznit će se kaznom zatvora do tri
godine.' (čl. 333 st. 1); 'Ko krivično djelo iz stava 1. ovog člana učini iz nehata, kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' (st. 2). The schedule
`fbih-kz-332` found the intentional pair.

Modelling choices.
* Situation: a driver in road traffic, so čl. 332 st. 2 (railway, ships, trams, cable cars) is left out for both articles. Also left out for both: grave injury, death and
  'imovinska šteta velikih razmjera', where čl. 336 gives one band for both articles. The law gives no figure for that; 6 000 KM, just over the 5 000 KM that make the
  basic offence of čl. 332 st. 1, cannot be meant, or st. 1 would have no case of its own.
* Driving drunk may itself be the breach of traffic rules that čl. 332 asks for. The finding does not need that: the witness also runs a red light.
* Specialty. The conditions cross: čl. 332 needs damage to another over 5 000 KM, čl. 333 the drunkenness. Two readings would order them, neither in the text:
  čl. 333 takes every drunk driver out of čl. 332 (`not_genuine_if_drunk_special`), so that being drunk would lower the maximum from three years to one; or čl. 332, which
  asks for damage, takes in the danger of čl. 333 (`not_genuine_if_damage_consumes`).
* One offence: one drive, one danger to the same people. Only čl. 332 adds a harm (the damage); čl. 333 adds the driver's state, which is no harm of its own.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će
  učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission
  to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 216 st. 2, 227, 270 and
  315 do).
-/

namespace BihLaw.Findings.Bih2257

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

/-- A driver in road traffic endangers it. Damage in KM. -/
structure Case where
  /-- 'ne pridržava prometnih propisa' (čl. 332 st. 1), and the danger comes of it. -/
  breach : Bool
  /-- Plainly unfit for safe driving because of alcohol or another drug, and the danger comes of it (čl. 333 st. 1). -/
  drunk : Bool
  /-- The life of people, or property of larger extent, was endangered (both articles). -/
  dangerLifeOrProperty : Bool
  /-- The body of people was endangered (čl. 333 st. 1 only). -/
  dangerBody : Bool
  /-- The property damage to another (čl. 332 st. 1). -/
  damageToOther : Nat
  /-- Done by negligence (čl. 332 st. 3, čl. 333 st. 2), otherwise with intent. -/
  negligent : Bool
  deriving DecidableEq, Repr

/-- The act of čl. 332 st. 1. -/
def Endangering (s : Case) : Prop := s.breach = true ∧ s.dangerLifeOrProperty = true ∧ 5000 < s.damageToOther

/-- The act of čl. 333 st. 1. -/
def DrunkEndangering (s : Case) : Prop := s.drunk = true ∧ (s.dangerLifeOrProperty = true ∨ s.dangerBody = true)

/-- Čl. 332 st. 3 with st. 1, quoted above. The court may impose prison up to three years. -/
def traffic332 : Norm Case Punishment :=
  { source := kzSource "čl. 332 st. 1, 3"
    scope := fun s => Endangering s ∧ s.negligent = true
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- Čl. 333 st. 2 with st. 1, quoted above. The court must stay within a fine or up to one year. -/
def drunk333 : Norm Case Punishment :=
  { source := kzSource "čl. 333 st. 1, 2"
    scope := fun s => DrunkEndangering s ∧ s.negligent = true
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a driver plainly unfit through alcohol carelessly runs a red light, puts people in danger of their lives and wrecks another's car: 6 000 KM of damage, nobody hurt. -/
def witness : Case :=
  { breach := true, drunk := true, dangerLifeOrProperty := true, dangerBody := true, damageToOther := 6000, negligent := true }

/-- The same without damage: čl. 333 only. -/
def noDamage : Case := { witness with damageToOther := 0 }

/-- The same by a sober driver: čl. 332 only. -/
def sober : Case := { witness with drunk := false }

theorem collide : Collide traffic332 drunk333 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, rfl⟩,
    .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a driver plainly unfit through alcohol carelessly runs a red light, endangers people's lives and damages another's car by 6 000 KM; nobody is hurt. It is
the endangering of traffic by negligence with damage over 5 000 KM (čl. 332 st. 3) and the endangering of traffic by a drunk driver by negligence (čl. 333 st. 2). Two years are
allowed by the first and above the ceiling of the second. Neither article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict traffic332 drunk333 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sober) ⟨⟨rfl, rfl, by decide⟩, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := noDamage) ⟨⟨rfl, Or.inl rfl⟩, rfl⟩ (fun h => absurd h.1.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The intentional forms: up to five years (čl. 332 st. 1) against up to three (čl. 333 st. 1) -/

/-- Čl. 332 st. 1, quoted above. The court may impose prison up to five years. -/
def traffic332Intent : Norm Case Punishment :=
  { source := kzSource "čl. 332 st. 1"
    scope := fun s => Endangering s ∧ s.negligent = false
    deontic := .permission fun _ p => prisonFromTo 1 60 p }

/-- Čl. 333 st. 1, quoted above. The court must stay within three years. -/
def drunk333Intent : Norm Case Punishment :=
  { source := kzSource "čl. 333 st. 1"
    scope := fun s => DrunkEndangering s ∧ s.negligent = false
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- The witness, were the driver to accept the danger and the damage. Four years are within čl. 332 st. 1 and above the ceiling of čl. 333 st. 1. -/
theorem conflict_intent : GenuineConflict traffic332Intent drunk333Intent :=
  ⟨{ witness with negligent := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { sober with negligent := false }) ⟨⟨rfl, rfl, by decide⟩, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := { noDamage with negligent := false }) ⟨⟨rfl, Or.inl rfl⟩, rfl⟩
        (fun h => absurd h.1.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Drunk driving as an exception to čl. 332. -/
def drunkDriver : Exception Case := { source := kzSource "čl. 333", holds := DrunkEndangering }

/-- Not taken: if čl. 333 displaced čl. 332 for every drunk driver, nothing would collide. -/
theorem not_genuine_if_drunk_special : ¬ GenuineConflict { traffic332 with exceptions := [drunkDriver] } drunk333 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨drunkDriver, List.mem_cons_self .., h.1.2.1.1.1⟩) h

/-- The offence with damage as an exception to čl. 333. -/
def withDamage : Exception Case := { source := kzSource "čl. 332", holds := Endangering }

/-- Not taken: if the offence with damage took in the danger of čl. 333, nothing would collide. -/
theorem not_genuine_if_damage_consumes : ¬ GenuineConflict traffic332 { drunk333 with exceptions := [withDamage] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨withDamage, List.mem_cons_self .., h.1.1.1.1⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `traffic332`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `traffic332`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := traffic332.source
    scope := traffic332.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 1 36 f.punishment }

/-- `drunk333`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := drunk333.source
    scope := drunk333.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2257
