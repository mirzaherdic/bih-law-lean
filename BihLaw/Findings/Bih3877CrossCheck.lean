import BihLaw.Defeasible

/-!
# BIH-3877, cross-check (MH-2598)

Second formalization, written without reading `BihLaw.Findings.Bih3877` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim,
`corpus/rs/zakon-o-zaposljavanju-stranih-drzavljana-i-lica-bez-drzavljanstva/` (whole) and
`corpus/rs/zakon-o-prekrsajima-republike-srpske/`.

* Employment of foreigners, čl. 15 st. 1: "Novčanom kaznom od 500 do 50.000 KM kazniće se za prekršaj poslodavac, ako: a) zaposli stranca
  bez radne dozvole, …" (items a to d). Čl. 3 st. 1: the employer is a "pravno ili fizičko lice koje obavlja privrednu ili drugu
  djelatnost i zapošljava radnike na teritoriji Republike Srpske". St. 3 fines the responsible person apart. No permit is needed for
  the foreigners of čl. 10 and čl. 6 st. 5. In force since 9. 4. 2009; 117/11 and 56/22 left čl. 3 and 15 alone.
* Zakon o prekršajima čl. 43 st. 3: "Za prekršaj propisan zakonom novčana kazna ne može se propisati za fizičko lice u iznosu većem od
  10.000 KM, za odgovorno lice u pravnom licu i preduzetniku u iznosu većem od 20.000 KM, a za pravno lice u iznosu većem od
  200.000 KM." St. 4 is for decrees and decisions, st. 5 for taxes, customs and finance. In force since 26. 7. 2014.

**Readings.**

* A natural person with an activity may be an entrepreneur or not (a farmer, a free profession). Both limits lie under 50.000 KM; the
  conflict is proved for both.
* Čl. 43 says what may be laid down. It is read as reaching the fine imposed under an older law too: otherwise it would limit
  no law, since no law binds later ones, and čl. 48 st. 2 tač. 2 and čl. 49 st. 6 measure the court's own fine by the highest fine
  of this law. An inference: `no_conflict_if_legislator_only`.
* **Priority**: čl. 15 is the special and earlier rule, čl. 43 the general and later one; the later law has no clause on older laws
  (čl. 241 to 245).
-/

namespace BihLaw.Findings.Bih3877CrossCheck

open BihLaw

inductive Offender where
  | naturalPerson
  | entrepreneur
  | responsiblePerson
  | legalPerson
  deriving DecidableEq

inductive Misdemeanour where
  /-- čl. 15 st. 1 tač. a; `permitNeeded`: not one of the foreigners of čl. 10 or čl. 6 st. 5 -/
  | foreignerWithoutPermit (permitNeeded : Bool)
  /-- čl. 15 st. 1 tač. b to d -/
  | otherForeignerBreach
  /-- of another law; `fiscal`: taxes, customs, finance (čl. 43 st. 5) -/
  | otherLaw (fiscal : Bool)
  /-- of a decree or decision (čl. 43 st. 4) -/
  | bylaw
  deriving DecidableEq

structure Case where
  offender : Offender
  misdemeanour : Misdemeanour
  /-- "obavlja privrednu ili drugu djelatnost i zapošljava radnike na teritoriji Republike Srpske" -/
  activityWithWorkers : Bool

/-- čl. 15 st. 1 with čl. 3 st. 1. The conduct is the fine imposed, in KM. -/
def foreignersFine : Norm Case Nat :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o zapošljavanju stranih državljana i lica bez državljanstva",
                gazette := "Službeni glasnik Republike Srpske 24/09, 117/11, 56/22", article := "čl. 15 st. 1" },
    enacted := 20090409,
    scope := fun c => c.offender ≠ .responsiblePerson ∧ c.activityWithWorkers = true ∧
      ((∃ p, c.misdemeanour = .foreignerWithoutPermit p) ∨ c.misdemeanour = .otherForeignerBreach),
    exceptions := [{ source := { jurisdiction := .rs, rank := .law,
                                 act := "Zakon o zapošljavanju stranih državljana i lica bez državljanstva",
                                 gazette := "Službeni glasnik Republike Srpske 24/09, 117/11, 56/22",
                                 article := "čl. 6 st. 5, čl. 10" },
                     holds := fun c => c.misdemeanour = .foreignerWithoutPermit false }],
    deontic := .permission fun _ f => 500 ≤ f ∧ f ≤ 50000 }

/-- čl. 43 st. 3 -/
def ceiling : Offender → Nat
  | .naturalPerson => 10000
  | .entrepreneur => 20000
  | .responsiblePerson => 20000
  | .legalPerson => 200000

/-- čl. 43 st. 3: misdemeanours laid down by a law, those of st. 5 aside. -/
def fineCeiling : Norm Case Nat :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
                gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article := "čl. 43 st. 3" },
    enacted := 20140726,
    scope := fun c => c.misdemeanour ≠ .bylaw ∧ c.misdemeanour ≠ .otherLaw true,
    deontic := .duty fun c f => f ≤ ceiling c.offender }

