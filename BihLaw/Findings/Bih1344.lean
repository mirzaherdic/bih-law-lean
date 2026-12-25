import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1344: filling a vacant post of an employee (namještenik) in Županija Posavska by a public competition with no internal advertisement before it: Posavina čl. 62 st. 1 vs FBiH Zakon o namještenicima čl. 21 st. 1, 23 st. 1

Formalized in MH-1012. "Posavina" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

Posavina:
* čl. 61 st. 1: the head 'prvo razmatra može li na to radno mjesto premjestiti namještenika koji se nalazi u istom tijelu državne službe'.
* čl. 62 st. 1: 'Ako se upražnjeno radno mjesto namještenika ne popuni na način predviđen člankom 61. ovog Zakona, popunjavanje
  upražnjenog radnog mjesta obavit će se putem javnog natječaja.' St. 3: before publishing it the head of a cantonal body must obtain
  the consent of the Government.
* The part on employees (čl. 59–72) knows no internal advertisement, and čl. 72 does not extend the 'interni natječaj' of čl. 27 to them. It
  does extend 'sporazumno preuzimanje' (čl. 25): a take-over by agreement, also without an advertisement.

ZN:
* čl. 19 st. 1: the head first considers a move inside the body.
* čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog organa
  državne službe o čemu se objavljuje interni oglas.' St. 2: open to employees of the bodies of all levels in the Federation.
* čl. 23 st. 1: 'Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se popuna tog radnog mjesta vrši
  putem javnog oglašavanja.'

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is a vacant post no move inside the body has filled; the conduct is whether a public competition is held and whether an
  internal advertisement came before it.
* Čl. 62 st. 1 orders the public competition and is silent on anything before it. It does not forbid a voluntary internal advertisement:
  a head whose internal advertisement fails and who then holds the competition meets both laws (`both_can_be_met`). So čl. 62 is encoded as
  what it lets the head do, a competition at once; ZN forbids that. The pair is a permission against a duty, not two duties.
* The consent of the Government is a condition for cantonal bodies only, as čl. 62 st. 3 words it.
* ZN fills some posts with no advertisement at all (a trainee, čl. 38; a redundant employee, čl. 39 st. 3). They are filled by no public
  competition either, so they are no exception for the conduct modelled here.
* Fixed-term posts are outside ZN čl. 21: čl. 30 st. 7 sends them to 'čl. od 23. do 26.' only (condition `openEnded`, added in the cross-check,
  MH-1327; `no_collision_fixed_term`).
* Bodies: the cantonal and municipal administration bodies (Posavina čl. 1 st. 2, ZN čl. 1), in both norms. The services of Posavina čl. 81
  (the Assembly's staff, attorneys, courts, prosecutors) are left out: there the law applies only 'ako posebnim zakonom nije drugačije
  propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in these
  bodies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1344

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- Whose body it is (Posavina čl. 1 st. 2, ZN čl. 1). -/
inductive Level where
  | cantonal
  | municipal
  /-- A service of čl. 81, or a body outside the canton. -/
  | other
  deriving DecidableEq, Repr

/-- A post to be filled. -/
structure Vacancy where
  level : Level
  /-- 'upražnjeno radno mjesto namještenika' -/
  vacantEmployeePost : Bool
  /-- The post was filled by a move inside the body (Posavina čl. 61, ZN čl. 19). -/
  filledInternally : Bool
  /-- 'prethodna suglasnost Vlade za popunu' (Posavina čl. 62 st. 3) -/
  governmentConsent : Bool
  /-- The post is filled for an indefinite term, not a fixed one (ZN čl. 30 st. 7). -/
  openEnded : Bool
  deriving DecidableEq, Repr

/-- How the head goes about filling the post. -/
structure Procedure where
  /-- A public competition ('javni natječaj', 'javno oglašavanje') is held. -/
  publicCompetition : Bool
  /-- Before it, an internal advertisement was published and did not fill the post. -/
  internalAdvertisementFirst : Bool
  deriving DecidableEq, Repr

/-- Posavina čl. 62 st. 1 with st. 3, čl. 1 st. 2 and čl. 61 (quoted above).

Conditions encoded: a cantonal or municipal body; a vacant employee post; not filled by a move inside the body; for a cantonal body, the
Government's consent. Allows: the public competition, whether or not anything was advertised before. -/
def cantonal : Norm Vacancy Procedure :=
  { source := zpSource "čl. 62 st. 1"
    enacted := 20131128
    scope := fun v => v.level ≠ .other ∧ v.vacantEmployeePost = true ∧ v.filledInternally = false ∧
      (v.level = .cantonal → v.governmentConsent = true)
    deontic := .permission fun _ p => p.publicCompetition = true }

/-- ZN čl. 21 st. 1 and 23 st. 1 with čl. 1 and 19 (quoted above).

Conditions encoded: a cantonal or municipal body; a vacant employee post; not filled by a move inside the body; filled for an
indefinite term (čl. 30 st. 7). Compliant: a public competition only after an internal advertisement that did not fill the post. -/
def federal : Norm Vacancy Procedure :=
  { source := znSource "čl. 21 st. 1, čl. 23 st. 1"
    enacted := 20050816
    scope := fun v => v.level ≠ .other ∧ v.vacantEmployeePost = true ∧ v.filledInternally = false ∧ v.openEnded = true
    deontic := .duty fun _ p => p.publicCompetition = true → p.internalAdvertisementFirst = true }

/-- Every vacancy for an indefinite term the cantonal article reaches is a collision. -/
theorem collide (v : Vacancy) (h : cantonal.scope v) (ho : v.openEnded = true) : Collide cantonal federal v :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1, ho⟩,
    ⟨true, false⟩, rfl, fun hf => Bool.noConfusion (hf rfl)⟩

/-- Witness: a post of an employee in a cantonal ministry is vacant, nobody in the ministry can be moved to it, and the Government has
consented to filling it. -/
def witness : Vacancy :=
  { level := .cantonal, vacantEmployeePost := true, filledInternally := false, governmentConsent := true,
    openEnded := true }

/-- In the witness čl. 62 has the head announce the public competition at once; ZN wants the internal advertisement, open to the employees
of all bodies in the Federation, first. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨by decide, rfl, rfl, fun _ => rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a head who advertises internally first, without success, and then holds the competition uses the cantonal permission and
meets ZN. -/
theorem both_can_be_met (v : Vacancy) (hv : cantonal.scope v) (ho : v.openEnded = true) : ∃ p : Procedure, p.publicCompetition = true ∧
    federal.scope v ∧ (p.publicCompetition = true → p.internalAdvertisementFirst = true) :=
  ⟨⟨true, true⟩, rfl, ⟨hv.1, hv.2.1, hv.2.2.1, ho⟩, fun _ => rfl⟩

/-- Control: a post filled by a move inside the body is outside both articles. -/
theorem no_collision_filled (v : Vacancy) (h : v.filledInternally = true) : ¬ Collide cantonal federal v :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

/-- Control: a fixed-term post is outside ZN čl. 21 (čl. 30 st. 7). -/
theorem no_collision_fixed_term (v : Vacancy) (h : v.openEnded = false) : ¬ Collide cantonal federal v :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2)

end BihLaw.Findings.Bih1344
