import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1150: Time limit for recognising a foreign higher education document in Hercegovačko-neretvanski kanton: 90 days in especially complex cases (Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava čl. 15 st. 2) vs a decision made and delivered within 60 days at the latest (FBiH Zakon o upravnom postupku čl. 216 st. 2)

Formalized in MH-931. Cantonal law ("REC"): 5/05, never amended in the corpus record. Federal law ("ZUP"): 2/98, 48/99, 61/22.

REC čl. 15 st. 1: 60 days from the request. st. 2: 'U osobito složenim postupcima visokoškolska ustanova dužna je nostrifikaciju,
odnosno ekvivalenciju okončati u roku od devedeset (90) dana od dana podnošenja zahtjeva.'

ZUP čl. 216 st. 1: 30 days where no 'poseban ispitni postupak' is needed. st. 2: 'U ostalim slučajevima kad se postupak pokreće povodom
zahtjeva stranke, … nadležni organ je dužan donijeti rješenje i dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim propisom
nije određen kraći rok.'

**ZUP binds the institution.** Recognition is decided by a 'rješenje' (REC čl. 16, 18) at a person's request, and ZUP čl. 1 st. 3 binds
'ustanove i druga pravna lica kad u obavljanju javnih ovlasti … rješavaju u upravnim stvarima'.

**ZUP does not give way.** Čl. 216 st. 2 yields only to a **shorter** period. Čl. 2 lets single questions of procedure be regulated
otherwise 'samo izuzetno, posebnim federalnim zakonom', which a cantonal law is not, and čl. 1 st. 2 has the cantons' supplementary rules of
procedure 'moraju biti sukladna ovom zakonu'. REC čl. 14 applies the ZUP 'ako ovim Zakonom nije drugačije određeno': a reservation of the
cantonal law in its own favour, not a clause by which the ZUP yields. So neither norm has `yields`, and `overrides` works only inside one
legal order: `unsettled_of_order_ne`.

**Permission.** Two ceilings never clash as duties: an institution that decides in 60 days honours both. But čl. 15 st. 2 also tells the
institution that it is in time until the 90th day; that is its only effect beside st. 1. It is formalized as that permission.

Other choices.
* Conduct: the day on which the decision is made and the day on which it is delivered, counted from the request. The request is in order when
  filed, so both periods start that day.
* 'osobito složeni postupci' is an open term; the theorem supposes it determined. That a case is especially complex means that it cannot be
  decided without an examination, but the model keeps that as a separate fact (`needsExamination`): st. 1 of čl. 216 would only be stricter.
* Only institutions of higher education: for school documents the Ministry decides (REC čl. 6 st. 1), and čl. 15 gives it no period; the
  special commission of čl. 7 st. 2 is not named in čl. 15.
* REC čl. 17 (a certificate for conditional enrolment when the procedure cannot end in time) does not extend either period.
* No stay of the procedure (a preliminary question) is at issue: `stayed`.
-/

namespace BihLaw.Findings.Bih1150

/-- A request in order for recognition of a foreign document, in Hercegovačko-neretvanski kanton. -/
structure Request where
  /-- The document concerns higher education and an institution of higher education decides (REC čl. 6 st. 2, čl. 7 st. 1). -/
  beforeInstitution : Bool
  /-- A special examination procedure is needed before the decision (ZUP čl. 216 st. 1 a contrario). -/
  needsExamination : Bool
  /-- The procedure is stayed, for example for a preliminary question. -/
  stayed : Bool
  deriving Repr

/-- When the institution acts, in days from the filing of the request. -/
structure Timing where
  decided : Nat
  delivered : Nat
  /-- A decision is delivered on or after the day it is made. -/
  order : decided ≤ delivered

def recSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/05", article }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 216 st. 2" }

/-- REC čl. 15 st. 2. -/
def especiallyComplex : OpenTerm Request :=
  { term := "osobito složenim postupcima"
    source := recSource "čl. 15 st. 2"
    decidedBy := "the higher education institution that conducts the procedure, on appeal the Ministry (čl. 18)"
    why := "the law does not say what makes a procedure especially complex" }

/-- REC čl. 15 st. 2 (quoted above). Conditions: an institution of higher education decides; the procedure is especially complex; it is not
stayed. Allowed: ending the procedure up to the 90th day. -/
def ninetyDays : Norm Request Timing :=
  { source := recSource "čl. 15 st. 2"
    scope := fun r => r.beforeInstitution = true ∧ especiallyComplex.Holds r ∧ r.stayed = false
    deontic := .permission fun _ t => t.decided ≤ 90 }


/-- ZUP čl. 216 st. 2 with čl. 1 st. 3 (quoted above). Conditions: a procedure on a party's request before an institution with public powers;
an examination is needed (otherwise st. 1); no stay. No shorter period of a special regulation applies. Compliant: the decision is made and
delivered by the 60th day. -/
def sixtyDays : Norm Request Timing :=
  { source := zupSource
    scope := fun r => r.beforeInstitution = true ∧ r.needsExamination = true ∧ r.stayed = false
    deontic := .duty fun _ t => t.decided ≤ 60 ∧ t.delivered ≤ 60 }

/-- A graduate from Mostar asks a faculty in Mostar on 1 March to recognise a diploma from abroad whose programme has no counterpart, so that
experts must compare it. -/
def witness : Request := { beforeInstitution := true, needsExamination := true, stayed := false }

/-- The faculty decides and delivers on 20 May, the 80th day. -/
def day80 : Timing := ⟨80, 80, Nat.le_refl _⟩

/-- If the procedure is especially complex, the decision of the 80th day is in time under REC čl. 15 st. 2 and late under ZUP čl. 216 st. 2,
under which the party could already appeal as if refused (st. 3). -/
theorem conflict (h : Determined [especiallyComplex] witness) : GenuineConflict ninetyDays sixtyDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_cons_self ..), rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, day80,
    (by decide : (80 : Nat) ≤ 90), fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Every decision after the 60th and up to the 90th day is allowed by the one and late under the other. -/
theorem gap (r : Request) (t : Timing) (h60 : 60 < t.decided) (h90 : t.decided ≤ 90) :
    (∀ p, ninetyDays.deontic = .permission p → p r t) ∧ (∀ q, sixtyDays.deontic = .duty q → ¬ q r t) := by
  refine ⟨fun p hp => ?_, fun q hq => ?_⟩
  · cases hp; exact h90
  · cases hq; exact fun hc => absurd hc.1 (Nat.not_le_of_lt h60)

/-- Control: a decision made and delivered by the 60th day honours both. -/
theorem in_time_for_both (t : Timing) (h : t.delivered ≤ 60) : t.decided ≤ 90 ∧ t.decided ≤ 60 ∧ t.delivered ≤ 60 := by
  have := t.order
  omega

/-- Control: where no examination is needed, čl. 216 st. 2 does not govern (st. 1 does, with 30 days). -/
theorem apart_without_examination (r : Request) (h : r.needsExamination = false) : ¬ Collide ninetyDays sixtyDays r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih1150
