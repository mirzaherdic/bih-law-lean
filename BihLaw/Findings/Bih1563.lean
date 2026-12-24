import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1563: decision of the cantonal court of Zapadnohercegovački kanton on an appeal against a municipal court: final (Ustav ŽZH čl. 51) vs open to appeal to the Supreme Court of the Federation (Zakon o krivičnom postupku FBiH čl. 333 st. 1; Ustav Federacije BiH čl. IV.C.15 st. 1)

Formalized in MH-1084.

Ustav Županije Zapadnohercegovačke, čl. 51: 'Odluke Županijskog suda donijete po žalbama na odluke općinskih sudova su konačne i
obvezujuće.'

Zakon o krivičnom postupku Federacije BiH (ZKP):
* čl. 333 st. 1: 'Protiv presude vijeća žalbenog odjeljenja dozvoljena je žalba u slučaju ako je: a) vijeće žalbenog odjeljenja
  preinačilo prvostepenu presudu kojom je optuženi oslobođen od optužbe i izreklo presudu kojom se optuženi proglašava krivim; b)
  vijeće žalbenog odjeljenja u vezi sa žalbom na oslobađajuću presudu na raspravi donijelo presudu kojom se optuženi proglašava
  krivim.'
* čl. 333 st. 2: 'O žalbi protiv drugostepene presude odlučuje Vrhovni sud Federacije …'

Zakon o sudovima u Federaciji BiH: the cantonal court decides 'o žalbama protiv odluka općinskih sudova' (čl. 28 tač. 2 a), municipal
courts try offences punishable by up to 10 years (čl. 27 tač. 1 a), and the cantonal court in Široki Brijeg covers this canton (čl. 25
tač. 8). So the second-instance judgment of čl. 333 is, in such a case, a decision of čl. 51.

Ustav Federacije Bosne i Hercegovine, čl. IV.C.15 st. 1: 'Vrhovni sud najviši je žalbeni sud Federacije, uključujući i odlučivanje o
žalbama na odluke kantonalnih sudova u vezi sa pitanjima koja se tiču Ustava, zakona i drugih propisa Federacije …'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a decision of the cantonal court; whether it was given on an appeal against a municipal court; whether it is a judgment
  in a criminal case, whether the first-instance judgment acquitted, whether the accused is now found guilty, by altering that judgment
  or after a hearing. Conduct: an appeal is lodged and decided on the merits (`Bool`).
* **'Konačne'** is read as: no further appeal. Čl. 333 stands among the ordinary remedies ('Redovni pravni lijekovi', chapter XXIII),
  so the reading that čl. 51 excludes ordinary appeals only and leaves room for extraordinary ones does not remove the case.
* **The theorem rests on the ZKP**, not on čl. IV.C.15 alone: that article gives the Supreme Court its jurisdiction and may leave it to
  the procedure laws which decisions can be appealed. Read as itself opening the appeal, it collides too (`conflict_constitution`).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). Court procedure is for the Federation's laws (Ustav FBiH čl. IV.C.3)
  and cantonal constitutions must accord with the federal one (čl. V.4): that names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1563

/-- A decision of the cantonal court. -/
structure Decision where
  /-- Given on an appeal against a decision of a municipal court. -/
  onAppealFromMunicipal : Bool
  /-- It is a judgment in a criminal case. -/
  criminalJudgment : Bool
  /-- The first-instance judgment acquitted the accused. -/
  firstAcquitted : Bool
  /-- The accused is found guilty by this judgment. -/
  nowGuilty : Bool
  /-- It alters the first-instance judgment (item a). -/
  altered : Bool
  /-- It was given after a hearing before the second-instance court (item b). -/
  afterHearing : Bool
  /-- The appeal concerns the Constitution, a law or another regulation of the Federation. -/
  federalQuestion : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav ŽZH čl. 51 (quoted above). Condition encoded: given on an appeal against a decision of a municipal court. Compliant: no
further appeal is entertained. -/
def final : Norm Decision Bool :=
  { source := cantonal "čl. 51"
    scope := fun d => d.onAppealFromMunicipal = true
    deontic := .duty fun _ appeal => appeal = false }

/-- ZKP čl. 333 st. 1 (quoted above). Conditions encoded: a second-instance criminal judgment, the first instance having acquitted and
the second finding the accused guilty, by altering the judgment (a) or after a hearing (b). Allowed: an appeal. -/
def thirdInstance : Norm Decision Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
        article := "čl. 333 st. 1" }
    scope := fun d => d.onAppealFromMunicipal = true ∧ d.criminalJudgment = true ∧ d.firstAcquitted = true ∧ d.nowGuilty = true ∧
      (d.altered = true ∨ d.afterHearing = true)
    deontic := .permission fun _ appeal => appeal = true }

/-- Ustav FBiH čl. IV.C.15 st. 1 (quoted above), read as itself opening the appeal. Condition encoded: a decision of a cantonal court
(the situation type), on a question of federal law. It does not except decisions given on appeal. -/
def supremeCourt : Norm Decision Bool :=
  { source := federal "čl. IV.C.15 st. 1"
    scope := fun d => d.federalQuestion = true
    deontic := .permission fun _ appeal => appeal = true }

/-- Witness: the municipal court acquits; on the prosecutor's appeal the cantonal court alters the judgment and convicts. -/
def convictedOnAppeal : Decision :=
  { onAppealFromMunicipal := true, criminalJudgment := true, firstAcquitted := true, nowGuilty := true, altered := true,
    afterHearing := false, federalQuestion := true }

/-- The person first convicted by the cantonal court: čl. 333 st. 1 a) allows an appeal to the Supreme Court, čl. 51 makes the judgment
final. -/
theorem conflict : GenuineConflict final thirdInstance :=
  ⟨convictedOnAppeal, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same case under the federal Constitution, if čl. IV.C.15 st. 1 itself opens the appeal. -/
theorem conflict_constitution : GenuineConflict final supremeCourt :=
  ⟨convictedOnAppeal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the cantonal court decides at first instance, čl. 51 says nothing. -/
theorem no_collision_first_instance (d : Decision) (h : d.onAppealFromMunicipal = false) : ¬ Collide final supremeCourt d :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1)

end BihLaw.Findings.Bih1563
