import BihLaw.Patterns.Numeric

/-!
# BIH-3197, blind cross-check (MH-2401)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o postupku indirektnog oporezivanja čl. 121 st. 1: 'Teški prekršaj indirektnih poreza je otpor, opstrukcija ili neopravdani izgovor ili odbijanje
  poštovanja radnji UIO.' St. 2 and 3 say which acts of the 'obveznik indirektnih poreza' count. St. 4: 'Kazna za prekršaj iz stava (1) ovog člana iznosi 2% od
  prethodnog godišnjeg prometa prekršioca s minimumom od 10.000 KM i maksimumom od 500.000 KM.' One sum, not a range.
* Čl. 18 st. 1: 'Obveznici su fizička i pravna lica i drugi subjekti koji nemaju svojstvo pravnog lica'; čl. 106 st. 1 makes them the persons responsible.
* Čl. 104 st. 2 lists acts that are no misdemeanour (force majeure, a written criterion of the Authority, …); st. 3 frees whoever corrects the state of the tax. The
  reduction of čl. 112 is closed to an offender who hindered the check (point a).
* Zakon o prekršajima čl. 19 st. 3: 'Zakonom se može propisati fizičkom licu novčana kazna u najvećem iznosu od 10.000,00 KM, odgovornom licu u pravnom licu …
  20.000,00 KM, a pravnom licu … 200.000,00 KM.' St. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati
  novčana kazna u najvećem iznosu od 20.000,00 KM'. St. 6 lets tax fines be a multiple of the tax, or a percentage or multiple of the value of the goods, up to
  200.000 KM. A percentage of turnover is neither, so st. 5 governs; `conflict_under_st6` shows the witness collides under st. 6 as well.

The limits are worded for whoever lays a fine down ('može se propisati'). They are read as limits of the fine imposed too: čl. 8 st. 2 counts
Poglavlje II, where čl. 19 stands, among the substantive rules the court applies, and no law binds later laws, so otherwise čl. 19 would limit no law. This is an
inference; `no_conflict_if_legislator_only` is the other reading.

Priority: both are laws of BiH. The procedure law is earlier (89/05, in force 31. 12. 2005) and its norm the narrower; the misdemeanour law is later (41/07, 12. 6. 2007) and
general, without a clause on contrary laws. *Specialis* and *posterior* point opposite ways.
Čl. 2 st. 2 of the procedure law ('U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona') is taken at
full strength, also against this later law, as `overrides`: the later date still points the other way, so nothing is settled with it or without it.
St. 3 and 5 are one scale that gives each class of offender its limit, so the scale is compared whole with čl. 121, which also reaches every class of taxpayer. `settled_if_st5_alone` shows what st. 5 cut off from the scale would give.
-/

namespace BihLaw.Findings.Bih3197CrossCheck

open BihLaw BihLaw.Patterns

/-- The offender, in the classes of čl. 19 of the misdemeanour law. -/
inductive Person where
  /-- 'pravno lice', with the subjects made equal to it (čl. 15a st. 3) -/
  | legal
  /-- 'odgovorno lice u pravnom licu' -/
  | responsible
  /-- 'pojedinac obavljajući samostalnu poslovnu djelatnost' (čl. 19 st. 5) -/
  | entrepreneur
  | otherNatural
  deriving DecidableEq, Repr

/-- What the fine is measured by. -/
inductive Measure where
  /-- a multiple or percentage of the tax (čl. 19 st. 6) -/
  | tax
  /-- a percentage or multiple of the value of the goods (čl. 19 st. 6) -/
  | goods
  /-- a percentage of the offender's turnover -/
  | turnover
  /-- a sum in KM, fixed or a range (čl. 19 st. 1) -/
  | sum
  deriving DecidableEq, Repr

/-- Who is at work: the legislator laying a fine down, or the court or body that fines one offender. -/
inductive Step where
  | layingDown
  | imposing
  deriving DecidableEq, Repr