/-- Someone with an activity and workers in the RS who employed a foreigner without the permit needed. -/
def witness (o : Offender) : Case := ⟨o, .foreignerWithoutPermit true, true⟩

theorem collide (o : Offender) (ho : o ≠ .responsiblePerson) (hc : ceiling o < 50000) :
    Collide foreignersFine fineCeiling (witness o) := by
  refine ⟨⟨⟨ho, rfl, Or.inl ⟨true, rfl⟩⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨(fun h => by cases h), (fun h => by cases h)⟩,
    50000, ⟨by decide, by decide⟩, fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hc h)⟩
  intro e he
  simp only [foreignersFine, List.mem_singleton] at he
  subst he
  intro h
  cases h

theorem special : PrevailsBy .specialis foreignersFine fineCeiling := by
  refine ⟨rfl, rfl, ?_, ⟨.legalPerson, .otherLaw false, true⟩, ⟨by decide, by decide⟩, ?_⟩
  · intro c h
    rcases h.2.2 with ⟨p, h⟩ | h <;> exact ⟨(by rw [h]; intro h'; cases h'), (by rw [h]; intro h'; cases h')⟩
  · intro h
    rcases h.2.2 with ⟨_, h⟩ | h <;> cases h

theorem later : PrevailsBy .posterior fineCeiling foreignersFine := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A natural person with an activity and workers in the RS, not an entrepreneur, employs a foreigner without the permit needed. Čl. 15
allows a fine of 50.000 KM; čl. 43 allows none over 10.000 KM. The special rule is the earlier one and the general rule the
later one, so no rule of priority settles it. -/
theorem conflict : GenuineConflict foreignersFine fineCeiling :=
  ⟨witness .naturalPerson, collide _ (by decide) (by decide), unsettled_specialis_posterior special later⟩

/-- The same for an entrepreneur, whose limit is 20.000 KM. -/
theorem conflict_entrepreneur : GenuineConflictAt foreignersFine fineCeiling (witness .entrepreneur) :=
  ⟨collide _ (by decide) (by decide), unsettled_specialis_posterior special later⟩

/-! ## Controls -/

/-- For a legal person the range lies under the ceiling. -/
theorem legal_person_no_collision (c : Case) (h : c.offender = .legalPerson) : ¬ Collide foreignersFine fineCeiling c := by
  intro ⟨_, _, f, hf, hn⟩
  apply hn
  show f ≤ ceiling c.offender
  rw [h]
  exact Nat.le_trans hf.2 (by decide)

/-- čl. 43 st. 3 if it spoke only to those who lay fines down: it would say nothing on the fine imposed. -/
def legislatorOnly : Norm Case Nat := { fineCeiling with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict foreignersFine legislatorOnly := by
  intro ⟨_, ⟨_, _, _, _, hn⟩, _⟩
  exact hn trivial

/-! ## Added in the comparison: the limit divided by class of offender

Not part of the blind formalization. Čl. 43 st. 3 is one rule for every class above, as čl. 15 st. 1 is one range for every employer. -/

/-- A norm for natural persons only. -/
def forNaturalPersons (n : Norm Case Nat) : Norm Case Nat :=
  { n with scope := fun c => n.scope c ∧ c.offender = .naturalPerson }

/-- Both rules divided by class: the special rule is still the earlier one, and the conflict stays. -/
theorem conflict_by_class : GenuineConflict (forNaturalPersons foreignersFine) (forNaturalPersons fineCeiling) := by
  have h := collide .naturalPerson (by decide) (by decide)
  refine ⟨witness .naturalPerson, ⟨⟨⟨h.1.1, rfl⟩, h.1.2⟩, ⟨⟨h.2.1.1, rfl⟩, h.2.1.2⟩, h.2.2⟩, unsettled_specialis_posterior ?_ later⟩
  refine ⟨rfl, rfl, fun c hc => ⟨special.2.2.1 c hc.1, hc.2⟩, ⟨.naturalPerson, .otherLaw false, true⟩, ⟨⟨by decide, by decide⟩, rfl⟩, ?_⟩
  intro hc
  rcases hc.1.2.2 with ⟨_, hc⟩ | hc <;> cases hc

/-- Only the limit divided, čl. 15 left whole: the conditions cross and the later law prevails. Not taken: alternatives are divided on
both sides or on neither. -/
theorem settled_if_only_limit_divided : Settled (forNaturalPersons fineCeiling) foreignersFine := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : (witness .entrepreneur).offender = .naturalPerson :=
      (hp.2.2.1 (witness .entrepreneur) (collide .entrepreneur (by decide) (by decide)).1.1).2
    cases h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3877CrossCheck
