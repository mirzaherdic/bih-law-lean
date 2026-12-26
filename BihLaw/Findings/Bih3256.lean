import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3256: selection of the judges of the cantonal and municipal courts in Kanton 10: elected by the Assembly, or appointed by the president of the cantonal court (Constitution of the canton čl. 51, 26 tač. c, 73) vs selected and appointed by the High Judicial and Prosecutorial Council (FBiH Constitution čl. V.11 tač. 2, VI.7 tač. 3)

Formalized in MH-2262.

Ustav Hercegbosanske županije:
* čl. 51: 'Suce Županijskog suda predlaže župan iz reda uglednih pravnika, a bira ih Skupština, s tim da nacionalni sastav sudstva u cjelini
  održava nacionalnu strukturu pučanstva Županije.' The same power is listed in čl. 26 tač. c: 'bira suce Županijskog suda'.
* čl. 73: 'Suce općinskih sudova imenuje predsjednik Županijskog suda, nakon konzultacija sa općinskim načelnikom.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. VI.7 tač. 3: the same words for 'Sudije općinskih sudova'.

Text of the cantonal Constitution: 3/96, transcribed by eye from the scan of the gazette, with the later amendments applied in the corpus; no
official consolidated text of today. No amendment touched the articles used here.

Modelling choices (as BIH-1814, the same rules in Hercegovačko-neretvanski kanton).
* Situation: a post in a court of the canton is vacant (which court; a judge's post or the president's). Conduct: the body whose choice
  fills it.
* **What is left out of the cantonal duties**: the župan's proposal, the standing of the candidates, the national structure, the
  consultation with the mayor. Each only asks more of the one who follows čl. 51 or 73, so the duty written here is weaker than the
  article's and the clash does not depend on them.
* **Presidents.** Čl. 51 and 73 speak of judges, and čl. 53 and 74 have their own rule for the presidents (BIH-3258), so the president's
  post is kept out of the two cantonal norms. The federal articles include the presidents in words.
* **Two acts for one post?** An election by the Assembly followed by an appointment by the Council honours neither text: the federal one
  gives the Council the selection too ('odabira, imenuje'), and čl. 51 the choice itself to the Assembly ('bira').
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is none of the bodies the canton's Constitution names. That
  Constitution never mentions the Council.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih3256

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A vacant post in a court of the canton. -/
structure Vacancy where
  court : Court
  /-- The post is the president's. -/
  president : Bool
  deriving Repr, DecidableEq

/-- The body whose choice fills the post. -/
inductive Body where
  /-- The Assembly of the canton. -/
  | assembly
  /-- The president of the cantonal court. -/
  | cantonalCourtPresident
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda U-11/97)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav Hercegbosanske županije čl. 51 (quoted above). Conditions encoded: a judge's post in the cantonal court. Compliant: the Assembly
elects. -/
def electedByAssembly : Norm Vacancy Body :=
  { source := cantonal "čl. 51"
    scope := fun v => v.court = .cantonal ∧ v.president = false
    deontic := .duty fun _ b => b = .assembly }

/-- Ustav Hercegbosanske županije čl. 73 (quoted above). Conditions encoded: a judge's post in a municipal court. Compliant: the president
of the cantonal court appoints. -/
def appointedByPresident : Norm Vacancy Body :=
  { source := cantonal "čl. 73"
    scope := fun v => v.court = .municipal ∧ v.president = false
    deontic := .duty fun _ b => b = .cantonalCourtPresident }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above). Condition encoded: a post in a cantonal court, a judge's or, 'uključujući i predsjednike
sudova', the president's. Compliant: the Council selects and appoints. -/
def byCouncilCantonal : Norm Vacancy Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun v => v.court = .cantonal
    deontic := .duty fun _ b => b = .council }

/-- Ustav FBiH čl. VI.7 tač. 3 (quoted above), the same for a post in a municipal court. -/
def byCouncilMunicipal : Norm Vacancy Body :=
  { source := federal "čl. VI.7 tač. 3"
    scope := fun v => v.court = .municipal
    deontic := .duty fun _ b => b = .council }

/-- A judge's post at the cantonal court is vacant: čl. 51 has the Assembly fill it, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict electedByAssembly byCouncilCantonal :=
  ⟨{ court := .cantonal, president := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A judge's post at a municipal court is vacant: čl. 73 has the president of the cantonal court fill it, čl. VI.7 tač. 3 the
Council. -/
theorem conflict_municipal : GenuineConflict appointedByPresident byCouncilMunicipal :=
  ⟨{ court := .municipal, president := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3256
