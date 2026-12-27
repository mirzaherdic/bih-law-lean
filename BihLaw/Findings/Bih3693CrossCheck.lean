import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-3693, cross-check (MH-2530)

Second formalization, written without reading `BihLaw.Findings.Bih3693` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2530 and the text in
`corpus/brcko/zakon-o-stecaju/` (the official consolidated
text 18/25).

**The texts** (Zakon o stečaju, Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)):

* čl. 131 st. 3: "Ako stečajni dužnik u vrijeme otvaranja stečajnog postupka nije stupio u posjed nepokretnosti,
  stečajni upravnik i druga strana mogu da odustanu od ugovora."
* čl. 131 st. 5: "Svaka strana dužna je da u roku od 15 dana od dana zaključivanja ugovora obavijesti drugu stranu
  da li namjerava odustati od ugovora, a ako to ne uradi, gubi pravo na odustanak od ugovora."
* čl. 131 st. 1 (the contract the article is about): "Zakup nepokretnosti u koju je stečajni dužnik ušao kao
  zakupoprimac".
* čl. 2 tač. 7: "stečajni dužnik je pravno lice ili dužnik pojedinac nad kojim je otvoren i vodi se stečajni
  postupak"; čl. 2 tač. 14: "stečajni upravnik je organ stečajnog postupka".
* čl. 73 st. 1: "Stečajni sudija imenuje stečajnog upravnika rješenjem o otvaranju stečajnog postupka."
* čl. 110: "Otvaranjem stečajnog postupka prava stečajnog dužnika da upravlja i raspolaže imovinom koja pripada
  stečajnoj masi … prelaze na stečajnog upravnika."
* čl. 13 st. 2: the time limits of the act are preclusive ("Rokovi propisani ovim zakonom su prekluzivni").

**Who is bound.** "Svaka strana" are the two sides st. 3 gives the right to: the trustee and the other party to the
lease (the landlord). Each must notify the other.

**What complying means.** A notice given to the other side no later than the 15th day after the conclusion of the
lease. What is possible: the notice says whether the side intends to use the right of st. 3. That right exists only if
bankruptcy is opened with the tenant out of possession (st. 3), and the trustee, who gives one of the notices and
receives the other, is appointed only by the decision opening it (čl. 73 st. 1). So neither notice can be given before
the day of opening.

**The defect.** When bankruptcy is opened more than 15 days after the conclusion of the lease, the last day has
passed before the notice can first be given (`impossibleAt_iff`: exactly then). The class of the claim, a lease of
1 February and an opening on 1 March, is one case (`defect`), for either side (`defect_other_party`).

**Limits.** The duty can be met if bankruptcy is opened within the 15 days (`meetable_when_opened_in_time`), so the
rule is not dead. Two readings are not taken, and on each the duty could be met: 15 days from the opening
(`from_opening_meetable`), which the drafter probably meant and which čl. 124 st. 2 writes for the general right of
choice ("u roku 15 dana od dana otvaranja stečajnog postupka"), but which st. 5 does not say; and a notice given in
advance, before any bankruptcy, by the parties to the lease (`advance_notice_meetable`), which st. 3 does not support,
since it gives the right to the trustee, not to the tenant, and only for a bankruptcy that has been opened.
No exception to st. 5 is written in the act: čl. 132 bars the landlord's termination for two other reasons, and čl. 124
regulates the choice between performance and non-performance, not the withdrawal of čl. 131.
-/

namespace BihLaw.Findings.Bih3693CrossCheck

open BihLaw

/-- The two sides of st. 3: "stečajni upravnik i druga strana". -/
inductive Side where
  | trustee
  | otherParty
  deriving DecidableEq

/-- Days are calendar days on one count (1 = 1 January of the year of the lease, not a leap year). -/
structure Situation where
  side : Side
  /-- the contract is a lease of an immovable -/
  leaseOfImmovable : Bool
  /-- the bankruptcy debtor entered into it as the tenant ("kao zakupoprimac") -/
  debtorIsTenant : Bool
  /-- "dan zaključivanja ugovora" -/
  concludedDay : Nat
  /-- the day bankruptcy is opened over the tenant -/
  openedDay : Nat
  /-- the tenant had entered into possession by the opening -/
  inPossessionAtOpening : Bool

structure Conduct where
  /-- the side tells the other whether it intends to withdraw -/
  notifies : Bool
  noticeDay : Nat

def zs (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o stečaju",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)",
    article }

