import BihLaw.Defeasible

/-!
# BIH-0389: verification of the Cantonal Hospital after an unfavourable opinion: open under the federal law (FBiH Zakon o zdravstvenoj zaštiti čl. 55–58, 100) vs barred by the cantonal rulebook, which asks for a 'pozitivno mišljenje' (USK Pravilnik o uvjetima za rad Kantonalne bolnice čl. 91 st. 2, 92 st. 1, 93 st. 1)

Formalized in MH-1503, on the permission shape of BIH-1673 (pharmacies); the federal twin is BIH-0415. MH-646 and MH-667 left the
pair unproved because the law does not say that the minister *must* find the conditions met after a negative opinion, and
because of čl. 100 st. 1. This module asks only whether the law *lets* the minister do so.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13).
* Čl. 55 st. 1: 'Zdravstvena ustanova može obavljati zdravstvenu djelatnost, ako ispunjava uslove propisane ovim zakonom, i
  to:' six items: staff; equipment; rooms; medicines; safety standards; medical waste. No opinion is among them. St. 5: an
  institution using ionizing radiation needs the state agency's approval. Čl. 244 st. 1: the safety standards apply only once
  AKAZ has defined them.
* Čl. 56 st. 1: the founder is obliged 'da priloži mišljenje o opravdanosti osnivanja'; st. 2: for hospital activity too the
  public health institute and the chamber give it; st. 4: where several chambers are competent, all of them.
* Čl. 57 st. 1: the institution may work 'ako nadležno ministarstvo zdravstva rješenjem utvrdi da su ispunjeni uslovi propisani
  zakonom'; st. 3 with čl. 53 st. 4: for a canton's hospital the cantonal minister. Čl. 58: čl. 56 and 57 apply to an extension
  or change of activity.
* Čl. 59 st. 1: such a change or extension of an institution founded by a canton 'ne može se obaviti bez saglasnosti nadležnog
  ministra zdravstva'.
* Čl. 100 st. 1: a cantonal hospital 'pored uslova predviđenih za opštu i specijalnu bolnicu, ispunjava posteljne, dijagnostičke
  i druge uslove utvrđene kantonalnim zakonom'.
* Čl. 162 st. 1 tač. 9 (private practice): 'pozitivno mišljenje nadležne komore'. Čl. 134 st. 3 (leases): 'pozitivno mišljenje'
  of the minister.
* Čl. 53 st. 7: 'Kantonalnim propisima može se bliže odrediti osnivanje zdravstvenih ustanova na primarnom nivou'.

USK Zakon o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona 12/17).
* Čl. 4 st. 1: the hospital may carry on only the activity set by the minister's ruling, 'u skladu sa osnivačkim aktom'.
* Čl. 5 st. 1: the minister sets by rulebook the conditions 'iznad nivoa opće i specijalne bolnice': space, equipment and staff;
  'posteljne, dijagnostičke i druge uvjete koje treba ispunjavati Kantonalna bolnica'; internal organisation. Čl. 7: to the
  meeting of these conditions the federal Zakon o zdravstvenoj zaštiti applies.

USK rulebook (Službeni glasnik Unsko-sanskog kantona 21/17, 24/20).
* Čl. 91 st. 1: the request is filed 'u smislu člana 57. st. 2. i 3. Zakona o zdravstvenoj zaštiti'; st. 2: with it are enclosed
  'f) pozitivno mišljenje nadležne komore izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti, g) pozitivno mišljenje
  nadležnog zavoda za javno zdravstvo izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti'.
* Čl. 92 st. 1: the commission is appointed 'po prijemu uredno dokumentiranog zahtjeva iz člana 91.'; čl. 93 st. 1: 'na osnovu
  podnijetog dokumentiranog zahtjeva' the minister rules that the conditions are met or refuses the request.

**The readings.**
* A favourable opinion is not a condition of the federal law. That law writes 'pozitivno mišljenje' where it wants one (čl. 134
  st. 3, 162 st. 1 tač. 9) and 'saglasnost' where a body has a veto (čl. 59 st. 1); čl. 56 asks for a 'mišljenje'.
* Čl. 100 st. 1 does not let the canton add it. The 'drugi uslovi' stand beside bed and diagnostic ones and are conditions the
  *hospital* meets, above those of a general or special hospital; another body's favourable view of whether the activity is
  justified is not one, and čl. 56 already governs that opinion for every hospital. The cantonal law delegates only such
  conditions (čl. 5 st. 1) and sends their verification back to the federal law (čl. 7). The rulebook lists the opinions apart
  from the 'dokazi o ispunjavanju pojedinačnih uvjeta' (st. 2 tač. c), in its section on procedure, and rests them on čl. 56,
  not on čl. 100. Čl. 53 st. 7 leaves the canton the detail of founding at the primary level only.
* The reading is a premise, not proved: `no_collision_if_condition` shows that if a favourable opinion of the chamber *were* a
  condition set under čl. 100 st. 1, nothing would collide.

Modelling choices.
* Situation: the Cantonal Hospital's request to verify an extension or change of its secondary-level activity (the hospital
  exists; tertiary care is verified by the Federal Ministry, čl. 100 st. 2). Conduct: whether the cantonal minister rules that the
  conditions are met.
* The law's norm takes the opinions of čl. 56 as enclosed, whatever they say. Several chambers' opinions count as positive only
  if all are.
-/

namespace BihLaw.Findings.Bih0389

