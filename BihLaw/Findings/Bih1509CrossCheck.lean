import BihLaw.Defeasible

/-!
# BIH-1509, cross-check (MH-1417)

Second formalization, written without reading `BihLaw.Findings.Bih1509` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1417 and the
texts in `corpus/`.

**Canton**, čl. 117a st. 1 (12/25): "Ako postoji osnovana sumnja da subjekt nadzora obavlja djelatnost u suprotnosti sa zakonom, županijski inspektor može, radi utvrđivanja
činjeničnog stanja, izvršiti sve potrebne mjere i radnje, koristiti uslugu ili kupiti robu, bez prethodne najave i predočavanja subjektu nadzora službene iskaznice i naloga za obavljanje
inspekcijskog nadzora." St. 3: "Nakon završenog inspekcijskog nadzora iz stavka (1) …, županijski inspektor predočava subjektu nadzora službenu iskaznicu …".

**Federation**, čl. 94: "Prije početka vršenja inspekcijskog nadzora inspektor će se predstaviti subjektu nadzora uz predočenu službenu iskaznicu i značku."

**The check is the inspection itself**, not a step before it: st. 3 calls it "inspekcijski nadzor iz stavka (1)", the heading "Obavljanje inspekcijskog nadzora bez predstavljanja
subjektu nadzora", and federal čl. 3 tač. 1 counts any act establishing the facts as inspection.

**Exceptions looked for.** Federal čl. 67 st. 6 lets an inspector, in cases set by "ovim zakonom ili drugim propisom", inspect "bez učestvovanja subjekta nadzora". It concerns the
supervised person's taking part (st. 1 to 3), not the inspector's introduction; in a purchase the seller takes part, unaware. It is not read as an exception to čl. 94. Čl. 96 st. 1 dispenses
with the announcement only. No federal law in the corpus was found (by search) to let inspectors buy or use a service unidentified.

**Open term.** 'Osnovana sumnja' is for the inspector to judge, under review; the theorem takes it as a hypothesis.

**The federal law governs this inspector.** Čl. 1: the law regulates "jedinstveni postupak inspekcijskog nadzora u Federaciji BiH". Čl. 2 tač. 1 defines 'inspekcijski
organ' as a federal body, but tač. 2 defines 'inspektor' as any "državni službenik sa posebnim ovlastima i odgovornostima". Part VII, where the cited article
stands, itself speaks of the cantonal inspector (čl. 137 st. 2, čl. 139: decisions "kantonalnog inspektora" under federal or state regulations) and says 'federalni
inspektor' where it means only that one (čl. 88, čl. 136 st. 1). Čl. 28 st. 12, 47 st. 3 and 158 have cantonal inspections carry out federal regulations. The federal norm is
therefore encoded only for an inspection of the application of a **federal regulation** (`federalRegulation`), where the ground is firmest; nothing is claimed for purely cantonal
regulations. The cantonal law covers the same inspection: čl. 71 st. 1 ("nad primjenom zakona i drugih propisa"), čl. 19 tač. r ("pored nadzora nad primjenom županijskih
propisa, … i drugih propisa").

**Special inspections.** Federal čl. 168 st. 3 lets a special law differ only where inspection is organised inside another administration body; the cantonal Uprava is
a separate inspection administration (čl. 18 st. 2), so that clause is an exception (`otherBody`), not a general yielding.
-/

namespace BihLaw.Findings.Bih1509CrossCheck

open BihLaw

/-- The cantonal inspection law, 4/09 with 12/25 applied. -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The federal inspection law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- One inspection of a supervised person who trades or provides a service. -/
structure Situation where
  /-- an inspector of the Županijska uprava za inspekcijske poslove -/
  cantonalInspector : Bool
  /-- the inspection is of the application of a federal regulation -/
  federalRegulation : Bool
  /-- inspection organised inside another body, with a special law providing otherwise (federal čl. 168 st. 3) -/
  otherBody : Bool
  /-- the supervised person is known and present, in person or through staff -/
  subjectReachable : Bool
  deriving Repr, DecidableEq

/-- What the inspector does. -/
structure Conduct where
  /-- acts to establish the facts: uses the service or buys goods -/
  inspects : Bool
  /-- introduces themselves with card and badge before starting -/
  introducedBefore : Bool
  /-- shows the card once the inspection is finished (canton čl. 117a st. 3) -/
  cardAfterwards : Bool
  deriving Repr, DecidableEq

/-- Federal čl. 168 st. 3: inspection organised inside another administration body, for which a special law provides otherwise. -/
def specialLaw : Exception Situation :=
  { source := fbih "čl. 168 st. 3", holds := fun s => s.otherBody = true }

/-- Canton čl. 117a st. 1: 'osnovana sumnja'. -/
def foundedSuspicion : OpenTerm Situation :=
  { term := "osnovana sumnja"
    source := zzh "čl. 117a st. 1"
    decidedBy := "the cantonal inspector, under review on appeal and by the court"
    why := "whether what is known gives founded suspicion of unlawful business is a judgment on the evidence of each case" }

/-- Canton čl. 117a st. 1 with st. 3: on founded suspicion may inspect by purchase or use of a service without showing the card first, if it is shown afterwards. -/
def cantonal : Norm Situation Conduct :=
  { source := zzh "čl. 117a st. 1"
    enacted := 20250611
    scope := fun s => s.cantonalInspector = true ∧ s.subjectReachable = true ∧ foundedSuspicion.Holds s
    deontic := .permission fun _ c => c.inspects = true ∧ c.cardAfterwards = true }

/-- Federal čl. 94: no inspection starts before the inspector has introduced themselves with card and badge. -/
def federal : Norm Situation Conduct :=
  { source := fbih "čl. 94"
    enacted := 20140911
    scope := fun s => s.federalRegulation = true ∧ s.subjectReachable = true
    exceptions := [specialLaw]
    deontic := .duty fun _ c => c.inspects = true → c.introducedBefore = true }

/-- A cantonal inspector supervising the application of a federal law suspects that a shop sells goods without receipts and wants to buy something there as a customer. -/
def witness : Situation :=
  { cantonalInspector := true, federalRegulation := true, otherBody := false, subjectReachable := true }

/-- **If** the suspicion is founded: the canton allows the purchase with the card shown only afterwards; the Federation forbids starting without the introduction. -/
theorem conflict (h : Determined [foundedSuspicion] witness) : GenuineConflict cantonal federal :=
  ⟨witness, ⟨⟨⟨rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, by simp [cantonal]⟩,
      ⟨⟨rfl, rfl⟩, by simp [federal, specialLaw, witness]⟩,
      ⟨⟨true, false, true⟩, ⟨rfl, rfl⟩, fun hf => Bool.noConfusion (hf rfl)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without founded suspicion the cantonal permission does not govern. -/
theorem no_conflict_without_suspicion (s : Situation) (h : ¬ foundedSuspicion.Holds s) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => h hg.1.1.1.2.2

end BihLaw.Findings.Bih1509CrossCheck
