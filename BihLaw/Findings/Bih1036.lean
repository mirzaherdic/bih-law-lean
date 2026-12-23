import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1036: the integral development programme in a social welfare institution for children without parental care in Bosansko-podrinjski kanton Goražde (Zakon o predškolskom odgoju i obrazovanju čl. 35 st. 2–3) vs the compulsory form carried out exclusively by preschool institutions (čl. 16 st. 2): no collision

Rejected in MH-915.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 touched neither article):
* čl. 16 st. 1: 'U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu
  predškolskog uzrasta.' st. 2: 'Obavezni vid iz stava 1. ovog člana isključivo provode predškolske ustanove …'
* čl. 35 st. 2: the integral programme is made up of programmes by age, among them 'obavezno odgojno-obrazovni program u
  6-toj godini života'. st. 3: 'Cjeloviti razvojni program obavezno se ostvaruje u ustanovi predškolskog odgoja i
  obrazovanja i ustanovi socijalne zaštite za djecu bez roditeljskog staranja.'

The question is whether čl. 35 st. 3 names who carries the programme out or where (`Reading`).
* `Reading.place`, taken here: the programme must take place in the home; a preschool institution carries it out there.
  Reasons: (1) čl. 35 st. 3 is impersonal and local ('se ostvaruje u ustanovi'), while čl. 16 st. 2 names the performer
  ('provode predškolske ustanove'). (2) The act itself has preschool institutions work on the premises of such
  institutions: čl. 37 st. 2 'uz cjeloviti razvojni program može izvoditi u svim predškolskim ustanovama …, naročito u
  vrtićima sa integrativnim grupama u specijalnim zavodima, osnovnim školama i ustanovama socijalne zaštite'; čl. 63 st. 3
  'odjeljenja predškolskih ustanova u bolnicama'. (3) The integral programme is one of the programmes used 'u
  predškolskim ustanovama' (čl. 33 st. 1 tač. a, čl. 34 st. 1), and preschool education is carried out in public and
  private preschool institutions (čl. 18 st. 1). (4) Of two readings of one act, the one that lets both provisions stand
  is preferred.
* `Reading.performer`: the home itself carries the programme out. `performer_reading_genuine` records that the pair would
  then be a genuine conflict and not one settled by *lex specialis*, unlike BIH-0674 (Tuzlanski kanton): čl. 16 st. 2
  covers only the compulsory year, but also the separate programme for children before school (čl. 33 st. 1 tač. e,
  čl. 39), and čl. 35 st. 3 only the integral programme, but at every age, so the conditions cross. The rejection thus
  rests on the reading alone.
-/

namespace BihLaw.Findings.Bih1036

/-- A programme for the preschool children housed in a home for children without parental care. -/
structure Programme where
  /-- The integral development programme (čl. 35), not another programme of čl. 33 st. 1. -/
  integral : Bool
  /-- It is the compulsory form of the year before primary school (čl. 16 st. 1–2; čl. 35 st. 2, fourth indent; čl. 39). -/
  compulsoryYear : Bool
  deriving Repr

inductive Body where
  /-- a preschool institution -/
  | preschool
  /-- the social welfare institution for children without parental care, not registered as a preschool institution -/
  | home
  deriving Repr, DecidableEq

/-- Who carries the programme out for these children, and on whose premises. -/
structure Conduct where
  performer : Body
  premises : Body
  deriving Repr

inductive Reading where
  | place
  | performer
  deriving Repr, DecidableEq

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- čl. 35 st. 3. Conditions encoded: the integral programme, for children housed in the home (the situation type).
Compliant: it takes place in the home; on the performer reading, the home also carries it out. -/
def integralProgramme (r : Reading) : Norm Programme Conduct :=
  { source := bpkSource "čl. 35 st. 3"
    scope := fun p => p.integral = true
    deontic := .duty fun _ c =>
      match r with
      | .place => c.premises = .home
      | .performer => c.premises = .home ∧ c.performer = .home }

/-- čl. 16 st. 2. Conditions encoded: the compulsory form of the year before primary school. Compliant: a preschool
institution carries it out; the premises are not named. -/
def compulsoryForm : Norm Programme Conduct :=
  { source := bpkSource "čl. 16 st. 2"
    scope := fun p => p.compulsoryYear = true
    deontic := .duty fun _ c => c.performer = .preschool }

/-- A preschool institution carries the programme out in the home: both provisions are honoured, in every case. -/
theorem no_collision (p : Programme) : ¬ Collide (integralProgramme .place) compulsoryForm p :=
  fun ⟨_, _, h⟩ => h { performer := .preschool, premises := .home } ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (integralProgramme .place) compulsoryForm :=
  fun ⟨p, h⟩ => no_collision p h.1

/-- On the reading not taken the pair would be a genuine conflict: the integral programme of a child in its sixth year,
and conditions that cross (the integral programme of a two-year-old; the separate programme before school). -/
theorem performer_reading_genuine : GenuineConflict (integralProgramme .performer) compulsoryForm := by
  refine ⟨{ integral := true, compulsoryYear := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { integral := true, compulsoryYear := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { integral := false, compulsoryYear := true }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h1, h2⟩
  exact Body.noConfusion (h1.2.symm.trans h2)

end BihLaw.Findings.Bih1036
