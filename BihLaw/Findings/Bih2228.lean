import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2228: inducing a child to prostitution for gain: at least ten years (FBiH Krivični zakon čl. 210a st. 2) vs one to eight years (čl. 210g st. 1)

The Krivični zakon Federacije Bosne i Hercegovine (36/03 with the amending acts to 58/25 applied in corpus/; no official consolidated
text). Čl. 210a is from 46/16, čl. 210g from 58/25, which left čl. 210a as it was. Formalized in MH-1617.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granice koje su zakonom propisane za to krivično
  djelo'. The two ranges share no sentence, so both are duties. Mitigation (čl. 50, 51) needs 'naročito olakšavajuće okolnosti' or a
  provision that allows it; the witness has neither.
* One offence or two: the same act against the same child, and the same good. Čl. 210a st. 2 names 'navodi' and 'prostitucija'
  itself, so the two articles describe one offence twice. The other reading is `no_collision_if_two`.
* Specialty. As written the conditions cross (`conflict`). They cross also when only the shared alternative is compared, inducing to
  prostitution (`conflict_same_alternative`): čl. 210g asks for gain, čl. 210a does not (st. 3: exploitation is 'prostituciju druge
  osobe', with no word on gain); čl. 210g reaches who only should have known the age, čl. 210a does not. Two steps of
  that comparison can be read otherwise, and all three other results are proved:
  - 'znao … ili je bio dužan i mogao znati' split into two alternatives: čl. 210g is the narrower (`settled_if_age_split`);
  - exploitation by prostitution taken to be always for gain: čl. 210a is the narrower (`settled_if_exploitation_for_gain`);
  - both: the conditions are the same and the conflict is genuine (`conflict_if_both`).
  Not split here: the clause is one condition on fault that ends at what could be known, not a list of different facts.
* Later rule: provisions of one act are not ordered by *posterior*; 58/25 left čl. 210a in force.
-/

namespace BihLaw.Findings.Bih2228

/-- What is done to the child. -/
inductive Act where
  /-- 'vrbuje' (čl. 210a) -/
  | recruit
  /-- 'navodi' (both articles; čl. 210g adds 'podstiče ili namamljuje') -/
  | induce
  /-- 'preveze', 'sakrije' or 'primi' (čl. 210a) -/
  | transportHideReceive
  /-- 'preda' (čl. 210a); who hands the child over also enables its handing over (čl. 210g) -/
  | handOver
  /-- 'na drugi način omogući njegovu predaju drugome' without handing it over (čl. 210g) -/
  | enableHandOver
  /-- 'učestvuje u organiziranju ili vođenju pružanja seksualnih usluga' (čl. 210g) -/
  | organise
  deriving DecidableEq, Repr

/-- The acts of čl. 210a st. 2. -/
def Act.trafficking : Act → Bool
  | .recruit | .induce | .transportHideReceive | .handOver => true
  | _ => false

/-- The acts of čl. 210g st. 1. -/
def Act.prostituting : Act → Bool
  | .induce | .handOver | .enableHandOver | .organise => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- Prostitution, the giving of sexual services (čl. 210a st. 2, 3; čl. 210g, headed 'Navođenje djeteta na prostituciju'). -/
  | prostitution
  /-- Another exploitation of čl. 210a st. 2: forced labour, begging, slavery, … -/
  | otherExploitation
  /-- No exploitation. -/
  | none
  deriving DecidableEq, Repr

/-- 'u svrhu iskorištavanja' (čl. 210a st. 2, 3). -/
def Purpose.exploitation : Purpose → Bool
  | .none => false
  | _ => true

/-- What the perpetrator knew of the victim's age. -/
inductive Age where
  /-- 'znao je' -/
  | knew
  /-- 'bio dužan i mogao znati' -/
  | shouldHaveKnown
  /-- Neither. -/
  | couldNotKnow
  deriving DecidableEq, Repr

/-- One person's act against another. -/
structure Case where
  /-- The victim is under 18 ('dijete', čl. 2 st. 12). -/
  child : Bool
  act : Act
  purpose : Purpose
  /-- 'radi zarade ili druge koristi' (čl. 210g st. 1). -/
  gain : Bool
  age : Age
  /-- By force, threat, deceit or abuse, for earnings (čl. 210g st. 4). -/
  byForceOrDeceit : Bool
  /-- Done to several persons (čl. 210g st. 3). -/
  severalVictims : Bool
  /-- An official in the exercise of duty (čl. 210a st. 4). -/
  officialOnDuty : Bool
  /-- Grave harm to health, grievous injury or death was caused (čl. 210a st. 7). -/
  graveHarm : Bool
  /-- Done within a group (čl. 210b). -/
  inGroup : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2: full years and months). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- The graver forms of trafficking, each with its own range: st. 4 'učinila službena osoba prilikom obavljanja službene dužnosti'
