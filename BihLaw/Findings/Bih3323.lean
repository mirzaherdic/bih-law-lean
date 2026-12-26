import BihLaw.Defeasible

/-!
# BIH-3323 (rejected): a gathering in Tuzlanski kanton that expresses convictions and serves a religious or economic interest: reported as a peaceful assembly (čl. 10 st. 1), or not reported as another form of gathering (čl. 35 st. 2)

Zakon o javnom okupljanju, Službene novine Tuzlanskog kantona 1/12, 11/15 (the amendment applied in `corpus/`). Formalized in MH-2379.

* čl. 2: 'Pod javnim okupljanjem građana … podrazumijevaju se mirna okupljanja i javni protesti, javne priredbe i drugi oblici okupljanja građana …'
* čl. 8 st. 1: 'Pod mirnim okupljanjem i javnim protestom … podrazumijeva se svako organizirano okupljanje građana, koje se održava radi javnog nenasilnog
  izražavanja političkih, socijalnih i drugih uvjerenja i interesa.'
* čl. 10 st. 1: 'Organizator ili njegov zastupnik dužan je prijaviti održavanje mirnog okupljanja, sukladno ovom zakonu.'
* čl. 12, headed 'Izuzeci od obveze prijavljivanja mirnog okupljanja': st. 1 meetings in a closed space, st. 2 parties and candidates (under the Izborni
  zakon), st. 3 protests of individuals.
* čl. 29 st. 1: public events are gatherings 'organizirana radi ostvarivanja prihoda u okviru registrirane djelatnosti'.
* čl. 35 st. 1: 'Pod drugim oblicima okupljanja podrazumijevaju se okupljanja kojima je svrha ostvarivanje privrednih, vjerskih, kulturnih, humanitarnih,
  športskih, zabavnih i drugih interesa, koji nemaju za cilj ostvarivanje prihoda.' St. 2: 'Drugi oblici okupljanja iz stavka (1) ovog članka ne prijavljuju se.'
* čl. 36 st. 1: other forms are reported 'Izuzetno', where their character or size calls for more security measures.

**Reading taken: a peaceful assembly is no 'other form'.** Čl. 2 lists the kinds, and 'drugi' points back to those named before it: other than peaceful assemblies
and public events. Three things bear it out. (1) Each kind has its own chapter (II, III, IV) with its own rule on reporting: seven days (čl. 10 st. 4), seven
days (čl. 31 st. 2), five days and only in the cases of čl. 36. (2) The exemptions from reporting a peaceful assembly stand in čl. 12, under that heading, and
do not mention čl. 35. (3) Čl. 38 st. 1 a) names čl. 10, 31 and 36 as three duties. So the prayer walk that professes a faith in public is a peaceful assembly
and is reported; a pilgrimage meal or a folklore evening is another form and is not. This is an inference from the act's words, not a clause.

**Reading not taken:** čl. 35 st. 1 as a full definition, by purpose alone. Then the walk is both and the two rules collide (`conflict_if_purpose_alone`). It leaves
'drugi' without meaning.
-/

namespace BihLaw.Findings.Bih3323

open BihLaw

/-- An organised gathering of citizens in Tuzlanski kanton. -/
structure Gathering where
  /-- It is held for the public, non-violent expression of political, social or other convictions and interests (čl. 8 st. 1). -/
  expressesConvictions : Bool
  /-- Its purpose is an economic, religious, cultural, humanitarian, sports, entertainment or other interest (čl. 35 st. 1). -/
  servesInterest : Bool
  /-- It is held to earn income (čl. 29 st. 1, 35 st. 1). -/
  forIncome : Bool
  /-- One of the cases of čl. 12 st. 1 to 3. -/
  exempt12 : Bool
  /-- Its character or size calls for more security measures (čl. 36 st. 1). -/
  needsSecurity : Bool
  deriving DecidableEq, Repr

/-- What the organiser does. -/
structure Conduct where
  held : Bool
  reported : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

/-- čl. 8 st. 1 (quoted above). -/
def isPeacefulAssembly (g : Gathering) : Prop := g.expressesConvictions = true

/-- čl. 12 st. 1 to 3 (quoted above). -/
def exemptions12 : Exception Gathering := { source := src "čl. 12 st. 1 do 3", holds := fun g => g.exempt12 = true }

/-- čl. 36 st. 1 (quoted above). -/
def security36 : Exception Gathering := { source := src "čl. 36 st. 1", holds := fun g => g.needsSecurity = true }

/-- čl. 10 st. 1 (quoted above). Condition: a peaceful assembly; exceptions: čl. 12. Compliant: it is not held without a report. In force 25. 2. 2012 (čl. 45). -/
def reportAssembly : Norm Gathering Conduct :=
  { source := src "čl. 10 st. 1"
    enacted := 20120225
    scope := isPeacefulAssembly
    exceptions := [exemptions12]
    deontic := .duty fun _ c => c.held = true → c.reported = true }

/-- The words of čl. 35 st. 1 on the purpose alone. -/
def byPurpose (g : Gathering) : Prop := g.servesInterest = true ∧ g.forIncome = false

/-- čl. 35 st. 2 with st. 1 and čl. 2 (quoted above). Conditions: a purpose of čl. 35 st. 1, no income, and no peaceful assembly ('drugi oblici'); a public event is
left out by the condition on income. Exception: čl. 36 st. 1. Allowed: holding it without a report. -/
def otherFormsUnreported : Norm Gathering Conduct :=
  { source := src "čl. 35 st. 2"
    enacted := 20120225
    scope := fun g => byPurpose g ∧ ¬ isPeacefulAssembly g
    exceptions := [security36]
    deontic := .permission fun _ c => c.held = true ∧ c.reported = false }

/-- No gathering falls under both rules, so nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict reportAssembly otherFormsUnreported :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1

/-- Neither rule is left without a case: the prayer walk is reported, a folklore evening without income is not. -/
theorem both_rules_have_cases : (∃ g, reportAssembly.applies g) ∧ ∃ g, otherFormsUnreported.applies g := by
  refine ⟨⟨⟨true, true, false, false, false⟩, rfl, ?_⟩, ⟨⟨false, true, false, false, false⟩, ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩, ?_⟩⟩
  all_goals
    intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h

/-- The reading not taken: čl. 35 st. 1 is a full definition by purpose. -/
def purposeAlone : Norm Gathering Conduct := { otherFormsUnreported with scope := byPurpose }

/-- A small association of believers walks through the town to profess its faith; no income, no need of more security. -/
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

end BihLaw.Findings.Bih3323
