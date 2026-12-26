import BihLaw.Defeasible

/-!
# BIH-2051, cross-check (MH-1820)

Second formalization, written without reading `BihLaw.Findings.Bih2051` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1820 and the text in `corpus/`.

**The canton** (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 84):
* st. 3: "Odobrenje za specijalizaciju i subspecijalizaciju izdaje Federalni ministar zdravstva na temelju utvrđenog plana
  potrebnih kadrova, kojeg donosi županijsko ministarstvo zdravstva na prijedlog nadležne komore."
* st. 1: whose specialisation may be approved: a health worker with the professional exam and at least a year's
  experience, employed in a health institution, in private practice or with a private practitioner, under 40.
* st. 2: for a worker who is none of these, the federal minister may approve for the needs of listed bodies, and then "nije
  potrebno utvrđivanje godišnjeg plana specijalizacija i subspecijalizacija".

**The Federation** (Zakon o zdravstvenoj zaštiti čl. 154):
* st. 3: "Odobrenje za specijalizaciju, odnosno subspecijalizaciju daje federalni ministar, na osnovu godišnjeg plana
  potrebnih specijalizacija i subspecijalizacija koji donosi na prijedlog kantonalnih ministarstava zdravstva."
* st. 1: a health worker or associate with a licence, employed or in private practice (or with a practitioner), with at
  least a year's experience after the professional exam; st. 2 and 4: the others, for listed bodies, without the plan.

'Koji donosi' has the federal minister as its subject; the Pravilnik (75/20 …) čl. 11 st. 1 and 4 reads it so: the plan 'utvrđuje
Ministarstvo na prijedlog kantonalnih ministarstava', 'za područja kantona'.

**One plan or two.** St. 3 of the canton names a 'plan potrebnih kadrova', the Federation a 'godišnji plan potrebnih
specijalizacija'. The canton's own st. 2 calls the plan it dispenses with 'godišnji plan specijalizacija i
subspecijalizacija', and the only plan its article requires is that of st. 3: so it is the same plan, the one the approval
rests on, and the two laws name different authors of it (`conflict`). If they are nevertheless two plans, each law makes its own
plan the ground of the approval, and a worker on one of them only is approved by one law and not by the other
(`conflict_two_plans`). Only an approval of someone on both plans would then honour both (`both_plans_no_clash`).
-/

namespace BihLaw.Findings.Bih2051CrossCheck

open BihLaw

/-- Where the person works. -/
inductive Post where
  | healthInstitution
  | privatePractice
  | withPractitioner
  /-- none of these (čl. 84 st. 2 of the canton, čl. 154 st. 2 of the Federation) -/
  | elsewhere
  deriving DecidableEq, Repr

/-- A person whose specialisation is to be approved. -/
structure Situation where
  /-- works in Županija Posavska (čl. 1 of the cantonal law) -/
  inCanton : Bool
  /-- 'zdravstveni djelatnik / radnik'; otherwise a 'suradnik / saradnik', whom only the federal article names -/
  healthWorker : Bool
  age : Nat
  passedExam : Bool
  /-- 'odobrenje za samostalan rad' (federal čl. 154 st. 1) -/
  licensed : Bool
  /-- full years of experience after the professional exam -/
  years : Nat
  post : Post
  /-- in the plan the cantonal ministry adopted on the chamber's proposal; used only in the reading of two plans -/
  onCantonalPlan : Bool
  /-- in the annual plan of the federal minister; used only in the reading of two plans -/
  onFederalPlan : Bool
  deriving DecidableEq, Repr

inductive Body where
  | cantonalMinistry
  | federalMinister
  | chamber
  deriving DecidableEq, Repr

/-- The plan on which the approval is based: who adopted it and on whose proposal. -/
structure Plan where
  adoptedBy : Body
  proposedBy : Body
  deriving DecidableEq, Repr

/-- The law of Županija Posavska. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26"
    article }

/-- The federal law. -/
def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13"
    article }

/-- Čl. 84 st. 1 with čl. 1: in the canton, a health worker, professional exam, a year's experience, under 40. -/
def cantonScope (s : Situation) : Prop :=
  s.inCanton = true ∧ s.healthWorker = true ∧ s.passedExam = true ∧ 1 ≤ s.years ∧ s.age < 40

