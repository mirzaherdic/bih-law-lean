import BihLaw.Defeasible

/-!
# BIH-2365, cross-check (MH-2700)

Second formalization, written from the claim and the articles alone. The state law on the High Judicial and
Prosecutorial Council lets the First-Instance Disciplinary Commission stop the pay of a judge whom a first-instance
court found guilty of a crime (čl. 81 st. 1). The Constitution of Republika Srpska says that a judge's pay may
not be reduced while the judge holds the function, except as a consequence of disciplinary proceedings.

The readings on which the collision rests are inferences; each has its control below:
`no_collision_if_commission_order_is_disciplinary`, `no_collision_if_only_withheld`,
`no_collision_if_law_before_2006_suffices` and `settled_if_powers_clause_yields`.
-/

namespace BihLaw.Findings.Bih2365CrossCheck

/-- The court a judge sits in, as far as the two norms tell them apart. -/
inductive Court where
  /-- Vrhovni sud, a district or a basic court of Republika Srpska (VSTV law čl. 18 tač. d, e). -/
  | regular
  /-- Ustavni sud Republike Srpske: outside čl. 127, which is in the part on courts (its judges: čl. 115 to 118), and
  outside čl. 81. -/
  | constitutional
  /-- A court outside Republika Srpska's judiciary. -/
  | outside
  deriving Repr, DecidableEq

/-- A judge or prosecutor and the state of the criminal case against them. -/
structure Case where
  court : Court
  /-- 'sudija' (`true`) or 'tužilac' (`false`). -/
  isJudge : Bool
  /-- The mandate has not ended (VSTV law čl. 88). -/
  holdsOffice : Bool
  /-- Provisionally removed from duty (VSTV law čl. 76, 77). -/
  suspended : Bool
  /-- 'prvostepeni sud proglasio … krivim za krivično djelo'. -/
  guiltyAtFirstInstance : Bool
  /-- 'odluka drugostepenog suda po žalbi' has been given. -/
  appealDecided : Bool
  /-- The month's salary and allowances set by law. -/
  payDue : Nat

/-- What the pay decision rests on. -/
inductive Ground where
  /-- A measure imposed in disciplinary proceedings (VSTV law čl. 58 st. 1 tač. c, čl. 60, 67). -/
  | disciplinaryProceedings
  /-- The first-instance criminal judgment alone (VSTV law čl. 81 st. 1). -/
  | firstInstanceVerdict
  /-- A statute that itself lowers judges' pay, passed by 10 January 2006 (Ustav RS čl. 138a). -/
  | loweringStatute
  | none
  deriving Repr, DecidableEq

/-- A pay decision for the month. -/
structure PayDecision where
  paid : Nat
  ground : Ground

/-- Zakon o VSTV čl. 81 st. 1: "Ako je prvostepeni sud proglasio sudiju ili tužioca krivim za krivično djelo,
Prvostepena disciplinska komisija može narediti da se obustavi isplata plaće i drugih naknada sudiji ili tužiocu do
donošenja odluke drugostepenog suda po žalbi."

Conditions: a judge or prosecutor in office, of a court or office within the Council's competence (čl. 18: the
entities' constitutional courts only for proposals under čl. 17 tač. 3), found guilty at first instance, no decision
on the appeal yet. The article asks neither for disciplinary proceedings nor for a provisional removal. It allows an
order under which nothing is paid. -/
def mayStopPay : Norm Case PayDecision where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
      article := "čl. 81 st. 1" }
  enacted := 20040601
  scope := fun s => s.court ≠ .constitutional ∧ s.holdsOffice = true ∧
    s.guiltyAtFirstInstance = true ∧ s.appealDecided = false
  deontic := .permission fun _ c => c.paid = 0 ∧ c.ground = .firstInstanceVerdict

/-- Ustav Republike Srpske čl. 127 st. 1, last sentence: "Plata i druge naknade sudiji ne mogu biti umanjeni za vrijeme
vršenja sudijske funkcije, osim kao posljedica disciplinskog postupka u skladu sa zakonom."

