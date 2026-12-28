import BihLaw.Findings.Bih2811

/-!
# BIH-2812: fine for a broadcaster who is a natural person up to 150.000 or 300.000 KM (state Zakon o komunikacijama čl. 46 st. 3 tač. d) vs at most 10.000 or 20.000 KM (state Zakon o prekršajima čl. 19 st. 3 and 5): no genuine conflict

Formalized in MH-2681. **Rejected**, for the reason of BIH-2811; the quotes, the regime of the Agency's fines and the decision AP 4275/11 are in
`BihLaw/Findings/Bih2811.lean`.

* ZKom čl. 2 st. 2 tač. c: 'Emiter označava pravno ili fizičko lice koje se bavi emitiranjem'. Čl. 46 names no class of offender.
* ZP čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati novčana kazna u najvećem iznosu od
  20.000,00 KM, …'

The fine in AP 4275/11 was imposed on a legal person; the Court's reason (the ZKom is *lex specialis* for holders of a licence) does not turn on that.
-/

namespace BihLaw.Findings.Bih2812

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2811

/-- ZP čl. 19 st. 5 read alone. Conditions: an individual carrying on an independent business; a fine laid down by a law. -/
def traderCeilingAlone : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 5"
    enacted := 20070612
    scope := fun c => c.offender = .trader ∧ c.breach ≠ .otherRegulation
    exceptions := [taxException]
    deontic := .duty fun _ f => f ≤ km 20000 }

/-- ZP čl. 19 st. 5 as read here. -/
def traderCeiling : Norm Case Fine :=
  { traderCeilingAlone with exceptions := [agencyRegime, taxException] }

/-- **Rejection**, against both paragraphs. -/
theorem not_genuine : ¬ GenuineConflict cl46 ceiling ∧ ¬ GenuineConflict cl46 traderCeiling :=
  ⟨Bih2811.not_genuine, not_genuine_of_regime (fun _ h => h) (by simp [traderCeiling])⟩

/-! ## The reading not taken: the ZP reaches these fines -/

/-- A person who runs a radio station, not as a business, and breaches the licence for the first time. -/
def witness : Case := { offender := .natural, breach := .communications, repeated := false, taxOrCustoms := false }

/-- Control: a fine of 50.000 KM is within čl. 46 and above the 10.000 KM of st. 3. -/
theorem conflict_if_misdemeanour_law_applies : GenuineConflict cl46 ceilingAlone :=
  genuine_of_earlier_special (c := witness)
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      ⟨fun h => Breach.noConfusion h, by simp [ceilingAlone, traderException, taxException, witness]⟩,
      km 50000, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) narrower

/-- Čl. 46 for those who broadcast as an independent business. -/
def cl46Trader : Norm Case Fine :=
  { cl46 with scope := fun c => c.offender = .trader ∧ c.breach = .communications }

/-- Control: the same against st. 5, class against class. -/
theorem conflict_trader_if_misdemeanour_law_applies : GenuineConflict cl46Trader traderCeilingAlone :=
  genuine_of_earlier_special (c := { witness with offender := .trader })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨⟨rfl, fun h => Breach.noConfusion h⟩, by simp [traderCeilingAlone, taxException, witness]⟩,
      km 50000, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ h => ⟨h.1, fun he => Breach.noConfusion (h.2.symm.trans he)⟩,
      { witness with offender := .trader, breach := .otherLaw }, ⟨rfl, fun h => Breach.noConfusion h⟩, fun h => Breach.noConfusion h.2⟩

end BihLaw.Findings.Bih2812
