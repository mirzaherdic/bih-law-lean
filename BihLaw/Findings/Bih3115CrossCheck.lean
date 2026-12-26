import BihLaw.Defeasible

/-!
# BIH-3115: second, independent formalization (MH-2387)

The RS law lets a foreigner be naturalised from the age of 16 if emancipated (čl. 11 st. 1 tač. a); the state law only from 18
(čl. 9 st. 1 tač. a), and its text has no word on emancipation.

Written from the claim and the articles in `corpus/` only, before the first module was opened.

**Who decides, and why both laws govern the decision.** The RS ministry decides on the application (RS law čl. 31 st. 1), and
the state law leaves decisions under its čl. 9 and 12 to 'kompetentne vlasti entiteta' (čl. 31 st. 2). Whoever becomes a citizen
of Republika Srpska is 'samim tim' a citizen of BiH (RS law čl. 2 st. 1, state law čl. 2 st. 1), so one decision grants both. The
entity laws 'moraju biti u skladu sa Ustavom Bosne i Hercegovine i ovim zakonom' (state law čl. 1 st. 2). That is an order to the
entity lawmaker, not a clause by which the RS law gives way, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih3115CrossCheck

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
  { term := "da dovoljno poznaje pismo i jezik jednog od konstitutivnih naroda Republike Srpske"
    source := rsSource "čl. 11 st. 1 tač. v"
    decidedBy := "Ministarstvo uprave i lokalne samouprave (čl. 31 st. 1)"
    why := "how much knowledge is enough is judged in the case" }

def noThreat : OpenTerm Applicant :=
  { term := "da ne predstavlja prijetnje po bezbjednost Bosne i Hercegovine i Republike Srpske"
    source := rsSource "čl. 11 st. 1 tač. ž"
    decidedBy := "Ministarstvo uprave i lokalne samouprave (čl. 31 st. 1)"
    why := "whether a person is a threat to security is an assessment" }

def income : OpenTerm Applicant :=
  { term := "da ima obezbijeđen stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju da obezbijedi pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := rsSource "čl. 11 st. 1 tač. z"
    decidedBy := "Ministarstvo uprave i lokalne samouprave (čl. 31 st. 1)"
    why := "the law gives no amount and no kind of proof" }

/-- The ground of refusal of st. 2, an exception to the permission. -/
def refusalGround : OpenTerm Applicant :=
  { term := "ako postoje osnovani razlozi za sumnju da bi se sticanjem državljanstva po tom zahtjevu ugrozila bezbjednost Bosne i Hercegovine i Republike Srpske i javni red i mir ili ako sticanje državljanstva prirođenjem nije u skladu sa interesima Bosne i Hercegovine i Republike Srpske iz nekog drugog razloga utvrđenog u samom postupku"
    source := rsSource "čl. 11 st. 2"
    decidedBy := "Ministarstvo uprave i lokalne samouprave (čl. 31 st. 1)"
    why := "founded suspicion and the interests of BiH and Republika Srpska are assessments" }

/-- RS law čl. 11 st. 1: 'Strani državljanin koji je podnio zahtjev za sticanje državljanstva Republike Srpske može steći
državljanstvo prirođenjem ako ispunjava sljedeće uslove', all of tač. a to k:
a) 'da je napunio 18 godina života ili da je navršenjem 16 godina života stekao poslovnu sposobnost emancipacijom';
b) 'odobren stalni boravak na teritoriji Republike Srpske najmanje tri godine prije podnošenja zahtjeva'; v) language;
g) 'da mu nije izrečena mjera bezbjednosti protjerivanje stranca ili zaštitna mjera udaljavanje iz zemlje' by a body of the
constitutions; d) 'da nije osuđivan u Republici Srpskoj na izdržavanje kazne za krivična djela sa umišljajem na duže od tri
godine u periodu od osam godina prije podnošenja zahtjeva'; đ) former citizenship; e) no criminal proceedings; ž) no threat;
z) means; i) taxes; j) the statement; k) the guarantee. The refusal of st. 2 is an exception. -/
def permission : Norm Applicant Decision :=
  { source := rsSource "čl. 11 st. 1 tač. a"
    scope := fun s =>
      s.basis = .general ∧ s.foreignCitizen = true ∧
      (18 ≤ s.age ∨ (16 ≤ s.age ∧ s.emancipated = true)) ∧
      36 ≤ s.permanentRS ∧ language.Holds s ∧
      (∀ x, s.expulsion = some x → x.byConstitutionalBody = false) ∧
      (∀ t, s.sentence = some t → t.place = .republikaSrpska → ¬ Counts t) ∧
      s.formerCitizenshipSettled = true ∧ s.criminalProceedings = false ∧ noThreat.Holds s ∧ income.Holds s ∧
      s.taxesPaid = true ∧ s.statementGiven = true ∧ s.guarantee = true
    exceptions := [{ source := rsSource "čl. 11 st. 2", holds := refusalGround.Holds }]
    deontic := .permission fun _ c => c = .grant }

