import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1470: public-sector admission in Kanton 10 only after the mandatory public notice (Zakon o radu čl. 20 st. 4) vs admission without it for a fixed term of up to six months (Uredba o postupku prijema čl. 5 tač. b)

Formalized in MH-1046, the counterpart of BIH-0050.

The cantonal Zakon o radu (Narodne novine Hercegbosanske županije 10/22, in force since 21. 9. 2022) and the Government's Uredba
o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji (4/23, in force since 20. 4. 2023), adopted under
čl. 20 st. 5 of the law. Both as published. The Zakon o radu of the Federation (čl. 20a st. 2) has the same rule for the same
employers.

Modelling choices.
* Situation: an admission ('prijem u radni odnos') of a new worker, begun after 20. 4. 2023 (decree čl. 20), by an employer of a
  kind that čl. 20 st. 4 of the cantonal law names. Every situation is in the scope of both laws.
* Conduct: whether the mandatory public notice was carried out before the admission.
* Čl. 5 is a permission ('vrši se bez' could be read as a duty; the permission is the weaker reading and enough). The main theorem
  is on tač. b. Tač. c and d collide in the same way (`conflict_c`, `conflict_d`) unless another law, to which the labour law
  yields, waives the notice for them; none was found, but cantonal regulations on employment incentives are not in the corpus.
  Tač. a (dismissal with an offer of a changed contract) admits no new worker and is not modelled.
* Čl. 20 st. 5 of the law lets the Government prescribe the 'postupak prijema u radni odnos iz stavka (4)', the admission after a
  notice. It is not read as a power to exempt from the notice.
-/

namespace BihLaw.Findings.Bih1470

/-- The kinds of employer in čl. 20 st. 4 of the cantonal law and čl. 1 st. 1 of the decree. -/
inductive Kind where
  /-- 'zavodi, agencije, direkcije i upravne organizacije pod drugim nazivom' -/
  | agency
  /-- 'pravne osobe s javnim ovlastima' -/
  | publicPowers
  /-- 'javne ustanove' founded by the canton, a city or a municipality -/
  | publicInstitution
  /-- 'javna poduzeća' founded by the canton, a city or a municipality -/
  | publicEnterprise
  /-- 'gospodarska društva' with more than 50% of the capital held by the canton, a city or a municipality -/
  | majorityCompany
  deriving Repr, DecidableEq

/-- The admission of a new worker by such an employer in Kanton 10. -/
structure Admission where
  kind : Kind
  /-- For a legal person with public powers: they were transferred by cantonal regulations (decree čl. 1 st. 1). -/
  cantonalPowers : Bool
  /-- A civil service body, a public educational institution, or another employer whose admission procedure a special regulation
  governs (decree čl. 1 st. 1 and 2). -/
  specialRegime : Bool
  /-- 'na određeno vrijeme' -/
  fixedTerm : Bool
  /-- Length of the fixed term in months. -/
  months : Nat
  /-- 'jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto' -/
  firstThisYearForPost : Bool
  /-- Under a programme of a public employment service (tač. c). -/
  employmentProgramme : Bool
  /-- During a declared disaster or epidemic in the canton, or a state of emergency in the Federation (tač. d). -/
  declaredEmergency : Bool
  /-- 'ukupno za konkretno radno mjesto': months of such employment on the post, this one included (tač. d). -/
  totalMonthsForPost : Nat
  deriving Repr

def lawSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := "čl. 20 st. 4" }

def fbihLawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article := "čl. 20a st. 2" }

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 4/23", article }

/-- Cantonal law čl. 20 st. 4: "U zavodima, agencijama, direkcijama i upravnim organizacijama pod drugim nazivom, pravnim osobama
s javnim ovlastima na području Hercegbosanske županije, kao i u javnim ustanovama i javnim poduzećima čiji je osnivač Županija,
grad ili općina, te u gospodarskim društvima u kojima Županija, grad ili općina sudjeluje sa više od 50% ukupnog kapitala, prijem
u radni odnos vrši se nakon provedene procedure obveznog javnog oglašavanja za prijem u radni odnos."

Priority, čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno": it yields to another law or a treaty, not
to a bylaw. Conditions: an admission by an employer of these kinds (every `Admission`). -/
def mandatoryNotice : Norm Admission Bool :=
  { source := lawSource
    enacted := 20220921
    scope := fun _ => True
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ notice => notice = true }

/-- FBiH law čl. 20a st. 2: the same rule for employers "čiji je osnivač Federacija, kanton, grad ili općina" and the other kinds,
"prijem u radni odnos vrši se nakon provedene procedure obaveznog javnog oglašavanja za prijem u radni odnos." Čl. 1 has the same
clause as the cantonal law. -/
def mandatoryNoticeFbih : Norm Admission Bool :=
  { source := fbihLawSource
    scope := fun _ => True
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ notice => notice = true }

/-- Decree čl. 1 st. 1 and 2: the employers it binds. "… pravnim osobama sa javnim ovlastima prenesenim županijskim propisima …,
osim ako postupak prijema u radni odnos nije reguliran posebnim propisom"; "Ova uredba se ne primjenjuje u tijelima državne
službe, obrazovnim javnim ustanovama (…) ili drugim pravnim osobama …". -/
def UnderDecree (s : Admission) : Prop :=
  (s.kind = .publicPowers → s.cantonalPowers = true) ∧ s.specialRegime = false

