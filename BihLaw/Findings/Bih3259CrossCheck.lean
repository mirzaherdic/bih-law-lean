import BihLaw.Defeasible

/-!
# BIH-3259, cross-check (MH-2408)

The pay of a judge in Kanton 10 after a disciplinary measure: never reduced during service (Ustav Hercegbosanske županije čl. 52
st. 3), or open to reduction as a consequence of disciplinary proceedings (Ustav Federacije BiH čl. V.11 tač. 3, VI.7 tač. 4, with
the measure of čl. 58 st. 1 tač. c of the state law on the High Judicial and Prosecutorial Council).

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3259CrossCheck

/-- Ustav Hercegbosanske županije: consolidated text of 3/96 with Amendments I to X and the judgment U-11/97 applied; none of
them touches the articles used here. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (U-11/97)"
    article := article }

/-- Ustav Federacije BiH with Amendments I to CIX. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "10" ∧ src.rank = .constitution

/-- 'kantonalni sud' (in the canton's words 'Županijski sud') or 'općinski sud'. -/
inductive Court where
  | cantonal
  | municipal
  deriving DecidableEq

/-- The measure of čl. 58 st. 1 tač. c, 'smanjenje plaće ili naknade za iznos do 50 posto, na period do jedne godine'. -/
structure PayMeasure where
  percent : Nat
  months : Nat

/-- The measure keeps to the bounds of čl. 58 st. 1 tač. c. -/
def PayMeasure.lawful (m : PayMeasure) : Prop :=
  0 < m.percent ∧ m.percent ≤ 50 ∧ 0 < m.months ∧ m.months ≤ 12

/-- The pay of one month of a judge of a cantonal or municipal court in the Federation. -/
structure PayMonth where
  kanton10 : Bool
  court : Court
  /-- The judge is in office ('za vrijeme vršenja sudijske funkcije', 'tijekom njihovih službi'). -/
  inService : Bool
  /-- The measure the Council imposed in disciplinary proceedings that are final, if any. -/
  measure : Option PayMeasure
  /-- Months of the measure already served. -/
  monthsServed : Nat

/-- A lawful measure is running in this month. -/
def measureRuns (p : PayMonth) (m : PayMeasure) : Prop :=
  p.measure = some m ∧ m.lawful ∧ p.monthsServed < m.months

/-- The conduct: by how many per cent the judge's pay is reduced this month. -/
abbrev Reduction := Nat

/-- Čl. 52 st. 3: 'Njihova primanja i ostale naknade neće biti umanjivane tijekom njihovih službi na Županijskom i općinskom sudu.'
'Njihova' are the judges of st. 1, of both courts. No exception stands in the article or elsewhere in the act. -/
def cantonRule : Norm PayMonth Reduction :=
  { source := cantonSource "čl. 52 st. 3"
    scope := fun p => p.kanton10 = true ∧ p.inService = true
    deontic := .duty fun _ c => c = 0 }

/-- Čl. V.11 tač. 3: 'Plaća i druge naknade sudiji ne mogu biti umanjeni za vrijeme vršenja sudijske funkcije, osim kao posljedica
disciplinskog postupka u skladu sa zakonom'; čl. VI.7 tač. 4 has the same sentence. The words after 'osim' allow the reduction. 'U
skladu sa zakonom' is the law on the Council, čl. 58 st. 1 tač. c: up to the reduction imposed, while it runs. -/
def federalRule : Norm PayMonth Reduction :=
  { source := federalSource "čl. V.11 tač. 3; čl. VI.7 tač. 4"
    scope := fun p => p.inService = true ∧ ∃ m, measureRuns p m
    outranks := overCantonConstitution
    deontic := .permission fun p c => ∃ m, measureRuns p m ∧ c ≤ m.percent }

/-- Čl. 58 st. 1 tač. c of the law on the Council: 'Vijeće može izreći jednu ili više sljedećih disciplinskih mjera: … (c) smanjenje
plaće ili naknade za iznos do 50 posto, na period do jedne godine'; čl. 17 tač. 4 gives it the measures against the judges of all courts
of čl. 18. The state law's own permission, with the same content. -/
def stateRule : Norm PayMonth Reduction :=
  { federalRule with
    source :=
      { jurisdiction := .state, rank := .law
        act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
        article := "čl. 58 st. 1 tač. c" }
    outranks := fun _ => False }

/-- Two legal orders, and neither text gives way to the other: no reconciling rule decides. -/
theorem unsettled : ¬ Settled cantonRule federalRule ∧ ¬ Settled federalRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

theorem unsettled_state : ¬ Settled cantonRule stateRule ∧ ¬ Settled stateRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, stateRule, cantonSource]) id id

