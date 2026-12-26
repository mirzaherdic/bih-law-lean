import BihLaw.Defeasible

/-!
# BIH-2330, blind cross-check (MH-2157)

Independent second formalization, from the claim and the corpus text only. Read whole: Zakon o državljanstvu Federacije BiH (34/16) and Zakon o
državljanstvu BiH (consolidated text, 22/16); also Brčko law 32/09 čl. 7, Statute of the District čl. 11 and 12, rulebook 85/16 čl. 39, 64 and 65,
Constitution of BiH Amandman I.

Two points the text leaves to the reader are parameters: when the person of čl. 30 st. 3 chooses, and whether the District counts as 'teritorija
Federacije'. The conflict is proved on the reading taken, and its absence on each of the others.
-/

namespace BihLaw.Findings.Bih2330CrossCheck

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 34/16"
    article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- Where the person has permanent residence when they apply. -/
inductive Place where
  | federation | republikaSrpska | brcko
  deriving DecidableEq

/-- The provision the foreigner applies under: the state law has the same two (čl. 9, čl. 10). -/
inductive Route where
  /-- FBiH čl. 8, state čl. 9 -/
  | general
  /-- a spouse: FBiH čl. 9, state čl. 10 -/
  | spouse
  deriving DecidableEq

structure Situation where
  route : Route
  /-- 'stranac': not yet a citizen of BiH -/
  foreigner : Bool
  /-- the person's residence -/
  residence : Place
  /-- 'odobren stalni boravak na teritoriji Bosne i Hercegovine', in full years before the application -/
  permanentYears : Nat
  /-- the spouse is a citizen of the Federation (FBiH čl. 9), so also of BiH (state čl. 10; čl. 2 st. 1) -/
  spouseFederationCitizen : Bool
  /-- 'da je brak trajao najmanje pet godina prije podnošenja zahtjeva i da još traje' -/
  marriageYears : Nat
  /-- all other conditions, the same in both laws: for čl. 8 / čl. 9 tač. a and c to l; for čl. 9 / čl. 10 tač. b and d -/
  otherConditionsMet : Bool
  /-- a ground of refusal of FBiH čl. 8 st. 2 / state čl. 9 st. 2 (security, public order, interests) -/
  refusalGround : Bool

/-- The entity citizenship the person gets with that of BiH. -/
inductive Outcome where
  | federation | republikaSrpska
  deriving DecidableEq

/-- When the person of state čl. 30 st. 3 ('koja stiču državljanstvo BiH naturalizacijom') chooses. -/
inductive ChoiceTime where
  /-- in the naturalisation itself: 'stiču' is present tense; a citizen without an entity citizenship already has the choice by st. 2 -/
  | withNaturalisation
  /-- only once a citizen of BiH, as Brčko law čl. 7 ('stekne') can be read; FBiH čl. 28 st. 1 then lets them choose the Federation -/
  | afterwards
  deriving DecidableEq

/-- Whether 'teritorija Federacije' takes in the District. -/
inductive Territory where
  /-- no: the law itself sets the two apart (čl. 28 st. 5 'prebivalište u Federaciji' against 'u Brčko Distriktu BiH'; čl. 34 st. 1) -/
  | withoutDistrict
  /-- yes: 'čija je teritorija u zajedničkoj svojini (kondominiju) entiteta' (Constitution of BiH, Amandman I) -/
  | withDistrict
  deriving DecidableEq

def inFederation : Territory → Place → Prop
  | _, .federation => True
  | .withDistrict, .brcko => True
  | _, _ => False

