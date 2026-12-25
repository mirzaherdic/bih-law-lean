import BihLaw.Defeasible

/-!
# BIH-1359, cross-check (MH-1320)

Second formalization, written without reading `BihLaw.Findings.Bih1359` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1320 and the texts in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/` (the cantonal law, TK) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 57: the head dismisses the civil servant (st. 1), who may appeal within 15 days (st. 2); "Жалба не одлаже
извршење рјешења" (st. 3, of 8/21, in force 11. 5. 2021). Čl. 85 st. 1: the provisions on civil servants on, among others,
'престанак радног односа' apply accordingly to employees, "ако овим законом за намјештенике није другачије прописано". Chapter IX
has no other rule on an appeal against the end of employment (čl. 79 st. 2 delays only the decision on admission). Čl. 31 st. 6, by which
an appeal delays, gives way where the law sets otherwise for a question. Grounds: čl. 56 st. 1 and, for probation, čl. 80 st. 4.

**The federal law.** Čl. 71 st. 1 and 2: the head decides on the end of employment for any reason of čl. 70. St. 3: appeal within 15
days. St. 4: "Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10)": age or
service, a prison sentence of over three months, a disciplinary penalty (as 103/21, published 22. 12. 2021, worded it;
before it, without exceptions).

**Reading.** 'Не одлаже' lets the head carry out the decision at once; it is read as a permission, the weaker reading. Under a
duty to carry it out the two would clash all the more.

**Priority.** Two legal orders. The federal law keeps no room for cantonal law here (its čl. 79 orders the cantons to repeal their
laws on the employment of employees), and the cantonal law does not give way to it (its čl. 109 st. 2 sets it aside), so no
reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1359CrossCheck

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

/-- The grounds of FBiH čl. 70 st. 1, tač. 1 to 12, and the end of employment for redundancy (FBiH čl. 39 st. 3 tač. 4). -/
inductive Ground where
  | agreement
  | ownNotice
  | fixedTermExpired
  | ageOrService
  | lostCitizenship
  | foreignCitizenship
  | probationFailed
  | twoNegativeAppraisals
  | prisonOverThreeMonths
  | disciplinaryPenalty
  | permanentIncapacity
  | falseDocuments
  | redundancy
  deriving DecidableEq, Repr

/-- The grounds the cantonal law has too: čl. 56 st. 1 (own notice, pension, citizenship,
redundancy, probation, two negative appraisals, disciplinary penalty, false documents, prison, expiry of the term) and
čl. 80 st. 4. It names neither an agreement nor permanent incapacity. -/
def Ground.InCantonalLaw : Ground → Prop
  | .agreement | .permanentIncapacity => False
  | _ => True

/-- A decision ending somebody's employment, under appeal. -/
structure Situation where
  level : Level
  inCanton : Bool
  /-- the person is an employee (namještenik) -/
  employee : Bool
  ground : Ground
  /-- the head of the body made the decision -/
  byHead : Bool
  /-- an appeal was made within 15 days and is not yet decided -/
  appealPending : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- The conduct: whether the decision is carried out while the appeal is pending. -/
abbrev CarriedOut := Bool

/-- TK čl. 57 st. 3 with čl. 85 st. 1: the appeal does not delay the decision, so it may be carried out. -/
def mayCarryOut : Norm Situation CarriedOut where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 57 st. 3, čl. 85 st. 1" }
  enacted := 20210511
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employee = true ∧ s.ground.InCantonalLaw ∧ s.byHead = true ∧
    s.appealPending = true ∧ 20210511 ≤ s.day
  deontic := .permission fun _ c => c = true

/-- FBiH čl. 71 st. 4: the appeal delays a decision on a ground of čl. 70, except those of tač. 4, 9 and 10; the
wording of 103/21, in force on 30. 12. 2021. -/
def appealDelays : Norm Situation CarriedOut where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 71 st. 4" }
  enacted := 20211230
  scope s := s.employee = true ∧ s.ground ≠ .redundancy ∧ s.byHead = true ∧ s.appealPending = true ∧ 20211230 ≤ s.day
  exceptions :=
    [{ source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 71 st. 4, čl. 70 st. 1 tač. 4, 9, 10" }
       holds := fun s => s.ground = .ageOrService ∨ s.ground = .prisonOverThreeMonths ∨ s.ground = .disciplinaryPenalty }]
  deontic := .duty fun _ c => c = false

/-- Every appealed decision on a ground both laws have, outside the three of tač. 4, 9 and 10, is a case. -/
theorem conflict_at (s : Situation) (h : mayCarryOut.scope s) (hr : s.ground ≠ .redundancy) (h4 : s.ground ≠ .ageOrService)
    (h9 : s.ground ≠ .prisonOverThreeMonths) (h10 : s.ground ≠ .disciplinaryPenalty) (hv : 20211230 ≤ s.day) :
    GenuineConflictAt mayCarryOut appealDelays s := by
  obtain ⟨hl, hc, he, hg, hh, hp, hd⟩ := h
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hc, he, hg, hh, hp, hd⟩,
    ⟨⟨he, hr, hh, hp, hv⟩, ?_⟩, true, rfl, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e hm
  simp only [appealDelays, List.mem_singleton] at hm
  subst hm
  simp [h4, h9, h10]

/-- In 2025 a cantonal ministry ends the employment of an employee with two negative appraisals in a row; the employee has
appealed. The cantonal law lets the decision be carried out at once, the federal law makes it wait. -/
theorem conflict : GenuineConflict mayCarryOut appealDelays :=
  ⟨⟨.cantonal, true, true, .twoNegativeAppraisals, true, true, 20250115⟩,
    conflict_at _ ⟨trivial, rfl, rfl, trivial, rfl, rfl, by decide⟩ (by decide) (by decide) (by decide) (by decide) (by decide)⟩

/-- Control: for a disciplinary penalty the federal law lets the decision be carried out too, and nothing collides. -/
theorem no_conflict_disciplinary (s : Situation) (h : s.ground = .disciplinaryPenalty) :
    ¬ GenuineConflictAt mayCarryOut appealDelays s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, Or.inr (Or.inr h)⟩)

end BihLaw.Findings.Bih1359CrossCheck
