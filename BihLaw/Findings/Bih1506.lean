import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1506: Appeal against an inspector's decision to sell seized goods in Zapadnohercegovački kanton: allowed (Zakon o inspekcijama čl. 149 st. 2) vs not allowed (FBiH Zakon o inspekcijama čl. 131 st. 2)

Formalized in MH-1062. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 149 st. 1: 'Privremeno oduzeta roba prodaje se nakon konačnosti i izvršnosti prekršajnog naloga ili pravomoćnosti sudske odluke
kojom je subjekt nadzora od kojeg su privremeno oduzeti roba ili predmeti proglašen krivim za počinjeni prekršaj.' St. 2: 'O prodaji
privremeno oduzete robe županijski inspektor donosi rješenje protiv kojeg se može izjaviti žalba. Žalba ne odlaže izvršenje rješenja.'

ZI čl. 131 st. 1: 'Privremeno oduzeti predmet prekršaja, koji nije podložan brzom kvarenju i čiji promet nije zabranjen, prodaje se nakon
pravomoćnosti sudske odluke ili konačnosti i izvršnosti prekršajnog naloga kojima je izrečena zaštitna mjera oduzimanja robe ili predmeta
prekršaja.' St. 2: 'O prodaji privremeno oduzetog predmeta prekršaja inspektor donosi rješenje protiv kojeg se ne može izjaviti žalba.'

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

**ZUP** (2/98, 48/99, 61/22) čl. 222 st. 2 leaves the right of appeal against decisions 'koja se donose na osnovu zakona kantona' to the
canton's law. The witness's goods were seized under a federal law, so the sale carries out supervision of that law; for goods seized
under a cantonal law the canton's rule has that support, and the clash is weaker. If the sale decision is taken to rest on ZIŽ čl. 149
alone whatever law was breached, that support reaches the witness too; ZI čl. 131, the later and special federal law, still forbids the
appeal, and the ZUP does not say that it yields. The doubt is written in the finding.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1506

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

/-- An inspector's decision to sell goods seized for a misdemeanour ('predmet prekršaja'). -/
structure Sale where
  cantonalInspector : Bool
  /-- The goods were seized while applying federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- The goods spoil quickly (ZI čl. 130, 131 st. 1; ZIŽ čl. 147). -/
  perishable : Bool
  /-- Trade in the goods is banned (ZI čl. 131 st. 1; ZIŽ čl. 148). -/
  tradeBanned : Bool
  /-- A final court decision, or a final and enforceable misdemeanour order, finds the inspected person guilty (ZIŽ čl. 149 st. 1). -/
  finalGuilt : Bool
  /-- That decision or order imposes the protective measure of seizure of the goods (ZI čl. 131 st. 1). -/
  seizureImposed : Bool
  deriving Repr

/-- Whether the inspected person appeals against the decision, the appeal being admitted. -/
inductive Remedy where
  | appeal
  | none
  deriving DecidableEq, Repr

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZIŽ čl. 149 st. 2 with st. 1 (quoted above). Conditions: a cantonal inspector's decision to sell seized goods after the final finding
of guilt; perishable and banned goods have their own articles (čl. 147, 148). Allowed: an appeal. -/
def appealAllowed : Norm Sale Remedy :=
  { source := zizSource "čl. 149 st. 2"
    scope := fun s => s.cantonalInspector = true ∧ s.finalGuilt = true ∧ s.perishable = false ∧ s.tradeBanned = false
    deontic := .permission fun _ r => r = .appeal }

/-- ZI čl. 131 st. 2 with st. 1 (quoted above). Conditions: part VII binds the inspector; goods that neither spoil quickly nor are banned
from trade; the protective measure of seizure is final. Compliant: no appeal. -/
def noAppeal (ρ : Reading) : Norm Sale Remedy :=
  { source := ziSource "čl. 131 st. 2"
    scope := fun s => (s.cantonalInspector = true → ρ.Binds s.underFederalOrStateLaw) ∧ s.perishable = false ∧
      s.tradeBanned = false ∧ s.finalGuilt = true ∧ s.seizureImposed = true
    deontic := .duty fun _ r => r ≠ .appeal }

/-- Every such sale for which part VII binds the cantonal inspector. -/
theorem collide_of (ρ : Reading) (s : Sale) (hc : s.cantonalInspector = true) (hb : ρ.Binds s.underFederalOrStateLaw)
    (hp : s.perishable = false) (ht : s.tradeBanned = false) (hg : s.finalGuilt = true) (hz : s.seizureImposed = true) :
    Collide appealAllowed (noAppeal ρ) s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hg, hp, ht⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => hb, hp, ht, hg, hz⟩,
    .appeal, rfl, fun h => h rfl⟩

/-- A cantonal inspector seizes tools from a trader while applying a federal law. The court's decision finding the trader guilty and
imposing the seizure becomes final, and the inspector decides to sell the tools. -/
def witness : Sale :=
  { cantonalInspector := true, underFederalOrStateLaw := true, perishable := false, tradeBanned := false, finalGuilt := true,
    seizureImposed := true }

/-- ZIŽ čl. 149 st. 2 lets the trader appeal against the witness's decision; ZI čl. 131 st. 2 forbids an appeal against it. -/
theorem conflict : GenuineConflict appealAllowed (noAppeal .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict appealAllowed (noAppeal .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (s : Sale) : ¬ Collide appealAllowed (noAppeal .federalOnly) s :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

end BihLaw.Findings.Bih1506
