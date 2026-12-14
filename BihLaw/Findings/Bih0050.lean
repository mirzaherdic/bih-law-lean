import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0050: public-sector hiring only after mandatory public advertisement (FBiH Zakon o radu čl. 20a st. 2) vs fixed-term hiring for up to six months without it (Uredba o postupku prijema čl. 5 tač. b)

Zakon o radu of the Federation of BiH (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka
Ustavnog suda FBiH), 44/22, 39/24; čl. 20a added by 89/18; the corpus's consolidation, not an official
consolidated text) and the Government's Uredba o postupku prijema u radni odnos u javnom sektoru u
Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 13/19, 9/21, 53/21; the Federal
Administration for Inspection Affairs' consolidation), adopted under čl. 20a st. 3 of the law.
Formalized in MH-72.

A public enterprise founded by the Federation hires a person on a five-month fixed-term contract, the
first such hiring for that post in the calendar year, without a public advertisement. The Uredba allows
it (čl. 5 tač. b); the law requires every hiring by such an employer to follow the mandatory public
advertisement procedure (čl. 20a st. 2), with no exception. The law outranks the Uredba, which decides
which applies but does not reconcile them: the Uredba is unlawful where it allows the hiring.

Modelling choices.
* The situation type is a hiring ('prijem u radni odnos') by an employer of a kind čl. 20a st. 2 names
  (agencies and other administrative organisations, legal persons with public powers, public
  institutions and enterprises, companies with more than 50% public capital), with its founder or
  majority owner. Every situation is in the law's scope.
* Conduct: whether the hiring follows the mandatory public advertisement procedure.
* Uredba čl. 5 tač. b is a permission to hire without advertisement ('vrši se bez' could also be read
  as a duty; the permission is the weaker reading and enough for the collision). Its tač. c–e (public
  employment-service programmes, disasters and emergencies, transfers within a group) collide the same
  way and are not modelled; tač. a (dismissal with an offer of an amended contract) is probably no new
  hiring.
* Priority clauses, each quoted on its norm: the law gives way to another law or a treaty (čl. 1), not
  to a bylaw; the Uredba gives way to a 'poseban propis' (čl. 1 st. 1), read as a provision other than
  the Zakon o radu itself, which the Uredba implements (čl. 20a st. 3) and which is the general law, not
  a special one.
-/

namespace BihLaw.Findings.Bih0050

/-- Who founded the employer or holds more than 50% of its capital. -/
inductive Founder where
  | federation
  | canton
  | city
  | municipality
  deriving Repr, DecidableEq

/-- The kinds of employer čl. 20a st. 2 names. -/
inductive Kind where
  /-- 'zavodi, agencije, direkcije i upravne organizacije pod drugim nazivom' -/
  | agency
  /-- 'pravna lica sa javnim ovlaštenjima' -/
  | publicPowers
  /-- 'javne ustanove' -/
  | publicInstitution
  /-- 'javna preduzeća' -/
  | publicEnterprise
  /-- 'privredna društva u kojima … učestvuje sa više od 50% ukupnog kapitala' -/
  | majorityCompany
  deriving Repr, DecidableEq

/-- A hiring by a public-sector employer of the Federation. -/
structure Hiring where
  kind : Kind
  founder : Founder
  /-- Hiring at the employer follows the rules on the status of civil servants and employees in civil
  service bodies (Uredba čl. 1 st. 2). -/
  civilServiceRules : Bool
  /-- 'na određeno vrijeme' -/
  fixedTerm : Bool
  /-- Length of the fixed term in months. -/
  months : Nat
  /-- 'jednokratno u toku jedne kalendarske godine za konkretno radno mjesto': no other such hiring for
  the post this calendar year. -/
  firstThisYearForPost : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

def uredbaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 13/19, 9/21, 53/21", article }

/-- Law čl. 20a st. 2 (89/18): "U zavodima, agencijama, direkcijama i upravnim organizacijama pod
drugim nazivom, pravnim licima sa javnim ovlaštenjima na teritoriji Federacije Bosne i Hercegovine
(…), kao i u javnim ustanovama i javnim preduzećima čiji je osnivač Federacija, kanton, grad ili
općina, te u privrednim društvima u kojima Federacija, kanton, grad ili općina učestvuje sa više od 50%
ukupnog kapitala, prijem u radni odnos vrši se nakon provedene procedure obaveznog javnog oglašavanja
za prijem u radni odnos."

