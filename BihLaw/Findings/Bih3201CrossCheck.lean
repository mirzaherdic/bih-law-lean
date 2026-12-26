import BihLaw.Patterns.Numeric

/-!
# BIH-3201, blind cross-check (MH-2401)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o PDV čl. 67 st. 1: 'Poreski obveznik koji: … 13. ne vodi i ne čuva knjige u skladu s članom 56. ovog zakona, podliježe novčanoj kazni u rasponu od 300 KM do
  10.000 KM'. St. 4 raises the fines by 50 % for a repeat offender, obstruction, fraud or the use of a third person (the least fine is then 450 KM).
* Čl. 56 st. 1: 'Svaki obveznik obavezan je voditi knjige s dovoljno podataka …'; st. 3 has the duty to keep copies. 'Ne vodi i ne čuva' is taken with both parts; the
  witness does neither, so it falls under the point on either reading of 'i'.
* Čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost' (st. 6 and 7: public bodies only in competition; čl. 71 st. 13: obliged to
  register). Legal persons are included.
* Zakon o prekršajima čl. 19 st. 2: 'Fizičkom licu može se propisati novčana kazna u najmanjem iznosu od 30,00 KM, odgovornom licu u pravnom licu u najmanjem iznosu od
  50,00 KM, a pravnom licu u najmanjem iznosu od 500,00 KM.' St. 6, for fines measured by the tax or the goods, names no least amount and does not meet a range in KM.
* Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: of several rules on one act the one with the greatest sanction applies. Čl. 122 st. 2 tač. a and st. 4 tač. b
  punish 'nepoštovanje obaveza knjigovodstva i računovodstva' with a fixed 1.000 KM, and 1.500 KM in the gravest form (st. 3). The sanction of the VAT law goes up to
  10.000 KM, so it is the greatest and stays applicable. This compares the highest fines. By the lowest, čl. 122 (1.000 KM) would displace it, and nothing would collide
  (`no_collision_if_graver_rule`); the clause speaks of the greatest sanction a rule has, so that reading is not taken.

The limits are worded for whoever lays a fine down ('može se propisati'). They are read as limits of the fine imposed too: čl. 8 st. 2 counts
Poglavlje II, where čl. 19 stands, among the substantive rules the court applies, and no law binds later laws, so otherwise čl. 19 would limit no law. This is an
inference; `no_conflict_if_legislator_only` is the other reading.

Priority: both are laws of BiH. The VAT law is earlier (9/05, March 2005; 20/25 only added a paragraph to čl. 67) and its norm the narrower; the misdemeanour law is later (čl. 19 st. 2 as replaced by 36/14, 20. 5. 2014) and
general, without a clause on contrary laws. *Specialis* and *posterior* point opposite ways.
St. 2 is one scale for all offenders and is compared whole.
-/

namespace BihLaw.Findings.Bih3201CrossCheck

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
  /-- 'ne vodi' the books of čl. 56 -/
  keepsNoBooks : Bool
  /-- 'ne čuva' them -/
  storesNoBooks : Bool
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

/-- An amount of st. 1, half as much again under st. 4. -/
def raised (s : Case) (n : Nat) : Qty .fening := ⟨if s.aggravated then 150 * n else 100 * n⟩

/-- Procedure law čl. 103 st. 3: 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju.' -/
def graver : Exception Case :=
  { source := procedureLaw "čl. 103 st. 3", holds := fun s => s.graverRule = true }

/-- Čl. 67 st. 1 tač. 13 with čl. 56 and 12: a taxable person who neither keeps nor stores the books may be fined any sum from 300 to 10.000 KM. -/
def booksFine : Norm Case (Qty .fening) where
  source := vatLaw "čl. 67 st. 1 tač. 13"
  enacted := 20050311
  scope s := (s.taxable = true ∧ s.keepsNoBooks = true ∧ s.storesNoBooks = true) ∧ s.step = .imposing ∧ s.byLaw = true ∧
    s.taxField = true ∧ s.measure = .sum
  exceptions := [graver]
  deontic := .permission fun s c => raised s 300 ≤ c ∧ c ≤ raised s 10000

/-- The least fine for each class of offender (čl. 19 st. 2; the entrepreneur is a 'fizičko lice', st. 5 has only a highest fine). -/
def floorFor : Person → Qty .fening
  | .legal => km 500
  | .responsible => km 50
  | .entrepreneur => km 30
  | .otherNatural => km 30

