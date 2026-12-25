import BihLaw.Defeasible

/-!
# BIH-1672, cross-check (MH-1502)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

Whoever founds a health care institution must enclose an opinion on whether founding it is justified, given by the
public health institute **and** the chamber (health care law čl. 56 st. 1 and 2). The pharmacy rulebook lists what the
founder of a pharmacy encloses with the request for verification, and asks for the institute's opinion 'samo u slučaju
osnivanja apoteke kao javno-zdravstvene ustanove'. The question is a pharmacy founded by a private person.

The founding, the opinions and the sources defined here serve the module of BIH-1673 too.
-/

namespace BihLaw.Findings.Bih1672CrossCheck

/-! ## The founding -/

/-- The organizational form (Zakon o apotekarskoj djelatnosti čl. 3 st. 2, čl. 14 and 15; rulebook čl. 2 st. 1). -/
inductive Form where
  /-- 'apoteka zdravstvena ustanova' -/
  | institution
  /-- 'apoteka u privatnoj praksi' -/
  | privatePractice
  /-- a hospital pharmacy, a branch, a depot or a galenic laboratory: a part of an institution -/
  | partOfInstitution
  deriving DecidableEq

/-- Who may found a pharmacy as a health care institution (Zakon o apotekarskoj djelatnosti čl. 11 st. 1: 'općina,
kanton, domaće i strano fizičko, odnosno pravno lice'; Zakon o zdravstvenoj zaštiti čl. 53 st. 4, 5 and 6). -/
inductive Founder where
  | canton
  | municipality
  | person
  deriving DecidableEq

/-- An opinion on whether the founding is justified, as enclosed with the request. -/
inductive Opinion where
  | notEnclosed
  | unfavourable
  | favourable
  deriving DecidableEq

structure Founding where
  form : Form
  founder : Founder
  /-- the day the verification request was filed (`YYYYMMDD`) -/
  requestFiled : Nat

/-- 'apoteka kao javno-zdravstvena ustanova': one the canton or the municipality founds (Zakon o zdravstvenoj zaštiti
čl. 54 st. 2 and 3 on institutions in their ownership). -/
def Founding.isPublic (f : Founding) : Prop := f.founder = .canton ∨ f.founder = .municipality

/-- What the founder encloses. -/
structure Enclosed where
  institute : Opinion
  chamber : Opinion
  /-- all the other documents of rulebook čl. 41 st. 2 -/
  otherDocuments : Bool

/-! ## Sources and dates -/

def healthAct : String := "Zakon o zdravstvenoj zaštiti"

def pharmacyAct : String := "Zakon o apotekarskoj djelatnosti"

def healthSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := healthAct
  gazette := "Službene novine Federacije BiH 46/10, 75/13"
  article := article

def pharmacySource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := pharmacyAct
  gazette := "Službene novine Federacije BiH 40/10"
  article := article

def rulebookSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije"
  gazette := "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19"
  article := article

/-- 46/10 is of 2. 8. 2010, in force 'osmog dana od dana objavljivanja' (čl. 249). -/
def healthInForce : Nat := 20100810

/-- 44/12 is of 23. 5. 2012, in force 'osmog dana od dana objavljivanja' (čl. 54). -/
def rulebookInForce : Nat := 20120531

/-- Rulebook čl. 52: 'Zahtjevi pokrenuti … prije stupanja na snagu ovog pravilnika, nastavit će se prema ranijim
propisima koji su važili u vrijeme podnošenja zahtjeva.' -/
def earlierRequests : Exception Founding where
  source := rulebookSource "čl. 52"
  holds f := f.requestFiled < rulebookInForce

/-! ## The two norms -/

/-- Health care law čl. 56 st. 1: 'Prilikom osnivanja zdravstvene ustanove obaveza je osnivača zdravstvene ustanove da
priloži mišljenje o opravdanosti osnivanja zdravstvene ustanove.' St. 2: for an institution 'u djelatnosti primarne
zdravstvene djelatnosti … daje zavod za javno zdravstvo kantona, odnosno Federacije i nadležna komora'. Pharmacy
activity is primary care (čl. 33 st. 1), a pharmacy is a health care institution (čl. 92), and čl. 53 st. 6 with čl. 56
sets no condition about who the founder is. The institute's list of tasks repeats it for every institution (čl. 119
st. 3: 'daje stručno mišljenje o opravdanosti osnivanja … zdravstvene ustanove u skladu sa čl. 56.').

