import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0121 (rejected): simplified due diligence: allowed only if the obliged entity's own risk analysis identified lower risk, and never in higher-risk scenarios (AML law čl. 30 st. 1–2) vs allowed for state bodies, public companies founded by them and supervised obliged entities by category (FBiH and RS banking agencies' AML decisions čl. 19 st. 1)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24); the FBiH
banking agency's Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti
(Službene novine Federacije BiH 79/24) and the RS banking agency's Одлука о управљању ризиком од прања новца и
финансирања терористичких активности (Službeni glasnik Republike Srpske 22/24). Examined in MH-334.

The law: 'Obveznici … mogu primijeniti pojednostavljene mjere identifikacije i praćenja klijenta samo ako su
identificirani niži nivoi rizika, adekvatnom analizom rizika koju je izvršio obveznik.' (čl. 30 st. 1); they
'nisu prihvatljive kada postoji sumnja … ili kada se primjenjuju specifični scenariji za više nivoe rizika'
(st. 2); enhanced measures for a client or beneficial owner who is a PEP (čl. 29 st. 1 tač. d).

The decisions (FBiH; the RS text is the same in substance, quoted at each norm): 'Pojednostavljenje mjere
identifikacije obveznici mogu primijeniti u slučajevima kada poslovni odnos uspostavljaju sa klijentima koji
su: a) državni organi i institucije …; b) javna preduzeća i institucije čiji su osnivači državni organi i
institucije iz tačke a) ovog stava; c) obveznici … nad kojima nadzor … vrše organi i agencije …; d) drugi
klijenti … za koje obveznik na osnovu analize rizika utvrdi da nose nizak rizik.' (čl. 19 st. 1). Read with:
'Ove mjere će zavisiti od kategorije rizika kojoj pripadaju pojedini klijenti … Mjere identifikacije mogu biti:
pojednostavljene, standardne i pojačane.' (čl. 17 st. 1); 'Zahtjevi prema klijentima treba da budu stepenovani
zavisno od kategorije rizika klijenta tako da se za klijente niskog rizika provodi pojednostavljeni postupak
identifikacije, za klijente za srednjim rizikom standardni postupak identifikacije i praćenja te za klijente sa
visokim rizikom pojačane mjere identifikacije i praćenja.' (čl. 18 st. 7); 'Standardne mjere identifikacije i
praćenja primjenjuju se na klijente srednjeg rizika …' (čl. 20 st. 3); 'Obveznici su dužni primijeniti pojačane
mjere … za koju je Zakonom ili NRA ili procjenom obveznika utvrđen visok nivo rizika.' (čl. 21 st. 1); on
suspicion 'dužni su izvršiti dodatnu procjenu i primijeniti pojačane mjere' (čl. 19 st. 4); 'Na osnovu
izvršene analize rizika … obveznik će klijenta u registru profila klijenata svrstati u jednu od sljedećih
kategorija rizika: a) kategoriju niskog rizika; b) kategoriju srednjeg rizika; c) kategoriju visokog rizika.'
(čl. 33 st. 5); and the PEP measures for a client legal person whose beneficial owner is a PEP (čl. 38 st. 4–5).

Why rejected. The candidate reads čl. 19 st. 1 tač. a–c as allowing simplified measures for those clients as a
category, whatever the obliged entity's analysis finds (`literal_collides`, `literal_genuine` record that
reading, for the decisions of both entities). Read that way čl. 19 would contradict the decisions' own čl. 20
st. 3 for a state body the bank rates medium risk (`literal_contradicts_own_standard`). The decisions grade
the measures by the risk category the obliged entity's analysis assigns to every client (čl. 17 st. 1, čl. 18
st. 7, čl. 33 st. 5), require standard measures for medium-risk clients (čl. 20 st. 3) and enhanced measures
where the law, the national assessment or the entity's own assessment finds a high risk (čl. 21 st. 1), on
suspicion (čl. 19 st. 4) and for PEPs (čl. 38 st. 4–5). Read as a whole, čl. 19 st. 1 tač. a–c names clients
who may receive simplified measures within the low category, and tač. d adds others the analysis rates low.
So read (those provisions as exceptions to čl. 19 st. 1), every use of simplified measures the decisions
allow is one the law allows: a client the entity's analysis rated low, without suspicion and outside the
law's higher-risk scenarios (`compatible_fbih`, `compatible_rs`). The finding's witnesses (a municipal
company whose director, its beneficial owner, is a PEP; a state body rated medium) fall under the decisions'
own stricter rules. The same question for the Council of Ministers' Pravilnik 8/26 čl. 28 st. 1 (the same
categories) is answered the same way only if the Pravilnik is read as a whole too; it is not part of this
finding.

