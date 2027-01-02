import BihLaw.Defeasible

/-!
# BIH-2493, cross-check (MH-2294)

Second formalization, made from the claim and the articles alone. How much the yearly servicing of its
debt may cost Srednjobosanski kanton when it takes a new long-term loan in 2026.
-/

namespace BihLaw.Findings.Bih2493CrossCheck

/-- What falls due in one coming year, the proposed loan included. In KM. -/
structure Due where
  /-- servicing of the debt allocated to the canton's budget -/
  own : Nat
  /-- servicing of the loans the canton has guaranteed -/
  guaranteed : Nat

/-- A long-term loan the canton considers. In KM. -/
structure Loan where
  /-- the borrower is Srednjobosanski kanton, in 2026 -/
  canton2026 : Bool
  /-- 'dugoročni dug': repaid in more than a year (debt law čl. 2 tač. 13) -/
  longTerm : Bool
  /-- the debt arises from paying a guarantee (debt law čl. 75 st. 4) -/
  fromGuarantee : Bool
  /-- every coming year -/
  due : List Due
  /-- revenue realized in the previous fiscal year -/
  previousRevenue : Nat
  /-- regular revenue ('redovni prihodi') of the last three fiscal years together -/
  regularThreeYears : Nat
  /-- total debt and outstanding guaranteed debt with the new loan -/
  totalDebt : Nat

def cantonLaw : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26"
    article := "čl. 41 st. 1" }

def debtLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/25"
    article := "čl. 75 st. 2 i 3" }

/-- Debt law čl. 75 st. 1: total debt up to the average regular revenue of three years. -/
def TotalWithin (s : Loan) : Prop := 3 * s.totalDebt ≤ s.regularThreeYears

/-- Debt law čl. 75 st. 2: servicing, guarantees included, up to 15% of that average. -/
def Within15 (s : Loan) : Prop :=
  ∀ d ∈ s.due, 300 * (d.own + d.guaranteed) ≤ 15 * s.regularThreeYears

/-- Debt law čl. 75 st. 3: servicing allocated to the canton's budget up to 10% of that average. -/
def Within10 (s : Loan) : Prop := ∀ d ∈ s.due, 30 * d.own ≤ s.regularThreeYears

/-- SBK čl. 41 st. 1: the canton 'može stvoriti obaveze na osnovu dugoročnog zaduživanja ako … iznos
servisiranja duga za ukupni vanjski i unutrašnji dug i garancije, koji dospijeva u svakoj sljedećoj
godini, uključujući i servisiranje za predloženo novo zaduženje i sve zajmove za koje su izdate garancije
Kantona, ne prelazi 10 % prihoda ostvarenih u prethodnoj fiskalnoj godini i u okvirima ukupnih
ograničenja u skladu sa procedurom definisanom u članu 7. stavu (5) Zakona o dugu'. The cited paragraph
does not exist in 45/25 (čl. 7 has three). 'Ukupna ograničenja' is read as the same words in čl. 75 st. 2,
which means by them the ceiling of st. 1 on total debt. Conduct: whether the loan is taken. -/
def mayBorrow : Norm Loan Bool :=
  { source := cantonLaw
    enacted := 20260106
    scope := fun s => s.canton2026 = true ∧ s.longTerm = true ∧
      (∀ d ∈ s.due, 10 * (d.own + d.guaranteed) ≤ s.previousRevenue) ∧ TotalWithin s
    overrides := fun _ => True
    deontic := .permission fun _ taken => taken = true }