/-- Decree čl. 5: "Iznimno od odredbe članka 4. ove Uredbe, kod poslodavaca iz članka 1. stavak (1) ove Uredbe prijem u radni odnos
vrši se bez provedene procedure obveznog javnog oglašavanja u slučaju: …", for one of its points.

Priority: the decree yields where the admission procedure is "reguliran posebnim propisom" (čl. 1 st. 1), read, as in BIH-0050, as
a regulation other than the labour laws, the general laws it implements. -/
def exempt (point : String) (case : Admission → Prop) : Norm Admission Bool :=
  { source := decreeSource point
    enacted := 20230420
    scope := fun s => UnderDecree s ∧ case s
    yields := fun src => src.act ≠ "Zakon o radu"
    deontic := .permission fun _ notice => notice = false }

/-- Tač. b: "prijema u radni odnos na određeno vrijeme najdulje do šest (6) mjeseci, jednokratno u tijeku jedne kalendarske godine
za konkretno radno mjesto". -/
def exemptShortTerm : Norm Admission Bool :=
  exempt "čl. 5 tač. b" fun s => s.fixedTerm = true ∧ s.months ≤ 6 ∧ s.firstThisYearForPost = true

/-- Tač. c: "prijema u radni odnos na određeno vrijeme po programima zapošljavanja javnih službi za upošljavanje, koji se provode u
skladu sa Zakonom o posredovanju u upošljavanju i socijalnoj sigurnosti neuposlenih osoba". -/
def exemptProgramme : Norm Admission Bool :=
  exempt "čl. 5 tač. c" fun s => s.fixedTerm = true ∧ s.employmentProgramme = true

/-- Tač. d: "prijem u radni odnos na određeno vrijeme najdalje do dvanaest (12) mjeseci ukupno za konkretno radno mjesto, za vrijeme
proglašenog stanja prirodne ili druge nesreće ili epidemije zarazne bolesti u Županiji, kao i za vrijeme izvanrednog stanja u
Federaciji BiH, proglašenog od strane nadležnih institucija." -/
def exemptEmergency : Norm Admission Bool :=
  exempt "čl. 5 tač. d" fun s => s.fixedTerm = true ∧ s.totalMonthsForPost ≤ 12 ∧ s.declaredEmergency = true

/-- A municipal public utility employs a new person for five months, the first such admission to the post this year. -/
def witness : Admission :=
  { kind := .publicEnterprise, cantonalPowers := false, specialRegime := false, fixedTerm := true, months := 5,
    firstThisYearForPost := true, employmentProgramme := false, declaredEmergency := false, totalMonthsForPost := 5 }

theorem underDecree_witness : UnderDecree witness := ⟨fun h => Kind.noConfusion h, rfl⟩

/-- Every point of čl. 5 that has a case collides with the cantonal law: ranks differ and neither norm yields to the other. -/
theorem conflict_of_case {point : String} {case : Admission → Prop} {w : Admission} (hw : UnderDecree w) (hc : case w) :
    GenuineConflict (exempt point case) mandatoryNotice :=
  ⟨w, ⟨Norm.applies_of_no_exceptions rfl ⟨hw, hc⟩, Norm.applies_of_no_exceptions rfl trivial,
      false, rfl, fun h => Bool.false_ne_true h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h rfl) (fun h => Rank.noConfusion h.1)⟩

/-- The witness in words: a municipal public utility of Kanton 10 (an employer of both acts, under no special regime) admits a new
worker on a five-month contract, the first for the post in the calendar year, without a public notice. Čl. 5 tač. b of the decree
allows it, čl. 20 st. 4 of the law requires the notice for every admission. The law is higher, which makes the decree unlawful there
but does not reconcile the two. -/
theorem conflict : GenuineConflict exemptShortTerm mandatoryNotice :=
  conflict_of_case underDecree_witness ⟨rfl, by decide, rfl⟩

/-- The same admission under a programme of the employment service (tač. c). -/
theorem conflict_c : GenuineConflict exemptProgramme mandatoryNotice :=
  conflict_of_case (w := { witness with employmentProgramme := true }) ⟨fun h => Kind.noConfusion h, rfl⟩ ⟨rfl, rfl⟩

/-- The same admission during a declared disaster (tač. d). -/
theorem conflict_d : GenuineConflict exemptEmergency mandatoryNotice :=
  conflict_of_case (w := { witness with declaredEmergency := true }) ⟨fun h => Kind.noConfusion h, rfl⟩ ⟨rfl, by decide, rfl⟩

/-- The decree collides with the federal law in the same admission: another legal order, and neither norm yields. -/
theorem conflict_fbih : GenuineConflict exemptShortTerm mandatoryNoticeFbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨underDecree_witness, rfl, by decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl trivial, false, rfl, fun h => Bool.false_ne_true h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h rfl) (fun h => Rank.noConfusion h.1)⟩

/-- *Lex superior* decides for the cantonal law wherever both govern; it does not reconcile them. -/
theorem law_prevails (s : Admission) (ha : mandatoryNotice.applies s) (hb : exemptShortTerm.applies s) :
    Prevails mandatoryNotice exemptShortTerm s :=
  (superior_beats_posterior (a := mandatoryNotice) (b := exemptShortTerm) rfl (by decide)
    (fun h => Rank.noConfusion h.1) (fun h => h) ha hb).2

end BihLaw.Findings.Bih1470