/-- In every month in which a lawful pay measure runs against a judge in Kanton 10, the federal text allows a reduction the canton's
forbids. -/
theorem collide_of {p : PayMonth} (hk : p.kanton10 = true) (hs : p.inService = true) {m : PayMeasure}
    (hm : measureRuns p m) : Collide cantonRule federalRule p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hk, hs⟩, Norm.applies_of_no_exceptions rfl ⟨hs, m, hm⟩, ?_⟩
  refine ⟨m.percent, ⟨m, hm, Nat.le_refl _⟩, ?_⟩
  intro h
  have h0 : m.percent = 0 := h
  have hpos := hm.2.1.1
  omega

/-- A judge of the court in office in Kanton 10; the Council reduced the pay by 20 per cent for six months, and the first of them
is paid. -/
def witness (court : Court) : PayMonth :=
  { kanton10 := true, court := court, inService := true, measure := some ⟨20, 6⟩, monthsServed := 0 }

theorem witness_runs (court : Court) : measureRuns (witness court) ⟨20, 6⟩ :=
  ⟨rfl, ⟨by decide, by decide, by decide, by decide⟩, by show 0 < 6; decide⟩

/-- Witness: as described at `witness`, at the cantonal court. The judge is one of čl. 52 st. 1 and in service, so čl. 52 st. 3
forbids the reduction; it is a consequence of disciplinary proceedings under the law, so čl. V.11 tač. 3 allows it. -/
theorem conflict : GenuineConflict cantonRule federalRule :=
  ⟨witness .cantonal, collide_of rfl rfl (witness_runs _), unsettled⟩

/-- The same at a municipal court (čl. VI.7 tač. 4). -/
theorem conflict_municipal : GenuineConflict cantonRule federalRule :=
  ⟨witness .municipal, collide_of rfl rfl (witness_runs _), unsettled⟩

/-- The canton's text against the state law itself. -/
theorem conflict_state_law : GenuineConflict cantonRule stateRule :=
  ⟨witness .cantonal, collide_of rfl rfl (witness_runs _), unsettled_state⟩

/-- The norm to apply is the federal one, by čl. V.4 of the FBiH Constitution; that does not cure the canton's text. -/
theorem federal_prevails {s : PayMonth} (ha : cantonRule.applies s) (hb : federalRule.applies s) :
    Prevails federalRule cantonRule s := by
  refine ⟨hb, ha, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β hp
  have hne : cantonRule.source.jurisdiction ≠ federalRule.source.jurisdiction := by
    simp [cantonRule, federalRule, cantonSource, federalSource]
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · have := h.1; simp [cantonRule, cantonSource] at this
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: without a running measure the federal text allows no reduction either (its rule before 'osim' is the canton's), and nothing
collides. -/
theorem no_collision_without_measure {p : PayMonth} (h : ∀ m, ¬ measureRuns p m) : ¬ Collide cantonRule federalRule p := by
  intro ⟨_, ⟨⟨_, m, hm⟩, _⟩, _⟩
  exact h m hm

end BihLaw.Findings.Bih3259CrossCheck
