import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0045: lawsuit over a breached right within one year of delivery of the decision (Zakon o radu u institucijama BiH čl. 83 st. 4–5) vs within 30 days of receipt of the final transfer decision (Pravilnik o internom premještaju čl. 13 st. 2)

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10,
32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text) and the Council
of Ministers' Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i
Hercegovine (Službeni glasnik BiH 19/12), adopted under čl. 9 st. 2 of the law. Formalized in MH-72.

An employee of a BiH institution is transferred by a decision of the head of the body (Pravilnik čl. 7
st. 1). The decision becomes final and the employee sues before the Court of BiH, claiming the
transfer breached a right from employment. The law lets the employee sue for a breach of a right from
employment (čl. 83 st. 4) and fixes the limitation at one year from delivery of the decision that
breached the right (st. 5). The rulebook requires the suit within 30 days of receipt of the final
transfer decision and never after a year from its adoption (čl. 13 st. 2). A suit on day 60 after
receipt of the final decision is in time under the law and out of time under the rulebook: the court
may hear it under the law and may not under the rulebook.

Modelling choices.
* The situation type is a suit by an employee of an institution of BiH or its bodies who is not a
  civil servant, or one expressly exempted from the civil service law (law čl. 1 st. 2 tač. a–b,
  Pravilnik čl. 2 st. 1 tač. a–b), against a decision on internal transfer. Employees of public
  enterprises and other legal persons (tač. c of both, each with 'ako (drugim) zakonom nije drugačije
  određeno') are left out of the model for both norms alike.
* Days are counted from a common origin; a year is taken as 365 days, and the witness is far from
  both ends.
* Conduct: whether the Court hears the suit on its merits (`true`) or dismisses it as late.
* The law's limitation is a permission to sue and be heard within the year; the rulebook's time limit
  is a duty to dismiss a suit filed after it.
* The absolute limitation of claims (law čl. 86, three years) is longer than both and plays no part.
-/

namespace BihLaw.Findings.Bih0045

/-- A suit before the Court of BiH against a transfer decision. Days counted from one origin. -/
structure Suit where
  /-- The employee claims the decision breached a right from employment (law čl. 83 st. 1, 4). -/
  claimsBreach : Bool
  /-- The decision is final ('konačne odluke', Pravilnik čl. 13). -/
  final : Bool
  /-- Day the decision was adopted ('dana donošenja odluke'). -/
  adopted : Nat
  /-- Day the decision was delivered ('dana dostave odluke'). -/
  delivered : Nat
  /-- Day the employee received the final decision ('dana prijema konačne odluke'). -/
  finalReceived : Nat
  /-- Day the suit was filed. -/
  filed : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12", article }

/-- Law čl. 83 st. 4: "Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede
prava iz radnog odnosa, kao i u slučaju da poslodavac nije riješio zahtjev u roku iz stava 2. ovog
člana." St. 5: "Zastarjelost nastupa u roku od jedne godine od dana dostave odluke kojom je povrijeđeno
njegovo pravo, odnosno od dana saznanja za povredu prava iz radnog odnosa."

Conditions encoded: a suit for a breach of a right from employment by a decision, filed after its
delivery and less than a year (365 days) from it. Allowed: the Court hears it. -/
def lawLimitation : Norm Suit Bool :=
  { source := lawSource "čl. 83 st. 4–5"
    scope := fun s => s.claimsBreach = true ∧ s.delivered ≤ s.filed ∧ s.filed < s.delivered + 365
    deontic := .permission fun _ heard => heard = true }

/-- Pravilnik čl. 13 st. 1: "Konačne odluke o premještajima i raspoređivanjima, … mogu se osporiti
podnošenjem tužbe Sudu Bosne i Hercegovine." St. 2: "Tužba se podnosi u roku 30 dana od dana prijema
konačne odluke o premještaju, a ne može se podnijeti nakon isteka roka u trajanju jedne godine od dana
donošenja odluke koja se osporava."

Conditions encoded: a suit against a final transfer decision. Compliant: the Court hears it only if it
was filed within 30 days of receipt of the final decision and within a year of the decision's
adoption. -/
def rulebookTimeLimit : Norm Suit Bool :=
  { source := rulebookSource "čl. 13 st. 2"
    scope := fun s => s.final = true
    deontic := .duty fun s heard =>
      heard = true → (s.filed ≤ s.finalReceived + 30 ∧ s.filed < s.adopted + 365) }

/-- Witness: a transfer decision adopted on day 0 and delivered on day 9 is not appealed (Pravilnik
čl. 7 st. 2: 15 days from receipt), so it is final; counting receipt of the final decision from the
day it became final (day 24) gives the employee the most time. The employee sues on day 92 claiming
the transfer breached a right from employment. Under the law the suit is within a year of delivery;
under the rulebook it is 68 days after receipt of the final decision, past the 30 days. -/
def witness : Suit :=
  { claimsBreach := true, final := true, adopted := 0, delivered := 9, finalReceived := 24, filed := 92 }

theorem collide : Collide lawLimitation rulebookTimeLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    true, rfl, fun h => absurd (h rfl).1 (by decide)⟩

/-- Neither norm yields to the other and their ranks differ, so neither *lex specialis* nor *lex
posterior* reaches across, and no rule reconciles them: the collision is genuine. (Law čl. 7 adds
that a decision of the Council of Ministers may not set lesser rights than the law.) -/
theorem conflict : GenuineConflict lawLimitation rulebookTimeLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which norm to apply: the law over the rulebook, in every situation both
govern. It does not reconcile them: the rulebook is unlawful where it collides. -/
theorem law_prevails (s : Suit) (ha : lawLimitation.applies s) (hb : rulebookTimeLimit.applies s) :
    Prevails lawLimitation rulebookTimeLimit s :=
  (superior_beats_posterior (a := lawLimitation) (b := rulebookTimeLimit) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0045
