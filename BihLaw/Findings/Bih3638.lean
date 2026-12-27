import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3638: taking a person abroad by deceit to force them to marry: up to three years (Brčko Krivični zakon čl. 212a st. 2) vs at least five years as trafficking for a forced marriage (čl. 207a st. 1)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2445.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granicama koje su zakonom propisane za to krivično
  djelo'. Mitigation (čl. 50, 51) needs a ground; the witness has none.
* One offence or two: one journey of one person, for one forced marriage. Čl. 207a adds only the means, čl. 212a only the border. The other
  reading is `no_collision_if_two`. The two stand in different chapters (sexual integrity; marriage and family), which decides nothing.
* 'U svrhu iskorištavanja ili eksploatacije njegovog rada i usluga putem … sklapanja prisilnog ili ugovorenog braka': the paragraph lists the
  forced marriage among the forms of exploitation, so the marriage is enough here. Read more strictly it asks for exploitation of work or
  services through the marriage. The witness meets that too, and the conflict is the same (`conflict_if_exploitation_through_marriage`).
* The state offence of international trafficking (Krivični zakon Bosne i Hercegovine čl. 186 st. 1, at least five years) covers exploitation
  'u državi u kojoj to lice nema prebivalište ili čiji nije državljanin'. No clause says that čl. 207a gives way to it. It is written as
  an exception of čl. 207a all the same, the reading least favourable to the finding, and the witness is a citizen of the other country
  with residence there. Where it does apply its floor is five years too, so čl. 212a st. 2 stays apart from it (`state_offence_is_apart_too`).
* Specialty. As written the conditions cross (`conflict`), also when only journeys to a forced marriage are compared
  (`conflict_same_alternative`): čl. 212a needs the border and no force or deceit in the journey; čl. 207a needs one of its means and no
  border. The readings not taken: `settled_if_only_abroad` (čl. 207a prevails), `settled_if_means_always` (čl. 212a prevails), both together
  `conflict_if_both`.
* Later rule: provisions of one act are not ordered by *posterior*.
-/

namespace BihLaw.Findings.Bih3638

/-- What is done with the person. -/
inductive Act where
  /-- 'odvede u inostranstvo' (čl. 212a st. 2); who takes a person there also 'preveze' them (čl. 207a) -/
  | takeAbroad
  /-- 'navede da ode u inostranstvo' without taking them (čl. 212a st. 2) -/
  | induceToGoAbroad
  /-- 'preveze' or 'prebaci' inside the country (čl. 207a) -/
  | transportInside
  /-- Another act of čl. 207a st. 1: 'vrbuje', 'preda', 'proda', 'kupi', 'sakrije', 'primi', 'drži', … -/
  | otherTrafficking
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- The acts of čl. 212a st. 2. -/
def Act.abroad : Act → Bool
  | .takeAbroad | .induceToGoAbroad => true
  | _ => false

/-- The acts of čl. 207a st. 1. -/
def Act.trafficking : Act → Bool
  | .takeAbroad | .transportInside | .otherTrafficking => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- That the person be made to marry by force or threat (čl. 212a st. 1, 2), a 'prisilni brak' (čl. 207a). -/
  | forcedMarriage
  /-- Another purpose of čl. 207a st. 1. -/
  | otherExploitation
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- One person's intended act towards another. -/
structure Case where
  /-- The victim is under 18: čl. 207b (trafficking in children) then takes the place of čl. 207a. -/
  child : Bool
  act : Act
  purpose : Purpose
  /-- 'silom ili prijetnjom upotrebe sile ili drugim oblicima prinude, otmicom, prevarom ili obmanom, zloupotrebom …' (čl. 207a st. 1). -/
  means : Bool
  /-- The person's work or services are to be exploited through the marriage or otherwise. -/
  exploitsWork : Bool
  /-- To be exploited in a country where they have no residence or whose citizen they are not (state KZ čl. 186 st. 1). -/
  strangerThere : Bool
  /-- The person was then made to marry (čl. 212a st. 1). -/
  marriageForced : Bool
  /-- An official in the exercise of duty (čl. 207a st. 2). -/
  officialOnDuty : Bool
  /-- Grave harm to health, grievous injury or death was caused (čl. 207a st. 5). -/
  graveHarm : Bool
  /-- Done within a group (čl. 207c st. 1, 2). -/
  inGroup : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- What takes a case out of čl. 207a st. 1: a child (čl. 207b st. 1), the graver forms (st. 2, 5, čl. 207c st. 1, 2), and the state
