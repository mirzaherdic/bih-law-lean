import BihLaw.Defeasible

/-!
# BIH-3634, blind cross-check (MH-2722)

Independent second formalization, from the claim and the corpus text only. Čl. 216 st. 2 punishes the parent, adopter, guardian or other person
who ill-treats a child; čl. 178a st. 2 punishes whoever ill-treats a child, or treats it in a way that offends human dignity, and so harms
its psychological integrity.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo': each provision allows every sentence of its
range and forbids every other. Prison lasts from 30 days to 20 years (čl. 43 st. 1); 30 days are written as one month. Čl. 50 and 51 lower
a minimum and never lift a maximum.
-/

namespace BihLaw.Findings.Bih3634CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least prison sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three
years to one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- Who acts. -/
inductive Offender where
  | parent
  /-- 'usvojilac, staralac' -/
  | adopterOrGuardian
  /-- another person who has duties of care or upbringing towards the child -/
  | otherCarer
  /-- a person with no such duties -/
  | outsider
  deriving DecidableEq

/-- One person's intended treatment of one victim. -/
structure Situation where
  /-- the victim's age in full years -/
  victimAge : Nat
  offender : Offender
  /-- 'zlostavi' / 'zlostavlja' -/
  illTreats : Bool
  /-- 'postupa na način kojim se vrijeđa ljudsko dostojanstvo' -/
  offendsDignity : Bool
  /-- 'time naruši njegov psihički integritet' -/
  psychologicalHarm : Bool
  /-- forced or excessive work, begging, or inducing to harmful conduct for gain (the other acts of čl. 216 st. 2) -/
  exploits : Bool
  /-- a result named in čl. 216 st. 3: grave injury, begging, prostitution, delinquency -/
  graveResult : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- A child: under 18 (čl. 2 st. 13). -/
def Situation.child (s : Situation) : Prop := s.victimAge < 18

/-- Čl. 216 st. 2: 'Kaznom iz stava 1 ovoga člana [od tri mjeseca do tri godine] kaznit će se roditelj, usvojilac, staralac ili drugo lice koje
zlostavi dijete, prisili ga na rad koji ne odgovara njegovoj životnoj dobi, ili na pretjerani rad, ili na prosjačenje, ili ga iz koristoljublja
navodi na ponašanje koje je štetno za njegov razvoj.' `anyone` is the reading of 'drugo lice': `false`, a person who looks after the child like
those named before it (st. 1 speaks of 'svoje dužnosti zbrinjavanja ili odgoja djeteta', and a list of three carers would be idle if everyone
were meant); `true`, everyone. The graver results have st. 3. -/
def illTreatment (anyone : Bool) : Norm Situation Nat where
  source := kz "čl. 216 st. 2 u vezi sa st. 1, čl. 2 st. 13, čl. 49 st. 1"
  scope s := (anyone = true ∨ s.offender ≠ .outsider) ∧ s.child ∧ (s.illTreats = true ∨ s.exploits = true)
  exceptions := [{ source := kz "čl. 216 st. 3", holds := fun s => s.graveResult = true }]
  deontic := .duty fun s p => InRange s.mitigating 3 36 p

/-- Čl. 178a st. 1: 'Ko zlostavlja drugog ili prema njemu postupa na način kojim se vrijeđa ljudsko dostojanstvo i time naruši njegov psihički
integritet'; st. 2: 'Ako je djelo iz stava 1 ovog člana učinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet
godina.' -/
def psychologicalViolence : Norm Situation Nat where
  source := kz "čl. 178a st. 2 u vezi sa st. 1, čl. 2 st. 13, čl. 49 st. 1"
  scope s := s.child ∧ (s.illTreats = true ∨ s.offendsDignity = true) ∧ s.psychologicalHarm = true
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- A mother torments her son of nine for months, by shutting him in and threatening him, until his psychological integrity is harmed. -/
def witness : Situation :=
  { victimAge := 9, offender := .parent, illTreats := true, offendsDignity := true, psychologicalHarm := true, exploits := false
    graveResult := false, mitigating := false }