/-- Debt law čl. 75 st. 2: 'Kanton se može zadužiti … ukoliko … iznos servisiranja duga i potencijalnog
duga … ne prelazi 15% prosječnih redovnih prihoda kantona ostvarenih u posljednje tri fiskalne godine';
st. 3: 'U okviru ograničenja iz stava (2) … iznos servisiranja duga koji je alociran ili se alocira na
budžet kantona može iznositi najviše do 10% prosječnih redovnih prihoda …'. St. 4 takes out debt that
arises from paying a guarantee. Čl. 77 names čl. 73 and 76, not čl. 75. -/
def servicingCeiling : Norm Loan Bool :=
  { source := debtLaw
    enacted := 20250626
    scope := fun s => s.canton2026 = true
    exceptions := [{ source := { debtLaw with article := "čl. 75 st. 4" }
                     holds := fun s => s.fromGuarantee = true }]
    deontic := .duty fun s taken => taken = true → (Within15 s ∧ Within10 s) }

/-- Revenue of 300 million KM in 2025, regular revenue of 200, 220 and 300 million in 2023 to 2025
(average 240). With the new loan 28 million fall due each year and the total debt is 180 million; no
guarantees. Ten percent are 30 million by the canton's law and 24 million by the debt law. -/
def witness : Loan :=
  { canton2026 := true, longTerm := true, fromGuarantee := false
    due := [⟨28000000, 0⟩, ⟨28000000, 0⟩]
    previousRevenue := 300000000, regularThreeYears := 720000000, totalDebt := 180000000 }

/-- The loan keeps the canton's 10%, the ceiling on total debt and the debt law's 15%, so the canton's law
allows it; the debt law's 10% of the three-year average forbids it. -/
theorem conflict : GenuineConflict mayBorrow servicingCeiling := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, by simp [witness], by simp [TotalWithin, witness]⟩, ⟨rfl, ?_⟩, ⟨true, rfl, ?_⟩⟩, ?_⟩
  · intro e he
    simp only [servicingCeiling, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro h
    have := (h rfl).2 ⟨28000000, 0⟩ (by simp [witness])
    simp [witness] at this
  · exact unsettled_of_order_ne (by simp [mayBorrow, servicingCeiling, cantonLaw, debtLaw]) id id

/-- It is the third paragraph alone that the witness breaks. -/
theorem witness_within15 : Within15 witness := by simp [Within15, witness]

/-- Where the previous year's revenue is not above the three-year average, nothing collides. -/
theorem none_if_revenue_not_above (s : Loan) (h : 3 * s.previousRevenue ≤ s.regularThreeYears) :
    ¬ GenuineConflictAt mayBorrow servicingCeiling s := by
  rintro ⟨⟨⟨⟨_, _, h10, _⟩, _⟩, _, c, _, hn⟩, _⟩
  apply hn
  intro _
  constructor
  · intro d hd; have := h10 d hd; omega
  · intro d hd; have := h10 d hd; omega

/-! ## Controls: other readings -/

/-- 'I u okvirima ukupnih ograničenja u skladu sa … Zakona o dugu' read as all the ceilings that law sets
for a canton: then the canton's law allows only what the debt law does. -/
def mayBorrowWithinAll : Norm Loan Bool :=
  { mayBorrow with scope := fun s => mayBorrow.scope s ∧ Within15 s ∧ Within10 s }

theorem none_if_all_ceilings_included : ¬ GenuineConflict mayBorrowWithinAll servicingCeiling := by
  rintro ⟨_, ⟨ha, _, _, _, hn⟩, _⟩
  exact hn fun _ => ha.1.2

/-- The canton's paragraph read as one more ceiling and no licence: then keeping the lower of the two
honours both. -/
def cantonCeiling : Norm Loan Bool :=
  { mayBorrow with
    scope := fun s => s.canton2026 = true ∧ s.longTerm = true
    deontic := .duty fun s taken => taken = true →
      ((∀ d ∈ s.due, 10 * (d.own + d.guaranteed) ≤ s.previousRevenue) ∧ TotalWithin s) }

theorem none_if_second_ceiling : ¬ GenuineConflict cantonCeiling servicingCeiling := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h false ⟨(fun h => by cases h), (fun h => by cases h)⟩

end BihLaw.Findings.Bih2493CrossCheck
