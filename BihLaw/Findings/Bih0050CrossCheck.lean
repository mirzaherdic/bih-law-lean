import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0050, cross-check (MH-278)

Second formalization, written without reading `BihLaw.Findings.Bih0050` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-radu/articles.jsonl` and
`corpus/fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine/articles.jsonl`.

**The law.** Zakon o radu of the Federation of BiH (Službene novine Federacije BiH 26/16, 89/18,
23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24; amendments applied by hand, see the corpus meta),
čl. 20a (inserted by 89/18):

* st. 2: "U zavodima, agencijama, direkcijama i upravnim organizacijama pod drugim nazivom,
  pravnim licima sa javnim ovlaštenjima na teritoriji Federacije Bosne i Hercegovine …, kao i u
  javnim ustanovama i javnim preduzećima čiji je osnivač Federacija, kanton, grad ili općina, te u
  privrednim društvima u kojima Federacija, kanton, grad ili općina učestvuje sa više od 50%
  ukupnog kapitala, prijem u radni odnos vrši se nakon provedene procedure obaveznog javnog
  oglašavanja za prijem u radni odnos."
* st. 3: the Government of the Federation "će … donijeti propis kojim će propisati postupak
  prijema u radni odnos iz stava (2) ovog člana" in the federal bodies, institutions, enterprises
  and companies. The delegation is of the **procedure** of a hiring that st. 2 makes follow a
  mandatory public advertisement; it gives no power to dispense with the advertisement.

Read with čl. 1 ("… druga pitanja iz radnog odnosa, ako drugim zakonom ili međunarodnim ugovorom
nije drugačije određeno"): the law gives way to another law or an international treaty, not to a
decree. Čl. 20a has no exception of its own.

**The decree.** Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i
Hercegovine (Službene novine Federacije BiH 13/19, 9/21, 53/21; the Federal Administration for
Inspection Affairs' consolidation), the Government's act under čl. 20a st. 3:

* čl. 4 st. 1: "Kod poslodavaca iz člana 1. stav (1) ove uredbe, prijem u radni odnos vrši se nakon
  provedene procedure obaveznog javnog oglašavanja."
* čl. 5: "Izuzetno od odredbe člana 4. ove uredbe, kod poslodavaca iz člana 1. stav (1) ove uredbe
  prijem u radni odnos vrši se bez provedene procedure obaveznog javnog oglašavanja u slučaju: …
  b) prijema u radni odnos na određeno vrijeme najdalje do šest mjeseci, jednokratno u toku jedne
  kalendarske godine za konkretno radno mjesto, c) … po programima zapošljavanja javnih službi za
  zapošljavanje, …, d) … najdalje do 12 mjeseci ukupno, za vrijeme proglašenog stanja prirodne ili
  druge nesreće ili epidemije …, kao i za vrijeme vanrednog stanja …, e) provođenja programa
  zbrinjavanja viška radnika … unutar koncerna …".
* čl. 17 st. 1 a: the fine for hiring "bez provedene procedure javnog oglašavanja, osim u
  slučajevima predviđenim odredbom člana 5. ove uredbe": a čl. 5 hire is lawful under the decree.

Read with čl. 1 st. 1 (the employers: federal zavodi, agencije, direkcije and upravne organizacije
pod drugim nazivom, legal persons with public powers transferred by federal regulations, public
institutions and enterprises founded by the Federation, companies in which the Federation holds
more than 50% of the capital, "osim ako posebnim propisom nije drugačije određeno") and st. 2 (not
where the civil-service rules govern hiring).

**The collision.** A public enterprise founded by the Federation (within both čl. 20a st. 2 of the
law and čl. 1 st. 1 of the decree; no civil-service rules, no special law or regulation on its
hiring) hires a worker for a fixed term of four months, the first such hire for that post in the
calendar year, without a public advertisement. Čl. 5 tač. b of the decree allows it; čl. 20a st. 2
of the law requires every hiring there to follow the mandatory public advertisement (`conflict`).
A decree and a law: specialis and posterior do not reach across ranks, the law gives way only to
another law or treaty, and the decree's "posebnim propisom" is not the general labour law, so no
reconciling rule settles it; *lex superior* decides for the law (`law_prevails`).

**Readings.**

* The claim covers tač. b-e; `conflict` rests on tač. b alone, which relies on no other act.
  Tač. c ("u skladu sa Zakonom o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih
  osoba") and tač. d (declared disasters, epidemics, state of emergency) may be backed by other
  laws, to which čl. 1 of the Zakon o radu would give way; those laws are not in `corpus/` and were
  not read, so for c and d the collision is only as strong as their silence. Tač. e (transfer of a
  surplus worker within a concern) relies on no other law; `collide_tac_e` proves it too.
* Tač. a (dismissal with an offer of a changed contract) is not modelled: the worker is already
  employed by the employer, and whether a changed contract is a "prijem u radni odnos" at all is a
  reading; the claim leaves it out too.
* "osim ako posebnim propisom nije drugačije određeno" (decree čl. 1 st. 1) is encoded as `yields`
  to regulations other than the Zakon o radu and the decree itself: the Zakon o radu is the general
  law on employment (čl. 1), the very law the decree implements, not a "poseban propis". If it were
  read to make the decree yield to the Zakon o radu, the express rule would settle the collision
  in the law's favour, which leaves the decree's tač. b inapplicable and the same defect (a decree
  provision the law does not allow) described from the other side.

**Tač. c and d (added in MH-283, after MH-280).** The laws tač. c and d point to were ingested and
read in full: the Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba
(41/01, 22/05, 9/08), the Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i
drugih nesreća (39/03, 22/06, 43/10; its čl. 3 tač. 3 counts "rat, vanredno stanje" among the
"druge nesreće") and the Zakon o zaštiti stanovništva od zaraznih bolesti (29/05). None says how a
hiring is made or dispenses with an advertisement: the disaster law's engagement of citizens by the
civil-protection staffs (čl. 175) and the infectious-diseases law's "uvođenje radne obaveze
zdravstvenim radnicima i angažiranje drugih građana" (čl. 49 st. 1 tač. 1) and "obavezno
učestvovanje … u suzbijanju bolesti" (čl. 54 st. 2 tač. 5) are public duties, not a "prijem u radni
odnos". No FBiH law on a state of emergency was found (act lists of Službene novine FBiH 2001–2026;
the FBiH Constitution has no such provision). So `otherLawProvides := false` holds in the cases of
tač. c and d too, and the decree's scope now includes them: `collide_tac_c` and `collide_tac_d` (each
kind of declared state). `conflict` keeps its witness (tač. b), which meets none of the new cases.
-/

namespace BihLaw.Findings.Bih0050CrossCheck

open BihLaw

/-- The kind of employer (law čl. 20a st. 2; decree čl. 1 st. 1). -/
inductive Employer where
  /-- federal zavod, agencija, direkcija or upravna organizacija pod drugim nazivom -/
  | federalAgency
  /-- legal person with public powers transferred by federal regulations -/
  | federalPublicPowers
  /-- public institution or public enterprise founded by the Federation -/
  | federalPublicInstitution
  /-- company in which the Federation holds more than 50% of the capital -/
  | federalMajorityCompany
  /-- the same bodies of a canton, city or municipality, or other legal persons with public powers
  on the Federation's territory: in čl. 20a st. 2 of the law, outside the decree (čl. 20a st. 4) -/
  | cantonalOrLocal
  /-- any other employer -/
  | other
  deriving Repr, DecidableEq

/-- A state declared by the competent institutions (decree čl. 5 tač. d): "proglašenog stanja prirodne
ili druge nesreće ili epidemije zarazne bolesti u Federaciji, kao i … vanrednog stanja u Federaciji,
proglašenog od strane nadležnih institucija" (added in MH-283). -/
inductive Declared where
  | none
  | disaster
  | epidemic
  | stateOfEmergency
  deriving Repr, DecidableEq

/-- A hiring ("prijem u radni odnos").

* `employer`: who hires.
* `civilServiceRules`: hiring there is governed by the rules on civil servants and employees in
  civil-service bodies (decree čl. 1 st. 2); those are other laws, so the Zakon o radu gives way to
  them too (čl. 1).
* `otherLawProvides`: another law or an international treaty provides otherwise for this hiring
  (law čl. 1).
* `specialRegulationProvides`: a special regulation provides otherwise (decree čl. 1 st. 1); every
  other law that does is one.
* `fixedTerm`, `months`, `firstThisYearForPost`: the hiring is for a fixed term of so many months,
  the first such hire without advertisement for that post in the calendar year (decree čl. 5 tač. b).
* `surplusWithinConcern`: a worker employed for an indefinite term in a company of the same concern,
  taken over under a programme for surplus workers (decree čl. 5 tač. e).
* `employmentProgramme`: the hiring is under an employment programme of a public employment service,
  carried out under the Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih
  osoba (decree čl. 5 tač. c; added in MH-283).
* `declared`: the hiring falls in a declared state of tač. d, `months` then counting the fixed terms
  for the post in total ("najdalje do 12 mjeseci ukupno"; added in MH-283). -/
structure Hiring where
  employer : Employer
  civilServiceRules : Bool
  otherLawProvides : Bool
  specialRegulationProvides : Bool
  fixedTerm : Bool
  months : Nat
  firstThisYearForPost : Bool
  surplusWithinConcern : Bool
  employmentProgramme : Bool
  declared : Declared
  deriving Repr, DecidableEq

/-- How the hiring is done: after the mandatory public advertisement, or without it. -/
structure Procedure where
  advertised : Bool
  deriving Repr, DecidableEq

def lawAct : String := "Zakon o radu"

def decreeAct : String :=
  "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine"

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := lawAct,
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article := "čl. 20a st. 2" }

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := decreeAct,
    gazette := "Službene novine Federacije BiH 13/19, 9/21, 53/21",
    article := "čl. 5 tač. b-e" }

/-- The employers of čl. 20a st. 2 of the law. -/
def lawEmployer : Employer → Bool
  | .other => false
  | _ => true

/-- The employers of čl. 1 st. 1 of the decree. -/
def decreeEmployer : Employer → Bool
  | .federalAgency | .federalPublicPowers | .federalPublicInstitution
  | .federalMajorityCompany => true
  | _ => false

/-- Law čl. 20a st. 2. Conditions: a hiring at an employer of st. 2, no other law (civil-service laws
included) or treaty providing otherwise (čl. 1, "ako drugim zakonom ili međunarodnim ugovorom nije
drugačije određeno", encoded as `yields` to laws and treaties other than this one, and in the
scope for the case where such a law exists). Duty: "prijem u radni odnos vrši se nakon provedene
procedure obaveznog javnog oglašavanja". -/
def lawAdvert : Norm Hiring Procedure :=
  { source := lawSource,
    scope := fun h => lawEmployer h.employer = true ∧ h.civilServiceRules = false ∧
      h.otherLawProvides = false,
    yields := fun src => src.rank ≠ .bylaw ∧ src.act ≠ lawAct,
    deontic := .duty fun _ p => p.advertised = true }

/-- The cases of čl. 5 tač. b, c, d and e modelled. -/
def exemptCase (h : Hiring) : Prop :=
  (h.fixedTerm = true ∧ h.months ≤ 6 ∧ h.firstThisYearForPost = true) ∨
    (h.fixedTerm = true ∧ h.employmentProgramme = true) ∨
    (h.fixedTerm = true ∧ h.months ≤ 12 ∧ h.declared ≠ .none) ∨
    h.surplusWithinConcern = true

/-- Decree čl. 5 tač. b-e. Conditions: an employer of čl. 1 st. 1, not one where civil-service rules
govern hiring (st. 2), no special regulation providing otherwise (st. 1, "osim ako posebnim
propisom nije drugačije određeno", also as `yields` to regulations other than the Zakon o radu
and the decree), and the case of tač. b ("na određeno vrijeme najdalje do šest mjeseci,
jednokratno u toku jedne kalendarske godine za konkretno radno mjesto"), tač. c ("na određeno vrijeme
po programima zapošljavanja javnih službi za zapošljavanje"), tač. d ("na određeno vrijeme najdalje do
12 mjeseci ukupno, za vrijeme proglašenog …") or tač. e. Permission:
"prijem u radni odnos vrši se bez provedene procedure obaveznog javnog oglašavanja". -/
def decreeNoAdvert : Norm Hiring Procedure :=
  { source := decreeSource,
    scope := fun h => decreeEmployer h.employer = true ∧ h.civilServiceRules = false ∧
      h.specialRegulationProvides = false ∧ exemptCase h,
    yields := fun src => src.act ≠ lawAct ∧ src.act ≠ decreeAct,
    deontic := .permission fun _ p => p.advertised = false }

/-- The witness: a public enterprise founded by the Federation, with no civil-service rules and no
other law or special regulation on its hiring, hires a worker for four months, the first such
hire for that post this calendar year. Both norms govern it; the decree allows hiring without the
advertisement the law makes mandatory. -/
def witness : Hiring :=
  { employer := .federalPublicInstitution, civilServiceRules := false, otherLawProvides := false,
    specialRegulationProvides := false, fixedTerm := true, months := 4,
    firstThisYearForPost := true, surplusWithinConcern := false, employmentProgramme := false,
    declared := .none }

/-- The law does not give way to the decree (a bylaw), and the decree does not give way to the
Zakon o radu (not a "poseban propis"); different ranks, so no reconciling rule settles it. -/
theorem unsettled : ¬ Settled decreeNoAdvert lawAdvert ∧ ¬ Settled lawAdvert decreeNoAdvert :=
  unsettled_of_rank_ne (by decide)
    (fun h => h.1 rfl)
    (fun h => h.1 rfl)

theorem collide : Collide decreeNoAdvert lawAdvert witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl ⟨rfl, by decide, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false⟩, rfl, fun h => by cases h⟩

/-- In the witness the decree allows a hiring without public advertisement that the law forbids,
and no reconciling rule settles it. -/
theorem conflict : GenuineConflict decreeNoAdvert lawAdvert :=
  ⟨witness, collide, unsettled⟩

/-- *Lex superior* decides for the law (same legal order, law above decree, the law does not yield
to a decree); it decides but does not reconcile: the decree's exception is unlawful where it
dispenses with the advertisement. -/
theorem law_prevails : Prevails lawAdvert decreeNoAdvert witness :=
  (superior_beats_posterior (a := lawAdvert) (b := decreeNoAdvert) rfl (by decide)
    (fun h => h.1 rfl) (fun h => h) collide.2.1 collide.1).2

/-- Tač. e collides too: a surplus worker of a company of the same concern taken over by a company
in which the Federation holds a majority, without advertisement. -/
def witnessE : Hiring :=
  { employer := .federalMajorityCompany, civilServiceRules := false, otherLawProvides := false,
    specialRegulationProvides := false, fixedTerm := false, months := 0,
    firstThisYearForPost := false, surplusWithinConcern := true, employmentProgramme := false,
    declared := .none }

theorem collide_tac_e : Collide decreeNoAdvert lawAdvert witnessE :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr (Or.inr (Or.inr rfl))⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false⟩, rfl, fun h => by cases h⟩

/-- Tač. c collides too: a public enterprise founded by the Federation hires an unemployed person for
nine months (beyond tač. b) under a public employment service's programme, without advertisement.
The Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba says nothing on
how such a hire is made (MH-280), so no other law provides otherwise. -/
def witnessC : Hiring :=
  { employer := .federalPublicInstitution, civilServiceRules := false, otherLawProvides := false,
    specialRegulationProvides := false, fixedTerm := true, months := 9,
    firstThisYearForPost := false, surplusWithinConcern := false, employmentProgramme := true,
    declared := .none }

theorem collide_tac_c : Collide decreeNoAdvert lawAdvert witnessC :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr (Or.inl ⟨rfl, rfl⟩)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false⟩, rfl, fun h => by cases h⟩

/-- Tač. d collides too, in each declared state: a federal agency hires a person for ten months
(beyond tač. b) during a declared disaster, epidemic of an infectious disease or state of emergency,
without advertisement. Neither the disaster law (MH-280) nor the infectious-diseases law (MH-283)
says how a hiring is made then, and no FBiH law on a state of emergency was found, so no other law
provides otherwise. -/
def witnessD (d : Declared) : Hiring :=
  { employer := .federalAgency, civilServiceRules := false, otherLawProvides := false,
    specialRegulationProvides := false, fixedTerm := true, months := 10,
    firstThisYearForPost := false, surplusWithinConcern := false, employmentProgramme := false,
    declared := d }

theorem collide_tac_d (d : Declared) (hd : d ≠ .none) :
    Collide decreeNoAdvert lawAdvert (witnessD d) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr (Or.inr (Or.inl ⟨rfl, show 10 ≤ 12 by decide, hd⟩))⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨false⟩, rfl, fun h => by cases h⟩

end BihLaw.Findings.Bih0050CrossCheck