/-- One misdemeanour and its fine. -/
structure Case where
  person : Person
  step : Step
  /-- a misdemeanour whose fine a law of BiH lays down (misdemeanour law čl. 4, čl. 19 st. 3 and 5: 'Zakonom') -/
  byLaw : Bool
  /-- 'prekršaj iz oblasti poreza i carina' (čl. 19 st. 6) -/
  taxField : Bool
  measure : Measure
  /-- another rule on indirect taxes with a greater sanction covers the same act (procedure law čl. 103 st. 3) -/
  graverRule : Bool
  /-- 'obveznik' of čl. 18, responsible under čl. 106 st. 1 -/
  obveznik : Bool
  /-- resistance, obstruction, an unjustified excuse or refusal towards an act of the Authority (čl. 121 st. 1 to 3) -/
  obstructs : Bool
  /-- a ground of čl. 104 st. 2 or 3 -/
  excused : Bool
  /-- 'prethodni godišnji promet prekršioca', in whole KM -/
  turnover : Nat
  deriving DecidableEq, Repr

def procedureLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- Misdemeanour law, čl. 19, a law of BiH like the other act. -/
def misdemeanourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- 2 % of the turnover, at least 10.000 and at most 500.000 KM: 2 % of 1 KM is 2 fening. -/
def fine (s : Case) : Qty .fening := ⟨max (km 10000).val (min (km 500000).val (2 * s.turnover))⟩

/-- Čl. 104 st. 2 ('neće se smatrati takvima ako …') and st. 3 ('neće biti odgovorna'). -/
def excuse : Exception Case :=
  { source := procedureLaw "čl. 104 st. 2 i 3", holds := fun s => s.excused = true }

/-- Procedure law čl. 103 st. 3: 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju.' -/
def graver : Exception Case :=
  { source := procedureLaw "čl. 103 st. 3", holds := fun s => s.graverRule = true }

/-- Čl. 121 st. 4 with st. 1 to 3 and čl. 18: a taxpayer who obstructs the Authority is fined 2 % of the previous year's turnover. That the fine is laid down by a law,
in the field of taxes and by turnover is what čl. 121 itself does. -/
def obstructionFine : Norm Case (Qty .fening) where
  source := procedureLaw "čl. 121 st. 4"
  enacted := 20051231
  scope s := s.obveznik = true ∧ s.obstructs = true ∧ s.step = .imposing ∧ s.byLaw = true ∧ s.taxField = true ∧ s.measure = .turnover
  exceptions := [excuse, graver]
  overrides src := src.act = "Zakon o prekršajima"
  deontic := exactly fine

/-- The highest fine a law may lay down for each class of offender (čl. 19 st. 3, and st. 5 for the entrepreneur). -/
def ceilingFor : Person → Qty .fening
  | .legal => km 200000
  | .responsible => km 20000
  | .entrepreneur => km 20000
  | .otherNatural => km 10000

/-- Čl. 19 st. 6 has the limit of its own for fines measured by the tax or the goods. -/
def taxMeasured : Exception Case :=
  { source := misdemeanourLaw "čl. 19 st. 6", holds := fun s => s.taxField = true ∧ (s.measure = .tax ∨ s.measure = .goods) }

/-- Čl. 19 st. 3 and 5: no fine laid down by a law is above the limit of the offender's class. -/
def ceiling : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 5"
  enacted := 20070612
  scope s := s.byLaw = true
  exceptions := [taxMeasured]
  deontic := atMost fun s => ceilingFor s.person

/-- Čl. 19 st. 6 read as the limit of every fine for a tax misdemeanour. -/
def ceilingSt6 : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 6"
  enacted := 20070612
  scope s := s.byLaw = true ∧ s.taxField = true
  deontic := atMost fun _ => km 200000

/-- A misdemeanour outside taxes, under neither rule of čl. 121. -/
def otherOffence : Case := ⟨.entrepreneur, .imposing, true, false, .sum, false, false, false, false, 0⟩

/-- A tax misdemeanour other than obstruction. -/
def otherTaxOffence : Case := { otherOffence with taxField := true }

theorem unsettled : ¬ Settled obstructionFine ceiling ∧ ¬ Settled ceiling obstructionFine :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2.2.2.1, otherOffence, rfl, fun h => absurd h.1 (by decide)⟩
    ⟨rfl, rfl, by simp [ceiling, obstructionFine, misdemeanourLaw, procedureLaw], by decide, by decide⟩

