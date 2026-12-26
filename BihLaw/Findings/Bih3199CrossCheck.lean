import BihLaw.Patterns.Numeric

/-!
# BIH-3199, blind cross-check (MH-2401)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o PDV čl. 67 st. 1: 'Svaki poreski obveznik koji činjenjem ili nečinjenjem napravi prekršaj podliježe novčanoj kazni … Poreski obveznik koji: 1. obračuna i
  naplati PDV na prijenos imovine koja čini firmu ili dio firme, u suprotnosti sa stavom 2. člana 7. ovog zakona, bit će novčano kažnjen u iznosu koji odgovara iznosu od
  50% od obračunatog iznosa'. One sum, with no ceiling. St. 4 raises it by 50 % for a repeat offender, obstruction, fraud or the use of a third person.
* Čl. 7 st. 2: the transfer of all or part of the assets 'koja tvori zaseban poslovni subjekt, sa ili bez naknade, ili kao ulog' is no supply 'ako je sticalac poreski
  obveznik ili tim sticanjem postane poreski obveznik i ako produži da obavlja istu privrednu djelatnost, pod uslovom da kupac ima mogućnost dobiti istu stopu za
  odbijanje ulaznog poreza kao prodavac'. All of this must hold, or the VAT was charged rightly.
* Čl. 12 st. 1, 6 and 7 and čl. 71 st. 13: who is a taxable person. Legal persons are included.
* Zakon o prekršajima čl. 19 st. 6: tax fines 'u višestrukom iznosu poreske … obaveze koja je trebalo da bude plaćena, ili kao procenat ili višestruki iznos vrijednosti
  robe …, ali ne u iznosu većem od 200.000,00 KM'. VAT shown without ground is owed to the Authority (VAT law čl. 55 st. 9 and 10), so half of it is measured by a tax to
  be paid. Without that reading st. 3 applies, with the same 200.000 KM for a legal person (`conflict_under_st3`).
* Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: only the rule with the greatest sanction applies to one act. Its rules above 50 % (čl. 115 to 117, 119 st. 5)
  need tax not paid, not assessed or refunded, or economic damage. In the witness the VAT charged was declared and paid to the Authority.

The limits are worded for whoever lays a fine down ('može se propisati'). They are read as limits of the fine imposed too: čl. 8 st. 2 counts
Poglavlje II, where čl. 19 stands, among the substantive rules the court applies, and no law binds later laws, so otherwise čl. 19 would limit no law. This is an
inference; `no_conflict_if_legislator_only` is the other reading.

Priority: both are laws of BiH. The VAT law is earlier (9/05, March 2005; 20/25 only added a paragraph to čl. 67) and its norm the narrower; the misdemeanour law is later (41/07, 12. 6. 2007) and
general, without a clause on contrary laws. *Specialis* and *posterior* point opposite ways.
-/

namespace BihLaw.Findings.Bih3199CrossCheck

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
  /-- 'poreski obveznik' (čl. 12, 71 st. 13) -/
  taxable : Bool
  /-- transferred all or part of the assets that form a separate business (čl. 7 st. 2) -/
  businessTransfer : Bool
  /-- the acquirer is, or by the transfer becomes, a taxable person -/
  acquirerTaxable : Bool
  /-- the acquirer goes on with the same activity -/
  continues : Bool
  /-- the buyer can deduct input tax at the seller's rate -/
  sameDeduction : Bool
  /-- 'obračuna i naplati PDV' -/
  chargedAndCollected : Bool
  /-- the VAT charged, in whole KM -/
  vat : Nat
  /-- a case of čl. 67 st. 4 -/
  aggravated : Bool
  deriving DecidableEq, Repr

def vatLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def procedureLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- Misdemeanour law, čl. 19, a law of BiH like the other act. -/
def misdemeanourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- 50 % of the VAT charged, 75 % under čl. 67 st. 4. One percent of 1 KM is 1 fening. -/
def fine (s : Case) : Qty .fening := ⟨if s.aggravated then 75 * s.vat else 50 * s.vat⟩

/-- Procedure law čl. 103 st. 3: 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju.' -/
def graver : Exception Case :=
  { source := procedureLaw "čl. 103 st. 3", holds := fun s => s.graverRule = true }

/-- Čl. 67 st. 1 tač. 1 with čl. 7 st. 2 and čl. 12: a taxable person who charged and collected VAT on the transfer of a business that is no supply is fined half of it. -/
def transferFine : Norm Case (Qty .fening) where
  source := vatLaw "čl. 67 st. 1 tač. 1"
  enacted := 20050311
  scope s := (s.taxable = true ∧ s.businessTransfer = true ∧ s.acquirerTaxable = true ∧ s.continues = true ∧ s.sameDeduction = true ∧
    s.chargedAndCollected = true) ∧ s.step = .imposing ∧ s.byLaw = true ∧ s.taxField = true ∧ s.measure = .tax
  exceptions := [graver]
  deontic := exactly fine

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