/-- Čl. 19 st. 6: fines measured by the tax or by the goods follow their own rule. -/
def taxMeasured : Exception Case :=
  { source := misdemeanourLaw "čl. 19 st. 6", holds := fun s => s.taxField = true ∧ (s.measure = .tax ∨ s.measure = .goods) }

/-- Čl. 19 st. 2, as replaced by 36/14: no fine is below the least amount of the offender's class. -/
def leastFine : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 2"
  enacted := 20140520
  scope s := s.byLaw = true
  exceptions := [taxMeasured]
  deontic := atLeast fun s => floorFor s.person

/-- A misdemeanour outside VAT. -/
def otherOffence : Case := ⟨.legal, .imposing, true, false, .sum, false, false, false, false, false⟩

theorem narrower : MoreSpecific booksFine leastFine :=
  ⟨fun _ h => h.2.2.1, otherOffence, rfl, fun h => absurd h.1.1 (by decide)⟩

/-- Every legal person under the point, also with the raised fine of st. 4. -/
theorem conflict_each {s : Case} (ha : booksFine.applies s) (hp : s.person = .legal) : GenuineConflictAt booksFine leastFine s := by
  refine ⟨⟨ha, ⟨ha.1.2.2.1, ?_⟩, raised s 300, ⟨Nat.le_refl _, ?_⟩, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩
      ⟨rfl, rfl, by simp [leastFine, booksFine, misdemeanourLaw, vatLaw], by decide, by decide⟩⟩
  · intro e he
    simp only [leastFine, List.mem_singleton] at he
    subst he
    simp [taxMeasured, ha.1.2.2.2.2]
  · show (raised s 300).val ≤ (raised s 10000).val
    simp only [raised]
    split <;> omega
  · intro h
    have h' : (floorFor s.person).val ≤ (raised s 300).val := h
    rw [hp] at h'
    simp only [floorFor, km, raised] at h'
    split at h' <;> omega

/-- A company registered for VAT neither keeps nor stores the books of čl. 56. First offence, no fraud, no obstruction. -/
def witness : Case := ⟨.legal, .imposing, true, true, .sum, false, true, true, true, false⟩

theorem witness_applies : booksFine.applies witness := by
  refine ⟨by simp [booksFine, witness], ?_⟩
  intro e he
  simp only [booksFine, List.mem_singleton] at he
  subst he
  simp [graver, witness]

/-- The VAT law lets the company be fined 300 KM, below the 500 KM that čl. 19 st. 2 has as the least fine for a legal person. Both govern the case: a taxable legal
person without books, and a fine laid down by a law of BiH as a sum in KM. -/
theorem conflict : GenuineConflict booksFine leastFine :=
  ⟨witness, conflict_each witness_applies rfl⟩

/-! ## Controls -/

/-- For every other offender the range starts above the least fine. -/
theorem no_collision_other_persons {s : Case} (h : s.person ≠ .legal) : ¬ Collide booksFine leastFine s := by
  intro ⟨_, _, c, ⟨h₁, _⟩, hn⟩
  apply hn
  show (floorFor s.person).val ≤ c.val
  have h₁' : (raised s 300).val ≤ c.val := h₁
  have h₂ : 30000 ≤ (raised s 300).val := by
    simp only [raised]
    split <;> omega
  have h₃ : (floorFor s.person).val ≤ 5000 := by
    cases hp : s.person <;> simp_all [floorFor, km]
  omega

/-- Were čl. 122 of the procedure law the greater sanction, čl. 103 st. 3 would take the case out of čl. 67. -/
theorem no_collision_if_graver_rule {s : Case} (h : s.graverRule = true) : ¬ Collide booksFine leastFine s :=
  not_collide_of_defeated_left ⟨graver, by simp [booksFine], h⟩

/-- The other reading of čl. 19: a limit for the legislator only. -/
def legislatorOnly : Norm Case (Qty .fening) := { leastFine with scope := fun s => leastFine.scope s ∧ s.step = .layingDown }

/-- Then the one who fines is not bound, and nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict booksFine legislatorOnly := by
  intro ⟨s, ⟨h, hb, _⟩, _⟩
  have h₁ : s.step = .imposing := h.1.2.1
  have h₂ : s.step = .layingDown := hb.1.2
  rw [h₁] at h₂
  cases h₂

/-- The date decides: were the fine written by an act later than čl. 19 (the text of the point is that of 9/05; 20/25 only added a paragraph to čl. 67), it would be
later and special, and settled. -/
theorem settled_if_written_later : Settled { booksFine with enacted := 20250501 } leastFine := by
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

end BihLaw.Findings.Bih3201CrossCheck
