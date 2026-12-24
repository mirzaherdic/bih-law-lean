import BihLaw.Defeasible

/-!
# BIH-1202, cross-check (MH-1252)

The governing board of a public preschool institution founded by Kanton Sarajevo. Written from the claim and the articles
only, without the first module.

* Kanton Sarajevo, Zakon o predškolskom odgoju i obrazovanju, čl. 46 st. 3: five members, one named by the Ministry, two
  representatives of the parents, two of the employees.
* State, Okvirni zakon o predškolskom odgoju i obrazovanju, čl. 36 st. 2: members chosen on the principle of parity of
  the founder, the parents' council and the professional staff.
-/

namespace BihLaw.Findings.Bih1202CrossCheck

inductive Osnivac where
  | kanton
  | opcinaIliGrad
  | drugoLice
  deriving DecidableEq

/-- The composition of a preschool institution's governing board. -/
structure Ustanova where
  /-- The institution is registered for preschool education in Kanton Sarajevo (KS čl. 3; state čl. 3). -/
  registriranaUKantonuSarajevo : Bool
  /-- Public institution (KS čl. 19 st. 2; state čl. 18 st. 2). -/
  javna : Bool
  osnivac : Osnivac

/-- The board's members by whom they represent. -/
structure Odbor where
  /-- Named by the canton's Ministry; where the canton is the founder, the founder's representatives. -/
  predstavniciOsnivaca : Nat
  /-- Representatives of the parents, whom the parents' council proposes (KS čl. 51 st. 4 'predlaganje predstavnika
  roditelja za člana upravnog odbora'; state čl. 38 st. 3 tač. e) 'kandidira predstavnika roditelja u upravni odbor'). -/
  predstavniciRoditelja : Nat
  /-- Employees of the institution who are professional staff ('stručno osoblje'). -/
  strucnoOsoblje : Nat
  /-- Other employees. -/
  ostaliZaposlenici : Nat
  /-- Members representing nobody of the above. -/
  drugi : Nat

def ksIzvor (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
  article := article

def bihIzvor (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 88/07"
  article := article

/-- KS čl. 46 st. 3: 'Upravni odbor predškolske ustanove kao javne ustanove kojoj je osnivač Kanton broji pet članova, a
sačinjavaju ga jedan predstavnik kojeg imenuje Ministarstvo, dva predstavnika roditelja djece i dva predstavnika iz reda
zaposlenika predškolske ustanove.' The two employees may or may not be professional staff. -/
def ks : Norm Ustanova Odbor where
  source := ksIzvor "čl. 46 st. 3"
  enacted := 20080801
  scope := fun s => s.registriranaUKantonuSarajevo = true ∧ s.javna = true ∧ s.osnivac = .kanton
  deontic := .duty fun _ c =>
    c.predstavniciOsnivaca = 1 ∧ c.predstavniciRoditelja = 2 ∧ c.strucnoOsoblje + c.ostaliZaposlenici = 2 ∧
      c.drugi = 0

/-- State čl. 36 st. 1: 'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' St. 2: 'Članovi upravnog
odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog
osoblja predškolske ustanove u skladu s procedurom koja se utvrđuje propisima …'. Parity is an equal number for each of
the three. Cantonal rules set the procedure, not the proportions. Whether other members may be added is left open here
(the weaker duty). It binds the canton and its institutions (čl. 3, čl. 51). -/
def okvirni : Norm Ustanova Odbor where
  source := bihIzvor "čl. 36 st. 2"
  enacted := 20071121
  scope := fun s => s.registriranaUKantonuSarajevo = true ∧ s.javna = true
  deontic := .duty fun _ c =>
    c.predstavniciOsnivaca = c.predstavniciRoditelja ∧ c.predstavniciRoditelja = c.strucnoOsoblje

/-- Witness: a public kindergarten founded by Kanton Sarajevo. Its board must have one member named by the Ministry and
two representatives of the parents, so the founder and the parents are not represented equally, whoever the two
employees are. The laws belong to different legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict ks okvirni := by
  refine ⟨⟨true, true, .kanton⟩, ⟨?_, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro c ⟨⟨h1, h2, _, _⟩, h3, _⟩
    omega

end BihLaw.Findings.Bih1202CrossCheck
