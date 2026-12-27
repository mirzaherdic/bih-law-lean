import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3579: force to stop a prosecutor, judge or police officer in criminal proceedings: at least three years (čl. 241 st. 2) vs three months to three years (čl. 241a st. 1), or one to ten years at an arrest (čl. 241a st. 3)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2453.

Both provisions are from 8/10, which raised čl. 241 st. 2 and inserted čl. 241a.

Modelling choices.
* 'Službeno lice u institucijama Bosne i Hercegovine' (čl. 241a) takes in the judges, prosecutors and police officers of the state. Čl. 241 st. 2 does not ask for a state body: an officer of an entity's police who acts in proceedings under the
  state's criminal procedure law is a 'službena osoba organa za provođenje zakona' (that law, čl. 20 g, counts the police bodies in Bosnia and Herzegovina).
* 'Da spriječi' (čl. 241a st. 1) is read as an act that was in fact prevented, as 'prisili' beside it; čl. 241 st. 2 needs only the aim ('kako bi spriječio').
* Is one offence the special one? The conditions cross: čl. 241a reaches every official act, and forcing one to act; čl. 241 st. 2 reaches the failed try, intimidation, a threat that is not immediate, and officials outside the state's
  institutions. Among completed cases of force čl. 241 st. 2 is the narrower (`settled_if_only_completed`), among criminal proceedings čl. 241a st. 1 (`settled_if_only_proceedings`): the two point opposite ways. If the attempt of
  čl. 241a (čl. 26 st. 1) is counted with it, the conditions still cross by the entity's officer (`conflict_if_attempt_counts`), but for force against state officials alone čl. 241 st. 2 is then the narrower
  (`settled_if_attempt_and_only_state_officials`).
* The graver forms of čl. 241a (st. 2, 3) take their cases from st. 1: exceptions. The release of a provoked offender (st. 4) is a power of the court; the witnesses are not provoked.
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, the same force against the same official, the same official act stopped, both in chapter XX, offences against justice.
  Were they two, nothing would collide: `no_collision_if_two`.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it
  (čl. 48 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). 'Najmanje tri godine' runs to the
  general maximum of 20 years (čl. 42 st. 1). Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: every witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih3579

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

inductive Official where
  | judge
  | prosecutor
  | lawEnforcement
  | other
  deriving DecidableEq

inductive Means where
  | force
  /-- 'prijetnjom da će neposredno upotrijebiti silu' (čl. 241a st. 1) -/
  | threatOfImmediateForce
  | otherThreat
  | intimidation
  deriving DecidableEq

/-- Somebody acts against an official and their official act. -/
structure Case where
  official : Official
  /-- 'u institucijama Bosne i Hercegovine' (čl. 241a) -/
  stateInstitution : Bool
  /-- The duty is 'u vezi s krivičnim postupkom koji se vodi po zakonu Bosne i Hercegovine' (čl. 241 st. 2). -/
  inCriminalProceedings : Bool
  means : Means
  /-- The aim is to stop the act; otherwise to force one. -/
  toPrevent : Bool
  /-- The act was in fact prevented or forced. -/
  succeeded : Bool
  /-- 'koju je preduzelo u okviru svojih ovlaštenja' (čl. 241a st. 1) -/
  withinPowers : Bool
  /-- The official was ill-treated or slightly injured, or a weapon threatened (čl. 241a st. 2). -/
  illTreatedOrWeapon : Bool
  /-- 'prilikom vršenja poslova sigurnosti …, lišenja slobode počinioca krivičnog djela ili čuvanja lica koje je lišeno slobode' (čl. 241a st. 3) -/
  securityOrArrest : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool

/-- At least three years. -/
def bandJustice (s : Case) (m : Nat) : Prop := (if s.mitigated then 12 else 36) ≤ m ∧ m ≤ 240

/-- Three months to three years. -/
def bandOfficial1 (s : Case) (m : Nat) : Prop := (if s.mitigated then 1 else 3) ≤ m ∧ m ≤ 36