The pharmacy law sends the founding and verification of a pharmacy to these rules 'ako drugačije nije uređeno ovim
zakonom' (čl. 13; likewise čl. 1 st. 2): the norm yields to that law, which has no rule of its own on the opinion for
an institution (čl. 11, 12). It does not yield to a rulebook. -/
def lawAsksBothOpinions : Norm Founding Enclosed where
  source := healthSource "čl. 56 st. 1; čl. 56 st. 2"
  enacted := healthInForce
  scope f := f.form = .institution
  yields src := src.act = pharmacyAct ∧ src.rank = .law
  deontic := .duty fun _ e => e.institute ≠ .notEnclosed ∧ e.chamber ≠ .notEnclosed

/-- What rulebook čl. 41 st. 2 asks for: 'pozitivno mišljenje nadležne farmaceutske komore izdato u smislu člana 56.
Zakona o zdravstvenoj zaštiti' (al. 16), 'pozitivno mišljenje zavoda za javno zdravstvo kantona izdato u smislu člana
56. Zakona o zdravstvenoj zaštiti, samo u slučaju osnivanja apoteke kao javno-zdravstvene ustanove' (al. 17), and the
other documents. -/
def CompleteByRulebook (f : Founding) (e : Enclosed) : Prop :=
  e.otherDocuments = true ∧ e.chamber = .favourable ∧ (f.isPublic → e.institute = .favourable)

/-- Rulebook čl. 41 st. 1 and 2: the founder of a pharmacy that is a health care institution may file the request with
the documents listed. 'Samo' releases every founder but a public one from the institute's opinion. -/
def rulebookList : Norm Founding Enclosed where
  source := rulebookSource "čl. 41 st. 2"
  enacted := rulebookInForce
  scope f := f.form = .institution
  exceptions := [earlierRequests]
  deontic := .permission CompleteByRulebook

/-- A pharmacy founded as an institution by a private person, on a request of 1. 3. 2024. -/
def privateFounding : Founding := ⟨.institution, .person, 20240301⟩

/-- **Witness**: a private person founds a pharmacy as a health care institution and encloses every listed document,
the chamber's favourable opinion among them, but no opinion of the public health institute. The rulebook takes the
request as complete; the law obliges the founder to enclose that opinion too. A bylaw against a law: superior decides
which to apply and does not reconcile them. -/
theorem conflict : GenuineConflict rulebookList lawAsksBothOpinions := by
  refine ⟨privateFounding, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.notEnclosed, .favourable, true⟩, ?_, ?_⟩, unsettled_of_rank_ne (by decide) id ?_⟩
  · simp [rulebookList, earlierRequests, privateFounding, rulebookInForce]
  · simp [rulebookList, CompleteByRulebook, Founding.isPublic, privateFounding]
  · simp
  · intro h
    exact absurd h.2 (by decide)

/-- Control: for a pharmacy the canton or a municipality founds, what satisfies the rulebook satisfies the law. The
clash comes from the word 'samo' alone. -/
theorem no_clash_if_public (f : Founding) (h : f.isPublic) (e : Enclosed) (hc : CompleteByRulebook f e) :
    e.institute ≠ .notEnclosed ∧ e.chamber ≠ .notEnclosed := by
  obtain ⟨_, hk, hz⟩ := hc
  rw [hk, hz h]
  decide

end BihLaw.Findings.Bih1672CrossCheck
