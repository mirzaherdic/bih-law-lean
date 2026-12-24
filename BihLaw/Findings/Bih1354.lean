import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1354: appeal of an employee (namještenik) in Unsko-sanski kanton against a decision on rights and duties from employment: eight days (USK čl. 28 st. 4, 84 st. 1) vs 15 (FBiH Zakon o namještenicima čl. 16 st. 1)

Formalized in MH-1010. "USK" is the Zakon o državnoj službi u Unsko-sanskom kantonu, "ZN" the FBiH Zakon o namještenicima u organima
državne službe.

USK:
* čl. 28 st. 4: against a decision on rights and duties from employment (st. 1, 2) 'državni službenik ima pravo u roku od osam dana od
  dana prijema rješenja izjaviti žalbu Odboru državne službe za žalbe Federacije Bosne i Hercegovine … ako za pojedina pitanja ovim
  Zakonom nije određen drugi rok'.
* čl. 84 st. 1: the provisions on civil servants 'koje se odnose na dužnosti i prava … i druge odgovarajuće odredbe, primjenjuju se i na
  namještenike …, ako ovim Zakonom nije drugačije propisano'.
* Other periods: čl. 53 st. 2 (end of employment, 15 days), 60 st. 5 (severe breach, 15), 60 st. 6 (light breach, no period, to the
  Disciplinary Commission), 62 st. 3 (suspension, three), 65 st. 4 (damage, 15); čl. 74 st. 4 (admission, eight days).

ZN:
* čl. 16 st. 1: against such a decision (čl. 15 st. 2) 'namještenik ima pravo da u roku od 15 dana od dana prijema rješenja izjavi žalbu
  Odboru državne službe za žalbe …, ako ovim Zakonom nije drugačije određeno'.
* Other rules: čl. 26 (admission, eight days), 59 (discipline, to the second-instance commission), 68 (suspension, eight days, to that
  commission), 71 st. 3 (end of employment, 15 days). Čl. 69 st. 2 leaves damage to the Zakon o državnoj službi.

FBiH Zakon o upravnom postupku: the first-instance body examines whether an appeal is in time and rejects one that is not (čl. 231 st. 1,
2). USK čl. 28 st. 3 and ZN čl. 15 st. 3 apply that law to making and serving the decisions on staff, and neither act has other rules on
receiving an appeal. So the head who gave the decision is the first to apply either period; the appellate body follows (st. 4).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one appeal by an employee, with the matter of the decision and the day of the appeal; the conduct is whether the
  appeal is taken as filed in time. Both laws send it to the same Board.
* Čl. 84 st. 1 takes in čl. 28: 'dužnosti i prava' are the words of the heading of the chapter it stands in ('Dužnosti i prava državnih
  službenika'), and the part on employees has no other rule on this appeal.
* 'Ako … ovim Zakonom nije određen drugi rok' and 'ako ovim Zakonom nije drugačije određeno' point to other provisions of the same act,
  so they are exceptions, not a clause giving way to the other law.
* The claim is limited to the canton's own administration bodies (USK čl. 1). For cities, municipalities and other services USK čl. 93
  applies the law only 'ako posebnim zakonom nije drugačije propisano', so there it may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1354

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- What the decision under appeal is about. -/
inductive Matter where
  /-- leave, pay, assignment, appraisal and any other right or duty from employment without a rule of its own -/
  | general
  | admission
  | suspension
  | discipline
  | damage
  | endOfEmployment
  deriving DecidableEq, Repr

/-- An appeal against a decision of the head of the body. -/
structure Appeal where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- The appellant is a 'namještenik'. -/
  employee : Bool
  matter : Matter
  /-- Days from the receipt of the decision to the appeal. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Whether the appeal is taken as filed in time or rejected as late. -/
structure Handling where
  inTime : Bool
  deriving DecidableEq, Repr

/-- USK čl. 53 st. 2, 60 st. 5–6, 62 st. 3, 65 st. 4, 74 st. 4: the matters with a rule of their own. -/
def cantonalOther : Exception Appeal :=
  { source := uskSource "čl. 53 st. 2, 60 st. 5–6, 62 st. 3, 65 st. 4, 74 st. 4", holds := fun a => a.matter ≠ .general }

/-- USK čl. 28 st. 4 through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; the matters with another period as an exception. Compliant: the appeal is in time
exactly when filed within eight days of receipt. -/
def cantonal : Norm Appeal Handling :=
  { source := uskSource "čl. 28 st. 4"
    enacted := 20170816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true
    exceptions := [cantonalOther]
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 8 }

/-- ZN čl. 26, 59, 68, 69 st. 2, 71 st. 3: the matters with a rule of their own. -/
def federalOther : Exception Appeal :=
  { source := znSource "čl. 26, 59, 68, 69 st. 2, 71 st. 3", holds := fun a => a.matter ≠ .general }

/-- ZN čl. 16 st. 1 with čl. 1 and 15 st. 2 (quoted above).

Conditions encoded: a body of the canton; an employee; the matters with another rule as an exception. Compliant: the
appeal is in time exactly when filed within 15 days of receipt. -/
def federal : Norm Appeal Handling :=
  { source := znSource "čl. 16 st. 1"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true
    exceptions := [federalOther]
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 15 }

theorem applies_cantonal {a : Appeal} (hs : cantonal.scope a) (hm : a.matter = .general) : cantonal.applies a :=
  ⟨hs, by simp [cantonal, cantonalOther, hm]⟩

theorem applies_federal {a : Appeal} (hs : federal.scope a) (hm : a.matter = .general) : federal.applies a :=
  ⟨hs, by simp [federal, federalOther, hm]⟩

/-- Every appeal of an employee in a general matter from day 9 to day 15 collides. -/
theorem collide (a : Appeal) (hs : cantonal.scope a) (hm : a.matter = .general) (hlo : 8 < a.day) (hhi : a.day ≤ 15) :
    Collide cantonal federal a :=
  ⟨applies_cantonal hs hm, applies_federal hs hm,
    fun _ ⟨hc, hf⟩ => absurd (hc.1 (hf.2 hhi)) (Nat.not_le_of_lt hlo)⟩

/-- Witness: an employee of a cantonal ministry appeals on day 10 against a decision refusing leave. -/
def witness : Appeal := { cantonalBody := true, employee := true, matter := .general, day := 10 }

/-- In the witness the appeal is late under the cantonal law and in time under ZN; it cannot be both rejected and heard. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl⟩ rfl (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an appeal within eight days is in time under both. -/
theorem no_collision_within_eight (a : Appeal) (h : a.day ≤ 8) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨true⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => Nat.le_trans h (by decide), fun _ => rfl⟩⟩

/-- Control: in the matters with a period of their own (here the end of employment) these two articles do not meet. -/
theorem no_collision_end_of_employment (a : Appeal) (h : a.matter = .endOfEmployment) : ¬ Collide cantonal federal a :=
  not_collide_of_defeated_left ⟨cantonalOther, List.Mem.head _, by simp [cantonalOther, h]⟩

end BihLaw.Findings.Bih1354
