import BihLaw.Defeasible

/-!
# BIH-3116: second, independent formalization (MH-2387)

The RS law counts only years of residence in Republika Srpska: three of approved permanent residence for a foreigner (čl. 11 st. 1
tač. b), five of unbroken residence for a stateless person or refugee (čl. 16 st. 1). The state law counts the same years anywhere
in BiH (čl. 9 st. 1 tač. b, čl. 12 st. 1). Two pairs, `conflict` and `conflict_refugee`.

The law on foreigners approves a permanent residence for all of BiH (state law čl. 47 st. 5), so one could say that such a permit is
always also one 'na teritoriji Republike Srpske'. That reading would leave the RS words without a use, and the twin law of the Federation
(čl. 8 st. 1 tač. b) shows what they mean: three years 'na teritoriji Bosne i Hercegovine', permanent residence 'na teritoriji
Federacije' only at the time of the application. `no_conflict_if_permit_everywhere` is that reading; the second pair does not depend
on it, since čl. 16 speaks of the residence itself.

Written from the claim and the articles in `corpus/` only, before the first module was opened.

**Who decides, and why both laws govern the decision.** The RS ministry decides on the application (RS law čl. 31 st. 1), and
the state law leaves decisions under its čl. 9 and 12 to 'kompetentne vlasti entiteta' (čl. 31 st. 2). Whoever becomes a citizen
of Republika Srpska is 'samim tim' a citizen of BiH (RS law čl. 2 st. 1, state law čl. 2 st. 1), so one decision grants both. The
entity laws 'moraju biti u skladu sa Ustavom Bosne i Hercegovine i ovim zakonom' (state law čl. 1 st. 2). That is an order to the
entity lawmaker, not a clause by which the RS law gives way, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih3116CrossCheck

/-- The provision on which the application rests. Both laws have the same set, under different article numbers. -/
inductive Basis where
  /-- A foreigner under the general conditions (RS čl. 11, BiH čl. 9). -/
  | general
  /-- The spouse of a citizen (RS čl. 12, BiH čl. 10). -/
  | spouse
  /-- A child of a person who acquired citizenship (RS čl. 15 and 16 st. 2, BiH čl. 11 and 12 st. 2). -/
  | child
  /-- A stateless person or a refugee (RS čl. 16 st. 1, BiH čl. 12 st. 1). -/
  | statelessOrRefugee
  /-- A returned emigrant, a descendant or the spouse of one (RS čl. 13, BiH čl. 13). -/
  | emigrant
  /-- Someone who gave the citizenship up for another one (RS čl. 28, BiH čl. 14). -/
  | reacquisition
  /-- A person of special interest or benefit (RS čl. 17, BiH čl. 15). -/
  | specialInterest
  /-- A citizen of the former SFRJ settled by the end of 2000 (RS čl. 38, 39, BiH čl. 42 st. 3, 4). -/
  | formerSfrj
  deriving DecidableEq, Repr

/-- Where a sentence was passed. -/
inductive Place where
  | republikaSrpska
  | federation
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- An expulsion or removal measure once imposed on the applicant. -/
structure Expulsion where
  /-- Imposed by a body established by the BiH or the RS Constitution. -/
  byConstitutionalBody : Bool
  /-- 'ova odluka još uvijek na snazi'. -/
  stillInForce : Bool
  deriving DecidableEq, Repr

/-- A final prison sentence. -/
structure Sentence where
  place : Place
  /-- For an offence committed 'sa umišljajem' / 'sa predumišljajem' (intent). -/
  intentional : Bool
  /-- Its length in months; 'duže od tri godine' is more than 36. -/
  months : Nat
  /-- Months from the sentence to the application; 'osam godina' is 96. -/
  monthsBefore : Nat
  /-- Deleted from the record: the person then counts as not sentenced (KZ RS čl. 89 st. 1). -/
  deleted : Bool
  deriving DecidableEq, Repr

