import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0651: further appeal against the Ministry's second-instance decision on an urban planning consent (ZP Zakon o prostornom uređenju i građenju čl. 78 st. 3) vs no appeal against a second-instance decision (FBiH Zakon o upravnom postupku čl. 11 st. 4)

* Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24;
  6/16 with the amending laws applied by hand in MH-163, no official consolidated text exists), čl. 78 st. 1–4,
  čl. 71 st. 1–2.
* Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), čl. 1 st. 1–2, čl. 2, čl. 11 st. 4.

Formalized in MH-728.

Modelling choices.
* Situation: a decision (rješenje) in an administrative matter and the person who would appeal against it.
* Conduct: the step taken against the decision: a further appeal, an administrative dispute, or none.
* A provision that an appeal 'nije dopuštena' forbids lodging it (the body rejects it as inadmissible), so it is a
  duty whose compliant steps are all but the appeal.
* ZUP čl. 2 lets only a special federal law regulate a question of procedure differently: it is an `Exception` of
  čl. 11 st. 4. A cantonal law is not one ('posebnim federalnim zakonom'); čl. 1 st. 2 lets cantonal bodies only add
  rules 'koja moraju biti sukladna ovom zakonu'.
* Priority: two legal orders. Čl. 11 st. 4 has no 'ako zakonom nije drugačije određeno' and čl. 78 st. 3 names no other
  law, so neither yields. That the canton must keep to the federal law in this field may name the norm to apply; it
  does not make the collision none.
-/

namespace BihLaw.Findings.Bih0651

open BihLaw

/-- Who made the decision. -/
inductive Body where
  /-- 'nadležna gradska/općinska služba' -/
  | municipalService
  /-- the canton's 'Ministarstvo' -/
  | ministry
  /-- 'Drugostupanjsko upravno Povjerenstvo Vlade Županije Posavske' -/
  | commission
  | other
  deriving DecidableEq

/-- A decision and its addressee. -/
structure Decision where
  /-- The decision is on an 'urbanistička suglasnost' (čl. 71 st. 1). -/
  onPlanningConsent : Bool
  madeBy : Body
  /-- It was made on an appeal, 'u drugostupanjskom postupku' / 'u drugom stupnju'. -/
  secondInstance : Bool
  /-- The person is the 'podnosilac zahtjeva – investitor'. -/
  byApplicantInvestor : Bool
  /-- The body is one of ZUP čl. 1 st. 1 and decides in an 'upravna stvar' on a party's rights, duties or legal
  interests. -/
  underZup : Bool
  /-- A special federal law regulates the right of appeal in the field differently (ZUP čl. 2). -/
  federalLawDiffers : Bool

/-- The step taken against the decision. -/
inductive Step where
  | appeal
  | administrativeDispute
  | none
  deriving DecidableEq

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 78 st. 3: "Protiv rješenja donesenih u drugostupanjskom postupku od strane Ministarstva, podnosilac zahtjeva –
investitor može izjaviti žalbu drugostupanjskom upravnom Povjerenstvu Vlade Županije Posavske."

Conditions encoded: a decision on an urban planning consent (the article's subject, 'Žalba na rješenje o
urbanističkoj suglasnosti'), made by the Ministry, in the second instance (on the appeal of st. 1), and the applicant
investor as appellant. Allows: the appeal. -/
def furtherAppeal : Norm Decision Step :=
  { source := zp "čl. 78 st. 3"
    enacted := 20160726
    scope := fun d => d.onPlanningConsent = true ∧ d.madeBy = .ministry ∧ d.secondInstance = true ∧
      d.byApplicantInvestor = true
    deontic := .permission fun _ c => c = .appeal }

/-- Čl. 11 st. 4: "Protiv rješenja donesenog u drugom stupnju žalba nije dopuštena."

Conditions encoded: a body and matter under the act (čl. 1 st. 1: "Po ovom zakonu dužni su postupati … organi uprave
kantona, kao i gradske i općinske službe za upravu … kad u upravnim stvarima, neposredno primjenjujući propise,
rješavaju o pravima, obavezama ili pravnim interesima građana, pravnih lica ili drugih stranaka"), a decision made in
the second instance. Exception, čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno,
posebnim federalnim zakonom, urediti drukčije nego što su uređena ovim zakonom". Compliant: every step but an appeal. -/
def noFurtherAppeal : Norm Decision Step :=
  { source := zup "čl. 11 st. 4"
    scope := fun d => d.underZup = true ∧ d.secondInstance = true
    exceptions := [{ source := zup "čl. 2", holds := fun d => d.federalLawDiffers = true }]
    deontic := .duty fun _ c => c ≠ .appeal }

/-- The Ministry's decision dismissing the investor's appeal against a municipal service's refusal of the consent. -/
def witness : Decision :=
  { onPlanningConsent := true, madeBy := .ministry, secondInstance := true, byApplicantInvestor := true,
    underZup := true, federalLawDiffers := false }

theorem collide : Collide furtherAppeal noFurtherAppeal witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .appeal, rfl, fun h => h rfl⟩
  intro e he
  cases he with
  | head => exact Bool.noConfusion
  | tail _ h => cases h

/-- The witness in words: a municipal service refuses an investor's request for an urban planning consent; the
investor appeals to the Ministry (čl. 78 st. 1), which dismisses the appeal. That decision was made by the Ministry in
the second instance, so čl. 78 st. 3 allows the investor to appeal to the Government's Commission. The Ministry is an
administrative body of a canton deciding an administrative matter (čl. 71 st. 1: the consent 'je upravni akt'; st. 2:
the procedure follows the ZUP), and no special federal law regulates the appeal, so ZUP čl. 11 st. 4 allows no appeal.
Two legal orders, neither norm yielding to the other: no reconciling rule decides. -/
theorem conflict : GenuineConflict furtherAppeal noFurtherAppeal :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [furtherAppeal, noFurtherAppeal, zp, zup]) (fun h => h) (fun h => h)⟩

/-- Every decision čl. 78 st. 3 covers, made under the ZUP and with no special federal law, is such a case: the
paragraph has no application the ZUP leaves open. -/
theorem everywhere (d : Decision) (h : furtherAppeal.scope d) (hz : d.underZup = true)
    (hf : d.federalLawDiffers = false) : Collide furtherAppeal noFurtherAppeal d := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨hz, h.2.2.1⟩, ?_⟩, .appeal, rfl, fun h => h rfl⟩
  intro e he
  cases he with
  | head => intro (h' : d.federalLawDiffers = true); rw [hf] at h'; cases h'
  | tail _ h => cases h

end BihLaw.Findings.Bih0651
