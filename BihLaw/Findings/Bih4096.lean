import BihLaw.Defeasible

/-!
# BIH-4096: Governor of the Central Bank elected from a member who fills a vacancy: six years as Governor (Zakon o Centralnoj banci čl. 8 st. 2 tač. b) vs membership that ends with the predecessor's term (čl. 13)

Formalized in MH-3555.

**The text.**
* čl. 8 st. 2 tač. b: 'Nakon imenovanja svojih članova, Upravno vijeće između svojih članova bira Guvernera na period od šest godina; za vrijeme trajanja svog mandata Guverner neće biti zamijenjen,
  osim ako je njegovo uklanjanje iz Upravnog vijeća u skladu s članom 11. ovog zakona.' St. 2 speaks of the time 'Nakon prvih šest godina djelovanja Centralne banke'.
* čl. 13: 'Svako slobodno mjesto u Upravnom vijeću se popunjava imenovanjem novog člana Upravnog vijeća u skladu s članom 8. s tim da njegov mandat traje do isteka mandata člana na čije je mjesto
  došao.'
* čl. 8 st. 4: six years for every member, who may be appointed again. Čl. 11: the grounds of removal; the end of a term is none. Čl. 12: resignation.

**Modelling choices.**
* Situation: a member has been elected Governor. Times in months from the election. Conduct: how long the member's present mandate runs, and how long the person is Governor.
* **The Governor sits on the Board as a member.** Elected 'između svojih članova', one of the five of st. 2 tač. a, presiding over the Board (čl. 14 st. 1), and ended as Governor through removal *from the
  Board*. So the six years are six years of a member: the present mandate must last as long, or the person must have been appointed again when it ended. This is an inference; no article says it.
* Removal (čl. 11) and resignation (čl. 12) end both terms early: exceptions of both norms.
* One act: no *posterior*. Each norm is compared whole: čl. 8 also covers a Governor elected from the regular members, čl. 13 also replacements who are never Governor. The conditions cross.
* **Readings not taken**, which no words exclude: the office of Governor ends with the membership (`not_genuine_if_office_ends_with_membership`); čl. 13 taken for a replacement elected Governor alone
  is the special rule (`settled_if_compared_for_this_governor`). Nothing collides when the member is appointed again (`no_collision_if_reappointed`), which the Presidency may do and need not.
-/

namespace BihLaw.Findings.Bih4096

open BihLaw

structure Case where
  /-- the bank's first six years are over (čl. 8 st. 2) -/
  firstSixYearsOver : Bool
  /-- the Board has elected this member Governor -/
  electedGovernor : Bool
  /-- the member was appointed to a seat that fell vacant during a term (čl. 13) -/
  filledVacancy : Bool
  /-- months left of the predecessor's mandate on the day of the election -/
  left : Nat
  /-- removed from the Board under čl. 11 -/
  removed : Bool
  /-- resigned under čl. 12 -/
  resigned : Bool
  /-- appointed to the Board again when the present mandate ended (čl. 8 st. 4) -/
  reappointed : Bool
  deriving DecidableEq, Repr

structure Course where
  /-- months from the election to the end of the present mandate as a member -/
  mandate : Nat
  /-- months as Governor -/
  governor : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- Removal and resignation end a mandate early. -/
def earlyEnds : List (Exception Case) :=
  [{ source := src "čl. 11", holds := fun s => s.removed = true }, { source := src "čl. 12", holds := fun s => s.resigned = true }]

/-- čl. 8 st. 2 tač. b (quoted above). Conditions: after the first six years; the Board has elected the member Governor. Required: Governor for six years, as a member of the Board throughout. -/
def sixYearsGovernor : Norm Case Course :=
  { source := src "čl. 8 st. 2 tač. b"
    scope := fun s => s.firstSixYearsOver = true ∧ s.electedGovernor = true
    exceptions := earlyEnds
    deontic := .duty fun s c => c.governor = 72 ∧ (c.governor ≤ c.mandate ∨ s.reappointed = true) }

/-- čl. 13 (quoted above). Conditions: the member fills a vacancy, and the predecessor's mandate has not run out. Required: the mandate ends with the predecessor's. -/
def restOfTerm : Norm Case Course :=
  { source := src "čl. 13"
    scope := fun s => s.filledVacancy = true ∧ 0 < s.left
    exceptions := earlyEnds
    deontic := .duty fun s c => c.mandate = s.left }

theorem applies_of {n : Norm Case Course} {s : Case} (he : n.exceptions = earlyEnds) (h : n.scope s) (hr : s.removed = false)
    (hq : s.resigned = false) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [he]
  intro e hm
  simp only [earlyEnds, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl
  · simp [hr]
  · simp [hq]

/-- Every replacement with less than six years left who is elected Governor, serves the term out and is not appointed again. -/
theorem every_short_mandate (s : Case) (h1 : s.firstSixYearsOver = true) (h2 : s.electedGovernor = true) (h3 : s.filledVacancy = true)
    (h4 : 0 < s.left) (h5 : s.left < 72) (hr : s.removed = false) (hq : s.resigned = false) (ha : s.reappointed = false) :
    Collide sixYearsGovernor restOfTerm s := by
  refine ⟨applies_of rfl ⟨h1, h2⟩ hr hq, applies_of rfl ⟨h3, h4⟩ hr hq, ?_⟩
  rintro c ⟨⟨hg, hm⟩, hl⟩
  have hl' : c.mandate = s.left := hl
  rcases hm with hm | hm
  · omega
  · rw [ha] at hm; cases hm

/-- A member resigns after three years; the successor is elected Governor at once. -/
def witness : Case :=
  { firstSixYearsOver := true, electedGovernor := true, filledVacancy := true, left := 36, removed := false, resigned := false, reappointed := false }

/-- The witness in words: a member resigns after three of the six years, and the Board elects the successor Governor. Čl. 13 ends the successor's mandate after three years; čl. 8 wants six years as
Governor, with no replacement but through removal under čl. 11. The person is not removed, does not resign and is not appointed again. -/
theorem conflict : GenuineConflict sixYearsGovernor restOfTerm :=
  ⟨witness, every_short_mandate witness rfl rfl rfl (by decide) (by decide) rfl rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with filledVacancy := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with electedGovernor := false }) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Appointed again, the member is on the Board for the whole six years: both norms are kept. -/
theorem no_collision_if_reappointed (s : Case) (h : s.reappointed = true) : ¬ Collide sixYearsGovernor restOfTerm s :=
  fun hc => hc.2.2 { mandate := s.left, governor := 72 } ⟨⟨rfl, Or.inr h⟩, rfl⟩

/-- čl. 8 if the office of Governor ended with the membership it rests on. -/
def officeEndsWithMembership : Norm Case Course :=
  { sixYearsGovernor with deontic := .duty fun _ c => c.governor = min 72 c.mandate }

theorem not_genuine_if_office_ends_with_membership : ¬ GenuineConflict officeEndsWithMembership restOfTerm :=
  fun ⟨s, hc, _⟩ => hc.2.2 { mandate := s.left, governor := min 72 s.left } ⟨rfl, rfl⟩

/-- čl. 13 taken only for a replacement who is elected Governor. -/
def restOfTermGovernor : Norm Case Course :=
  { restOfTerm with scope := fun s => (s.firstSixYearsOver = true ∧ s.electedGovernor = true) ∧ s.filledVacancy = true ∧ 0 < s.left }

/-- Then čl. 13 is the narrower rule and prevails. -/
theorem settled_if_compared_for_this_governor : Settled restOfTermGovernor sixYearsGovernor :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with filledVacancy := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4096
