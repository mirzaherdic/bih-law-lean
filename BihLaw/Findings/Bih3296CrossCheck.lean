import BihLaw.Defeasible

/-!
# BIH-3296, cross-check (MH-2424): how long employment rests for a professional union officer

Second, independent formalization, written from the claim and the articles in `corpus/` only.

* **Zapadnohercegovački kanton**, čl. 164 st. 1: "Radniku izabranom na profesionalnu funkciju u sindikatu, prava i obveze iz radnog odnosa, na
  njegov zahtjev, miruju, a najdulje četiri godine od dana izbora, odnosno imenovanja."
* **Federation**, čl. 168 st. 1: "Radniku izabranom, odnosno imenovanom na neku od javnih dužnosti … i radniku izabranom na profesionalnu
  funkciju u sindikatu, prava i obaveze iz radnog odnosa, na njegov zahtjev, miruju, a najduže na period koliko traje obavljanje te funkcije,
  od dana izbora odnosno imenovanja."

**Not two ceilings.** 'Miruju' is what the law makes of the worker's request, so within the limit the employer has no choice: a request for the
whole office is met in full (Federation) or cut at four years (canton). Were each article only a ceiling, any shorter rest would satisfy
both (`compatible_if_only_ceilings`); the words 'na njegov zahtjev, miruju' exclude that.

**One term.** The canton counts from 'dana izbora', so a second election may start a new count. The witness has one term of five years.

**Čl. 1 of both laws**: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A third law with its own rule is an exception
to both norms. If the words reached the other labour law, each would give way to the other, and nothing would be settled
(`conflict_if_clause_reaches_the_other_law`). Čl. 181 of the federal law has the cantons adopt or align their rules 'sa ovim zakonom': a
canton's departure is not the other law for which čl. 1 leaves room. Read one way only, with the canton giving way, the pair would be settled for the
federal law (`settled_if_only_the_canton_yields`); the same words stand in both laws, so nothing supports that reading.

The federal law applies in the whole Federation, the canton's in the canton (čl. 1): both govern a worker there.
-/

namespace BihLaw.Findings.Bih3296CrossCheck

/-- One worker, one uninterrupted term of a professional office in a union. -/
structure Situation where
  /-- employed under a contract of employment (čl. 6 of both laws) -/
  worker : Bool
  /-- employed in Zapadnohercegovački kanton -/
  inCanton : Bool
  /-- 'izabranom na profesionalnu funkciju u sindikatu' -/
  electedToUnionOffice : Bool
  /-- 'na njegov zahtjev' -/
  requested : Bool
  /-- the months, from the day of election, for which the worker asks -/
  requestedMonths : Nat
  /-- the months the office lasts, from the day of election -/
  officeMonths : Nat
  /-- a third law or a treaty has its own rule (čl. 1 of both laws) -/
  thirdLawOtherwise : Bool
  deriving Repr

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.thirdLawOtherwise = true }

/-- ŽZH čl. 164 st. 1. Conduct: the months for which the employer treats the rights and duties as resting. They rest for as long as asked, within
the office ('nakon završenog mandata', st. 2) and four years. -/
def cantonal : Norm Situation Nat :=
  { source := canton "čl. 164 st. 1"
    scope := fun s => s.worker = true ∧ s.inCanton = true ∧ s.electedToUnionOffice = true ∧ s.requested = true
    exceptions := [thirdLaw (canton "čl. 1")]
    deontic := .duty fun s c => c = min (min s.requestedMonths s.officeMonths) 48 }

/-- FBiH čl. 168 st. 1, for the union officer: as long as asked, within the time the office lasts. -/
def federal : Norm Situation Nat :=
  { source := fbih "čl. 168 st. 1"
    scope := fun s => s.worker = true ∧ s.electedToUnionOffice = true ∧ s.requested = true
    exceptions := [thirdLaw (fbih "čl. 1")]
    deontic := .duty fun s c => c = min s.requestedMonths s.officeMonths }

/-- A worker in the canton elected to a professional union office for five years, who asks for the rest for the whole term. -/
def witness : Situation :=
  { worker := true, inCanton := true, electedToUnionOffice := true, requested := true
    requestedMonths := 60, officeMonths := 60, thirdLawOtherwise := false }

theorem collide : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · simp [cantonal, thirdLaw, witness]
  · simp [federal, thirdLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- **The conflict.** In the fifth year of the term the employment of the witness still rests under the federal law and no longer rests under the
canton's; the employer can follow only one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A labour law that gives way to every law of another legal order. -/
def Wide (n : Norm Situation Nat) : Norm Situation Nat :=
  { n with yields := fun src => src.rank = .law ∧ src.jurisdiction ≠ n.source.jurisdiction }

/-- If 'drugim zakonom' reached the other labour law, it would do so in both laws. -/
theorem conflict_if_clause_reaches_the_other_law : GenuineConflict (Wide cantonal) (Wide federal) :=
  ⟨witness, collide,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

/-- Control: if only the canton's clause reached the other law, the federal norm would be settled over the canton's. -/
theorem settled_if_only_the_canton_yields : Settled federal (Wide cantonal) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion (show Jurisdiction.canton _ = .fbih from hp.1)
  | posterior => exact Jurisdiction.noConfusion (show Jurisdiction.canton _ = .fbih from hp.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion (show Jurisdiction.canton _ = .fbih from h)
    · exact Jurisdiction.noConfusion (show Jurisdiction.canton _ = .state from h)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: an office or a request of four years or less meets both laws. -/
theorem no_collision_within_four_years (s : Situation) (h : min s.requestedMonths s.officeMonths ≤ 48) :
    ¬ Collide cantonal federal s :=
  fun hc => hc.2.2 (min s.requestedMonths s.officeMonths) ⟨(Nat.min_eq_left h).symm, rfl⟩

/-- Control: two mere ceilings would be compatible in every situation (a rest of no month meets both). -/
theorem compatible_if_only_ceilings (s : Situation) :
    ∃ c, c ≤ min (min s.requestedMonths s.officeMonths) 48 ∧ c ≤ min s.requestedMonths s.officeMonths :=
  ⟨0, Nat.zero_le _, Nat.zero_le _⟩

end BihLaw.Findings.Bih3296CrossCheck
