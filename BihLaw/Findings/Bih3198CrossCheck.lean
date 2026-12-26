import BihLaw.Patterns.Numeric

/-!
# BIH-3198, blind cross-check (MH-2401)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o postupku indirektnog oporezivanja čl. 115 st. 1: 'Prekršaj indirektnih poreza je cjelokupno ili djelimično nepoštovanje obaveze plaćanja obaveza po osnovu
  indirektnih poreza u zakonu utvrđenim rokovima …, osim ako plaćanje nije prilagođeno stanju kao što je propisano u članu 104. stav (3)'. St. 2: 'Osnovica za sankcije
  indirektnih poreza je neplaćeni iznos.' St. 3: 'b) teži prekršaj - za neplaćene iznose veće od 1.000 KM, c) teški prekršaj bez obzira na visinu neplaćenog iznosa je
  ako' there is concealment, false means or documents, or an irregularity in the books above 10 %. St. 4: 'b) za teži prekršaj - iznos od 100% do 150% od neplaćenog
  iznosa i c) za teški prekršaj - iznos od 150% do 200% od neplaćenog iznosa.' No upper sum. Čl. 116 st. 4 and 117 st. 4 have the same rates, čl. 119 st. 5 those of
  point c, each on its own base.
* Čl. 104 st. 2 (acts that are no misdemeanour) and st. 3 (voluntary correction). Čl. 112: the sanction is halved for whoever declares everything, does not appeal and
  pays the tax established in time; `conflict_reduced` shows that half of the fine can be above the limit too.
* Zakon o prekršajima čl. 19 st. 6: 'Za prekršaj iz oblasti poreza i carina, novčane kazne mogu se propisati u višestrukom iznosu poreske ili carinske obaveze koja je
  trebalo da bude plaćena, ili kao procenat ili višestruki iznos vrijednosti robe koja je predmet prekršaja, ali ne u iznosu većem od 200.000,00 KM.' A fine of 100 to
  200 % of the tax not paid is read as a multiple of the tax that should have been paid. Without that reading st. 3 and 5 apply, whose limits are no higher
  (`conflict_under_st3`).

The limits are worded for whoever lays a fine down ('može se propisati'). They are read as limits of the fine imposed too: čl. 8 st. 2 counts
Poglavlje II, where čl. 19 stands, among the substantive rules the court applies, and no law binds later laws, so otherwise čl. 19 would limit no law. This is an
inference; `no_conflict_if_legislator_only` is the other reading.

Priority: both are laws of BiH. The procedure law is earlier (89/05, in force 31. 12. 2005) and its norm the narrower; the misdemeanour law is later (41/07, 12. 6. 2007) and
general, without a clause on contrary laws. *Specialis* and *posterior* point opposite ways.
Čl. 2 st. 2 of the procedure law ('U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona') is taken at
full strength, also against this later law, as `overrides`: the later date still points the other way, so nothing is settled with it or without it.
-/

namespace BihLaw.Findings.Bih3198CrossCheck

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
  /-- an indirect tax owed was not paid, wholly or in part, in the time laid down (čl. 115 st. 1) -/
  notPaid : Bool
  /-- 'neplaćeni iznos', in whole KM -/
  unpaid : Nat
  /-- 'prikrivanje' (čl. 109 st. 3) -/
  concealment : Bool
  /-- 'lažna sredstva' (čl. 109 st. 4), false or forged invoices or other documents -/
  falseMeans : Bool
  /-- an irregularity in the books above 10 % of the base -/
  irregularBooks : Bool
  /-- voluntary correction (čl. 104 st. 3) -/
  voluntary : Bool
  /-- a ground of čl. 104 st. 2 -/
  noOffence : Bool
  /-- the conditions of čl. 112 for half of the sanction -/
  reduced : Bool
  deriving DecidableEq, Repr

def procedureLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- Misdemeanour law, čl. 19, a law of BiH like the other act. -/
def misdemeanourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- One of the three circumstances of čl. 115 st. 3 tač. c. -/
def Gravest (s : Case) : Prop := s.concealment = true ∨ s.falseMeans = true ∨ s.irregularBooks = true

/-- The misdemeanour of st. 1, fined by the unpaid tax (st. 2). -/
def NotPaid (s : Case) : Prop :=
  s.notPaid = true ∧ s.step = .imposing ∧ s.byLaw = true ∧ s.taxField = true ∧ s.measure = .tax

/-- `p` percent of the unpaid amount, or half of it under čl. 112. One percent of 1 KM is 1 fening. -/
def share (s : Case) (p : Nat) : Qty .fening := ⟨if s.reduced then p * s.unpaid / 2 else p * s.unpaid⟩

