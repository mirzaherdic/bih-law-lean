import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1712, cross-check (MH-1523)

Second formalization, written without reading `BihLaw.Findings.Bih1712` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1523 and the texts in `corpus/state/`.

**The texts.** Zakon o prebivalištu i boravištu državljana BiH (Službeni glasnik BiH 32/01, 56/08, 58/15):

* čl. 22 st. 1 "Odmah nakon izdavanja lične karte povratniku u njegovom prebivalištu prije sukoba, nadležni organ u
  prebivalištu prije sukoba obavještava nadležni organ u mjestu u kojem je povratnik boravio kao raseljeno lice …";
  st. 2 that body, "odmah po prijemu takve obavijesti", deregisters the returnee; st. 3 it "odmah obavještava" the
  citizen and the first body; st. 4 "Ovaj postupak će se završiti u roku od 15 dana nakon što se povratnik prijavio
  za olakšanu ponovnu prijavu."; st. 5 "Ovaj član se ne odnosi na povratnika iz inostranstva."
* čl. 18: the right to facilitated registration belongs to a returnee who deregistered or was deregistered from the
  pre-war residence before the law entered into force (čl. 19 st. 2 adds one whose pre-war residence cannot be
  established); a returnee never deregistered need not register (čl. 17).
* čl. 20 st. 1: the returnee applies "u roku od 60 dana nakon povratka", and no document but proof of identity
  and of the pre-war residence may be asked for: the card is no condition of the registration.
* čl. 3 item 9: the returnee stays one until the card is issued in the pre-war residence.

Zakon o ličnoj karti državljana BiH (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12):

* čl. 31 and čl. 32 st. 1: a returnee with a card issued under this law in the place of temporary residence
  "podnosi zahtjev za zamjenu lične karte u roku od 60 dana od dana povratka".
* čl. 16 st. 3: the body replaces the card "odmah ili najkasnije u roku od 15 dana nakon podnošenja zahtjeva".

**The defect.** Nothing obliges the returnee to apply for the card together with the registration: each has its own
60 days. If the card is applied for more than 15 days after the registration, the procedure cannot begin before its
term has ended. The duty falls on the bodies, the delay is the returnee's lawful choice, so the two application days
are the situation and what the bodies do is the conduct.

**Reading.** "Ovaj postupak" is the procedure of st. 1 to 3, which begins with the notice after the card. The term is
counted from the application for registration, as st. 4 says, not from the card.
-/

namespace BihLaw.Findings.Bih1712CrossCheck

open BihLaw

/-- A returnee to the pre-war residence. Days are counted from the return (day 0). -/
structure Situation where
  /-- a returnee from displacement within BiH, not from abroad (čl. 3 item 9, čl. 22 st. 5) -/
  returneeFromDisplacement : Bool
  /-- entitled to the facilitated registration (čl. 18, čl. 19 st. 2) -/
  facilitatedRight : Bool
  /-- holds a card issued under the law in the place of temporary residence (Zakon o ličnoj karti čl. 31) -/
  hasCardFromDisplacement : Bool
  /-- the day the person applied for the facilitated registration -/
  registrationDay : Nat
  /-- the day the person applied for the identity card -/
  cardApplicationDay : Nat

/-- What the competent bodies do, and when. -/
structure Conduct where
  /-- the identity card is replaced by the body of the pre-war residence -/
  cardIssueDay : Nat
  /-- st. 1: the notice to the body of the earlier temporary residence -/
  noticeDay : Nat
  /-- st. 2: that body deregisters the person -/
  deregistrationDay : Nat
  /-- st. 3: it informs the person and the notifying body, which ends the procedure -/
  informDay : Nat

/-- The card is issued to a person who applied for it (Zakon o ličnoj karti čl. 8 st. 1, čl. 11 st. 1, čl. 16 st. 3), so
not before the application. -/
def CardPossible (s : Situation) (c : Conduct) : Prop :=
  s.cardApplicationDay ≤ c.cardIssueDay

/-- st. 1 to 3: the notice follows the issue of the card ("nakon izdavanja lične karte"), the deregistration the
receipt of the notice, the information the deregistration. "Odmah" is not needed: only the order is used. -/
def InOrder (c : Conduct) : Prop :=
  c.cardIssueDay ≤ c.noticeDay ∧ c.noticeDay ≤ c.deregistrationDay ∧ c.deregistrationDay ≤ c.informDay

/-- st. 4: the procedure ends within 15 days after the person applied for the facilitated registration. -/
def InTime (s : Situation) (c : Conduct) : Prop :=
  c.informDay ≤ s.registrationDay + 15

/-- čl. 22 st. 4. Conditions: a returnee who was displaced within BiH (st. 1 "boravio kao raseljeno lice", st. 5),
entitled to the facilitated registration (čl. 18, čl. 19 st. 2), who applied for it within 60 days of the return
(čl. 20 st. 1), and who has a card to replace (Zakon o ličnoj karti čl. 31) and applied for the replacement within
60 days of the return (čl. 32 st. 1). The last two keep the case to a returnee who acts lawfully. No exception
is written. -/
def finishDeregistration : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15"
        article := "čl. 22 st. 4" }
    enacted := 20020127
    scope := fun s =>
      s.returneeFromDisplacement = true ∧ s.facilitatedRight = true ∧ s.hasCardFromDisplacement = true ∧
        s.registrationDay ≤ 60 ∧ s.cardApplicationDay ≤ 60
    deontic := .duty fun s c => CardPossible s c ∧ InOrder c ∧ InTime s c }

/-- In a situation the duty governs it is impossible exactly when the card is applied for more than 15 days after the
facilitated registration. Applied for by then, the bodies comply by acting on the day of the application. -/
theorem impossibleAt_iff (s : Situation) (h : finishDeregistration.applies s) :
    ImpossibleDutyAt finishDeregistration s ↔ s.registrationDay + 15 < s.cardApplicationDay := by
  constructor
  · intro ⟨_, hu⟩
    refine Nat.lt_of_not_le fun hle => ?_
    exact hu ⟨s.cardApplicationDay, s.cardApplicationDay, s.cardApplicationDay, s.cardApplicationDay⟩
      ⟨Nat.le_refl _, ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩, hle⟩
  · intro hlt
    refine ⟨h, ?_⟩
    intro c ⟨h1, ⟨h2, h3, h4⟩, h5⟩
    simp only [CardPossible, InTime] at h1 h5
    omega

/-- A returnee from displacement within BiH who applies for the facilitated registration on day 1 after the return and
for the replacement of the card on day 50, both within the 60 days. -/
def witness : Situation :=
  { returneeFromDisplacement := true, facilitatedRight := true, hasCardFromDisplacement := true
    registrationDay := 1, cardApplicationDay := 50 }

theorem witness_applies : finishDeregistration.applies witness :=
  ⟨by simp [finishDeregistration, witness], fun _ h => by cases h⟩

/-- The 15 days end on day 16; the card can be issued on day 50 at the earliest, 34 days later, and the procedure
cannot begin before. No conduct of the bodies complies. -/
theorem defect : ImpossibleDuty finishDeregistration :=
  ⟨witness, (impossibleAt_iff witness witness_applies).2 (by decide)⟩

end BihLaw.Findings.Bih1712CrossCheck