Modelling choices.
* Situation: a client entering a business relationship with an obliged entity under the agency's
  supervision: whether it is of a category of čl. 19 st. 1 tač. a–c, the risk category the entity's analysis
  assigned (decision čl. 33 st. 5, which is the 'adekvatna analiza rizika koju je izvršio obveznik' of the
  law), whether there is a suspicion, and whether a case the law makes high-risk applies (law čl. 29 st. 1,
  a PEP beneficial owner among them; the law's 'specifični scenariji za više nivoe rizika').
* Conduct: the level of measures applied.
* The decisions' grading provisions as `Exception`s of čl. 19 st. 1, each with its source.
-/

namespace BihLaw.Findings.Bih0121

/-- The risk category the obliged entity assigns on its analysis (decision čl. 33 st. 5). -/
inductive Rating where
  | low
  | medium
  | high
  deriving Repr, DecidableEq

/-- A client entering a business relationship with an obliged entity under the agency's supervision. -/
structure Case where
  /-- A client of čl. 19 st. 1 tač. a–c (state body, public company founded by one, supervised obliged entity). -/
  category : Bool
  /-- The risk category the obliged entity's analysis assigned. -/
  rating : Rating
  /-- A suspicion of money laundering or terrorist financing. -/
  suspicion : Bool
  /-- A case the law makes high-risk (čl. 29 st. 1; e.g. a PEP beneficial owner). -/
  lawHighRisk : Bool
  deriving Repr

/-- The level of identification and monitoring measures applied. -/
inductive Level where
  | simplified
  | standard
  | enhanced
  deriving Repr, DecidableEq

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- Law čl. 30 st. 1: "Obveznici … mogu primijeniti pojednostavljene mjere identifikacije i praćenja klijenta
samo ako su identificirani niži nivoi rizika, adekvatnom analizom rizika koju je izvršio obveznik."; st. 2:
"… nisu prihvatljive kada postoji sumnja na pranje novca i finansiranja terorističkih aktivnosti ili kada se
primjenjuju specifični scenariji za više nivoe rizika."

Conditions encoded: an obliged entity entering a relationship (the type). Compliant: simplified measures only
with a low rating, no suspicion and no higher-risk scenario of the law. -/
def lawRestriction : Norm Case Level :=
  { source := zakonSource "čl. 30 st. 1–2"
    scope := fun _ => True
    deontic := .duty fun s c =>
      c = .simplified → s.rating = .low ∧ s.suspicion = false ∧ s.lawHighRisk = false }

/-! ## The decisions' čl. 19 st. 1 tač. a–c, with the provisions that grade the measures -/

/-- Čl. 20 st. 3 (FBiH: "Standardne mjere identifikacije i praćenja primjenjuju se na klijente srednjeg
rizika …"; RS: "Стандардне мјере идентификације и праћења примјењују се на клијенте средњег ризика …"), with
čl. 18 st. 7. -/
def mediumEx (src : String → Source) : Exception Case :=
  { source := src "čl. 20 st. 3", holds := fun s => s.rating = .medium }

/-- Čl. 21 st. 1 (FBiH: "… za koju je Zakonom ili NRA ili procjenom obveznika utvrđen visok nivo rizika";
RS: "… за коју је Законом о СПН и ФТА или Процјеном ризика … или процјеном обвезника утврђен висок ниво
ризика"), with čl. 18 st. 7: a client the entity rates high. -/
def highEx (src : String → Source) : Exception Case :=
  { source := src "čl. 21 st. 1", holds := fun s => s.rating = .high }

/-- Čl. 21 st. 1 and čl. 38 st. 4–5: a high risk the law determines (a PEP beneficial owner among them). -/
def lawHighEx (src : String → Source) : Exception Case :=
  { source := src "čl. 21 st. 1, čl. 38 st. 4–5", holds := fun s => s.lawHighRisk = true }

/-- Čl. 19 st. 4 (FBiH: "Kad se pojavi sumnja … obveznici su dužni izvršiti dodatnu procjenu i primijeniti
pojačane mjere."; RS: "Кад се појави сумња … обвезници су дужни извршити додатну процјену и примијенити
појачане мјере."). -/
def suspicionEx (src : String → Source) : Exception Case :=
  { source := src "čl. 19 st. 4", holds := fun s => s.suspicion = true }

/-- Čl. 19 st. 1 tač. a–c (FBiH: "Pojednostavljenje mjere identifikacije obveznici mogu primijeniti u
slučajevima kada poslovni odnos uspostavljaju sa klijentima koji su: a) državni organi i institucije …;
b) javna preduzeća i institucije čiji su osnivači državni organi i institucije iz tačke a) ovog stava;
c) obveznici … nad kojima nadzor … vrše organi i agencije …"; RS: "Поједностављење мјере идентификације
обвезници могу примијенити у случајевима када пословни однос успостављају са клијентима који су: 1) државни
органи и институције …, 2) јавна предузећа и институције чији су оснивачи државни органи и институције из
тачке 1. овог члана, 3) обвезници …").

