import BihLaw.Defeasible

/-!
# BIH-2272, blind cross-check (MH-2686)

Second formalization, from the claim and the corpus text only.

The law of Kanton 10 on local self-government has the municipal council elect the mayor by two thirds of the elected councillors
(čl. 21 st. 2). The Constitution of the Federation has the voters elect the mayor in direct and secret elections on the whole territory of the municipality
(čl. VI.3 st. 3), and the federal law 19/08 has the voters entered in the register elect the mayor directly (čl. 4 st. 1).
-/

namespace BihLaw.Findings.Bih2272CrossCheck

/-- The unit of local self-government. The three norms speak of the municipality ('općina'); a city ('grad') has its own rule in the federal
Constitution (čl. VI.A st. 5 b: the city council elects the 'gradonačelnik'). -/
inductive LocalUnit where
  | opcina
  | grad
  deriving DecidableEq, Repr

/-- Why an office in the unit has to be filled. -/
inductive Occasion where
  /-- the mayor is elected after regular local elections -/
  | regular
  /-- the office fell vacant during the term: early elections (19/08 čl. 8), a new election by the council (canton čl. 21 st. 4) -/
  | vacancy
  /-- somebody carries out the duty until the new election (19/08 čl. 7 st. 2: the council picks that person); no mayor is elected -/
  | acting
  deriving DecidableEq, Repr

structure Situation where
  /-- the unit lies in Kanton 10 (Hercegbosanska županija), so in the Federation -/
  inKanton10 : Bool
  inFederation : Bool
  unit : LocalUnit
  occasion : Occasion
  deriving DecidableEq, Repr

/-- Whose vote gives the office. -/
inductive Elector where
  | council
  | voters
  deriving DecidableEq, Repr

/-- How the mayor is elected. -/
structure Election where
  elector : Elector
  /-- the voters vote themselves, without an intermediate body -/
  direct : Bool
  secret : Bool
  /-- held on the whole territory of the municipality -/
  wholeTerritory : Bool
  /-- two thirds of all elected councillors voted for the mayor -/
  twoThirdsOfCouncillors : Bool
  deriving DecidableEq, Repr

/-- A mayor of a municipality is being elected, regularly or after a vacancy. -/
def ElectsMayor (s : Situation) : Prop := s.unit = .opcina ∧ s.occasion ≠ .acting

/-- Canton, čl. 21 st. 2: 'Općinskog načelnika bira općinsko vijeće dvotrećinskom većinom glasova izabranih općinskih vijećnika, na način i po postupku
utvrđenom poslovnikom vijeća u skladu sa statutom općine.' St. 4 has the council elect the new mayor after a vacancy too. The law covers the municipalities 'na
području Hercegbosanske županije' (čl. 1). That the council and the mayor act 'u skladu sa Ustavom' (čl. 11) says how they carry out their
function; it is no clause by which čl. 21 gives way, so `yields` stays empty. The procedure of the rules is left out: whatever it is, the
council elects. In force since 4 April 1998; neither 13/00 nor 10/05 touched the article. The federal law 49/06 (čl. 58 st. 4) ended the
provisions of such cantonal laws contrary to itself, but none of its articles says who elects the mayor. -/
def councilElects : Norm Situation Election where
  source :=
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi"
      gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 21 st. 2" }
  enacted := 19980404
  scope s := s.inKanton10 = true ∧ ElectsMayor s
  deontic := .duty fun _ e => e.elector = .council ∧ e.twoThirdsOfCouncillors = true

/-- Constitution of the Federation, čl. VI.3 st. 3: 'Općinske vijećnike i općinskog načelnika biraju, demokratskim putem, birači na neposrednim i
tajnim izborima na cijelom području općine na način utvrđen zakonom.' The law only lays down the manner; it cannot change who elects. Čl. VI.5
st. 1 ('Općinsko vijeće stvara uvjete za izbor općinskog načelnika') gives the council no vote. The date of the amendment is not
given (`enacted` 0); nothing depends on it. -/
def votersElect : Norm Situation Election where
  source :=
    { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
      article := "čl. VI.3 st. 3" }
  scope s := s.inFederation = true ∧ ElectsMayor s
  deontic := .duty fun _ e => e.elector = .voters ∧ e.direct = true ∧ e.secret = true ∧ e.wholeTerritory = true

/-- Federal law 19/08, čl. 4 st. 1: 'Načelnik se bira direktnim izborom od birača upisanih u Centralni birački spisak u toj općini.' It covers the
'načelnika općina u Federaciji' (čl. 1), early elections too (čl. 8). -/
def votersElectByLaw : Norm Situation Election where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 19/08", article := "čl. 4 st. 1" }
  enacted := 20080417
  scope s := s.inFederation = true ∧ ElectsMayor s
  deontic := .duty fun _ e => e.elector = .voters ∧ e.direct = true

theorem unsettled : ¬ Settled councilElects votersElect ∧ ¬ Settled votersElect councilElects :=
  unsettled_of_order_ne (by simp [councilElects, votersElect]) (fun h => h) (fun h => h)

theorem unsettled_law : ¬ Settled councilElects votersElectByLaw ∧ ¬ Settled votersElectByLaw councilElects :=
  unsettled_of_order_ne (by simp [councilElects, votersElectByLaw]) (fun h => h) (fun h => h)

/-- Every election of a mayor of a municipality in Kanton 10 falls under both norms, and the council and the voters cannot both be the one who elects. -/
theorem collides_always (s : Situation) (hk : s.inKanton10 = true) (hf : s.inFederation = true) (hm : ElectsMayor s) :
    GenuineConflictAt councilElects votersElect s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hk, hm⟩, Norm.applies_of_no_exceptions rfl ⟨hf, hm⟩, ?_⟩, unsettled⟩
  intro e ⟨h1, h2⟩
  have h := h1.1.symm.trans h2.1
  cases h

/-- The mayor of a municipality in Kanton 10 is elected after regular local elections. -/
def witness : Situation := { inKanton10 := true, inFederation := true, unit := .opcina, occasion := .regular }

/-- **BIH-2272.** In `witness` the cantonal law has the council elect the mayor, by two thirds of the councillors; the Constitution of the
Federation has the voters do it, directly and in secret. The municipality lies in the canton (čl. 1) and in the Federation. The norms belong to different legal orders
and ranks and neither gives way by its words: the cantonal rule is unlawful, and no rule reconciles the two. -/
theorem conflict : GenuineConflict councilElects votersElect :=
  ⟨witness, collides_always witness rfl rfl (by simp [ElectsMayor, witness])⟩

/-- The same against the federal law 19/08. -/
theorem conflict_law : GenuineConflict councilElects votersElectByLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [councilElects, ElectsMayor, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [votersElectByLaw, ElectsMayor, witness]), ?_⟩, unsettled_law⟩
  intro e ⟨h1, h2⟩
  have h := h1.1.symm.trans h2.1
  cases h

/-- Control: where the council only picks who acts until the new election (19/08 čl. 7 st. 2), no mayor is elected and nothing collides. -/
theorem no_conflict_if_acting (s : Situation) (h : s.occasion = .acting) : ¬ GenuineConflictAt councilElects votersElect s :=
  fun hg => hg.1.1.1.2.2 h

/-- Control: nor in a city, whose council elects the 'gradonačelnik' by the federal Constitution itself. -/
theorem no_conflict_in_city (s : Situation) (h : s.unit = .grad) : ¬ GenuineConflictAt councilElects votersElect s := by
  intro hg
  have h' := h.symm.trans hg.1.1.1.2.1
  cases h'

end BihLaw.Findings.Bih2272CrossCheck
