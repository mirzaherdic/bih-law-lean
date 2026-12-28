import BihLaw.Defeasible

/-!
# BIH-3803 (rejected): a gathering in Republika Srpska that expresses convictions and serves a religious or humanitarian interest: reported as a peaceful assembly (čl. 9 st. 1), or not reported as another public gathering (čl. 30 st. 1)

Zakon o javnom okupljanju, Službeni glasnik Republike Srpske 118/08 (the National Assembly's adopted text). Formalized in MH-2660, on the shape of its twin BIH-3323 (Tuzlanski kanton).

* čl. 1: 'Ovim zakonom uređuju se javna okupljanja građana radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa, način organizovanja mirnih okupljanja i javnih protesta, javne priredbe i drugi javni skupovi …'
* čl. 8 st. 1: 'Mirno okupljanje i javni protest je svako organizovano okupljanje građana koje se održava radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa.'
* čl. 9 st. 1: 'Organizator, odnosno njegov zastupnik, dužan je da podnese prijavu za održavanje mirnog okupljanja kada je to ovim zakonom određeno.' St. 2: five days before.
* čl. 11: 'Izuzetno od odredbi člana 9. ovog zakona, ne prijavljuju se: sastanci, tribine, okrugli stolovi ili okupljanja registrovanih političkih partija, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenim
  prostorijama.'
* čl. 23 st. 1: a public event is a gathering 'radi ostvarivanja prihoda u okviru registrovane djelatnosti'.
* čl. 30 st. 1: 'Drugi javni skupovi su okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda i ne prijavljuju se.'
* čl. 30 st. 2: 'Izuzetno od stava 1. … dužan je da prijavi i druge javne skupove ako karakter ili očekivani broj učesnika … nalaže preduzimanje vanrednih mjera obezbjeđenja …'
* čl. 31 st. 1 a): 'održi javni skup bez prijave, a prijavljivanje je obavezno (član 9. stav 1, član 25. stav 1. i član 30. stav 2)'.

**Reading taken: a peaceful assembly is no 'other public gathering'.** Čl. 1 lists the kinds, and 'drugi' points back to those named before it. Three things bear it out. (1) Each kind has its own chapter (II, III, IV 'Drugi javni skupovi') with
its own rule on reporting. (2) What is exempt from reporting a peaceful assembly stands in čl. 11, as an exception to čl. 9; it does not mention čl. 30. (3) Čl. 31 st. 1 a) names three duties, one for each kind. So a prayer walk that
professes a faith in public is a peaceful assembly and is reported; a pilgrimage meal or a folklore evening is another gathering and is not. This is an inference from the act's words, not a clause.

**Reading not taken:** čl. 30 st. 1 as a full definition, by purpose alone. Then the walk is both and the two rules collide (`conflict_if_purpose_alone`), and 'drugi' has no meaning. Even then nothing collides if 'kada je to ovim zakonom određeno'
in čl. 9 st. 1 makes room for every exemption of the act, čl. 30 st. 1 too (`no_conflict_if_clause_reaches_30`).
-/

namespace BihLaw.Findings.Bih3803

open BihLaw

/-- An organised gathering of citizens in a suitable place in Republika Srpska (čl. 2). -/
structure Gathering where
  /-- It is held for the public expression of political, social or other convictions and interests (čl. 8 st. 1). -/
  expressesConvictions : Bool
  /-- Its purpose is a state, religious, humanitarian, cultural, sports or other interest (čl. 30 st. 1). -/
  servesInterest : Bool
  /-- It aims at income (čl. 23 st. 1, 30 st. 1). -/
  forIncome : Bool
  /-- A meeting of a registered party, organisation or association in a closed room (čl. 11). -/
  exempt11 : Bool
  /-- Its character or size calls for extraordinary security measures (čl. 30 st. 2). -/
  needsSecurity : Bool
  deriving DecidableEq, Repr

