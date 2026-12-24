import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoStatut33

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-statut-33.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Statut Brčko distrikta čl. 33, 46, 47, 61 and 77: the majority by which the Assembly adopts a decision, by the matter decided.

* act: Statut Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I); jurisdiction `brcko`, rank `constitution`;
  version: the corpus text of the consolidated Statute (39/09) with Amendment I (40/26), which changed only čl. 41 st. 2.
* situation: One decision put to the vote of the Assembly of Brčko District, by the matter it decides. The matters listed are those for which more than one provision of the Statute states or could state the majority, with the adoption of laws as the ordinary case.
* measures: .
* feature `matter` (`zakon` (usvajanja i izmjena zakona Distrikta), `predsjednik` (razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine), `gradonacelnik` (razrješenja sa dužnosti gradonačelnika), `vetoZamjenik` (prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja), `vetoSavjetnik` (prava veta Skupštine na imenovanje savjetnika gradonačelnika), `odbor` (razrješenju članova upravnih odbora javnih preduzeća), `statut` (usvajanje, te izmjene i dopune ovog statuta), `ugovor` (odluke donesene prema članu 77(3) ovog statuta)): the matter the Assembly decides (čl. 33 st. 1: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every decision on one of the listed matters (čl. 33 st. 1: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:").
* exception read: čl. 33 st. 1 does not apply where matter = predsjednik (čl. 33 st. 2: "razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine"): read by lex specialis: st. 2 names this one dismissal, st. 1 tač. d every person the Assembly elects
* exception read: čl. 33 st. 1 does not apply where matter = gradonacelnik (čl. 33 st. 2: "razrješenja sa dužnosti gradonačelnika"): read by lex specialis: st. 2 names this one dismissal, st. 1 tač. d every person the Assembly elects
* reading: The three majorities are three different outcomes: three fifths of the deputies present and voting, three fifths of all elected deputies, three quarters of all elected deputies. Meeting the strictest one meets the others; the search asks whether the Statute states one majority for one matter.
* reading: A provision that states the majority by reference ('u skladu s članom 33(2)') is read as stating the majority of the paragraph it names.
* reading: Čl. 33 st. 1 tač. d covers the dismissal of the Assembly's president, its vice-president and the mayor by its words (they are persons the Assembly elects, čl. 22 st. 2 tač. f) and its exception names only their election (čl. 29 and 57). Čl. 33 st. 2 tač. a and b name the dismissals themselves and are read as special (the unless); the noexc variant drops that reading.
* not modelled (unsupported): čl. 33a st. 1, "Pored potrebne većine propisane ovim statutom, potrebni su afirmativni glasovi najmanje jedne trećine zastupnika svakog od konstitutivnih naroda koji su prisutni i glasaju": an additional condition on who votes for the decision, cumulative with the majority of čl. 33 ('Pored potrebne većine'); searched in BihLaw/Collective/BrckoStatute.lean.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoStatut33

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)", article }

/-- the matter the Assembly decides (čl. 33 st. 1: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:"). -/
inductive Matter where
  /-- usvajanja i izmjena zakona Distrikta (čl. 33 st. 1) -/
  | zakon
  /-- razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine (čl. 33 st. 2) -/
  | predsjednik
  /-- razrješenja sa dužnosti gradonačelnika (čl. 33 st. 2) -/
  | gradonacelnik
  /-- prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja (čl. 33 st. 2) -/
  | vetoZamjenik
  /-- prava veta Skupštine na imenovanje savjetnika gradonačelnika (čl. 33 st. 2) -/
  | vetoSavjetnik
  /-- razrješenju članova upravnih odbora javnih preduzeća (čl. 33 st. 1) -/
  | odbor
  /-- usvajanje, te izmjene i dopune ovog statuta (čl. 33 st. 3) -/
  | statut
  /-- odluke donesene prema članu 77(3) ovog statuta (čl. 33 st. 3) -/
  | ugovor
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the matter the Assembly decides (čl. 33 st. 1: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:") -/
  matter : Matter
  deriving DecidableEq, Repr

/-- matter = zakon -/
def a0 : Features := ⟨.zakon⟩
/-- matter = predsjednik -/
def a1 : Features := ⟨.predsjednik⟩
/-- matter = gradonacelnik -/
def a2 : Features := ⟨.gradonacelnik⟩
/-- matter = vetoZamjenik -/
def a3 : Features := ⟨.vetoZamjenik⟩
/-- matter = vetoSavjetnik -/
def a4 : Features := ⟨.vetoSavjetnik⟩
/-- matter = odbor -/
def a5 : Features := ⟨.odbor⟩
/-- matter = statut -/
def a6 : Features := ⟨.statut⟩
/-- matter = ugovor -/
def a7 : Features := ⟨.ugovor⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the majority the decision needs. -/
inductive Outcome where
  /-- tropetinskom većinom glasova zastupnika koji su prisutni i glasaju -/
  | petinePrisutnih
  /-- tropetinskom većinom glasova od ukupnog broja izabranih zastupnika -/
  | petineUkupno
  /-- tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika -/
  | cetvrtineUkupno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 33 st. 1, its own conditions: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.matter = .zakon), .always⟩, ⟨fun f => decide (f.matter = .predsjednik), .always⟩, ⟨fun f => decide (f.matter = .gradonacelnik), .always⟩, ⟨fun f => decide (f.matter = .odbor), .always⟩], Outcome.petinePrisutnih⟩
/-- čl. 33 st. 1 as the grid takes it, minus its exceptions (čl. 33 st. 2: "razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine"; čl. 33 st. 2: "razrješenja sa dužnosti gradonačelnika"). -/
def g33_1 : FRule Features Outcome := c33_1.minus [(fun f => decide (f.matter = .predsjednik)), (fun f => decide (f.matter = .gradonacelnik))]
/-- čl. 33 st. 2, its own conditions: "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." -/
def c33_2 : FRule Features Outcome :=
  ⟨"čl. 33 st. 2", [⟨fun f => decide (f.matter = .predsjednik), .always⟩, ⟨fun f => decide (f.matter = .gradonacelnik), .always⟩, ⟨fun f => decide (f.matter = .vetoZamjenik), .always⟩, ⟨fun f => decide (f.matter = .vetoSavjetnik), .always⟩], Outcome.petineUkupno⟩
def g33_2 : FRule Features Outcome := c33_2
/-- čl. 33 st. 3, its own conditions: "Odluke vezane za usvajanje, te izmjene i dopune ovog statuta, kao i odluke donesene prema članu 77(3) ovog statuta zahtijevaju tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika." | "Odluke vezane za usvajanje, te izmjene i dopune ovog statuta, kao i odluke donesene prema članu 77(3) ovog statuta zahtijevaju tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika." -/
def c33_3 : FRule Features Outcome :=
  ⟨"čl. 33 st. 3", [⟨fun f => decide (f.matter = .statut), .always⟩, ⟨fun f => decide (f.matter = .ugovor), .always⟩], Outcome.cetvrtineUkupno⟩
def g33_3 : FRule Features Outcome := c33_3
/-- čl. 46 st. 3, its own conditions: "Skupština može staviti veto na gradonačelnikov izbor njegovih savjetnika odlukom koju podrži ne manje od tri petine ukupnog broja izabranih zastupnika u roku od petnaest dana nakon što odluka gradonačelnika o njihovom imenovanju bude proslijeđena Skupštini." -/
def c46_3 : FRule Features Outcome :=
  ⟨"čl. 46 st. 3", [⟨fun f => decide (f.matter = .vetoSavjetnik), .always⟩], Outcome.petineUkupno⟩
def g46_3 : FRule Features Outcome := c46_3
/-- čl. 47 st. 1, its own conditions: "Skupština može staviti veto na gradonačelnikov izbor ili smjenu zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefa odjeljenja odlukom koju podrži ne manje od tri petine ukupnog broja izabranih zastupnika u roku od petnaest (15) dana nakon što odluka gradonačelnika o njihovom imenovanju bude proslijeđena Skupštini." -/
def c47_1 : FRule Features Outcome :=
  ⟨"čl. 47 st. 1", [⟨fun f => decide (f.matter = .vetoZamjenik), .always⟩], Outcome.petineUkupno⟩
def g47_1 : FRule Features Outcome := c47_1
/-- čl. 61 st. 1, its own conditions: "Oni mogu biti razriješeni s dužnosti prije isteka mandata samo odlukom Skupštine donesenom tropetinskom većinom u skladu s članom 33(1) ovog statuta." -/
def c61_1 : FRule Features Outcome :=
  ⟨"čl. 61 st. 1", [⟨fun f => decide (f.matter = .odbor), .always⟩], Outcome.petinePrisutnih⟩
def g61_1 : FRule Features Outcome := c61_1
/-- čl. 77 st. 3, its own conditions: "Po preporuci gradonačelnika ili na inicijativu pet (5) zastupnika, Skupština može, postupajući prema odluci donesenoj u skladu s članom 33(2) ovog statuta, otkazati bilo koje od ovih ugovora ili sporazuma." -/
def c77_3 : FRule Features Outcome :=
  ⟨"čl. 77 st. 3", [⟨fun f => decide (f.matter = .ugovor), .always⟩], Outcome.petineUkupno⟩
def g77_3 : FRule Features Outcome := c77_3

def rules : List (FRule Features Outcome) :=
  [g33_1, g33_2, g33_3, g46_3, g47_1, g61_1, g77_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision on one of the listed matters. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 33 st. 1, its own conditions: "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova zastupnika koji su prisutni i glasaju u slučajevima kada se odluke tiču:
a. Poslovnika o radu Skupštine;
b. budžeta Distrikta;
c. usvajanja i izmjena zakona Distrikta;
d. izbora i razrješenja svih osoba koje bira Skupština u skladu sa Statutom i zakonom, izuzev članova 29 i 57 ovog statuta;
e. saglasnosti koje daje Skupština na imenovanje ili razrješenje zvaničnika u skladu sa Statutom i zakonom;
f. prava veta Skupštine na imenovanje i razrješenje zvaničnika u skladu sa Statutom i zakonom, izuzev članova 46(3) i 47(1) ovog statuta;
g. odluka o razrješenju članova upravnih odbora javnih preduzeća u skladu s članom 61(1) ovog statuta;
h. odluka o formiranju posebnih komisija donesenih u skladu s članom 22(2)(g) ovog statuta." -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.matter = .zakon), .always⟩, ⟨fun f => decide (f.matter = .predsjednik), .always⟩, ⟨fun f => decide (f.matter = .gradonacelnik), .always⟩, ⟨fun f => decide (f.matter = .odbor), .always⟩], Outcome.petinePrisutnih⟩
def g33_1 : FRule Features Outcome := c33_1
/-- čl. 33 st. 2, its own conditions: "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." | "Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču:
a. razrješenja sa dužnosti predsjednika ili potpredsjednika Skupštine u skladu s članom 30 ovog statuta;
b. razrješenja sa dužnosti gradonačelnika u skladu s članom 59(1) ovog statuta;
c. prava veta Skupštine na imenovanje i razrješenje zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefova odjeljenja od gradonačelnika u skladu s članom 47(1) ovog statuta;
d. prava veta Skupštine na imenovanje savjetnika gradonačelnika u skladu s članom 46(3) ovog statuta." -/
def c33_2 : FRule Features Outcome :=
  ⟨"čl. 33 st. 2", [⟨fun f => decide (f.matter = .predsjednik), .always⟩, ⟨fun f => decide (f.matter = .gradonacelnik), .always⟩, ⟨fun f => decide (f.matter = .vetoZamjenik), .always⟩, ⟨fun f => decide (f.matter = .vetoSavjetnik), .always⟩], Outcome.petineUkupno⟩
def g33_2 : FRule Features Outcome := c33_2
/-- čl. 33 st. 3, its own conditions: "Odluke vezane za usvajanje, te izmjene i dopune ovog statuta, kao i odluke donesene prema članu 77(3) ovog statuta zahtijevaju tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika." | "Odluke vezane za usvajanje, te izmjene i dopune ovog statuta, kao i odluke donesene prema članu 77(3) ovog statuta zahtijevaju tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika." -/
def c33_3 : FRule Features Outcome :=
  ⟨"čl. 33 st. 3", [⟨fun f => decide (f.matter = .statut), .always⟩, ⟨fun f => decide (f.matter = .ugovor), .always⟩], Outcome.cetvrtineUkupno⟩
def g33_3 : FRule Features Outcome := c33_3
/-- čl. 46 st. 3, its own conditions: "Skupština može staviti veto na gradonačelnikov izbor njegovih savjetnika odlukom koju podrži ne manje od tri petine ukupnog broja izabranih zastupnika u roku od petnaest dana nakon što odluka gradonačelnika o njihovom imenovanju bude proslijeđena Skupštini." -/
def c46_3 : FRule Features Outcome :=
  ⟨"čl. 46 st. 3", [⟨fun f => decide (f.matter = .vetoSavjetnik), .always⟩], Outcome.petineUkupno⟩
def g46_3 : FRule Features Outcome := c46_3
/-- čl. 47 st. 1, its own conditions: "Skupština može staviti veto na gradonačelnikov izbor ili smjenu zamjenika gradonačelnika, glavnog koordinatora Vlade ili šefa odjeljenja odlukom koju podrži ne manje od tri petine ukupnog broja izabranih zastupnika u roku od petnaest (15) dana nakon što odluka gradonačelnika o njihovom imenovanju bude proslijeđena Skupštini." -/
def c47_1 : FRule Features Outcome :=
  ⟨"čl. 47 st. 1", [⟨fun f => decide (f.matter = .vetoZamjenik), .always⟩], Outcome.petineUkupno⟩
def g47_1 : FRule Features Outcome := c47_1
/-- čl. 61 st. 1, its own conditions: "Oni mogu biti razriješeni s dužnosti prije isteka mandata samo odlukom Skupštine donesenom tropetinskom većinom u skladu s članom 33(1) ovog statuta." -/
def c61_1 : FRule Features Outcome :=
  ⟨"čl. 61 st. 1", [⟨fun f => decide (f.matter = .odbor), .always⟩], Outcome.petinePrisutnih⟩
def g61_1 : FRule Features Outcome := c61_1
/-- čl. 77 st. 3, its own conditions: "Po preporuci gradonačelnika ili na inicijativu pet (5) zastupnika, Skupština može, postupajući prema odluci donesenoj u skladu s članom 33(2) ovog statuta, otkazati bilo koje od ovih ugovora ili sporazuma." -/
def c77_3 : FRule Features Outcome :=
  ⟨"čl. 77 st. 3", [⟨fun f => decide (f.matter = .ugovor), .always⟩], Outcome.petineUkupno⟩
def g77_3 : FRule Features Outcome := c77_3

def rules : List (FRule Features Outcome) :=
  [g33_1, g33_2, g33_3, g46_3, g47_1, g61_1, g77_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision on one of the listed matters. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 33 st. 3", "čl. 77 st. 3"),
      ([], "čl. 77 st. 3", "čl. 33 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c33_1 : Text.g33_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_2 : Text.g33_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_3 : Text.g33_3.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_3.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c46_3 : Text.g46_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c47_1 : Text.g47_1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g47_1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_1 : Text.g61_1.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_1.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c77_3 : Text.g77_3.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g77_3.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 33 st. 1", "čl. 33 st. 2"),
      ([], "čl. 33 st. 2", "čl. 33 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 33 st. 1", "čl. 33 st. 2"),
      ([], "čl. 33 st. 2", "čl. 33 st. 1")] := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 33 st. 3", "čl. 77 st. 3"),
      ([], "čl. 77 st. 3", "čl. 33 st. 3")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c33_1 : Noexc.g33_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g33_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c33_2 : Noexc.g33_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g33_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c33_3 : Noexc.g33_3.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g33_3.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c46_3 : Noexc.g46_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g46_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c47_1 : Noexc.g47_1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g47_1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_1 : Noexc.g61_1.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_1.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c77_3 : Noexc.g77_3.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g77_3.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision put to the vote of the Assembly of Brčko District, by the matter it decides. The matters listed are those for which more than one provision of the Statute states or could state the majority, with the adoption of laws as the ordinary case. -/
structure AssemblyDecision where
  /-- the matter the Assembly decides -/
  matter : Matter
  deriving DecidableEq, Repr

/-- The measures of a `AssemblyDecision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading AssemblyDecision where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.zakon⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `AssemblyDecision`. -/
def feat (s : AssemblyDecision) : Features := ⟨s.matter⟩

/-- čl. 33 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c33_3 : Norm AssemblyDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 3") Text.c33_3 []

/-- čl. 77 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c77_3 : Norm AssemblyDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 77 st. 3") Text.c77_3 []

/-- čl. 33 st. 1, a duty with its exceptions čl. 33 st. 2, čl. 33 st. 2. -/
abbrev n_c33_1 : Norm AssemblyDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 1") Text.c33_1 [(src "čl. 33 st. 2", fun f => decide (f.matter = .predsjednik)), (src "čl. 33 st. 2", fun f => decide (f.matter = .gradonacelnik))]

/-- čl. 33 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c33_2 : Norm AssemblyDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 2") Text.c33_2 []

theorem collide_c33_3_c77_3 : Collide n_c33_3 n_c77_3 ⟨.ugovor⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 77 st. 3 is strictly narrower than čl. 33 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c33_3_c77_3 : Settled n_c77_3 n_c33_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.statut⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c33_3_c77_3 : ¬ GenuineConflict n_c33_3 n_c77_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c33_3_c77_3)

/-- Without the exceptions čl. 33 st. 1 and čl. 33 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c33_1_c33_2 : ∀ s, ¬ Collide n_c33_1 n_c33_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoStatut33