/-- The conditions of the state law for naturalisation: čl. 9 st. 1 (tač. b: 'odobren stalni boravak na teritoriji Bosne i Hercegovine najmanje
tri godine prije podnošenja zahtjeva') and st. 2, or for a spouse čl. 10 (tač. a: five years of marriage; tač. c: 'odobren stalni boravak na
teritoriji Bosne i Hercegovine'). Neither asks in which part of BiH. -/
def meetsStateConditions (s : Situation) : Prop :=
  s.otherConditionsMet = true ∧ s.refusalGround = false ∧
    match s.route with
    | .general => 3 ≤ s.permanentYears
    | .spouse => 1 ≤ s.permanentYears ∧ s.spouseFederationCitizen = true ∧ 5 ≤ s.marriageYears

/-- FBiH čl. 8 st. 1: 'Stranac … može steći državljanstvo Federacije naturalizacijom ako ispunjava sljedeće uvjete: … b) da ima odobren stalni
boravak na teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva, s tim da u momentu podnošenja zahtjeva ima stalni boravak
na teritoriji Federacije'; čl. 9 tač. c has the same last clause for a spouse. The law has no other way in for a foreigner of either kind, so the
Federation's citizenship may be given in the naturalisation only where the clause is met. Governs foreigners alone: citizens of BiH choose or
change by čl. 27 and 28. -/
def residenceClause (t : Territory) (r : Route) : Norm Situation Outcome where
  source := fbihLaw (match r with | .general => "čl. 8 st. 1 tač. b" | .spouse => "čl. 9 tač. c")
  scope s := s.foreigner = true ∧ s.route = r
  deontic := .duty fun s c => c = .federation → inFederation t s.residence ∧ meetsStateConditions s

/-- State čl. 30 st. 3: 'Lica sa prebivalištem u Brčko Distriktu Bosne i Hercegovine koja stiču državljanstvo BiH naturalizacijom, biraju svoje
entitetsko državljanstvo.' Either entity, without a condition. A foreigner too can have 'prebivalište' in the District (Statute čl. 11: 'lice koje
zakonito boravi u Bosni i Hercegovini, koje ima prebivalište na teritoriji Distrikta'). -/
def choice (w : ChoiceTime) : Norm Situation Outcome where
  source := stateLaw "čl. 30 st. 3"
  scope s := s.residence = .brcko ∧
    match w with
    | .withNaturalisation => s.foreigner = true ∧ meetsStateConditions s
    | .afterwards => s.foreigner = false
  deontic := .permission fun _ _ => True

/-- A foreigner with permanent residence in the District for five years, married for six to a citizen of the Federation, who meets every condition
of the state law and chooses the citizenship of the Federation. The route is left open. -/
def witness (r : Route) : Situation :=
  { route := r, foreigner := true, residence := .brcko, permanentYears := 5, spouseFederationCitizen := true, marriageYears := 6
    otherConditionsMet := true, refusalGround := false }

/-- State and entity laws are two legal orders and neither text gives way (state čl. 1 st. 2 even binds the entity laws to the state law). -/
theorem unsettled (t : Territory) (r : Route) (w : ChoiceTime) :
    ¬ Settled (choice w) (residenceClause t r) ∧ ¬ Settled (residenceClause t r) (choice w) :=
  unsettled_of_order_ne (by simp [choice, residenceClause, stateLaw, fbihLaw]) (fun h => h) (fun h => h)

theorem conflict_on_route (r : Route) :
    GenuineConflict (choice .withNaturalisation) (residenceClause .withoutDistrict r) := by
  refine ⟨witness r, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .federation, trivial, ?_⟩, unsettled _ _ _⟩
  · cases r <;> simp [choice, witness, meetsStateConditions]
  · simp [choice]
  · simp [residenceClause, witness]
  · simp [residenceClause]
  · simp [witness, inFederation]

/-- The foreigner of `witness` lives in the District and is being naturalised (state čl. 30 st. 3), and applies as a foreigner under FBiH čl. 8.
The state law lets them take the citizenship of the Federation; FBiH čl. 8 st. 1 tač. b refuses it, as they do not live in the Federation. -/
theorem conflict : GenuineConflict (choice .withNaturalisation) (residenceClause .withoutDistrict .general) := conflict_on_route .general

/-- The same for a spouse, FBiH čl. 9 tač. c. -/
theorem conflict_spouse : GenuineConflict (choice .withNaturalisation) (residenceClause .withoutDistrict .spouse) := conflict_on_route .spouse

/-- If the choice comes only after naturalisation, the two norms never govern one person at one time. -/
theorem no_conflict_if_afterwards (t : Territory) (r : Route) : ¬ GenuineConflict (choice .afterwards) (residenceClause t r) := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.foreigner = false := ha.1.2
  have h2 : s.foreigner = true := hb.1.1
  simp [h1] at h2

/-- If the District counts as territory of the Federation, the clause is met wherever the state law allows the choice. -/
theorem no_conflict_if_condominium (r : Route) : ¬ GenuineConflict (choice .withNaturalisation) (residenceClause .withDistrict r) := by
  intro ⟨s, ⟨ha, _, c, _, hn⟩, _⟩
  have hr : s.residence = .brcko := ha.1.1
  have hm : meetsStateConditions s := ha.1.2.2
  exact hn fun _ => ⟨by simp [hr, inFederation], hm⟩

end BihLaw.Findings.Bih2330CrossCheck
