import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1713, cross-check (MH-1523)

Second formalization, written without reading `BihLaw.Findings.Bih1713` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1523 and the texts in `corpus/state/`.

**The texts.** Zakon o prebivalištu i boravištu državljana BiH (Službeni glasnik BiH 32/01, 56/08, 58/15):

* čl. 27 st. 1 "Odmah nakon izdavanja lične karte raseljenom licu u njegovom novom boravištu, nadležni organ u novom
  boravištu obavještava nadležni organ u ranijem boravištu o novom boravištu raseljenog lica."; st. 2 that body,
  "odmah po prijemu takve obavijesti", deregisters the person; st. 3 it "odmah obavještava" the person and the
  first body; st. 4 "Ovaj postupak se završava u roku od 15 dana nakon što se raseljeno lice prijavilo za olakšanu
  prijavu."; st. 5 "Ovaj član se ne odnosi na raseljeno lice čije je ranije boravište bilo u inostranstvu."
* čl. 24: a displaced person who voluntarily decides to establish a new temporary residence has the right to
  the facilitated registration; čl. 25 st. 1: the person applies "u roku od 60 dana nakon uspostave svog novog
  boravišta", and no document but proof of identity and of the earlier residence may be asked for: the card is no
  condition of the registration.
* čl. 3 item 3: a displaced person is a citizen given that or a similar status, or who applied for it.

Zakon o ličnoj karti državljana BiH (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12):

* čl. 29 st. 1 "Raseljenom licu se izdaje lična karta prema boravištu."; st. 2 "Raseljeno lice podnosi zahtjev za
  izdavanje lične karte u roku od 60 dana od dana privremenog nastanjenja." The person settles temporarily in
  the new place too (čl. 5 item 10), so the 60 days run from that day; čl. 15 st. 2 gives the same 60 days for a
  replacement after a change of temporary residence and refers to this chapter.
* čl. 11 st. 1: the body issues the card at the latest 15 days after the application.

**The defect.** Nothing obliges the person to apply for the card together with the registration: each has its own 60
days. If the card is applied for more than 15 days after the registration, the procedure cannot begin before its
term has ended. The duty falls on the bodies, the delay is the person's lawful choice, so the two application days
are the situation and what the bodies do is the conduct.

**Reading.** "Ovaj postupak" is the procedure of st. 1 to 3, which begins with the notice after the card. The term is
counted from the application for registration, as st. 4 says, not from the card.
-/

namespace BihLaw.Findings.Bih1713CrossCheck

open BihLaw

/-- A displaced person in a new temporary residence. Days are counted from the day the person settles there (day 0). -/
structure Situation where
  /-- "raseljeno lice" (čl. 3 item 3) -/
  displaced : Bool
  /-- voluntarily establishes a new temporary residence (čl. 24) -/
  voluntaryNewResidence : Bool
  /-- the earlier temporary residence was in BiH, not abroad (čl. 27 st. 5) -/
  earlierResidenceInBih : Bool
  /-- the day the person applied for the facilitated registration -/
  registrationDay : Nat
  /-- the day the person applied for the identity card -/
  cardApplicationDay : Nat

/-- What the competent bodies do, and when. -/
structure Conduct where
  /-- the identity card is issued by the body of the new temporary residence -/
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

/-- čl. 27 st. 4. Conditions: a displaced person who voluntarily establishes a new temporary residence (čl. 24), whose
earlier one was in BiH (st. 5), who applied for the facilitated registration within 60 days of establishing it
(čl. 25 st. 1) and for the card within 60 days of settling there (Zakon o ličnoj karti čl. 29 st. 2). The last
condition keeps the case to a person who acts lawfully. No exception is written. -/
def finishDeregistration : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15"
        article := "čl. 27 st. 4" }
    enacted := 20020127
    scope := fun s =>
      s.displaced = true ∧ s.voluntaryNewResidence = true ∧ s.earlierResidenceInBih = true ∧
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

/-- A displaced person who moves within BiH, applies for the facilitated registration on day 1 in the new residence and
for the card on day 50, both within the 60 days. -/
def witness : Situation :=
  { displaced := true, voluntaryNewResidence := true, earlierResidenceInBih := true
    registrationDay := 1, cardApplicationDay := 50 }

theorem witness_applies : finishDeregistration.applies witness :=
  ⟨by simp [finishDeregistration, witness], fun _ h => by cases h⟩

/-- The 15 days end on day 16; the card can be issued on day 50 at the earliest, 34 days later, and the procedure
cannot begin before. No conduct of the bodies complies. -/
theorem defect : ImpossibleDuty finishDeregistration :=
  ⟨witness, (impossibleAt_iff witness witness_applies).2 (by decide)⟩

end BihLaw.Findings.Bih1713CrossCheck