/-- What the organiser does. -/
structure Conduct where
  held : Bool
  reported : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službeni glasnik Republike Srpske 118/08", article }

/-- čl. 8 st. 1 (quoted above). -/
def isPeacefulAssembly (g : Gathering) : Prop := g.expressesConvictions = true

/-- čl. 11 (quoted above). -/
def exemption11 : Exception Gathering := { source := src "čl. 11", holds := fun g => g.exempt11 = true }

/-- čl. 30 st. 2 (quoted above). -/
def security30 : Exception Gathering := { source := src "čl. 30 st. 2", holds := fun g => g.needsSecurity = true }

/-- čl. 9 st. 1 (quoted above). Condition: a peaceful assembly; exception: čl. 11. Compliant: it is not held without a report. Published 16. 12. 2008, in force on the eighth day (čl. 37). -/
def reportAssembly : Norm Gathering Conduct :=
  { source := src "čl. 9 st. 1"
    enacted := 20081224
    scope := isPeacefulAssembly
    exceptions := [exemption11]
    deontic := .duty fun _ c => c.held = true → c.reported = true }

/-- The words of čl. 30 st. 1 on the purpose alone. -/
def byPurpose (g : Gathering) : Prop := g.servesInterest = true ∧ g.forIncome = false

/-- čl. 30 st. 1 with čl. 1 (quoted above). Conditions: a purpose of čl. 30 st. 1, no income, and no peaceful assembly ('drugi'); a public event is left out by the condition on income. Exception: čl. 30 st. 2. Allowed: holding it without
a report. -/
def otherUnreported : Norm Gathering Conduct :=
  { source := src "čl. 30 st. 1"
    enacted := 20081224
    scope := fun g => byPurpose g ∧ ¬ isPeacefulAssembly g
    exceptions := [security30]
    deontic := .permission fun _ c => c.held = true ∧ c.reported = false }

/-- No gathering falls under both rules, so nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict reportAssembly otherUnreported :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1

/-- Neither rule is left without a case: the prayer walk is reported, a folklore evening without income is not. -/
theorem both_rules_have_cases : (∃ g, reportAssembly.applies g) ∧ ∃ g, otherUnreported.applies g := by
  refine ⟨⟨⟨true, true, false, false, false⟩, rfl, ?_⟩, ⟨⟨false, true, false, false, false⟩, ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩, ?_⟩⟩
  all_goals
    intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h

/-- The reading not taken: čl. 30 st. 1 is a full definition by purpose. -/
def purposeAlone : Norm Gathering Conduct := { otherUnreported with scope := byPurpose }

/-- A small association of believers walks through the town to profess its faith; no income, no need of extraordinary security. -/
def prayerWalk : Gathering := ⟨true, true, false, false, false⟩

/-- On the reading not taken the prayer walk is both, and the conditions cross, so nothing settles the pair. -/
theorem conflict_if_purpose_alone : GenuineConflict reportAssembly purposeAlone := by
  refine ⟨prayerWalk, ⟨⟨rfl, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩, ?_⟩
  · intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h
  · intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, false, false, false⟩) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨false, true, false, false, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 9 st. 1 with its last words read as making room for čl. 30 st. 1 as well. -/
def reportWhereRequired : Norm Gathering Conduct :=
  { reportAssembly with exceptions := [exemption11, { source := src "čl. 30 st. 1", holds := fun g => byPurpose g ∧ g.needsSecurity = false }] }

/-- Then nothing collides even if čl. 30 st. 1 defines by purpose alone. -/
theorem no_conflict_if_clause_reaches_30 : ¬ GenuineConflict reportWhereRequired purposeAlone := by
  intro ⟨g, ⟨ha, hb, _⟩, _⟩
  refine ha.2 _ (.tail _ (.head _)) ⟨hb.1, ?_⟩
  cases h : g.needsSecurity with
  | false => rfl
  | true => exact absurd h (hb.2 _ (.head _))

end BihLaw.Findings.Bih3803
