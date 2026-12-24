import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1203: governing board of a public kindergarten founded by a municipality in Kanton Sarajevo: representatives of the founder, the Ministry, the parents and the expert associates (Zakon o predškolskom odgoju i obrazovanju čl. 46 st. 1) vs members chosen on parity of the founder, the parents' council and the professional staff (state Okvirni zakon čl. 36 st. 2): **no conflict proved, rejected**

Formalized in MH-959. The candidate rests on the framework excluding a fourth group from the board; the module shows
that on the reading the certified BIH-0261's cross-check gives the same sentence a board honours both articles.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1:
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na
osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske
ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske
ustanove.'
st. 3: the competition is run by a commission 'u kojoj su po jedan predstavnik osnivača, vijeća roditelja i predškolske
ustanove'. st. 5: 'Sastav upravnog odbora predškolske ustanove mora odražavati nacionalnu strukturu djece i roditelja,
osoblja i osnivača …'.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21,
31/22; amending laws applied by hand, MH-808; none touched the articles cited here), čl. 46 st. 1:
'Broj članova upravnog odbora određuje se osnivačkim aktom u skladu sa Zakonom, a sačinjavaju ga predstavnici osnivača,
Ministarstva, roditelja, odnosno staratelja … i stručnih saradnika predškolske ustanove.' st. 3 has a rule of its own only
where the Canton is the founder. čl. 19 st. 2: a municipal council or the City council may found a public institution.

Modelling choices.
* Situation: a public preschool institution whose founder is a municipality or the City. Conduct: the number of members
  of each group; the expert associates ('stručni saradnici') belong to the framework's 'stručno osoblje'.
* The cantonal article fixes no numbers: the founding act does. Its duty is at least one member of each of the four groups
  and none from elsewhere.
* The framework's sentence, `Reading`:
  `.relation`: parity orders the three groups it names among themselves (equal numbers) and says nothing about others.
  This is how the cross-check of the certified BIH-0261 reads it (it has a field for other members, and parity does not
  constrain them; the first module has no such field). The sentence has no word of exclusion ('samo', 'isključivo'), and čl. 35 leaves the bodies' competences and the
  management procedures to the cantons' laws.
  `.closed`: every member comes from one of the three groups. st. 3 and st. 5, which name the same three, speak for it.
* A conflict needs that **no** conduct honours both. On `.relation` one does (`compatible`); on `.closed` none does
  (`collide_closed`). An unwritten exclusion is not a safe ground for a certified conflict.
-/

namespace BihLaw.Findings.Bih1203

/-- A preschool institution in Kanton Sarajevo not founded by the Canton. -/
structure Institution where
  /-- A public institution ('javna ustanova', KS čl. 19 st. 2). -/
  isPublic : Bool
  deriving Repr

/-- The board: members of each group. -/
structure Board where
  founder : Nat
  ministry : Nat
  parents : Nat
  /-- Expert associates ('stručni saradnici'), part of the professional staff. -/
  associates : Nat
  /-- Others of the professional staff. -/
  otherProfessional : Nat
  deriving Repr

/-- The two readings of framework čl. 36 st. 2 on members outside the three groups. -/
inductive Reading where
  | relation
  | closed
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- Framework čl. 36 st. 2: 'Članovi upravnog odbora biraju se … po principu paritetne zastupljenosti osnivača, vijeća
roditelja i stručnog osoblja predškolske ustanove …' (st. 1: the board of a public institution).

Conditions encoded: a public preschool institution. Compliant: the same positive number of members from each of the three
groups; on `.closed` also no member of the Ministry, who belongs to none of them. -/
def framework (r : Reading) : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => 0 < b.founder ∧ b.founder = b.parents ∧
       b.parents = b.associates + b.otherProfessional ∧ (r = .closed → b.ministry = 0) } :
    Duty Institution Board).toNorm

/-- KS čl. 46 st. 1: '… a sačinjavaju ga predstavnici osnivača, Ministarstva, roditelja, odnosno staratelja … i stručnih
saradnika predškolske ustanove.'

Conditions encoded: every institution the Canton did not found. Compliant: at least one member of each of the four groups
and none of the professional staff who is not an expert associate. -/
def ksComposition : Norm Institution Board :=
  ({ source := ksSource "čl. 46 st. 1"
     applies := fun _ => True
     compliant := fun _ b => 0 < b.founder ∧ 0 < b.ministry ∧ 0 < b.parents ∧ 0 < b.associates ∧
       b.otherProfessional = 0 } : Duty Institution Board).toNorm

/-- A board of one representative each of the founder, the Ministry, the parents and the expert associates honours both
articles: the three groups of the framework are equal. No collision in any situation. -/
theorem compatible (i : Institution) : ¬ Collide (framework .relation) ksComposition i := by
  intro ⟨_, _, h⟩
  exact h { founder := 1, ministry := 1, parents := 1, associates := 1, otherProfessional := 0 }
    ⟨⟨by decide, rfl, rfl, fun h => Reading.noConfusion h⟩, by decide, by decide, by decide, by decide, rfl⟩

/-- So there is no genuine conflict in any situation. -/
theorem no_genuine : ¬ GenuineConflict (framework .relation) ksComposition :=
  fun ⟨i, h⟩ => compatible i h.1

/-- The candidate's collision, on the reading not taken: if every member had to come from one of the three groups, the
Ministry's representative could not sit. -/
theorem collide_closed : Collide (framework .closed) ksComposition { isPublic := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro b ⟨⟨_, _, _, h⟩, _, h2, _⟩
  have := h rfl
  omega

end BihLaw.Findings.Bih1203