Priority: čl. 1, "Ovim zakonom uređuje se … ako drugim zakonom ili međunarodnim ugovorom nije
drugačije određeno": the law yields to another law or a treaty (rank `law` in this framework).

Conditions encoded: a hiring by an employer of these kinds (every `Hiring`). Compliant: the hiring
follows the mandatory public advertisement procedure. -/
def mandatoryAdvertisement : Norm Hiring Bool :=
  { source := lawSource "čl. 20a st. 2"
    scope := fun _ => True
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ advertised => advertised = true }

/-- Uredba čl. 5 tač. b: "Izuzetno od odredbe člana 4. ove uredbe, kod poslodavaca iz člana 1. stav
(1) ove uredbe prijem u radni odnos vrši se bez provedene procedure obaveznog javnog oglašavanja u
slučaju: … b) prijema u radni odnos na određeno vrijeme najdalje do šest mjeseci, jednokratno u toku
jedne kalendarske godine za konkretno radno mjesto,"

Employers (čl. 1 st. 1): "federalnim zavodima, agencijama, direkcijama i upravnim organizacijama pod
drugim nazivom, pravnim licima sa javnim ovlaštenjima prenesenim federalnim propisima, kao i u javnim
ustanovama i javnim preduzećima čiji je osnivač Federacija Bosne i Hercegovine (…), te u privrednim
društvima u kojima Federacija učestvuje sa više od 50% ukupnog kapitala (…), osim ako posebnim
propisom nije drugačije određeno"; st. 2: not where the civil service rules govern hiring.

Priority: 'osim ako posebnim propisom nije drugačije određeno' (čl. 1 st. 1): the Uredba yields to a
special regulation of the Federation, read as any provision other than the Zakon o radu, the general
law it implements.

Conditions encoded: a federal employer (`founder = .federation`, every kind), hiring not governed by
the civil service rules, a fixed-term hiring of at most six months, the only one for the post this
calendar year. Allowed: hiring without the advertisement procedure. -/
def exemptShortTerm : Norm Hiring Bool :=
  { source := uredbaSource "čl. 5 tač. b"
    scope := fun s => s.founder = .federation ∧ s.civilServiceRules = false ∧ s.fixedTerm = true ∧
      s.months ≤ 6 ∧ s.firstThisYearForPost = true
    yields := fun src => src.jurisdiction = .fbih ∧ src.act ≠ "Zakon o radu"
    deontic := .permission fun _ advertised => advertised = false }

/-- Witness: a public enterprise founded by the Federation hires a person for five months on a
fixed-term contract, the first such hiring for the post this calendar year, without advertisement.
The Uredba allows it; the law requires the advertisement. -/
def witness : Hiring :=
  { kind := .publicEnterprise, founder := .federation, civilServiceRules := false, fixedTerm := true,
    months := 5, firstThisYearForPost := true }

theorem collide : Collide exemptShortTerm mandatoryAdvertisement witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    false, rfl, fun h => Bool.false_ne_true h⟩

/-- Different ranks, and neither norm yields to the other (the law yields to laws and treaties only;
the Uredba to provisions other than the Zakon o radu): specialis and posterior do not reach across
ranks, so no rule reconciles them and the collision is genuine. -/
theorem conflict : GenuineConflict exemptShortTerm mandatoryAdvertisement :=
  ⟨witness, collide,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h)
      (fun h => h.2 rfl)
      (fun h => Rank.noConfusion h.1)⟩

/-- *Lex superior* decides for the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (s : Hiring) (ha : mandatoryAdvertisement.applies s)
    (hb : exemptShortTerm.applies s) : Prevails mandatoryAdvertisement exemptShortTerm s :=
  (superior_beats_posterior (a := mandatoryAdvertisement) (b := exemptShortTerm) rfl (by decide)
    (fun h => Rank.noConfusion h.1) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0050