/-- One to ten years. -/
def bandOfficial3 (s : Case) (m : Nat) : Prop := (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120

/-- Čl. 241 st. 2: 'Ko koristi fizičku silu, prijetnju ili zastrašivanje kako bi spriječio sudiju, tužioca ili službenu osobu organa za provođenje zakona da vrše službenu dužnost u vezi s krivičnim postupkom koji se vodi po zakonu Bosne i
Hercegovine, kaznit će se kaznom zatvora najmanje tri godine.' -/
def justice : Norm Case Nat :=
  { source := kzSource "čl. 241 st. 2"
    scope := fun s => s.official ≠ .other ∧ s.inCriminalProceedings = true ∧ s.toPrevent = true
    deontic := .permission bandJustice }

/-- The offence of čl. 241a st. 1: 'Ko silom ili prijetnjom da će neposredno upotrijebiti silu da spriječi službeno lice u institucijama Bosne i Hercegovine u vršenju službene radnje koju je preduzelo u okviru svojih ovlaštenja ili ga na
isti način prisili na vršenje službene radnje'. For the forced act its own powers are not asked for. -/
def basic (s : Case) : Prop :=
  (s.means = .force ∨ s.means = .threatOfImmediateForce) ∧ s.stateInstitution = true ∧ (s.toPrevent = true → s.withinPowers = true)

/-- Čl. 241a st. 2, a graver form. -/
def aggravated : Exception Case := { source := kzSource "čl. 241a st. 2", holds := fun s => s.illTreatedOrWeapon = true }

/-- Čl. 241a st. 3, a graver form. -/
def atArrest : Exception Case := { source := kzSource "čl. 241a st. 3", holds := fun s => s.securityOrArrest = true }

/-- Čl. 241a st. 1: 'kaznit će se kaznom zatvora od tri mjeseca do tri godine'. -/
def official1 : Norm Case Nat :=
  { source := kzSource "čl. 241a st. 1"
    scope := fun s => basic s ∧ s.succeeded = true
    exceptions := [aggravated, atArrest]
    deontic := .duty bandOfficial1 }

/-- Witness: by force somebody keeps a prosecutor of the Prosecutor's Office of Bosnia and Herzegovina from inspecting a scene. -/
def witness : Case :=
  { official := .prosecutor, stateInstitution := true, inCriminalProceedings := true, means := .force, toPrevent := true, succeeded := true, withinPowers := true,
    illTreatedOrWeapon := false, securityOrArrest := false, mitigated := false }

/-- Čl. 241a only: an inspector of a state body is kept from an inspection that has nothing to do with criminal proceedings. -/
def inspector : Case := { witness with official := .other, inCriminalProceedings := false }

/-- Čl. 241 st. 2 only: an officer of an entity's police acting in proceedings under the state's law. -/
def entityOfficer : Case := { witness with official := .lawEnforcement, stateInstitution := false }

/-- The witness in words: a person pushes a prosecutor of Bosnia and Herzegovina away from a scene, unhurt, so that the inspection in a criminal investigation cannot be made. By force they stopped an official of a state institution in an
official act (čl. 241a st. 1: three months to three years), and used force to stop a prosecutor's duty in criminal proceedings (čl. 241 st. 2: at least three years). Five years are allowed by the second and above the ceiling of the first.
One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict justice official1 :=
  ⟨witness, ⟨by simp [Norm.applies, justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], by simp [Norm.applies, justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], 60, by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with succeeded := false }) (by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]) (by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]))
      (not_moreSpecific_of (t := inspector) (by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]) (by simp [justice, official1, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## At an arrest -/

/-- Čl. 241a st. 3: 'Ko krivično djelo iz stavova (1) i (2) ovog člana počini prema službenom licu prilikom vršenja poslova sigurnosti Bosne i Hercegovine, lišenja slobode počinioca krivičnog djela ili čuvanja lica koje je lišeno slobode
kaznit će se kaznom zatvora od jedne do deset godina.' -/
def official3 : Norm Case Nat :=
  { source := kzSource "čl. 241a st. 1, 2, 3"
    scope := fun s => basic s ∧ s.succeeded = true ∧ s.securityOrArrest = true
    deontic := .duty bandOfficial3 }

/-- A state police officer is kept by force from arresting a suspect. -/
def arrest : Case := { witness with official := .lawEnforcement, securityOrArrest := true }

/-- At the arrest 15 years are allowed by čl. 241 st. 2 and above the ceiling of čl. 241a st. 3. (The other way round, two years are allowed by st. 3 and below the floor of čl. 241 st. 2.) -/
theorem conflict_arrest : GenuineConflict justice official3 :=
  ⟨arrest, ⟨by simp [Norm.applies, justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer], by simp [Norm.applies, justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer], 180, by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer], by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) (by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer]) (by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer]))
      (not_moreSpecific_of (t := { inspector with securityOrArrest := true }) (by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer]) (by simp [justice, official3, bandJustice, bandOfficial3, arrest, basic, witness, inspector, entityOfficer]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The attempt, and the readings that settle the pair -/

/-- Čl. 241a st. 1 with its attempt (čl. 26 st. 1: punishable where three years can be imposed), so whether or not the act was stopped. -/
def official1WithAttempt : Norm Case Nat := { official1 with scope := basic }

/-- With the attempt counted the conditions still cross: the entity's officer on one side, the inspector on the other. -/
theorem conflict_if_attempt_counts : GenuineConflict justice official1WithAttempt :=
  ⟨witness, ⟨by simp [Norm.applies, justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], by simp [Norm.applies, justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], 60, by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer], by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := entityOfficer) (by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]) (by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]))
      (not_moreSpecific_of (t := inspector) (by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]) (by simp [justice, official1, official1WithAttempt, aggravated, atArrest, bandJustice, bandOfficial1, basic, witness, inspector, entityOfficer]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Nat) : Norm S Nat :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Reading not taken: only criminal proceedings are compared (`Bool`: was the act stopped). Čl. 241a st. 1 is then narrower and the lighter band prevails. -/
