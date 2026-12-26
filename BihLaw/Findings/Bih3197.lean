import BihLaw.Findings.Bih3196

/-!
# BIH-3197: fine for a sole trader who obstructs the Indirect Taxation Authority: 2 % of turnover, from 10.000 to 500.000 KM (state Zakon o postupku indirektnog oporezivanja čl. 121 st. 4) vs at most 20.000 KM (state Zakon o prekršajima čl. 19 st. 5)

Formalized in MH-2201. The situation type, both laws' texts ("ZPIO", "ZP"), their dates and priority, and the reading that čl. 19 reaches the power to
fine under an older law are in `BihLaw.Findings.Bih3196`; the norm of čl. 121 st. 4 is the same one (`cl121`).

**A sole trader is an offender of ZPIO čl. 121**: čl. 106 st. 1 names the persons of čl. 18, and čl. 18 st. 1 says 'Obveznici su fizička i pravna lica i
drugi subjekti koji nemaju svojstvo pravnog lica'. Čl. 121 st. 4 makes no difference between them.

**St. 5, not st. 6.** ZP čl. 19 st. 6 allows more only for a fine measured by the duty due or by the value of the goods; turnover is neither. If st. 6 took
every tax fine, the ceiling would be 200.000 KM and the collision would begin at a turnover above 10.000.000 KM instead of 1.000.000 KM
(`conflict_if_st6_for_all_tax_fines`).
-/

namespace BihLaw.Findings.Bih3197

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3196

/-- A sole trader with a turnover of 1.500.000 KM in the previous year who obstructs the Authority. -/
def witness : Case := { offender := .trader, provision := .obstruction, turnover := 1500000 }

theorem collide_at_witness : Collide cl121 traderCeiling witness :=
  ⟨⟨rfl, by simp [cl121, excusedException, witness]⟩,
    ⟨⟨rfl, fun h => Provision.noConfusion h⟩,
      by simp [traderCeiling, dutyMeasuredException, witness, Provision.dutyMeasured]⟩,
    fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩

/-- Čl. 121 for sole traders alone. The conditions of the whole article cross with those of ZP čl. 19 st. 5 (a company falls under čl. 121 only), but the
rule compared is the fine of a trader: čl. 121 st. 4 lays one down for each kind of offender. The result does not rest on this
(`conflict_whole_article`, `conflict_by_class`). -/
def cl121Trader : Norm Case Fine :=
  { cl121 with scope := fun c => c.offender = .trader ∧ c.provision = .obstruction }

theorem collide_trader : Collide cl121Trader traderCeiling witness :=
  ⟨⟨⟨rfl, rfl⟩, collide_at_witness.1.2⟩, collide_at_witness.2⟩

/-- The witness in words: a sole trader with a turnover of 1.500.000 KM in the previous year does not let the Authority's officers into the premises
(ZPIO čl. 121 st. 3 tač. d). Čl. 121 st. 4 fixes the fine at 30.000 KM; under ZP čl. 19 st. 5 a law may lay down at most 20.000 KM for an individual in
independent business. No amount honours both. -/
theorem conflict : GenuineConflict cl121Trader traderCeiling :=
  genuine_of_earlier_special collide_trader rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ h => ⟨h.1, fun he => Provision.noConfusion (h.2.symm.trans he)⟩,
      { witness with provision := .otherLaw }, ⟨rfl, fun h => Provision.noConfusion h⟩, fun h => Provision.noConfusion h.2⟩

/-- The result does not rest on taking čl. 121 trader by trader. Compared whole, čl. 121 is not narrower than ZP čl. 19 st. 5 (it covers companies too), but its
law's clause (čl. 2 st. 2) still points to it and *posterior* to ZP: neither is settled. -/
theorem conflict_whole_article : GenuineConflict cl121 traderCeiling :=
  ⟨witness, collide_at_witness,
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- ZP čl. 19 st. 3 and 5 read as one rule with a figure for each class of offender. -/
def ceilingByClass : Norm Case Fine :=
  { ceiling with
    source := zpSource "čl. 19 st. 3 i 5"
    exceptions := [dutyMeasuredException]
    deontic := .duty fun c f => f ≤ km (if c.offender = .trader then 20000 else Bih2396.greatest c.offender) }

/-- Against that rule the whole of čl. 121 is the narrower norm, without its clause. -/
theorem conflict_by_class : GenuineConflict cl121 ceilingByClass :=
  genuine_of_earlier_special (s := witness)
    ⟨collide_at_witness.1, ⟨fun h => Provision.noConfusion h,
      by simp [ceilingByClass, dutyMeasuredException, witness, Provision.dutyMeasured]⟩, fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide) narrower

/-- On st. 6 for every tax fine: a trader with a turnover of 15.000.000 KM is fined 300.000 KM, above 200.000 KM. -/
theorem conflict_if_st6_for_all_tax_fines : GenuineConflict cl121 taxCeilingAll :=
  genuine_of_earlier_special (s := { witness with turnover := 15000000 })
    ⟨⟨rfl, by simp [cl121, excusedException, witness]⟩, Norm.applies_of_no_exceptions rfl rfl, fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun c h => by
        have h' : c.provision = .obstruction := h
        show c.provision.isTax = true
        rw [h']; rfl,
      { witness with provision := .otherTaxMeasured }, rfl, fun h => Provision.noConfusion h⟩

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl121Trader (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inl rfl) fun c _ => ⟨turnoverFine c.turnover, rfl⟩

end BihLaw.Findings.Bih3197
