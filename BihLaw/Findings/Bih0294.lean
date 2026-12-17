import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0294: who appoints the director of a public school in Brčko District: the school board (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1; for vocational schools also Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 17 st. 1) vs the Mayor on the decision of the Commission (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 127 st. 4, čl. 119a st. 1)

Formalized in MH-512.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 52 st. 1:
'Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima entiteta, kantona, Brčko
Distrikta BiH i općim aktima škole.' Text: 18/03 as published (APOSO copy, no amending law).

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 17 st. 1:
'Direktora javne škole imenuje školski odbor u skladu sa Statutom/pravilima škole i odgovarajućim zakonima koje donose
nadležne obrazovne vlasti koji uključuju i reguliranje mandata direktora.' ('škole': čl. 2 tač. b.)

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24 prečišćeni tekst, 27/26, 35/26 ispravka), čl. 127 st. 4: 'Direktora, odnosno pomoćnika direktora
škole imenuje gradonačelnik na osnovu odluke Komisije na period od četiri godine, …'; čl. 119a st. 1: 'Komisija za
izbor direktora i pomoćnika direktora … je organ koji vrši izbor direktora i pomoćnika direktora u školama čiji je
osnivač Distrikt.' čl. 20: 'Osnovna i srednja škola, koju osniva Distrikt, ima status javnih ustanova …'. Text: the
official consolidated text 21/24 with 27/26 applied by hand (27/26 does not touch these articles).

Modelling choices.
* Situation: a primary or secondary school in Brčko District whose director is to be appointed: `isPublic`
  (framework 'javne škole'), `foundedByDistrict` (čl. 119a st. 1), `vocational` (63/08 čl. 2 tač. b).
* Brčko čl. 127 st. 4 is read with čl. 119a st. 1: the Commission whose decision the Mayor's appointment rests on
  selects only in schools the District founded, so the norm's scope is a District school. The law has no other rule
  on the director of a private school.
* Conduct: the organ that issues the act appointing the director (`Appointer`). The Brčko school board has no part
  in it (its tasks, čl. 126 st. 1, do not include the director); the Commission selects and the Mayor appoints.
  An appointment is one act of one organ.
* Reading: the framework's 'po proceduri koja se bliže uređuje zakonima … Brčko Distrikta BiH' leaves the procedure
  to the District, not the choice of the appointing organ, which čl. 52 st. 1 names itself.
* Binding force: 18/03 čl. 1 st. 16 (which names the education authorities of Brčko District) and čl. 59 st. 3,
  63/08 čl. 24. Whether the State could bind the District in education is a constitutional question this module
  does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0294

/-- A primary or secondary school in Brčko District whose director is to be appointed. -/
structure School where
  /-- A public school ('javne škole'). -/
  isPublic : Bool
  /-- Founded by the District ('školama čiji je osnivač Distrikt', čl. 119a st. 1). -/
  foundedByDistrict : Bool
  /-- A secondary vocational school within 63/08 čl. 2 tač. b. -/
  vocational : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | schoolBoard
  | mayor
  deriving Repr, DecidableEq

/-- 18/03 čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor'.

Conditions encoded: a public school. Compliant: the school board appoints. -/
def framework : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 18/03",
      article := "čl. 52 st. 1" }
    (fun s => s.isPublic = true) Appointer.schoolBoard).toNorm

/-- 63/08 čl. 17 st. 1: 'Direktora javne škole imenuje školski odbor …'.

Conditions encoded: a public school of secondary vocational education. Compliant: the school board appoints. -/
def frameworkVocational : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 63/08",
      article := "čl. 17 st. 1" }
    (fun s => s.isPublic = true ∧ s.vocational = true) Appointer.schoolBoard).toNorm

/-- Brčko čl. 127 st. 4 (with čl. 119a st. 1): 'Direktora … škole imenuje gradonačelnik na osnovu odluke Komisije'.

Conditions encoded: a school the District founded. Compliant: the Mayor appoints. -/
def brckoLaw : Norm School Appointer :=
  (fixes
    { jurisdiction := .brcko, rank := .law,
      act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
      gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
      article := "čl. 127 st. 4" }
    (fun s => s.foundedByDistrict = true) Appointer.mayor).toNorm

/-- Witness: a secondary technical school the District founded (public, čl. 20) whose director's term ends. The
District announces the competition, the Commission selects a candidate (čl. 119a) and the Mayor appoints him. -/
def witness : School := { isPublic := true, foundedByDistrict := true, vocational := true }

/-- In the witness both norms govern. The framework law makes the board the appointing organ; the Brčko law the
Mayor. One appointment, one appointing organ: no conduct honours both. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict framework brckoLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with the 63/08 norm. -/
theorem conflict_vocational : GenuineConflict frameworkVocational brckoLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0294
