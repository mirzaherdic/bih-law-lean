import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3139, cross-check (MH-2394)

Second formalization, written without reading `BihLaw.Findings.Bih3139` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2394 and the texts in
`corpus/rs/zakon-o-drzavljanstvu-republike-srpske/` (Službeni glasnik Republike Srpske 59/14) and
`corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine/` (Službeni glasnik BiH 22/16, official consolidated text).

**The texts.**

* State čl. 30 st. 3: "Lica sa prebivalištem u Brčko Distriktu Bosne i Hercegovine koja stiču državljanstvo BiH naturalizacijom, biraju
  svoje entitetsko državljanstvo." Who acquires it: čl. 9 (permanent residence "na teritoriji Bosne i Hercegovine najmanje tri godine")
  and čl. 10 (spouse, permanent residence "na teritoriji Bosne i Hercegovine"); čl. 9 st. 2 refuses for security or other interests.
* RS čl. 11 st. 1: a foreigner "može steći državljanstvo prirođenjem ako ispunjava sljedeće uslove: … b) da ima odobren stalni boravak
  na teritoriji Republike Srpske najmanje tri godine prije podnošenja zahtjeva". RS čl. 12 st. 1: the spouse "može steći … pod
  sljedećim uslovima: … v) da ima odobren stalni boravak na teritoriji Republike Srpske". RS čl. 26 tač. v: citizenship acquired
  without these conditions may be withdrawn.
* Other ways in, without tač. b: RS čl. 16 (stateless persons and refugees), čl. 17 (special interest), čl. 28 (reacquisition).

**Readings.**

* *The District is not 'teritorija Republike Srpske' in the RS law.* The BiH Constitution calls it a condominium of the entities
  (čl. VI.4, Amandman I), but the RS law keeps the two apart: čl. 29 st. 1 gives a citizen of the Federation 'sa prebivalištem na teritoriji
  Republike Srpske' what čl. 30 st. 3 gives one with residence in the District, and čl. 30 would be empty if the District were
  included. This is an inference; the other reading is the control `no_conflict_if_condominium`.
* *The choice is made on naturalisation, not after it.* State čl. 31 st. 2 gives naturalisation to the entities, and the form of the guarantee
  (state rulebook 7/14, Prilog) promises the citizenship of BiH and of a named entity together. RS čl. 30 st. 2 and 3 let a District
  resident choose or change to RS citizenship, but only one who is already a citizen of BiH; čl. 31 st. 4 names only them. The
  Federation law asks for permanent residence 'na teritoriji Federacije' when the request is filed (FBiH čl. 8 st. 1 tač. b, čl. 9
  tač. c), so a District resident cannot first be naturalised there either.
* A foreigner's 'prebivalište' is the place where one with permanent residence has settled (Zakon o strancima čl. 100 st. 2).
* The sufficient knowledge of the language, the threat to security and the refusal of čl. 9 st. 2 are for the authority to judge: open terms.
-/

namespace BihLaw.Findings.Bih3139CrossCheck

open BihLaw

inductive Place where
  | republikaSrpska
  | federation
  | brcko
  deriving DecidableEq, Repr

inductive Entity where
  | republikaSrpska
  | federation
  deriving DecidableEq, Repr

inductive Route where
  /-- RS čl. 11, state čl. 9 -/
  | general
  /-- spouse of a citizen: RS čl. 12, state čl. 10 -/
  | spouse
  deriving DecidableEq, Repr

/-- A foreigner applies for citizenship by naturalisation. -/
structure Situation where
  route : Route
  age : Nat
  /-- the approved permanent residence is still in force -/
  permanentResidence : Bool
  /-- where the foreigner has settled with it -/
  livesIn : Place
  /-- years of permanent residence in BiH before the application, all of them in `livesIn` -/
  years : Nat
  /-- years of marriage before the application; the marriage lasts -/
  marriageYears : Nat
  /-- the former citizenship has ended -/
  formerCitizenshipEnded : Bool
  /-- an expulsion or removal measure was imposed -/
  expelled : Bool
  /-- sentenced to over three years for an intentional offence in the last eight years -/
  convicted : Bool
  criminalProceedings : Bool
  incomeSecured : Bool
  taxesSettled : Bool
  declarationSigned : Bool
  guaranteeValid : Bool
  /-- stateless or a refugee, with five years of residence in RS (RS čl. 16) -/
  statelessOrRefugeeInRS : Bool
  /-- the naturalisation has been found of special interest for RS (RS čl. 17) -/
  specialInterest : Bool
  /-- lost RS citizenship by renunciation or release and meets the residence rule of RS čl. 28 -/
  reacquisition : Bool
  deriving DecidableEq, Repr

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

