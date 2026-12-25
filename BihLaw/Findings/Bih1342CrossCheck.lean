import BihLaw.Defeasible

/-!
# BIH-1342, cross-check (MH-1320)

Second formalization, written without reading `BihLaw.Findings.Bih1342` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1320 and the texts in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/` (the cantonal law, TK) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 71 st. 4: a body may, "на основу писменог споразума са другим органом државне службе у Кантону,
независно од нивоа власти и уз сагласност намјештеника, преузети намјештеника са сличног радног мјеста, узимајући у обзир услове
прописане у ставу (2)" (the appraisals, engagement and results). Čl. 72 st. 2: a vacant post is filled "на начин за који се …
одлучи руководилац". Čl. 73 st. 1: an internal advertisement 'може' follow where čl. 71 did not fill the post; so the take-over of
čl. 71 needs none. Both paragraphs are of the law 8/21, in force 11. 5. 2021.

**The federal law.** Čl. 21 st. 1: "Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja
namještenika iz drugog organa državne službe o čemu se objavljuje interni oglas." Čl. 74 st. 1 tač. 5 fines the head who fills the
post by a take-over 'bez objavljivanja internog oglasa'. Other ways: an internal transfer first (čl. 19); a public advertisement
where the internal one fails (čl. 23); a redundant employee moved to another body (čl. 39 st. 3 tač. 2); a trainee who passed the
examination, without a public advertisement (čl. 38).

**Čl. 27** applies to employees the provisions of the Zakon o državnoj službi on the 'eksterni premještaj': that is its čl. 35a, a
move to an institution of BiH when competences pass to the State, not a take-over between two bodies in a canton. Čl. 22b of that
law (take-over by agreement, 'Sporazumno preuzimanje', inserted in 2006) is not an 'eksterni premještaj', covers civil servants, and cannot stand
beside the fine of čl. 74 st. 1 tač. 5.

**Priority.** Two legal orders. The federal law keeps no room for cantonal law here (its čl. 79 orders the cantons to repeal their
laws on the employment of employees), and the cantonal law does not give way to it (its čl. 109 st. 2 sets it aside), so no
reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1342CrossCheck

open BihLaw

/-- The body in which the person works. -/
inductive Level where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- TK čl. 2 st. 1: the bodies of the canton, its city and its municipalities. FBiH čl. 1 names the same three
levels, and the federal one. -/
def Level.Local : Level → Prop
  | .federal => False
  | _ => True

/-- A vacant employee's post to be filled. -/
structure Situation where
  level : Level
  inCanton : Bool
  /-- the vacant post is an employee's (namještenik) -/
  employeePost : Bool
  day : Nat
  /-- an employee on a similar post in another body in the canton -/
  similarPostInCanton : Bool
  /-- the two bodies have agreed in writing -/
  writtenAgreement : Bool
  /-- the employee consents -/
  consent : Bool
  /-- appraisals, engagement and results were taken into account (čl. 71 st. 2) -/
  resultsConsidered : Bool
  /-- the employee was declared redundant in the other body (FBiH čl. 39) -/
  redundant : Bool
  /-- the post goes to a trainee of the body who passed the examination (FBiH čl. 38) -/
  traineePassed : Bool
  /-- an internal advertisement was published and did not fill the post (FBiH čl. 23 st. 1) -/
  internalAdFailed : Bool
  deriving DecidableEq, Repr

/-- What the head does with the post. -/
inductive Filling where
  | leaveVacant
  | internalTransfer
  | takeOverAfterInternalAd
  | takeOverWithoutAd
  | publicAd
  deriving DecidableEq, Repr

/-- TK čl. 71 st. 4 and čl. 72 st. 2: the head may choose the take-over by agreement, without an advertisement. -/
def mayTakeOver : Norm Situation Filling where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 71 st. 4, čl. 72 st. 2" }
  enacted := 20210511
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employeePost = true ∧ 20210511 ≤ s.day ∧ s.similarPostInCanton = true ∧
    s.writtenAgreement = true ∧ s.consent = true ∧ s.resultsConsidered = true
  deontic := .permission fun _ c => c = .takeOverWithoutAd

/-- FBiH čl. 21 st. 1: the vacant post is first filled by a take-over with an internal advertisement; čl. 19 (internal transfer)
and čl. 23 (public advertisement after a failed internal one) stay open. Čl. 38 and čl. 39 st. 3 tač. 2 are exceptions. -/
def internalAdFirst : Norm Situation Filling where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 21 st. 1" }
  enacted := 20050816
  scope s := s.employeePost = true ∧ 20050816 ≤ s.day
  exceptions :=
    [{ source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 39 st. 3 tač. 2" }
       holds := fun s => s.redundant = true },
     { source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 38" }
       holds := fun s => s.traineePassed = true }]
  deontic := .duty fun s c =>
    c = .leaveVacant ∨ c = .internalTransfer ∨ c = .takeOverAfterInternalAd ∨ (c = .publicAd ∧ s.internalAdFailed = true)

/-- Every take-over the cantonal law allows, of an employee who is not redundant, is a case. -/
theorem conflict_at (s : Situation) (h : mayTakeOver.scope s) (hr : s.redundant = false) (ht : s.traineePassed = false) :
    GenuineConflictAt mayTakeOver internalAdFirst s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.2.2.1, Nat.le_trans (by decide) h.2.2.2.1⟩, ?_⟩,
    .takeOverWithoutAd, rfl, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [internalAdFirst, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [hr]
    · simp [ht]
  · rintro (h | h | h | ⟨h, _⟩) <;> cases h

/-- In 2025 a cantonal ministry in Tuzla takes over a clerk from a municipal service by written agreement and with the clerk's
consent, with no advertisement: the cantonal law allows it, the federal law requires an internal advertisement. -/
theorem conflict : GenuineConflict mayTakeOver internalAdFirst :=
  ⟨⟨.cantonal, true, true, 20250115, true, true, true, true, false, false, false⟩,
    conflict_at _ ⟨trivial, rfl, rfl, by decide, rfl, rfl, rfl, rfl⟩ rfl rfl⟩

end BihLaw.Findings.Bih1342CrossCheck
