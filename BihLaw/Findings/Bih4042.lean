import BihLaw.Defeasible

/-!
# BIH-4042: technical protection in schools of Tuzla Canton: every school must procure it (decree čl. 6 st. 4, 1) vs a school may have it (school laws čl. 31a, 34a st. 1)

Formalized in MH-3543.

Laws (primary school law čl. 31a, secondary school law čl. 34a, the same words, both inserted by 12/23):
* st. 1: 'Школа може имати одговарајућу техничку и физичку заштиту.'
* st. 2: 'Ближи пропис о обезбјеђењу и провођењу одговарајуће техничке и физичке заштите у школи доноси Влада Кантона.'

Decree 15/23, adopted under st. 2, in force on adoption, 22. 8. 2023 (čl. 11):
* čl. 6 st. 1: 'Tehnička zaštita u školi osigurava se u svim školskim objektima osnovnih i srednjih škola u kojima se realizuje odgojno-obrazovni rad.'
* st. 2: 'Osiguranje tehničke zaštite u školi vrši se u skladu sa ovom uredbom, procjenom ugroženosti i elaboratom o zaštiti.'
* st. 4: 'Škole su dužne, na osnovu ove uredbe, procjeniti ugroženosti i elaborata iz stava (2) ovog člana, te, u skladu sa raspoloživim finansijskim sredstvima, provesti
  odgovarajuće postupke javne nabavke osiguranja tehničke zaštite u školskim objektima, … najkasnije do 31.12.2023. godine.'

**Readings of the law** (`Reading`). Taken: `choice`, the school decides whether to have protection. The laws write a duty of the school as 'школа је … дужна' (primary school law čl. 27 st. 3).
* `power`: st. 1 only allows protection and says nothing on doing without it. Nothing collides (`no_collision_if_power`).
* `delegated`: the 'ближи пропис' of st. 2 may also say whether a school must have it. The law gives way (`settled_if_delegated`). Against it: st. 2 speaks of how protection is
  ensured and carried out, and a detailed rule carries out st. 1.
No words decide between the three.

**Reading of the deadline** (`continuing`). The witness is a case of autumn 2023, before the deadline, so the result needs no reading of it. If the duty goes on for a school that has not
complied, the collision exists today too (`conflict_today_if_continuing`).
-/

namespace BihLaw.Findings.Bih4042

open BihLaw

/-- A school of Tuzla Canton deciding on technical protection of one of its buildings. -/
structure Situation where
  /-- a secondary school; if not, a primary school -/
  secondary : Bool
  /-- čl. 6 st. 1: teaching takes place in the building -/
  teachingBuilding : Bool
  /-- čl. 6 st. 2, 4: the threat assessment and the study on protection call for technical protection -/
  assessmentCallsForIt : Bool
  /-- čl. 6 st. 4: the school has the money -/
  fundsAvailable : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat

structure Conduct where
  /-- the school carries out the procurement and gets technical protection -/
  procures : Bool

/-- What st. 1 and 2 of čl. 31a and 34a leave to the school. -/
inductive Reading where
  | choice
  | power
  | delegated

def decree (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .bylaw
    act := "Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama Tuzlanskog kantona"
    gazette := "Službene novine Tuzlanskog kantona 15/23", article }

def primaryLaw : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
    article := "čl. 31a st. 1" }

def secondaryLaw : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
    article := "čl. 34a st. 1" }

/-- Čl. 31a (`sec = false`) and čl. 34a (`sec = true`), quoted above, for the schools of each law. `yields` only under the reading `delegated`, from st. 2. -/
def mayHave (r : Reading) (sec : Bool) : Norm Situation Conduct :=
  { source := if sec = true then secondaryLaw else primaryLaw
    scope := fun s => s.secondary = sec
    yields := fun src => r = .delegated ∧ src.act = (decree "").act
    deontic := .permission fun _ c => match r with
      | .power => c.procures = true
      | _ => True }

/-- Decree čl. 6 st. 4 with st. 1 and 2 (quoted above): from the day the decree is in force to the deadline, and after it if the duty continues. -/
def mustProcure (continuing : Bool) : Norm Situation Conduct :=
  { source := decree "čl. 6 st. 4", enacted := 20230822
    scope := fun s => s.teachingBuilding = true ∧ s.assessmentCallsForIt = true ∧ s.fundsAvailable = true ∧
      20230822 ≤ s.date ∧ (s.date ≤ 20231231 ∨ continuing = true)
    deontic := .duty fun _ c => c.procures = true }

