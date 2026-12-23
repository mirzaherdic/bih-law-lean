import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0652: further appeal against the Ministry's decision on a location information (ZP Zakon o prostornom uređenju i građenju čl. 70 st. 5) vs no appeal against a second-instance decision (FBiH Zakon o upravnom postupku čl. 11 st. 4)

* Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24;
  6/16 with the amending laws applied by hand in MH-163, no official consolidated text exists), čl. 64 st. 4, čl. 65
  st. 1–2, čl. 70 st. 3–5.
* Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), čl. 1 st. 1–2, čl. 2, čl. 11 st. 4.

Formalized in MH-728; the twin of BIH-0651.

Modelling choices.
* Situation: a decision (rješenje) in an administrative matter. Conduct: the step taken against it.
* Čl. 70 st. 5 says 'Protiv Rješenja Ministarstva' without naming the instance, so its `scope` names none. The instance
  follows from the act: the preconditions are determined by the city/municipal service (čl. 65 st. 1: "Preduvjete za
  odobravanje planirane promjene u prostoru utvrđuje nadležna gradska/općinska služba"; in the cases of st. 2 too, the
  Ministry giving only an opinion; the Federal Ministry's cases are another body's), so the Ministry decides on a
  location information only on the appeal of čl. 70 st. 3. This is `OnlyOnAppeal`, used in `everywhere`; the
  conflict needs only that the witness is such a decision.
* The decision is one in an administrative matter: the act calls it 'Rješenje' and opens an appeal against it (čl. 70
  st. 3–5), and the service must decide the request within 8 days (čl. 64 st. 4).
* ZUP čl. 2 (only a special federal law may differ) is an `Exception` of čl. 11 st. 4; a cantonal law is not one.
* Priority: two legal orders, neither norm yielding to the other.
-/

namespace BihLaw.Findings.Bih0652

open BihLaw

/-- Who made the decision. -/
inductive Body where
  /-- 'nadležna gradska/općinska služba' -/
  | municipalService
  /-- the canton's 'Ministarstvo' -/
  | ministry
  /-- 'drugostupanjsko Povjerenstvo Županije Posavske' -/
  | commission
  | other
  deriving DecidableEq

/-- A decision against which a party considers a remedy. -/
structure Decision where
  /-- The decision is on a 'lokacijska informacija' (the subject of čl. 70). -/
  onLocationInformation : Bool
  madeBy : Body
  /-- It was made on an appeal, 'u drugom stupnju'. -/
  secondInstance : Bool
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

/-- Čl. 70 st. 5: "Protiv Rješenja Ministarstva može se izjaviti žalba drugostupanjskom Povjerenstvu Županije
Posavske."

Conditions encoded: a decision on a location information, made by the Ministry. The paragraph names neither the
instance nor the appellant. Allows: the appeal. -/
def furtherAppeal : Norm Decision Step :=
  { source := zp "čl. 70 st. 5"
    enacted := 20160726
    scope := fun d => d.onLocationInformation = true ∧ d.madeBy = .ministry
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

/-- Čl. 65 st. 1 and čl. 70 st. 3: the Ministry decides on a location information only on an appeal. -/
def OnlyOnAppeal (d : Decision) : Prop :=
  d.onLocationInformation = true → d.madeBy = .ministry → d.secondInstance = true

/-- The Ministry's decision dismissing a party's appeal against the location information a service issued. -/
def witness : Decision :=
  { onLocationInformation := true, madeBy := .ministry, secondInstance := true, underZup := true,
    federalLawDiffers := false }

theorem collide : Collide furtherAppeal noFurtherAppeal witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .appeal, rfl, fun h => h rfl⟩
  intro e he
  cases he with
  | head => exact Bool.noConfusion
  | tail _ h => cases h

/-- The witness in words: a party appeals to the Ministry against the location information a municipal service issued
(čl. 70 st. 3); the Ministry dismisses the appeal. The decision is the Ministry's, so čl. 70 st. 5 allows an appeal to
the Commission; it was made in the second instance by an administrative body of a canton, and no special federal law
regulates the appeal, so ZUP čl. 11 st. 4 allows none. Two legal orders, neither norm yielding to the other: no
reconciling rule decides. -/
theorem conflict : GenuineConflict furtherAppeal noFurtherAppeal :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [furtherAppeal, noFurtherAppeal, zp, zup]) (fun h => h) (fun h => h)⟩

/-- Since the Ministry decides only on appeal, every decision čl. 70 st. 5 covers (under the ZUP, no special federal
law) is such a case. -/
theorem everywhere (d : Decision) (h : furtherAppeal.scope d) (ho : OnlyOnAppeal d) (hz : d.underZup = true)
    (hf : d.federalLawDiffers = false) : Collide furtherAppeal noFurtherAppeal d := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨hz, ho h.1 h.2⟩, ?_⟩, .appeal, rfl, fun h => h rfl⟩
  intro e he
  cases he with
  | head => intro (h' : d.federalLawDiffers = true); rw [hf] at h'; cases h'
  | tail _ h => cases h

end BihLaw.Findings.Bih0652
