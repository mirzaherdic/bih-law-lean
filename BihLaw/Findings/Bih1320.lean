import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1320: the break during the working day in Kanton 10: counted into working time (K10 čl. 44 st. 4) vs not counted (FBiH čl. 44 st. 3)

Formalized in MH-1001. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu (Službene novine Federacije BiH
26/16, 89/18, 23/20, 44/22, 39/24; "FBiH").

* K10 čl. 44 st. 1: 'Radnik koji radi dulje od šest sati dnevno ima pravo na odmor tijekom radnog dana (stanku) u trajanju od najmanje
  30 minuta.' St. 2: a minor who works at least four and a half hours. St. 4: 'Vrijeme odmora iz st. 1. i 2. ovoga članka uračunava se
  u radno vrijeme.'
* FBiH čl. 44 st. 1: 'Radnik koji radi duže od šest sati dnevno, ima pravo na odmor u toku radnog dana u trajanju od najmanje 30 minuta.'
  St. 3: 'Vrijeme odmora iz st. 1. i 2. ovog člana ne uračunava se u radno vrijeme.'
* čl. 27 st. 4 of both: Glave IV–VII (čl. 44 is in V) do not apply to a director.
* čl. 19 st. 2 of both: a collective agreement, the work rules or the contract may give more favourable rights than the law.