Conditions encoded: a client of tač. a–c. Exceptions: the grading provisions above. Allows: simplified
measures. -/
def categoryPermission (src : String → Source) : Norm Case Level :=
  { source := src "čl. 19 st. 1"
    scope := fun s => s.category = true
    exceptions := [mediumEx src, highEx src, lawHighEx src, suspicionEx src]
    deontic := .permission fun _ c => c = .simplified }

/-- The candidate's reading: čl. 19 st. 1 tač. a–c alone, as a category. -/
def literalPermission (src : String → Source) : Norm Case Level :=
  { source := src "čl. 19 st. 1"
    scope := fun s => s.category = true
    deontic := .permission fun _ c => c = .simplified }

/-- The decisions' own čl. 20 st. 3 as a duty: standard measures for a medium-risk client. -/
def ownStandard (src : String → Source) : Norm Case Level :=
  { source := src "čl. 20 st. 3"
    scope := fun s => s.rating = .medium
    deontic := .duty fun _ c => c = .standard }

def fbihPermission := categoryPermission fbihSource
def rsPermission := categoryPermission rsSource

/-- A state body the bank's analysis rates medium risk. -/
def mediumStateBody : Case := { category := true, rating := .medium, suspicion := false, lawHighRisk := false }

theorem literal_collides (src : String → Source) :
    Collide (literalPermission src) lawRestriction mediumStateBody :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨.simplified, rfl, fun h => Rating.noConfusion (h rfl).1⟩⟩

/-- On that reading the collision would be genuine for both decisions: entity agency decisions against the
state law, neither yielding. -/
theorem literal_genuine :
    GenuineConflict (literalPermission fbihSource) lawRestriction ∧
      GenuineConflict (literalPermission rsSource) lawRestriction :=
  ⟨⟨mediumStateBody, literal_collides _, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩,
    ⟨mediumStateBody, literal_collides _, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩⟩

/-- Read literally, čl. 19 st. 1 would also contradict the decision's own čl. 20 st. 3. -/
theorem literal_contradicts_own_standard (src : String → Source) :
    Collide (literalPermission src) (ownStandard src) mediumStateBody :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.simplified, rfl, fun h => Level.noConfusion h⟩⟩

/-- Read with its grading provisions, čl. 19 st. 1 allows simplified measures only where the law does. -/
theorem compatible (src : String → Source) (s : Case) :
    ¬ Collide (categoryPermission src) lawRestriction s := by
  intro ⟨⟨_, hall⟩, _, c, hc, hn⟩
  have hm : ¬ s.rating = .medium := hall (mediumEx src) (by simp [categoryPermission])
  have hh : ¬ s.rating = .high := hall (highEx src) (by simp [categoryPermission])
  have hl : ¬ s.lawHighRisk = true := hall (lawHighEx src) (by simp [categoryPermission])
  have hs : ¬ s.suspicion = true := hall (suspicionEx src) (by simp [categoryPermission])
  apply hn
  intro _
  refine ⟨?_, ?_, ?_⟩
  · cases hr : s.rating with
    | low => rfl
    | medium => exact absurd hr hm
    | high => exact absurd hr hh
  · cases h : s.suspicion with
    | false => rfl
    | true => exact absurd h hs
  · cases h : s.lawHighRisk with
    | false => rfl
    | true => exact absurd h hl

theorem compatible_fbih (s : Case) : ¬ Collide fbihPermission lawRestriction s := compatible _ s

theorem compatible_rs (s : Case) : ¬ Collide rsPermission lawRestriction s := compatible _ s

end BihLaw.Findings.Bih0121
