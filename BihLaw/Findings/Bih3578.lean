import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3578: a witness in criminal proceedings led to a false statement by a threat: one to ten years (čl. 241 st. 1) vs six months to five years (čl. 236 st. 1)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2453.

Both articles are still as 37/03 wrote them.

Modelling choices.
* 'Sudski postupak' (čl. 236) takes in the criminal trial: the article names the judicial procedure without excepting it, and čl. 235 st. 1 and 3, on the false statement itself, uses the same list and treats the criminal procedure as part of it.
* 'Navede' needs a false statement that was given; 'kako bi naveo' only the aim.
* Is one offence the special one? The conditions cross: čl. 236 reaches civil, misdemeanour, administrative and disciplinary procedures; čl. 241 st. 1 reaches the failed try, a statement or proof prevented, and a statement of someone who
  is neither witness nor expert (a co-accused), because it names nobody. Among criminal procedures čl. 236 is the narrower (`settled_if_only_criminal`), among completed cases čl. 241 (`settled_if_only_completed`): the two point
  opposite ways. If the attempt of čl. 236 (čl. 26 st. 1) is counted with it, the conditions still cross by the co-accused (`conflict_if_attempt_counts`), but for witnesses alone čl. 241 is then the narrower
  (`settled_if_attempt_and_only_witnesses`).
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, the same threat to the same witness, the same false statement, and the same interest, evidence in justice (both stand in
  chapter XX). Were they two, nothing would collide: `no_collision_if_two`.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it
  (čl. 48 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). 'Najmanje tri godine' runs to the
  general maximum of 20 years (čl. 42 st. 1). Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: every witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih3578

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

inductive Means where
  | force
  | threat
  | intimidation
  /-- 'drugim oblikom prisile' (čl. 236) that is neither force, threat nor intimidation. -/
  | otherCoercion
  | promisedBenefit
  /-- An undue benefit offered or given on the spot; čl. 236 speaks only of the promise. -/
  | givenBenefit
  deriving DecidableEq

inductive Person where
  | witness
  | expert
  /-- An accused, whose statement can burden another. -/
  | coAccused
  deriving DecidableEq

inductive Proceeding where
  | criminal
  | otherJudicial
  | misdemeanour
  | administrative
  | disciplinary
  deriving DecidableEq

inductive Aim where
  | falseStatement
  /-- 'spriječio davanje iskaza ili izvođenje dokaza' (čl. 241 st. 1) -/
  | noEvidence
  deriving DecidableEq

/-- Somebody works on a person who is to give evidence. -/
structure Case where
  means : Means
  person : Person
  proceeding : Proceeding
  /-- 'pred institucijama Bosne i Hercegovine' (čl. 236) -/
  beforeInstitutions : Bool
  /-- 'koji se vodi po zakonu Bosne i Hercegovine' (čl. 241) -/
  underStateLaw : Bool
  aim : Aim
  /-- The false statement was given. -/
  succeeded : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool

/-- One to ten years. -/
def bandObstruct (s : Case) (m : Nat) : Prop := (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120

/-- Six months to five years. -/
def bandLead (s : Case) (m : Nat) : Prop := (if s.mitigated then 1 else 6) ≤ m ∧ m ≤ 60

/-- Čl. 241 st. 1: 'Ko koristi fizičku silu, prijetnju, zastrašivanje ili obećava, nudi ili daje nedopuštenu korist, kako bi naveo na davanje lažnog iskaza ili spriječio davanje iskaza ili izvođenje dokaza u krivičnom postupku koji se
vodi po zakonu Bosne i Hercegovine, kaznit će se kaznom zatvora od jedne do deset godina.' -/
def obstruct : Norm Case Nat :=
  { source := kzSource "čl. 241 st. 1"
    scope := fun s => s.means ≠ .otherCoercion ∧ s.proceeding = .criminal ∧ s.underStateLaw = true
    deontic := .permission bandObstruct }

/-- Čl. 236 st. 1: 'Ko svjedoka ili vještaka u sudskom, prekršajnom, upravnom ili disciplinskom postupku pred institucijama Bosne i Hercegovine, silom, prijetnjom ili drugim oblikom prisile, ili obećanjem dara ili kakve druge koristi
navede na lažan iskaz, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' Every kind of proceeding of `Proceeding` is on its list. -/
def lead : Norm Case Nat :=
  { source := kzSource "čl. 236 st. 1"
    scope := fun s => s.means ≠ .givenBenefit ∧ s.person ≠ .coAccused ∧ s.beforeInstitutions = true ∧ s.aim = .falseStatement ∧ s.succeeded = true
    deontic := .duty bandLead }

/-- Witness: by threats somebody gets a witness at a criminal trial before the Court of Bosnia and Herzegovina to testify falsely. -/
def witness : Case :=
  { means := .threat, person := .witness, proceeding := .criminal, beforeInstitutions := true, underStateLaw := true, aim := .falseStatement, succeeded := true, mitigated := false }

/-- Čl. 236 only: the same in a civil suit. -/
def civil : Case := { witness with proceeding := .otherJudicial }

/-- Čl. 241 only: a co-accused is threatened into burdening another falsely. -/
def coAccused : Case := { witness with person := .coAccused }

/-- The witness in words: a person threatens a witness, who then testifies falsely at a criminal trial before the Court of Bosnia and Herzegovina under the state's criminal procedure law. They led a witness in a judicial procedure to a false
statement by threat (čl. 236 st. 1: six months to five years) and used a threat to bring about a false statement in criminal procedure (čl. 241 st. 1: one to ten years). Eight years are allowed by the second and above the ceiling of the
first. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict obstruct lead :=
  ⟨witness, ⟨by simp [Norm.applies, obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused], by simp [Norm.applies, obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused], 96, by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused], by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with succeeded := false }) (by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused]) (by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused]))
      (not_moreSpecific_of (t := civil) (by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused]) (by simp [obstruct, lead, bandObstruct, bandLead, witness, civil, coAccused]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The attempt, and the readings that settle the pair -/

/-- Čl. 236 st. 1 with its attempt (čl. 26 st. 1: punishable where three years or more can be imposed), so whether or not the statement was given. -/
def leadWithAttempt : Norm Case Nat :=
  { lead with scope := fun s => s.means ≠ .givenBenefit ∧ s.person ≠ .coAccused ∧ s.beforeInstitutions = true ∧ s.aim = .falseStatement }

/-- With the attempt counted the conditions still cross: the co-accused on one side, the civil suit on the other. -/
theorem conflict_if_attempt_counts : GenuineConflict obstruct leadWithAttempt :=
  ⟨witness, ⟨by simp [Norm.applies, obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused], by simp [Norm.applies, obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused], 96, by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused], by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := coAccused) (by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused]) (by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused]))
      (not_moreSpecific_of (t := civil) (by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused]) (by simp [obstruct, lead, leadWithAttempt, bandObstruct, bandLead, witness, civil, coAccused]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Nat) : Norm S Nat :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Reading not taken: only criminal procedures are compared (`Bool`: was the statement given). Čl. 236 st. 1 is then narrower and the lighter band prevails. -/
theorem settled_if_only_criminal :
    Settled (onPart (fun x : Bool => { witness with succeeded := x }) lead) (onPart (fun x : Bool => { witness with succeeded := x }) obstruct) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, lead, obstruct, witness, civil, coAccused], false, by simp [onPart, lead, obstruct, witness, civil, coAccused], by simp [onPart, lead, obstruct, witness, civil, coAccused]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: only witnesses who did testify falsely under a threat are compared, by the kind of procedure. Čl. 241 st. 1 is then narrower and one to ten years prevail. -/
theorem settled_if_only_completed :
    Settled (onPart (fun x : Proceeding => { witness with proceeding := x }) obstruct) (onPart (fun x : Proceeding => { witness with proceeding := x }) lead) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, lead, obstruct, witness, civil, coAccused], .otherJudicial, by simp [onPart, lead, obstruct, witness, civil, coAccused], by simp [onPart, lead, obstruct, witness, civil, coAccused]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: the attempt of čl. 236 counts and only witnesses under a threat are compared, by the procedure and the result. Čl. 241 st. 1 is then narrower. This is the main doubt on *lex specialis*. -/
theorem settled_if_attempt_and_only_witnesses :
    Settled (onPart (fun x : Proceeding × Bool => { witness with proceeding := x.1, succeeded := x.2 }) obstruct)
      (onPart (fun x : Proceeding × Bool => { witness with proceeding := x.1, succeeded := x.2 }) leadWithAttempt) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; simp [onPart, leadWithAttempt, witness], (.otherJudicial, true), by simp [onPart, leadWithAttempt, witness], by simp [onPart, obstruct]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := obstruct.source, scope := obstruct.scope, exceptions := obstruct.exceptions
    deontic := .permission fun s f => f.first = true ∧ bandObstruct s f.months }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := lead.source, scope := lead.scope, exceptions := lead.exceptions
    deontic := .duty fun s f => f.first = false → bandLead s f.months }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3578
