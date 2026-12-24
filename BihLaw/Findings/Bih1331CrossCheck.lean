import BihLaw.Defeasible

/-!
# BIH-1331, cross-check (MH-1287)

Second formalization, written without reading `BihLaw.Findings.Bih1331` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1287 and the texts in
`corpus/canton-sarajevo/zakon-o-udzbenicima-u-kantonu-sarajevo/` (the textbook law) and
`corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo/` (the school law).

**The textbook law.**

* čl. 14 st. 1: "Na osnovu mišljenja i ocjena stručnog tima recenzenata o rukopisu udžbenika …, Ministarstvo donosi rješenje o
  upotrebi udžbenika, …"
* čl. 15 st. 1: "Ministarstvo će odobriti za svaki predmet i za svaki razred dva najbolje rangirana udžbenika po ostvarenim
  bodovima, uz obavezu da prvorangirani udžbenik isključivo bude u upotrebi." St. 3: the ranking follows the reviewers' points.
* Exceptions: čl. 15 st. 2 (the first one withdrawn), čl. 22 st. 7 (more than 40% of the teachers find it unsuitable), čl. 14
  st. 5 (a copyright dispute postpones the decision), čl. 5 st. 3 (textbooks for international programmes and religious
  education). čl. 16 st. 2 (a decision set aside for a new curriculum) ends the approval itself, as a withdrawal does.
* čl. 39: applied from the school year 2025/2026. čl. 34 st. 1 tač. a fines a school that does not use the chosen textbook.

**The school law**, čl. 30 st. 1: "U školi se mogu koristiti samo školski udžbenici i druga nastavna sredstva čiju je upotrebu
odobrilo Ministarstvo u skladu sa zakonom i standardima i normativima i na prijedlog Instituta." The Institute is the
canton's Institut za razvoj preduniverzitetskog obrazovanja (čl. 17 st. 1). čl. 141: applied from the school year 2024/2025.

**Reading.** The conditions of čl. 30 st. 1 are cumulative ('i … i na prijedlog Instituta'): an approval the Institute did not
propose is not enough. The textbook law gives the Institute no part in the approval, and binds the Ministry to the ranking, so a
first-ranked textbook the Institute did not propose is a case of both. Whether the Institute proposed it is a fact neither the
Ministry nor the school commands, so it belongs to the situation. 'U skladu sa zakonom' asks that the approval be lawful; it does not
say that čl. 30 gives way to another law.

**Priority.** One legal order, one rank. The textbook law is the earlier (in force 2. 8. 2019) and speaks of the first-ranked
textbook only; the school law is the later (in force 19. 7. 2024) and speaks of every textbook. The rules point opposite ways.
-/

namespace BihLaw.Findings.Bih1331CrossCheck

open BihLaw

/-- One subject and grade in one school, and the textbook the reviewers ranked first for it. -/
structure Situation where
  /-- a primary or secondary school in Kanton Sarajevo -/
  schoolInCanton : Bool
  /-- the calendar year in which the school year begins -/
  schoolYear : Nat
  /-- the school uses, or is to use, a textbook in the subject -/
  textbookNeeded : Bool
  /-- the reviewers' marks rank a first textbook for the subject and grade (čl. 13, 14 st. 1, 15 st. 3) -/
  firstRankedExists : Bool
  /-- the approval of the first-ranked textbook meets the law and the standards (school law čl. 30 st. 1) -/
  lawfulAndToStandard : Bool
  /-- the Institute proposed the first-ranked textbook for use (school law čl. 30 st. 1) -/
  proposedByInstitute : Bool
  /-- withdrawn, or its approval set aside (čl. 15 st. 2, 16 st. 2, 27) -/
  withdrawn : Bool
  /-- more than 40% of the teachers declared it unsuitable (čl. 22 st. 7) -/
  rejectedByTeachers : Bool
  /-- a copyright dispute is pending (čl. 14 st. 5) -/
  copyrightDispute : Bool
  /-- a textbook for an international programme or religious education (čl. 5 st. 3) -/
  exemptTextbook : Bool
  deriving DecidableEq, Repr

