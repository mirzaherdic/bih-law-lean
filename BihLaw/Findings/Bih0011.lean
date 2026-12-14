import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0011: nullity of every decision the party did not later accept (čl. 247 tač. 4) vs dismissing appeals against lawful decisions (čl. 221 st. 1)

Zakon o upravnom postupku Brčko distrikta BiH. čl. 247 lists the decisions that are declared null
('Ništavim se oglašava rješenje:'); its tač. 4 reads, in full, '… na koje stranka nije naknadno
izričito ili prećutno pristala'. The state (čl. 256 tač. 4) and FBiH (čl. 264 tač. 4) laws have
the same ground only for a decision issued **without the party's request**; the Brčko text lacks
that condition, and the official consolidated text (Službeni glasnik Brčko distrikta BiH 48/11)
has the same tač. 4 ('… izričito ili prešutno pristala', checked in MH-64). By čl. 248 st. 3 the
Appeal Commission is one of the two bodies that declare a decision null, ex officio and at any
time (st. 1). čl. 221 st. 1 obliges the same Commission to dismiss ('odbiti') an appeal against a
decision preceded by a properly conducted procedure that is correct and lawful, where the appeal
is unfounded; dismissing the appeal leaves the decision standing, declaring it null takes it away
with its effects (čl. 249 st. 1). They are different rulings (čl. 220 st. 3, čl. 222 st. 1).

**Why the pair is not circular.** One could say a decision falling under a ground of čl. 247 is
not 'na zakonu zasnovano', so čl. 221 st. 1 never applies to it. That holds for tač. 1–3 and 5,
which name defects of the decision itself (a court matter, a criminal act, impossible execution, a
nullity ground of another law). Tač. 4 as written names no defect of the decision: it turns on what
the party does after the decision ('naknadno'). A decision that rejects a request in exact
accordance with the substantive law and after a proper procedure is 'pravilno i na zakonu
zasnovano' whatever the party thinks of it. čl. 222 st. 1, the Commission's rule for nullity on
appeal, speaks of 'nepravilnost koja čini rješenje ništavim' committed 'u prvostepenom postupku',
which the party's later refusal is not; it does not take the case out of čl. 221 st. 1. So
`decisionLawful` below is a field of its own, not defined as "no ground of čl. 247 applies".

The missing condition is almost certainly a drafting slip ('naknadno' presupposes there was no
earlier request), but no provision of the act supplies it, and read as published the two
articles cannot both be obeyed whenever a party appeals against a lawful decision.
-/

namespace BihLaw.Findings.Bih0011

