import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3571: inducing a foreign minor to prostitution for gain: at least ten years (state Krivični zakon čl. 186 st. 2) vs six months to five years (čl. 187 st. 1)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2452.

Modelling choices.
* Conduct: the sentence the court fixes for the one act, in months (čl. 42 st. 2). Čl. 48 st. 1 binds the court to 'granice koje su zakonom propisane za to krivično
  djelo'. The two ranges share no sentence, so both are duties. Mitigation (čl. 49, 50 st. 1 tač. a) can bring ten years down to five, which is the ceiling of
  čl. 187; it needs a ground, and the witness has none.
* One offence or two: the same act against the same minor. Čl. 186 st. 2 names 'navodi' and 'prostitucijom' itself, so the articles describe one offence twice.
  The other reading is `no_collision_if_two`.
* Specialty. The conditions cross as written (`conflict`) and also on the one act and purpose both name (`conflict_same_alternative`): čl. 187 asks for gain,
  čl. 186 does not (st. 7: exploitation is 'prostituciju drugog lica', with no word on gain); čl. 186 st. 2 asks for a victim under 18, čl. 187 does not. If exploitation by
  prostitution were always for gain, čl. 186 st. 2 would be the narrower rule and prevail (`settled_if_exploitation_for_gain`).
* Sexual services for gain and exploitation by prostitution are one purpose here. The foreign state ('u državi u kojoj to lice nema prebivalište ili čiji nije
  državljanin') stands in both articles in the same words.
* The offender is an adult: juveniles are not sentenced to prison (čl. 42 st. 3).
-/

namespace BihLaw.Findings.Bih3571

/-- What is done to the victim. -/
inductive Act where
  /-- 'vrbuje' (čl. 186) -/
  | recruit
  /-- 'navodi' (both; čl. 187 adds 'podstiče ili namamljuje') -/
  | induce
  /-- 'preveze', 'sakrije' or 'primi' (čl. 186) -/
  | transportHideReceive
  /-- 'preda' (čl. 186); who hands over also enables the handing over (čl. 187) -/
  | handOver
  /-- 'na drugi način omogući njegovu predaju drugome' without handing over (čl. 187) -/
  | enableHandOver
  /-- 'učestvuje u organiziranju ili vođenju pružanja seksualnih usluga' (čl. 187) -/
  | organise
  deriving DecidableEq, Repr

/-- The acts of čl. 186 st. 2. -/
def Act.trafficking : Act → Bool
  | .recruit | .induce | .transportHideReceive | .handOver => true
  | _ => false

/-- The acts of čl. 187 st. 1. -/
def Act.prostituting : Act → Bool
  | .induce | .handOver | .enableHandOver | .organise => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- Prostitution, the giving of sexual services. -/
  | prostitution
  /-- Another exploitation of čl. 186 st. 2: forced labour, slavery, removal of organs, … -/
  | otherExploitation
  | none
  deriving DecidableEq, Repr

/-- 'u svrhu iskorištavanja' (čl. 186 st. 2, 7). -/
def Purpose.exploitation : Purpose → Bool
  | .none => false
  | _ => true

/-- One adult's act against another person. -/
structure Case where
  /-- The victim 'nije navršilo 18 godina života'. -/
  minor : Bool
  /-- The offender knew, or accepted, that the victim is under 18 (intent, čl. 35). -/
  awareOfAge : Bool
  /-- 'u državi u kojoj to lice nema prebivalište ili čiji nije državljanin' -/
  foreignState : Bool
  act : Act
  purpose : Purpose
  /-- 'radi zarade ili druge koristi' (čl. 187 st. 1) -/
  gain : Bool
  /-- An official in the exercise of duty (čl. 186 st. 3). -/
  officialOnDuty : Bool
  /-- Graver harm to health, grievous injury or death (čl. 186 st. 6). -/
  graveHarm : Bool
  /-- Done as a member of a group for organised crime (čl. 250). -/
  organisedCrime : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The sentence of prison, in months. -/
abbrev Sentence := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- Čl. 186 st. 2: "Ko vrbuje, navodi, preveze, preda, sakrije ili primi lice koje nije navršilo 18 godina života u svrhu iskorištavanja prostitucijom ili drugim
oblikom seksualnog iskorištavanja, prisilnim radom ili uslugama, … ili u svrhu kakvog drugog iskorištavanja u državi u kojoj to lice nema prebivalište ili čiji nije
državljanin kaznit će se kaznom zatvora od najmanje deset godina."

Conditions encoded: one of the six acts; a victim under 18, covered by intent; exploitation of any kind; the foreign state. No force, deceit or gain is asked for (st. 1 names
those means for adults), and consent does not matter (st. 9). St. 3 and 6 are graver forms with their own ranges. Compliant: ten to 20 years (čl. 42 st. 1); five with
mitigation (čl. 50 st. 1 tač. a). -/
def trafficking : Norm Case Sentence :=
  { source := kzSource "čl. 186 st. 2"
    scope := fun s => s.minor = true ∧ s.awareOfAge = true ∧ s.foreignState = true ∧ s.act.trafficking = true ∧ s.purpose.exploitation = true
    exceptions :=
      [{ source := kzSource "čl. 186 st. 3", holds := fun s => s.officialOnDuty = true },
       { source := kzSource "čl. 186 st. 6", holds := fun s => s.graveHarm = true }]
    deontic := .duty fun s c => (if s.mitigated then 60 else 120) ≤ c ∧ c ≤ 240 }

/-- Čl. 187 st. 1: "Ko radi zarade ili druge koristi navodi, podstiče ili namamljuje drugog na pružanje seksualnih usluga ili na drugi način omogući njegovu predaju
drugome radi pružanja seksualnih usluga ili na bilo koji način učestvuje u organiziranju ili vođenju pružanja seksualnih usluga u državi u kojoj to lice nema
prebivalište ili čiji nije državljanin kaznit će se kaznom zatvora u trajanju od šest mjeseci do pet godina."

Conditions encoded: gain; one of the acts; sexual services; the foreign state. 'Drugog' is a person of any age. A member of a group for organised crime is punished under čl. 250 st. 2 (at least five
years), an exception here. Compliant: six months to five years; čl. 50 has no lower limit for a floor of six months. -/
def prostitution : Norm Case Sentence :=
  { source := kzSource "čl. 187 st. 1"
    scope := fun s => s.foreignState = true ∧ s.act.prostituting = true ∧ s.purpose = .prostitution ∧ s.gain = true
    exceptions := [{ source := kzSource "čl. 250 st. 2", holds := fun s => s.organisedCrime = true }]
    deontic := .duty fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Witness: a private person, alone, persuades a 16-year-old foreign citizen in BiH, whose age they know, to give sexual services, and keeps the money. -/
def witness : Case :=
  { minor := true, awareOfAge := true, foreignState := true, act := .induce, purpose := .prostitution, gain := true, officialOnDuty := false,
    graveHarm := false, organisedCrime := false, mitigated := false }

/-- Under čl. 186 only: the same, not for gain. -/
def noGain : Case := { witness with gain := false }

/-- Under čl. 187 only: the same with an adult. -/
def adultVictim : Case := { witness with minor := false, awareOfAge := false }

theorem collide : Collide trafficking prostitution witness := by
  refine ⟨⟨by simp [trafficking, witness, Act.trafficking, Purpose.exploitation], ?_⟩,
    ⟨by simp [prostitution, witness, Act.prostituting], ?_⟩, ?_⟩
  · intro e he
    simp only [trafficking, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro e he
    simp only [prostitution, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]
  · intro c ⟨h₁, h₂⟩
    exact absurd (Nat.le_trans h₁.1 h₂.2) (by decide)

/-- The witness in words: in BiH someone persuades a 16-year-old foreign citizen, whose age they know, to give sexual services and keeps the money. They 'navodi' a person
under 18 for exploitation by prostitution (čl. 186 st. 2: at least ten years) and, for gain, 'navodi' another to sexual services (čl. 187 st. 1: at most five years), both in
a state whose citizen the victim is not. No graver form and no ground for mitigation. Every sentence breaks one of the two ranges; neither article names the other. -/
theorem conflict : GenuineConflict trafficking prostitution :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noGain) (by simp [trafficking, noGain, witness, Act.trafficking, Purpose.exploitation])
        (by simp [prostitution, noGain]))
      (not_moreSpecific_of (t := adultVictim) (by simp [prostitution, adultVictim, witness, Act.prostituting])
        (by simp [trafficking, adultVictim]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The shared alternative alone, and the reading that settles it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Sentence) : Norm S Sentence :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Inducing to prostitution in a foreign state, by age of the victim and gain. -/
structure Inducing where
  minor : Bool
  gain : Bool
  deriving DecidableEq, Repr

def Inducing.case (s : Inducing) : Case := { witness with minor := s.minor, awareOfAge := s.minor, gain := s.gain }

/-- Compared on inducing to prostitution alone, the conditions still cross: the age on one side, gain on the other. -/
theorem conflict_same_alternative : GenuineConflict (onPart Inducing.case trafficking) (onPart Inducing.case prostitution) := by
  refine ⟨⟨true, true⟩, ⟨⟨collide.1.1, ?_⟩, ⟨collide.2.1.1, ?_⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩)
        (by simp [onPart, trafficking, Inducing.case, witness, Act.trafficking, Purpose.exploitation])
        (by simp [onPart, prostitution, Inducing.case]))
      (not_moreSpecific_of (t := ⟨false, true⟩)
        (by simp [onPart, prostitution, Inducing.case, witness, Act.prostituting])
        (by simp [onPart, trafficking, Inducing.case]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.2.1.2 y hy

/-- Reading not taken: exploitation by prostitution is always for gain (`Bool`: the victim is a minor). Čl. 186 st. 2 is then narrower by the age and prevails. -/
theorem settled_if_exploitation_for_gain :
    Settled (onPart (fun m : Bool => Inducing.case ⟨m, true⟩) trafficking) (onPart (fun m : Bool => Inducing.case ⟨m, true⟩) prostitution) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => by simp [onPart, prostitution, Inducing.case, witness, Act.prostituting],
      false, by simp [onPart, prostitution, Inducing.case, witness, Act.prostituting], by simp [onPart, trafficking, Inducing.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence fixed for one of two offences: `first` tells whether it is the one for čl. 186 st. 2. -/
structure Fixing where
  first : Bool
  sentence : Sentence

/-- The range of čl. 186 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := trafficking.source, scope := trafficking.scope
    deontic := .duty fun _ f => f.first = true → 120 ≤ f.sentence ∧ f.sentence ≤ 240 }

/-- The range of čl. 187 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := prostitution.source, scope := prostitution.scope
    deontic := .duty fun _ f => f.first = false → 6 ≤ f.sentence ∧ f.sentence ≤ 60 }

/-- On the reading not taken (two offences) nothing collides: a sentence can be fixed that keeps to both. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, h⟩
  exact h ⟨true, 120⟩ ⟨fun _ => by decide, fun h' => Bool.noConfusion h'⟩

end BihLaw.Findings.Bih3571
