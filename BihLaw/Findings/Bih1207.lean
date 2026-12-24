import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1207: the founder pays for the sanitary examinations of kindergarten staff in Kanton Sarajevo (Zakon o predškolskom odgoju i obrazovanju čl. 59 st. 3) vs the health ministry or institutions secure them (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 45 tač. e): no collision

Rejected in MH-960, on the reading and with the proof of BIH-1035 (Bosansko-podrinjski kanton, `not_genuine_staff`).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 45: 'Nadležno
ministarstvo za zdravlje i/ili institucije, u skladu s odgovarajućim zakonima entiteta, kantona i Brčko Distrikta,
osiguravaju: a) finansiranje preventivnih programa …, b) plaće ljekara, … e) sanitarne preglede svih zaposlenih i f) preglede
djece pred upis u predškolsku ustanovu.'

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22),
čl. 59 st. 1: 'U okviru zdravstvene zaštite korisnika usluga u ustanovama predškolskog odgoja i obrazovanja obezbjeđuje se:
… c) redovno sprovođenje sanitarnih pregleda zaposlenih; …'. st. 3: 'Finansijska sredstva za sanitarne preglede zaposlenih u
smislu tačke b) stava (1) ovog člana osigurat će osnivač.' ('tačke b)' is left over from before 33/21, which made the item
c); st. 3 names the examinations itself.)

The question is what 'osiguravaju … preglede' asks (`Reading`).
* `Reading.provision`, taken here as in BIH-1035: the health side sees to it that the examinations are carried out; who bears
  their cost is not said. Reasons: (1) the part on financing names money where it means money: tač. a of the same article
  'finansiranje', tač. b 'plaće', čl. 42 and 46 'sredstva', čl. 44 'sufinansira dio troškova'; tač. e names the examinations
  themselves. (2) The examinations are secured 'u skladu s odgovarajućim zakonima … kantona', so how it is done is for those
  laws. (3) The cantonal article uses the verb the same way: st. 1 tač. c has the carrying out of the examinations secured
  within health protection, and st. 2 to 4 then say separately whose 'finansijska sredstva' pay for what.
* `Reading.cost`: the health side also bears the cost. The article's place in the part on financing speaks for it.
  `cost_reading_collides` records that the texts would then clash.
* A duty silent on cost gives nobody a right to a free examination and forbids no division of the cost.
-/

namespace BihLaw.Findings.Bih1207

inductive Party where
  /-- the health ministry or the (health) institutions of framework čl. 45 -/
  | healthSide
  | founder
  deriving Repr, DecidableEq

/-- A sanitary examination due for a member of staff of a preschool institution of the canton, public or private (framework
čl. 53 st. 2). Neither norm distinguishes further. -/
structure StaffExamination where
  privateInstitution : Bool
  deriving Repr

/-- Who sees to it that the examination is carried out, and who bears its cost. -/
structure Conduct where
  provider : Party
  payer : Party
  deriving Repr

inductive Reading where
  | provision
  | cost
  deriving Repr, DecidableEq

/-- 88/07 čl. 45 tač. e. Conditions encoded: a sanitary examination of an employee ('svih zaposlenih'; the whole situation
type). Compliant: the health side provides it; on the cost reading it also pays. -/
def framework (r : Reading) : Norm StaffExamination Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 45 tač. e" }
    scope := fun _ => True
    deontic := .duty fun _ c =>
      match r with
      | .provision => c.provider = .healthSide
      | .cost => c.provider = .healthSide ∧ c.payer = .healthSide }

/-- KS čl. 59 st. 3. Conditions encoded: a sanitary examination of an employee. Compliant: the founder pays. -/
def staffCost : Norm StaffExamination Conduct :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
        article := "čl. 59 st. 3" }
    scope := fun _ => True
    deontic := .duty fun _ c => c.payer = .founder }

/-- The health side has the employee examined and the founder pays: both are honoured. -/
theorem no_collision (e : StaffExamination) : ¬ Collide (framework .provision) staffCost e :=
  fun ⟨_, _, h⟩ => h { provider := .healthSide, payer := .founder } ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (framework .provision) staffCost :=
  fun ⟨e, h⟩ => no_collision e h.1

/-- On the reading not taken, that the health side must also bear the cost, the texts clash: the company that founded a
private kindergarten and the health side would each have to pay. -/
theorem cost_reading_collides : Collide (framework .cost) staffCost { privateInstitution := true } :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Party.noConfusion (h1.2.symm.trans h2)⟩

end BihLaw.Findings.Bih1207
