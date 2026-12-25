import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2230: forcing a child to beg: three months to three years (FBiH Krivični zakon čl. 219 st. 2) vs at least ten years as trafficking (čl. 210a st. 2)

The Krivični zakon Federacije Bosne i Hercegovine (36/03 with the amending acts to 58/25 applied in corpus/; no official consolidated
text). Čl. 210a is from 46/16; čl. 219 was rewritten by 58/25, which left čl. 210a as it was. Formalized in MH-1617.

Modelling choices.
* Conduct: the sentence the court fixes for the one act (čl. 49 st. 1). The ranges share no sentence, so both are duties. Mitigation
  (čl. 50, 51) needs a ground and brings ten years down to five at the lowest, still above three; the witness has none.
* One act under both. Čl. 219 st. 2 says 'prisili … na prosjačenje', čl. 210a st. 2 'navodi … u svrhu iskorištavanja … prisilnim
  prosjačenjem'. Who by threats brings a child to go begging for them does both at once: the act itself says that one can 'silom ili
  prijetnjom … prisili ili navede' (čl. 210g st. 4), so inducing does not exclude pressure. Čl. 219 st. 2 even names inducing: 'iz
  koristoljublja navodi na ponašanje koje je štetno za njegov razvoj'.
* If bringing the child there and forcing it are told apart as two acts and two offences, čl. 54 gives each its own sentence and nothing
  collides (`no_collision_if_two`).
* Specialty. As written the conditions cross (`conflict`). They cross also on the shared alternative alone, inducing a child to beg
  (`conflict_same_alternative`): čl. 219 needs no purpose of exploitation, čl. 210a no force already used by the inducer (the forced
  begging is the purpose; another may do the forcing). Two readings settle it, in opposite directions:
  - forced begging is always exploitation (čl. 210a st. 3 lists it): čl. 219 st. 2 is the narrower (`settled_if_begging_is_exploitation`);
  - who induces for forced begging always forces: čl. 210a st. 2 is the narrower (`settled_if_inducer_forces`).
  Not taken: st. 3 says what the purpose must be aimed at, not that everyone who forces a child to beg acts to exploit it; and st. 2 asks
  for a purpose, not for its realisation.
* 'Druga osoba' (čl. 219 st. 1, 2) is read narrowly, as a person with care of the child; the witness, a parent, falls under both readings.
* Later rule: provisions of one act are not ordered by *posterior*; 58/25 left čl. 210a in force.
-/

namespace BihLaw.Findings.Bih2230

/-- What čl. 219 st. 2 punishes. -/
inductive Treatment where
  /-- 'prisili ga … na prosjačenje' -/
  | forcedToBeg
  /-- 'zlostavi dijete, prisili ga na rad koji ne odgovara njegovoj životnoj dobi ili na pretjerani rad … ili ga iz koristoljublja
  navodi na ponašanje koje je štetno za njegov razvoj' -/
  | otherIllTreatment
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- The acts of čl. 210a st. 2. -/
inductive Trafficking where
  /-- 'navodi' -/
  | induce
  /-- 'vrbuje', 'preveze', 'preda', 'sakrije' or 'primi' -/
  | recruitMoveHide
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- What the act is done for. -/
inductive Purpose where
  /-- Exploitation by forced begging ('prisilnim prosjačenjem'). -/
  | forcedBegging
  /-- Another exploitation of čl. 210a st. 2. -/
  | otherExploitation
  /-- No exploitation. -/
  | none
  deriving DecidableEq, Repr

/-- One person's intended act against a person whose age they know (both offences need intent, čl. 35). -/
structure Case where
  /-- The victim is under 18 ('dijete', čl. 2 st. 12; 'osobu koja nije navršila 18 godina života'). -/
  child : Bool
  /-- 'Roditelj, usvojitelj, staratelj ili druga osoba' with care of the child (čl. 219 st. 1, 2). -/
  carer : Bool
  treatment : Treatment
  trafficking : Trafficking
  purpose : Purpose
  /-- The child was gravely injured or its health gravely harmed, or it took to begging, prostitution or delinquency (čl. 219 st. 3). -/
  graveOutcome219 : Bool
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
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom ili uslugama, prisilnim prosjačenjem, … ili
kakvim drugim iskorištavanjem, bit će kažnjen kaznom zatvora najmanje 10 godina."

