import BihLaw.Defeasible

/-!
# BIH-1348, cross-check (MH-1320)

Second formalization, written without reading `BihLaw.Findings.Bih1348` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1320 and the texts in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/` (the cantonal law, TK) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 81 st. 1: for a longer absence of an employee (sick leave, maternity leave, suspension and the like) an
employee may be taken on for a fixed term until the absent one returns, for at most three years. St. 2: "Пријем у радни однос из
става (1) овог члана врши се без јавног огласа", and the person must meet the conditions of the post. St. 3: where the work of a
vacant post is urgent and the body has the consent needed to fill it, the head may fill the post "без јавног огласа … на одређено
вријеме најдуже до 12 мјесеци, уз обавезу да се истовремено покрене поступак јавног оглашавања". St. 1 to 3 are of 8/21 (11. 5. 2021), st. 3
also of 17/23 (11. 11. 2023).

**The federal law.** Čl. 30 st. 6: a fixed-term employment may also replace an absent employee, until the return. St. 7: "Postupak
prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog Zakona": a public
advertisement in at least three daily newspapers, open for 15 days, and the choice from the list of candidates who meet its conditions. Čl. 74 st. 1
tač. 8 fines the head for a fixed-term employment contrary to čl. 30. No provision lifts st. 7 for a replacement or for urgent work.

**Reading.** St. 7 speaks of every fixed-term employment, so of st. 1 and of st. 6. The advertisement that st. 3 of the cantonal
article has started 'истовремено' is for the lasting filling of the post, and does not precede the fixed-term employment.

**Priority.** Two legal orders. The federal law keeps no room for cantonal law here (its čl. 79 orders the cantons to repeal their
laws on the employment of employees), and the cantonal law does not give way to it (its čl. 109 st. 2 sets it aside), so no
reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1348CrossCheck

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

/-- Why somebody is taken on for a fixed term. -/
inductive Reason where
  /-- to replace an employee absent for longer -/
  | absentEmployee
  /-- urgent work of a vacant employee's post -/
  | urgentVacantPost
  | other
  deriving DecidableEq, Repr

/-- A fixed-term employment about to be made. -/
structure Situation where
  level : Level
  inCanton : Bool
  /-- the employment is as an employee (namještenik) -/
  employeePost : Bool
  reason : Reason
  /-- the person meets the prescribed conditions of the post -/
  personQualified : Bool
  /-- the body has the consent needed to fill the vacant post -/
  consentToFill : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- How the employment is made. -/
structure Hiring where
  /-- after a public advertisement and the choice from its list -/
  afterPublicAd : Bool
  /-- the public advertisement for the lasting filling starts at the same time -/
  adStartedAtOnce : Bool
  /-- the longest duration, in months (for a replacement: until the return, within it) -/
  months : Nat
  deriving DecidableEq, Repr

/-- TK čl. 81 st. 1 and 2: replacement of an absent employee, without a public advertisement, for at most three years. -/
def replaceWithoutAd : Norm Situation Hiring where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 81 st. 2" }
  enacted := 20210511
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employeePost = true ∧ s.reason = .absentEmployee ∧
    s.personQualified = true ∧ 20210511 ≤ s.day
  deontic := .permission fun _ c => c.afterPublicAd = false ∧ c.months ≤ 36

/-- TK čl. 81 st. 3: urgent work of a vacant post, without a public advertisement, for at most 12 months, the advertisement being
started at the same time. -/
def urgentWithoutAd : Norm Situation Hiring where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 81 st. 3" }
  enacted := 20231111
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employeePost = true ∧ s.reason = .urgentVacantPost ∧
    s.personQualified = true ∧ s.consentToFill = true ∧ 20231111 ≤ s.day
  deontic := .permission fun _ c => c.afterPublicAd = false ∧ c.adStartedAtOnce = true ∧ c.months ≤ 12

/-- FBiH čl. 30 st. 7: every fixed-term employment of an employee goes through the public advertisement of čl. 23 to 26. -/
def publicAdRequired : Norm Situation Hiring where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 30 st. 7" }
  enacted := 20050816
  scope s := s.employeePost = true ∧ 20050816 ≤ s.day
  deontic := .duty fun _ c => c.afterPublicAd = true

/-- Every replacement under čl. 81 st. 2 is a case. -/
theorem conflict_at (s : Situation) (h : replaceWithoutAd.scope s) :
    GenuineConflictAt replaceWithoutAd publicAdRequired s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨h.2.2.1, Nat.le_trans (by decide) h.2.2.2.2.2⟩,
    ⟨false, false, 12⟩, ⟨rfl, by decide⟩, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In 2025 a municipality in the canton takes on a qualified clerk for a colleague on maternity leave, without an advertisement:
the cantonal law allows it, the federal law requires the public advertisement. -/
theorem conflict : GenuineConflict replaceWithoutAd publicAdRequired :=
  ⟨⟨.municipal, true, true, .absentEmployee, true, false, 20250115⟩,
    conflict_at _ ⟨trivial, rfl, rfl, rfl, rfl, by decide⟩⟩

/-- The same for urgent work under čl. 81 st. 3, for six months, with the advertisement started at once. -/
theorem conflict_urgent : GenuineConflict urgentWithoutAd publicAdRequired :=
  ⟨⟨.municipal, true, true, .urgentVacantPost, true, true, 20250115⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl, rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      ⟨false, true, 6⟩, ⟨rfl, rfl, by decide⟩, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1348CrossCheck