/-- A foreigner who has applied to the RS ministry, with every fact the two lists of conditions ask for. -/
structure Applicant where
  basis : Basis
  /-- 'Strani državljanin' (RS), 'Stranac' (BiH). -/
  foreignCitizen : Bool
  age : Nat
  /-- Acquired legal capacity by emancipation (marriage with the court's leave, RS family law čl. 94 st. 3). -/
  emancipated : Bool
  /-- Months of approved permanent residence just before the application, spent in Republika Srpska. -/
  permanentRS : Nat
  /-- The same, spent in the Federation or in Brčko. -/
  permanentElsewhere : Nat
  /-- Months of unbroken residence as a stateless person or refugee just before the application, in Republika Srpska. -/
  protectedRS : Nat
  /-- The same, in the Federation or in Brčko. -/
  protectedElsewhere : Nat
  expulsion : Option Expulsion
  sentence : Option Sentence
  /-- The former citizenship ends first, or need not (treaty, not allowed, not reasonable to ask). -/
  formerCitizenshipSettled : Bool
  criminalProceedings : Bool
  taxesPaid : Bool
  /-- The statement accepting the legal system and constitutional order. -/
  statementGiven : Bool
  guarantee : Bool
  deriving DecidableEq, Repr

/-- What the RS ministry decides. -/
inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

def rsSource (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-- A sentence that both laws would count, wherever it was passed: 'za krivična djela sa umišljajem na duže od tri godine u
periodu od osam godina prije podnošenja zahtjeva'. The state text has 'u periodu od 8 godina od podnošenja zahtjeva'; it can only
mean the years before, since the condition is judged when the application is decided. -/
def Counts (t : Sentence) : Prop :=
  t.intentional = true ∧ 36 < t.months ∧ t.monthsBefore ≤ 96 ∧ t.deleted = false

/-! ### The conditions of the permission that a body judges -/

def language : OpenTerm Applicant :=
  { term := "da dovoljno poznaje pismo i jezik jednog od konstitutivnih naroda Bosne i Hercegovine"
    source := stateSource "čl. 9 st. 1 tač. c"
    decidedBy := "kompetentne vlasti entiteta (čl. 31 st. 2)"
    why := "how much knowledge is enough is judged in the case" }

def noThreat : OpenTerm Applicant :=
  { term := "da ne predstavlja prijetnju po sigurnost Bosne i Hercegovine"
    source := stateSource "čl. 9 st. 1 tač. h"
    decidedBy := "kompetentne vlasti entiteta (čl. 31 st. 2)"
    why := "whether a person is a threat to security is an assessment" }

def income : OpenTerm Applicant :=
  { term := "da ima osiguran stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju da osigura pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := stateSource "čl. 9 st. 1 tač. i"
    decidedBy := "kompetentne vlasti entiteta (čl. 31 st. 2)"
    why := "the law gives no amount and no kind of proof" }

/-- The ground of refusal of st. 2, an exception to the permission. -/
def refusalGround : OpenTerm Applicant :=
  { term := "ako postoje osnovani razlozi za sumnju da bi se odobravanjem naturalizacije tom licu bila ugrožena sigurnost Bosne i Hercegovine i javni red i mir, ili ako naturalizacija nije u skladu sa interesima Bosne i Hercegovine iz nekog drugog razloga utvrđenog na osnovu cjelokupne procjene stanja podnosioca zahtjeva"
    source := stateSource "čl. 9 st. 2"
    decidedBy := "kompetentne vlasti entiteta (čl. 31 st. 2)"
    why := "founded suspicion and the interests of BiH are assessments" }

/-- State law čl. 9 st. 1: 'Stranac koji je podnio zahtjev za sticanje državljanstva BiH može steći državljanstvo naturalizacijom
ako ispunjava slijedeće uslove', all of tač. a to l: a) 'da je napunio 18 godina starosti'; b) 'odobren stalni boravak na
teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva'; c) language; d) 'da mu nije izrečena mjera
sigurnosti protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja stranaca sa teritorije Bosne i Hercegovine … i da je
ova odluka još uvijek na snazi'; e) 'da nije osuđivan na izdržavanje kazne za krivična djela sa predumišljajem na duže od tri
godine u periodu od 8 godina od podnošenja zahtjeva'; f) former citizenship; g) no criminal proceedings; h) no threat; i) means;
j) taxes; k) the statement; l) the guarantee. The refusal of st. 2 is an exception.

