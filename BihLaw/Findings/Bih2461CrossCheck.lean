import BihLaw.Defeasible

/-!
# BIH-2461, second formalization (MH-2284)

Written from the claim and the articles alone. Pay of a suspended worker of the Indirect Taxation Authority: the law has the director set
its amount in the decision on suspension, taking all circumstances of the case into account (Zakon o Upravi za indirektno oporezivanje
čl. 63 st. 5, 7); the rulebook fixes it at 70% for an optional and 60% for a mandatory suspension (čl. 84 st. 2, čl. 85 st. 2).

What carries the result:

* **The law leaves the amount to each decision.** 'Odlukom se određuje … visina plaće' after 'uzimaju se u obzir sve okolnosti konkretnog
  slučaja'. It names no rate, floor or ceiling; full pay is the natural top (st. 6 speaks of 'razlike do pune plaće').
* **The rulebook leaves nothing to it.** A rate as a minimum only would still bar a lower amount (`conflict_if_minimum`).
* **The state laws on labour and on the civil service** have their own rules on this pay. The first (70%, čl. 63 st. 3; 60%, čl. 66 st. 3)
  applies only where the Authority's law does not provide otherwise (čl. 34 st. 4), and čl. 63 does. The second (full pay, čl. 58 st. 5) is in
  Chapter VIII, which does not apply to this staff (Zakon o sistemu indirektnog oporezivanja čl. 12). Comment corrected after the comparison.
* **The clause on the rulebook** (čl. 57 st. 4, 'ostala pitanja disciplinske … odgovornosti') covers what the law leaves open. Read as
  making čl. 63 st. 5 give way, it would settle the pair (`settled_if_law_gives_way`).
-/

namespace BihLaw.Findings.Bih2461CrossCheck

/-- A worker of the Authority is suspended by a decision of the director. -/
structure Situation where
  worker : Bool
  suspended : Bool
  /-- Disciplinary procedure for a serious breach is open (law čl. 63 st. 2 tač. a, rulebook čl. 84 st. 1). -/
  seriousBreachProcedure : Bool
  /-- An indictment against the worker is confirmed (law čl. 63 st. 2 tač. b, rulebook čl. 84 st. 1). -/
  indicted : Bool
  /-- The indictment is for an offence committed in performing official duty (law čl. 63 st. 3 tač. b, rulebook čl. 85 st. 1 tač. b). -/
  offenceOnDuty : Bool
  /-- In custody (law čl. 63 st. 3 tač. a, rulebook čl. 85 st. 1 tač. a). -/
  custody : Bool
  deriving Repr, DecidableEq

/-- The grounds on which suspension is mandatory, the same in both acts. -/
def Mandatory (s : Situation) : Prop := s.custody = true ∨ (s.indicted = true ∧ s.offenceOnDuty = true)

instance (s : Situation) : Decidable (Mandatory s) := inferInstanceAs (Decidable (_ ∨ _))

/-- The grounds on which it is possible. -/
def Optional (s : Situation) : Prop := s.seriousBreachProcedure = true ∨ s.indicted = true

/-- What the decision sets. -/
structure Decision where
  /-- Pay during suspension, in percent of the worker's pay of the month before it. -/
  percent : Nat
  /-- All circumstances of the case were taken into account. -/
  circumstancesWeighed : Bool
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 89/05", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

/-- Čl. 63 st. 5: "Prilikom donošenja odluke o suspenziji uzimaju se u obzir sve okolnosti konkretnog slučaja. Odlukom se određuje
trajanje suspenzije i visina plaće koju zaposleni prima za vrijeme njenog trajanja." For every suspension of st. 2 and 3. -/
def setInDecision : Norm Situation Decision :=
  { source := law "čl. 63 st. 5"
    scope := fun s => s.worker = true ∧ s.suspended = true ∧ (Mandatory s ∨ Optional s)
    deontic := .permission fun _ d => d.circumstancesWeighed = true ∧ d.percent ≤ 100 }

/-- The rulebook's rate. A mandatory ground takes the case out of the optional suspension. -/
def rate (s : Situation) : Nat := if Mandatory s then 60 else 70

/-- Čl. 84 st. 2: "Za vrijeme trajanja fakultativne suspenzije zaposleni ima pravo na 70% plate koju je ostvario u mjesecu koji je
prethodio suspenziji." Čl. 85 st. 2: "Za vrijeme trajanja obavezne suspenzije, zaposleni ima pravo na 60% plate …" -/
def fixedRate : Norm Situation Decision :=
  { source := rulebook "čl. 84 st. 2; čl. 85 st. 2"
    scope := fun s => s.worker = true ∧ s.suspended = true ∧ (Mandatory s ∨ Optional s)
    deontic := .duty fun s d => d.percent = rate s }

/-- Suspended because a disciplinary procedure for a serious breach is open; nothing else. -/
def witness : Situation :=
  { worker := true, suspended := true, seriousBreachProcedure := true, indicted := false, offenceOnDuty := false, custody := false }

/-- Suspended because in custody. -/
def custodyWitness : Situation := { witness with seriousBreachProcedure := false, custody := true }

theorem unsettled : ¬ Settled setInDecision fixedRate ∧ ¬ Settled fixedRate setInDecision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The optional suspension (čl. 84 st. 2): the director may set 80%, having weighed the case; the rulebook wants 70%. -/
theorem conflict_optional : GenuineConflictAt setInDecision fixedRate witness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩,
    ⟨80, true⟩, ⟨rfl, by decide⟩, fun h => absurd (show 80 = rate witness from h) (by decide)⟩, unsettled⟩

/-- The mandatory suspension (čl. 85 st. 2): 80% again, against 60%. -/
theorem conflict_mandatory : GenuineConflictAt setInDecision fixedRate custodyWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩,
    ⟨80, true⟩, ⟨rfl, by decide⟩, fun h => absurd (show 80 = rate custodyWitness from h) (by decide)⟩, unsettled⟩

/-- **BIH-2461.** A worker is suspended during a disciplinary procedure for a serious breach. The law lets the decision set 80% of the pay
on the circumstances of the case, the rulebook allows 70% only. Both articles speak of every such suspension. -/
theorem conflict : GenuineConflict setInDecision fixedRate := ⟨witness, conflict_optional⟩

/-- Control: 'ima pravo na' read as a minimum. The law still lets the decision go lower. -/
def minimumRate : Norm Situation Decision := { fixedRate with deontic := .duty fun s d => rate s ≤ d.percent }

theorem conflict_if_minimum : GenuineConflict setInDecision minimumRate :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩,
    ⟨50, true⟩, ⟨rfl, by decide⟩, fun h => absurd (show rate witness ≤ 50 from h) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 57 st. 4 read as making čl. 63 st. 5 give way to the rulebook. -/
def givesWay : Norm Situation Decision := { setInDecision with yields := fun src => src.act = fixedRate.source.act }

theorem settled_if_law_gives_way : Settled fixedRate givesWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2461CrossCheck
