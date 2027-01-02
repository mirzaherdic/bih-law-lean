import BihLaw.Defeasible

/-!
# BIH-4428, cross-check (MH-3956)

Second formalization, written without reading `BihLaw.Findings.Bih4428` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3956 and the texts in `corpus/`.

**Kanton 10, čl. 3.** "Neuposlenom osobom, glede ovog Zakona, smatra se osoba sposobna za rad koja nije u radnom odnosu, a
koja: a) nema registrirani obrt ili gospodarsko društvo; b) [no registered agricultural producer]; c) [no pension]; d) [no
regular pupil or student]; e) ostvaruje prihod po bilo kojem temelju koji mjesečno ne prelazi 25% od prosječne plaće …; f)
aktivno traži posao." One list of conditions, all of which must be met: the low income of e) does not replace a).

**FBiH, čl. 3.** St. 1: fit for work, not employed, and "a) nema registrirano privredno društvo ili drugo pravno lice,
odnosno ne ostvaruje dividendu …; b) nema registriran obrt; c) se ne bavi poljoprivrednom djelatnošću; d) [no pension]; e)
[no pupil or student]; f) ostvaruje prihod po bilo kom osnovu; g) aktivno traži posao". St. 2: "Osobe iz stava 1. tač. a) i
f) smatrat će se nezaposlenim ukoliko njihov prihod ne prelazi mjesečno 25% prosječne plaće u toku prethodne godine". The
persons st. 2 means are those with a company, a dividend or an income: for anyone else it would say nothing. Item f) is
printed without "ne" in the text read; the witness has a small income, so it meets f) as printed and st. 2.

**Where the definitions meet.** Each speaks for its own law, but one body applies both: the canton's employment service keeps
the record of unemployed persons (K10 čl. 13 st. 1 t. 1; FBiH čl. 14 st. 1 a) and establishes their rights (K10 čl. 8 st. 1
f; FBiH čl. 8 st. 4 f). The conduct is whether it treats the person as unemployed there. Two separate records are a control.

**The rules on leaving the record.** K10 čl. 5 st. 1 d and FBiH čl. 3b st. 1 d speak of a person who "registrira" a company
while in the record. The witness registered the company long before losing the job, so neither speaks of this person.

**Added after the comparison**, without a change to the norms or the theorem: the controls `none_if_cap` (the reading the
first module names) and `none_if_dividend_only`. Both readings are open, so what is said above on the persons st. 2 means is
the reading taken, not a settled one.
-/

namespace BihLaw.Findings.Bih4428CrossCheck

open BihLaw

/-- A person living in Kanton 10 who registers with the employment service. Amounts in fening. -/
structure Situation where
  fitForWork : Bool
  employed : Bool
  /-- "registrirano gospodarsko (privredno) društvo" -/
  hasCompany : Bool
  /-- the company was registered while the person was already in the record (K10 čl. 5 st. 1 d, FBiH čl. 3b st. 1 d) -/
  registeredWhileInRecord : Bool
  /-- "registrirani obrt" -/
  hasCraft : Bool
  /-- does agricultural activity (FBiH item c; the registered producer of K10 item b is one of them) -/
  farms : Bool
  pensioner : Bool
  pupilOrStudent : Bool
  /-- "aktivno traži posao" (K10 čl. 4, FBiH čl. 3a) -/
  seeksWork : Bool
  /-- monthly income on any ground, the dividend included -/
  income : Nat
  /-- average pay of the previous year, Federal Statistics Institute -/
  averagePay : Nat

/-- "ne prelazi mjesečno 25% prosječne plaće" -/
def LowIncome (s : Situation) : Prop := 4 * s.income ≤ s.averagePay

/-- The service treats the person as unemployed: in the record, with the rights that follow. -/
abbrev Treats := Bool

/-- All items of K10 čl. 3. -/
def CantonUnemployed (s : Situation) : Prop :=
  s.fitForWork = true ∧ s.employed = false ∧ (s.hasCraft = false ∧ s.hasCompany = false) ∧ s.farms = false ∧
    s.pensioner = false ∧ s.pupilOrStudent = false ∧ LowIncome s ∧ s.seeksWork = true

/-- K10 čl. 3 tač. a (company): whoever has a registered company is not an unemployed person, so the service does not treat
the person as one. No exception for a company without income. -/
def cantonExcludes : Norm Situation Treats :=
  { source :=
      { jurisdiction := .canton "10", rank := .law,
        act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
        gazette := "Narodne novine Hercegbosanske županije 1/13", article := "čl. 3 tač. a" },
    scope := fun s => s.hasCompany = true,
    deontic := .duty fun _ t => t = false }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba",
    gazette := "Službene novine Federacije BiH 41/01, 22/05, 9/08", article := article }