/-- Čl. 154 st. 1: a worker or an associate, licence, a year's experience after the exam; no age limit. -/
def fbihScope (s : Situation) : Prop :=
  s.licensed = true ∧ s.passedExam = true ∧ 1 ≤ s.years

/-- Čl. 84 st. 2: a person with no such post is approved without the plan. -/
def cantonNoPlan : Exception Situation where
  source := cantonLaw "čl. 84 st. 2"
  holds s := s.post = .elsewhere

/-- Čl. 154 st. 4 with st. 2: the same exception. -/
def fbihNoPlan : Exception Situation where
  source := fbihLaw "čl. 154 st. 4"
  holds s := s.post = .elsewhere

/-- Čl. 84 st. 3: the approval rests on the plan the cantonal ministry adopts on the proposal of the competent chamber.
In force 11. 12. 2003 (6/03 of 3. 12. 2003, eighth day). -/
def cantonalPlan : Norm Situation Plan where
  source := cantonLaw "čl. 84 st. 3"
  enacted := 20031211
  scope := cantonScope
  exceptions := [cantonNoPlan]
  deontic := .duty fun _ p => p.adoptedBy = .cantonalMinistry ∧ p.proposedBy = .chamber

/-- Čl. 154 st. 3: the approval rests on the annual plan the federal minister adopts on the proposal of the cantonal
ministries. In force 10. 8. 2010 (46/10 of 2. 8. 2010, eighth day). -/
def federalPlan : Norm Situation Plan where
  source := fbihLaw "čl. 154 st. 3"
  enacted := 20100810
  scope := fbihScope
  exceptions := [fbihNoPlan]
  deontic := .duty fun _ p => p.adoptedBy = .federalMinister ∧ p.proposedBy = .cantonalMinistry

/-- A licensed doctor of 32 with three years' experience after the professional exam, employed in the hospital in Orašje.
They are on the federal plan only (used in `conflict_two_plans`). -/
def witness : Situation := ⟨true, true, 32, true, true, 3, .healthInstitution, false, true⟩

theorem witness_canton : cantonScope witness := by
  refine ⟨rfl, rfl, rfl, ?_, ?_⟩ <;> decide

theorem witness_fbih : fbihScope witness := by
  refine ⟨rfl, rfl, ?_⟩; decide

/-- The witness's approval must rest on a plan adopted by the cantonal ministry (canton) and by the federal minister
(Federation). Both laws govern an employed doctor in the canton; neither exception is met; no clause of either law gives way
to the other, and the legal orders differ. -/
theorem conflict : GenuineConflict cantonalPlan federalPlan := by
  refine ⟨witness, ⟨⟨witness_canton, ?_⟩, ⟨witness_fbih, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ he => cases he
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ he => cases he
  · intro p ⟨h, h'⟩
    have := h.1.symm.trans h'.1
    cases this

/-! ## The reading of two plans -/

/-- Whether the approval is given. -/
abbrev Approves := Bool

/-- Čl. 84 st. 3, two plans: no approval without the canton's plan. -/
def cantonalGround : Norm Situation Approves where
  source := cantonLaw "čl. 84 st. 3"
  enacted := 20031211
  scope := cantonScope
  exceptions := [cantonNoPlan]
  deontic := .duty fun s c => c = true → s.onCantonalPlan = true

/-- Čl. 154 st. 1 and 3 ('može se odobriti', on the ground of the annual plan; Pravilnik čl. 11 st. 1): who is on the
federal plan may be approved. -/
def federalGround : Norm Situation Approves where
  source := fbihLaw "čl. 154 st. 1 i 3"
  enacted := 20100810
  scope := fbihScope
  exceptions := [fbihNoPlan]
  deontic := .permission fun s _ => s.onFederalPlan = true

/-- With two plans, a doctor on the federal plan only may be approved under the federal law and not under the cantonal. -/
theorem conflict_two_plans : GenuineConflict federalGround cantonalGround := by
  refine ⟨witness, ⟨⟨witness_fbih, ?_⟩, ⟨witness_canton, ?_⟩, true, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ he => cases he
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ he => cases he
  · intro h
    cases h rfl

/-- Control: on two plans that both include the person nothing clashes. -/
theorem both_plans_no_clash (s : Situation) (h : s.onCantonalPlan = true) :
    ¬ Collide federalGround cantonalGround s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih2051CrossCheck