/-- Every obstruction whose fine is above the limit of the offender's class. -/
theorem conflict_each {s : Case} (ha : obstructionFine.applies s) (h : (ceilingFor s.person).val < (fine s).val) :
    GenuineConflictAt obstructionFine ceiling s := by
  refine ⟨⟨ha, ⟨ha.1.2.2.2.1, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [ceiling, List.mem_singleton] at he
    subst he
    simp [taxMeasured, ha.1.2.2.2.2.2]
  · intro c ⟨h₁, h₂⟩
    have h₂' : c.val ≤ (ceilingFor s.person).val := h₂
    have h₁' : c = fine s := h₁
    subst h₁'
    omega

/-- A sole trader refuses the Authority's officers entry and the books. The turnover last year was 15.000.000 KM. -/
def witness : Case := ⟨.entrepreneur, .imposing, true, true, .turnover, false, true, true, false, 15000000⟩

theorem witness_applies : obstructionFine.applies witness := by
  refine ⟨by simp [obstructionFine, witness], ?_⟩
  intro e he
  simp only [obstructionFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [excuse, graver, witness]

/-- Čl. 121 fixes 300.000 KM (2 % of 15.000.000), čl. 19 st. 5 allows at most 20.000 KM. Both norms govern the case: the offender is a
taxpayer who obstructs, and čl. 121 is a law of BiH that lays a fine down for an individual who carries on an independent business. -/
theorem conflict : GenuineConflict obstructionFine ceiling :=
  ⟨witness, conflict_each witness_applies (by decide)⟩

/-- The same fine is above the 200.000 KM of st. 6, should that paragraph limit every tax fine. -/
theorem conflict_under_st6 : GenuineConflict obstructionFine ceilingSt6 := by
  refine ⟨witness, ⟨witness_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => ⟨h.2.2.2.1, h.2.2.2.2.1⟩, otherTaxOffence, ⟨rfl, rfl⟩, fun h => absurd h.1 (by decide)⟩
    ⟨rfl, rfl, by simp [ceilingSt6, obstructionFine, misdemeanourLaw, procedureLaw], by decide, by decide⟩⟩
  intro c ⟨h₁, h₂⟩
  have h₂' : c.val ≤ (km 200000).val := h₂
  have h₁' : c = fine witness := h₁
  subst h₁'
  exact absurd h₂' (by decide)

/-! ## Controls -/

/-- Nothing collides while the fine stays within the limit (a turnover up to 1.000.000 KM). -/
theorem no_collision_within_limit {s : Case} (h : (fine s).val ≤ (ceilingFor s.person).val) : ¬ Collide obstructionFine ceiling s :=
  fun hc => hc.2.2 (fine s) ⟨rfl, h⟩

/-- The other reading of čl. 19: a limit for the legislator only. -/
def legislatorOnly : Norm Case (Qty .fening) := { ceiling with scope := fun s => ceiling.scope s ∧ s.step = .layingDown }

/-- Then the one who fines is not bound, and nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict obstructionFine legislatorOnly := by
  intro ⟨s, ⟨h, hb, _⟩, _⟩
  have h₁ : s.step = .imposing := h.1.2.2.1
  have h₂ : s.step = .layingDown := hb.1.2
  rw [h₁] at h₂
  cases h₂

/-- St. 5 taken alone, as a rule on entrepreneurs only: its conditions then cross with those of čl. 121, which reaches every taxpayer. -/
def st5Alone : Norm Case (Qty .fening) := { ceiling with scope := fun s => s.byLaw = true ∧ s.person = .entrepreneur }

/-- The reading not taken: compared so, čl. 121 is not the narrower norm, only the later date and the clause of čl. 2 st. 2 are left, and without that clause the later
law would prevail. The scale of čl. 19 gives every offender a limit, and among entrepreneurs čl. 121 is the narrower norm, so this division is an artefact of the paragraphs. -/
theorem settled_if_st5_alone : Settled st5Alone { obstructionFine with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [st5Alone, ceiling, obstructionFine, misdemeanourLaw, procedureLaw], by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { witness with person := .legal } (by simp [obstructionFine, witness])).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
                · exact absurd h (by decide)
                · cases h
                · exact h
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih3197CrossCheck