offence of international trafficking (an inference, see above). -/
def graver207a : List (Exception Case) :=
  [{ source := kzSource "čl. 207b st. 1", holds := fun s => s.child = true },
   { source := kzSource "čl. 207a st. 2", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 207a st. 5", holds := fun s => s.graveHarm = true },
   { source := kzSource "čl. 207c st. 1, 2", holds := fun s => s.inGroup = true },
   { source := stateSource "čl. 186 st. 1", holds := fun s => s.strangerThere = true }]

/-- Čl. 207a st. 1: "Ko silom ili prijetnjom upotrebe sile ili drugim oblicima prinude, otmicom, prevarom ili obmanom, … vrbuje, preveze,
prebaci, preda, proda, kupi, posreduje u prodaji, sakrije, primi ili drži drugo lice … u svrhu iskorištavanja ili eksploatacije njegovog
rada i usluga putem … sklapanja prisilnog ili ugovorenog braka, … kaznit će se kaznom zatvora od najmanje pet godina."

Conditions encoded: one of the means; one of the acts; one of the purposes. Compliant: five to 20 years (čl. 43 st. 1). -/
def range207a : Norm Case Months :=
  { source := kzSource "čl. 207a st. 1"
    scope := fun s => s.means = true ∧ s.act.trafficking = true ∧ s.purpose ≠ .none
    exceptions := graver207a
    deontic := .duty fun _ c => 60 ≤ c ∧ c ≤ 240 }

/-- Čl. 207a st. 1 on the stricter reading: work or services must be exploited, also through the marriage. -/
def range207aNarrow : Norm Case Months :=
  { range207a with
    scope := fun s => s.means = true ∧ s.act.trafficking = true ∧ s.purpose ≠ .none ∧ s.exploitsWork = true }

/-- Čl. 212a st. 2: "Ko radi učinjenja djela iz stava 1 ovoga člana drugo lice odvede u inostranstvo ili je u istom cilju navede da ode u
inostranstvo, kaznit će se kaznom zatvora do tri godine." St. 1: "Ko upotrebom sile ili prijetnjom prisili drugo lice da zaključi brak,
kaznit će se kaznom zatvora od šest mjeseci do pet godina."

Conditions encoded: taking a person abroad or inducing them to go; the aim of forcing them to marry. Once the marriage is forced, st. 1
is taken to stand in the place of st. 2 (an exception; the witness is not married). Compliant: 30 days (čl. 43 st. 1), here one month, to
three years. -/
def range212a : Norm Case Months :=
  { source := kzSource "čl. 212a st. 2"
    scope := fun s => s.act.abroad = true ∧ s.purpose = .forcedMarriage
    exceptions := [{ source := kzSource "čl. 212a st. 1", holds := fun s => s.marriageForced = true }]
    deontic := .duty fun _ c => 1 ≤ c ∧ c ≤ 36 }

/-- Witness: relatives tell a woman of 20, visiting them in Brčko, that they are driving her home to the neighbouring country where she
lives and whose citizen she also is. They drive her to a village there, to force her to marry and work in the husband's household. She
escapes at the border. -/
def witness : Case :=
  { child := false, act := .takeAbroad, purpose := .forcedMarriage, means := true, exploitsWork := true, strangerThere := false,
    marriageForced := false, officialOnDuty := false, graveHarm := false, inGroup := false }

/-- Under čl. 212a only: she is taken abroad openly, without force or deceit; the threats are to come there. -/
def noMeans : Case := { witness with means := false }

/-- Under čl. 207a only: she is taken by deceit to a village in the same country. -/
def insideCountry : Case := { witness with act := .transportInside }

theorem collide : Collide range212a range207a witness := by
  refine ⟨⟨by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking], by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]⟩, ⟨by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking], by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: relatives drive a woman of 20 abroad by deceit, to a country where she lives and whose citizen she is, to force