/-- A tax fine outside čl. 67 st. 1 tač. 1. -/
def otherOffence : Case := ⟨.legal, .imposing, true, true, .tax, false, true, false, false, false, false, false, 0, false⟩

theorem narrower : MoreSpecific transferFine ceiling :=
  ⟨fun _ h => ⟨h.2.2.1, h.2.2.2.1, Or.inl h.2.2.2.2⟩, otherOffence, ⟨rfl, rfl, Or.inl rfl⟩, fun h => absurd h.1.2.1 (by decide)⟩

theorem clash_of {m : Case → Qty .fening} {s : Case} (h : (m s).val < (fine s).val) : Deontic.Clash (exactly fine) (atMost m) s := by
  intro c ⟨h₁, h₂⟩
  have h₁' : c = fine s := h₁
  have h₂' : c.val ≤ (m s).val := h₂
  subst h₁'
  omega

/-- Every such transfer whose fine is above 200.000 KM. -/
theorem conflict_each {s : Case} (ha : transferFine.applies s) (h : (km 200000).val < (fine s).val) :
    GenuineConflictAt transferFine ceiling s :=
  ⟨⟨ha, Norm.applies_of_no_exceptions rfl (narrower.1 s ha.1), clash_of h⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩
      ⟨rfl, rfl, by simp [ceiling, transferFine, misdemeanourLaw, vatLaw], by decide, by decide⟩⟩

/-- A company sold a separate part of its business to a taxable company that goes on with the same activity and has the same right of deduction. It charged and
collected 500.000 KM of VAT, and declared and paid it to the Authority. First offence, no fraud, no obstruction. -/
def witness : Case := ⟨.legal, .imposing, true, true, .tax, false, true, true, true, true, true, true, 500000, false⟩

theorem witness_applies : transferFine.applies witness := by
  refine ⟨by simp [transferFine, witness], ?_⟩
  intro e he
  simp only [transferFine, List.mem_singleton] at he
  subst he
  simp [graver, witness]

/-- Čl. 67 asks for 250.000 KM (50 % of the VAT charged), čl. 19 st. 6 allows at most 200.000 KM. Both govern the case: VAT charged against čl. 7 st. 2 by a taxable
person, and a fine for a tax misdemeanour measured by the tax. -/
theorem conflict : GenuineConflict transferFine ceiling :=
  ⟨witness, conflict_each witness_applies (by decide)⟩

/-- Under st. 3 instead of st. 6 the company's limit is the same. -/
theorem conflict_under_st3 : GenuineConflict transferFine ceilingByClass :=
  ⟨witness, ⟨witness_applies, Norm.applies_of_no_exceptions rfl rfl, clash_of (by decide)⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun _ h => h.2.2.1, otherOffence, rfl, fun h => absurd h.1.2.1 (by decide)⟩
      ⟨rfl, rfl, by simp [ceilingByClass, transferFine, misdemeanourLaw, vatLaw], by decide, by decide⟩⟩

/-! ## Controls -/

/-- Nothing collides up to 200.000 KM of fine (400.000 KM of VAT without čl. 67 st. 4). -/
theorem no_collision_within_limit {s : Case} (h : (fine s).val ≤ (km 200000).val) : ¬ Collide transferFine ceiling s :=
  fun hc => hc.2.2 (fine s) ⟨rfl, h⟩

/-- Where a graver rule covers the act, čl. 103 st. 3 takes the case out of čl. 67. -/
theorem no_collision_if_graver_rule {s : Case} (h : s.graverRule = true) : ¬ Collide transferFine ceiling s :=
  not_collide_of_defeated_left ⟨graver, by simp [transferFine], h⟩

/-- The other reading of čl. 19: a limit for the legislator only. -/
def legislatorOnly : Norm Case (Qty .fening) := { ceiling with scope := fun s => ceiling.scope s ∧ s.step = .layingDown }

/-- Then the one who fines is not bound, and nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict transferFine legislatorOnly := by
  intro ⟨s, ⟨h, hb, _⟩, _⟩
  have h₁ : s.step = .imposing := h.1.2.1
  have h₂ : s.step = .layingDown := hb.1.2
  rw [h₁] at h₂
  cases h₂

/-- The date decides: were the fine written by an act later than čl. 19 (the text of the point is that of 9/05; 20/25 only added a paragraph to čl. 67), it would be
later and special, and settled. -/
theorem settled_if_written_later : Settled { transferFine with enacted := 20250501 } ceiling := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, narrower⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨_, _, _, t, h₁, h₂⟩ := hp
    exact h₂ (narrower.1 t h₁)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
                · exact absurd h (by decide)
                · cases h
                · exact h
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih3199CrossCheck
