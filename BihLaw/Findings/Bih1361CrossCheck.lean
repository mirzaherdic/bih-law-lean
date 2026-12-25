import BihLaw.Defeasible

/-!
# BIH-1361, cross-check (MH-1320)

Second formalization, written without reading `BihLaw.Findings.Bih1361` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1320 and the texts in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/` (the cantonal law, TK) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 90 st. 3 (of 7/24, in force 17. 5. 2024): "Влада Кантона ће именовати Жалбено вијеће за намјештенике које
ће одлучивати у другом степену о правима, дужностима и одговорностима намјештеника из радног односа и у вези с радним односом." St. 4:
until it is appointed, the Appeals Board acts under st. 2. Čl. 108: proceedings begun before 7/24 end under it. Čl. 74 st. 5 and
čl. 79 st. 1 send the appeals over admission after an internal or a public advertisement to the Appeals Board.

**The federal law.** Čl. 15 st. 2: the head decides on employees' rights, duties and responsibilities by a decision. Čl. 16 st. 1: against it the employee
appeals within 15 days "Odboru državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije
određeno". That Board is founded and appointed by the Government of the Federation (Zakon o državnoj službi čl. 65 st. 1 and 4). Set
otherwise: disciplinary decisions (čl. 59 st. 1, 62) and suspension (čl. 68 st. 2) go to the second-instance disciplinary commission
that the cantonal government appoints. Čl. 26 and čl. 71 st. 3 (admission, end of employment) name the Appeals Board again.

**Condition.** The two collide only once the cantonal Government has appointed the Council. Until then both laws send the appeal to the
Board (`no_conflict_before_appointment`).

**Priority.** Two legal orders. The federal law keeps no room for cantonal law here (its čl. 79 orders the cantons to repeal their
laws on the employment of employees), and the cantonal law does not give way to it (its čl. 109 st. 2 sets it aside), so no
reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1361CrossCheck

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

/-- What the appealed decision is about. -/
inductive Matter where
  /-- a right, duty or responsibility from employment (post, leave, appraisal, end of employment, …) -/
  | employmentRight
  /-- admission after an internal or a public advertisement -/
  | admission
  /-- a disciplinary decision -/
  | disciplinary
  /-- preventive suspension -/
  | suspension
  deriving DecidableEq, Repr

/-- An appeal against a first-instance decision. -/
structure Situation where
  level : Level
  inCanton : Bool
  /-- the appellant is an employee (namještenik) -/
  employee : Bool
  matter : Matter
  /-- the cantonal Government has appointed the Appeals Council for employees -/
  councilAppointed : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- The conduct: the body that decides the appeal. -/
inductive Decider where
  /-- the Appeals Board of čl. 65 of the federal Zakon o državnoj službi -/
  | federalBoard
  /-- the Appeals Council for employees of the canton -/
  | cantonalCouncil
  /-- the second-instance disciplinary commission -/
  | disciplinaryCommission
  deriving DecidableEq, Repr

/-- TK čl. 90 st. 3 and 4: once appointed, the Council decides at second instance; čl. 74 st. 5 and čl. 79 st. 1 keep the
appeals over admission with the Board. -/
def councilDecides : Norm Situation Decider where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 90 st. 3" }
  enacted := 20240517
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employee = true ∧ s.councilAppointed = true ∧ 20240517 ≤ s.day
  exceptions :=
    [{ source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 74 st. 5, čl. 79 st. 1" }
       holds := fun s => s.matter = .admission }]
  deontic := .duty fun _ c => c = .cantonalCouncil

/-- FBiH čl. 16 st. 1: the Appeals Board decides, unless this law sets otherwise (čl. 59 st. 1, 62 and čl. 68 st. 2). -/
def boardDecides : Norm Situation Decider where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 16 st. 1" }
  enacted := 20050816
  scope s := s.employee = true ∧ 20050816 ≤ s.day
  exceptions :=
    [{ source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 59 st. 1, čl. 62 st. 2" }
       holds := fun s => s.matter = .disciplinary },
     { source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 68 st. 2" }
       holds := fun s => s.matter = .suspension }]
  deontic := .duty fun _ c => c = .federalBoard

/-- Every appeal of a local body's employee on an employment right, once the Council is appointed, is a case. -/
theorem conflict_at (s : Situation) (h : councilDecides.scope s) (hm : s.matter = .employmentRight) :
    GenuineConflictAt councilDecides boardDecides s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨⟨h.2.2.1, Nat.le_trans (by decide) h.2.2.2.2⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [councilDecides, List.mem_singleton] at he
    subst he
    simp [hm]
  · intro e he
    simp only [boardDecides, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [hm]
  · intro c hc
    exact Decider.noConfusion (hc.1.symm.trans hc.2)

/-- The Council being appointed, an employee of a cantonal ministry appeals in 2025 against the decision on annual leave: the
cantonal law sends the appeal to the Council, the federal law to the Appeals Board. -/
theorem conflict : GenuineConflict councilDecides boardDecides :=
  ⟨⟨.cantonal, true, true, .employmentRight, true, 20250115⟩,
    conflict_at _ ⟨trivial, rfl, rfl, rfl, by decide⟩ rfl⟩

/-- Control: before the Council is appointed the two norms do not collide (čl. 90 st. 4). -/
theorem no_conflict_before_appointment (s : Situation) (h : s.councilAppointed = false) :
    ¬ GenuineConflictAt councilDecides boardDecides s := by
  intro hg
  have := hg.1.1.1.2.2.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1361CrossCheck
