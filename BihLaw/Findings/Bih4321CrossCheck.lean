import BihLaw.Defeasible

/-!
# BIH-4321, cross-check (MH-3952)

Second formalization, written without reading `BihLaw.Findings.Bih4321` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-posavski/zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj/`,
`corpus/fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica/` and
`corpus/fbih/zakon-o-pravima-demobiliziranih-branilaca-i-clanova-njihovih-porodica/`.

* Canton čl. 14 st. 2: cantonal and municipal administration, and legal persons the canton or a municipality founded or whose budgets fund them
  with at least 25%, "dužni su prilikom prijema u radni odnos dati prednost neuposlenom ukoliko ispunjava tražene uvjete iz natječaja, i to
  slijedećim redoslijedom": disabled veteran; veteran; child of a killed or deceased veteran without both parents; child of a killed or deceased
  veteran; child of a veteran. A widow is not named.
* Canton čl. 5 st. 1: residence in the canton; children up to 18, or 25 in regular schooling; family members in one household with the veteran.
* Canton čl. 28 st. 1: the rights of the law "samo pod uvjetom da ista ne mogu ostvariti na temelju drugih propisa". The federal law on
  demobilised veterans gives priority in hiring to their children in one household (čl. 3, 14 st. 1), if the veteran served at least a year from
  18. 9. 1991 to 22. 4. 1996 (čl. 2). Such a child falls out of the cantonal order: written as an exception.
* Federation čl. 28a st. 1: the bodies of every level, public institutions and public companies founded by them "dužni su prilikom prijema u
  radni odnos osigurati prednost licima iz člana 1. ovog zakona". Čl. 1 st. 1: disabled veterans and their families, families of the killed,
  deceased and missing, "lica zaslužnih u odbrambeno-oslobodilačkom ratu" (čl. 26: the persons of čl. 2, 3 and 4). The widow is family (čl. 17 tač. 1).
  The child of a living veteran who is not disabled is none of them.
* Čl. 28a st. 3 has the employers' acts regulate the priority "na način da se licima iz člana 1. ovog zakona osigura prednost": no leave to
  put others first.
* Čl. 36 st. 1 takes the federal rights from deserters, certain convicts and their families: an exception.
* Conduct: which of two equally good applicants is hired for one post.
-/

namespace BihLaw.Findings.Bih4321CrossCheck

open BihLaw

inductive Kind where
  | disabledVeteran
  | veteran
  | orphanOfKilled
  | childOfKilled
  | childOfDisabled
  | childOfVeteran
  | widowOfKilled
  deriving DecidableEq

/-- The place in the order of čl. 14 st. 2; a child of a disabled veteran is a child of a veteran there (čl. 3). -/
def Kind.place : Kind → Option Nat
  | .disabledVeteran => some 1
  | .veteran => some 2
  | .orphanOfKilled => some 3
  | .childOfKilled => some 4
  | .childOfDisabled => some 5
  | .childOfVeteran => some 5
  | .widowOfKilled => none

/-- `k` comes before `l`: it has a place, and `l` has none or a later one. -/
def Kind.Before (k l : Kind) : Prop :=
  ∃ n, k.place = some n ∧ ∀ m, l.place = some m → n < m

/-- čl. 1 st. 1 of the federal law. -/
def Kind.federal : Kind → Bool
  | .childOfVeteran => false
  | _ => true

def Kind.child : Kind → Bool
  | .orphanOfKilled | .childOfKilled | .childOfDisabled | .childOfVeteran => true
  | _ => false

structure Applicant where
  kind : Kind
  unemployed : Bool
  residentInCanton : Bool
  age : Nat
  inSchool : Bool
  /-- lives in one household with the veteran (family members only) -/
  household : Bool
  /-- months the veteran served from 18. 9. 1991 to 22. 4. 1996 -/
  serviceMonths : Nat
  /-- a case of čl. 36 st. 1 of the federal law -/
  barred : Bool

/-- One post, two applicants who meet the call's conditions equally well. -/
structure Post where
  /-- a cantonal or municipal body -/
  publicBody : Bool
  /-- a public institution or public company founded by the canton or a municipality -/
  founded : Bool
  /-- another legal person funded by their budgets, in percent -/
  budgetShare : Nat
  /-- both meet the conditions of the call, equally -/
  equal : Bool
  first : Applicant
  second : Applicant

inductive Hire where
  | first
  | second
  deriving DecidableEq

def cantonLaw : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := "čl. 14 st. 2" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26",
    article := "čl. 28a st. 1 u vezi s čl. 1 st. 1" }

/-- čl. 5 st. 1 and 14 st. 2 of the cantonal law. -/
def Applicant.cantonal (a : Applicant) : Prop :=
  a.unemployed = true ∧ a.residentInCanton = true ∧
    (a.kind.child = true → (a.age ≤ 18 ∨ (a.age ≤ 25 ∧ a.inSchool = true)) ∧ a.household = true)

/-- Priority in hiring by federal law: a person of čl. 1, or the child of a demobilised veteran with a year of service. -/
def Applicant.federalPriority (a : Applicant) : Prop :=
  a.kind.federal = true ∨ (a.unemployed = true ∧ a.household = true ∧ 12 ≤ a.serviceMonths)

/-- čl. 14 st. 2: the first applicant comes before the second in the order. -/
def order : Norm Post Hire :=
  { source := cantonLaw,
    scope := fun p => (p.publicBody = true ∨ p.founded = true ∨ 25 ≤ p.budgetShare) ∧ p.equal = true ∧
      p.first.cantonal ∧ p.first.kind.Before p.second.kind,
    exceptions := [{ source := { cantonLaw with article := "čl. 28 st. 1" }, holds := fun p => p.first.federalPriority }],
    deontic := .duty fun _ h => h = .first }

/-- čl. 28a st. 1: the second applicant is a person of čl. 1 and the first has no priority in federal law. -/
def priority : Norm Post Hire :=
  { source := federalLaw,
    scope := fun p => (p.publicBody = true ∨ p.founded = true) ∧ p.equal = true ∧
      p.second.kind.federal = true ∧ ¬ p.first.federalPriority,
    exceptions := [{ source := { federalLaw with article := "čl. 36 st. 1" }, holds := fun p => p.second.barred = true }],
    deontic := .duty fun _ h => h = .second }

/-- The child, 22 and a regular student, lives with the parent, a veteran the competent body released after eight months. -/
def child : Applicant :=
  { kind := .childOfVeteran, unemployed := true, residentInCanton := true, age := 22, inSchool := true, household := true,
    serviceMonths := 8, barred := false }

def widow : Applicant :=
  { kind := .widowOfKilled, unemployed := true, residentInCanton := true, age := 56, inSchool := false, household := true,
    serviceMonths := 20, barred := false }

/-- A post in a municipal service. -/
def witness : Post :=
  { publicBody := true, founded := false, budgetShare := 100, equal := true, first := child, second := widow }

theorem child_no_federal : ¬ child.federalPriority := by
  simp [Applicant.federalPriority, child, Kind.federal]

theorem before : Kind.childOfVeteran.Before .widowOfKilled :=
  ⟨5, rfl, fun _ h => by cases h⟩

theorem order_applies : order.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl, ?_, before⟩, ?_⟩
  · simp [Applicant.cantonal, witness, child, Kind.child]
  · intro e he
    simp only [order, List.mem_singleton] at he
    subst he
    exact child_no_federal

theorem priority_applies : priority.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl, rfl, child_no_federal⟩, ?_⟩
  intro e he
  simp only [priority, List.mem_singleton] at he
  subst he
  exact (by decide : ¬ (false = true))

theorem collide : Collide order priority witness :=
  ⟨order_applies, priority_applies, fun _ h => Hire.noConfusion (h.1.symm.trans h.2)⟩

/-- A municipal service has one post and two equal applicants. The cantonal order puts the veteran's child first and has no place for the widow
of a killed veteran; federal law gives the widow priority and the child none. Neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict order priority :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With a year of the parent's service the child has a federal priority: neither norm applies, by čl. 28 st. 1 of the cantonal law. -/
theorem no_collision_with_year_of_service (p : Post) (h : p.first.federalPriority) : ¬ Collide order priority p :=
  fun hc => hc.2.1.1.2.2.2 h

/-- The other reading of čl. 14 st. 2: the order only ranks the persons it names among themselves. Then the widow never meets it. -/
def orderAmongNamed : Norm Post Hire :=
  { order with scope := fun p => order.scope p ∧ p.second.kind.place ≠ none }

theorem no_collision_if_order_among_named (p : Post) (h : p.second.kind = .widowOfKilled) : ¬ Collide orderAmongNamed priority p :=
  fun hc => hc.1.1.2 (by rw [h]; rfl)

end BihLaw.Findings.Bih4321CrossCheck
