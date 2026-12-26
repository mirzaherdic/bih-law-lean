import BihLaw.Findings.Bih3196

/-!
# BIH-3199: fine of 50 % of the VAT charged on the transfer of a business, no ceiling (state Zakon o PDV čl. 67 st. 1 tač. 1) vs a tax fine of at most 200.000 KM (state Zakon o prekršajima čl. 19 st. 6)

Formalized in MH-2201. The situation type, the text of ZP čl. 19 and the reading that it reaches the power to fine under an older law are in
`BihLaw.Findings.Bih3196`.

**The VAT law** ("ZPDV"): Zakon o porezu na dodatu vrijednost, Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25 (st. 1, 2 and 4 of čl. 67
as in 9/05).
* čl. 67 st. 1 tač. 1: 'obračuna i naplati PDV na prijenos imovine koja čini firmu ili dio firme, u suprotnosti sa stavom 2. člana 7. ovog zakona, bit će
  novčano kažnjen u iznosu koji odgovara iznosu od 50% od obračunatog iznosa'; tač. 2: 'ne obračuna i ne plati PDV na osnovicu … u iznosu koji odgovara iznosu
  od 50% od neobračunatog ili neplaćenog iznosa, a minimalno u iznosu od 100 KM'.
* čl. 67 st. 4: 'Kazne koje su propisane st. 1. i 2. ovog člana povećavaju se za 50%: …'
* čl. 55 st. 10: VAT shown on an invoice for a supply on which none is due is owed to the Authority, so the amount charged is a tax due (ZP čl. 19 st. 6).
  If it were not, ZP čl. 19 st. 3 sets the same ceiling for a legal person (`conflict_if_st3`).

**The graver rule of ZPIO.** Čl. 103 st. 3 of the later procedure law (89/05): 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa
sankcija, primjenjuje se propis za najveću sankciju.' Its čl. 108 st. 1 covers the misdemeanours of every law on indirect taxes. Unpaid tax above 1.000 KM is
fined at 100 % and more by ZPIO čl. 115, so tač. 2 never decides a fine near the ceiling (`unpaid_vat_displaced`); that case is BIH-3198. Tač. 1 is about VAT
charged and collected without ground, also when it is declared and paid: ZPIO has at most fixed fines for that act (čl. 119 st. 2: 1.000 KM; čl. 122 st. 4: up
to 1.500 KM), so tač. 1 is the gravest rule and applies.

**Priority.** One legal order, one rank, no clause between the two laws; ZPDV is narrower and earlier, ZP general and later: unsettled.
-/

namespace BihLaw.Findings.Bih3199

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3196

def zpdvSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- Half of the VAT concerned (whole KM; fening), three quarters where st. 4 applies, halved where ZPIO čl. 112 applies. -/
def vatFine (c : Case) : Fine :=
  ⟨(if c.aggravated then 75 * c.tax else 50 * c.tax) / (if c.halved then 2 else 1)⟩

/-- ZPIO čl. 103 st. 3 (quoted above): the VAT law's fine gives way where ZPIO has a greater one for the same act. -/
def graverRule : Exception Case :=
  { source := zpioSource "čl. 103 st. 3", holds := fun c => vatFine c < km c.zpioFine }

/-- ZPDV čl. 67 st. 1 tač. 1 with st. 4 (quoted above). Condition: a taxable person charged and collected VAT on the transfer of a business or part of it,
contrary to čl. 7 st. 2. Exceptions: ZPIO čl. 104 and 103 st. 3. -/
def cl67_1 : Norm Case Fine :=
  { source := zpdvSource "čl. 67 st. 1 tač. 1"
    enacted := 20050311
    scope := fun c => c.provision = .vatOnTransfer
    exceptions := [excusedException, graverRule]
    deontic := .duty fun c f => f = vatFine c }

/-- ZPDV čl. 67 st. 1 tač. 2 with st. 4 (quoted above), above its minimum of 100 KM. -/
def cl67_2 : Norm Case Fine :=
  { cl67_1 with
    source := zpdvSource "čl. 67 st. 1 tač. 2"
    scope := fun c => c.provision = .vatNotCharged ∧ 200 ≤ c.tax }

/-- A company that charged and collected 510.000 KM of VAT on the transfer of a business; ZPIO fines the wrong document or return with at most 1.500 KM. -/
def witness : Case := { offender := .legal, provision := .vatOnTransfer, tax := 510000, zpioFine := 1500 }

theorem applies_witness : cl67_1.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [cl67_1, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => Bool.noConfusion h
  · show ¬ (vatFine witness < km witness.zpioFine)
    decide

/-- The witness in words: a company sells a whole branch of its business for 3.000.000 KM to a taxable person who carries it on, and charges and collects 17 % VAT,
510.000 KM, although čl. 7 st. 2 says this is no supply. It declares and pays the VAT. The fine is 255.000 KM, fixed by the formula; under ZP čl. 19 st. 6 a tax
fine is at most 200.000 KM. No amount honours both. -/
theorem conflict : GenuineConflict cl67_1 taxCeiling :=
  genuine_of_earlier_special (s := witness)
    ⟨applies_witness, Norm.applies_of_no_exceptions rfl rfl, fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun c h => by
        have h' : c.provision = .vatOnTransfer := h
        show c.provision.dutyMeasured = true
        rw [h']; rfl,
      { witness with provision := .otherTaxMeasured }, rfl, fun h => Provision.noConfusion h⟩

/-- ZP čl. 19 st. 3 without the exception of st. 6. -/
def ceilingWithoutSt6 : Norm Case Fine := { ceiling with exceptions := [traderException] }

/-- The result is the same if half of the VAT charged is not a measure of st. 6, so that st. 3 holds the ceiling of a legal person. -/
theorem conflict_if_st3 : GenuineConflict cl67_1 ceilingWithoutSt6 :=
  genuine_of_earlier_special (s := witness)
    ⟨applies_witness, ⟨fun h => Provision.noConfusion h, by simp [ceilingWithoutSt6, traderException, witness]⟩, fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ h he => Provision.noConfusion (h.symm.trans he),
      { witness with provision := .otherLaw }, fun h => Provision.noConfusion h, fun h => Provision.noConfusion h⟩

/-- Tač. 2 gives way to ZPIO čl. 115 whenever that article fines the same unpaid tax with 100 % or more: no conflict of tač. 2 with the ceiling there. -/
theorem unpaid_vat_displaced {c : Case} (hz : c.tax ≤ c.zpioFine) (ht : 0 < c.tax) (limit : Norm Case Fine) :
    ¬ GenuineConflictAt cl67_2 limit c := by
  refine not_genuine_of_defeated (Or.inl ⟨graverRule, by simp [cl67_2, cl67_1], ?_⟩)
  show (if c.aggravated then 75 * c.tax else 50 * c.tax) / (if c.halved then 2 else 1) < c.zpioFine * 100 + 0
  refine Nat.lt_of_le_of_lt (Nat.div_le_self _ _) ?_
  split <;> omega

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl67_1 (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inl rfl) fun c _ => ⟨vatFine c, rfl⟩

end BihLaw.Findings.Bih3199
