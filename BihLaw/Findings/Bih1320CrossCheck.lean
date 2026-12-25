import BihLaw.Defeasible

/-!
# BIH-1320, cross-check (MH-1314)

Second formalization, written without reading `BihLaw.Findings.Bih1320` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1314 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-radu/`.

**Kanton 10**, čl. 44:

* st. 1: "Radnik koji radi dulje od šest sati dnevno ima pravo na odmor tijekom radnog dana (stanku) u trajanju od najmanje 30 minuta."
* st. 2: "Malodobni radnik koji radi najmanje četiri i pol sata dnevno, ima svakoga radnog dana pravo na odmor (stanku) …"
* st. 4: "Vrijeme odmora iz st. 1. i 2. ovoga članka uračunava se u radno vrijeme."

**Federation**, čl. 44:

* st. 1: "Radnik koji radi duže od šest sati dnevno, ima pravo na odmor u toku radnog dana u trajanju od najmanje 30 minuta."
* st. 2: one hour instead, on one day of the week, at the worker's request.
* st. 3: "Vrijeme odmora iz st. 1. i 2. ovog člana ne uračunava se u radno vrijeme."

**Exceptions.** Čl. 27 st. 4 of both: Glave IV–VII do not apply to a director. Čl. 19 st. 2 of the federal law: a collective agreement,
a rulebook or a contract may give the worker more; one that counts the break in displaces st. 3. A cantonal law is not in that list.

**Reading.** Both st. 4 and st. 3 are written as a fixed rule ('uračunava se', 'ne uračunava se'), not as a floor. The cantonal st. 4 names
st. 1 and 2 only, so the one-hour break of the cantonal st. 3 is left out of it here; the witness does not depend on that.

**Čl. 1 of both laws** ends with the same words, "ako drugim zakonom ili međunarodnim ugovorom nije drukčije (drugačije)
određeno". A third law with its own rule for the case (civil servants, police) is an exception to both norms (`thirdLaw`). The clause
does not make one labour law give way to the other: read so widely it would do it in both directions, and then too neither is settled
(`conflict_if_clause_reaches_the_other_law`). Čl. 181 of the federal law ("Nadležni organi kantona donijet će odnosno uskladiti
propise sa ovim zakonom") says that cantonal rules are to follow it, so a cantonal departure is not the 'other law' it leaves room for.

**Same situation.** The federal law applies in the whole Federation, Kanton 10 included; the cantonal law to work in the canton. They
are of different legal orders, so *lex specialis* and *lex posterior* do not order them.
-/

namespace BihLaw.Findings.Bih1320CrossCheck

open BihLaw

/-- Which break of čl. 44 it is. -/
inductive Break where
  /-- the daily break (st. 1 of both articles) -/
  | daily
  /-- the one-hour break on one day of the week, at the worker's request (cantonal st. 3, federal st. 2) -/
  | weeklyHour
  deriving Repr, DecidableEq

/-- One worker, one working day and the break taken in it. -/
structure Situation where
  /-- employed under a contract of employment (čl. 5, 6 of both laws) -/
  worker : Bool
  /-- works in Kanton 10 -/
  inKanton10 : Bool
  /-- under 18 (cantonal čl. 20 st. 2) -/
  minor : Bool
  /-- 'radi … dnevno', in minutes -/
  dailyMinutes : Nat
  break_ : Break
  /-- a director (čl. 27) -/
  director : Bool
  /-- a collective agreement, rulebook or contract counts the break as working time (federal čl. 19 st. 2) -/
  agreedCounted : Bool
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the employer does with the time of the break when it computes working time. -/
inductive Counting where
  | counted
  | notCounted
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

/-- Čl. 27 st. 4 of either law: "Na ravnatelja se ne primjenjuju odredbe Glave IV-VII. i XI. ovoga zakona." -/
def directorOut (source : Source) : Exception Situation :=
  { source, holds := fun s => s.director = true }

/-- Kanton 10 čl. 44 st. 4 with st. 1 (more than six hours) and st. 2 (a minor, at least four and a half): the break counts. -/
def cantonal : Norm Situation Counting :=
  { source := k10 "čl. 44 st. 4"
    scope := fun s => s.worker = true ∧ s.inKanton10 = true ∧ s.break_ = .daily ∧
      (360 < s.dailyMinutes ∨ (s.minor = true ∧ 270 ≤ s.dailyMinutes))
    exceptions := [directorOut (k10 "čl. 27 st. 4"), thirdLaw (k10 "čl. 1")]
    deontic := .duty fun _ c => c = .counted }

/-- Federation čl. 44 st. 3 with st. 1 and 2 (more than six hours; the daily or the one-hour break): the break does not count. -/
def federal : Norm Situation Counting :=
  { source := fbih "čl. 44 st. 3"
    scope := fun s => s.worker = true ∧ 360 < s.dailyMinutes
    exceptions := [directorOut (fbih "čl. 27 st. 4"),
      { source := fbih "čl. 19 st. 2", holds := fun s => s.agreedCounted = true }, thirdLaw (fbih "čl. 1")]
    deontic := .duty fun _ c => c = .notCounted }

/-- An adult worker in Kanton 10 who works eight hours and takes the daily break; no act of the employer counts it in. -/
def witness : Situation :=
  { worker := true, inKanton10 := true, minor := false, dailyMinutes := 480, break_ := .daily
    director := false, agreedCounted := false, otherLawOtherwise := false }

theorem collide : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, Or.inl (by decide)⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ?_⟩
  · simp [cantonal, directorOut, thirdLaw, witness]
  · simp [federal, directorOut, thirdLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- The worker of the witness has a break of 30 minutes. The cantonal law counts it into working time and the federal law does not; the
employer's computation can follow only one of them. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A labour law that would give way to any other law, the other labour law included. -/
def Wide (n : Norm Situation Counting) : Norm Situation Counting :=
  { n with yields := fun src => src.rank = .law ∧ src.jurisdiction ≠ n.source.jurisdiction }

/-- If "drugim zakonom" in čl. 1 reached the other labour law, each would give way to the other, and neither would be settled. -/
theorem conflict_if_clause_reaches_the_other_law : GenuineConflict (Wide cantonal) (Wide federal) :=
  ⟨witness, collide,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

end BihLaw.Findings.Bih1320CrossCheck
