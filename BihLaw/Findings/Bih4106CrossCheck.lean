import BihLaw.Defeasible

/-!
# BIH-4106, second formalization (MH-3939)

Written from the claim and the articles alone. The law of Kanton Sarajevo on higher education orders an institution to complete
its institutional accreditation within four years of the work ruling (čl. 78 st. 1). By the accreditation rulebook the procedure
is carried out for an institution that has taken at least one generation of students of a three-year or four-year study through
from the first year, on five programmes for a university and on one for a 'visoka škola' (čl. 9).

Students may be enrolled only after the ruling, the entry in the Register and the court register (law čl. 47 st. 1 and 4). The
first cycle lasts three or four years of study (čl. 89 st. 1), and a year of study is a year (čl. 3 tač. b: 'jednogodišnje
razdoblje'), of which two semesters of 15 weeks are teaching (čl. 96). So the last year is counted here with the months the
generation really needs, not with twelve.

Times are in months after the day of the work ruling. The norms are of different rank, so `enacted` is left out. The three
scientific fields that čl. 9 asks of a university are left out: they can only delay the day on which its condition is met.
-/

namespace BihLaw.Findings.Bih4106CrossCheck

inductive Status where
  | university
  | college
  deriving Repr, DecidableEq

/-- The least number of programmes on which a generation must have gone through (rulebook čl. 9). -/
def Status.programmesNeeded : Status → Nat
  | .university => 5
  | .college => 1

structure Situation where
  /-- 'kojoj je izdato rješenje o ispunjavanju uvjeta za rad' (čl. 78 st. 1) -/
  hasWorkRuling : Bool
  status : Status
  /-- First-cycle programmes of three and of four years that the institution has taught since its first intake. -/
  threeYearProgrammes : Nat
  fourYearProgrammes : Nat
  /-- Month in which the first generation begins its first year; not before the ruling (čl. 47 st. 4). -/
  firstIntakeAt : Nat
  /-- Months of the last year of study until the generation has finished. -/
  lastYearMonths : Nat
  deriving Repr, DecidableEq

/-- Years of study of the generation whose end čl. 9 waits for: three if enough programmes last three years, otherwise four. -/
def Situation.yearsNeeded (s : Situation) : Nat :=
  if s.status.programmesNeeded ≤ s.threeYearProgrammes then 3 else 4

/-- The month in which the institution 'je … izvela barem jednu generaciju studenata … od prve godine studija'. -/
def Situation.generationDoneAt (s : Situation) : Nat :=
  s.firstIntakeAt + 12 * (s.yearsNeeded - 1) + s.lastYearMonths

/-- The accreditation procedure: not carried out, or opened in one month and ended some months later. -/
inductive Conduct where
  | noProcedure
  | procedure (openedAt months : Nat)
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa"
    gazette := "Službene novine Kantona Sarajevo 48/23", article := article }

/-- Čl. 78 st. 1: "Visokoškolska ustanova kojoj je izdato rješenje o ispunjavanju uvjeta za rad dužna je okončati postupak
institucionalne akreditacije najkasnije četiri godine od dobivanja rješenja." -/
def completeWithinFourYears : Norm Situation Conduct :=
  { source := lawSource "čl. 78 st. 1"
    scope := fun s => s.hasWorkRuling = true
    deontic := .duty fun _ c => ∃ o m, c = .procedure o m ∧ o + m ≤ 48 }

/-- Rulebook čl. 9: "Postupak akreditacije visokoškolske ustanove se provodi za visokoškolsku ustanovu koja je od svog osnivanja
izvela barem jednu generaciju studenata trogodišnjeg ili četverogodišnjeg studija od prve godine studija na minimalno pet
studijskih programa iz tri različite naučne/umjetničke oblasti ako imaju status univerziteta, odnosno jednom studijskom programu
ako imaju status visoke škole, …" It is written for every institution. Only the milder half of the duty is used: the procedure
may have been opened earlier, but it may not end before the generation has. -/
def onlyAfterGeneration : Norm Situation Conduct :=
  { source := rulebookSource "čl. 9"
    scope := fun _ => True
    deontic := .duty fun s c => ∀ o m, c = .procedure o m → s.generationDoneAt ≤ o + m }

/-- The norms collide wherever the generation finishes after the end of the fourth year. -/
theorem collide_of_late_generation (s : Situation) (hr : s.hasWorkRuling = true) (h : 48 < s.generationDoneAt) :
    Collide completeWithinFourYears onlyAfterGeneration s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨o, m, e, h1⟩, h2⟩
  have := h2 o m e
  omega

/-- So they collide for every institution with four-year programmes only whose first generation begins more than
12 - `lastYearMonths` months after the ruling. -/
theorem collide_four_year_only (s : Situation) (hr : s.hasWorkRuling = true) (h3 : s.threeYearProgrammes = 0)
    (h : 12 < s.firstIntakeAt + s.lastYearMonths) : Collide completeWithinFourYears onlyAfterGeneration s := by
  apply collide_of_late_generation s hr
  have hy : s.yearsNeeded = 4 := by
    unfold Situation.yearsNeeded
    rw [h3]
    cases s.status <;> rfl
  unfold Situation.generationDoneAt
  rw [hy]
  omega

/-- A 'visoka škola' with one programme of four years. It got its ruling in April and began teaching in October of that year; its
first generation finishes nine months into the last year, in July, four years and three months after the ruling. -/
def witness : Situation :=
  { hasWorkRuling := true, status := .college, threeYearProgrammes := 0, fourYearProgrammes := 1
    firstIntakeAt := 6, lastYearMonths := 9 }

/-- **BIH-4106.** The law wants the procedure over by month 48; the rulebook does not let it be carried out before the generation
has finished, in month 51. A bylaw against its law: no rule settles it. -/
theorem conflict : GenuineConflict completeWithinFourYears onlyAfterGeneration :=
  ⟨witness, collide_four_year_only witness rfl rfl (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a university with five programmes of four years. -/
theorem conflict_university : GenuineConflict completeWithinFourYears onlyAfterGeneration :=
  ⟨{ witness with status := .university, fourYearProgrammes := 5 }, collide_four_year_only _ rfl rfl (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails completeWithinFourYears onlyAfterGeneration witness :=
  have hc := collide_four_year_only witness rfl rfl (by decide)
  (superior_beats_posterior (a := completeWithinFourYears) (b := onlyAfterGeneration) rfl (by decide) (fun h => h)
    (fun h => h) hc.1 hc.2.1).2

/-- Control: a generation that finishes by the end of the fourth year leaves no collision, as with a three-year programme begun
in the same October (month 39). -/
theorem no_collision_if_generation_in_time (s : Situation) (h : s.generationDoneAt ≤ 48) :
    ¬ Collide completeWithinFourYears onlyAfterGeneration s := by
  intro ⟨_, _, hc⟩
  refine hc (.procedure 48 0) ⟨⟨48, 0, rfl, by decide⟩, ?_⟩
  intro o m e
  cases e
  exact h

example : ({ witness with threeYearProgrammes := 1 } : Situation).generationDoneAt = 39 := by decide

/-- Control: if čl. 78 st. 1 gave way to the acts the law sends to (čl. 79 st. 3, čl. 81 st. 2 and 3), the pair would be settled.
Not taken: those paragraphs leave the conduct of the procedure and the day of filing to the acts below the law, not the law's
own last day for completing it. -/
theorem settled_if_law_yields :
    Settled onlyAfterGeneration { completeWithinFourYears with yields := fun src => src.rank = .bylaw } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih4106CrossCheck
