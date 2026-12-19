import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0553: Who appoints the director of a public school: the school board (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1) vs the minister himself in Županija Posavska where the board's proposal is not sent within two months of the competition or the minister refuses consent (Zakon o osnovnom školstvu čl. 82 st. 5)

Formalized in MH-600.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 52 st. 1:
'Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima entiteta, kantona, Brčko
Distrikta BiH i općim aktima škole.' čl. 50 st. 1: cantonal laws regulate 'detaljnije' the organs and procedures for
managing the education system. čl. 1 st. 16 binds the cantonal education authorities and the schools; čl. 59 st. 3:
harmonisation of cantonal laws.

Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24),
čl. 82 st. 1: the director '… imenuje ga i razrješava Školski odbor uz suglasnost ministra.' čl. 81 st. 4: the board
'traži suglasnost od ministra za imenovanje izabranog kandidata za ravnatelja'. čl. 82 st. 2: the director is chosen on
a public competition the board announces. st. 5: 'Ako prijedlog za imenovanje ne bude dostavljen ministru na
suglasnost, najkasnije dva mjeseca od isteka natječajnog roka, odnosno kad ministar uskrati suglasnost, sam će imenovati
ravnatelja.'

Modelling choices.
* Situation: a primary school in Županija Posavska whose director is to be appointed after a competition: whether it is
  public (framework 'javne škole'; the cantonal act also knows private schools, čl. 13 st. 4), whether the board's
  proposal reached the minister within two months of the end of the competition (`proposalLate`), and whether the
  minister refused consent (`consentRefused`).
* Conduct: the organ that issues the act appointing the director (`Appointer`). An appointment is one act of one organ
  (the reading of BIH-0292, certified, for RS).
* Reading of st. 5: 'sam će imenovati' has no expressed subject; read with the clause before it ('kad ministar uskrati
  suglasnost') the subject is the minister, and 'sam' (himself) sets him against the board of st. 1. 'Će imenovati'
  states what the minister is to do in the two cases: a duty, as the appointment must be made.
* Reading of the framework: 'po proceduri koja se bliže uređuje zakonima … kantona' leaves the procedure (competition,
  the minister's consent of čl. 82 st. 1) to cantonal law, not the choice of the appointing organ, which čl. 52 st. 1
  names itself; čl. 50 st. 1 is the general clause, čl. 52 st. 1 the specific one for the director of a public school.
  Outside the two cases of st. 5 the cantonal law agrees with the framework law.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0553

/-- A primary school in Županija Posavska whose director is to be appointed after a competition. -/
structure School where
  /-- A public school ('javne škole'). -/
  isPublic : Bool
  /-- The board's proposal was not sent to the minister for consent within two months of the end of the competition. -/
  proposalLate : Bool
  /-- The minister refused consent to the board's proposal. -/
  consentRefused : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | schoolBoard
  | minister
  deriving Repr, DecidableEq

/-- Framework čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor'.

Conditions encoded: a public school. Compliant: the school board appoints. -/
def framework : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 18/03",
      article := "čl. 52 st. 1" }
    (fun s => s.isPublic = true) Appointer.schoolBoard).toNorm

/-- ZP čl. 82 st. 5: 'Ako prijedlog za imenovanje ne bude dostavljen ministru na suglasnost, najkasnije dva mjeseca od
isteka natječajnog roka, odnosno kad ministar uskrati suglasnost, sam će imenovati ravnatelja.'

Conditions encoded: the proposal is late, or the minister refused consent ('odnosno' joins two cases). Compliant: the
minister appoints. -/
def zpMinister : Norm School Appointer :=
  (fixes
    { jurisdiction := .canton "Posavski", rank := .law,
      act := "Zakon o osnovnom školstvu",
      gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
      article := "čl. 82 st. 5" }
    (fun s => s.proposalLate = true ∨ s.consentRefused = true) Appointer.minister).toNorm

/-- Witness: a public primary school founded by a municipality of the canton (say in Domaljevac). After the
competition the board selects a candidate and asks the minister's consent in time; the minister refuses it. -/
def witness : School := { isPublic := true, proposalLate := false, consentRefused := true }

/-- In the witness both norms govern: the school is public (framework čl. 52 st. 1) and the minister refused consent
(ZP čl. 82 st. 5). The framework law makes the board the appointing organ; the cantonal law has the minister appoint
himself. One appointment, one appointing organ: no conduct honours both. Different legal orders and no clause of either
act deferring to the other: genuine. -/
theorem conflict : GenuineConflict framework zpMinister :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
      fun c ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the board's proposal reached the minister in time and he consented, the cantonal fallback does not
govern (the board appoints with consent, čl. 82 st. 1, as the framework law has it). -/
theorem no_collision_with_consent :
    ¬ Collide framework zpMinister { witness with consentRefused := false } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  rcases h with h | h <;> exact Bool.noConfusion h

end BihLaw.Findings.Bih0553