def language : OpenTerm Situation :=
  { term := "da dovoljno poznaje pismo i jezik jednog od konstitutivnih naroda Bosne i Hercegovine"
    source := stateSrc "čl. 9 st. 1 tač. c"
    decidedBy := "the competent authority of the entity (čl. 31 st. 2)"
    why := "what knowledge is sufficient is a judgment on the applicant" }

def noThreat : OpenTerm Situation :=
  { term := "da ne predstavlja prijetnju po sigurnost Bosne i Hercegovine"
    source := stateSrc "čl. 9 st. 1 tač. h, čl. 10 tač. d"
    decidedBy := "the competent authority of the entity (čl. 31 st. 2)"
    why := "a threat to security is a judgment on the applicant" }

def refusalGround : OpenTerm Situation :=
  { term := "ako postoje osnovani razlozi za sumnju da bi se odobravanjem naturalizacije tom licu bila ugrožena sigurnost Bosne i Hercegovine i javni red i mir, ili ako naturalizacija nije u skladu sa interesima Bosne i Hercegovine iz nekog drugog razloga"
    source := stateSrc "čl. 9 st. 2"
    decidedBy := "the competent authority of the entity (čl. 31 st. 2)"
    why := "reasonable suspicion and the interests of BiH are judgments on the whole case" }

/-- The conditions of state čl. 9 st. 1 (general) and čl. 10 (spouse). The cases in which the former citizenship need not end (tač. f,
second sentence; bilateral agreements) and in which proof on criminal proceedings is not asked for are left out of both routes alike. -/
def MeetsStateConditions (s : Situation) : Prop :=
  match s.route with
  | .general => 18 ≤ s.age ∧ s.permanentResidence = true ∧ 3 ≤ s.years ∧ language.Holds s ∧ s.expelled = false ∧
      s.convicted = false ∧ s.formerCitizenshipEnded = true ∧ s.criminalProceedings = false ∧ noThreat.Holds s ∧
      s.incomeSecured = true ∧ s.taxesSettled = true ∧ s.declarationSigned = true ∧ s.guaranteeValid = true
  | .spouse => 5 ≤ s.marriageYears ∧ s.formerCitizenshipEnded = true ∧ s.permanentResidence = true ∧ noThreat.Holds s

/-- State čl. 30 st. 3: a person 'sa prebivalištem u Brčko Distriktu' who acquires BiH citizenship by naturalisation chooses the entity
citizenship; either entity may be chosen. Exception: naturalisation is refused under čl. 9 st. 2. -/
def state : Norm Situation (Option Entity) :=
  { source := stateSrc "čl. 30 st. 3"
    scope := fun s => s.livesIn = .brcko ∧ MeetsStateConditions s
    exceptions := [{ source := stateSrc "čl. 9 st. 2", holds := fun s => refusalGround.Holds s }]
    deontic := .permission fun _ c => c = some .republikaSrpska ∨ c = some .federation }

/-- RS čl. 16, 17 and 28 admit without the residence of čl. 11 st. 1 tač. b. -/
def otherWays : List (Exception Situation) :=
  [{ source := rsSrc "čl. 16 st. 1", holds := fun s => s.statelessOrRefugeeInRS = true },
   { source := rsSrc "čl. 17", holds := fun s => s.specialInterest = true },
   { source := rsSrc "čl. 28 st. 1", holds := fun s => s.reacquisition = true }]

/-- RS čl. 11 st. 1 tač. b: a foreigner is naturalised in RS only with permanent residence 'na teritoriji Republike Srpske najmanje tri
godine prije podnošenja zahtjeva'. -/
def rsGeneral : Norm Situation (Option Entity) :=
  { source := rsSrc "čl. 11 st. 1 tač. b"
    scope := fun s => s.route = .general
    exceptions := otherWays
    deontic := .duty fun s c => c = some .republikaSrpska →
      s.permanentResidence = true ∧ s.livesIn = .republikaSrpska ∧ 3 ≤ s.years }

