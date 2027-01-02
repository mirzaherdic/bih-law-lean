import BihLaw.Defeasible

/-!
# BIH-4551, cross-check (MH-3977)

Second formalization, made from the claim and the acts alone (`docs/method/cross-check.md`).

Decision of the Government of Kanton Sarajevo (11/25) čl. 18 st. 3: a pupil who finished primary school in BiH outside the canton
without a passed matura may be enrolled if the pupil meets the criteria of čl. 17 and has at least the points of the last pupil on the
ranking list who was admitted. School law (27/24) čl. 68 st. 1: citizens of BiH who finished primary school in BiH outside the canton
are enrolled under the same conditions as pupils from the canton.

Two differences of treatment, each enough for a collision: no points in place of the matura (`conflict`), and the points of the last
admitted pupil even where places are free (`conflict_with_equivalent`). Points are in hundredths.
-/

namespace BihLaw.Findings.Bih4551CrossCheck

structure Situation where
  /-- The law (applied from 2024/25) and the decision (in force 21. 3. 2025) apply to the enrolment. -/
  bothInForce : Bool
  citizen : Bool
  /-- Finished primary school in BiH outside Kanton Sarajevo. -/
  finishedElsewhereInBiH : Bool
  /-- That school taught a programme of another state (čl. 18 st. 2 has its own rule for it). -/
  foreignProgramme : Bool
  /-- 'polagao maturu' and passed it. -/
  maturaPassed : Bool
  /-- No external matura was organised where the pupil finished primary school. -/
  maturaNotOrganised : Bool
  /-- A decision of the Government gives more favourable conditions (returnees; law čl. 68 st. 2). -/
  favourableDecision : Bool
  /-- Points without the matura (čl. 12 tač. a, b; čl. 13 to 15). -/
  base : Nat
  /-- Points for the matura that čl. 18 st. 4 with čl. 12 tač. c gives for the marks of this pupil. -/
  equivalent : Nat
  /-- The lowest number of points for the school (čl. 17). -/
  minimum : Nat
  /-- Points of the last admitted pupil on the ranking list. -/
  lastAdmitted : Nat
  /-- The school has a place of the plan free after everyone on the list. -/
  freePlace : Bool

/-- Whether the pupil is enrolled. -/
abbrev Enrolled := Bool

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

/-- Points a pupil from the canton would have: where no matura was organised, čl. 18 st. 4 gives the equivalent ('ukoliko se ne
organizuje eksterna matura u Kantonu Sarajevo, određuje se ekvivalent bodova'). A pupil from the canton who simply did not sit it, or
failed, gets none. -/
def cantonPoints (s : Situation) : Nat :=
  if s.maturaNotOrganised = true then s.base + s.equivalent else s.base

/-- A pupil from the canton with these marks is enrolled: enough points for the school (čl. 17), and a free place or more points than
the last one admitted. Equal points are left out (čl. 17 st. 3 and 19 then decide). -/
def cantonWouldEnrol (s : Situation) : Prop :=
  s.minimum ≤ cantonPoints s ∧ (s.freePlace = true ∨ s.lastAdmitted < cantonPoints s)

/-- Decision čl. 18 st. 3: 'Učeniku koji je završio osnovnu školu u Bosni i Hercegovini izvan Kantona Sarajevo, a nije polagao maturu ili
nema položenu maturu, može se omogućiti upis u školu za koju ispunjava kriterije iz člana 17. ove odluke i uz uslov da ima jednak ili
veći broj bodova od učenika koji je bio posljednji na rang listi, a koji je ostvario pravo na upis u toj školi.' Without the two
conditions no enrolment. Its points are those of čl. 17 st. 1 without an equivalent: čl. 18 gives one in st. 2 (foreign schools and
programmes) and in st. 4 ('kandidat sa područja Kantona Sarajevo'), and in st. 3 none. An inference from the three paragraphs. -/
def outsider : Norm Situation Enrolled where
  source := decision "čl. 18 st. 3"
  enacted := 20250321
  scope := fun s => s.bothInForce = true ∧ s.finishedElsewhereInBiH = true ∧ s.maturaPassed = false ∧ s.foreignProgramme = false
  deontic := .duty fun s c => c = true → s.minimum ≤ s.base ∧ s.lastAdmitted ≤ s.base

/-- Law čl. 68 st. 2: more favourable conditions by decision of the Government for returnees' children. -/
def favourable : Exception Situation where
  source := schoolLaw "čl. 68 st. 2"
  holds := fun s => s.favourableDecision = true

/-- Law čl. 68 st. 1: 'Učenici državljani BiH koji su završili osnovnu školu u BiH izvan Kantona upisuju se pod istim uvjetima kao i
učenici s područja Kantona.' Who would be enrolled with the same results as a pupil from the canton is enrolled. Decision čl. 22 st. 1
repeats it, and the state framework law čl. 12 has enrolment rest on 'uslovima jednakopravnog natjecanja'. -/
def law : Norm Situation Enrolled where
  source := schoolLaw "čl. 68 st. 1"
  enacted := 20240719
  scope := fun s => s.bothInForce = true ∧ s.citizen = true ∧ s.finishedElsewhereInBiH = true
  exceptions := [favourable]
  deontic := .duty fun s c => cantonWouldEnrol s → c = true

theorem unsettled : ¬ Settled outsider law ∧ ¬ Settled law outsider :=
  unsettled_of_rank_ne (by decide) id id

theorem law_applies {s : Situation} (h : law.scope s) (hf : s.favourableDecision = false) : law.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  rw [List.mem_singleton.mp he] at hs
  exact Bool.noConfusion (hf.symm.trans hs)

/-- A citizen who finished primary school in BiH outside the canton, where no external matura was organised, with the best mark in
everything: 52 points for the general result and 24 for the three subjects (čl. 12 tač. a, b), no extra points. The equivalent of
čl. 18 st. 4 would be 3 · 20 · 0,50 = 30, by the coefficient of čl. 12 tač. c 24 points. A public grammar school asks for 78
(čl. 17 st. 4); its last admitted pupil has 90. -/
def witness : Situation where
  bothInForce := true
  citizen := true
  finishedElsewhereInBiH := true
  foreignProgramme := false
  maturaPassed := false
  maturaNotOrganised := true
  favourableDecision := false
  base := 7600
  equivalent := 2400
  minimum := 7800
  lastAdmitted := 9000
  freePlace := false

/-- A pupil from the canton with the marks of `witness` has 100 points and is enrolled; this pupil has 76, fewer than the 78 the school
asks for, and may not be. -/
theorem conflict : GenuineConflict outsider law := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, law_applies ⟨rfl, rfl, rfl⟩ rfl, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1 (h2 ⟨by decide, Or.inr (by decide)⟩)).1 (by decide)

