import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1563

/-!
# BIH-3274: decision of the cantonal court of the Posavina canton on an appeal: final (Ustav ŽP čl. 50) vs open to appeal to the Supreme Court of the Federation (Zakon o krivičnom postupku FBiH čl. 333 st. 1)

Formalized in MH-2263. The twin of BIH-1563 (Zapadnohercegovački kanton): the decision, the two federal norms and the witness are that
module's (`Decision`, `thirdInstance`, `supremeCourt`, `convictedOnAppeal`); the cantonal norm is written here.

* Ustav Županije Posavske, čl. 50: 'Odluke Županijskog suda, donesene po žalbama na odluke općinskih sudova, su konačne i obavezujuće.'
* Zakon o krivičnom postupku Federacije BiH, čl. 333 st. 1: 'Protiv presude vijeća žalbenog odjeljenja dozvoljena je žalba u slučaju ako je:
  a) vijeće žalbenog odjeljenja preinačilo prvostepenu presudu kojom je optuženi oslobođen od optužbe i izreklo presudu kojom se optuženi
  proglašava krivim; b) vijeće žalbenog odjeljenja u vezi sa žalbom na oslobađajuću presudu na raspravi donijelo presudu kojom se optuženi
  proglašava krivim.' St. 2: 'O žalbi protiv drugostepene presude odlučuje Vrhovni sud Federacije …'
* Zakon o sudovima u Federaciji BiH: the cantonal court decides 'o žalbama protiv odluka općinskih sudova' (čl. 28 tač. 2 a), municipal
  courts try offences punishable by up to 10 years (čl. 27 tač. 1 a), and the cantonal court in Odžak covers this canton (čl. 25 tač. 2).
* Ustav Federacije Bosne i Hercegovine, čl. IV.C.15 st. 1: 'Vrhovni sud najviši je žalbeni sud Federacije, uključujući i odlučivanje o
  žalbama na odluke kantonalnih sudova …'

Text of the cantonal Constitution: the official consolidated text, 15/23.

Modelling choices.
* **'Konačne'** is read as: no further appeal. Čl. 333 stands among the ordinary remedies ('Redovni pravni lijekovi', chapter XXIII), so the
  reading that leaves room for extraordinary ones does not remove the case. Only if the word meant no more than enforceable would nothing
  collide.
* The theorem rests on the criminal procedure law. Čl. IV.C.15 st. 1, read as itself opening the appeal, collides too
  (`conflict_constitution`).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). Court procedure is for the Federation's laws and cantonal constitutions
  must accord with the federal one (čl. V.4): that names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih3274

open Bih1563 (Decision thirdInstance supremeCourt convictedOnAppeal)

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution,
    act := "Ustav Županije Posavske",
    gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)",
    article }

/-- Ustav ŽP čl. 50 (quoted above). Condition encoded: given on an appeal against a decision of a municipal court. Compliant: no further appeal is
entertained. -/
def final : Norm Decision Bool :=
  { source := cantonal "čl. 50"
    scope := fun d => d.onAppealFromMunicipal = true
    deontic := .duty fun _ appeal => appeal = false }

/-- The municipal court acquits; on the prosecutor's appeal the cantonal court alters the judgment and convicts. Čl. 333 st. 1 a) allows the
convicted person an appeal to the Supreme Court, čl. 50 makes the judgment final. -/
theorem conflict : GenuineConflict final thirdInstance :=
  ⟨convictedOnAppeal, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a conviction after a hearing before the cantonal court (item b). -/
theorem conflict_after_hearing : GenuineConflict final thirdInstance :=
  ⟨{ convictedOnAppeal with altered := false, afterHearing := true }, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same case under the federal Constitution, if čl. IV.C.15 st. 1 itself opens the appeal. -/
theorem conflict_constitution : GenuineConflict final supremeCourt :=
  ⟨convictedOnAppeal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the cantonal court confirms the acquittal, čl. 333 opens no appeal and nothing collides. -/
theorem no_collision_acquitted (d : Decision) (h : d.nowGuilty = false) : ¬ Collide final thirdInstance d :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2.2.1)

end BihLaw.Findings.Bih3274
