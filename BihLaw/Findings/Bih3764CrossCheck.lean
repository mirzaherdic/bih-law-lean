import BihLaw.Defeasible

/-!
# BIH-3764, cross-check (MH-2564)

The mandate of a President of Republika Srpska sentenced by a final judgment to six months or more in prison. Written from
the claim and the articles, before the first module was opened.
-/

namespace BihLaw.Findings.Bih3764CrossCheck

def ustavRs (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

def izborniZakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- One President of the Republic, elected directly. Days are counted from the day the mandate began. -/
structure Situation where
  /-- The last day of the four years the President was elected for. -/
  termEnd : Nat
  resigned : Bool
  recalled : Bool
  died : Bool
  /-- War or an immediate danger of war (čl. 85 of the Constitution). -/
  war : Bool
  /-- A judgment sentencing the President to prison has become final. -/
  finalJudgment : Bool
  judgmentDay : Nat
  prisonMonths : Nat
  /-- Another ground of čl. 1.10 st. 1 arose before the judgment became final. -/
  otherGroundEarlier : Bool

/-- Čl. 87 st. 1: 'Predsjedniku Republike prestaje mandat prije isteka vremena na koje je biran u slučaju ostavke ili opoziva.' Čl. 83 st. 2:
the President is elected 'na vrijeme od četiri godine'. Read together: without resignation or recall the mandate ends with the four years.
The article has no word 'samo', so that its two cases are all of them is an inference (`no_collision_if_examples` is the other reading). For it:
čl. 89 st. 1 leaves to a law only the 'postupak predlaganja, izbora i opoziva' of the President, while čl. 71 st. 4 leaves to a law also the
'prestanak mandata' of deputies. Death is kept out of the scope: no mandate outlasts its holder. The conduct is the day treated as the
last of the mandate. Čl. 85 st. 1 extends the mandate in war: an exception. -/
def constitution : Norm Situation Nat where
  source := ustavRs "čl. 87 st. 1, čl. 83 st. 2"
  scope s := s.resigned = false ∧ s.recalled = false ∧ s.died = false
  exceptions := [{ source := ustavRs "čl. 85 st. 1", holds := fun s => s.war = true }]
  deontic := .duty fun s c => c = s.termEnd

/-- Čl. 1.10 st. 1 tač. 4: 'Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran: … danom
pravosnažnosti sudske presude kojom je osuđen na kaznu zatvora u trajanju od šest mjeseci ili duže'; st. 2: the mandate ends 'danom nastupanja
nekog od razloga', and the Central Election Commission decides so. 'Na svim nivoima' takes in the President of an entity, elected directly under
čl. 12.1 of the same law and named among the executive offices in čl. 1.1a tač. 2. The end is 'prije isteka vremena', so the judgment falls within
the term, and no other ground has ended the mandate before. -/
def electionLaw : Norm Situation Nat where
  source := izborniZakon "čl. 1.10 st. 1 tač. 4, st. 2"
  scope s := s.finalJudgment = true ∧ 6 ≤ s.prisonMonths ∧ s.judgmentDay < s.termEnd ∧ s.otherGroundEarlier = false
  deontic := .duty fun s c => c = s.judgmentDay

/-- A President in the third year of the mandate, who has neither resigned nor been recalled, in peace: a judgment of one year in prison
becomes final. -/
def witness : Situation :=
  { termEnd := 1461, resigned := false, recalled := false, died := false, war := false,
    finalJudgment := true, judgmentDay := 940, prisonMonths := 12, otherGroundEarlier := false }

theorem unsettled : ¬ Settled constitution electionLaw ∧ ¬ Settled electionLaw constitution :=
  unsettled_of_order_ne (by simp [constitution, electionLaw, ustavRs, izborniZakon]) (fun h => h) (fun h => h)

/-- The witness: the election law ends the mandate on day 940, the Constitution of the entity lets it run to day 1461. No day is both. -/
theorem conflict : GenuineConflict constitution electionLaw := by
  refine ⟨witness, ⟨⟨by simp [constitution, witness], by simp [constitution, witness]⟩,
    Norm.applies_of_no_exceptions rfl (by simp [electionLaw, witness]), ?_⟩, unsettled⟩
  intro c h
  have h1 : c = 1461 := h.1
  have h2 : c = 940 := h.2
  omega

/-- Čl. 87 st. 1 read as naming two cases without closing the list: a ground another law gives ends the mandate too. -/
def constitutionExamples : Norm Situation Nat :=
  { constitution with exceptions := constitution.exceptions ++
      [{ source := izborniZakon "čl. 1.10 st. 1 tač. 4", holds := electionLaw.scope }] }

/-- Control: if the two cases of čl. 87 were only examples, nothing would collide. -/
theorem no_collision_if_examples : ¬ GenuineConflict constitutionExamples electionLaw := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated
    (Or.inl ⟨_, List.mem_append_right _ (List.mem_singleton.2 rfl), h.1.2.1.1⟩) h

/-- Čl. III st. 3 tač. b of the Constitution of BiH has the entities comply with the 'odluka institucija Bosne i Hercegovine'. Read as putting the
state's election law above the entity's Constitution. -/
def electionLawAbove : Norm Situation Nat :=
  { electionLaw with outranks := fun src => src.jurisdiction = .rs }

/-- Control: that priority says which norm to apply and does not reconcile the texts. -/
theorem conflict_if_state_law_above : GenuineConflict constitution electionLawAbove := by
  obtain ⟨s, h, _⟩ := conflict
  exact ⟨s, h, unsettled_of_order_ne (by simp [constitution, electionLawAbove, electionLaw, ustavRs, izborniZakon])
    (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3764CrossCheck
