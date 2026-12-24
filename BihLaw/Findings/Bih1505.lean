import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1505: First fine to compel a citizen to carry out an inspector's measure in Zapadnohercegovački kanton: 200 to 1,000 KM (Zakon o inspekcijama čl. 163 st. 3) vs at most 50 DM (FBiH Zakon o upravnom postupku čl. 283 st. 3)

Formalized in MH-1062. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). "ZUP": Službene novine Federacije BiH 2/98, 48/99, 61/22 (unofficial consolidation; neither amendment touches
čl. 283). "ZI": the FBiH Zakon o inspekcijama, 73/14 with U-1/15 (19/17).

ZIŽ čl. 163 st. 1: where a measure can be carried out only by the inspected person, 'inspektor će subjektu nadzora izreći novčanu kaznu
radi prisiljavanja na izvršenje upravne mjere'. St. 2: in the amount set by the regulation under which the measure was ordered. St. 3: 'Ako
propisom iz stavka (2) ovog članka nije određen iznos novčane kazne koju može izreći inspektor, novčana kazna za fizičku osobu iznosi od
200,00 KM do 1.000,00 KM, a za pravnu osobu od 1.000,00 KM do 10.000,00 KM.'

ZUP čl. 283 st. 1 orders fines to compel an act 'koju ne može umjesto njega da izvrši druga osoba', st. 2 after a threat and a period that
passed in vain. St. 3: 'Prisilna novčana kazna koja se na osnovu stava 2. ovog člana izriče prvi put ne može biti veća od 50 DM.'

**The ZUP binds the cantonal inspector.** Čl. 1 st. 1: 'organi uprave kantona' follow it when they decide in administrative matters. Čl. 1
st. 2: the canton's supplementary rules of procedure 'moraju biti sukladna ovom zakonu'. Čl. 2: only a special **federal** law may, by way
of exception, settle a question of procedure otherwise. ZIŽ čl. 94 applies the ZUP only where cantonal law has no rule of its own; that is
the canton's clause, and the ZUP does not yield to it (no `yields` on the ZUP norm).

**Does a special federal law lift the limit?** ZI čl. 151 orders the same fine ('radi prisiljavanja na izvršenje upravne mjere') and sets no
amount itself. Čl. 165 st. 1 tač. 14, st. 2 and st. 3 set amounts for not carrying out the measure 'član 151. stav 1)': 3,000 to 15,000 KM
for a legal person, 1,000 to 3,000 KM for its responsible person, 1,000 to 1,500 KM for a natural person registered for an activity. They
are fines for a misdemeanour, but they can be read as the amounts of čl. 151, which would then be the special rule ZUP čl. 2 allows. The
model gives the ZUP norm that exception (`amountInFederalLaw`), so `conflict` does not depend on the point: for a **citizen** not
registered for an activity ZI names no amount for the first failure (čl. 166 st. 4 is about čl. 151 st. 3, a repeated one), and the ZUP limit
stays. Citizens are inspected persons under both laws (ZIŽ čl. 2 tač. d; ZI čl. 2 tač. 5 b). Without the exception the legal person's case
collides too (`conflict_legal_person`).

**DM.** The ZUP still says DM. The model counts 1 DM as 1 KM; the state Zakon o Centralnoj banci čl. 32 has 1 KM = 0,511292 euro. The
clash needs only that 50 DM is less than 200 KM.

**Priority.** Two legal orders, neither norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1505

open BihLaw.Patterns

/-- Who is inspected. -/
inductive Person where
  /-- A natural person not registered for an activity ('građani'). -/
  | citizen
  /-- A natural person registered for an activity. -/
  | registered
  | legalPerson
  deriving DecidableEq, Repr

/-- A failure to carry out an administrative measure of an inspector, in the time set. -/
structure Failure where
  cantonalInspector : Bool
  person : Person
  /-- A non-monetary duty that only the inspected person can perform (ZIŽ čl. 163 st. 1; ZUP čl. 283 st. 1). -/
  onlyInPerson : Bool
  /-- The person was threatened with the fine and the period passed in vain (ZUP čl. 283 st. 2). -/
  threatenedInVain : Bool
  /-- No compelling fine was imposed before for this duty. -/
  first : Bool
  /-- The regulation under which the measure was ordered sets the amount of the fine (ZIŽ čl. 163 st. 2). -/
  amountInRegulation : Bool
  deriving Repr

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The range of ZIŽ čl. 163 st. 3: 'za fizičku osobu … od 200,00 KM do 1.000,00 KM, a za pravnu osobu od 1.000,00 KM do
10.000,00 KM' ('od … do' read inclusive). -/
def cantonalRange : Person → Band .fening
  | .legalPerson => { lower := .atLeast (km 1000), upper := .atMost (km 10000) }
  | _ => { lower := .atLeast (km 200), upper := .atMost (km 1000) }

