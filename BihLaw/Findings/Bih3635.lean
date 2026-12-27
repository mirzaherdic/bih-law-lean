import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3635: procuring a child for prostitution for gain: one to eight years (Brčko Krivični zakon čl. 207h st. 1) vs at least ten years as trafficking in children (čl. 207b st. 1)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2445.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granicama koje su zakonom propisane za to krivično
  djelo'. Mitigation (čl. 50, 51) needs a ground; the witness has none.
* The shared act is handing the child over: 'preda' (čl. 207b), 'na drugi način omogući njegovu predaju drugome' (čl. 207h). Unlike the
  FBiH twin, čl. 207b does not name 'navodi', so mere persuading is not used; whether it is 'vrbuje' is left open.
* One offence or two: the same act against the same child, for the same sexual services, and the same harm. The other reading is
  `no_collision_if_two`.
* Specialty. As written the conditions cross (`conflict`), also when only handing over for prostitution is compared
  (`conflict_same_alternative`): čl. 207h asks for gain, čl. 207b does not; čl. 207h reaches who only should have known the age, čl. 207b
  does not. The readings not taken: `settled_if_age_split`, `settled_if_exploitation_for_gain`, and both together `conflict_if_both`.
* The witness child is a citizen with residence where it is exploited, so the state offence of international trafficking (Krivični zakon
  Bosne i Hercegovine čl. 186 st. 2) does not come in.
* Later rule: provisions of one act are not ordered by *posterior*; 14/24 left the older article in force.
-/

namespace BihLaw.Findings.Bih3635

/-- What is done to the child. -/
inductive Act where
  /-- 'vrbuje', without persuading the child to sexual services or handing it over (čl. 207b) -/
  | recruit
  /-- 'preveze', 'prebaci', 'sakriva', 'drži' or 'prihvati' (čl. 207b) -/
  | moveHoldReceive
  /-- 'proda', 'kupi' or 'posreduje u prodaji' (čl. 207b); who does it also enables the handing over (čl. 207h) -/
  | trade
  /-- 'preda' (čl. 207b); who hands the child over also enables its handing over (čl. 207h) -/
  | handOver
  /-- 'na drugi način omogući njegovu predaju drugome' without handing it over (čl. 207h) -/
  | enableHandOver
  /-- 'navodi, podstiče ili namamljuje' (čl. 207h) -/
  | induce
  /-- 'učestvuje u organizovanju ili vođenju pružanja seksualnih usluga' (čl. 207h) -/
  | organise
  deriving DecidableEq, Repr

/-- The acts of čl. 207b st. 1. -/
def Act.trafficking : Act → Bool
  | .recruit | .moveHoldReceive | .trade | .handOver => true
  | _ => false

/-- The acts of čl. 207h st. 1. -/
def Act.prostituting : Act → Bool
  | .trade | .handOver | .enableHandOver | .induce | .organise => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- Prostitution (čl. 207b), the giving of sexual services (čl. 207h, headed 'Navođenje djeteta na prostituciju'). -/
  | prostitution
  /-- Another exploitation of čl. 207b st. 1. -/
  | otherExploitation
  /-- No exploitation. -/
  | none
  deriving DecidableEq, Repr

/-- What the perpetrator knew of the victim's age. -/
inductive Age where
  /-- 'znao je' -/
  | knew
  /-- Thought it possible that the victim is a child and accepted it (eventual intent, čl. 37 st. 3). -/
  | accepted
  /-- 'morao i mogao znati' -/
  | shouldHaveKnown
  /-- None of these. -/
  | couldNotKnow
  deriving DecidableEq, Repr

/-- Intent as to the age (čl. 35 st. 1, 2: negligence only where the law says so; čl. 37). -/
def Age.intent : Age → Bool
  | .knew | .accepted => true
  | _ => false

/-- One person's act against another. -/
structure Case where
  /-- The victim is under 18 ('dijete', čl. 2 st. 13). -/
  child : Bool
  act : Act
  purpose : Purpose
  /-- 'radi zarade ili druge koristi' (čl. 207h st. 1). -/
  gain : Bool
  age : Age
  /-- Done to several persons (čl. 207h st. 3; at least two, čl. 2 st. 18). -/
  severalVictims : Bool
  /-- Force, serious threat, deceit, abduction, abuse of position, trust or dependence, or payment to who controls the child
  (čl. 207b st. 2). -/
  graveMeans : Bool
  /-- Within an organised criminal group (čl. 207b st. 5). -/
  inGroup : Bool
  /-- An official in the exercise of duty (čl. 207b st. 6). -/
  officialOnDuty : Bool
  /-- Grievous injury, grave harm to health or death followed (čl. 207b st. 7). -/
  graveHarm : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The graver forms of trafficking in children by who acts or what follows, each with its own range: st. 5 'u sastavu organizovane
