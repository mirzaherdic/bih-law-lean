import BihLaw.Findings.Bih3196

/-!
# BIH-3198: fine for unpaid indirect tax: 100 to 150 % of the unpaid amount, 150 to 200 % for the gravest form, no ceiling (state Zakon o postupku indirektnog oporezivanja čl. 115 st. 4) vs a tax fine of at most 200.000 KM (state Zakon o prekršajima čl. 19 st. 6)

Formalized in MH-2201. The situation type, the text of ZP čl. 19, the dates and priority of both laws, and the reading that čl. 19 reaches the power to
fine under an older law are in `BihLaw.Findings.Bih3196`.

**ZPIO** (Službeni glasnik BiH 89/05, 100/13), čl. 115:
* st. 1: 'Prekršaj indirektnih poreza je cjelokupno ili djelimično nepoštovanje obaveze plaćanja obaveza po osnovu indirektnih poreza u zakonu utvrđenim
  rokovima za svaki indirektni porez, osim ako plaćanje nije prilagođeno stanju kao što je propisano u članu 104. stav (3) ovog zakona.'
* st. 3: 'b) teži prekršaj - za neplaćene iznose veće od 1.000 KM, c) teški prekršaj bez obzira na visinu neplaćenog iznosa je ako: 1) postoji
  prikrivanje, 2) postoji upotreba lažnih sredstava …, 3) postoji nepravilnost u knjigovodstvu/računovodstvu …'
* st. 4: 'b) za teži prekršaj - iznos od 100% do 150% od neplaćenog iznosa i c) za teški prekršaj - iznos od 150% do 200% od neplaćenog iznosa.'
* čl. 112: 'Obveznik indirektnih poreza dobit će umanjenje sankcije za 50% ako: …' (cooperation, no appeal, payment in time).
The same percentages stand in čl. 116 st. 4, 117 st. 4 and 119 st. 5.

**Čl. 103 st. 3 changes nothing here**: where the same unpaid tax is also an offence of the VAT law (čl. 67, 50 %), the rule with the greatest sanction
applies, and that is čl. 115.
-/

namespace BihLaw.Findings.Bih3198

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3196

/-- `p` percent of the unpaid tax (whole KM; one percent of a KM is one fening), halved where čl. 112 applies (rounded down to a fening). -/
def share (p : Nat) (c : Case) : Fine := ⟨if c.halved then p * c.tax / 2 else p * c.tax⟩

/-- ZPIO čl. 115 st. 4 tač. b (quoted above). Conditions: indirect tax not paid in time, more than 1.000 KM, none of the grounds of st. 3 tač. c.
Exception: čl. 104. The amount: 100 to 150 % of the unpaid tax, half of that under čl. 112. -/
def cl115b : Norm Case Fine :=
  { source := zpioSource "čl. 115 st. 4 tač. b"
    enacted := 20051231
    scope := fun c => c.provision = .unpaidTax ∧ 1000 < c.tax ∧ c.gravest = false
    exceptions := [excusedException]
    overrides := zpioClause
    deontic := .duty fun c f => share 100 c ≤ f ∧ f ≤ share 150 c }

/-- ZPIO čl. 115 st. 4 tač. c (quoted above). Conditions: indirect tax not paid in time, one of the grounds of st. 3 tač. c, any amount. -/
def cl115c : Norm Case Fine :=
  { source := zpioSource "čl. 115 st. 4 tač. c"
    enacted := 20051231
    scope := fun c => c.provision = .unpaidTax ∧ c.gravest = true
    exceptions := [excusedException]
    overrides := zpioClause
    deontic := .duty fun c f => share 150 c ≤ f ∧ f ≤ share 200 c }

/-- A company that did not pay 300.000 KM of indirect tax, without any ground of st. 3 tač. c, voluntary correction or reduction. -/
def witness : Case := { offender := .legal, provision := .unpaidTax, tax := 300000 }

/-- The witness in words: a company declares 300.000 KM of VAT and does not pay it in time; it hides nothing, corrects nothing of its own accord and does not
meet čl. 112 (it appeals). The offence is 'teži' and the fine at least 300.000 KM; under ZP čl. 19 st. 6 a fine measured by the tax due is at most
200.000 KM. No amount honours both. -/
theorem conflict : GenuineConflict cl115b taxCeiling :=
  genuine_of_earlier_special (s := witness)
    ⟨⟨⟨rfl, by decide, rfl⟩, by simp [cl115b, excusedException, witness]⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun f ⟨h, h'⟩ => by
        have h1 : 100 * 300000 ≤ f.val := h.1
        have h2 : f.val ≤ 200000 * 100 + 0 := h'
        omega⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun c h => by
        show c.provision.dutyMeasured = true
        rw [h.1]; rfl,
      { witness with provision := .otherTaxMeasured }, rfl, fun h => Provision.noConfusion h.1⟩

/-- The gravest form: 140.000 KM of tax hidden from the Authority; the fine is at least 210.000 KM. -/
theorem conflict_gravest : GenuineConflict cl115c taxCeiling :=
  genuine_of_earlier_special (s := { witness with tax := 140000, gravest := true })
    ⟨⟨⟨rfl, rfl⟩, by simp [cl115c, excusedException, witness]⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun f ⟨h, h'⟩ => by
        have h1 : 150 * 140000 ≤ f.val := h.1
        have h2 : f.val ≤ 200000 * 100 + 0 := h'
        omega⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun c h => by
        show c.provision.dutyMeasured = true
        rw [h.1]; rfl,
      { witness with provision := .otherTaxMeasured }, rfl, fun h => Provision.noConfusion h.1⟩

/-- Up to 200.000 KM of unpaid tax čl. 115 st. 4 tač. b leaves an amount within the limit: 100 % of the tax. -/
theorem no_collision_up_to {c : Case} (h : c.tax ≤ 200000) : ¬ Collide cl115b taxCeiling c := by
  intro ⟨_, _, hcl⟩
  refine hcl (share 100 c) ⟨⟨Nat.le_refl _, ?_⟩, ?_⟩
  · show (if c.halved then 100 * c.tax / 2 else 100 * c.tax) ≤ (if c.halved then 150 * c.tax / 2 else 150 * c.tax)
    split <;> omega
  · show (if c.halved then 100 * c.tax / 2 else 100 * c.tax) ≤ 200000 * 100 + 0
    split <;> omega

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl115b (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inl rfl) fun c _ => ⟨share 100 c, Nat.le_refl _, by
    show (if c.halved then 100 * c.tax / 2 else 100 * c.tax) ≤ (if c.halved then 150 * c.tax / 2 else 150 * c.tax)
    split <;> omega⟩

end BihLaw.Findings.Bih3198