/-- Čl. 115 st. 1: 'osim ako plaćanje nije prilagođeno stanju kao što je propisano u članu 104. stav (3)'. -/
def corrected : Exception Case :=
  { source := procedureLaw "čl. 104 st. 3", holds := fun s => s.voluntary = true }

/-- Čl. 104 st. 2: 'Radnje ili propusti određeni zakonom kao prekršaji neće se smatrati takvima ako: …'. -/
def notAnOffence : Exception Case :=
  { source := procedureLaw "čl. 104 st. 2", holds := fun s => s.noOffence = true }

/-- Procedure law čl. 103 st. 3: 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju.' -/
def graver : Exception Case :=
  { source := procedureLaw "čl. 103 st. 3", holds := fun s => s.graverRule = true }

/-- Čl. 115 st. 4 tač. b with st. 3 tač. b: more than 1.000 KM unpaid, none of the circumstances of point c: 100 to 150 % of it. -/
def unpaidFine : Norm Case (Qty .fening) where
  source := procedureLaw "čl. 115 st. 4 tač. b"
  enacted := 20051231
  scope s := NotPaid s ∧ 1000 < s.unpaid ∧ ¬ Gravest s
  exceptions := [corrected, notAnOffence, graver]
  overrides src := src.act = "Zakon o prekršajima"
  deontic := within (fun s => share s 100) (fun s => share s 150)

/-- Čl. 115 st. 4 tač. c: the gravest form, whatever the amount: 150 to 200 %. -/
def gravestFine : Norm Case (Qty .fening) where
  source := procedureLaw "čl. 115 st. 4 tač. c"
  enacted := 20051231
  scope s := NotPaid s ∧ Gravest s
  exceptions := [corrected, notAnOffence, graver]
  overrides src := src.act = "Zakon o prekršajima"
  deontic := within (fun s => share s 150) (fun s => share s 200)

/-- The highest fine a law may lay down for each class of offender (čl. 19 st. 3, and st. 5 for the entrepreneur). -/
def ceilingFor : Person → Qty .fening
  | .legal => km 200000
  | .responsible => km 20000
  | .entrepreneur => km 20000
  | .otherNatural => km 10000

/-- Čl. 19 st. 6: a tax fine measured by the tax or by the goods is never above 200.000 KM, whoever the offender is. -/
def ceiling : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 6"
  enacted := 20070612
  scope s := s.byLaw = true ∧ s.taxField = true ∧ (s.measure = .tax ∨ s.measure = .goods)
  deontic := atMost fun _ => km 200000

/-- The limits of st. 3 and 5, for a reader who does not see a multiple of the tax owed in this fine. -/
def ceilingByClass : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 3 i 5"
  enacted := 20070612
  scope s := s.byLaw = true
  deontic := atMost fun s => ceilingFor s.person

/-- A customs fine measured by the goods: under čl. 19 st. 6, not under čl. 115. -/
def otherOffence : Case :=
  ⟨.legal, .imposing, true, true, .goods, false, false, 0, false, false, false, false, false, false⟩

/-- A range whose floor is above a ceiling. -/
theorem clash_within_atMost {lo hi m : Case → Qty .fening} {s : Case} (h : (m s).val < (lo s).val) :
    Deontic.Clash (within lo hi) (atMost m) s := by
  intro c ⟨h₁, h₂⟩
  have h₁' : (lo s).val ≤ c.val := h₁.1
  have h₂' : c.val ≤ (m s).val := h₂
  omega

/-- A later limit for a wider class of fines never settles čl. 115, nor čl. 115 the limit. -/
theorem unsettled_of {a b : Norm Case (Qty .fening)} (hs : ∀ s, a.scope s → NotPaid s) (hb : ∀ s, NotPaid s → b.scope s)
    (ho : b.scope otherOffence) (hj : SameOrder a b) (hr : SameRank a b) (hact : b.source.act ≠ a.source.act)
    (h₀ : 0 < a.enacted) (hd : a.enacted < b.enacted) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_specialis_posterior
    ⟨hj, hr, fun s h => hb s (hs s h), otherOffence, ho, fun h => absurd (hs _ h).1 (by decide)⟩
    ⟨Eq.symm hj, Eq.symm hr, hact, h₀, hd⟩

theorem in_ceiling (s : Case) (h : NotPaid s) : ceiling.scope s := ⟨h.2.2.1, h.2.2.2.1, Or.inl h.2.2.2.2⟩

