import BihLaw.Defeasible

/-!
# BIH-3514, second formalization (MH-2511)

Written from the claim and the articles alone, before the first module was opened; the module of the parallel finding on
Kanton Sarajevo (BIH-3001) was read as a model. Read: Ustav Bosansko-podrinjskog kantona Goražde čl. 5, 50–58; Ustav Federacije
Bosne i Hercegovine čl. III.1, III.4, VI.1–VI.4; Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine čl. 8, 13,
36, 37, 43, 44.

Čl. 54 tač. c of the canton's constitution repeats the power of čl. VI.4 tač. b, but in the act that also holds the ban: read together,
čl. 58 st. 2 limits it, so that pair is no separate conflict. Čl. 13 st. 2 of the federal law gives the power only 'u skladu sa
zakonom', so it does not reach a revenue no law provides for (`local_law_no_collision`).
-/

namespace BihLaw.Findings.Bih3514CrossCheck

inductive Revenue where
  | tax
  | otherSource
  deriving DecidableEq

/-- A municipal council considers bringing in a source of revenue. -/
structure Situation where
  /-- a municipality of Bosansko-podrinjski kanton (čl. 5), so of the Federation -/
  inBPK : Bool
  revenue : Revenue
  /-- the revenue already belongs to the unified system of public revenue ('Sistem javnih prihoda na području Kantona je
  jedinstven'): a law provides for it -/
  inUnifiedSystem : Bool
  forProject : Bool
  /-- the citizens of the municipality declared themselves for financing the project, separately, by referendum -/
  referendumPassed : Bool
  /-- the cantonal and federal authorities have secured all the financing the municipality needs -/
  financingSecured : Bool

inductive Conduct where
  | introduce
  | refrain
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution
    act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article := "čl. 58 st. 2" }

def federationSource : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. VI.4 tač. b" }

/-- "… izuzev ako se radi o projektima za čije finansiranje se građani na području općine izjasne posebno putem referenduma." -/
def referendum : Exception Situation :=
  { source := cantonSource
    holds := fun s => s.forProject = true ∧ s.referendumPassed = true }

/-- Čl. 58 st. 2: "Sistem javnih prihoda na području Kantona je jedinstven. Općine ne mogu uvoditi nikakve druge poreze ili druge
izvore prihoda, izuzev …". 'Druge' is read narrowly: other than those of the unified system. -/
def ban : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.inBPK = true ∧ s.inUnifiedSystem = false
    exceptions := [referendum]
    deontic := .duty fun _ c => c = .refrain }

/-- Čl. VI.4: "Općinsko vijeće: … b) usvaja općinski budžet i donosi propise o oporezivanju i na druge načine osigurava potrebno
finansiranje koje nisu osigurali kantonalna ili federalna vlast". The last clause is asked of taxes too, the reading that
narrows the power. The item has no 'u skladu sa zakonom' and asks for no referendum. -/
def power : Norm Situation Conduct :=
  { source := federationSource
    scope := fun s => s.financingSecured = false
    deontic := .permission fun _ c => c = .introduce }

/-- Zakon o principima lokalne samouprave čl. 13 st. 2: "donosi propise o porezima, taksama, naknadama i doprinosima jedinice
lokalne samouprave u skladu sa zakonom". -/
def localLaw : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 49/06, 51/09"
        article := "čl. 13 st. 2" }
    scope := fun s => s.inUnifiedSystem = true
    deontic := .permission fun _ c => c = .introduce }

def witness (r : Revenue) : Situation :=
  { inBPK := true, revenue := r, inUnifiedSystem := false, forProject := false, referendumPassed := false
    financingSecured := false }

theorem conflict_at (r : Revenue) : GenuineConflictAt power ban (witness r) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl⟩, ?_⟩, .introduce, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [ban, List.mem_singleton] at he
    subst he
    simp [referendum, witness]
  · intro h
    cases h

/-- **BIH-3514.** A municipality of the canton lacks financing the higher authorities have not secured; its council brings in a tax
outside the unified system, without a referendum. Čl. VI.4 tač. b of the Federation's constitution lets it; čl. 58 st. 2 of the
canton's forbids it. -/
theorem conflict : GenuineConflict power ban := ⟨witness .tax, conflict_at .tax⟩

theorem conflict_other_source : GenuineConflict power ban := ⟨witness .otherSource, conflict_at .otherSource⟩

theorem no_conflict_after_referendum (s : Situation) (hp : s.forProject = true) (hr : s.referendumPassed = true) :
    ¬ GenuineConflictAt power ban s :=
  not_genuine_of_defeated (.inr ⟨referendum, by simp [ban], hp, hr⟩)

/-- The federal law alone does not collide with the ban. -/
theorem local_law_no_collision (s : Situation) : ¬ Collide localLaw ban s := by
  intro h
  have h1 : s.inUnifiedSystem = true := h.1.1
  have h2 : s.inUnifiedSystem = false := h.2.1.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3514CrossCheck
