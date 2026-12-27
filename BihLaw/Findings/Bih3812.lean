import BihLaw.Defects

/-!
# BIH-3812: 40 % of each sex (state Zakon o ravnopravnosti spolova čl. 20 st. 1, 2) in a municipal election commission of three (Izborni zakon čl. 2.12 st. 1)

Formalized in MH-2482. Result: no impossible duty.

* ZRS čl. 20 st. 1: public bodies 'osigurat će i promovirati ravnopravnu zastupljenost spolova'; st. 2: at least 40 %, read as the share of the less represented sex (BIH-3811).
* Izborni zakon čl. 2.12 st. 1: 'Općinska izborna komisija sastoji se od tri, pet ili sedam članova.'
* Izborni zakon čl. 2.14 st. 1: 'Sastav izbornih komisija osigurava zastupljenost polova u skladu sa Zakonom o ravnopravnosti polova u Bosni i Hercegovini … osim ako se izborna
  komisija sastoji od tri člana kada ravnopravna zastupljenost postoji u slučaju kada je jedan od polova zastupljen s 1/3 od ukupnog broja članova.'

The candidate overlooked čl. 2.14. It is an express exception for exactly this body, in a law of the same rank that cites the ZRS with its text of 32/10 and is therefore later.
One woman or one man among three meets it. Without it the duty could not be met (`impossible_without_exception`).
-/

namespace BihLaw.Findings.Bih3812

/-- A municipal election commission to be appointed, with the number of members the Central Election Commission has set (čl. 2.12 st. 2). -/
structure Commission where
  size : Nat
  deriving Repr

/-- The members the council appoints. -/
structure Appointed where
  men : Nat
  women : Nat
  deriving Repr

/-- As many members as were set (čl. 2.12 st. 2), each sex with at least `num`/`den` of them. -/
def Shares (num den : Nat) (s : Commission) (c : Appointed) : Prop :=
  c.men + c.women = s.size ∧ num * s.size ≤ den * c.men ∧ num * s.size ≤ den * c.women

def izborniSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := "čl. 2.14 st. 1" }

/-- 'Od tri, pet ili sedam članova' (čl. 2.12 st. 1). -/
def Size (s : Commission) : Prop := s.size = 3 ∨ s.size = 5 ∨ s.size = 7

/-- 'Osim ako se izborna komisija sastoji od tri člana' (čl. 2.14 st. 1). -/
def threeMembers : Exception Commission :=
  { source := izborniSource, holds := fun s => s.size = 3 }

/-- ZRS čl. 20 st. 1 and 2 for a commission: 40 % of each sex, with a list of exceptions. -/
def fortyPercentWith (es : List (Exception Commission)) : Norm Commission Appointed :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 20 st. 1 i 2" }
    scope := Size
    exceptions := es
    deontic := .duty (Shares 40 100) }

/-- The duty as the law in force has it. -/
def fortyPercent : Norm Commission Appointed := fortyPercentWith [threeMembers]

/-- Izborni zakon čl. 2.14 st. 1, second half: in a commission of three, one third. -/
def oneThird : Norm Commission Appointed :=
  { source := izborniSource
    scope := fun s => s.size = 3
    deontic := .duty (Shares 1 3) }

/-- Commissions of five (2 of 5) and seven (3 of 7) can meet 40 %; one of three is not under that figure. -/
theorem not_impossible : ¬ ImpossibleDuty fortyPercent := by
  refine not_impossibleDuty_of_meetable (compliant := Shares 40 100) rfl ?_
  intro s h
  have h3 : ¬ s.size = 3 := h.2 threeMembers (List.Mem.head _)
  rcases h.1 with hs | hs | hs
  · exact absurd hs h3
  · exact ⟨⟨3, 2⟩, by unfold Shares; rw [hs]; decide⟩
  · exact ⟨⟨4, 3⟩, by unfold Shares; rw [hs]; decide⟩

/-- What applies to three members instead can be met: one of three. -/
theorem one_third_not_impossible : ¬ ImpossibleDuty oneThird := by
  refine not_impossibleDuty_of_meetable (compliant := Shares 1 3) rfl ?_
  intro s h
  have hs : s.size = 3 := h.1
  exact ⟨⟨2, 1⟩, by unfold Shares; rw [hs]; decide⟩

/-! ## Control -/

/-- Without čl. 2.14 the council could not appoint three members with 40 % of each sex. -/
theorem impossible_without_exception : ImpossibleDuty (fortyPercentWith []) := by
  refine (impossibleDuty_iff (compliant := Shares 40 100) rfl).2
    ⟨⟨3⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  intro c h
  have h1 : c.men + c.women = 3 := h.1
  have h2 : 40 * 3 ≤ 100 * c.men := h.2.1
  have h3 : 40 * 3 ≤ 100 * c.women := h.2.2
  omega

end BihLaw.Findings.Bih3812