/-- A school with the money, whose assessment calls for an alarm and video surveillance. -/
def school (sec : Bool) (date : Nat) : Situation :=
  { secondary := sec, teachingBuilding := true, assessmentCallsForIt := true, fundsAvailable := true, date }

def doesWithout : Conduct := { procures := false }

theorem rank_law (r : Reading) (sec : Bool) : (mayHave r sec).source.rank = .law := by
  cases sec <;> rfl

theorem unsettled (sec k : Bool) :
    ¬ Settled (mayHave .choice sec) (mustProcure k) ∧ ¬ Settled (mustProcure k) (mayHave .choice sec) :=
  unsettled_of_rank_ne (by rw [rank_law]; show Rank.law ≠ Rank.bylaw; decide) (fun h => Reading.noConfusion h.1) (fun h => h)

theorem decree_applies_2023 (sec k : Bool) : (mustProcure k).applies (school sec 20231001) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by show 20230822 ≤ 20231001; decide, Or.inl (by show 20231001 ≤ 20231231; decide)⟩

theorem conflict_for (sec k : Bool) : GenuineConflict (mayHave .choice sec) (mustProcure k) :=
  ⟨school sec 20231001, ⟨Norm.applies_of_no_exceptions rfl rfl, decree_applies_2023 sec k, doesWithout, trivial, fun h => Bool.noConfusion h⟩,
    unsettled sec k⟩

/-- On 1. 10. 2023 a primary school has the money, its assessment calls for technical protection of a building with classrooms, and it decides to do without. Čl. 31a st. 1 leaves
that to it; čl. 6 st. 4 of the decree obliges it to procure the protection by the end of the year. A bylaw against the law it was issued under: no rule reconciles them. -/
theorem conflict : GenuineConflict (mayHave .choice false) (mustProcure false) := conflict_for false false

/-- The same for a secondary school under čl. 34a st. 1. -/
theorem conflict_secondary : GenuineConflict (mayHave .choice true) (mustProcure false) := conflict_for true false

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (mayHave .choice false) (mustProcure false) (school false 20231001) :=
  (superior_beats_posterior (a := mayHave .choice false) (b := mustProcure false) (s := school false 20231001) rfl
    (by show Rank.Above .law .bylaw; decide) (fun h => Reading.noConfusion h.1) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (decree_applies_2023 false false)).2

/-! ## Controls -/

/-- If the duty goes on after the deadline, the collision exists today. -/
theorem conflict_today_if_continuing (sec : Bool) :
    GenuineConflictAt (mayHave .choice sec) (mustProcure true) (school sec 20270102) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by show 20230822 ≤ 20270102; decide, Or.inr rfl⟩,
    doesWithout, trivial, fun h => Bool.noConfusion h⟩, unsettled sec true⟩

/-- If st. 1 only allows protection, nothing collides: what it allows is what the decree orders. -/
theorem no_collision_if_power (sec k : Bool) (s : Situation) : ¬ Collide (mayHave .power sec) (mustProcure k) s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

/-- If st. 2 also lets the Government say whether a school must have protection, the law gives way to the decree and nothing is left to find. -/
theorem settled_if_delegated (sec k : Bool) : Settled (mustProcure k) (mayHave .delegated sec) := by
  have hy : (mayHave .delegated sec).yields (mustProcure k).source := ⟨rfl, rfl⟩
  have hr : (mayHave .delegated sec).source.rank ≠ (mustProcure k).source.rank := by
    rw [rank_law]; show Rank.law ≠ Rank.bylaw; decide
  refine ⟨⟨.express, rfl, Or.inl hy⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hr hp.2.1
  | posterior => exact hr hp.2.1
  | superior => exact hp.2 hy
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- A school without the money is outside the duty. -/
theorem no_duty_without_funds (k : Bool) (s : Situation) (h : s.fundsAvailable = false) : ¬ (mustProcure k).applies s := by
  intro ⟨⟨_, _, hf, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

end BihLaw.Findings.Bih4042
