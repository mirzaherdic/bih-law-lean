import BihLaw.Defeasible

/-!
# BIH-2257, blind cross-check (MH-1971)

Independent second formalization, from the claim and the corpus text only. Čl. 332 st. 3 with st. 1 (endangering traffic by
breaking traffic rules, with damage to another over 5.000 KM) and čl. 333 st. 2 with st. 1 (endangering it while driving
drunk), both by negligence, have different ceilings: three years and one year. Čl. 49 st. 1 binds the court to 'granicama koje
su zakonom propisane za to krivično djelo'. The witness sentence lies above the lower ceiling, so mitigation (čl. 50, 51),
which only lowers a sentence, does not touch it.
-/

namespace BihLaw.Findings.Bih2257CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the offence: a fine ('novčana kazna', čl. 47) or prison in full months ('kazna zatvora', čl. 43). -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, no fine. Where an article names no minimum, `lo` is the one month (30 days) of čl. 43 st. 1. -/
def PrisonBand (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'novčanom kaznom ili kaznom zatvora do' `hi` months. -/
def FineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- The offender's guilt as to the endangering of traffic (čl. 37, 38). -/
inductive Guilt where
  | intent
  | negligence
  deriving DecidableEq

/-- One person's conduct in traffic on the roads and what came of it. -/
structure Situation where
  /-- 'učesnik u prometu na putevima' -/
  roadUser : Bool
  /-- 'upravlja prijevoznim sredstvom' (čl. 2 st. 36) -/
  drives : Bool
  /-- 'ne pridržava se prometnih propisa' -/
  breaksTrafficRules : Bool
  /-- 'pod uticajem alkohola ili drugih omamljujućih sredstava' -/
  intoxicated : Bool
  /-- 'zbog toga očito nesposoban za sigurnu vožnju' -/
  obviouslyUnfit : Bool
  /-- traffic on the roads endangered by that conduct so that 'život ljudi' is in danger -/
  lifeEndangered : Bool
  /-- the same, for 'tijelo ljudi' (only čl. 333) -/
  bodyEndangered : Bool
  /-- the same, for 'imovinu većih razmjera' (čl. 332), 'imovinu većeg opsega' (čl. 333), read as one measure -/
  largePropertyEndangered : Bool
  /-- 'zbog toga kod drugoga nastupi imovinska šteta', in KM -/
  damageToOther : Nat
  guilt : Guilt
  /-- 'teška tjelesna ozljeda neke osobe ili imovinska šteta velikih razmjera' (čl. 336 st. 3) -/
  graveInjuryOrHugeDamage : Bool
  /-- 'smrt jedne ili više osoba' (čl. 336 st. 4) -/
  death : Bool

/-- Čl. 336 st. 3 and 4 give both offences their own graver band when somebody is gravely injured or dies, or the damage is of
large proportions. -/
def graverForms : List (Exception Situation) :=
  [{ source := kz "čl. 336 st. 3", holds := fun s => s.graveInjuryOrHugeDamage = true },
   { source := kz "čl. 336 st. 4", holds := fun s => s.death = true }]

/-- Čl. 332 st. 1: 'Učesnik u prometu na putevima koji se ne pridržava prometnih propisa i time tako ugrozi javni promet da dovede u
opasnost život ljudi ili imovinu većih razmjera, pa zbog toga kod drugoga nastupi imovinska šteta preko 5.000 KM'; st. 3: 'Ko
krivično djelo iz st. 1. i 2. ovog člana učini iz nehata, kaznit će se kaznom zatvora do tri godine'. St. 2 (rail, ship, tram,
trolleybus and cable traffic) is not about roads and is left out. -/
def endangering : Norm Situation Sentence where
  source := kz "čl. 332 st. 3 i 1, čl. 49 st. 1"
  scope s := s.roadUser = true ∧ s.breaksTrafficRules = true ∧ (s.lifeEndangered = true ∨ s.largePropertyEndangered = true) ∧
    5000 < s.damageToOther ∧ s.guilt = .negligence
  exceptions := graverForms
  deontic := .permission fun _ c => PrisonBand 1 36 c

/-- Čl. 333 st. 1: 'Ko pod uticajem alkohola ili drugih omamljujućih sredstava upravlja prijevoznim sredstvom, iako je zbog toga očito
nesposoban za sigurnu vožnju i time tako ugrozi javni promet na putevima da dovede u opasnost život ili tijelo ljudi ili imovinu
većeg opsega'; st. 2: 'Ko krivično djelo iz stava 1. ovog člana učini iz nehata, kaznit će se novčanom kaznom ili kaznom zatvora
do jedne godine'. -/
def drunkDriving : Norm Situation Sentence where
  source := kz "čl. 333 st. 2 i 1, čl. 49 st. 1"
  scope s := s.drives = true ∧ s.intoxicated = true ∧ s.obviouslyUnfit = true ∧
    (s.lifeEndangered = true ∨ s.bodyEndangered = true ∨ s.largePropertyEndangered = true) ∧ s.guilt = .negligence
  exceptions := graverForms
  deontic := .duty fun _ c => FineOrPrison 12 c

/-- A driver, obviously unfit to drive from alcohol, runs into an oncoming car. By negligence they put its passengers' lives in
danger; the damage to the car is 8.000 KM and nobody is gravely injured. -/
def witness : Situation :=
  { roadUser := true, drives := true, breaksTrafficRules := true, intoxicated := true, obviouslyUnfit := true
    lifeEndangered := true, bodyEndangered := true, largePropertyEndangered := false, damageToOther := 8000
    guilt := .negligence, graveInjuryOrHugeDamage := false, death := false }

/-- Only čl. 332: the same by a sober driver who was speeding. -/
def sober : Situation := { witness with intoxicated := false, obviouslyUnfit := false }

/-- Only čl. 333: the same drunk driver misses the other car, and there is no damage. -/
def noDamage : Situation := { witness with damageToOther := 0 }

/-- The conditions cross: the damage against the intoxication. -/
theorem unsettled : ¬ Settled endangering drunkDriving ∧ ¬ Settled drunkDriving endangering :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := sober)
      (by simp [endangering, sober, witness]) (by simp [drunkDriving, sober]))
    (not_moreSpecific_of (t := noDamage)
      (by simp [drunkDriving, noDamage, witness]) (by simp [endangering, noDamage]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The drunk driver of `witness` breaks the traffic rules and causes damage over 5.000 KM (čl. 332), and drives while obviously unfit
from alcohol (čl. 333). Čl. 332 st. 3 allows two years of prison; čl. 333 st. 2 stops at one. -/
theorem conflict : GenuineConflict endangering drunkDriving := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled⟩
  · simp [endangering, witness]
  · simp [endangering, graverForms, witness]
  · simp [drunkDriving, witness]
  · simp [drunkDriving, graverForms, witness]
  · simp [PrisonBand]
  · simp [FineOrPrison]

/-- The bands part at the bottom too: a fine is within čl. 333 st. 2 and not within čl. 332 st. 3. -/
theorem fine_only_under_333 : FineOrPrison 12 .fine ∧ ¬ PrisonBand 1 36 .fine := by simp [FineOrPrison, PrisonBand]

/-- Control: were the one drive two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Sentence, PrisonBand 1 36 a ∧ FineOrPrison 12 b :=
  ⟨.prison 24, .fine, by simp [PrisonBand], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih2257CrossCheck