/-- FBiH čl. 3 st. 2 with st. 1: the person has a company and a monthly income of at most 25 % of the average pay, and meets
the conditions of st. 1 that st. 2 does not relax. The person "smatrat će se" unemployed. Exception: a company registered
while in the record (čl. 3b st. 1 d, read at its widest). -/
def federalDeems : Norm Situation Treats :=
  { source := federalSource "čl. 3 st. 1 tač. a, st. 2",
    scope := fun s => s.hasCompany = true ∧ LowIncome s ∧ s.fitForWork = true ∧ s.employed = false ∧
      s.hasCraft = false ∧ s.farms = false ∧ s.pensioner = false ∧ s.pupilOrStudent = false ∧ s.seeksWork = true,
    exceptions := [{ source := federalSource "čl. 3b st. 1 tač. d", holds := fun s => s.registeredWhileInRecord = true }],
    deontic := .duty fun _ t => t = true }

/-- The canton's norm is its definition: nobody with a company meets čl. 3. -/
theorem company_not_unemployed (s : Situation) (h : s.hasCompany = true) : ¬ CantonUnemployed s := by
  intro hc
  have h' := hc.2.2.1.2
  rw [h] at h'
  cases h'

theorem collide {s : Situation} (h : federalDeems.scope s) (hr : s.registeredWhileInRecord = false) :
    Collide cantonExcludes federalDeems s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h.1, ⟨h, ?_⟩, ?_⟩
  · intro e he
    have h' := List.mem_singleton.mp he
    subst h'
    intro hh
    have hh' : s.registeredWhileInRecord = true := hh
    rw [hr] at hh'
    cases hh'
  · intro t ⟨h1, h2⟩
    have h1' : t = false := h1
    have h2' : t = true := h2
    rw [h1'] at h2'
    cases h2'

/-- A worker who lost the job and has for years owned a small company that brings 100 KM a month; the average pay is
1.500 KM (a round figure). Everything else is as both laws ask. -/
def witness : Situation :=
  { fitForWork := true, employed := false, hasCompany := true, registeredWhileInRecord := false, hasCraft := false,
    farms := false, pensioner := false, pupilOrStudent := false, seeksWork := true, income := 10000, averagePay := 150000 }

theorem witness_federal : federalDeems.scope witness :=
  ⟨rfl, by unfold LowIncome witness; decide, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- The worker owns a company, so under the canton's čl. 3 a the service may not treat this person as unemployed; the
company's 100 KM are below a quarter of the average pay, so under the federal čl. 3 st. 2 it must. Neither law gives way to
the other, and they belong to different legal orders. -/
theorem conflict : GenuineConflict cantonExcludes federalDeems :=
  ⟨witness, collide witness_federal rfl, unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The same for a company that brings nothing. -/
theorem conflict_without_income :
    GenuineConflictAt cantonExcludes federalDeems { witness with income := 0 } :=
  ⟨collide ⟨rfl, Nat.zero_le _, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- No collision for an owner whose income is over the limit. -/
theorem none_over_limit (s : Situation) (h : s.averagePay < 4 * s.income) :
    ¬ GenuineConflictAt cantonExcludes federalDeems s :=
  fun hg => Nat.not_lt.mpr hg.1.2.1.1.2.1 h

/-- Another reading: the persons "iz stava 1. tač. a)" are those who meet item a) and so have no company; st. 2 only adds the
limit on their income. Then the federal law does not deem an owner unemployed and nothing collides. For it: the words taken
literally. Against it: "smatrat će se", and the limit would already follow from item f). -/
theorem none_if_cap :
    ¬ GenuineConflict cantonExcludes { federalDeems with scope := fun s => s.hasCompany = false ∧ LowIncome s } := by
  intro ⟨_, hg⟩
  have h1 := hg.1.1.1
  have h2 := hg.1.2.1.1.1
  exact Bool.noConfusion (Eq.trans (Eq.symm h1) h2)

/-- A third reading, near to the second: of item a) st. 2 takes back only whoever draws a small dividend from a share without
having a registered company, as čl. 3b st. 1 d sets the limit beside the dividend and ends the record on a registration
without one. Then the federal law leaves the owner out too. -/
theorem none_if_dividend_only (drawsDividend : Situation → Prop) :
    ¬ GenuineConflict cantonExcludes
      { federalDeems with scope := fun s => s.hasCompany = false ∧ drawsDividend s ∧ LowIncome s } := by
  intro ⟨_, hg⟩
  have h1 := hg.1.1.1
  have h2 := hg.1.2.1.1.1
  exact Bool.noConfusion (Eq.trans (Eq.symm h1) h2)

/-- A reading not taken: each definition serves its own law only, and the service can keep two records (first: under the
canton's law; second: under the federal one). Then it honours both. Both laws speak of one record at this service and of one
benefit. -/
theorem none_with_two_records (s : Situation) :
    ∃ r : Bool × Bool, (cantonExcludes.scope s → r.1 = false) ∧ (federalDeems.scope s → r.2 = true) :=
  ⟨(false, true), fun _ => rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih4428CrossCheck