/-- What the Ministry approves and the school uses. -/
structure Conduct where
  firstApproved : Bool
  firstUsed : Bool
  anotherUsed : Bool
  deriving DecidableEq, Repr

def textbookLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o udžbenicima u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 31/19, 34/20, 33/21"
    article := article }

def schoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24"
    article := article }

/-- Čl. 15 st. 1 with čl. 14 st. 1: the first-ranked textbook is approved and is the only one in use. -/
def firstRankedOnly : Norm Situation Conduct where
  source := textbookLaw "čl. 15 st. 1"
  enacted := 20190802
  scope s := s.schoolInCanton = true ∧ 2025 ≤ s.schoolYear ∧ s.textbookNeeded = true ∧ s.firstRankedExists = true
  exceptions :=
    [{ source := textbookLaw "čl. 15 st. 2", holds := fun s => s.withdrawn = true },
     { source := textbookLaw "čl. 22 st. 7", holds := fun s => s.rejectedByTeachers = true },
     { source := textbookLaw "čl. 14 st. 5", holds := fun s => s.copyrightDispute = true },
     { source := textbookLaw "čl. 5 st. 3", holds := fun s => s.exemptTextbook = true }]
  deontic := .duty fun _ c => c.firstApproved = true ∧ c.firstUsed = true ∧ c.anotherUsed = false

/-- School law čl. 30 st. 1: a textbook is used only if the Ministry approved it, lawfully and to standard, and on the Institute's
proposal. What it asks of another textbook used instead is left out: that only makes the duty easier to meet. -/
def onlyOnProposal : Norm Situation Conduct where
  source := schoolLaw "čl. 30 st. 1"
  enacted := 20240719
  scope s := s.schoolInCanton = true ∧ 2024 ≤ s.schoolYear ∧ s.textbookNeeded = true
  deontic := .duty fun s c =>
    c.firstUsed = true → c.firstApproved = true ∧ s.lawfulAndToStandard = true ∧ s.proposedByInstitute = true

/-- The first-ranked textbook, lawfully approved, which the Institute did not propose. -/
def witness : Situation := ⟨true, 2025, true, true, true, false, false, false, false, false⟩

theorem unsettled : ¬ Settled firstRankedOnly onlyOnProposal ∧ ¬ Settled onlyOnProposal firstRankedOnly := by
  apply unsettled_specialis_posterior
  · refine ⟨rfl, rfl, fun t h => ⟨h.1, Nat.le_trans (by decide) h.2.1, h.2.2.1⟩, ?_⟩
    exact ⟨⟨true, 2025, true, false, true, false, false, false, false, false⟩, ⟨rfl, by decide, rfl⟩,
      fun h => absurd h.2.2.2 (by decide)⟩
  · exact ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- In the school year 2025/26 the reviewers rank a textbook first and the Ministry approves it on their marks; the Institute did not
propose it. Čl. 15 st. 1 wants it, and it alone, in use; čl. 30 st. 1 forbids its use. The earlier law is the special one and the
later the general one, so nothing decides. -/
theorem conflict : GenuineConflict firstRankedOnly onlyOnProposal := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, ?_⟩, unsettled⟩
  · intro e he
    simp [firstRankedOnly] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · intro c h
    exact absurd (h.2 h.1.2.1).2.2 (by decide)

/-- Control: where the Institute proposed the first-ranked textbook and the approval is lawful, both can be honoured. -/
theorem no_collision_if_proposed (s : Situation) (hl : s.lawfulAndToStandard = true) (hp : s.proposedByInstitute = true) :
    ¬ Collide firstRankedOnly onlyOnProposal s :=
  fun h => h.2.2 ⟨true, true, false⟩ ⟨⟨rfl, rfl, rfl⟩, fun _ => ⟨rfl, hl, hp⟩⟩

end BihLaw.Findings.Bih1331CrossCheck