/-- An appeal against a first-instance decision, decided by the Appeal Commission. -/
structure Appeal where
  /-- The decision ('rješenje') was issued at first instance by an organ of public administration
  or an institution with public powers, so the Appeal Commission decides the appeal (čl. 210
  st. 1; the entity-law exception of st. 4 is left out). -/
  commissionDecides : Bool
  /-- The appeal is admissible, timely and lodged by an authorised person, so the Commission does
  not reject it as inadmissible but takes the case (čl. 220 st. 1–2). -/
  appealAdmissible : Bool
  /-- The procedure before the decision was properly conducted ('postupak koji je rješenju
  prethodio pravilno sproveden', čl. 221 st. 1). -/
  procedureRegular : Bool
  /-- The decision is correct and lawful ('rješenje pravilno i na zakonu zasnovano', čl. 221
  st. 1): it applies the substantive law correctly to correctly established facts. -/
  decisionLawful : Bool
  /-- The appeal is unfounded ('žalba neosnovana'): its grounds do not hold. -/
  appealUnfounded : Bool
  /-- The party has subsequently accepted the decision, expressly or tacitly ('naknadno izričito
  ili prećutno pristala', čl. 247 tač. 4). -/
  partyAccepted : Bool
  /-- The party had asked for the decision (it decides on the party's request). Not a condition
  of either article as published; kept to show that the witness is a decision issued on request,
  which the state and FBiH laws keep out of the nullity ground. -/
  issuedOnRequest : Bool
  deriving Repr

/-- What the Appeal Commission rules on the appeal (čl. 220 st. 1 and 3, čl. 222). -/
inductive Ruling where
  /-- 'odbaciti' the appeal as inadmissible, untimely or lodged by an unauthorised person. -/
  | rejectAppeal
  /-- 'odbiti' the appeal: the decision stands. -/
  | dismissAppeal
  /-- 'poništiti' the decision in whole or in part. -/
  | annul
  /-- 'izmijeniti' the decision. -/
  | modify
  /-- 'oglasiti (proglasiti) ništavim' the decision. -/
  | declareNull
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 221 st. 1: "Apelaciona komisija će odbiti žalbu kad utvrdi da je postupak koji je rješenju
prethodio pravilno sproveden i da je rješenje pravilno i na zakonu zasnovano, a žalba neosnovana."

Conditions encoded: the Commission decides the appeal (čl. 210 st. 1), the appeal is admissible
so the case is taken (čl. 220 st. 1–2), the procedure was properly conducted, the decision is
correct and lawful, and the appeal is unfounded. Compliant: the appeal is dismissed. -/
def dismissLawful : Duty Appeal Ruling :=
  { source := source "čl. 221 st. 1"
    applies := fun s => s.commissionDecides = true ∧ s.appealAdmissible = true ∧
      s.procedureRegular = true ∧ s.decisionLawful = true ∧ s.appealUnfounded = true
    compliant := fun _ r => r = .dismissAppeal }

/-- čl. 247: "Ništavim se oglašava rješenje: … 4) na koje stranka nije naknadno izričito ili
prećutno pristala;" with čl. 248 st. 3: "Rješenje oglašava ništavim organ koji ga je donio ili
Apelaciona komisija." and st. 1: "Rješenje se može u svako doba oglasiti ništavim po službenoj
dužnosti …".

Conditions encoded: the party has not subsequently accepted the decision (tač. 4, its only
condition), and the Commission holds the case on an admissible appeal (it is a body that declares
nullity, čl. 248 st. 3, at any time and ex officio, st. 1; while the appeal is before it, čl. 219
st. 1, the case is not with the first-instance body). Compliant: the decision is declared null. -/
def nullUnaccepted : Duty Appeal Ruling :=
  { source := source "čl. 247 tač. 4, čl. 248 st. 3"
    applies := fun s => s.partyAccepted = false ∧ s.commissionDecides = true ∧ s.appealAdmissible = true
    compliant := fun _ r => r = .declareNull }

/-- The witness appeal. -/
def witness : Appeal :=
  { commissionDecides := true, appealAdmissible := true, procedureRegular := true,
    decisionLawful := true, appealUnfounded := true, partyAccepted := false,
    issuedOnRequest := true }

/-- Witness: a party asks a department of the District for a permit; after a proper procedure the
department rejects the request, correctly applying the substantive law. The party appeals in time
and so has not accepted the decision. The Appeal Commission finds the procedure regular, the
decision lawful and the appeal unfounded: čl. 221 st. 1 requires it to dismiss the appeal (the
decision stands); čl. 247 tač. 4 with čl. 248 st. 3 requires the decision to be declared null.
No ruling does both. -/
theorem conflict : DutyConflict dismissLawful nullUnaccepted :=
  ⟨witness, ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩, by
    intro r ⟨h1, h2⟩
    rw [h1] at h2
    cases h2⟩

/-- Not confined to the witness: whenever čl. 221 st. 1 applies to an appeal by a party who has
not accepted the decision (lodging the appeal is itself a refusal), čl. 247 tač. 4 applies too and
no ruling honours both. So, read as published, the Commission could never dismiss such an appeal. -/
theorem conflict_whenever_party_appeals (s : Appeal) (h : dismissLawful.applies s)
    (hNotAccepted : s.partyAccepted = false) :
    nullUnaccepted.applies s ∧ ∀ r, ¬ (dismissLawful.compliant s r ∧ nullUnaccepted.compliant s r) := by
  obtain ⟨hC, hA, _, _, _⟩ := h
  refine ⟨⟨hNotAccepted, hC, hA⟩, ?_⟩
  intro r ⟨h1, h2⟩
  have e1 : r = .dismissAppeal := h1
  have e2 : r = .declareNull := h2
  rw [e1] at e2
  cases e2

/-! ## As a genuine conflict (MH-267)

The two duties as `Norm`s, unchanged (`.toNorm`), added after the cross-check
(`BihLaw.Findings.Bih0011CrossCheck`). Neither article's conditions contain the other's (čl. 221
st. 1 does not need the party's refusal, čl. 247 tač. 4 does not need a lawful decision), so *lex
specialis* orders neither; both are in one act (no *lex posterior*) and neither has a clause on
priority. -/

/-- An appeal under čl. 221 st. 1 by a party who later accepted the decision (tač. 4 does not hold). -/
def onlyDismiss : Appeal := { witness with partyAccepted := true }

/-- An appeal against an unlawful decision the party did not accept (čl. 221 st. 1 does not hold). -/
def onlyNull : Appeal := { witness with decisionLawful := false }

theorem unsettled :
    ¬ Settled dismissLawful.toNorm nullUnaccepted.toNorm ∧
      ¬ Settled nullUnaccepted.toNorm dismissLawful.toNorm := by
  constructor
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      have h : onlyDismiss.partyAccepted = false := (hp.2.2.1 onlyDismiss ⟨rfl, rfl, rfl, rfl, rfl⟩).1
      exact absurd h (by decide)
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => rcases hp with h | ⟨h, _⟩ <;> exact h
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      have h : onlyNull.decisionLawful = true := (hp.2.2.1 onlyNull ⟨rfl, rfl, rfl⟩).2.2.2.1
      exact absurd h (by decide)
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => rcases hp with h | ⟨h, _⟩ <;> exact h

/-- The collision `conflict` proves is genuine: no priority rule settles it. -/
theorem genuine : GenuineConflict dismissLawful.toNorm nullUnaccepted.toNorm := by
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled⟩

end BihLaw.Findings.Bih0011
