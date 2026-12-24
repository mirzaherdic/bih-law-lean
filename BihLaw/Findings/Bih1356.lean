import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1356: appeal of a suspended employee (namještenik) in Unsko-sanski kanton: three days, to the Appeals Board (USK čl. 62 st. 3, 84 st. 1) vs eight days, to the second-instance commission (FBiH Zakon o namještenicima čl. 68 st. 2)

Formalized in MH-1010. "USK" is the Zakon o državnoj službi u Unsko-sanskom kantonu, "ZN" the FBiH Zakon o namještenicima u organima
državne službe.

USK:
* čl. 62 st. 1: the head must suspend in the cases of tač. a–e, among them criminal proceedings for an offence in office (tač. a), for an
  offence punishable by at least five years (tač. c), and detention (tač. d). St. 3: 'protiv istog državni službenik može izjaviti žalbu
  Odboru državne službe za žalbe u roku od tri dana od dana prijema rješenja.'
* čl. 84 st. 1: the provisions on civil servants on 'krivični postupak, suspenziju' (among others) 'primjenjuju se i na namještenike …, ako
  ovim Zakonom nije drugačije propisano'. The part on employees has no rule of its own on suspension.

ZN:
* čl. 65, 66: where criminal proceedings are opened on the same facts as a disciplinary breach (čl. 64 st. 1), the head must suspend for an
  offence in office (tač. 1) or detention (tač. 2), and may for an offence punishable by at least five years (čl. 66 tač. 1).
* čl. 68 st. 2: 'Protiv rješenja iz stava 1. ovog člana namještenik ima pravo izjaviti žalbu drugostepenoj komisiji u roku od osam dana od
  dana prijema rješenja.' The cantonal Government appoints that commission for the employees of the cantonal, city and municipal bodies
  (čl. 62 st. 2).

FBiH Zakon o upravnom postupku: the first-instance body examines whether an appeal is in time and rejects one that is not (čl. 231 st. 1,
2). USK čl. 28 st. 3 and ZN čl. 15 st. 3 apply that law to making and serving the decisions on staff, and neither act has other rules on
receiving an appeal. So the head who gave the decision is the first to apply either period; the appellate body follows (st. 4).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one appeal by an employee suspended by a decision, with the grounds both laws know; the conduct is what becomes of
  the appeal: rejected as late, passed to the Board, or passed to the commission.
* Of the grounds only those common to both laws are fields; USK tač. b (corruption), the prohibitions of tač. d and tač. e, and ZN čl. 66
  tač. 2 and 3, stand in one law only and need no part in a collision.
* That an appeal does not delay the suspension is the same in both (USK čl. 62 st. 4, ZN čl. 68 st. 3).
* The claim is limited to the canton's own administration bodies (USK čl. 1). For cities, municipalities and other services USK čl. 93
  applies the law only 'ako posebnim zakonom nije drugačije propisano', so there it may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1356

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An appeal against a decision suspending an employee. -/
structure SuspensionAppeal where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- 'namještenik' -/
  employee : Bool
  /-- Criminal proceedings are open against the employee (USK čl. 62 st. 1 tač. a, c; ZN čl. 65, 66). -/
  criminalProceedings : Bool
  /-- They rest on the same facts as a disciplinary breach (ZN čl. 64 st. 1). -/
  onBreachFacts : Bool
  /-- The offence was committed in office (USK čl. 62 st. 1 tač. a, ZN čl. 65 tač. 1). -/
  offenceInOffice : Bool
  /-- The offence is punishable by at least five years (USK čl. 62 st. 1 tač. c, ZN čl. 66 tač. 1). -/
  fiveYears : Bool
  /-- The employee is in detention (USK čl. 62 st. 1 tač. d, ZN čl. 65 tač. 2). -/
  detained : Bool
  /-- Days from the receipt of the decision to the appeal. -/
  day : Nat
  deriving DecidableEq, Repr

/-- What becomes of the appeal. -/
inductive Outcome where
  | rejectedAsLate
  | passedToBoard
  | passedToCommission
  deriving DecidableEq, Repr

/-- USK čl. 62 st. 3 through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; suspended on a ground of st. 1 (tač. a, c or d). Compliant: an appeal within three
days goes to the Appeals Board, a later one is rejected. -/
def cantonal : Norm SuspensionAppeal Outcome :=
  { source := uskSource "čl. 62 st. 3"
    enacted := 20170816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true ∧
      ((a.criminalProceedings = true ∧ (a.offenceInOffice = true ∨ a.fiveYears = true)) ∨ a.detained = true)
    deontic := .duty fun a o => (a.day ≤ 3 → o = .passedToBoard) ∧ (3 < a.day → o = .rejectedAsLate) }

/-- ZN čl. 68 st. 2 with čl. 1, 62, 64 st. 1, 65 and 66 (quoted above).

Conditions encoded: a body of the canton; an employee; criminal proceedings on the facts of a disciplinary breach; an
offence in office or punishable by five years, or detention. Compliant: an appeal within eight days goes to the second-instance
commission, a later one is rejected. -/
def federal : Norm SuspensionAppeal Outcome :=
  { source := znSource "čl. 68 st. 2"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true ∧ a.criminalProceedings = true ∧ a.onBreachFacts = true ∧
      (a.offenceInOffice = true ∨ a.fiveYears = true ∨ a.detained = true)
    deontic := .duty fun a o => (a.day ≤ 8 → o = .passedToCommission) ∧ (8 < a.day → o = .rejectedAsLate) }

/-- Witness: an employee of a cantonal body is detained in proceedings for an offence in office that is also a severe breach of duty,
is suspended, and appeals on day 6. -/
def witness : SuspensionAppeal :=
  { cantonalBody := true, employee := true, criminalProceedings := true, onBreachFacts := true, offenceInOffice := true,
    fiveYears := false, detained := true, day := 6 }

/-- In the witness the appeal is late under the cantonal law; under ZN it is in time and the commission must decide it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    fun _ ⟨hc, hf⟩ => Outcome.noConfusion ((hc.2 (by decide)).symm.trans (hf.1 (by decide)))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- An appeal in time under both laws (within three days) collides too: each sends it to another body. -/
theorem collide_early (a : SuspensionAppeal) (hc : cantonal.scope a) (hf : federal.scope a) (h : a.day ≤ 3) :
    Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h1, h2⟩ => Outcome.noConfusion ((h1.1 h).symm.trans (h2.1 (Nat.le_trans h (by decide))))⟩

/-- Control: after the eighth day the appeal is late under both. -/
theorem no_collision_after_eight (a : SuspensionAppeal) (h : 8 < a.day) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc .rejectedAsLate
    ⟨⟨fun h' => absurd h' (by omega), fun _ => rfl⟩, ⟨fun h' => absurd h' (by omega), fun _ => rfl⟩⟩

end BihLaw.Findings.Bih1356