/-- The other reading of st. 3: its silence does not refuse an equivalent, and čl. 22 st. 1 brings that of st. 4 in. -/
def outsiderWithEquivalent : Norm Situation Enrolled :=
  { outsider with deontic := .duty fun s c => c = true → s.minimum ≤ cantonPoints s ∧ s.lastAdmitted ≤ cantonPoints s }

/-- 82 points with the equivalent at a grammar school with a free place, whose last admitted pupil has 90. -/
def witnessFreePlace : Situation :=
  { witness with base := 6200, equivalent := 2000, freePlace := true }

/-- The collision stays on that reading: a pupil from the canton with 82 points gets the free place, this pupil needs the 90 of the
last one admitted. -/
theorem conflict_with_equivalent : GenuineConflict outsiderWithEquivalent law := by
  refine ⟨witnessFreePlace, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, law_applies ⟨rfl, rfl, rfl⟩ rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1 (h2 ⟨by decide, Or.inl rfl⟩)).2 (by decide)

/-- A matura was organised and this pupil did not sit it, so that no pupil has an equivalent. 82 points, a grammar school with a free
place, whose last admitted pupil has 90. -/
def witnessNoEquivalent : Situation :=
  { witness with maturaNotOrganised := false, base := 8200, equivalent := 0, freePlace := true }

/-- Added after the comparison with the first module, whose main doubt is that 'pod istim uvjetima' may mean one formula for all, with
nothing for an examination not taken. The norms are those of `conflict`, unchanged, and no equivalent is counted for anyone: a pupil
from the canton with 82 points gets the free place, this pupil needs the 90 of the last one admitted. -/
theorem conflict_without_any_equivalent : GenuineConflict outsider law := by
  refine ⟨witnessNoEquivalent, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, law_applies ⟨rfl, rfl, rfl⟩ rfl, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1 (h2 ⟨by decide, Or.inl rfl⟩)).2 (by decide)

/-- Control: nothing collides only if both readings are left at once: the equivalent is given, and the pupil is ranked with the
others, so that the condition on the last admitted pupil asks nothing where a place is free. -/
def outsiderRanked : Norm Situation Enrolled :=
  { outsider with deontic := .duty fun s c => c = true →
      s.minimum ≤ cantonPoints s ∧ (s.freePlace = true ∨ s.lastAdmitted ≤ cantonPoints s) }

theorem no_collision_if_ranked_with_equivalent (s : Situation) : ¬ Collide outsiderRanked law s := by
  intro h
  by_cases hc : cantonWouldEnrol s
  · exact h.2.2 true ⟨fun _ => ⟨hc.1, hc.2.imp id Nat.le_of_lt⟩, fun _ => rfl⟩
  · exact h.2.2 false ⟨fun h => Bool.noConfusion h, fun h => absurd h hc⟩

/-- Control: nothing collides where a matura was organised, the pupil did not pass it and no place is free: a pupil from the canton
then has no equivalent either. -/
theorem no_collision_if_matura_missed {s : Situation} (hm : s.maturaNotOrganised = false) (hp : s.freePlace = false) :
    ¬ Collide outsider law s := by
  intro h
  by_cases hc : cantonWouldEnrol s
  · have hb : cantonPoints s = s.base := by simp [cantonPoints, hm]
    have h2 := hc.2.resolve_left (by simp [hp])
    have h1 := hc.1
    rw [hb] at h1 h2
    exact h.2.2 true ⟨fun _ => ⟨h1, Nat.le_of_lt h2⟩, fun _ => rfl⟩
  · exact h.2.2 false ⟨fun h => Bool.noConfusion h, fun h => absurd h hc⟩

end BihLaw.Findings.Bih4551CrossCheck