theorem settled_if_only_proceedings :
    Settled (onPart (fun x : Bool => { witness with succeeded := x }) official1) (onPart (fun x : Bool => { witness with succeeded := x }) justice) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, justice, official1, basic, witness, inspector, entityOfficer], false, by simp [onPart, justice, official1, basic, witness, inspector, entityOfficer], by simp [onPart, justice, official1, basic, witness, inspector, entityOfficer]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: only acts of state officials that were stopped by force are compared (`Bool`: in criminal proceedings or not). Čl. 241 st. 2 is then narrower and at least three years prevail. -/
theorem settled_if_only_completed :
    Settled (onPart (fun x : Bool => { witness with inCriminalProceedings := x }) justice) (onPart (fun x : Bool => { witness with inCriminalProceedings := x }) official1) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, justice, official1, basic, witness, inspector, entityOfficer], false, by simp [onPart, justice, official1, basic, witness, inspector, entityOfficer], by simp [onPart, justice, official1, basic, witness, inspector, entityOfficer]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: the attempt of čl. 241a counts and only force against state officials is compared, by the proceedings and the result. Čl. 241 st. 2 is then narrower. This is the main doubt on *lex specialis*; against it, čl. 241a
st. 3 names the arrest of an offender, which would then nearly always belong to čl. 241 st. 2. -/
theorem settled_if_attempt_and_only_state_officials :
    Settled (onPart (fun x : Bool × Bool => { witness with inCriminalProceedings := x.1, succeeded := x.2 }) justice)
      (onPart (fun x : Bool × Bool => { witness with inCriminalProceedings := x.1, succeeded := x.2 }) official1WithAttempt) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; simp [onPart, official1WithAttempt, basic, witness], (false, true), by simp [onPart, official1WithAttempt, basic, witness], by simp [onPart, justice]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Added in the cross-check (MH-2537). The attempt counts and only force against police officers is compared, by their body, the proceedings and the
result. The conditions still cross: čl. 241 st. 2 speaks of every 'organ za provođenje zakona', čl. 241a of the state's institutions alone. So for a
police officer of the state the conflict stands also on the division that settles it for judges and prosecutors. -/
theorem conflict_police_if_attempt_counts :
    GenuineConflict (onPart (fun x : Bool × Bool × Bool =>
        { witness with official := .lawEnforcement, stateInstitution := x.1, inCriminalProceedings := x.2.1, succeeded := x.2.2 }) justice)
      (onPart (fun x : Bool × Bool × Bool =>
        { witness with official := .lawEnforcement, stateInstitution := x.1, inCriminalProceedings := x.2.1, succeeded := x.2.2 }) official1WithAttempt) :=
  ⟨(true, true, true),
    ⟨by simp [Norm.applies, onPart, justice, witness],
      by simp [Norm.applies, onPart, official1WithAttempt, official1, aggravated, atArrest, basic, witness],
      60, by simp [onPart, justice, bandJustice, witness], by simp [onPart, official1WithAttempt, official1, bandOfficial1, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := (false, true, true)) (by simp [onPart, justice, witness]) (by simp [onPart, official1WithAttempt, basic, witness]))
      (not_moreSpecific_of (t := (true, false, true)) (by simp [onPart, official1WithAttempt, basic, witness]) (by simp [onPart, justice, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := justice.source, scope := justice.scope, exceptions := justice.exceptions
    deontic := .permission fun s f => f.first = true ∧ bandJustice s f.months }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := official1.source, scope := official1.scope, exceptions := official1.exceptions
    deontic := .duty fun s f => f.first = false → bandOfficial1 s f.months }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3579
