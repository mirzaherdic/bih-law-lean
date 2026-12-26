import BihLaw.Findings.Bih3199

/-!
# BIH-3201: fine for a taxable person that keeps no VAT books: from 300 KM (state Zakon o PDV čl. 67 st. 1 tač. 13) vs no less than 500 KM for a legal person (state Zakon o prekršajima čl. 19 st. 2)

Formalized in MH-2201. The situation type, the text of ZP čl. 19 and the reading that it reaches the power to fine under an older law are in
`BihLaw.Findings.Bih3196`; the source of the VAT law ("ZPDV") and čl. 103 st. 3 of the procedure law ("ZPIO") are quoted in `BihLaw.Findings.Bih3199`.

**ZPDV** čl. 67 st. 1 (as in 9/05):
* tač. 13: 'ne vodi i ne čuva knjige u skladu s članom 56. ovog zakona, podliježe novčanoj kazni u rasponu od 300 KM do 10.000 KM';
* tač. 11: 'ne ispostavi fakturu ili ne sačuva primjerak fakture, u skladu s članom 55. st. 1. i 2. ovog zakona, bit će novčano kažnjen u iznosu od 300 KM'.
* čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost': a legal person too.
* st. 4 raises the fines by half: 450 to 15.000 KM.

**The graver rule of ZPIO** (čl. 103 st. 3: 'primjenjuje se propis za najveću sankciju'). ZPIO is later than this text of ZPDV and has the clause of čl. 2 st. 2.
* No invoice is fined by ZPIO čl. 122 st. 2 tač. b, st. 4 tač. b with 1.000 KM (1.500 KM in the gravest form), so the 300 KM of tač. 11 never apply to it
  (`invoice_displaced`). In the same way ZPIO čl. 120 (500 or 1.000 KM) displaces the 300 KM of tač. 4 (no return), and čl. 122 those of tač. 12.
* Books not kept are fined by ZPIO čl. 122 st. 2 tač. a with 1.000 KM (1.500 KM in the gravest form). The rule with the greatest sanction is read here as the one with
  the greater upper end: tač. 13 (10.000 KM). If the greater lower end decided, ZPIO would apply and nothing would collide (`no_conflict_if_lower_end_decides`).

Modelling choice. A range is a permission: whoever fines may choose any amount in it. From 500 KM up both laws are honoured.

**Dates and priority.** The 500 KM of ZP čl. 19 st. 2 are from 36/14 (in force 20. 5. 2014). One legal order, one rank, no clause; ZPDV is narrower and earlier, ZP general and
later: unsettled.
-/

namespace BihLaw.Findings.Bih3201

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3196 BihLaw.Findings.Bih3199

/-- The range of tač. 13 in KM, raised by half where st. 4 applies. -/
def lowest (c : Case) : Nat := if c.aggravated then 450 else 300
def highest (c : Case) : Nat := if c.aggravated then 15000 else 10000

/-- ZPIO čl. 103 st. 3, comparing upper ends. -/
def graverByUpperEnd : Exception Case :=
  { source := zpioSource "čl. 103 st. 3", holds := fun c => highest c < c.zpioFine }

/-- ZPIO čl. 103 st. 3, comparing lower ends (ZPIO's fine is a fixed amount). -/
def graverByLowerEnd : Exception Case :=
  { source := zpioSource "čl. 103 st. 3", holds := fun c => lowest c < c.zpioFine }

/-- ZPDV čl. 67 st. 1 tač. 13 with st. 4 (quoted above). Condition: a taxable person does not keep the books of čl. 56. Exceptions: ZPIO čl. 104 and 103 st. 3. -/
def cl67_13 : Norm Case Fine :=
  { source := zpdvSource "čl. 67 st. 1 tač. 13"
    enacted := 20050311
    scope := fun c => c.provision = .vatBooks
    exceptions := [excusedException, graverByUpperEnd]
    deontic := .permission fun c f => km (lowest c) ≤ f ∧ f ≤ km (highest c) }

/-- A company registered for VAT that keeps no books; ZPIO čl. 122 st. 4 tač. b fines the same act with 1.000 KM. -/
def witness : Case := { offender := .legal, provision := .vatBooks, zpioFine := 1000 }

/-- The witness in words: a company registered for VAT does not keep the books of čl. 56, for the first time and without deceit, and is fined 300 KM. ZPDV čl. 67 st. 1 tač. 13
allows that amount; under ZP čl. 19 st. 2 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl67_13 floor :=
  genuine_of_earlier_special (s := witness)
    ⟨⟨rfl, by
        intro e he
        simp only [cl67_13, List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl
        · exact fun h => Bool.noConfusion h
        · show ¬ (highest witness < witness.zpioFine)
          decide⟩,
      Norm.applies_of_no_exceptions rfl trivial, km 300, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, { witness with provision := .otherLaw }, trivial, fun h => Provision.noConfusion h⟩

/-- If the rule with the greater lower end counted as the gravest, ZPIO čl. 122 would take every case of books not kept that it fines with 1.000 KM or more. -/
theorem no_conflict_if_lower_end_decides {c : Case} (hz : 1000 ≤ c.zpioFine) (limit : Norm Case Fine) :
    ¬ GenuineConflictAt { cl67_13 with exceptions := [excusedException, graverByLowerEnd] } limit c := by
  refine not_genuine_of_defeated (Or.inl ⟨graverByLowerEnd, by simp, ?_⟩)
  show (if c.aggravated then 450 else 300) < c.zpioFine
  split <;> omega

/-- ZPDV čl. 67 st. 1 tač. 11 with st. 4 (quoted above): 300 KM, or 450 KM. The same fixed amounts as the lower end of tač. 13. -/
def cl67_11 : Norm Case Fine :=
  { source := zpdvSource "čl. 67 st. 1 tač. 11"
    enacted := 20050311
    scope := fun c => c.provision = .vatInvoice
    exceptions := [excusedException, graverByLowerEnd]
    deontic := .duty fun c f => f = km (lowest c) }

/-- Tač. 11 gives way wherever ZPIO čl. 122 fines the missing invoice with 1.000 KM or more: no conflict with the least fine of ZP čl. 19 st. 2. -/
theorem invoice_displaced {c : Case} (hz : 1000 ≤ c.zpioFine) (limit : Norm Case Fine) :
    ¬ GenuineConflictAt cl67_11 limit c := by
  refine not_genuine_of_defeated (Or.inl ⟨graverByLowerEnd, by simp [cl67_11], ?_⟩)
  show (if c.aggravated then 450 else 300) < c.zpioFine
  split <;> omega

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl67_13 (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inr rfl) fun c _ => ⟨km (lowest c), Nat.le_refl _, by
    show (if c.aggravated then 450 else 300) * 100 + 0 ≤ (if c.aggravated then 15000 else 10000) * 100 + 0
    split <;> omega⟩

end BihLaw.Findings.Bih3201
