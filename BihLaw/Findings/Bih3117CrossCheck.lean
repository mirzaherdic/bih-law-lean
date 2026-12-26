import BihLaw.Defeasible

/-!
# BIH-3117: second, independent formalization (MH-2387)

The RS law bars a foreigner on whom an expulsion was ever imposed (čl. 11 st. 1 tač. g); the state law only while the decision is
still in force (čl. 9 st. 1 tač. d). Both name the same two measures.

Written from the claim and the articles in `corpus/` only, before the first module was opened.

**Who decides, and why both laws govern the decision.** The RS ministry decides on the application (RS law čl. 31 st. 1), and
the state law leaves decisions under its čl. 9 and 12 to 'kompetentne vlasti entiteta' (čl. 31 st. 2). Whoever becomes a citizen
of Republika Srpska is 'samim tim' a citizen of BiH (RS law čl. 2 st. 1, state law čl. 2 st. 1), so one decision grants both. The
entity laws 'moraju biti u skladu sa Ustavom Bosne i Hercegovine i ovim zakonom' (state law čl. 1 st. 2). That is an order to the
entity lawmaker, not a clause by which the RS law gives way, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih3117CrossCheck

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
  { source := stateSource "čl. 9 st. 1 tač. d"
    scope := fun s =>
      s.basis = .general ∧ s.foreignCitizen = true ∧ 18 ≤ s.age ∧
      36 ≤ s.permanentRS + s.permanentElsewhere ∧ language.Holds s ∧
      (∀ x, s.expulsion = some x → ¬ (x.byConstitutionalBody = true ∧ x.stillInForce = true)) ∧
      (∀ t, s.sentence = some t → ¬ Counts t) ∧
      s.formerCitizenshipSettled = true ∧ s.criminalProceedings = false ∧ noThreat.Holds s ∧ income.Holds s ∧
      s.taxesPaid = true ∧ s.statementGiven = true ∧ s.guarantee = true
    exceptions := [{ source := stateSource "čl. 9 st. 2", holds := refusalGround.Holds }]
    deontic := .permission fun _ c => c = .grant }

/-- RS law čl. 11 st. 1 tač. g: 'da mu nije izrečena mjera bezbjednosti protjerivanje stranca ili zaštitna mjera udaljavanje iz zemlje
od strane nadležnog organa ustanovljenog Ustavom Bosne i Hercegovine ili Ustavom Republike Srpske'. The text looks at the imposing
and has no words on how long the measure runs. The condition binds the decision: a citizenship acquired without the conditions of čl. 11 may be withdrawn (RS law čl. 26
tač. v).

Exceptions: the bases that have their own list without this condition: spouse (čl. 12), child (čl. 15), citizens of the former
SFRJ (čl. 38, 39). Čl. 13, 16, 17 and 28 free nobody from tač. g. (The evidence rulebook čl. 7 st. 2 disregards an expulsion from
before a refugee status; it is a bylaw, and the witness is no refugee.) -/
def ban : Norm Applicant Decision :=
  { source := rsSource "čl. 11 st. 1 tač. g"
    scope := fun s => ∃ x, s.expulsion = some x ∧ x.byConstitutionalBody = true
    exceptions :=
      [{ source := rsSource "čl. 12", holds := fun s => s.basis = .spouse },
        { source := rsSource "čl. 15", holds := fun s => s.basis = .child },
        { source := rsSource "čl. 38; čl. 39", holds := fun s => s.basis = .formerSfrj }]
    deontic := .duty fun _ c => c = .refuse }

/-- A foreign citizen of 35 who was expelled many years ago by a body of BiH for a limited time (a ban on entry of one to five years,
state law on foreigners čl. 105 st. 1). The time ran out, the applicant came back lawfully and has had approved permanent residence
in Republika Srpska for four years. -/
def witness : Applicant :=
  { basis := .general
    foreignCitizen := true
    age := 35
    emancipated := false
    permanentRS := 48
    permanentElsewhere := 0
    protectedRS := 0
    protectedElsewhere := 0
    expulsion := some { byConstitutionalBody := true, stillInForce := false }
    sentence := none
    formerCitizenshipSettled := true
    criminalProceedings := false
    taxesPaid := true
    statementGiven := true
    guarantee := true }

/-- The expulsion of the witness is no longer in force, so (the language, the means and the absence of a threat being found, and no
ground of refusal) the state law lets the ministry grant the citizenship; the RS law does not, because the measure was imposed.
Laws of different legal orders, neither yielding: nothing settles the collision. -/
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
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · intro hd
    cases hd
  · exact unsettled_of_order_ne (by simp [permission, ban, rsSource, stateSource]) (fun h => h) (fun h => h)

/-- Control: the two collide only where the measure imposed is no longer in force. -/
theorem collide_only_expired {s : Applicant} (h : Collide permission ban s) :
    ∃ x, s.expulsion = some x ∧ x.stillInForce = false := by
  obtain ⟨x, hx, hc⟩ := h.2.1.1
  refine ⟨x, hx, ?_⟩
  have hp := h.1.1.2.2.2.2.2.1 x hx
  cases hs : x.stillInForce with
  | false => rfl
  | true => exact absurd ⟨hc, hs⟩ hp

end BihLaw.Findings.Bih3117CrossCheck
