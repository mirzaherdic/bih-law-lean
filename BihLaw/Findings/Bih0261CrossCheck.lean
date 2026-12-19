import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0261, cross-check (MH-666)

Second, independent formalization of BIH-0261 (`docs/method/cross-check.md`), written from the claim in MH-666 and
the articles in `corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik
Unsko-sanskog kantona 5/26) and `corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`
(Službeni glasnik BiH 88/07), before the first module was opened.

**The texts.**

* USK Zakon čl. 62 st. 1: "Organ upravljanja u predškolskoj ustanovi je upravni odbor. Upravni odbor javne
  predškolske ustanove imenuje i razrješava osnivač." St. 2: "Upravni odbor javne predškolske ustanove ima pet
  članova. Dva člana imenuju se iz reda osnivača, dva iz reda stručnih zaposlenika predškolske ustanove i jedan iz
  reda roditelja." St. 5: "Člana upravnog odbora iz reda roditelja predlaže vijeće roditelja predškolske ustanove."
  St. 10: "Upravni odbor nije obavezan organ privatne predškolske ustanove." čl. 13 st. 3, 4: a public preschool
  institution is founded by the Assembly of the canton, or by a town or municipality. čl. 74 st. 3 tač. f: the
  parents' council "kandidira predstavnika roditelja u upravni odbor".
* Okvirni zakon čl. 36 st. 1: "Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor." St. 2: "Članovi
  upravnog odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća
  roditelja i stručnog osoblja predškolske ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje
  donose nadležne obrazovne vlasti i predškolske ustanove." čl. 38 st. 3 tač. e: the parents' council "kandidira
  predstavnika roditelja u upravni odbor".
* Okvirni zakon čl. 3: the bodies competent for the education system in the cantons of the Federation ("nadležne
  obrazovne vlasti") and the registered institutions "obavezni su primjenjivati i poštivati principe i norme
  utvrđene ovim zakonom"; čl. 51: the cantons "obavezni su donijeti svoje zakone i uskladiti ih s ovim zakonom"
  within six months; čl. 18 st. 2: public preschool institutions are founded by the competent education
  authorities. So čl. 36 governs a public preschool institution of Unsko-sanski kanton.

**The model.** The situation is the constitution of the governing board of a preschool institution: whether it is
public and whether it is in Unsko-sanski kanton (founded under the cantonal law). The conduct is the board's
composition: how many members come from the founder, from the professional staff, from the parents (through the
parents' council), and from anyone else.

* *USK čl. 62 st. 2* (`cantonal`): in a public preschool institution of the canton, exactly two founder members,
  two staff members, one parent member and no one else (five members).
* *Okvirni zakon čl. 36 st. 2* (`state`): in a public preschool institution, the founder, the parents' council and
  the professional staff are represented paritetno: the same number of members from each.

**Readings.**

* 'po principu paritetne zastupljenosti' is read as the same number of members for each of the three named
  groups ('paritet': equality). Any reading that requires equal numbers (whether or not further members may sit)
  gives the clash: 2 founder members against 1 parent member. Only a reading of 'paritetna' as merely 'balanced'
  or 'fair' (no equality of numbers) would remove it; the word does not bear it.
* USK "iz reda roditelja", the member the parents' council proposes (st. 5), is the parents' council's share of
  čl. 36 st. 2; "stručnih zaposlenika" is the "stručnog osoblja".
* "u skladu s procedurom koja se utvrđuje propisima … nadležne obrazovne vlasti" leaves the procedure, not the
  principle of parity, to the cantons; it is not a clause by which čl. 36 yields to cantonal law. No other article
  of either act says which prevails (searched: čl. 1, 3, 35, 51 of the Okvirni zakon; čl. 1, 13, 62, 95, 96 of the
  cantonal law).
* Other differences, not part of the claim and not modelled: the cantonal law has the staff members elected by all
  employees (čl. 62 st. 4) where čl. 36 st. 2 has every member chosen by public competition; and the census for
  the national composition (čl. 62 st. 6 "važećem popisu" against čl. 36 st. 5 "iz 1991. godine").

**Priority.** A state law and a cantonal law: different legal orders, neither yields (`unsettled_of_order_ne`).
Specialis and posterior do not reach across legal orders, so the collision is genuine.
-/

namespace BihLaw.Findings.Bih0261CrossCheck

open BihLaw

/-- The constitution of a preschool institution's governing board. -/
structure Situation where
  /-- "javna predškolska ustanova" (USK čl. 62 st. 2; Okvirni zakon čl. 36 st. 1) -/
  publicInstitution : Bool
  /-- the institution is in Unsko-sanski kanton, under its Zakon o predškolskom odgoju i obrazovanju (čl. 13) -/
  inUSK : Bool
  deriving DecidableEq, Repr

/-- The board's composition, by where each member comes from. -/
structure Conduct where
  /-- "iz reda osnivača" / "osnivača" -/
  fromFounder : Nat
  /-- "iz reda stručnih zaposlenika" / "stručnog osoblja" -/
  fromStaff : Nat
  /-- "iz reda roditelja", proposed by the parents' council / "vijeća roditelja" -/
  fromParents : Nat
  /-- members from anyone else -/
  other : Nat
  deriving DecidableEq, Repr

def usk : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26"
    article := "čl. 62 st. 2" }

def okvirni : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07"
    article := "čl. 36 st. 2" }

/-- The composition USK čl. 62 st. 2 prescribes: two, two, one, and no one else (five members). -/
def cantonalCompliant (c : Conduct) : Prop :=
  c.fromFounder = 2 ∧ c.fromStaff = 2 ∧ c.fromParents = 1 ∧ c.other = 0

/-- 'paritetna zastupljenost' of the founder, the parents' council and the staff: the same number from each. -/
def stateCompliant (c : Conduct) : Prop :=
  c.fromFounder = c.fromParents ∧ c.fromParents = c.fromStaff

/-- USK čl. 62 st. 2: "Upravni odbor javne predškolske ustanove ima pet članova. Dva člana imenuju se iz reda
osnivača, dva iz reda stručnih zaposlenika predškolske ustanove i jedan iz reda roditelja." Conditions: a public
preschool institution (st. 10 frees only private ones of the board) under the cantonal law. -/
def cantonal : Norm Situation Conduct :=
  { source := usk
    scope := fun s => s.publicInstitution = true ∧ s.inUSK = true
    deontic := .duty fun _ c => cantonalCompliant c }

/-- Okvirni zakon čl. 36 st. 2: "Članovi upravnog odbora biraju se … po principu paritetne zastupljenosti osnivača,
vijeća roditelja i stručnog osoblja predškolske ustanove …". Conditions: the board of a public preschool
institution (st. 1: "Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor"), anywhere in Bosnia and
Herzegovina (čl. 3, čl. 51). -/
def state : Norm Situation Conduct :=
  { source := okvirni
    scope := fun s => s.publicInstitution = true
    deontic := .duty fun _ c => stateCompliant c }

/-- The witness: the board of a public preschool institution of Unsko-sanski kanton. -/
def witness : Situation := { publicInstitution := true, inUSK := true }

/-- Each norm alone can be met in the witness: the clash is not an impossibility of either. -/
theorem cantonal_satisfiable : ∃ c, cantonalCompliant c :=
  ⟨⟨2, 2, 1, 0⟩, rfl, rfl, rfl, rfl⟩

theorem state_satisfiable : ∃ c, stateCompliant c :=
  ⟨⟨1, 1, 1, 0⟩, rfl, rfl⟩

/-- In the witness — the governing board of a public preschool institution of Unsko-sanski kanton — the cantonal law
requires two founder members and one parent member, and the state framework law, which binds the canton's
education authorities and institutions (čl. 3, 51), requires as many founder members as members from the parents'
council. No composition does both. The two norms are of different legal orders and neither yields, so no
reconciling rule decides it. -/
theorem conflict : GenuineConflict cantonal state := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ⟨rfl, by intro e he; cases he⟩, ?_⟩, ?_⟩
  · intro c ⟨⟨h1, _, h3, _⟩, h4, _⟩
    rw [h1, h3] at h4
    cases h4
  · exact unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih0261CrossCheck
