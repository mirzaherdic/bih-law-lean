import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1814: selection of the judges of the cantonal and municipal courts in Hercegovačko-neretvanski kanton: elected by the Assembly, or appointed by the president of the cantonal court (Ustav HNK čl. 62, 39 d), 82) vs selected and appointed by the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2, VI.7 tač. 3)

Formalized in MH-1333.

Ustav Hercegovačko-neretvanskog kantona:
* čl. 62: 'Sudije kantonalnih sudova predlaže guverner Kantona u saglasnosti sa zamjenikom guvernera, iz redova uglednih pravnika, a bira
  ih Skupština Kantona većinom glasova, s tim da nacionalna struktura kantonalnih sudija sudstva u cjelini odražava nacionalnu
  strukturu stanovništva Kantona.' The same power is listed in čl. 39 d): 'bira sudije kantonalnih sudova'.
* čl. 82: 'Sudije općinskih sudova imenuje predsjednik suda Kantona, nakon konsultacije sa općinskim načelnikom, vodeći računa o
  srazmjernoj nacionalnoj zastupljenosti uz potvrdu Skupštine Kantona.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. VI.7 tač. 3: the same words for 'Sudije općinskih sudova'.

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette pages; the issue
of Amendments XIII to XVIII (2. 8. 2021) is not confirmed.

Modelling choices.
* Situation: a post in a court of the canton is vacant (which court; a judge's post or the president's). Conduct: the body whose choice
  fills it.
* **What is left out of the cantonal duties**: who proposes, the standing of the candidates, the national structure, the consultation
  and the Assembly's confirmation. Each only asks more of the one who follows čl. 62 or 82, so the duty written here is weaker than the
  article's and the clash does not depend on them.
* **Presidents.** Čl. 62 and 82 speak of judges, and čl. 64 has its own rule for the president of the cantonal court (BIH-1816), so the
  president's post is kept out of the two cantonal norms. The federal articles include the presidents in words.
* **Two acts for one post?** An election by the Assembly followed by an appointment by the Council honours neither text: the federal one
  gives the Council the selection too ('odabira, imenuje'), and čl. 62 the choice itself to the Assembly ('bira').
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is neither the Assembly nor the president of the court.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih1814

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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav HNK čl. 62 (quoted above). Conditions encoded: a judge's post in a cantonal court. Compliant: the Assembly elects. -/
def electedByAssembly : Norm Vacancy Body :=
  { source := cantonal "čl. 62"
    scope := fun v => v.court = .cantonal ∧ v.president = false
    deontic := .duty fun _ b => b = .assembly }

/-- Ustav HNK čl. 82 (quoted above). Conditions encoded: a judge's post in a municipal court. Compliant: the president of the cantonal
court appoints. -/
def appointedByPresident : Norm Vacancy Body :=
  { source := cantonal "čl. 82"
    scope := fun v => v.court = .municipal ∧ v.president = false
    deontic := .duty fun _ b => b = .cantonalCourtPresident }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above). Condition encoded: a post in a cantonal court, a judge's or the president's. Compliant: the
Council selects and appoints. -/
def byCouncilCantonal : Norm Vacancy Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun v => v.court = .cantonal
    deontic := .duty fun _ b => b = .council }

/-- Ustav FBiH čl. VI.7 tač. 3 (quoted above). Condition encoded: a post in a municipal court, a judge's or the president's. Compliant:
the Council selects and appoints. -/
def byCouncilMunicipal : Norm Vacancy Body :=
  { source := federal "čl. VI.7 tač. 3"
    scope := fun v => v.court = .municipal
    deontic := .duty fun _ b => b = .council }

/-- A judge's post at the cantonal court is vacant: čl. 62 has the Assembly fill it, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict electedByAssembly byCouncilCantonal :=
  ⟨{ court := .cantonal, president := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A judge's post at a municipal court is vacant: čl. 82 has the president of the cantonal court fill it, čl. VI.7 tač. 3 the
Council. -/
theorem conflict_municipal : GenuineConflict appointedByPresident byCouncilMunicipal :=
  ⟨{ court := .municipal, president := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1814