kriminalne grupe' and st. 6 'službeno lice u vršenju službe' (at least 12 years), st. 7 'teška tjelesna povreda, teško narušavanje
zdravlja ili smrt' (at least 15). -/
def graver207b : List (Exception Case) :=
  [{ source := kzSource "čl. 207b st. 5", holds := fun s => s.inGroup = true },
   { source := kzSource "čl. 207b st. 6", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 207b st. 7", holds := fun s => s.graveHarm = true }]

/-- Čl. 207b st. 1: "Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi
iskorištavanja ili eksploatacije njegovog rada, vršenja krivičnog djela, prostitucije ili drugih oblika seksualnog iskorištavanja,
pornografije, prisiljavanje na prosjačenje, … ili drugih oblika iskorištavanja, kaznit će se kaznom zatvora od najmanje deset godina."

Conditions encoded: one of the acts; a child; the purpose of exploitation, of any kind; intent, also as to the age. No gain and no force
are asked for, and consent does not matter (st. 8). The graver forms of st. 2 and 5 to 7 are exceptions. Compliant: 10 to 20 years
(čl. 43 st. 1). -/
def range207b : Norm Case Months :=
  { source := kzSource "čl. 207b st. 1"
    scope := fun s => s.child = true ∧ s.act.trafficking = true ∧ s.purpose ≠ .none ∧ s.age.intent = true
    exceptions := { source := kzSource "čl. 207b st. 2", holds := fun s => s.graveMeans = true } :: graver207b
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 207h st. 1: "Ko radi zarade ili druge koristi dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi
način omogući njegovu predaju drugome radi pružanja seksualnih usluga ili na bilo koji način učestvuje u organizovanju ili vođenju
pružanja seksualnih usluga, a znao je ili je morao i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od jedne do osam
godina."

Conditions encoded: gain; a child; one of the acts; sexual services; knew or should have known the age. St. 3 ('prema više lica', one to
ten years) is an exception. Compliant: one to eight years. -/
def range207h : Norm Case Months :=
  { source := kzSource "čl. 207h st. 1"
    scope := fun s => s.child = true ∧ s.act.prostituting = true ∧ s.purpose = .prostitution ∧ s.gain = true ∧
      s.age ≠ .couldNotKnow
    exceptions := [{ source := kzSource "čl. 207h st. 3", holds := fun s => s.severalVictims = true }]
    deontic := .duty fun _ c => 12 ≤ c ∧ c ≤ 96 }

/-- Witness: a private person, alone, hands one 16-year-old, whose age they know and who agrees, over to a client and keeps the money. -/
def witness : Case :=
  { child := true, act := .handOver, purpose := .prostitution, gain := true, age := .knew, severalVictims := false,
    graveMeans := false, inGroup := false, officialOnDuty := false, graveHarm := false }

/-- Under čl. 207b only: the same, not for gain. -/
def noGain : Case := { witness with gain := false }

/-- Under čl. 207h only: the perpetrator did not know the age but should have. -/
def carelessOfAge : Case := { witness with age := .shouldHaveKnown }

theorem collide : Collide range207h range207b witness := by
  refine ⟨⟨by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent], by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]⟩, ⟨by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent], by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: someone hands a 16-year-old, whose age they know, over to a client for sexual services and keeps the money.
They 'preda' a child for prostitution (čl. 207b st. 1: at least ten years) and, for gain, enable its handing over for sexual services
(čl. 207h st. 1: one to eight years). None of the graver forms is met. Every sentence breaks one of the two ranges. Neither article names
the other and the conditions cross. -/
theorem conflict :
    GenuineConflict range207h range207b :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := carelessOfAge) (by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]) (by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]))
      (not_moreSpecific_of (t := noGain) (by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]) (by simp [range207h, range207b, graver207b, witness, noGain, carelessOfAge, Act.trafficking, Act.prostituting, Age.intent]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With several children čl. 207h st. 3 (one to ten years) and čl. 207b st. 1 share one sentence only: exactly ten years. -/
theorem several_share_only_ten_years (c : Nat) : ((12 ≤ c ∧ c ≤ 120) ∧ (120 ≤ c ∧ c ≤ 240)) ↔ c = 120 := by omega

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
    Collide (onPart e range207h) (onPart e range207b) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- Handing one child over for prostitution, by gain and knowledge of the age. -/
structure Handing where
  gain : Bool
  age : Age
  deriving DecidableEq, Repr

def Handing.case (s : Handing) : Case := { witness with gain := s.gain, age := s.age }

/-- Compared on handing over for prostitution alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Handing.case range207h) (onPart Handing.case range207b) :=
  ⟨⟨true, .knew⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, .shouldHaveKnown⟩) (by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]) (by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]))
      (not_moreSpecific_of (t := ⟨false, .knew⟩) (by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]) (by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: only who knew the age is compared (`Bool`: gain). Čl. 207h is then narrower by the gain and prevails. -/
theorem settled_if_age_split :
    Settled (onPart (fun x : Bool => Handing.case ⟨x, .knew⟩) range207h)
      (onPart (fun x : Bool => Handing.case ⟨x, .knew⟩) range207b) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent], false, by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent], by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: exploitation by prostitution is always for gain. Čl. 207b is then narrower by the intent and prevails. -/
theorem settled_if_exploitation_for_gain :
    Settled (onPart (fun x : Age => Handing.case ⟨true, x⟩) range207b)
      (onPart (fun x : Age => Handing.case ⟨true, x⟩) range207h) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent], .shouldHaveKnown, by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent], by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both of those readings together: the conditions are the same and no rule decides. -/
theorem conflict_if_both :
    GenuineConflict (onPart (fun _ : Unit => witness) range207h) (onPart (fun _ : Unit => witness) range207b) :=
  ⟨(), collide_part _ _ rfl,
    unsettled_within_act rfl rfl (fun _ => by simp [onPart, range207h, range207b, graver207b, witness, noGain, carelessOfAge, Handing.case, Act.trafficking, Act.prostituting, Age.intent])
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
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo .first range207h) (ifTwo .second range207b) s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 12⟩ ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih3635