(at least ten years), st. 7 'prouzrokovano teže narušenje zdravlja, teška tjelesna povreda ili smrt' (at least ten years or
long-term prison), čl. 210b st. 2 'u okviru grupe' (at least ten years). -/
def graver210a : List (Exception Case) :=
  [{ source := kzSource "čl. 210a st. 4", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 210a st. 7", holds := fun s => s.graveHarm = true },
   { source := kzSource "čl. 210b st. 1, 2", holds := fun s => s.inGroup = true }]

/-- Čl. 210a st. 2: "Ko vrbuje, navodi, preveze, preda, sakrije ili primi osobu koja nije navršila 18 godina života u svrhu
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom ili uslugama, … ili kakvim drugim
iskorištavanjem, bit će kažnjen kaznom zatvora najmanje 10 godina."

Conditions encoded: one of the six acts; a person under 18; the purpose of exploitation, of any kind; intent, so also knowledge of
the age (čl. 35 st. 1, 2: negligence only where the law says so, and st. 2 does not). No gain and no force or deceit are asked for
(st. 1 names those means for adults), and consent does not matter (st. 9). Compliant: 10 to 20 years (čl. 43 st. 1). -/
def range210a : Norm Case Months :=
  { source := kzSource "čl. 210a st. 2"
    scope := fun s => s.child = true ∧ s.act.trafficking = true ∧ s.purpose.exploitation = true ∧ s.age = .knew
    exceptions := graver210a
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 210g st. 1: "Ko radi zarade ili druge koristi dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi
način omogući njegovu predaju drugome radi pružanja seksualnih usluga ili na bilo koji način učestvuje u organiziranju ili vođenju
pružanja seksualnih usluga, a znao je ili je bio dužan i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od jedne do
osam godina."

Conditions encoded: gain; a child; one of the acts; sexual services; knew or should have known the age. The graver forms are
exceptions: st. 3 ('prema više osoba', one to ten years) and st. 4 (force, threat, deceit or abuse, three to 15 years: BIH-2229).
Compliant: one to eight years. -/
def range210g : Norm Case Months :=
  { source := kzSource "čl. 210g st. 1"
    scope := fun s => s.child = true ∧ s.act.prostituting = true ∧ s.purpose = .prostitution ∧ s.gain = true ∧
      s.age ≠ .couldNotKnow
    exceptions :=
      [{ source := kzSource "čl. 210g st. 3", holds := fun s => s.severalVictims = true },
       { source := kzSource "čl. 210g st. 4", holds := fun s => s.byForceOrDeceit = true }]
    deontic := .duty fun _ c => 12 ≤ c ∧ c ≤ 96 }

/-- Witness: a private person, alone, persuades one 16-year-old, whose age they know, to give sexual services and keeps the money. -/
def witness : Case :=
  { child := true, act := .induce, purpose := .prostitution, gain := true, age := .knew, byForceOrDeceit := false,
    severalVictims := false, officialOnDuty := false, graveHarm := false, inGroup := false }

/-- Under čl. 210a only: the same, not for gain. -/
def noGain : Case := { witness with gain := false }

/-- Under čl. 210g only: the perpetrator did not know the age but should have. -/
def carelessOfAge : Case := { witness with age := .shouldHaveKnown }

theorem collide : Collide range210a range210g witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [range210a, graver210a, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · intro e he
    simp only [range210g, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro c ⟨h₁, h₂⟩
    exact absurd (Nat.le_trans h₁.1 h₂.2) (by decide)

/-- The witness in words: someone persuades a 16-year-old, whose age they know, to give sexual services, and keeps the money. They
'navodi' a person under 18 for exploitation by prostitution (čl. 210a st. 2: at least ten years) and, for gain, 'navodi' a child to
sexual services (čl. 210g st. 1: one to eight years). None of the graver forms is met, and no ground for mitigation. Every sentence
breaks one of the two ranges. Neither article names the other and the conditions cross. -/
theorem conflict : GenuineConflict range210a range210g :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noGain) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.1))
      (not_moreSpecific_of (t := carelessOfAge) ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => Age.noConfusion h.2.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The shared alternative alone, and the readings of it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Inducing one child to prostitution, by gain and knowledge of the age. -/
structure Inducing where
  gain : Bool
  age : Age
  deriving DecidableEq, Repr

def Inducing.case (s : Inducing) : Case := { witness with gain := s.gain, age := s.age }

theorem collide_part {S : Type} (e : S → Case) (s : S) (h : e s = witness) :
    Collide (onPart e range210a) (onPart e range210g) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- Compared on inducing to prostitution alone, the conditions still cross: gain on one side, the age one should have known on the
other. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Inducing.case range210a) (onPart Inducing.case range210g) :=
  ⟨⟨true, .knew⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, .knew⟩) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.1))
      (not_moreSpecific_of (t := ⟨true, .shouldHaveKnown⟩) ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => Age.noConfusion h.2.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: only who knew the age is compared (`Bool`: gain). Čl. 210g is then narrower by the gain and prevails. -/
theorem settled_if_age_split :
    Settled (onPart (fun g : Bool => Inducing.case ⟨g, .knew⟩) range210g)
      (onPart (fun g : Bool => Inducing.case ⟨g, .knew⟩) range210a) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => ⟨rfl, rfl, rfl, rfl⟩, false, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: exploitation by prostitution is always for gain. Čl. 210a is then narrower by the knowledge of the age and
prevails. -/
theorem settled_if_exploitation_for_gain :
    Settled (onPart (fun a : Age => Inducing.case ⟨true, a⟩) range210a)
      (onPart (fun a : Age => Inducing.case ⟨true, a⟩) range210g) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨rfl, rfl, rfl, rfl, by
        have : t = Age.knew := h.2.2.2
        subst this; exact fun h' => Age.noConfusion h'⟩,
      .shouldHaveKnown, ⟨rfl, rfl, rfl, rfl, fun h' => Age.noConfusion h'⟩, fun h => Age.noConfusion h.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both of those readings together: the conditions are the same and no rule decides. -/
theorem conflict_if_both :
    GenuineConflict (onPart (fun _ : Unit => witness) range210a) (onPart (fun _ : Unit => witness) range210g) :=
  ⟨(), collide_part _ _ rfl,
    unsettled_within_act rfl rfl
      (fun _ => ⟨fun _ => ⟨rfl, rfl, rfl, rfl, fun h' => Age.noConfusion h'⟩, fun _ => ⟨rfl, rfl, rfl, rfl⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela … sud će najprije utvrditi kazne za
svako od tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

/-- The offence a sentence is fixed for, were they two. -/
inductive Offence where
  | first
  | second
  deriving DecidableEq, Repr

/-- A sentence fixed for one of two offences in concurrence. -/
structure Fixing where
  offence : Offence
  months : Months
  deriving DecidableEq, Repr

/-- `range210a`, bounding only the sentence for its own offence. -/
def range210aIfTwo : Norm Case Fixing :=
  { source := range210a.source, scope := range210a.scope
    deontic := .duty fun _ f => f.offence = .first → 120 ≤ f.months ∧ f.months ≤ 240 }

/-- `range210g`, bounding only the sentence for its own offence. -/
def range210gIfTwo : Norm Case Fixing :=
  { source := range210g.source, scope := range210g.scope
    deontic := .duty fun _ f => f.offence = .second → 12 ≤ f.months ∧ f.months ≤ 96 }

/-- On the reading not taken (two offences) nothing collides: a sentence can be fixed that keeps to both. A sentence fixed for the
one offence is not touched by the range of the other. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range210aIfTwo range210gIfTwo s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 120⟩ ⟨fun _ => by decide, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih2228
