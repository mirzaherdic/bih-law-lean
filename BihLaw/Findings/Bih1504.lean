import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1504: When a cantonal inspector's document sent by registered post in Zapadnohercegovački kanton counts as served: after eight working days (Zakon o inspekcijama čl. 170c) vs after five working days (FBiH Zakon o inspekcijama čl. 135)

Formalized in MH-1062. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 170c (inserted by 12/25): 'Kada se dostava pismena vrši putem operatera poštanskog prometa, smatrat će se da je dostava pismena,
osim prekršajnog naloga i zahtjeva za pokretanje prekršajnog postupka, izvršena po isteku osam radnih dana od upućivanja pismena
preporučeno na adresu sjedišta pravne osobe iz sudskog registra ili adresu registra prebivališta ili boravišta za odgovornu fizičku osobu.'

ZI čl. 135: 'Kada se dostava pismena vrši putem pošte, smatrat će se da je dostavljanje izvršeno po isteku pet radnih dana po upućivanju
pismena preporučeno na adresu sjedišta pravnog lica iz sudskog registra ili adresu registra prebivališta ili boravišta za fizičko lice.'

**Does ZI part VII bind the cantonal inspector?** Decided once for MH-1036 (MH-1062; `documentation/leads/mh-1036-zzh-inspections.md`):
yes, where an article says 'inspektor' without a level (`Reading.bothLevels`).
* ZI čl. 1 lists 'jedinstveni postupak inspekcijskog nadzora u Federaciji BiH' beside, not under, the supervision 'iz nadležnosti
  federalnih organa uprave'; čl. 2 tač. 2 defines 'inspektor' without a level.
* Part VII itself counts the canton's inspector among its inspectors: čl. 107 st. 2 has the money from the sale paid to the budget of
  the 'nivoa vlasti (Federacija, kanton) zavisno od nivoa postupajućeg inspektora'. Where it means one level it says so: 'federalni
  inspektor' (čl. 88, 115, 136 st. 1, 137 st. 1), 'kantonalni inspektor' (čl. 137 st. 2).
* Against: čl. 2 tač. 1 defines 'inspekcijski organ' as the federal one, čl. 178 st. 3 ended only federal laws' rules on the procedure,
  and some articles suit only the Federal Administration (čl. 83, 129 st. 6). They limit those articles, not the word 'inspektor'.
The witness applies a federal regulation, so the conflict also holds if part VII binds the cantonal inspector only then
(`conflict_narrow`; ZI čl. 158). If it binds federal inspectors only, nothing collides (`no_collision_federal_only`).

**What collides.** Each article fixes the moment at which one posting counts as service. The inspector and the appeal body must count the
eight days for the appeal (ZIŽ čl. 152 st. 1), and all that follows, from one moment, so each article is a duty on the moment taken: the
end of the eighth, or of the fifth, working day after posting. Both laws mean by 'pismeno' every act an inspector issues in an
inspection (ZIŽ čl. 2 tač. h; ZI čl. 2 tač. 5 f). ZIŽ excepts misdemeanour orders and requests for misdemeanour proceedings; the model
follows it. The witness is a legal person served at its seat in the court register, which both name.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1504

open BihLaw.Patterns

/-- Whom the articles of ZI part VII bind where they say 'inspektor' without a level (see the module's comment). -/
inductive Reading where
  /-- Federal and cantonal inspectors, whatever regulations they apply. The reading adopted. -/
  | bothLevels
  /-- Cantonal inspectors only when they apply federal regulations or those of BiH (ZI čl. 158). -/
  | cantonalUnderFederalLaw
  /-- Federal inspectors only (ZI čl. 2 tač. 1). -/
  | federalOnly
  deriving DecidableEq, Repr

/-- The reading binds a cantonal inspector who applies (`fed = true`) or does not apply federal regulations or those of BiH. -/
def Reading.Binds : Reading → Bool → Prop
  | .bothLevels, _ => True
  | .cantonalUnderFederalLaw, fed => fed = true
  | .federalOnly, _ => False

/-- A document ('pismeno') of an inspector on its way to the person it is meant for. -/
structure Posting where
  cantonalInspector : Bool
  /-- The inspector applied federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- A misdemeanour order or a request for misdemeanour proceedings (excepted by ZIŽ čl. 170c). -/
  misdemeanourDocument : Bool
  /-- Sent by registered post to a legal person at its seat in the court register. -/
  registeredToSeat : Bool
  deriving Repr

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZIŽ čl. 170c (quoted above). Conditions: a cantonal inspector's document, not a misdemeanour one, posted registered to the seat of
a legal person. Compliant: service is taken to be done at the end of eight working days from posting. -/
def servedAfterEight : Norm Posting (Qty .workingDay) :=
  { source := zizSource "čl. 170c"
    scope := fun p => p.cantonalInspector = true ∧ p.misdemeanourDocument = false ∧ p.registeredToSeat = true
    deontic := .duty fun _ d => d = workingDays 8 }

/-- ZI čl. 135 (quoted above). Conditions: part VII binds the inspector; a document posted registered to the seat of a legal person.
Compliant: service is taken to be done at the end of five working days from posting. -/
def servedAfterFive (ρ : Reading) : Norm Posting (Qty .workingDay) :=
  { source := ziSource "čl. 135"
    scope := fun p => (p.cantonalInspector = true → ρ.Binds p.underFederalOrStateLaw) ∧ p.registeredToSeat = true
    deontic := .duty fun _ d => d = workingDays 5 }

/-- Every such posting for which part VII binds the cantonal inspector. -/
theorem collide_of (ρ : Reading) (p : Posting) (hc : p.cantonalInspector = true) (hb : ρ.Binds p.underFederalOrStateLaw)
    (hm : p.misdemeanourDocument = false) (hr : p.registeredToSeat = true) :
    Collide servedAfterEight (servedAfterFive ρ) p :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hm, hr⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => hb, hr⟩,
    fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- A cantonal inspector orders a measure under a federal law and posts the decision, registered, to the company's seat in the court
register. -/
def witness : Posting :=
  { cantonalInspector := true, underFederalOrStateLaw := true, misdemeanourDocument := false, registeredToSeat := true }

/-- The witness's decision counts as served at the end of the eighth working day under ZIŽ čl. 170c and of the fifth under ZI čl. 135;
the period for the appeal cannot run from both. -/
theorem conflict : GenuineConflict servedAfterEight (servedAfterFive .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict servedAfterEight (servedAfterFive .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (p : Posting) : ¬ Collide servedAfterEight (servedAfterFive .federalOnly) p :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

/-- Control: a misdemeanour order is outside ZIŽ čl. 170c. -/
theorem no_collision_misdemeanour (ρ : Reading) (p : Posting) (h : p.misdemeanourDocument = true) :
    ¬ Collide servedAfterEight (servedAfterFive ρ) p :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.1)

end BihLaw.Findings.Bih1504