**The common question of the MH-973 candidates (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili
međunarodnim ugovorom nije drugačije (drukčije) određeno'. Is a cantonal general labour law a 'drugi zakon' for the federal one, or
the reverse? Decided: no.
* The federal law names cantonal regulations by their own words, beside 'zakon', wherever it gives way to them: čl. 40 st. 1 'ako za
  određeni slučaj zakonom, propisom kantona ili kolektivnim ugovorom nije drugačije određeno'; čl. 33, 53 st. 6, 63 st. 1, 81. In čl. 1
  it names only 'drugim zakonom', and in čl. 44 nothing.
* Čl. 181 orders the cantons to adopt or align their regulations with it ('donijet će odnosno uskladiti propise sa ovim zakonom'). A law
  that yielded to every cantonal rule on the same subject would have nothing the cantons could align with.
* The cantonal čl. 1 has the same words. Read as yielding to the federal labour law, it would deprive of effect every place where the
  canton changed the federal text, so also a change as plain as this one. Where K10 means the federal labour law it names it (čl. 43
  st. 5 'sukladno odredbama Zakona o radu Federaciji BiH').
* What the clause covers is a special law (police, civil service), as MH-189 and MH-947 read it: an exception to both norms here.
So neither norm `yields`. The control theorems show what rests on this: if both laws yielded the conflict would stand
(`conflict_if_both_yield`); it is settled only on the uneven reading that one yields and the other does not
(`settled_if_only_one_yields`).

Modelling choices.
* Situation: one working day of one worker. Conduct: whether the 30-minute break is counted into working time (by the employer in the
  records of čl. 43, by the inspector, by the court deciding on overtime).
* The break extended to one hour once a week (K10 st. 3, FBiH st. 2) is counted out by FBiH st. 3 and not named by K10 st. 4: a
  condition of the K10 norm.
* An agreement, work rules or contract that count the break are lawful under both laws (čl. 19 st. 2): an exception to the federal norm.
  Then nothing collides (`no_collision_if_agreed`). The conflict is about a worker for whom none does.
-/

namespace BihLaw.Findings.Bih1320

/-- A working day of a worker in Kanton 10. -/
structure Case where
  /-- Minutes worked that day ('radi dulje od šest sati dnevno'). -/
  minutesWorked : Nat
  /-- 'malodobni radnik' (K10 čl. 44 st. 2) -/
  minor : Bool
  /-- The day of the week with the break of one hour (K10 st. 3, FBiH st. 2). -/
  oneHourBreak : Bool
  /-- A director (čl. 27 of both laws). -/
  director : Bool
  /-- A collective agreement, the work rules or the contract count the break into working time (čl. 19 st. 2). -/
  countedByAgreement : Bool
  /-- A special law regulates the working time of the worker otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- Whether the time of the break is counted into working time. -/
inductive Counting where
  | counted
  | notCounted
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- Čl. 27 st. 4 of both laws: 'Na direktora se ne primjenjuju odredbe Glave IV-VII i XI ovog zakona.' -/
def directorException (src : Source) : Exception Case := { source := src, holds := fun s => s.director = true }

/-- K10 čl. 44 st. 4 with st. 1 and 2 (quoted above).

Conditions encoded: more than six hours of work that day, or a minor with at least four and a half; the break of st. 1 or 2, not the
hour of st. 3. Exceptions: čl. 1 and 27 st. 4. -/
def cantonalCounted : Norm Case Counting :=
  { source := k10Src "čl. 44 st. 4"
    enacted := 20220921
    scope := fun s => (360 < s.minutesWorked ∨ (s.minor = true ∧ 270 ≤ s.minutesWorked)) ∧ s.oneHourBreak = false
    exceptions := [specialLaw (k10Src "čl. 1"), directorException (k10Src "čl. 27 st. 4")]
    deontic := .duty fun _ c => c = .counted }

/-- FBiH čl. 19 st. 2: 'Kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu mogu se utvrditi povoljnija prava od prava
utvrđenih ovim zakonom.' -/
def agreedOtherwise : Exception Case :=
  { source := fbihSrc "čl. 19 st. 2", holds := fun s => s.countedByAgreement = true }

/-- FBiH čl. 44 st. 3 with st. 1 and 2 (quoted above).

Conditions encoded: more than six hours of work that day. Exceptions: čl. 1, 19 st. 2 and 27 st. 4. -/
def federalNotCounted : Norm Case Counting :=
  { source := fbihSrc "čl. 44 st. 3"
    scope := fun s => 360 < s.minutesWorked
    exceptions := [specialLaw (fbihSrc "čl. 1"), directorException (fbihSrc "čl. 27 st. 4"), agreedOtherwise]
    deontic := .duty fun _ c => c = .notCounted }

/-- An adult worker who works seven and a half hours beside the break; nothing agreed on the break. -/
def witness : Case :=
  { minutesWorked := 450, minor := false, oneHourBreak := false, director := false, countedByAgreement := false, specialLaw := false }

theorem collision : Collide cantonalCounted federalNotCounted witness := by
  refine ⟨⟨by unfold cantonalCounted witness; decide, ?_⟩, ⟨by unfold federalNotCounted witness; decide, ?_⟩, ?_⟩
  · simp [cantonalCounted, specialLaw, directorException, witness]
  · simp [federalNotCounted, specialLaw, directorException, agreedOtherwise, witness]
  · intro c ⟨h₁, h₂⟩
    exact Counting.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-- A worker in Livno is at work from 8.00 to 16.00 with a break of 30 minutes; no agreement, work rules or contract say anything on
the break, and no special law governs the job. The cantonal law counts the half hour (a day of eight hours), the federal law does not
(seven and a half). Full working time and overtime are measured on that count, and it is one or the other. -/
theorem conflict : GenuineConflict cantonalCounted federalNotCounted :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'drugim zakonom' in čl. 1 reached the other labour law in both laws, each would yield to the other and the conflict
would stand. -/
theorem conflict_if_both_yield :
    GenuineConflict { cantonalCounted with yields := fun src => src.jurisdiction = .fbih }
      { federalNotCounted with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- What the decision on čl. 1 excludes: of two norms of different legal orders and of the rank of a law, neither from the state,
where only `b` yields and no clause gives it priority, `a` prevails and the collision is settled. -/
theorem settled_if_only_one_yields {S C : Type} {a b : Norm S C}
    (hord : a.source.jurisdiction ≠ b.source.jurisdiction) (hrank : b.source.rank = .law)
    (hb : b.yields a.source) (ha : ¬ a.yields b.source) (hout : ¬ b.outranks a.source) : Settled a b := by
  refine ⟨⟨.express, rfl, Or.inl hb⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hord (Eq.symm hp.1)
  | posterior => exact hord (Eq.symm hp.1)
  | express =>
    cases hp with
    | inl h => exact ha h
    | inr h => exact hord (Eq.symm h.2.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨_, h, _⟩ | h
    · exact hord (Eq.symm h)
    · rw [hrank] at h; cases h
    · exact hout h

/-- Control: where an agreement, the work rules or the contract count the break, the federal law gives way to them and nothing
collides. -/
theorem no_collision_if_agreed (s : Case) (h : s.countedByAgreement = true) : ¬ Collide cantonalCounted federalNotCounted s :=
  not_collide_of_defeated_right ⟨agreedOtherwise, by simp [federalNotCounted], h⟩

end BihLaw.Findings.Bih1320