/-- RS čl. 12 st. 1 tač. v: a citizen's spouse is naturalised in RS only with permanent residence 'na teritoriji Republike Srpske'. -/
def rsSpouse : Norm Situation (Option Entity) :=
  { source := rsSrc "čl. 12 st. 1 tač. v"
    scope := fun s => s.route = .spouse
    exceptions := otherWays
    deontic := .duty fun s c => c = some .republikaSrpska → s.permanentResidence = true ∧ s.livesIn = .republikaSrpska }

/-- A foreigner aged 35, settled in the District with permanent residence for five years, who meets every condition of state čl. 9. -/
def witness : Situation :=
  { route := .general, age := 35, permanentResidence := true, livesIn := .brcko, years := 5, marriageYears := 0
    formerCitizenshipEnded := true, expelled := false, convicted := false, criminalProceedings := false
    incomeSecured := true, taxesSettled := true, declarationSigned := true, guaranteeValid := true
    statelessOrRefugeeInRS := false, specialInterest := false, reacquisition := false }

/-- The same foreigner, married for six years to a citizen of RS and applying as a spouse. -/
def spouseWitness : Situation := { witness with route := .spouse, marriageYears := 6 }

theorem no_other_way {s : Situation} (h1 : s.statelessOrRefugeeInRS = false) (h2 : s.specialInterest = false)
    (h3 : s.reacquisition = false) : ∀ e ∈ otherWays, ¬ e.holds s := by
  intro e he h
  simp only [otherWays, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he | he <;> subst he <;> simp_all

theorem not_refused {s : Situation} (h : ¬ refusalGround.Holds s) : ∀ e ∈ state.exceptions, ¬ e.holds s := by
  intro e he h'
  simp only [state, List.mem_singleton] at he
  subst he
  exact h h'

/-- A foreigner has lived for five years with permanent residence in the Brčko District and meets all conditions of state čl. 9; the
authority finds the language sufficient, no threat and no ground of refusal. State čl. 30 st. 3 lets this person choose the
citizenship of Republika Srpska. RS čl. 11 st. 1 tač. b closes it: the residence is not on the territory of Republika Srpska. -/
theorem conflict (h : Determined [language, noThreat] witness) (hr : ¬ refusalGround.Holds witness) :
    GenuineConflict state rsGeneral := by
  have hl : language.Holds witness := h _ (by simp)
  have ht : noThreat.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨⟨⟨rfl, ?_⟩, not_refused hr⟩, ⟨rfl, no_other_way rfl rfl rfl⟩, some .republikaSrpska, Or.inl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨by decide, rfl, by decide, hl, rfl, rfl, rfl, rfl, ht, rfl, rfl, rfl, rfl⟩
  · intro hc
    exact absurd (hc rfl).2.1 (by decide)

/-- The spouse of a citizen of RS, settled in the District: RS čl. 12 st. 1 tač. v closes the same choice. -/
theorem conflict_spouse (ht : noThreat.Holds spouseWitness) (hr : ¬ refusalGround.Holds spouseWitness) :
    GenuineConflict state rsSpouse := by
  refine ⟨spouseWitness, ⟨⟨⟨rfl, ?_⟩, not_refused hr⟩, ⟨rfl, no_other_way rfl rfl rfl⟩, some .republikaSrpska, Or.inl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨by decide, rfl, rfl, ht⟩
  · intro hc
    exact absurd (hc rfl).2 (by decide)

/-- The reading not taken: the District, a condominium of the entities, counts as territory of Republika Srpska. -/
def rsGeneralCondominium : Norm Situation (Option Entity) :=
  { rsGeneral with deontic := .duty fun s c => c = some .republikaSrpska →
      s.permanentResidence = true ∧ (s.livesIn = .republikaSrpska ∨ s.livesIn = .brcko) ∧ 3 ≤ s.years }

/-- Control: on that reading the general route is open to a District resident and nothing collides. -/
theorem no_conflict_if_condominium : ¬ GenuineConflict state rsGeneralCondominium := by
  intro ⟨s, ⟨⟨⟨hb, hm⟩, _⟩, ⟨hg, _⟩, c, _, hn⟩, _⟩
  have hg' : s.route = .general := hg
  simp only [MeetsStateConditions, hg'] at hm
  exact hn fun _ => ⟨hm.2.1, Or.inr hb, hm.2.2.1⟩

end BihLaw.Findings.Bih3139CrossCheck
