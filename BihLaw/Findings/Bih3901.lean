import BihLaw.Defects

/-!
# BIH-3901: a director who does not act 'u roku' on čl. 372 (FBiH Zakon o privrednim društvima čl. 370 tač. c), though čl. 372 sets no time

Formalized in MH-2599. Službene novine Federacije BiH 81/15, 75/21.

* čl. 370 tač. c: 'Za prekršaj bit će kažnjen novčanom kaznom u iznosu od 50,00 KM do 20.000,00 KM direktor i član uprave društva koji: … c) u roku ne postupi po odredbama člana 372. ovog zakona.'
* čl. 372: 'Sva privredna društva, …, dužna su oblik, firmu, osnovni kapital i statut društva uskladiti sa ovim zakonom.' No time.
* The other transitional and final articles, each read: čl. 372a (applications already filed are finished under the old rules: no time), čl. 373 (the old law ends with the start of application: no time for companies), čl. 374 ('stupa na snagu narednog dana …, a počet
  će se primjenjivati nakon isteka 60 dana': when the law itself starts). No other article of the act speaks of aligning companies with it.

**The reading.** 'U roku' is the time limit laid down for acting on čl. 372. The item needs two things together: the duty of čl. 372 not done, and a time limit for it that has passed. The act has no such limit, so the second is never met (`defect`).
The words are not empty by accident of phrasing: other items of the act fine an omission without 'u roku' (čl. 370 tač. a, b), and where they say it the article they name has a limit (čl. 367 tač. o with čl. 170, tač. bb with čl. 217 st. 1, čl. 369 st. 1 tač. f with čl. 236 st. 2).

**Readings not taken**: the sixty days of čl. 374 as the time for aligning (`live_if_art374_is_the_limit`): čl. 374 speaks of the application of the law and not of what companies must do before it; a reasonable time set by the court (`live_if_reasonable_time`): the item says 'u roku', not
'u primjerenom roku', and an offence is not completed by a term it does not contain. With a limit written into čl. 372 the rule lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih3901

open BihLaw

/-- What a time limit is laid down for. -/
inductive Matter where
  /-- companies align form, name, capital and statute with the law -/
  | alignment
  /-- the law enters into force -/
  | entryIntoForce
  /-- the law starts to apply -/
  | application
  deriving DecidableEq, Repr

/-- A time limit of the act: the article, what it is for, its length in days. -/
structure Limit where
  article : String
  matter : Matter
  days : Nat
  deriving Repr

/-- Every time limit in the act's transitional and final articles (čl. 372, 372a, 373, 374, quoted above). -/
def actLimits : List Limit :=
  [{ article := "čl. 374", matter := .entryIntoForce, days := 1 }, { article := "čl. 374", matter := .application, days := 60 }]

/-- An officer of a company that had to be aligned. -/
structure Officer where
  /-- 'direktor' -/
  director : Bool
  /-- 'član uprave' -/
  boardMember : Bool
  /-- the day, counted from the law's entry into force, on which the company was aligned; none: not aligned -/
  alignedOn : Option Nat
  /-- the day on which the officer's conduct is judged -/
  today : Nat
  deriving Repr

/-- The company is not aligned when a limit of `n` days is over. -/
def Officer.Late (s : Officer) (n : Nat) : Prop :=
  n < s.today ∧ ∀ d, s.alignedOn = some d → n < d

def src : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 370 tač. c" }

/-- Čl. 370 tač. c (quoted above), given the time limits of the act. Conditions: a director or member of the management; a time limit laid down for aligning the company has passed without the company being aligned. The conduct is whether the fine is imposed. -/
def fine (limits : List Limit) : Norm Officer Bool :=
  { source := src
    enacted := 20151022
    scope := fun s => (s.director = true ∨ s.boardMember = true) ∧ ∃ l ∈ limits, l.matter = .alignment ∧ s.Late l.days
    deontic := .duty fun _ fined => fined = true }

/-- No time limit of the act is laid down for aligning a company, so nobody is ever out of time. -/
theorem defect : DeadRule (fine actLimits) := by
  intro s ⟨_, l, hl, hm, _⟩
  simp only [actLimits, List.mem_cons, List.not_mem_nil, or_false] at hl
  rcases hl with rfl | rfl <;> exact Matter.noConfusion hm

/-! ## Controls -/

/-- The director of a company still not aligned after three years. -/
def witness : Officer := { director := true, boardMember := false, alignedOn := none, today := 1095 }

theorem witness_late {n : Nat} (h : n < 1095) : witness.Late n := ⟨h, fun _ hd => Option.noConfusion hd⟩

/-- With a time limit in čl. 372, six months for example, the rule has cases. -/
theorem repaired_live : ¬ DeadRule (fine ({ article := "čl. 372", matter := .alignment, days := 180 } :: actLimits)) :=
  not_deadRule_of_scope (s := witness) ⟨Or.inl rfl, _, List.mem_cons_self _ _, rfl, witness_late (by decide)⟩

/-- The reading not taken: the time before the law starts to apply is the time for aligning. -/
theorem live_if_art374_is_the_limit : ¬ DeadRule (fine [{ article := "čl. 374", matter := .alignment, days := 61 }]) :=
  not_deadRule_of_scope (s := witness) ⟨Or.inl rfl, _, List.mem_cons_self _ _, rfl, witness_late (by decide)⟩

/-- The reading not taken: 'u roku' as a reasonable time, which the court would judge (`passed`). -/
def fineReasonable (passed : Officer → Prop) : Norm Officer Bool :=
  { fine actLimits with scope := fun s => (s.director = true ∨ s.boardMember = true) ∧ s.alignedOn = none ∧ passed s }

theorem live_if_reasonable_time (passed : Officer → Prop) (h : passed witness) : ¬ DeadRule (fineReasonable passed) :=
  not_deadRule_of_scope (s := witness) ⟨Or.inl rfl, rfl, h⟩

end BihLaw.Findings.Bih3901
