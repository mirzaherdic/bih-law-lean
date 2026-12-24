import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1051, cross-check (MH-1215)

Second formalization, written without reading `BihLaw.Findings.Bih1051` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1215 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje (11/97, 2/98, 11/98, "ZDK") and the Federation's
Zakon o zdravstvenom osiguranju (30/97 to 61/22, "ZZO").

**One situation.** The ZDK institute is the 'kantonalni zavod osiguranja' of ZZO: ZDK čl. 6 gives it the tasks of ZZO
čl. 99, ZDK čl. 13 and 14 the governing board of ZZO čl. 101. ZZO čl. 105 st. 2 addresses the canton's own government
and institute, and health is a matter of the Federation and the cantons together (Constitution of the Federation, čl.
III.2 tač. b).

**No way out in ZZO.** Čl. 101 st. 4 leaves the board's 'djelokrug, ovlašćenja i odgovornost' to the institute's
statute and čl. 103 st. 1 gives it 'druge poslove za koje je ovlašćen zakonom'; neither lets the cantonal law move the
one appointment that čl. 105 st. 2 itself gives to the government. ZZO does not say 'ako propisom kantona nije
drugačije određeno'.

**ZZO čl. 128** ends the application of the 'propisa koji su uređivali oblast zdravstvene zaštite i zdravstvenog
osiguranja' when ZZO entered into force (2. 1. 1998). It is not read as repealing the law that founded the ZDK
institute: ZZO presupposes the cantonal institutes, and the canton's Assembly amended that law afterwards, in čl. 15
too (2/98 čl. 8), and again by 11/98. Alineja 11 has stood in the amended text since.
-/

namespace BihLaw.Findings.Bih1051CrossCheck

open BihLaw

/-- The institutes of ZZO part VII. -/
inductive Institute where
  | zavodZDK
  | drugiKantonalni
  | federalni
  deriving DecidableEq, Repr

/-- The office: the director, or an acting one (ZDK čl. 24 names the 'vršilac dužnosti' apart). -/
inductive Office where
  | direktor
  | vrsilacDuznosti
  deriving DecidableEq, Repr

inductive Act where
  | imenovanje
  | razrjesenje
  deriving DecidableEq, Repr

/-- The body whose act the appointment or dismissal is. -/
inductive Body where
  | upravniOdbor
  | vladaKantona
  | vladaFederacije
  deriving DecidableEq, Repr

structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  institute : Institute
  office : Office
  act : Act
  deriving DecidableEq, Repr

/-- The act by which the director is appointed or dismissed. -/
structure Conduct where
  issuer : Body
  onMinistersProposal : Bool
  governmentConsent : Bool
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje"
    gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98", article }

def zzo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- ZDK čl. 15 st. 1 alineja 11: "Upravni odbor Zavoda: … imenuje i razriješava direktora Zavoda na prijedlog ministra
zdravlja uz saglasnost Vlade". In force on the eighth day after 18. 8. 1997 (čl. 27). -/
def boardAppoints : Norm Situation Conduct :=
  { source := zdk "čl. 15 st. 1 alineja 11"
    enacted := 19970826
    scope := fun s => 19970826 ≤ s.day ∧ s.institute = .zavodZDK ∧ s.office = .direktor
    deontic := .duty fun _ c =>
      c.issuer = .upravniOdbor ∧ c.onMinistersProposal = true ∧ c.governmentConsent = true }

/-- ZZO čl. 105 st. 2: "Direktora kantonalnog zavoda osiguranja imenuje i razrješava vlada kantona na prijedlog
kantonalnog ministra." Every cantonal institute; the federal one has its own rule (st. 5). In force on the eighth day
after 25. 12. 1997 (čl. 129). -/
def governmentAppoints : Norm Situation Conduct :=
  { source := zzo "čl. 105 st. 2"
    enacted := 19980102
    scope := fun s => 19980102 ≤ s.day ∧ s.institute ≠ .federalni ∧ s.office = .direktor
    deontic := .duty fun _ c => c.issuer = .vladaKantona ∧ c.onMinistersProposal = true }

/-- The director of the ZDK institute is to be appointed today. -/
def witness : Situation :=
  { day := 20261224, institute := .zavodZDK, office := .direktor, act := .imenovanje }

/-- Witness: the ZDK institute needs a new director and the cantonal minister has proposed one. The canton's law makes
the appointment the governing board's act, to which the Government only consents; the Federation's law makes it the
cantonal government's own act. One act has one issuer. The two laws belong to different legal orders and neither
yields. -/
theorem conflict : GenuineConflict boardAppoints governmentAppoints := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [boardAppoints, governmentAppoints, zdk, zzo]) id id⟩
  intro c ⟨hb, hg⟩
  have e := hb.1.symm.trans hg.1
  cases e

/-- Another canton's institute is no case of the conflict: the ZDK law does not govern it. -/
theorem no_conflict_other_canton {s : Situation} (h : s.institute = .drugiKantonalni) :
    ¬ GenuineConflictAt boardAppoints governmentAppoints s := by
  intro hg
  have e := h.symm.trans hg.1.1.1.2.1
  cases e

end BihLaw.Findings.Bih1051CrossCheck
