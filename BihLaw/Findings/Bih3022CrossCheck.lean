import BihLaw.Defeasible

/-!
# BIH-3022, cross-check (MH-2384)

Written from the claim and the articles' text, before the first formalization was opened.

Changed after the comparison: the evidence of an offence was a plain field of the case and is now the open term
`evidence`, as in the first module; and `no_conflict_if_circumstance` was added, for a provision this module had not
encoded, ZKP čl. 231 st. 3 ('druge okolnosti koje isključuju krivično gonjenje').
-/

namespace BihLaw.Findings.Bih3022CrossCheck

/-- Offices the provisions name. -/
inductive Office where
  | ministerOfSbk
  | primeMinisterOfSbk
  | memberOfOtherCantonalGovernment
  | memberOfCantonalAssembly
  | none
  deriving Repr, DecidableEq

/-- A prosecutor in the Federation has a case against a person. -/
structure Case where
  office : Office
  /-- The act was done in the exercise of the office ('u vršenju svoje funkcije'; Zakon o imunitetu čl. 4 st. 2:
  'postupke koji proističu iz dužnosti'). -/
  actInOffice : Bool
  /-- A law of the Federation excludes or conditions the prosecution of this case: amnesty, pardon, limitation, a final
  judgment, a witness given immunity, a missing approval (Zakon o krivičnom postupku čl. 98, 223, 239). -/
  otherwiseByFederalLaw : Bool
  deriving Repr

/-- Whether there is evidence of an offence is for the prosecutor to judge. -/
def evidence : OpenTerm Case where
  term := "postoje dokazi da je učinjeno krivično djelo"
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 18" }
  decidedBy := "the prosecutor, then the court that confirms or rejects the indictment"
  why := "whether the facts and evidence gathered show an offence is weighed in each case"

/-- What the prosecutor does. -/
inductive Conduct where
  | prosecute
  | doNotProsecute
  deriving Repr, DecidableEq

/-- Canton čl. 57: 'Predsjednik Kantona i zamjenik predsjednika Kantona, predsjednik i zamjenik predsjednika Vlade i
ministri ne mogu biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju
svoje funkcije.' No exception, no approval that could lift it. (The offices of president and deputies no longer exist:
čl. 42 to 48 were deleted, čl. 49, 50; premier and ministers remain.) -/
def noProsecution : Norm Case Conduct where
  source :=
    { jurisdiction := .canton "Srednjobosanski"
      rank := .constitution
      act := "Ustav Srednjobosanskog kantona"
      gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
      article := "čl. 57" }
  scope := fun s => (s.office = .ministerOfSbk ∨ s.office = .primeMinisterOfSbk) ∧ s.actInOffice = true
  deontic := .duty fun _ c => c = .doNotProsecute

/-- Zakon o imunitetu čl. 3 st. 1: members of parliament and of cantonal assemblies 'neće biti krivično ili građanski
odgovorni' for acts within their duties. St. 2 gives 'članovi kantonalnih vlada' the civil half only. So the
exception from prosecution reaches the assemblies and not a minister. -/
def assemblyImmunity : Exception Case where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o imunitetu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 19/03"
      article := "čl. 3 st. 1" }
  holds := fun s => s.office = .memberOfCantonalAssembly ∧ s.actInOffice = true

/-- Zakon o krivičnom postupku čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno
krivično djelo, osim ako zakonom nije drugačije propisano.' -/
def otherLaw : Exception Case where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 18" }
  holds := fun s => s.otherwiseByFederalLaw = true

/-- The duty to prosecute with the clause 'osim ako zakonom nije drugačije propisano' read as giving way to the
sources `clause` describes. -/
def mustProsecuteYielding (clause : Source → Prop) : Norm Case Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 18" }
  enacted := 20030801
  scope := fun s => evidence.Holds s
  exceptions := [assemblyImmunity, otherLaw]
  yields := clause
  deontic := .duty fun _ c => c = .prosecute

/-- čl. 18 as it stands. 'Zakonom' is a law of the Federation, not a canton's constitution. For the persons of čl. 3 of
the Zakon o imunitetu, members of cantonal governments among them, čl. 5 closes the question: 'Osim ako nije drugačije
predviđeno ovim zakonom, krivični … postupak protiv osoba navedenih u članu 3. ovog zakona vodi se prema važećem Zakonu
o krivičnom … postupku', so only that law may provide otherwise; and čl. 8 lifts 'prethodne proceduralne zabrane
krivičnog gonjenja' against those who had immunity before. -/
def mustProsecute : Norm Case Conduct :=
  mustProsecuteYielding fun src => src.jurisdiction = .fbih ∧ src.rank = .law

/-- A minister of Srednjobosanski kanton, an act done in office; no bar in a law of the Federation. -/
def witness : Case :=
  { office := .ministerOfSbk, actInOffice := true, otherwiseByFederalLaw := false }

theorem collide (h : Determined [evidence] witness) (clause : Source → Prop) :
    Collide noProsecution (mustProsecuteYielding clause) witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ⟨h _ (List.mem_singleton.2 rfl), ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    cases he with
    | head => intro h; cases h.1
    | tail _ h =>
      cases h with
      | head => intro h; cases h
      | tail _ h => cases h
  · intro c h
    have h1 : c = .doNotProsecute := h.1
    have h2 : c = .prosecute := h.2
    rw [h1] at h2
    cases h2

/-- **The conflict.** There is evidence that a minister of Srednjobosanski kanton committed an offence in office (say,
abuse of office in awarding a contract), and no law of the Federation bars prosecution. Čl. 57 of the canton's
Constitution forbids prosecuting; čl. 18 of the criminal procedure law orders it, and čl. 3 st. 2 with čl. 5 of the
immunity law leave the minister only civil immunity. The prosecutor cannot do both. The canton's Constitution is not a
law of the Federation, so the clause of čl. 18 does not give way to it, and no rule settles norms of two legal
orders. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict noProsecution mustProsecute :=
  ⟨witness, collide h _, unsettled_of_order_ne (by decide) (fun h => h) (fun h => by cases h.1)⟩

/-- Control, the reading not taken: were a canton's constitution a 'law' in the sense of čl. 18, the duty to prosecute
would give way to čl. 57 and nothing would be left of the conflict. Čl. 5 of the immunity law excludes that reading. -/
theorem settled_if_constitution_were_law :
    Settled noProsecution (mustProsecuteYielding fun _ => True) := by
  refine ⟨⟨.express, rfl, Or.inl trivial⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by unfold SameOrder; decide)
  | posterior => exact absurd h.1 (by unfold SameOrder; decide)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · cases h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- ZKP čl. 231 st. 3: no investigation 'ako postoje druge okolnosti koje isključuju krivično gonjenje', on the reading
that čl. 57 of the canton's Constitution is such a circumstance. -/
def shieldAsCircumstance : Exception Case where
  source := { otherLaw.source with article := "čl. 231 st. 3" }
  holds := noProsecution.scope

/-- Control, the reading that stays open: if čl. 57 is a circumstance that excludes prosecution under čl. 231 st. 3, the
federal law stops wherever čl. 57 forbids, and nothing collides in any case. -/
theorem no_conflict_if_circumstance :
    ¬ GenuineConflict noProsecution
      { mustProsecute with exceptions := [assemblyImmunity, otherLaw, shieldAsCircumstance] } := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.2 shieldAsCircumstance (by simp) ha.1

end BihLaw.Findings.Bih3022CrossCheck