/-- ZIŽ čl. 163 st. 1 and 3 (quoted above). Conditions: a cantonal inspector's measure that only the inspected person can carry out, not
carried out; the regulation behind it sets no amount. Compliant: a fine in the range. -/
def fineInRange : Norm Failure (Qty .fening) :=
  { source := zizSource "čl. 163 st. 3"
    scope := fun f => f.cantonalInspector = true ∧ f.onlyInPerson = true ∧ f.amountInRegulation = false
    deontic := .duty fun f q => (cantonalRange f.person).Contains q }

/-- ZUP čl. 2 with ZI čl. 151 st. 1 and 165 st. 1 tač. 14, st. 2, 3, read as a special federal law that sets the amount: 'Pojedina pitanja
postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije nego što su uređena ovim
zakonom'. It has no amount for a citizen. -/
def amountInFederalLaw : Exception Failure :=
  { source := ziSource "čl. 151 st. 1, čl. 165 st. 1 tač. 14, st. 3"
    holds := fun f => f.person ≠ .citizen }

/-- ZUP čl. 283 st. 3 without the exception. Conditions: the first compelling fine, for a duty only the person can perform, after a
threat and a period that passed in vain. The ZUP binds federal and cantonal bodies alike (čl. 1 st. 1). Compliant: at most 50 DM. -/
def firstFineCappedPlain : Norm Failure (Qty .fening) :=
  { source := zupSource "čl. 283 st. 3"
    scope := fun f => f.onlyInPerson = true ∧ f.threatenedInVain = true ∧ f.first = true
    deontic := .duty fun _ q => q ≤ km 50 }

/-- ZUP čl. 283 st. 3 with the exception ZUP čl. 2 leaves to a special federal law. -/
def firstFineCapped : Norm Failure (Qty .fening) :=
  { firstFineCappedPlain with exceptions := [amountInFederalLaw] }

/-- No amount is in the cantonal range and at most 50 KM. -/
theorem no_amount (p : Person) (q : Qty .fening) : ¬ ((cantonalRange p).Contains q ∧ q ≤ km 50) := by
  intro ⟨h1, h2⟩
  have b : q.val ≤ 5000 := h2
  cases p
  · have a : 20000 ≤ q.val := h1.1
    omega
  · have a : 20000 ≤ q.val := h1.1
    omega
  · have a : 100000 ≤ q.val := h1.1
    omega

/-- A citizen did not carry out, in the time set and after a threat, a measure of a cantonal inspector that only they can carry out; the
regulation behind the measure sets no fine. -/
def witness : Failure :=
  { cantonalInspector := true, person := .citizen, onlyInPerson := true, threatenedInVain := true, first := true,
    amountInRegulation := false }

/-- The inspector must fine the witness at least 200 KM under ZIŽ čl. 163 st. 3 and at most 50 DM under ZUP čl. 283 st. 3. No amount
meets both. -/
theorem conflict : GenuineConflict fineInRange firstFineCapped := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, fun q => no_amount .citizen q⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [firstFineCapped, List.mem_singleton] at he
  subst he
  exact fun h => h rfl

/-- A company in the witness's place. -/
def company : Failure := { witness with person := .legalPerson }

/-- If ZI čl. 165 is not read as setting the amount, the ZUP limit reaches the company as well: at least 1,000 KM against at most 50. -/
theorem conflict_legal_person : GenuineConflict fineInRange firstFineCappedPlain :=
  ⟨company, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun q => no_amount .legalPerson q⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If it is, nothing collides for a company or a registered natural person. -/
theorem no_collision_amount_in_federal_law (f : Failure) (h : f.person ≠ .citizen) : ¬ Collide fineInRange firstFineCapped f :=
  not_collide_of_defeated_right ⟨amountInFederalLaw, List.mem_singleton_self _, h⟩

/-- Control: where the regulation behind the measure sets the amount, ZIŽ čl. 163 st. 3 does not apply. -/
theorem no_collision_amount_in_regulation (f : Failure) (h : f.amountInRegulation = true) :
    ¬ Collide fineInRange firstFineCapped f :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.2)

end BihLaw.Findings.Bih1505
