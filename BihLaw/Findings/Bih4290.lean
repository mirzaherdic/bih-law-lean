import BihLaw.Defects

/-!
# BIH-4290: on review the ministry asks 'komisije iz člana 9.' for an opinion (čl. 115), and čl. 9 now names only the Institute: rejected, the duty can be met

Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (9/26 consolidated, 13/26 applied by the project). Formalized in MH-3738.

* Čl. 115: 'U postupku provođenja revizije prvostepenih rješenja nadležno ministarstvo po službenoj dužnosti traži nalaz i mišljenje od komisija iz člana 9. ovog Zakona.'
* Čl. 9 (since 1 September 2026): 'Nalaz i mišljenje o nesposobnosti za rad lica iz člana 23. tačka 1. federalnog zakona u prvom i drugom stepenu daje Institut za medicinsko vještačenje zdravstvenog stanja.'
* Čl. 9 st. 2 in 9/26, deleted by 13/26 čl. 2: 'Stručnu Komisiju za procjenu i određivanje podrške djeci sa poteškoćama u razvoju … obrazuje u prvom stepenu ministar …, a u drugom stepenu Vlada Kantona …'
* FBiH law founding the Institute, čl. 5 st. 1: '… može organizovati neposredan rad ljekara vještaka i komisija …'; st. 6: '… rada ljekara vještaka i komisija odjeljenja za prvostepeni i drugostepeni postupak …'.

**Reading taken** (`Reading.givers`): 'komisije iz člana 9.' are those who give the 'nalaz i mišljenje' of čl. 9. Both articles use these words; čl. 9 has an opinion 'u prvom i drugom stepenu'; the Institute works through commissions of its
departments for the two instances; and the sister law of Tuzlanski kanton (čl. 8) calls them so: 'ljekarske komisije Instituta za medicinsko vještačenje zdravstvenog stanja'. In the text of 9/26 the only commission by name was the one for children:
by the letter a review of a permanent allowance would already then have gone to it (`letter_before`), which cannot be meant. It is an inference from the words, no clause says it.

**Control**: by the letter, a body that čl. 9 itself calls a commission, the duty is impossible since 1 September 2026 (`impossible_by_letter`).
-/

namespace BihLaw.Findings.Bih4290

open BihLaw

inductive Body where
  /-- Institut za medicinsko vještačenje zdravstvenog stanja, through its commissions -/
  | institute
  /-- the expert commission for children of čl. 9 st. 2 of 9/26 -/
  | childrenCommission
  /-- a commission set up under another regulation -/
  | otherCommission
  deriving DecidableEq, Repr

/-- A first-instance decision on a right under the law. -/
structure Review where
  /-- it is under review by the ministry (čl. 113) -/
  underReview : Bool
  /-- day of the review (YYYYMMDD) -/
  date : Nat
  deriving DecidableEq, Repr

/-- Who gives a finding and opinion under čl. 9 on a day (13/26 čl. 8: from 1. 9. 2026). -/
def givers (date : Nat) : List Body := if date < 20260901 then [.institute, .childrenCommission] else [.institute]

/-- Whom čl. 9 itself calls a commission on that day. -/
def named (date : Nat) : List Body := if date < 20260901 then [.childrenCommission] else []

inductive Reading where
  | givers | letter
  deriving DecidableEq, Repr

/-- Čl. 115. Condition: a first-instance decision is under review. Conduct: the body asked. Compliant: one of the bodies 'iz člana 9.'. -/
def ask (r : Reading) : Norm Review Body :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
                gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := "čl. 115" }
    scope := fun s => s.underReview = true
    deontic := .duty fun s c => match r with
      | .givers => c ∈ givers s.date
      | .letter => c ∈ named s.date }

/-- The Institute is a giver of the opinion of čl. 9 before and after 13/26. -/
theorem institute_mem (d : Nat) : Body.institute ∈ givers d := by
  unfold givers
  split <;> exact List.Mem.head _

/-- **The rejection.** In every review the ministry can ask the Institute. -/
theorem meetable : ¬ ImpossibleDuty (ask .givers) :=
  not_impossibleDuty_of_meetable (n := ask .givers) rfl fun s _ => ⟨.institute, institute_mem s.date⟩

/-- Control: a review on 1 December 2026, by the letter. -/
theorem impossible_by_letter : ImpossibleDuty (ask .letter) :=
  ⟨⟨true, 20261201⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => nomatch (show _ ∈ ([] : List Body) from h)⟩

/-- Before 1 September 2026 the letter sent every review, whatever the right, to the commission for children alone. -/
theorem letter_before (s : Review) (h : s.date < 20260901) (b : Body) : b ∈ named s.date ↔ b = .childrenCommission := by
  simp [named, h]

end BihLaw.Findings.Bih4290