/-- The Cantonal Hospital's request to verify an extension or change of its activity. -/
structure Request where
  /-- Staff (law čl. 55 st. 1 tač. 1). -/
  staff : Bool
  /-- Equipment (tač. 2). -/
  equipment : Bool
  /-- Rooms (tač. 3). -/
  premises : Bool
  /-- Kinds and quantities of medicines and medical devices (tač. 4). -/
  medicines : Bool
  /-- AKAZ has defined the safety standards (čl. 244 st. 1). -/
  safetyStandardsDefined : Bool
  /-- System of safety standards (tač. 5). -/
  safetyStandards : Bool
  /-- System of medical waste management (tač. 6). -/
  wasteManagement : Bool
  /-- The activity uses sources of ionizing radiation (čl. 55 st. 5). -/
  usesRadiation : Bool
  /-- It meets the radiation rules and has the state agency's approval (čl. 55 st. 5). -/
  radiationApproved : Bool
  /-- The conditions for a general and a special hospital (čl. 100 st. 1). -/
  generalAndSpecialHospital : Bool
  /-- The bed, diagnostic and other conditions of the cantonal law, with its rulebook's (čl. 100 st. 1; USK law čl. 5 st. 1). -/
  cantonalConditions : Bool
  /-- The activity accords with the founding act (USK law čl. 4 st. 1). -/
  withinFoundingAct : Bool
  /-- The minister's consent to the extension or change (čl. 59 st. 1). -/
  ministerConsents : Bool
  /-- The chamber's opinion: not enclosed, or enclosed and positive (`some true`) or negative (`some false`). -/
  chamber : Option Bool
  /-- The public health institute's opinion, likewise. -/
  institute : Option Bool
  deriving Repr

/-- The conditions for the hospital's work (čl. 55 st. 1 and 5, 100 st. 1, 244 st. 1; USK law čl. 4 st. 1, 5 st. 1). -/
def Request.MeetsConditions (r : Request) : Prop :=
  r.staff = true ∧ r.equipment = true ∧ r.premises = true ∧ r.medicines = true ∧
    (r.safetyStandardsDefined = true → r.safetyStandards = true) ∧ r.wasteManagement = true ∧
    (r.usesRadiation = true → r.radiationApproved = true) ∧ r.generalAndSpecialHospital = true ∧
    r.cantonalConditions = true ∧ r.withinFoundingAct = true

/-- The minister's ruling. -/
structure Ruling where
  /-- The ruling finds the conditions for the work met. -/
  findsConditionsMet : Bool
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

/-- Law čl. 57 st. 1 and 3 with čl. 55 st. 1 and 5, 56, 58, 59 st. 1 and 100 st. 1 (quoted above). Conditions encoded: every
condition for the hospital's work is met, the cantonal ones included; both opinions are enclosed, whatever they say; the
minister consents to the extension. Allows: the minister rules that the conditions are met. -/
def mayVerify : Norm Request Ruling :=
  { source := lawSrc "čl. 57 st. 1"
    enacted := 20100810
    scope := fun r => r.MeetsConditions ∧ r.chamber.isSome = true ∧ r.institute.isSome = true ∧ r.ministerConsents = true
    deontic := .permission fun _ c => c.findsConditionsMet = true }

/-- Rulebook čl. 91 st. 2 tač. f with čl. 92 st. 1 and 93 st. 1 (quoted above). Conditions encoded: none beyond the situation
type. Compliant: the minister rules that the conditions are met only on a request with the chamber's positive opinion. -/
def chamberPositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 91 st. 2"
    enacted := 20171208
    scope := fun _ => True
    deontic := .duty fun r c => c.findsConditionsMet = true → r.chamber = some true }

/-- Rulebook čl. 91 st. 2 tač. g, likewise for the public health institute's positive opinion. -/
def institutePositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 91 st. 2"
    enacted := 20171208
    scope := fun _ => True
    deontic := .duty fun r c => c.findsConditionsMet = true → r.institute = some true }

/-- Witness: the hospital extends its activity to a new specialty and meets every condition; the minister consents, the
institute's opinion is positive, the chamber's negative. -/
def witness : Request :=
  { staff := true, equipment := true, premises := true, medicines := true, safetyStandardsDefined := true,
    safetyStandards := true, wasteManagement := true, usesRadiation := false, radiationApproved := false,
    generalAndSpecialHospital := true, cantonalConditions := true, withinFoundingAct := true, ministerConsents := true,
    chamber := some false, institute := some true }

/-- The hospital meets every condition and the opinions are enclosed, so the federal law lets the minister say so; the chamber's
opinion is negative, so the rulebook does not. A cantonal bylaw against a federal law, neither giving way: genuine. -/
theorem conflict : GenuineConflict mayVerify chamberPositive :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [mayVerify, Request.MeetsConditions, witness]),
      Norm.applies_of_no_exceptions rfl trivial,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The second limb: the chamber's opinion is positive, the public health institute's negative. -/
theorem conflict_institute : GenuineConflict mayVerify institutePositive :=
  ⟨{ witness with chamber := some true, institute := some false },
    ⟨Norm.applies_of_no_exceptions rfl (by simp [mayVerify, Request.MeetsConditions, witness]),
      Norm.applies_of_no_exceptions rfl trivial,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after a positive opinion of the chamber nothing collides on the first limb. -/
theorem no_collision_positive (r : Request) (h : r.chamber = some true) : ¬ Collide mayVerify chamberPositive r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control, the other reading of čl. 100 st. 1: were the chamber's favourable opinion one of the 'drugi uslovi' the canton may
set (`cantonalConditions` could not hold without it), nothing would collide on the first limb. -/
theorem no_collision_if_condition (r : Request) (h : r.cantonalConditions = true → r.chamber = some true) :
    ¬ Collide mayVerify chamberPositive r :=
  fun hc => no_collision_positive r (h hc.1.1.1.2.2.2.2.2.2.2.2.1) hc

end BihLaw.Findings.Bih0389