/-- The right of čl. 131 st. 3 arises: a lease of an immovable concluded by the later bankrupt as tenant, before the
opening (the contract exists "u vrijeme otvaranja"), the tenant not in possession at the opening. -/
def RightArises (s : Situation) : Prop :=
  s.leaseOfImmovable = true ∧ s.debtorIsTenant = true ∧ s.concludedDay ≤ s.openedDay ∧
    s.inPossessionAtOpening = false

/-- A notice on or after day `first` and at the latest 15 days after day `start`. -/
def NoticeBetween (first start : Situation → Nat) (s : Situation) (c : Conduct) : Prop :=
  c.notifies = true ∧ first s ≤ c.noticeDay ∧ c.noticeDay ≤ start s + 15

/-- A duty of the shape of st. 5, given the first possible day of the notice and the day the 15 days run from. -/
def dutyWith (first start : Situation → Nat) : Norm Situation Conduct :=
  { source := zs "čl. 131 st. 5"
    scope := RightArises
    deontic := .duty (NoticeBetween first start) }

/-- čl. 131 st. 5 as written: "Svaka strana dužna je da u roku od 15 dana od dana zaključivanja ugovora obavijesti
drugu stranu da li namjerava odustati od ugovora". Conditions: those of the right of st. 3 the notice is about, for
either side. The notice is possible from the opening (st. 3; čl. 73 st. 1). -/
def duty : Norm Situation Conduct :=
  dutyWith Situation.openedDay Situation.concludedDay

/-- A lease of 1 February (day 32), bankruptcy opened on 1 March (day 60), the tenant not in possession. -/
def witness (side : Side) : Situation :=
  { side, leaseOfImmovable := true, debtorIsTenant := true, concludedDay := 32, openedDay := 60,
    inPossessionAtOpening := false }

/-- Where the right arises, the duty cannot be met exactly when bankruptcy is opened after the 15 days. -/
theorem impossibleAt_iff (s : Situation) (h : RightArises s) :
    ImpossibleDutyAt duty s ↔ s.concludedDay + 15 < s.openedDay := by
  constructor
  · intro hi
    apply Nat.lt_of_not_le
    intro hle
    exact hi.2 ⟨true, s.openedDay⟩ ⟨rfl, Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨⟨h, fun _ he => by cases he⟩, ?_⟩
    intro c ⟨_, h1, h2⟩
    exact absurd (Nat.le_trans h1 h2) (Nat.not_le_of_lt hlt)

theorem impossibleAt_witness (side : Side) : ImpossibleDutyAt duty (witness side) :=
  (impossibleAt_iff _ ⟨rfl, rfl, by show 32 ≤ 60; decide, rfl⟩).2 (by show 32 + 15 < 60; decide)

/-- The trustee, appointed on 1 March, owed the landlord the notice by 16 February: an impossible duty. The case falls
under st. 5 because the tenant of a lease concluded before the opening was not in possession when it came. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness .trustee, impossibleAt_witness .trustee⟩

/-- The landlord too: on 16 February there was no right of withdrawal and no trustee to notify. -/
theorem defect_other_party : ImpossibleDutyAt duty (witness .otherParty) :=
  impossibleAt_witness .otherParty

/-- Bankruptcy opened within 15 days of the lease: the duty can be met. -/
theorem meetable_when_opened_in_time (s : Situation) (h : RightArises s)
    (ht : s.openedDay ≤ s.concludedDay + 15) : ¬ ImpossibleDutyAt duty s :=
  fun hi => absurd ((impossibleAt_iff s h).1 hi) (Nat.not_lt_of_le ht)

/-- Reading not taken: 15 days from the opening. -/
theorem from_opening_meetable :
    ¬ ImpossibleDuty (dutyWith Situation.openedDay Situation.openedDay) :=
  not_impossibleDuty_of_meetable (compliant := NoticeBetween Situation.openedDay Situation.openedDay) rfl
    fun s _ => ⟨⟨true, s.openedDay⟩, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- Reading not taken: a notice in advance, from the conclusion of the lease on. -/
theorem advance_notice_meetable :
    ¬ ImpossibleDuty (dutyWith Situation.concludedDay Situation.concludedDay) :=
  not_impossibleDuty_of_meetable (compliant := NoticeBetween Situation.concludedDay Situation.concludedDay) rfl
    fun s _ => ⟨⟨true, s.concludedDay⟩, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih3693CrossCheck
