import BihLaw.Defeasible

/-!
# BIH-3001, second formalization (MH-2374)

Written from the claim and the articles alone. Ustav Kantona Sarajevo čl. 38 st. 6 forbids the municipalities to
introduce any other tax or other source of revenue without a referendum; Ustav Federacije BiH čl. VI.4 tač. b lets
the municipal council adopt regulations on taxation and otherwise secure the financing it needs.
-/

namespace BihLaw.Findings.Bih3001CrossCheck

/-- The two ways of raising money both articles name: a tax ("poreze"; "propise o oporezivanju") and any other
source ("druge izvore prihoda"; "na druge načine osigurava potrebno finansiranje"). -/
inductive Revenue where
  | tax
  | otherSource
  deriving Repr, DecidableEq

/-- A municipal council that considers a new source of revenue. -/
structure Situation where
  /-- The municipality lies in Kanton Sarajevo (čl. 4 st. 1), so in the Federation. -/
  inKantonSarajevo : Bool
  revenue : Revenue
  /-- The revenue is one that čl. 38 st. 3 to 5 already give the municipality: raised "u skladu sa zakonom", of a kind
  a cantonal law sets, or a local charge or fee within the law. -/
  givenByLaw : Bool
  /-- The revenue is for a project ("ako se radi o projektima"). -/
  forProject : Bool
  /-- The citizens of the municipality declared themselves for financing that project, separately, by referendum. -/
  approvedByReferendum : Bool
  /-- What the municipal budget needs. The council adopts the budget under the same letter, so it fixes the need. -/
  budgetNeed : Nat
  /-- What the cantonal and federal authorities have secured of it. -/
  securedByHigher : Nat
  deriving Repr, DecidableEq

/-- What the council does about that revenue. -/
inductive Conduct where
  | introduce
  | refrain
  deriving Repr, DecidableEq

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := "čl. 38 st. 6" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. VI.4 tač. b" }

/-- The exception of čl. 38 st. 6 itself: "izuzev ako se radi o projektima za čije finansiranje se građani na području
općine izjasne posebno, putem referenduma". -/
def referendum : Exception Situation :=
  { source := ksSource, holds := fun s => s.forProject = true ∧ s.approvedByReferendum = true }

/-- Ustav Kantona Sarajevo čl. 38 st. 6: "Općine ne mogu uvoditi nikakve druge poreze ili druge izvore prihoda, izuzev
…". "Druge" is read as other than the revenue the paragraphs before it give the municipality: st. 3 "Općina i Grad
ostvaruju prihode oporezivanjem, zaduživanjem i na drugi način, u skladu sa zakonom", st. 4 (kinds set by cantonal law)
and st. 5 (local charges and fees within the law). This is the reading that leaves the ban the narrowest. -/
def ban : Norm Situation Conduct :=
  { source := ksSource
    scope := fun s => s.inKantonSarajevo = true ∧ s.givenByLaw = false
    exceptions := [referendum]
    deontic := .duty fun _ c => c = .refrain }

/-- Ustav Federacije BiH čl. VI.4 tač. b: "Općinsko vijeće: … usvaja općinski budžet i donosi propise o oporezivanju i na
druge načine osigurava potrebno finansiranje koje nisu osigurali kantonalna ili federalna vlast". The condition that the
higher authorities have not secured the financing is asked of a tax too. The letter does not say "u skladu sa zakonom",
unlike čl. VI.A st. 7 on the city's revenue, and names no referendum. The article governs every municipality of the
Federation; the situations here are such municipalities. -/
def power : Norm Situation Conduct :=
  { source := fbihSource
    scope := fun s => s.securedByHigher < s.budgetNeed
    deontic := .permission fun _ c => c = .introduce }

/-- A municipality of Kanton Sarajevo needs 100 for its budget, 80 of which the canton and the Federation secured; its
council considers a revenue no law provides for, and no referendum was held. -/
def witness (r : Revenue) : Situation :=
  { inKantonSarajevo := true, revenue := r, givenByLaw := false, forProject := true, approvedByReferendum := false
    budgetNeed := 100, securedByHigher := 80 }

theorem genuineAt (r : Revenue) : GenuineConflictAt power ban (witness r) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl (by simp [power, witness]), ⟨⟨rfl, rfl⟩, ?_⟩, .introduce, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [ban, List.mem_singleton] at he
    subst he
    simp [referendum, witness]
  · simp

/-- **BIH-3001.** The witness is a municipality of Kanton Sarajevo whose needed financing the canton and the Federation
have not fully secured. Its council may introduce the tax under čl. VI.4 tač. b of the Federation's constitution; čl. 38
st. 6 of the canton's forbids it, since no law gives that tax and no referendum was held. The two constitutions belong
to two legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict power ban := ⟨witness .tax, genuineAt .tax⟩

/-- The same for a source of revenue that is no tax. -/
theorem conflict_other_source : GenuineConflictAt power ban (witness .otherSource) := genuineAt .otherSource

/-- After the referendum on the project nothing collides. -/
theorem no_conflict_after_referendum (s : Situation) (hp : s.forProject = true) (hr : s.approvedByReferendum = true) :
    ¬ GenuineConflictAt power ban s :=
  not_genuine_of_defeated (Or.inr ⟨referendum, by simp [ban], hp, hr⟩)

/-- A revenue the law gives the municipality is no "other" one: nothing collides. So nothing would collide at all if
čl. VI.4 tač. b were read, against its words, as a power only within the law. -/
theorem no_conflict_if_given_by_law (s : Situation) (h : s.givenByLaw = true) : ¬ GenuineConflictAt power ban s := by
  intro hg
  have : s.givenByLaw = false := hg.1.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3001CrossCheck