Conditions: a judge (not a prosecutor) of a court of Republika Srpska (part X, 'Sudovi i javna tužilaštva'), while
holding the function. The exception is about what the reduction follows from, so it stands in the conduct. So does čl.
138a st. 1 ("plata i/ili druge naknade sudiji mogu biti umanjeni zakonom donesenim do 10. januara 2006. godine"), read
as a statute that itself lowers the pay, once (st. 2), and nothing else (st. 3). -/
def payNotReduced : Norm Case PayDecision where
  source :=
    { jurisdiction := .rs, rank := .constitution
      act := "Ustav Republike Srpske"
      gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
      article := "čl. 127 st. 1" }
  scope := fun s => s.court = .regular ∧ s.isJudge = true ∧ s.holdsOffice = true
  deontic := .duty fun s c =>
    s.payDue ≤ c.paid ∨ c.ground = .disciplinaryProceedings ∨ c.ground = .loweringStatute

/-- The same rule with 'za vrijeme vršenja sudijske funkcije' read narrowly: only while the judge actually works, not
during a provisional removal. -/
def payNotReducedWhileWorking : Norm Case PayDecision :=
  { payNotReduced with scope := fun s => payNotReduced.scope s ∧ s.suspended = false }

/-- A judge of a basic court in Republika Srpska, at work, found guilty at first instance, the appeal still pending,
with pay of 3000. -/
def witness : Case :=
  { court := .regular, isJudge := true, holdsOffice := true, suspended := false
    guiltyAtFirstInstance := true, appealDecided := false, payDue := 3000 }

/-- The order the commission may give: nothing is paid, because of the judgment. -/
def stopOrder : PayDecision := { paid := 0, ground := .firstInstanceVerdict }

/-- State and entity norms, neither with a clause that gives way to the other: no reconciling rule reaches across
legal orders. That entities must comply with decisions of the institutions of BiH (Ustav BiH čl. III st. 3 tač. b)
could at most say which norm to apply; it would be `superior`, which does not settle. -/
theorem unsettled : ¬ Settled mayStopPay payNotReduced ∧ ¬ Settled payNotReduced mayStopPay :=
  unsettled_of_order_ne (by simp [mayStopPay, payNotReduced]) (fun h => h) (fun h => h)

/-- Witness: a judge of a basic court, at work, is found guilty of a crime at first instance and has appealed. No
disciplinary proceedings have been held. Čl. 81 st. 1 of the state law lets the commission order that nothing be paid
until the appeal is decided; čl. 127 st. 1 of the Constitution forbids any reduction that does not follow from
disciplinary proceedings. The judge falls under both: the basic courts are within the Council's competence (čl. 18
tač. e), and the function lasts until the judgment is final (čl. 88 st. 1 tač. g). -/
theorem conflict : GenuineConflict mayStopPay payNotReduced :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [mayStopPay, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [payNotReduced, witness]),
      stopOrder, by simp [stopOrder], by simp [stopOrder, witness]⟩, unsettled⟩

/-- The conflict does not need the wide reading of 'za vrijeme vršenja sudijske funkcije': the judge of the witness
was not removed from duty, and čl. 81 st. 1 does not ask for a removal. -/
theorem conflict_while_working : GenuineConflict mayStopPay payNotReducedWhileWorking :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [mayStopPay, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [payNotReducedWhileWorking, payNotReduced, witness]),
      stopOrder, by simp [stopOrder], by simp [stopOrder, witness]⟩,
    unsettled_of_order_ne (by simp [mayStopPay, payNotReducedWhileWorking, payNotReduced]) (fun h => h) (fun h => h)⟩

/-! ## Controls: the other readings -/

/-- Control 1. If an order of the *disciplinary commission* were itself a 'posljedica disciplinskog postupka', nothing
would collide. Not taken: the law starts disciplinary proceedings with the disciplinary prosecutor's complaint for a
disciplinary offence (čl. 67 st. 1) and ends them with a measure of čl. 58; čl. 81 stands in another chapter and asks
only for a criminal judgment. -/
def payNotReducedWideProceedings : Norm Case PayDecision :=
  { payNotReduced with deontic := .duty fun s c =>
      s.payDue ≤ c.paid ∨ c.ground = .disciplinaryProceedings ∨ c.ground = .loweringStatute ∨
        c.ground = .firstInstanceVerdict }