Tač. d says badly what it means: read word for word it would ask that no measure was imposed and that it is in force. It bars
the applicant if a measure was imposed **and** the decision is still in force. -/
def permission : Norm Applicant Decision :=
  { source := stateSource "čl. 9 st. 1 tač. b"
    scope := fun s =>
      s.basis = .general ∧ s.foreignCitizen = true ∧ 18 ≤ s.age ∧
      36 ≤ s.permanentRS + s.permanentElsewhere ∧ language.Holds s ∧
      (∀ x, s.expulsion = some x → ¬ (x.byConstitutionalBody = true ∧ x.stillInForce = true)) ∧
      (∀ t, s.sentence = some t → ¬ Counts t) ∧
      s.formerCitizenshipSettled = true ∧ s.criminalProceedings = false ∧ noThreat.Holds s ∧ income.Holds s ∧
      s.taxesPaid = true ∧ s.statementGiven = true ∧ s.guarantee = true
    exceptions := [{ source := stateSource "čl. 9 st. 2", holds := refusalGround.Holds }]
    deontic := .permission fun _ c => c = .grant }

/-- RS law čl. 11 st. 1 tač. b: 'da ima odobren stalni boravak na teritoriji Republike Srpske najmanje tri godine prije podnošenja
zahtjeva'. Whoever has fewer years there may not be granted the citizenship. The condition binds the decision: a citizenship acquired without the conditions of čl. 11 may be withdrawn (RS law čl. 26
tač. v).

Exceptions: the bases freed from tač. b or with their own rule on residence: spouse (čl. 12), child (čl. 15, 16 st. 2), stateless
person or refugee (čl. 16 st. 1), special interest (čl. 17), reacquisition (čl. 28), citizens of the former SFRJ (čl. 38, 39).
Returned emigrants are not freed from it (čl. 13 st. 1). -/
def ban : Norm Applicant Decision :=
  { source := rsSource "čl. 11 st. 1 tač. b"
    scope := fun s => s.permanentRS < 36
    exceptions :=
      [{ source := rsSource "čl. 12", holds := fun s => s.basis = .spouse },
        { source := rsSource "čl. 15; čl. 16 st. 2", holds := fun s => s.basis = .child },
        { source := rsSource "čl. 16 st. 1", holds := fun s => s.basis = .statelessOrRefugee },
        { source := rsSource "čl. 17", holds := fun s => s.basis = .specialInterest },
        { source := rsSource "čl. 28 st. 1", holds := fun s => s.basis = .reacquisition },
        { source := rsSource "čl. 38; čl. 39", holds := fun s => s.basis = .formerSfrj }]
    deontic := .duty fun _ c => c = .refuse }

/-- A foreign citizen of 35 with four years of approved permanent residence: three in Sarajevo, then one in Banja Luka, where the
application is made. -/
def witness : Applicant :=
  { basis := .general
    foreignCitizen := true
    age := 35
    emancipated := false
    permanentRS := 12
    permanentElsewhere := 36
    protectedRS := 0
    protectedElsewhere := 0
    expulsion := none
    sentence := none
    formerCitizenshipSettled := true
    criminalProceedings := false
    taxesPaid := true
    statementGiven := true
    guarantee := true }

/-- The witness has four years in BiH, so (the language, the means and the absence of a threat being found, and no ground of refusal) the
state law lets the ministry grant the citizenship; the RS law does not, because only one year was spent in Republika Srpska. Laws of
different legal orders, neither yielding: nothing settles the collision. -/
theorem conflict (h : Determined [language, noThreat, income] witness) (hr : ¬ refusalGround.Holds witness) :
    GenuineConflict permission ban := by
  have hl : language.Holds witness := h _ (by simp)
  have ht : noThreat.Holds witness := h _ (by simp)
  have hi : income.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .grant, rfl, ?_⟩, ?_⟩
  · refine ⟨rfl, rfl, ?_, ?_, hl, ?_, ?_, rfl, rfl, ht, hi, rfl, rfl, rfl⟩ <;> simp [witness, Counts]
  · intro e he
    simp only [permission, List.mem_singleton] at he
    subst he
    exact hr
  · simp [ban, witness, Counts]
  · intro e he
    simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [witness]
  · intro hd
    cases hd
  · exact unsettled_of_order_ne (by simp [permission, ban, rsSource, stateSource]) (fun h => h) (fun h => h)

/-- Control: the two collide only where some of the residence was outside Republika Srpska. -/
theorem collide_only_elsewhere {s : Applicant} (h : Collide permission ban s) : 0 < s.permanentElsewhere := by
  have hb : s.permanentRS < 36 := h.2.1.1
  have hp : 36 ≤ s.permanentRS + s.permanentElsewhere := h.1.1.2.2.2.1
  omega

