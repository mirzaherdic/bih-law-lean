import BihLaw.Defects

/-!
# BIH-2145: the substitute for 'vijeće predviđeno u članu 25. stav 5.', a paragraph that provides for no panel

FBiH Zakon o krivičnom postupku, čl. 450 st. 1: 'Ako se kod suda koji sudi samo u prvom stepenu zbog nedovoljnog broja sudija ne može obrazovati vijeće predviđeno u
članu 25. stav 5. ovog zakona, poslove iz nadležnosti tog vijeća obavljat će vijeće neposredno višeg suda, ako odredbama st. 2. i 3. ovog člana nije drugačije
određeno.'

čl. 25 has kept its six paragraphs since 35/03; 9/09 čl. 8 changed one word in st. 2. St. 5: 'Sudija za prethodni postupak, sudija za prethodno saslušanje,
predsjednik suda i predsjednik vijeća odlučuju u slučajevima predviđenim ovim zakonom.' In 35/03 čl. 450 st. 1 cited st. 6, the panel of three judges outside the
trial. 9/09 čl. 141 changed the number itself ('U članu 450. u stavu (1) broj "6" zamjenjuje se brojem "5".'). No paragraph was moved, so this is an amendment
that broke a good reference, not a reference left behind by a renumbering.

**The reading.** A panel is 'predviđeno' in a paragraph that sets it up: says that a panel decides, and of whom it consists. St. 1, 3, 4 and 6 do. St. 5 lists four
single office holders. It names the 'predsjednik vijeća', who presides over a panel set up elsewhere and decides there alone. If that mention were enough
(`Mentions`), the rule would live for the trial panel of st. 1 (`mention_live`) and would take whole trials to the higher court, while čl. 450 st. 2 still has
detention at the trial decided by 'vijeće' of the short-staffed court. Read with 'stav 6.', the rule lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih2145

open BihLaw

/-- The paragraphs of čl. 25. -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6
  deriving DecidableEq, Repr

/-- The panels čl. 25 sets up. -/
inductive Panel where
  /-- st. 1: 'vijeće krivičnog odjeljenja suda sastavljeno od trojice sudija', the trial in first instance -/
  | trial
  /-- st. 3: 'vijeće apelacionog odjeljenja suda sastavljeno od trojice sudija' -/
  | appeal
  /-- st. 4: 'vijeće krivičnog odjeljenja sastavljeno od trojice sudija', the request for reopening -/
  | reopening
  /-- st. 6: 'U vijeću sastavljenom od trojice sudija', appeals against decisions and other decisions outside the trial -/
  | outsideTrial
  deriving DecidableEq, Repr

/-- The panel each paragraph provides for. St. 2 ('sudi sudija pojedinac') and st. 5 (the four office holders) provide for none. -/
def Provides : Paragraph → Panel → Prop
  | .st1, p => p = .trial
  | .st3, p => p = .appeal
  | .st4, p => p = .reopening
  | .st6, p => p = .outsideTrial
  | _, _ => False

/-- The looser relation, not taken: a paragraph that mentions a panel's president counts too. -/
def Mentions : Paragraph → Panel → Prop
  | .st5, p => p = .trial
  | q, p => Provides q p

/-- A court, and a panel needed for a task before it. -/
structure Situation where
  /-- 'sud koji sudi samo u prvom stepenu' -/
  firstInstanceOnly : Bool
  /-- 'zbog nedovoljnog broja sudija ne može obrazovati' the panel -/
  tooFewJudges : Bool
  panel : Panel
  /-- The task is ordering or ending detention after the indictment (čl. 450 st. 2). -/
  detentionAfterIndictment : Bool
  deriving Repr

/-- The law of 35/03 as amended to 74/20 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- čl. 450 st. 1 with 'član 25. stav `q`.', on the relation `R` between paragraphs and panels.

Conditions: the court tries only in first instance, it has too few judges to form the panel, and the panel is the one paragraph `q` provides for. The cases st. 2
(detention) and st. 3 (reopening) regulate otherwise are exceptions; they play no part in the defect. Conduct: whether the panel of the next higher court does the work. -/
def substitute (R : Paragraph → Panel → Prop) (q : Paragraph) : Norm Situation Bool :=
  { source := src "čl. 450 st. 1", enacted := 20030801
    scope := fun s => s.firstInstanceOnly = true ∧ s.tooFewJudges = true ∧ R q s.panel
    exceptions := [
      { source := src "čl. 450 st. 2", holds := fun s => s.detentionAfterIndictment = true },
      { source := src "čl. 450 st. 3", holds := fun s => s.panel = .reopening }]
    deontic := .duty fun _ higherCourtActs => higherCourtActs = true }

/-- The rule as written. -/
def asWritten : Norm Situation Bool := substitute Provides .st5

/-- St. 5 provides for no panel, so the conditions of the rule are never met. -/
theorem defect : DeadRule asWritten :=
  fun _ h => h.2.2

/-- A municipal court with two judges has to decide an appeal against a decision of its judge for preliminary proceedings. -/
def smallCourt (p : Panel) : Situation :=
  { firstInstanceOnly := true, tooFewJudges := true, panel := p, detentionAfterIndictment := false }

/-- Control: with 'stav 6.', the number 9/09 replaced, the rule lives. -/
theorem repaired_live : ¬ DeadRule (substitute Provides .st6) :=
  not_deadRule_of_scope (s := smallCourt .outsideTrial) ⟨rfl, rfl, rfl⟩

/-- Control, the reading not taken: if naming the president of a panel provided for the panel, the rule would live for the trial panel. -/
theorem mention_live : ¬ DeadRule (substitute Mentions .st5) :=
  not_deadRule_of_scope (s := smallCourt .trial) ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih2145
