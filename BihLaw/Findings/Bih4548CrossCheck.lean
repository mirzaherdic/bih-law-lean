import BihLaw.Defeasible

/-!
# BIH-4548, cross-check (MH-3977)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Decision of the Government of Kanton Sarajevo (11/25) čl. 4 st. 4, 5: the Ministry calls a second competition for the public
secondary schools that did not fill their places in the first one, published at the latest 15 days before the school year. School law
(27/24) čl. 66 st. 1: pupils are enrolled in the first grade on a public competition published at the latest two months before it.

'Najkasnije 15 dana' alone does not collide with 'najkasnije dva mjeseca': an early second competition keeps both
(`no_collision_if_first_was_early`). They collide where the first competition, itself in time, closed when the two months had begun.
-/

namespace BihLaw.Findings.Bih4548CrossCheck

/-- One public secondary school and one pupil, in one year. Days are counted within the calendar year (1 January = 1). -/
structure Situation where
  /-- The school year is one to which the law (from 2024/25) and the decision (in force 21. 3. 2025) apply. -/
  bothInForce : Bool
  /-- The school is a 'javna ustanova'. -/
  publicSchool : Bool
  /-- Last day that is two months before the school year starts. -/
  twoMonthsBefore : Nat
  /-- Last day that is 15 days before the school year starts. -/
  fifteenDaysBefore : Nat
  /-- The first competition was published on this day and closed on that one. -/
  firstPublished : Nat
  firstClosed : Nat
  /-- Places of the enrolment plan stayed free after the first competition. -/
  placesLeft : Bool
  /-- The pupil applied in the first competition. -/
  appliedInFirst : Bool

/-- What is done about the free places. -/
structure Conduct where
  /-- The day a second competition is published, if one is. -/
  secondPublished : Option Nat
  /-- Pupils are enrolled on it. -/
  enrolsOnSecond : Bool

def decision (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .bylaw
  act := "Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 11/25, 37/25"
  article := article

def schoolLaw (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 27/24"
  article := article

/-- Decision čl. 4 st. 4: 'Ministarstvo raspisuje drugi konkurs za upis učenika u prvi razred za srednje škole kao javne ustanove koje
ne popune planirana mjesta u prvom konkursnom roku'; st. 5: 'najkasnije 15 dana prije početka školske godine'. The first competition
is published at the latest two months before the school year (st. 2). The second is called for the places the first left, so after it
closed, and 'za upis učenika': pupils are enrolled on it. -/
def second : Norm Situation Conduct where
  source := decision "čl. 4 st. 2, 4 i 5"
  enacted := 20250321
  scope := fun s => s.bothInForce = true ∧ s.publicSchool = true ∧ s.firstPublished ≤ s.twoMonthsBefore ∧ s.placesLeft = true
  deontic := .duty fun s c => c.enrolsOnSecond = true ∧
    ∃ d, c.secondPublished = some d ∧ s.firstClosed < d ∧ d ≤ s.fifteenDaysBefore

/-- Law čl. 67 st. 3: pupils who had to enrol by competition and did not apply are given a free place by the Ministry. That is the
law's own way without a (new) competition; it does not reach pupils who applied and were not admitted. -/
def notApplied : Exception Situation where
  source := schoolLaw "čl. 67 st. 3"
  holds := fun s => s.appliedInFirst = false

/-- Law čl. 66 st. 1: 'Učenici se upisuju u prvi razred srednje škole na osnovu javnog konkursa koji se objavljuje najkasnije dva
mjeseca prije početka školske godine.' It speaks of every secondary school and every competition on which pupils are enrolled. -/
def law : Norm Situation Conduct where
  source := schoolLaw "čl. 66 st. 1"
  enacted := 20240719
  scope := fun s => s.bothInForce = true
  exceptions := [notApplied]
  deontic := .duty fun s c => c.enrolsOnSecond = true → ∃ d, c.secondPublished = some d ∧ d ≤ s.twoMonthsBefore

theorem unsettled : ¬ Settled second law ∧ ¬ Settled law second :=
  unsettled_of_rank_ne (by decide) id id

/-- 2025: the school year starts on 1 September (law čl. 44 st. 4; day 244), so the two months end on 1 July (day 182) and the 15 days
on 17 August (day 229). The first competition is published on the last lawful day, 1 July, and is open for five working days, to
7 July (day 188). A public school has places left; the pupil applied in the first competition and was not admitted. -/
def witness : Situation where
  bothInForce := true
  publicSchool := true
  twoMonthsBefore := 182
  fifteenDaysBefore := 229
  firstPublished := 182
  firstClosed := 188
  placesLeft := true
  appliedInFirst := true

/-- Wherever the first competition closed on or after the last day of the law. -/
theorem conflict_at {s : Situation} (h1 : second.scope s) (ha : s.appliedInFirst = true)
    (hc : s.twoMonthsBefore ≤ s.firstClosed) : GenuineConflictAt second law s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h1, ⟨h1.1, ?_⟩, ?_⟩, unsettled⟩
  · intro e he hs
    rw [List.mem_singleton.mp he] at hs
    exact Bool.noConfusion (ha.symm.trans hs)
  · intro c ⟨⟨he, d, hd, hlt, _⟩, h2⟩
    obtain ⟨d', hd', hle⟩ := h2 he
    have : d = d' := Option.some.inj (hd.symm.trans hd')
    omega

/-- In `witness` the Ministry has to publish the second competition after 7 July and have pupils enrolled on it; the law lets pupils
be enrolled only on a competition published by 1 July. -/
theorem conflict : GenuineConflict second law :=
  ⟨witness, conflict_at ⟨rfl, rfl, by decide, rfl⟩ rfl (by decide)⟩

/-- Control: nothing collides where the first competition closed so early that the second can still be published in the law's time. -/
theorem no_collision_if_first_was_early {s : Situation} (h : s.firstClosed < s.twoMonthsBefore)
    (ho : s.twoMonthsBefore ≤ s.fifteenDaysBefore) : ¬ Collide second law s :=
  fun hc => hc.2.2 ⟨some s.twoMonthsBefore, true⟩ ⟨⟨rfl, _, rfl, h, ho⟩, fun _ => ⟨_, rfl, Nat.le_refl _⟩⟩

/-- Control: for pupils who did not apply the law itself opens the free places. -/
theorem no_collision_if_not_applied {s : Situation} (h : s.appliedInFirst = false) : ¬ Collide second law s :=
  not_collide_of_defeated_right ⟨notApplied, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: one competition in time is enough, and the later one continues it. The law has no words on a further
competition or on a part of one, and the decision calls it 'drugi konkurs', with a publication and a time of its own. -/
def lawFirstOnly : Norm Situation Conduct :=
  { law with deontic := .duty fun s c => c.enrolsOnSecond = true → s.firstPublished ≤ s.twoMonthsBefore }

theorem no_collision_if_first_is_enough {s : Situation} (h : s.firstClosed < s.fifteenDaysBefore) :
    ¬ Collide second lawFirstOnly s :=
  fun hc => hc.2.2 ⟨some s.fifteenDaysBefore, true⟩ ⟨⟨rfl, _, rfl, h, Nat.le_refl _⟩, fun _ => hc.1.1.2.2.1⟩

end BihLaw.Findings.Bih4548CrossCheck