/-- The reading not taken: a permit valid in all of BiH counts as one in Republika Srpska wherever its holder lived. -/
def banIfPermitEverywhere : Norm Applicant Decision :=
  { ban with scope := fun s => s.permanentRS + s.permanentElsewhere < 36 }

/-- Under that reading tač. b asks for the same as the state law and the first pair does not collide. -/
theorem no_conflict_if_permit_everywhere : ¬ GenuineConflict permission banIfPermitEverywhere := by
  rintro ⟨s, ⟨hp, hb, _⟩, _⟩
  have h1 : 36 ≤ s.permanentRS + s.permanentElsewhere := hp.1.2.2.2.1
  have h2 : s.permanentRS + s.permanentElsewhere < 36 := hb.1
  omega

/-! ### Stateless persons and refugees -/

/-- State law čl. 12 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo BiH, bez ispunjavanja
uslova iz člana 9. stav (1) tač. b), c), f), i) i j), samo ako u statusu lica bez državljanstva ili izbjeglice ima neprekidan boravak
na teritoriji Bosne i Hercegovine u trajanju od pet godina prije podnošenja zahtjeva.' Tač. a, d, e, g, h, k and l stay, and so does
the refusal of čl. 9 st. 2. (The guarantee rulebook frees these persons from tač. l; the condition is kept here, which can only
narrow the permission.) -/
def refugeePermission : Norm Applicant Decision :=
  { source := stateSource "čl. 12 st. 1"
    scope := fun s =>
      s.basis = .statelessOrRefugee ∧ 60 ≤ s.protectedRS + s.protectedElsewhere ∧ 18 ≤ s.age ∧
      (∀ x, s.expulsion = some x → ¬ (x.byConstitutionalBody = true ∧ x.stillInForce = true)) ∧
      (∀ t, s.sentence = some t → ¬ Counts t) ∧
      s.criminalProceedings = false ∧ noThreat.Holds s ∧ s.statementGiven = true ∧ s.guarantee = true
    exceptions := [{ source := stateSource "čl. 9 st. 2", holds := refusalGround.Holds }]
    deontic := .permission fun _ c => c = .grant }

/-- RS law čl. 16 st. 1: the same persons 'samo ako u statusu lica bez državljanstva ili izbjeglice ima neprekidan boravak na
teritoriji Republike Srpske u trajanju od pet godina prije podnošenja zahtjeva'. With 'samo ako', fewer years in Republika Srpska
close this basis. -/
def refugeeBan : Norm Applicant Decision :=
  { source := rsSource "čl. 16 st. 1"
    scope := fun s => s.basis = .statelessOrRefugee ∧ s.protectedRS < 60
    deontic := .duty fun _ c => c = .refuse }

/-- A stateless person with six years of unbroken residence in that status: four in the Federation, then two in Republika Srpska. -/
def refugeeWitness : Applicant :=
  { basis := .statelessOrRefugee
    foreignCitizen := false
    age := 35
    emancipated := false
    permanentRS := 0
    permanentElsewhere := 0
    protectedRS := 24
    protectedElsewhere := 48
    expulsion := none
    sentence := none
    formerCitizenshipSettled := true
    criminalProceedings := false
    taxesPaid := true
    statementGiven := true
    guarantee := true }

/-- If the witness is found to be no threat and there is no ground of refusal, the state law lets the ministry grant the
citizenship after six years in BiH; the RS law does not, because only two were spent in Republika Srpska. -/
theorem conflict_refugee (h : Determined [noThreat] refugeeWitness) (hr : ¬ refusalGround.Holds refugeeWitness) :
    GenuineConflict refugeePermission refugeeBan := by
  have ht : noThreat.Holds refugeeWitness := h _ (by simp)
  refine ⟨refugeeWitness, ⟨⟨?_, ?_⟩, ?_, .grant, rfl, ?_⟩, ?_⟩
  · refine ⟨rfl, ?_, ?_, ?_, ?_, rfl, ht, rfl, rfl⟩ <;> simp [refugeeWitness]
  · intro e he
    simp only [refugeePermission, List.mem_singleton] at he
    subst he
    exact hr
  · exact Norm.applies_of_no_exceptions rfl (by simp [refugeeBan, refugeeWitness])
  · intro hd
    cases hd
  · exact unsettled_of_order_ne (by simp [refugeePermission, refugeeBan, rsSource, stateSource]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih3116CrossCheck