Conditions encoded: one of the six acts; a person under 18; the purpose of exploitation, of any kind. Compliant: 10 to 20 years (čl. 43
st. 1). -/
def range210a : Norm Case Months :=
  { source := kzSource "čl. 210a st. 2"
    scope := fun s => s.child = true ∧ s.trafficking ≠ .none ∧ s.purpose ≠ .none
    exceptions := graver210a
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 219 st. 2: "Kaznom iz stava (1) ovog člana kaznit će se roditelj, usvojitelj, staratelj ili druga osoba koja zlostavi dijete,
prisili ga na rad koji ne odgovara njegovoj životnoj dobi ili na pretjerani rad ili na prosjačenje ili ga iz koristoljublja navodi na
ponašanje koje je štetno za njegov razvoj." St. 1: "… kaznit će se kaznom zatvora od tri mjeseca do tri godine."

Conditions encoded: a child; a person with care of it; one of the treatments. The graver form of st. 3 (three months to five years) is
an exception. Compliant: three months to three years. -/
def range219 : Norm Case Months :=
  { source := kzSource "čl. 219 st. 1, 2"
    scope := fun s => s.child = true ∧ s.carer = true ∧ s.treatment ≠ .none
    exceptions := [{ source := kzSource "čl. 219 st. 3", holds := fun s => s.graveOutcome219 = true }]
    deontic := .duty fun _ c => 3 ≤ c ∧ c ≤ 36 }

/-- Witness: a parent by threats brings their 12-year-old to beg in the street, to live off what the child gets. -/
def witness : Case :=
  { child := true, carer := true, treatment := .forcedToBeg, trafficking := .induce, purpose := .forcedBegging,
    graveOutcome219 := false, officialOnDuty := false, graveHarm := false, inGroup := false }

/-- Under čl. 219 st. 2 only: a parent forces the child to beg with no purpose of exploiting it. -/
def noExploitation : Case := { witness with purpose := .none }

/-- Under čl. 210a st. 2 only: the child is induced, without force, to go where it will be made to beg. -/
def notForced : Case := { witness with treatment := .none }

theorem collide : Collide range219 range210a witness := by
  refine ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, by decide, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [range219, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl
    simp [witness]
  · intro e he
    simp only [range210a, graver210a, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · intro c ⟨h₁, h₂⟩
    exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: a parent by threats brings their 12-year-old to beg in the street and lives off what the child gets. The parent
'prisili' the child 'na prosjačenje' (čl. 219 st. 2: three months to three years) and by the same act 'navodi' a person under 18 for
exploitation by forced begging (čl. 210a st. 2: at least ten years). None of the graver forms is met, and no ground for mitigation.
Every sentence breaks one of the two ranges. Neither article names the other and the conditions cross. -/
theorem conflict : GenuineConflict range219 range210a :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noExploitation) ⟨rfl, rfl, by decide⟩ (fun h => h.2.2 rfl))
      (not_moreSpecific_of (t := notForced) ⟨rfl, by decide, by decide⟩ (fun h => h.2.2 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The shared alternative alone, and the readings that settle it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- A parent who induces a child to beg. -/
structure Begging where
  /-- By force or threats. -/
  forces : Bool
  /-- To exploit the child by forced begging. -/
  exploits : Bool
  deriving DecidableEq, Repr

def Begging.case (s : Begging) : Case :=
  { witness with
    treatment := if s.forces then .forcedToBeg else .none
    purpose := if s.exploits then .forcedBegging else .none }

/-- Compared on inducing a child to beg alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Begging.case range219) (onPart Begging.case range210a) := by
  refine ⟨⟨true, true⟩, ⟨⟨collide.1.1, ?_⟩, ⟨collide.2.1.1, ?_⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) ⟨rfl, rfl, by decide⟩ (fun h => h.2.2 rfl))
      (not_moreSpecific_of (t := ⟨false, true⟩) ⟨rfl, by decide, by decide⟩ (fun h => h.2.2 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.2.1.2 y hy

/-- Reading not taken: begging is always exploitation (`Bool`: by force). Čl. 219 st. 2 is then the narrower and prevails. -/
theorem settled_if_begging_is_exploitation :
    Settled (onPart (fun f : Bool => Begging.case ⟨f, true⟩) range219)
      (onPart (fun f : Bool => Begging.case ⟨f, true⟩) range210a) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => ⟨rfl, fun h => Trafficking.noConfusion h, fun h => Purpose.noConfusion h⟩,
      false, ⟨rfl, fun h => Trafficking.noConfusion h, fun h => Purpose.noConfusion h⟩, fun h => h.2.2 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: who induces for forced begging always forces (`Bool`: to exploit). Čl. 210a st. 2 is then the narrower and
prevails. -/
theorem settled_if_inducer_forces :
    Settled (onPart (fun x : Bool => Begging.case ⟨true, x⟩) range210a)
      (onPart (fun x : Bool => Begging.case ⟨true, x⟩) range219) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => ⟨rfl, rfl, fun h => Treatment.noConfusion h⟩,
      false, ⟨rfl, rfl, fun h => Treatment.noConfusion h⟩, fun h => h.2.2 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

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

/-- `range219`, bounding only the sentence for its own offence. -/
def range219IfTwo : Norm Case Fixing :=
  { source := range219.source, scope := range219.scope
    deontic := .duty fun _ f => f.offence = .first → 3 ≤ f.months ∧ f.months ≤ 36 }

/-- `range210a`, bounding only the sentence for its own offence. -/
def range210aIfTwo : Norm Case Fixing :=
  { source := range210a.source, scope := range210a.scope
    deontic := .duty fun _ f => f.offence = .second → 120 ≤ f.months ∧ f.months ≤ 240 }

/-- On the reading not taken (two offences) nothing collides: a sentence can be fixed that keeps to both. A sentence fixed for the
one offence is not touched by the range of the other. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range219IfTwo range210aIfTwo s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 12⟩ ⟨fun _ => by decide, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih2230
