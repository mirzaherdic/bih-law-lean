import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0286: director of a preschool institution with a teaching degree and four years' experience: may not be appointed (Zakon o predškolskom odgoju i obrazovanju čl. 65 st. 3, 6: at least five years) vs may be appointed (Pedagoški standardi i normativi za predškolski odgoj i obrazovanje čl. XII st. 1: at least three years)

Formalized in MH-646.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26, original), čl. 65 st. 1: the
governing board appoints the director of a public preschool institution by public competition, with the founder's
consent; st. 7: the founder appoints the director of a private one. st. 3: 'Za direktora predškolske ustanove može biti
imenovano lice koje, pored općih uvjeta, u pogledu stručne spreme ima VI ili VII stepen stručne spreme odnosno I, II i
III ciklus bolonjskog visokoobrazovnog procesa ili ekvivalent nastavničkog, ekonomskog ili pravnog usmjerenja odnosno
ispunjava uvjete stručne spreme stručnog saradnika iz oblasti pedagogije, specijalne pedagogije ili psihologije i ima
najmanje pet godina radnog iskustva u struci.' st. 6: 'Izuzetno, za direktora predškolske ustanove može biti imenovan
istaknuti, u praksi dokazani nastavnik/profesor predškolskog odgoja i obrazovanja i ima najmanje pet godina radnog
iskustva na poslovima u nastavi ili na pedagoško-psihološkim poslovima ili drugim poslovima stručnog saradnika, …'
čl. 96 st. 2: 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se postojeći
Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj:
27/18, 31/21, 26/22 i 25/25).'

Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (Službeni glasnik Unsko-sanskog kantona 27/18,
31/21, 26/22, 25/25; čl. XII as in corpus), čl. XII st. 1: 'Za direktora predškolske ustanove može biti imenovano lice
koje pored općih uvjeta ima i višu ili visoku školu nastavnog smjera i najmanje tri godine radnog iskustva u struci.'

Modelling choices.
* Situation: a candidate for director: the general conditions, the degree (VI or VII level or a Bologna cycle, which
  the standards call 'viša ili visoka škola'), its orientation, the professional associate's qualification, whether the
  candidate is an outstanding preschool teacher of st. 6, and the years of experience 'u struci' (for st. 6, in
  teaching or associate's work; one number here, which only widens st. 6).
* Conduct: whether the board (or the founder) appoints the candidate.
* **The reading of the law's 'može biti imenovano'.** st. 6 opens with 'Izuzetno' and admits, as an exception, a
  candidate st. 3 does not: an exception presupposes that st. 3 closes the circle of who may be appointed. So the law
  reads: only a candidate who meets st. 3, or exceptionally st. 6, may be appointed (a duty). Both require at least
  five years. The standards' clause has no such exception and no 'samo'; read as the certified BIH-0262 read the law's
  identical words, it is a permission to appoint the candidate it describes.
* The opposite case (a lawyer or economist with five years: the law allows, the standards' clause does not cover) is
  no collision on this reading, since the standards' clause forbids nothing; it is not modelled.
* General conditions (law čl. 42 st. 1, among them tač. c 'odgovarajuću diplomu, odnosno stepen stručne spreme utvrđen
  ovim Zakonom ili Pedagoškim standardima'): a fact met in the witness. Tač. c concerns the diploma, not the years of
  experience on which the norms collide.
* Priority: a law against the standards it keeps in application: `superior` names the law as the norm to apply, but
  specialis and posterior do not reach across ranks and neither yields (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0286

/-- A candidate for director of a preschool institution in the canton. -/
structure Candidate where
  /-- The general conditions (law čl. 42 st. 1). -/
  generalConditions : Bool
  /-- A VI or VII level degree or a Bologna cycle ('viša ili visoka škola' in the standards). -/
  higherDegree : Bool
  /-- Of a teaching orientation ('nastavničkog usmjerenja'; 'nastavnog smjera'). -/
  teaching : Bool
  /-- Of an economic or legal orientation. -/
  economicOrLegal : Bool
  /-- Meets the qualification of a professional associate in pedagogy, special pedagogy or psychology. -/
  associate : Bool
  /-- An outstanding preschool teacher proven in practice, with the qualities of law čl. 65 st. 6. -/
  outstandingPreschoolTeacher : Bool
  /-- Years of experience in the profession. -/
  years : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25",
    article := article }

/-- The conditions of law čl. 65 st. 3. -/
def meetsSt3 (c : Candidate) : Prop :=
  c.generalConditions = true ∧
    ((c.higherDegree = true ∧ (c.teaching = true ∨ c.economicOrLegal = true)) ∨ c.associate = true) ∧
    5 ≤ c.years

/-- The conditions of law čl. 65 st. 6. -/
def meetsSt6 (c : Candidate) : Prop :=
  c.outstandingPreschoolTeacher = true ∧ 5 ≤ c.years

/-- Law čl. 65 st. 3 with st. 6 ('Izuzetno, …'): see the module doc.

Conditions encoded: the appointment of a director of a preschool institution (every case). Compliant: a candidate who
is appointed meets st. 3 or st. 6. -/
def lawConditions : Norm Candidate Bool :=
  { source := lawSource "čl. 65 st. 3"
    scope := fun _ => True
    deontic := .duty fun c appoint => appoint = true → meetsSt3 c ∨ meetsSt6 c }

/-- Standards čl. XII st. 1: 'Za direktora predškolske ustanove može biti imenovano lice koje pored općih uvjeta ima i višu
ili visoku školu nastavnog smjera i najmanje tri godine radnog iskustva u struci.'

Conditions encoded: the general conditions, a higher degree of a teaching orientation, at least three years. Allowed:
appointing the candidate. -/
def standardsConditions : Norm Candidate Bool :=
  { source := standardsSource "čl. XII st. 1"
    scope := fun c => c.generalConditions = true ∧ c.higherDegree = true ∧ c.teaching = true ∧ 3 ≤ c.years
    deontic := .permission fun _ appoint => appoint = true }

/-- Witness: a preschool teacher with a VII level degree in preschool education (a teaching orientation), who meets the
general conditions and has worked four years in a kindergarten, applies to be director of a public kindergarten in the
canton; the candidate is not an outstanding teacher of st. 6 (who would need five years too). -/
def witness : Candidate :=
  { generalConditions := true, higherDegree := true, teaching := true, economicOrLegal := false,
    associate := false, outstandingPreschoolTeacher := false, years := 4 }

/-- In the witness the standards allow the board to appoint the candidate (three years suffice), and the law forbids it
(st. 3 and st. 6 both need five). A law against a bylaw: genuine. -/
theorem conflict : GenuineConflict lawConditions standardsConditions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      ⟨true, rfl, fun h => by
        rcases h rfl with ⟨_, _, h5⟩ | ⟨_, h5⟩ <;> exact absurd h5 (by decide)⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Even an outstanding preschool teacher (st. 6) with four years collides: st. 6 needs five years too. -/
theorem conflict_outstanding :
    Collide lawConditions standardsConditions { witness with outstandingPreschoolTeacher := true } :=
  ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, fun h => by
      rcases h rfl with ⟨_, _, h5⟩ | ⟨_, h5⟩ <;> exact absurd h5 (by decide)⟩⟩

/-- Control: with five years' experience the same teacher meets both, and nothing collides. -/
theorem no_collision_five_years :
    ¬ Collide lawConditions standardsConditions { witness with years := 5 } := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn (fun _ => Or.inl ⟨rfl, Or.inl ⟨rfl, Or.inl rfl⟩, by decide⟩)

end BihLaw.Findings.Bih0286
