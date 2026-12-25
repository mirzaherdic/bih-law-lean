import BihLaw.Defeasible

/-!
# BIH-1323, cross-check (MH-1314)

Second formalization, written without reading `BihLaw.Findings.Bih1323` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1314 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-radu/`.

**Kanton 10**, čl. 22:

* st. 1: "Ugovor o radu zaključuje se na neodređeno vrijeme, osim ako ovim Zakonom nije drukčije određeno."
* st. 4: "Ugovor o radu može se iznimno sklopiti na određeno vrijeme za zasnivanje radnog odnosa čiji je prestanak unaprijed utvrđen
  objektivnim razlozima koji su opravdani rokom, izvršenjem određenog posla ili nastupanjem određenog događaja."
* st. 5: at most three years.

**Federation**, čl. 22 st. 1: "Ugovor o radu zaključuje se: a. na neodređeno vrijeme; b. na određeno vrijeme." St. 3: at most three years.

**Exceptions, in both laws.** Čl. 27 st. 2: a director may be employed for either term. Čl. 32 st. 3: a trainee's contract is for a fixed
term, at most one year.

**Reading.** The cantonal st. 1 is the rule and st. 4 its narrow exception ('iznimno'), so without the reasons of st. 4 a fixed term is
forbidden. The federal st. 1 names the two terms side by side and asks for no reason, and the rest of the article limits only the length:
a permission to choose. Whether a stated reason is 'objective' is for the court, so `objective` is an open term; the witness has no such
reason at all, and the theorem needs no determination. A date the parties merely picked is not a reason that justifies itself ('razlozima
koji su opravdani rokom'): the reason must exist beside the date. If any agreed date were enough, st. 4 would limit nothing.

**Čl. 1 of both laws** ends with the same words, "ako drugim zakonom ili međunarodnim ugovorom nije drukčije (drugačije)
određeno". A third law with its own rule for the case (civil servants, police) is an exception to both norms (`thirdLaw`). The clause
does not make one labour law give way to the other: read so widely it would do it in both directions, and then too neither is settled
(`conflict_if_clause_reaches_the_other_law`). Čl. 181 of the federal law ("Nadležni organi kantona donijet će odnosno uskladiti
propise sa ovim zakonom") says that cantonal rules are to follow it, so a cantonal departure is not the 'other law' it leaves room for.

**Same situation.** The federal law applies in the whole Federation, Kanton 10 included; the cantonal law to work in the canton. They
are of different legal orders, so *lex specialis* and *lex posterior* do not order them.
-/

namespace BihLaw.Findings.Bih1323CrossCheck

open BihLaw

/-- What a stated reason for the end of the employment rests on: "rokom, izvršenjem određenog posla ili nastupanjem određenog
događaja". -/
inductive Reason where
  | deadline
  | completionOfJob
  | event
  deriving Repr, DecidableEq

/-- A contract of employment about to be concluded for work in Kanton 10. -/
structure Situation where
  workInKanton10 : Bool
  /-- the reason, beyond the parties' choice of a date, that fixes the end of the employment in advance; `none`: there is none -/
  reason : Option Reason
  /-- a director (čl. 27) -/
  director : Bool
  /-- a trainee (čl. 32) -/
  trainee : Bool
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- The term the contract is concluded for. -/
inductive Term where
  | indefinite
  | fixed (months : Nat)
  deriving Repr, DecidableEq

/-- The Kanton 10 law, in the gazette version read. -/
def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- The federal law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of either law: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno" (a third law or a treaty). -/
def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.otherLawOtherwise = true }

/-- Čl. 27 st. 2 of either law: a director may be employed for an indefinite or a fixed term. -/
def directorOut (source : Source) : Exception Situation :=
  { source, holds := fun s => s.director = true }

/-- Čl. 32 st. 3 of either law: a trainee's contract is for a fixed term, at most one year. -/
def traineeOut (source : Source) : Exception Situation :=
  { source, holds := fun s => s.trainee = true }

/-- "objektivnim razlozima" (cantonal čl. 22 st. 4). -/
def objective : OpenTerm Reason :=
  { term := "objektivnim razlozima", source := k10 "čl. 22 st. 4"
    decidedBy := "the court in a dispute on the contract"
    why := "the law does not say when a reason is objective" }

/-- Kanton 10 čl. 22 st. 1, 4 and 5: an indefinite term, or a fixed one of at most three years where an objective reason fixes the end. -/
def cantonal : Norm Situation Term :=
  { source := k10 "čl. 22 st. 4"
    scope := fun s => s.workInKanton10 = true
    exceptions := [directorOut (k10 "čl. 27 st. 2"), traineeOut (k10 "čl. 32 st. 3"), thirdLaw (k10 "čl. 1")]
    deontic := .duty fun s c => c = .indefinite ∨
      ((∃ r, s.reason = some r ∧ objective.Holds r) ∧ ∃ m, c = .fixed m ∧ m ≤ 36) }

/-- Federation čl. 22 st. 1 and 3: an indefinite term, or a fixed one of at most three years. -/
def federal : Norm Situation Term :=
  { source := fbih "čl. 22 st. 1"
    scope := fun _ => True
    exceptions := [directorOut (fbih "čl. 27 st. 2"), traineeOut (fbih "čl. 32 st. 3"), thirdLaw (fbih "čl. 1")]
    deontic := .permission fun _ c => c = .indefinite ∨ ∃ m, c = .fixed m ∧ m ≤ 36 }

/-- An ordinary worker for lasting work in Kanton 10: nothing but the parties' choice would end the employment. -/
def witness : Situation :=
  { workInKanton10 := true, reason := none, director := false, trainee := false, otherLawOtherwise := false }

theorem collide : Collide federal cantonal witness := by
  refine ⟨⟨trivial, ?_⟩, ⟨rfl, ?_⟩, .fixed 12, Or.inr ⟨12, rfl, by decide⟩, ?_⟩
  · simp [federal, directorOut, traineeOut, thirdLaw, witness]
  · simp [cantonal, directorOut, traineeOut, thirdLaw, witness]
  · rintro (h | ⟨⟨r, hr, _⟩, _⟩)
    · cases h
    · cases hr

/-- The parties of the witness conclude a contract for one year. The federal law lets them choose that term; the cantonal law allows it only
where an objective reason fixes the end, and there is none. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A labour law that would give way to any other law, the other labour law included. -/
def Wide (n : Norm Situation Term) : Norm Situation Term :=
  { n with yields := fun src => src.rank = .law ∧ src.jurisdiction ≠ n.source.jurisdiction }

/-- If "drugim zakonom" in čl. 1 reached the other labour law, each would give way to the other, and neither would be settled. -/
theorem conflict_if_clause_reaches_the_other_law : GenuineConflict (Wide federal) (Wide cantonal) :=
  ⟨witness, collide,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

end BihLaw.Findings.Bih1323CrossCheck
