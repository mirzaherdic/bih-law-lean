import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1998 (rejected): borrowing by a city without a budget after 31 March: the mayor is authorised to take borrowing decisions (FBiH Zakon o dugu čl. 12 st. 4) and the council takes the special borrowing decision (čl. 19 st. 2)

Formalized in MH-1440.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 12 st. 4: 'Ukoliko se u periodu privremenog finansiranja budžet ne donese do 31. marta, Vlada Federacije, vlada kantona, gradonačelnik i
  načelnik ovlašteni su donositi odluke o zaduženju i zaduživanjem osiguravati sredstva za otplatu duga koji dospijeva tokom fiskalne godine.'
* čl. 19 st. 1: 'Odredbe propisa iz člana 12. st. (1), (2) i (4) Zakona su opća ovlaštenja za zaduživanje tokom fiskalne godine na osnovu
  unutrašnjeg duga do propisanog iznosa koje se provodi u skladu sa ovim Zakonom.'
* čl. 19 st. 2: 'U skladu sa odredbama propisa iz člana 12. st. (1), (2) i (4) Zakona … gradsko odnosno općinsko vijeće donose posebnu odluku o
  zaduženju kojom se utvrđuje visina i svrha zaduženja, …'
* čl. 19 st. 4: the mayor is authorised 'da provedu odluku iz stava (2) ovog člana'.

**Why both can be honoured.** Čl. 19 orders the two acts itself. What is adopted under čl. 12 st. 4 is, by čl. 19 st. 1, a general authorisation
to borrow up to an amount, in the place the budget has under st. 1 and the decision on temporary financing under st. 2; it is carried out
'u skladu sa ovim Zakonom'. The special decision on the single borrowing follows it (st. 2) and the mayor executes that (st. 4). So the mayor
adopts the decision of čl. 12 st. 4, the council the special decision, and the mayor borrows. The same reading of čl. 19 decided BIH-1585.

**The reading not taken** (`mayorAlone`): čl. 12 st. 4 lets the mayor borrow without the council. Then the provisions collide
(`clash_if_mayor_alone`). The words 'zaduživanjem osiguravati sredstva' and the purpose (the council has not adopted a budget) speak for it, but
čl. 19 names st. 4 twice, once to call it a general authorisation and once to require the special decision under it.
-/

namespace BihLaw.Findings.Bih1998

/-- A city or municipality that wants to borrow in the fiscal year. -/
structure Borrowing where
  /-- Temporary financing, and no budget adopted by 31 March. -/
  noBudgetBy31March : Bool
  /-- For debt that falls due in the fiscal year. -/
  forDebtDueThisYear : Bool
  /-- Internal debt (čl. 19 st. 1; external borrowing follows čl. 26). -/
  internal : Bool
  deriving Repr

/-- What is done. -/
structure Acts where
  /-- The mayor's borrowing decision under čl. 12 st. 4. -/
  mayorDecision : Bool
  /-- The council's special decision under čl. 19 st. 2. -/
  councilDecision : Bool
  /-- The loan is taken. -/
  borrowed : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

/-- Čl. 12 st. 4 with čl. 19 st. 1 (quoted above). Conditions encoded: no budget by 31 March, for debt due in the year. Allows: the mayor's
decision, and borrowing under it, internal borrowing in the way the act sets ('koje se provodi u skladu sa ovim Zakonom'). -/
def mayorAuthorised : Norm Borrowing Acts :=
  { source := src "čl. 12 st. 4"
    enacted := 20250626
    scope := fun b => b.noBudgetBy31March = true ∧ b.forDebtDueThisYear = true
    deontic := .permission fun b a => a.mayorDecision = true ∧ (b.internal = true → a.borrowed = true → a.councilDecision = true) }

/-- Čl. 19 st. 2 (quoted above). Conditions encoded: internal borrowing under čl. 12 st. 1, 2 or 4, which are all the cases of a fiscal year.
Compliant: no loan without the council's special decision (čl. 7 st. 1: borrowing not made in the act's way is not valid). -/
def councilSpecial : Norm Borrowing Acts :=
  { source := src "čl. 19 st. 2"
    enacted := 20250626
    scope := fun b => b.internal = true
    deontic := .duty fun _ a => a.borrowed = true → a.councilDecision = true }

/-- Whatever čl. 12 st. 4 allows where both provisions apply, čl. 19 st. 2 allows too. -/
theorem not_genuine : ¬ GenuineConflict mayorAuthorised councilSpecial :=
  fun ⟨_, ⟨_, hd, _, ha, hn⟩, _⟩ => hn (ha.2 hd.1)

/-- The authorisation is not empty: in every such case the mayor decides, the council takes the special decision and the loan is taken. -/
theorem usable (b : Borrowing) :
    let a : Acts := ⟨true, true, true⟩
    (a.mayorDecision = true ∧ (b.internal = true → a.borrowed = true → a.councilDecision = true)) ∧
      (a.borrowed = true → a.councilDecision = true) :=
  ⟨⟨rfl, fun _ _ => rfl⟩, fun _ => rfl⟩

/-- The reading not taken: the mayor may borrow without the council. -/
def mayorAlone : Norm Borrowing Acts :=
  { mayorAuthorised with deontic := .permission fun _ a => a.mayorDecision = true }

theorem clash_if_mayor_alone : GenuineConflict mayorAlone councilSpecial :=
  ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨true, false, true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨false, true, true⟩) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1998
