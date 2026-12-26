import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3258: presidents of the cantonal and municipal courts in Kanton 10: elected by the court itself (Constitution of the canton čl. 53, 74) vs selected and appointed by the High Judicial and Prosecutorial Council (FBiH Constitution čl. V.11 tač. 2, VI.7 tač. 3)

Formalized in MH-2262.

Ustav Hercegbosanske županije:
* čl. 53: 'Županijski sud bira predsjednika suda sukladno zakonu.'
* čl. 74: 'Svaki općinski sud bira predsjednika tog suda sukladno zakonu.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. VI.7 tač. 3: the same words for 'Sudije općinskih sudova'.

Text of the cantonal Constitution: 3/96, transcribed by eye from the scan of the gazette, with the later amendments applied in the corpus; no
official consolidated text of today. No amendment touched the articles used here.

Modelling choices (as BIH-1560 and BIH-1816, here for the municipal courts too).
* Situation: a post in a court of the canton is vacant (which court; a judge's post or the president's). Conduct: the body that chooses
  who fills it ('bira'; 'odabira, imenuje').
* **'Sukladno zakonu'** governs how the court elects, not who elects: the subject is 'Županijski sud', 'Svaki općinski sud'. It is no
  clause by which čl. 53 or 74 gives way to a law that names another elector ('ako zakonom nije drukčije određeno'), so no `yields`. The
  state law gives the courts no vote: the Council 'imenuje sudije, uključujući predsjednike sudova' (Zakon o Visokom sudskom i tužilačkom
  vijeću Bosne i Hercegovine, Službeni glasnik BiH 25/04 to 50/24, čl. 17 tač. 1), in cantonal and municipal courts (čl. 18 tač. f). If the
  words are read as letting that law name the Council, nothing of 'bira' is left and the pair does not collide.
* **An election confirmed by the Council** would not honour the federal articles, which give the Council the selection too ('odabira').
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is none of the bodies the canton's Constitution names. That
  Constitution never mentions the Council.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih3258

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

/-- The body that chooses who fills the post. -/
inductive Body where
  /-- The court whose post is vacant. -/
  | courtItself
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

/-- Ustav Hercegbosanske županije čl. 53 (quoted above). Conditions encoded: the president's post, in the cantonal court. Compliant: the
court chooses. -/
def electedByCantonalCourt : Norm Vacancy Body :=
  { source := cantonal "čl. 53"
    scope := fun v => v.court = .cantonal ∧ v.president = true
    deontic := .duty fun _ b => b = .courtItself }

/-- Ustav Hercegbosanske županije čl. 74 (quoted above). Conditions encoded: the president's post, in a municipal court. Compliant: that
court chooses. -/
def electedByMunicipalCourt : Norm Vacancy Body :=
  { source := cantonal "čl. 74"
    scope := fun v => v.court = .municipal ∧ v.president = true
    deontic := .duty fun _ b => b = .courtItself }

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

/-- The term of the president of the cantonal court has ended: čl. 53 has the court choose the next one, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict electedByCantonalCourt byCouncilCantonal :=
  ⟨{ court := .cantonal, president := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The term of the president of a municipal court has ended: čl. 74 has that court choose the next one, čl. VI.7 tač. 3 the Council. -/
theorem conflict_municipal : GenuineConflict electedByMunicipalCourt byCouncilMunicipal :=
  ⟨{ court := .municipal, president := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3258
