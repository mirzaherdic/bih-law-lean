import BihLaw.Defeasible

/-!
# BIH-2345, cross-check (MH-2167)

Second formalization, written from the claim and the articles in `corpus/` only.

Cameras in the rooms of a register office record staff and parties. The rulebook wants the recording kept 'minimalno šest mjeseci' (čl. 7 st. 1
tač. 3). The state law lets personal data be kept in a form that identifies the person 'ne duže nego što je potrebno' for the
purpose (čl. 7 st. 1 tač. e). Where a recording is no longer needed before six months are over, one law wants it kept and the
other wants it gone.

How long a recording is needed is an open term. `conflict` holds if it is determined that the recording of the witness was needed for
less than six months; it takes that as a hypothesis.
`no_conflict_after_six_months`: once six months are over nothing collides.
-/

namespace BihLaw.Findings.Bih2345CrossCheck

structure Situation where
  /-- Recorded by the cameras in the rooms where the registers are kept. -/
  registerOfficeRecording : Bool
  /-- The measure is already secured on another basis (rulebook čl. 7 st. 2). -/
  securedOtherwise : Bool
  /-- A person can be identified on the recording. -/
  showsPerson : Bool
  /-- Full months since the recording. -/
  ageMonths : Nat
  /-- Processed only for archiving in the public interest, research or statistics. -/
  archiveOrResearch : Bool
  /-- A special law restricts the principle under čl. 25. -/
  restrictedByLaw : Bool
  begunBefore : Bool
  date : Nat

structure Conduct where
  /-- The recording is still kept as recorded, so that the persons on it can be identified. -/
  kept : Bool

/-- Rulebook čl. 7 st. 1 tač. 3: 'da se videozapis čuva minimalno šest mjeseci u objektima, odnosno prostorijama same lokacije ukoliko ne postoji
centralni sistem'. The last words concern the place, not the time. St. 2: the measures 'osiguravaju se samo kada nisu osigurane po nekom
drugom osnovu'. What must be kept is the recording: tač. 2 wants staff and entrances to be seen clearly, so a
blurred copy does not do. -/
def sixMonths : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .bylaw
        act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra"
        gazette := "Službene novine Federacije BiH 68/12, 59/13"
        article := "čl. 7 st. 1 tač. 3" }
    scope := fun s => s.registerOfficeRecording = true ∧ s.securedOtherwise = false ∧ s.ageMonths < 6
    deontic := .duty fun _ c => c.kept = true }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- The recording has been kept as long as its purpose needs; longer would be 'duže nego što je potrebno'. -/
def longerThanNeeded : OpenTerm Situation :=
  { term := "duže nego što je potrebno u svrhe u koje se lični podaci obrađuju"
    source := protectionLaw "čl. 7 st. 1 tač. e"
    decidedBy := "kontrolor podataka (općina ili grad), Agencija za zaštitu ličnih podataka u BiH, sud"
    why := "How long a recording serves the protection of persons and property depends on the place and on what happened there" }

/-- State čl. 7 st. 1 tač. e): 'podaci moraju biti čuvani u formi koja omogućava identifikaciju nosioca podataka i to ne duže nego što je potrebno u
svrhe u koje se lični podaci obrađuju'. A video of a person who can be identified is personal data (čl. 4 tač. a, dd).

Exceptions: archiving, research, statistics (tač. e, second sentence); a restriction by special law (čl. 25; retention periods too are for a
law, čl. 8 st. 3, and the rulebook is none); čl. 116 st. 2. -/
def noLongerThanNeeded : Norm Situation Conduct :=
  { source := protectionLaw "čl. 7 st. 1 tač. e"
    scope := fun s => s.showsPerson = true ∧ 20251005 ≤ s.date ∧ longerThanNeeded.Holds s
    exceptions :=
      [ { source := protectionLaw "čl. 7 st. 1 tač. e (duži period)", holds := fun s => s.archiveOrResearch = true },
        { source := protectionLaw "čl. 25 st. 1", holds := fun s => s.restrictedByLaw = true },
        { source := protectionLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
    deontic := .duty fun _ c => c.kept = false }

/-- A recording of an ordinary day, two months old, from cameras installed in 2026. -/
def witness : Situation :=
  { registerOfficeRecording := true, securedOtherwise := false, showsPerson := true, ageMonths := 2, archiveOrResearch := false,
    restrictedByLaw := false, begunBefore := false, date := 20261201 }

/-- A two months old recording shows parties at the counter on a day when nothing happened, and it is determined that the
protection of the office no longer needs it. The rulebook has the municipality keep it four more months; the state law has it kept no
longer. Two legal orders, neither yields. -/
theorem conflict (h : Determined [longerThanNeeded] witness) : GenuineConflict sixMonths noLongerThanNeeded := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, by decide, h _ (List.mem_cons_self ..)⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [noLongerThanNeeded, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · intro c hc
    exact absurd (hc.1.symm.trans hc.2) (by decide)
  · exact unsettled_of_order_ne (by simp [sixMonths, noLongerThanNeeded, protectionLaw]) (fun h => h) (fun h => h)

/-- Control: after six months the rulebook asks for nothing more. -/
theorem no_conflict_after_six_months (s : Situation) (h : 6 ≤ s.ageMonths) : ¬ Collide sixMonths noLongerThanNeeded s :=
  fun hc => absurd hc.1.1.2.2 (Nat.not_lt.mpr h)

end BihLaw.Findings.Bih2345CrossCheck