/-- State law čl. 9 st. 1 tač. a: naturalisation 'ako ispunjava slijedeće uslove: a) da je napunio 18 godina starosti'. Whoever is
younger may not be granted it. The condition binds the decision: a citizenship acquired without the conditions of čl. 9 may be withdrawn (čl. 23 tač. c),
and the state ministry stops an entity decision that does not meet them (čl. 32 st. 2).

Exceptions: the bases that do not ask for this age. The spouse of a citizen (čl. 10), a child of a new citizen (čl. 11, 12 st. 2),
reacquisition (čl. 14, 'osim uslova iz stava (1) tač. a) i b)'), a person of special benefit (čl. 15), citizens of the former SFRJ
(čl. 42). Refugees and emigrants are not freed from it (čl. 12 st. 1, 13 st. 1). -/
def ban : Norm Applicant Decision :=
  { source := stateSource "čl. 9 st. 1 tač. a"
    scope := fun s => s.age < 18
    exceptions :=
      [{ source := stateSource "čl. 10", holds := fun s => s.basis = .spouse },
        { source := stateSource "čl. 11 st. 1; čl. 12 st. 2", holds := fun s => s.basis = .child },
        { source := stateSource "čl. 14", holds := fun s => s.basis = .reacquisition },
        { source := stateSource "čl. 15", holds := fun s => s.basis = .specialInterest },
        { source := stateSource "čl. 42 st. 3, 4", holds := fun s => s.basis = .formerSfrj }]
    deontic := .duty fun _ c => c = .refuse }

/-- A foreign citizen aged 17, married at 16 with the court's leave, with four years of approved permanent residence in Republika
Srpska, who meets every other condition. Neither parent has BiH citizenship, and the marriage is younger than the five years of
čl. 10, so only the general basis is open. -/
def witness : Applicant :=
  { basis := .general
    foreignCitizen := true
    age := 17
    emancipated := true
    permanentRS := 48
    permanentElsewhere := 0
    protectedRS := 0
    protectedElsewhere := 0
    expulsion := none
    sentence := none
    formerCitizenshipSettled := true
    criminalProceedings := false
    taxesPaid := true
    statementGiven := true
    guarantee := true }

/-- If the ministry finds that the witness knows the language, is no threat and has the means, and sees no ground of refusal under
čl. 11 st. 2, the RS law lets it grant the citizenship; the state law does not, because the applicant is under 18. The two are laws
of different legal orders and neither yields, so nothing settles the collision. -/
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
    rcases he with rfl | rfl | rfl | rfl | rfl <;> simp [witness]
  · intro hd
    cases hd
  · exact unsettled_of_order_ne (by simp [permission, ban, rsSource, stateSource]) (fun h => h) (fun h => h)

/-- Control: the two collide only for an emancipated person of 16 or 17. -/
theorem collide_only_16_17 {s : Applicant} (h : Collide permission ban s) :
    16 ≤ s.age ∧ s.age < 18 ∧ s.emancipated = true := by
  have hb : s.age < 18 := h.2.1.1
  rcases h.1.1.2.2.1 with ha | ⟨ha, he⟩
  · omega
  · exact ⟨ha, hb, he⟩

end BihLaw.Findings.Bih3115CrossCheck
