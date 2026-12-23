import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0971 (rejected): the reserve of the cantonal health insurance institute lent out as a commercial loan: only with the minister's consent (TK Zakon o Zavodu zdravstvenog osiguranja čl. 13 st. 2), a use the federal law names (FBiH Zakon o zdravstvenom osiguranju čl. 107)

Formalized in MH-888.

**Is the consent an added condition both texts allow? Yes.** The federal čl. 107 says what the reserve is for: 'služe za
osiguravanje tekuće likvidnosti, za pokriće gubitaka i mogu biti korišćena za komercijalne pozajmice'. It is a provision on
the purposes of the fund (`Reading.purposes`). It does not say who decides on a loan, or that nobody else need agree;
čl. 106 st. 2 gives the institute's board the supervision of the use, not the sole decision. The cantonal čl. 13 st. 2 does
not take the purpose away: with the minister's consent the reserve may be lent. An institute that asks for the consent, and
lends only when it has it, honours both laws (`compatible`, `loan_with_consent`). The same view was taken of the minister's
consent to contracts (čl. 14 st. 1; `documentation/leads/mh-836-tk-health-institutions.md`), and BIH-0101 and BIH-0397 were
rejected on the same ground: a text silent on a consent does not grant freedom from it.

**The other reading**, kept for the reader: if čl. 107 gave the institute a complete permission to lend, whatever anyone else
says, the cantonal ban would collide with it (`literal_genuine`). For it: the two sentences are otherwise the same, and the
federal law writes a minister's consent where it wants one (čl. 82 st. 2). Against it: that shows only that federal law
requires no consent, not that it excludes one, and the words carry no such exclusion.
-/

namespace BihLaw.Findings.Bih0971

open BihLaw

/-- What the reserve is used for. -/
inductive Purpose where
  | liquidity
  | losses
  | commercialLoan
  | other
  deriving DecidableEq, Repr

/-- The cantonal institute, whose reserve is to be used; both provisions govern every use, without further conditions. -/
structure Institute where
  deriving Repr

/-- A use of the reserve. -/
structure Use where
  purpose : Purpose
  /-- The cantonal minister of health has consented. -/
  ministerConsents : Bool
  deriving Repr

/-- What the federal čl. 107 says of commercial loans. -/
inductive Reading where
  /-- They are among the purposes the reserve may serve; how a use is decided is left open. -/
  | purposes
  /-- The institute may lend the reserve whatever other rules require. -/
  | completePermission
  deriving DecidableEq, Repr

def tkSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- TK čl. 13 st. 2: "Sredstva rezerve služe za osiguravanje tekuće likvidnosti, za pokriće gubitaka i ne mogu biti
korišćena za druge svrhe bez saglasnosti ministra zdravstva." Compliant: liquidity, losses, or the minister's consent. -/
def cantonal : Norm Institute Use :=
  { source := tkSrc "čl. 13 st. 2"
    enacted := 19991116
    scope := fun _ => True
    deontic := .duty fun _ u => u.purpose = .liquidity ∨ u.purpose = .losses ∨ u.ministerConsents = true }

/-- FBiH čl. 107: "Sredstva rezerve služe za osiguravanje tekuće likvidnosti, za pokriće gubitaka i mogu biti korišćena za
komercijalne pozajmice." On `.purposes`: the reserve is used for one of the three. On `.completePermission`: every
commercial loan is allowed. -/
def federal (r : Reading) : Norm Institute Use :=
  { source := fbihSrc "čl. 107"
    enacted := 19980102
    scope := fun _ => True
    deontic := match r with
      | .purposes => .duty fun _ u =>
          u.purpose = .liquidity ∨ u.purpose = .losses ∨ u.purpose = .commercialLoan
      | .completePermission => .permission fun _ u => u.purpose = .commercialLoan }

/-- The commercial loan the federal law names, made with the minister's consent, honours both laws. -/
theorem loan_with_consent (s : Institute) :
    ∃ u : Use, u.purpose = .commercialLoan ∧ ¬ Deontic.Clash cantonal.deontic (federal .purposes).deontic s :=
  ⟨⟨.commercialLoan, true⟩, rfl, fun h => h ⟨.commercialLoan, true⟩ ⟨Or.inr (Or.inr rfl), Or.inr (Or.inr rfl)⟩⟩

/-- The candidate is no conflict: čl. 107 names the purposes, and the consent is a further condition that leaves each of them
open. -/
theorem compatible : ¬ GenuineConflict cantonal (federal .purposes) := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨.commercialLoan, true⟩ ⟨Or.inr (Or.inr rfl), Or.inr (Or.inr rfl)⟩

/-- For the record: read as a complete permission, čl. 107 would collide with the ban for a loan without the consent. -/
theorem literal_genuine : GenuineConflict cantonal (federal .completePermission) := by
  refine ⟨⟨⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  refine ⟨⟨.commercialLoan, false⟩, rfl, ?_⟩
  intro h
  rcases h with h | h | h
  · exact Purpose.noConfusion h
  · exact Purpose.noConfusion h
  · exact Bool.noConfusion h

end BihLaw.Findings.Bih0971
