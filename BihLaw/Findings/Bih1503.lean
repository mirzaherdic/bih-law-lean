import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1503: Remarks on the inspection record lodged on the fourth or fifth day in Zapadnohercegovački kanton: deemed not made (Zakon o inspekcijama čl. 129 st. 2, 5) vs in time and to be considered (FBiH Zakon o inspekcijama čl. 112 st. 2, 5; čl. 114 st. 2)

Formalized in MH-1062. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 129 st. 2: 'Primjedbe se stavljaju istovremeno sa sačinjavanjem zapisnika, ili u slučaju iz članka 128. ovog Zakona u roku od tri
dana od dana prijema zapisnika.' St. 5: 'Ako ovlaštena osoba ne stavi primjedbe na zapisnik u roku iz stavka (2) ovog članka, niti da
pismenu izjavu da nema primjedbi, smatra se da nema primjedbi na zapisnik, a županijski inspektor tu činjenicu konstatira u zapisniku.'

ZI čl. 112 st. 2: 'Primjedbe se stavljaju istovremeno sa sačinjavanjem zapisnika, a u slučaju iz člana 110. st. 2) i 3) ovog zakona u roku
pet dana od dana prijema zapisnika.' St. 5 deems that there are none only after that period. Čl. 114 st. 2: 'Inspektor će razmotriti
primjedbe na zapisnik o izvršenom inspekcijskom nadzoru i, prema potrebi, upotpuniti inspekcijske radnje na koje se primjedbe odnose.'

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

**When the period runs.** ZIŽ čl. 128 st. 2 is the record finished later in the office. ZI čl. 112 st. 2 cites čl. 110 st. 2 and 3; the
matching case (the record finished in the office, a copy handed over) stands in čl. 111 st. 2 and 3, so the reference looks like a slip.
As printed, it includes the separate records of several inspectors of different fields (čl. 110 st. 2, second sentence). The federal norm
is given here only where **both** are met, so the result does not depend on how the reference is read; this can only shrink its scope.
The same two periods stand in the twin provisions on an absent responsible person ('ima pravo izjasniti se'): ZIŽ čl. 116 st. 2, three
days; ZI čl. 103 st. 2, five.

**Kind.** Recorded as a permission conflict. The provisions tell the inspector what to do with remarks that have arrived: treat them as
not made and write that in the record, or consider them. Two duties on one act.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1503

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

/-- Remarks that an inspected person lodges on the record of an inspection. -/
structure Remarks where
  /-- The inspection was made by an inspector of the Županijska uprava. -/
  cantonalInspector : Bool
  /-- The inspector applied federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- A complex inspection: the record was finished later in the office and then received (ZIŽ čl. 128 st. 2; ZI čl. 111 st. 2, 3). -/
  finishedInOffice : Bool
  /-- Several inspectors of different fields inspected together, each making a separate record (ZIŽ čl. 127 st. 2; ZI čl. 110 st. 2). -/
  separateRecords : Bool
  /-- Days from the day the record was received to the day the remarks were lodged. -/
  day : Nat
  deriving Repr

/-- What the inspector does with the remarks. -/
inductive Handling where
  /-- Considers them as remarks made in time. -/
  | considered
  /-- Takes it that there are no remarks and writes so in the record. -/
  | deemedNone
  deriving DecidableEq, Repr

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZIŽ čl. 129 st. 5 with st. 2 (quoted above). Conditions: a cantonal inspector's record finished in the office (čl. 128), remarks
after the third day from its receipt, so not 'u roku iz stavka (2)'. Compliant: there are deemed to be no remarks. -/
def lateAfterThree : Norm Remarks Handling :=
  { source := zizSource "čl. 129 st. 5"
    scope := fun r => r.cantonalInspector = true ∧ r.finishedInOffice = true ∧ 3 < r.day
    deontic := .duty fun _ h => h = .deemedNone }

/-- ZI čl. 114 st. 2 with čl. 112 st. 2 (quoted above). Conditions: part VII binds the inspector; the case of the later period (both
readings of the reference met); remarks within five days of receipt. Compliant: the inspector considers them. -/
def inTimeForFive (ρ : Reading) : Norm Remarks Handling :=
  { source := ziSource "čl. 112 st. 2, čl. 114 st. 2"
    scope := fun r => (r.cantonalInspector = true → ρ.Binds r.underFederalOrStateLaw) ∧ r.finishedInOffice = true ∧
      r.separateRecords = true ∧ r.day ≤ 5
    deontic := .duty fun _ h => h = .considered }

/-- Every case of the fourth or fifth day in which part VII binds the cantonal inspector. -/
theorem collide_of (ρ : Reading) (r : Remarks) (hc : r.cantonalInspector = true) (hb : ρ.Binds r.underFederalOrStateLaw)
    (ho : r.finishedInOffice = true) (hs : r.separateRecords = true) (h3 : 3 < r.day) (h5 : r.day ≤ 5) :
    Collide lateAfterThree (inTimeForFive ρ) r :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, ho, h3⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => hb, ho, hs, h5⟩,
    fun _ ⟨h1, h2⟩ => Handling.noConfusion (h1.symm.trans h2)⟩

/-- Two cantonal inspectors of different fields inspect a company in Široki Brijeg together, one of them under a federal law, and
finish their separate records in the office. The company receives that record on a Monday and sends remarks on Friday, the fourth day. -/
def witness : Remarks :=
  { cantonalInspector := true, underFederalOrStateLaw := true, finishedInOffice := true, separateRecords := true, day := 4 }

/-- Under ZIŽ čl. 129 the witness's remarks came after the three days, and the inspector must record that there are none; under ZI
čl. 112 and 114 they came within the five days, and the inspector must consider them. -/
theorem conflict : GenuineConflict lateAfterThree (inTimeForFive .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict lateAfterThree (inTimeForFive .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (r : Remarks) : ¬ Collide lateAfterThree (inTimeForFive .federalOnly) r :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

/-- Control: remarks within three days are in time under both. -/
theorem no_collision_three_days (ρ : Reading) (r : Remarks) (h : r.day ≤ 3) : ¬ Collide lateAfterThree (inTimeForFive ρ) r :=
  fun ⟨ha, _, _⟩ => Nat.not_lt_of_le h ha.1.2.2

end BihLaw.Findings.Bih1503