/-- Every case of point b whose lowest fine is above 200.000 KM. -/
theorem conflict_each {s : Case} (ha : unpaidFine.applies s) (h : (km 200000).val < (share s 100).val) :
    GenuineConflictAt unpaidFine ceiling s := by
  refine ⟨⟨ha, Norm.applies_of_no_exceptions rfl (in_ceiling s ha.1.1), ?_⟩,
    unsettled_of (fun _ h => h.1) in_ceiling ⟨rfl, rfl, Or.inr rfl⟩ rfl rfl
      (by simp [ceiling, unpaidFine, misdemeanourLaw, procedureLaw]) (by decide) (by decide)⟩
  intro c ⟨h₁, h₂⟩
  have h₁' : (share s 100).val ≤ c.val := h₁.1
  have h₂' : c.val ≤ (km 200000).val := h₂
  omega

/-- A company did not pay 500.000 KM of VAT in time. It declared the tax: no concealment, no false documents, books in order. It did not correct the state itself,
and it appealed, so čl. 112 does not halve the fine. No graver rule covers the act: the VAT law čl. 67 st. 1 tač. 2 and 3 have 50 %. -/
def witness : Case :=
  ⟨.legal, .imposing, true, true, .tax, false, true, 500000, false, false, false, false, false, false⟩

theorem applies_of {s : Case} (hs : unpaidFine.scope s) (h₁ : s.voluntary = false) (h₂ : s.noOffence = false) (h₃ : s.graverRule = false) :
    unpaidFine.applies s := by
  refine ⟨hs, ?_⟩
  intro e he
  simp only [unpaidFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [corrected, notAnOffence, graver, h₁, h₂, h₃]

theorem witness_applies : unpaidFine.applies witness :=
  applies_of (by simp [unpaidFine, NotPaid, Gravest, witness]) rfl rfl rfl

/-- Čl. 115 asks for at least 500.000 KM (100 % of the tax not paid), čl. 19 st. 6 allows at most 200.000 KM. Both govern the case: a tax not paid in time, more than
1.000 KM, and a tax fine measured by the tax that should have been paid. -/
theorem conflict : GenuineConflict unpaidFine ceiling :=
  ⟨witness, conflict_each witness_applies (by decide)⟩

/-- Halved under čl. 112, the least fine is 250.000 KM: still above the limit. -/
theorem conflict_reduced : GenuineConflictAt unpaidFine ceiling { witness with reduced := true } :=
  conflict_each (applies_of (by simp [unpaidFine, NotPaid, Gravest, witness]) rfl rfl rfl) (by decide)

/-- The same with concealment: 150 % is 750.000 KM. -/
theorem conflict_gravest : GenuineConflict gravestFine ceiling := by
  refine ⟨{ witness with concealment := true }, ⟨⟨by simp [gravestFine, NotPaid, Gravest, witness], ?_⟩,
    Norm.applies_of_no_exceptions rfl (in_ceiling _ (by simp [NotPaid, witness])), ?_⟩,
    unsettled_of (fun _ h => h.1) in_ceiling ⟨rfl, rfl, Or.inr rfl⟩ rfl rfl
      (by simp [ceiling, gravestFine, misdemeanourLaw, procedureLaw]) (by decide) (by decide)⟩
  · intro e he
    simp only [gravestFine, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [corrected, notAnOffence, graver, witness]
  · exact clash_within_atMost (by decide)

/-- Under st. 3 and 5 instead of st. 6 the company's limit is 200.000 KM as well. -/
theorem conflict_under_st3 : GenuineConflict unpaidFine ceilingByClass := by
  refine ⟨witness, ⟨witness_applies, Norm.applies_of_no_exceptions rfl rfl, clash_within_atMost (by decide)⟩,
    unsettled_of (fun _ h => h.1) (fun _ h => h.2.2.1) rfl rfl rfl
      (by simp [ceilingByClass, unpaidFine, misdemeanourLaw, procedureLaw]) (by decide) (by decide)⟩

/-! ## Controls -/

/-- Up to 200.000 KM unpaid, the fine of 100 % honours both. -/
theorem no_collision_small {s : Case} (h : s.unpaid ≤ 200000) : ¬ Collide unpaidFine ceiling s := by
  intro hc
  apply hc.2.2 (share s 100)
  refine ⟨⟨Nat.le_refl _, ?_⟩, ?_⟩
  · show (share s 100).val ≤ (share s 150).val
    simp only [share]
    split <;> omega
  · show (share s 100).val ≤ (km 200000).val
    simp only [share, km]
    split <;> omega

/-- The other reading of čl. 19: a limit for the legislator only. -/
def legislatorOnly : Norm Case (Qty .fening) := { ceiling with scope := fun s => ceiling.scope s ∧ s.step = .layingDown }

/-- Then the one who fines is not bound, and nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict unpaidFine legislatorOnly := by
  intro ⟨s, ⟨h, hb, _⟩, _⟩
  have h₁ : s.step = .imposing := h.1.1.2.1
  have h₂ : s.step = .layingDown := hb.1.2
  rw [h₁] at h₂
  cases h₂

end BihLaw.Findings.Bih3198CrossCheck