theorem no_collision_if_commission_order_is_disciplinary (s : Case) :
    ¬ Collide mayStopPay payNotReducedWideProceedings s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn (Or.inr (Or.inr (Or.inr hp.2)))

/-- Control 2. If 'umanjeni' meant only a loss of the claim, and a stop only put payment off, nothing would collide:
the order would leave the claim whole. Not taken: the judge is paid nothing for those months, and čl. 81 st. 2
gives the money back only 'ako se u žalbenom postupku žalba usvoji'; otherwise it is lost, with no disciplinary
proceedings. -/
def payClaimNotReduced (withheldOnly : PayDecision → Prop) : Norm Case PayDecision :=
  { payNotReduced with deontic := .duty fun s c =>
      s.payDue ≤ c.paid ∨ c.ground = .disciplinaryProceedings ∨ c.ground = .loweringStatute ∨ withheldOnly c }

theorem no_collision_if_only_withheld (withheldOnly : PayDecision → Prop)
    (h : ∀ c, c.ground = .firstInstanceVerdict → withheldOnly c) (s : Case) :
    ¬ Collide mayStopPay (payClaimNotReduced withheldOnly) s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn (Or.inr (Or.inr (Or.inr (h c hp.2))))

/-- Control 3. Čl. 138a st. 1 allows a reduction 'zakonom donesenim do 10. januara 2006. godine', and the VSTV law is of
2004. If any order under a law of that age were covered, nothing would collide. Not taken: čl. 138a speaks of a
reduction made by the law, once only (st. 2), and forbids reading it as allowing any other, direct or indirect (st. 3);
čl. 81 lowers nobody's pay by itself and can be used in every new case. -/
def payNotReducedWideStatute (allowedByEarlyStatute : PayDecision → Prop) : Norm Case PayDecision :=
  { payNotReduced with
    deontic := .duty fun s c =>
      s.payDue ≤ c.paid ∨ c.ground = .disciplinaryProceedings ∨ allowedByEarlyStatute c }

theorem no_collision_if_law_before_2006_suffices (early : PayDecision → Prop)
    (h : ∀ c, c.ground = .firstInstanceVerdict → early c) (s : Case) :
    ¬ Collide mayStopPay (payNotReducedWideStatute early) s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn (Or.inr (Or.inr (h c hp.2)))

/-- Control 4. If čl. 121a st. 2 ("Sastav i dodatne nadležnosti Visokog sudskog i tužilačkog savjeta utvrđuju se zakonom")
made the pay rule give way to the VSTV law, čl. 81 would prevail and nothing would be wrong. Not taken: that sentence
says how the Council's powers are set, and has no words such as 'ako zakonom nije drugačije određeno'; the pay rule
names its only exception itself. -/
def payNotReducedYielding : Norm Case PayDecision :=
  { payNotReduced with yields := fun src => src.act = mayStopPay.source.act }

theorem settled_if_powers_clause_yields : Settled mayStopPay payNotReducedYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, mayStopPay, payNotReducedYielding, payNotReduced])
  | posterior => exact absurd hp.1 (by simp [SameOrder, mayStopPay, payNotReducedYielding, payNotReduced])
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- A pay cut imposed as a disciplinary measure (čl. 58 st. 1 tač. c), on the same judge. -/
def mayCutAsMeasure : Norm Case PayDecision :=
  { mayStopPay with deontic := .permission fun _ c => c.ground = .disciplinaryProceedings }

/-- Such a cut does not collide with the constitution, whatever is paid: the collision comes from the missing
disciplinary proceedings, not from the amount. -/
theorem no_collision_for_disciplinary_cut (s : Case) : ¬ Collide mayCutAsMeasure payNotReduced s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn (Or.inr (Or.inl hp))

end BihLaw.Findings.Bih2365CrossCheck