/-- Only čl. 216: the ill-treatment leaves no psychological harm. -/
def noHarm : Situation := { witness with psychologicalHarm := false }

/-- Only čl. 178a: a neighbour does the same. -/
def neighbour : Situation := { witness with offender := .outsider }

/-- Only čl. 178a whoever 'drugo lice' is: humiliating treatment that is not ill-treatment, the second act čl. 178a st. 1 names. -/
def humiliation : Situation := { neighbour with illTreats := false }

/-- The conditions cross within one act, with no clause on priority, on both readings of 'drugo lice'. -/
theorem unsettled (anyone : Bool) :
    ¬ Settled psychologicalViolence (illTreatment anyone) ∧ ¬ Settled (illTreatment anyone) psychologicalViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := humiliation)
      (by simp [psychologicalViolence, Situation.child, humiliation, neighbour, witness])
      (by simp [illTreatment, humiliation, neighbour, witness]))
    (not_moreSpecific_of (t := noHarm) (by simp [illTreatment, Situation.child, noHarm, witness])
      (by simp [psychologicalViolence, noHarm, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- For every carer and with or without mitigating circumstances: čl. 178a st. 2 allows four years of prison, čl. 216 st. 2 stops at three.
The offender may be a guardian outside the family, so the result does not wait on čl. 218 (domestic violence). -/
theorem genuine_at (anyone m : Bool) (o : Offender) (ho : o ≠ .outsider) :
    GenuineConflictAt psychologicalViolence (illTreatment anyone) { witness with offender := o, mitigating := m } := by
  refine ⟨⟨?_, ?_, 48, ?_, ?_⟩, unsettled anyone⟩
  · simp [Norm.applies, psychologicalViolence, Situation.child, witness]
  · simp [Norm.applies, illTreatment, Situation.child, witness, ho]
  · cases m <;> simp [InRange, mitigatedFloor]
  · simp [InRange]

/-- The mother who torments her son, with 'drugo lice' read as another carer. -/
theorem conflict : GenuineConflict psychologicalViolence (illTreatment false) :=
  ⟨_, genuine_at false false .parent (by decide)⟩

/-- The same if 'drugo lice' were everyone. -/
theorem conflict_if_anyone : GenuineConflict psychologicalViolence (illTreatment true) :=
  ⟨_, genuine_at true false .parent (by decide)⟩

/-- Without mitigation the ranges also differ at the bottom: four months are allowed by čl. 216 st. 2 alone. -/
theorem lower_end : InRange false 3 36 4 ∧ ¬ InRange false 6 60 4 := by simp [InRange]

/-- Čl. 178a st. 2 by the act of ill-treatment alone, its first alternative. -/
def psychologicalByIllTreatment : Norm Situation Nat :=
  { psychologicalViolence with scope := fun s => s.child ∧ s.illTreats = true ∧ s.psychologicalHarm = true }

/-- Control: compared by ill-treatment alone, the pair stays unsettled where 'drugo lice' is another carer. -/
theorem unsettled_by_act : ¬ Settled psychologicalByIllTreatment (illTreatment false) ∧
    ¬ Settled (illTreatment false) psychologicalByIllTreatment :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := neighbour)
      (by simp [psychologicalByIllTreatment, Situation.child, neighbour, witness])
      (by simp [illTreatment, neighbour, witness]))
    (not_moreSpecific_of (t := noHarm) (by simp [illTreatment, Situation.child, noHarm, witness])
      (by simp [psychologicalByIllTreatment, noHarm, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: only if both were taken together, 'drugo lice' as everyone and ill-treatment compared alone, would čl. 178a st. 2 be the narrower
rule and prevail. -/
theorem settled_if_anyone_and_by_act : Settled psychologicalByIllTreatment (illTreatment true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl rfl, h.1, Or.inl h.2.1⟩,
      noHarm, by simp [illTreatment, Situation.child, noHarm, witness],
      by simp [psychologicalByIllTreatment, noHarm, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 3 36 a ∧ InRange false 6 60 b := ⟨12, 48, by simp [InRange]⟩

end BihLaw.Findings.Bih3634CrossCheck
