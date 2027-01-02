import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0802: recognition of an internship done abroad by a health worker with secondary education: by the cantonal Minister (ŽZH Zakon o zdravstvenoj zaštiti čl. 124 st. 1-2) vs by the federal minister (FBiH Zakon o zdravstvenoj zaštiti čl. 146 st. 1-2)

Canton: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22; čl. 124 is the text of 3/13). Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13;
čl. 146 is the text of 46/10). Federal rulebook on recognising internships and exams done abroad (Službene novine Federacije BiH 70/12, in force 30 August 2012). Formalized in MH-3122.

The same act. Both paragraphs are one sentence with another minister: an internship done abroad is recognised in full or in part where its programme does not substantially depart from those in force in the Federation, by a rješenje that is
final in the administrative procedure. 'Ministar' in the cantonal law is the cantonal minister; the law writes 'federalni ministar' for the other (čl. 52 st. 2 and 3). 'Vježbenički' and 'pripravnički staž' are the same.

The federal rulebook. Issued under čl. 146 st. 5 ('Federalni ministar će pravilnikom urediti uslove i način priznavanja …'), its čl. 5 st. 1 gives the recognition for workers with higher-school and secondary education to the cantonal minister. So
the cantonal law does what the rulebook says, and in practice the two agree. That does not remove the conflict of the two laws:
* the law itself names who recognises, for every worker (st. 1 'Federalni ministar može', st. 2 'Federalni ministar utvrđuje rješenjem'); st. 5 leaves the minister the conditions and the way of recognising, not the choice of another body;
* a rulebook cannot change the law it is issued under. Whether its čl. 5 st. 1 collides with čl. 146 is for the search of the rulebook (MH-3358).
An inference: whoever reads 'način priznavanja' as covering the body has an exception of čl. 146 st. 1 and 2, and nothing collides (`no_collision_if_rulebook_may_delegate`). This is the main doubt.

Modelling choices.
* Each text names one body for one rješenje, so each is a duty on who issues it, as in BIH-0463. If each minister only recognised for purposes of their own, both could: `no_collision_if_cumulative`.
* Federal čl. 145 st. 1 leaves the professional exam of workers with secondary education to the cantonal ministry; it says nothing of the recognition.
* Two legal orders and no clause: nothing settles the pair. No constitutional priority is encoded, as in BIH-0458.
-/

namespace BihLaw.Findings.Bih0802

inductive Education where
  /-- 'visoke stručne spreme'. -/
  | university
  /-- 'više stručne spreme'. -/
  | higherSchool
  /-- 'srednje stručne spreme'. -/
  | secondary
  deriving DecidableEq, Repr

/-- A request by a health worker in the Županija Zapadnohercegovačka to recognise an internship. -/
structure Request where
  education : Education
  doneAbroad : Bool
  /-- The programme 'bitno ne odstupa od programa koji su važeći na teritoriji Federacije'. -/
  programmeComparable : Bool
  deriving Repr

inductive Minister where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- The rješenje that recognises the internship. -/
structure Ruling where
  issuedBy : Minister
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima i načinu priznavanja pripravničkog staža i stručnog ispita zdravstvenih radnika koji je obavljen i položen u inostranstvu",
    gazette := "Službene novine Federacije BiH 70/12", article }

/-- Cantonal čl. 124 st. 2: 'Ministar utvrđuje rješenjem priznavanje vježbeničkog staža iz stavka (1) ovoga članka koje je konačno u upravnom postupku …', with st. 1: 'Ministar može vježbenički staž obavljen u inozemstvu zdravstvenih
djelatnika srednje stručne spreme priznati u cijelosti ili djelomice ako program … bitno ne odstupa od programa koji su važeći na teritoriju Federacije.' -/
def cantonalRecognition : Norm Request Ruling :=
  { source := cantonSrc "čl. 124 st. 1-2"
    enacted := 20130216
    scope := fun r => r.doneAbroad = true ∧ r.programmeComparable = true ∧ r.education = .secondary
    deontic := .duty fun _ x => x.issuedBy = .cantonal }

/-- Federal čl. 146 st. 2: 'Federalni ministar utvrđuje rješenjem priznavanje pripravničkog staža iz stava 1. ovog člana koje je konačno u upravnom postupku …', with st. 1: 'Federalni ministar može pripravnički staž obavljen u inostranstvu
priznati u cjelosti ili djelimično, ako program … bitno ne odstupa od programa koji su važeći na teritoriji Federacije.' No level of education is named. -/
def federalRecognition : Norm Request Ruling :=
  { source := federalSrc "čl. 146 st. 1-2"
    enacted := 20100810
    scope := fun r => r.doneAbroad = true ∧ r.programmeComparable = true
    deontic := .duty fun _ x => x.issuedBy = .federal }

def witness : Request := { education := .secondary, doneAbroad := true, programmeComparable := true }

/-- The witness in words: in 2027 a nurse from Široki Brijeg with a recognised Croatian secondary-school certificate asks for the internship done in Croatia, under a comparable programme, to be recognised. Cantonal čl. 124 has the cantonal
Minister issue the rješenje, federal čl. 146 the federal minister. -/
theorem conflict : GenuineConflict cantonalRecognition federalRecognition :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Minister.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a worker with a university or higher-school education the cantonal article says nothing. -/
theorem no_collision_other_education (r : Request) (h : r.education ≠ .secondary) : ¬ Collide cantonalRecognition federalRecognition r :=
  fun ⟨⟨⟨_, _, hs⟩, _⟩, _⟩ => h hs

/-- Rulebook 70/12 čl. 5 st. 1: 'Federalni ministar zdravstva … obavlja priznavanje pripravničkog staža za zdravstvene radnike visoke stručne spreme, a nadležni kantonalni ministar zdravstva … za zdravstvene radnike više i srednje stručne
spreme.' -/
def delegated : Exception Request :=
  { source := rulebookSrc "čl. 5 st. 1", holds := fun r => r.education ≠ .university }

/-- Federal čl. 146 if its st. 5 let the rulebook name another body. -/
def federalIfDelegable : Norm Request Ruling := { federalRecognition with exceptions := [delegated] }

/-- The main doubt: on that reading nothing collides. -/
theorem no_collision_if_rulebook_may_delegate (r : Request) : ¬ Collide cantonalRecognition federalIfDelegable r := by
  intro ⟨⟨⟨_, _, hs⟩, _⟩, ⟨_, he⟩, _⟩
  exact he delegated (List.mem_singleton.2 rfl) (fun h => Education.noConfusion (hs.symm.trans h))

/-- The rješenja issued, if each minister recognised only for purposes of their own. -/
structure Rulings where
  byCantonal : Bool
  byFederal : Bool

def cantonalForItself : Norm Request Rulings :=
  { source := cantonalRecognition.source, scope := cantonalRecognition.scope, deontic := .duty fun _ x => x.byCantonal = true }

def federalForItself : Norm Request Rulings :=
  { source := federalRecognition.source, scope := federalRecognition.scope, deontic := .duty fun _ x => x.byFederal = true }

/-- The cumulative reading, not taken: both rješenja can be issued. Neither text points to it. -/
theorem no_collision_if_cumulative (r : Request) : ¬ Collide cantonalForItself federalForItself r :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0802
