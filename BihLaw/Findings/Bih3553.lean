import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3553 (rejected): from which judges a vice-president of the Constitutional Court of BiH is elected (Pravila čl. 86 st. 2 vs st. 6 with čl. 83 st. 1)

Decided in MH-2437.

* Pravila čl. 86 st. 2: 'Potpredsjednik Ustavnog suda se bira iz reda svih sudija.' St. 5: the manner of voting is that for the president. St. 6: 'Odredba člana 83.
  ovih pravila primjenjuje se i na potpredsjednike Ustavnog suda.'
* Čl. 83 st. 1: 'Predsjednik Ustavnog suda se bira na Plenarnoj sjednici tajnim glasanjem rotacijom sudija koje su izabrala zakonodavna tijela entitetā iz
  člana VI/1.a) Ustava BiH s tim da u dva uzastopna mandata predsjednik Ustavnog suda ne može biti iz reda konstitutivnog naroda ili Ostalih iz kojeg je bio
  prethodni, niti predsjednik prije njega.' St. 2: the second round.
* Čl. 12 st. 1: in the Small Chamber sit the president and 'dva potpredsjednika iz reda sudija koje su izabrali nadležni zakonodavni organi entitetā'.

Text: the consolidated text 94/14 with 47/23 and 41/24 applied by the project.

**What st. 6 takes over** (`Reading`).
* `exceptPool`, taken: čl. 83 without its circle of judges, for which čl. 86 has its own rule. Taken whole, st. 6 would leave st. 2 without effect
  (`paragraph2_idle`): 'svih' would add nobody. Čl. 12 st. 1 agrees: it picks out two vice-presidents of the entities' judges, which would say nothing if all
  three were. What is left for st. 6 is the change between the peoples and the second round.
* `whole`: with the circle of čl. 83 st. 1. Then the two paragraphs collide (`conflict_if_whole`).
St. 6 does not say 'shodno', so this is an inference from the two articles.
-/

namespace BihLaw.Findings.Bih3553

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- A judge proposed as vice-president. -/
structure Candidate where
  /-- Elected by the legislative body of an entity (Ustav čl. VI st. 1 tač. a), not by the president of the European Court. -/
  entityJudge : Bool
  /-- Of a people (or the Others) that čl. 83 st. 1 excludes for this term. -/
  excludedByRotation : Bool
  /-- Of the same people (or the Others) as the president (čl. 86 st. 3). -/
  sameAsPresident : Bool
  deriving Repr, DecidableEq

inductive Vote where
  | elected
  | notElected
  deriving Repr, DecidableEq

/-- Čl. 86 st. 3: 'Predsjednik Ustavnog suda i potpredsjednik Ustavnog suda ne mogu istovremeno biti birani iz istog konstitutivnog ili ostalih naroda.' -/
def samePeople : Exception Candidate :=
  { source := rules "čl. 86 st. 3", holds := fun c => c.sameAsPresident = true }

/-- Čl. 83 st. 1, second half, through čl. 86 st. 6. On both readings it limits whom st. 2 lets be elected. -/
def rotation : Exception Candidate :=
  { source := rules "čl. 86 st. 6, čl. 83 st. 1", holds := fun c => c.excludedByRotation = true }

/-- Pravila čl. 86 st. 2 (quoted above). No conditions of its own. Allowed: any judge may be elected. -/
def fromAll : Norm Candidate Vote :=
  { source := rules "čl. 86 st. 2"
    scope := fun _ => True
    exceptions := [samePeople, rotation]
    deontic := .permission fun _ v => v = .elected }

inductive Reading where
  | exceptPool
  | whole
  deriving Repr, DecidableEq

/-- Pravila čl. 86 st. 6 with čl. 83 st. 1 (quoted above). No conditions of its own. Compliant: nobody excluded by the rotation is elected; taken whole, nor
anybody whom the entities' parliaments did not elect. -/
def asPresident (r : Reading) : Norm Candidate Vote :=
  { source := rules "čl. 86 st. 6, čl. 83 st. 1"
    scope := fun _ => True
    deontic := .duty fun c v => v = .elected → c.excludedByRotation = false ∧ (r = .whole → c.entityJudge = true) }

/-- On the reading taken st. 6 forbids nobody whom st. 2 allows: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict fromAll (asPresident .exceptPool) := by
  rintro ⟨c, ⟨⟨_, he⟩, _, _, _, hn⟩, _⟩
  have hr : c.excludedByRotation = false := by
    have h : ¬ c.excludedByRotation = true := he rotation (by simp [fromAll])
    simpa using h
  exact hn fun _ => ⟨hr, fun h => nomatch h⟩

/-- Taken whole, st. 6 lets only the entities' judges be elected, so 'svih sudija' in st. 2 would add nobody. -/
theorem paragraph2_idle (c : Candidate) :
    (∀ v, v = Vote.elected → c.excludedByRotation = false ∧ (Reading.whole = .whole → c.entityJudge = true)) → c.entityJudge = true :=
  fun h => (h .elected rfl).2 rfl

/-- A judge appointed by the president of the European Court, of the Others, while the president is of a constituent people. -/
def foreignJudge : Candidate := { entityJudge := false, excludedByRotation := false, sameAsPresident := false }

/-- Control: taken whole, st. 6 forbids the election that st. 2 allows. -/
theorem conflict_if_whole : GenuineConflict fromAll (asPresident .whole) := by
  refine ⟨foreignJudge, ⟨⟨trivial, fun e he => ?_⟩, Norm.applies_of_no_exceptions rfl trivial, .elected, rfl, fun h => absurd ((h rfl).2 rfl) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  simp only [fromAll, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => absurd (show false = true from h) (by decide)

end BihLaw.Findings.Bih3553
