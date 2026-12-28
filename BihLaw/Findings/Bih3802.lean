import BihLaw.Defects

/-!
# BIH-3802 (rejected): the rules on public events apply to other public gatherings whose aim is financial gain (RS Zakon o javnom okupljanju čl. 30 st. 6), although these are defined as gatherings without the aim of income (st. 1)

Formalized in MH-2658.

**The law** (Službeni glasnik Republike Srpske 118/08), čl. 30:
* st. 1: 'Drugi javni skupovi su okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda i ne prijavljuju se.'
* st. 2: 'Izuzetno od stava 1. ovog člana organizator je dužan da prijavi i druge javne skupove ako karakter ili očekivani broj učesnika javnog skupa nalaže preduzimanje vanrednih mjera obezbjeđenja …'
* st. 6: 'Odredba člana 29. ovog zakona primjenjuje se i na javne skupove iz stava 2. ovog člana ako im je cilj ostvarivanje finansijske koristi.' Čl. 29 applies čl. 13 to 22 to public events; čl. 23 st. 1 defines those by 'ostvarivanje prihoda u okviru registrovane djelatnosti'.

**The reading taken**: st. 1 and st. 6 use two words, and they mean two things. 'Ostvarivanje prihoda' is the word of čl. 23 for what a business takes in; 'finansijska korist' is wider and does not say whose: money collected for a third person at a gathering the
organiser earns nothing from is a financial benefit and no income aim. So a humanitarian gathering (st. 1 names them) that needs extraordinary security and collects gifts for a sick child meets every condition of st. 6 (`live`). The act defines neither word. That
the words differ within one article, and that st. 6 would otherwise say nothing, are the grounds; this is an inference.

**A second way**: 'izuzetno od stava 1' can also be read as leaving the whole of st. 1, its words on income too; then even a gathering for income is among those of st. 2 (`live_if_whole_exception`).

**The reading not taken**: every aim of a financial benefit is an aim of income and st. 2 keeps the definition of st. 1. Then the rule is dead (`dead_if_same_meaning`).
-/

namespace BihLaw.Findings.Bih3802

/-- An organised public gathering. -/
structure Gathering where
  /-- its purpose is one of the interests of st. 1 (religious, humanitarian, cultural, sporting …) -/
  listedInterest : Bool
  /-- its aim is income ('ostvarivanje prihoda') -/
  incomeAim : Bool
  /-- its aim is a financial benefit, for the organiser or for someone else ('ostvarivanje finansijske koristi') -/
  benefitAim : Bool
  /-- its character or the number expected calls for extraordinary security (st. 2); a fact for the case, which plays no part in the claim -/
  extraordinarySecurity : Bool
  deriving Repr

/-- St. 2 departs from st. 1 only on the report, or from its words on income too. -/
inductive Departure where
  | reportOnly
  | whole
  deriving Repr, DecidableEq

/-- St. 6 (quoted above). Conditions: a gathering of st. 2, that is one with a purpose of st. 1, without the aim of income (unless st. 2 departs from that too), which needs extraordinary security; its aim is a financial benefit.
Compliant: čl. 13 to 22 are applied to it. -/
def eventRules (d : Departure) : Norm Gathering Bool :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
        gazette := "Službeni glasnik Republike Srpske 118/08", article := "čl. 30 st. 6 with st. 1 and 2" }
    scope := fun s => s.listedInterest = true ∧ (d = .reportOnly → s.incomeAim = false) ∧ s.extraordinarySecurity = true ∧ s.benefitAim = true
    deontic := .duty fun _ c => c = true }

/-- A humanitarian gathering in a stadium, free of charge, at which gifts are collected for the treatment of a sick child; the organiser takes in nothing for itself. -/
def collection : Gathering := ⟨true, false, true, true⟩

/-- The rule has cases, also where st. 2 keeps the whole definition of st. 1. -/
theorem live : ¬ DeadRule (eventRules .reportOnly) :=
  not_deadRule_of_scope (s := collection) ⟨rfl, fun _ => rfl, rfl, rfl⟩

/-- If st. 2 departs from the words on income too, even a paid concert is a case. -/
theorem live_if_whole_exception : ¬ DeadRule (eventRules .whole) :=
  not_deadRule_of_scope (s := ⟨true, true, true, true⟩) ⟨rfl, fun h => Departure.noConfusion h, rfl, rfl⟩

/-- The control, the reading not taken: 'finansijska korist' means nothing but 'prihod'. -/
def sameMeaning : Norm Gathering Bool :=
  { eventRules .reportOnly with scope := fun s => (eventRules .reportOnly).scope s ∧ s.incomeAim = s.benefitAim }

theorem dead_if_same_meaning : DeadRule sameMeaning := by
  intro s ⟨⟨_, hi, _, hb⟩, he⟩
  exact Bool.noConfusion ((hi rfl).symm.trans (he.trans hb))

end BihLaw.Findings.Bih3802