her to marry there. They take a person abroad to force a marriage (čl. 212a st. 2: up to three years) and transport a person by deceit for
exploitation by a forced marriage (čl. 207a st. 1: at least five years). Every sentence breaks one of the two ranges. Neither article
names the other and the conditions cross. -/
theorem conflict :
    GenuineConflict range212a range207a :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noMeans) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]))
      (not_moreSpecific_of (t := insideCountry) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_narrow : Collide range212a range207aNarrow witness := by
  refine ⟨⟨by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking], by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]⟩, ⟨by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking], by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The same conflict when čl. 207a asks for exploitation of work or services beyond the marriage itself. -/
theorem conflict_if_exploitation_through_marriage :
    GenuineConflict range212a range207aNarrow :=
  ⟨witness, collide_narrow,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noMeans) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]))
      (not_moreSpecific_of (t := insideCountry) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]) (by simp [range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Act.abroad, Act.trafficking]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The floor of the state offence (čl. 186 st. 1, at least five years) is above the ceiling of čl. 212a st. 2 as well. -/
theorem state_offence_is_apart_too (c : Nat) : ¬ ((1 ≤ c ∧ c ≤ 36) ∧ (60 ≤ c ∧ c ≤ 240)) := by omega

/-! ## The shared alternative alone, and the readings that settle it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

theorem collide_part {S : Type} (e : S → Case) (s : S) (h : e s = witness) :
    Collide (onPart e range212a) (onPart e range207a) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- Taking an adult to a forced marriage. -/
structure Journey where
  abroad : Bool
  means : Bool
  deriving DecidableEq, Repr

def Journey.case (s : Journey) : Case :=
  { witness with act := if s.abroad then .takeAbroad else .transportInside, means := s.means }

/-- Compared on journeys to a forced marriage alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Journey.case range212a) (onPart Journey.case range207a) :=
  ⟨⟨true, true⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) (by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]) (by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]))
      (not_moreSpecific_of (t := ⟨false, true⟩) (by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]) (by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: only journeys abroad are compared (`Bool`: by one of the means). Čl. 207a is then the narrower and prevails. -/
theorem settled_if_only_abroad :
    Settled (onPart (fun x : Bool => Journey.case ⟨true, x⟩) range207a)
      (onPart (fun x : Bool => Journey.case ⟨true, x⟩) range212a) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking], false, by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking], by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: who takes a person to a forced marriage always uses one of the means (`Bool`: abroad). Čl. 212a st. 2 is then the
narrower and prevails. Against it: the force of čl. 212a st. 1 is only the aim of st. 2. -/
theorem settled_if_means_always :
    Settled (onPart (fun x : Bool => Journey.case ⟨x, true⟩) range212a)
      (onPart (fun x : Bool => Journey.case ⟨x, true⟩) range207a) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking], false, by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking], by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both of those readings together: the conditions are the same and no rule decides. -/
theorem conflict_if_both :
    GenuineConflict (onPart (fun _ : Unit => witness) range212a) (onPart (fun _ : Unit => witness) range207a) :=
  ⟨(), collide_part _ _ rfl,
    unsettled_within_act rfl rfl (fun _ => by simp [onPart, range212a, range207a, range207aNarrow, graver207a, witness, noMeans, insideCountry, Journey.case, Act.abroad, Act.trafficking])
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela … sud će prvo utvrditi kazne za svako od
tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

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

/-- A range that speaks only of the sentence for its own offence. -/
def ifTwo (o : Offence) (n : Norm Case Months) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s x => x.offence = o → f s x.months
      | .permission p => .permission fun s x => x.offence = o ∧ p s x.months }

/-- On the reading not taken (two offences) nothing collides: the range of the one does not touch a sentence fixed for the other. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo .first range212a) (ifTwo .second range207a) s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 6⟩ ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih3638
