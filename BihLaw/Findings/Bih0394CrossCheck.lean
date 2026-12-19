import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0394, cross-check (MH-634)

Second formalization, written without reading `BihLaw.Findings.Bih0394` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 13/16 with 16/17 and 8/24 applied by hand; `meta.json` lists the edits, none in čl. 54–59).

**The law.** Zakon o unutrašnjim poslovima USK (13/16, 16/17, 8/24):

* čl. 54 st. 1: "Direktor Uprave policije je disciplinski odgovoran za povrede službene dužnosti utvrđene u članu
  55. ovog zakona koje nastaju kao rezultat njegove krivice."
* čl. 55 st. 1 tač. h: "spriječavanje, izbjegavanje, ometanje ili na drugi način odgađanje provođenja
  disciplinskog postupka protiv državnog službenika, policijskog službenika i namještenika;"
* čl. 59 st. 1: "Za povrede službene dužnosti iz člana 55. ovog zakona mogu se izreći sljedeće disciplinske
  sankcije: a) pismena opomena; b) novčana kazna … c) prestanak radnog odnosa."
* čl. 59 st. 2: "Pismena opomena se izriče za povrede iz člana 55. tačka h) ovog zakona."
* čl. 59 st. 3: "Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene
  povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji i da je prestanak radnog
  odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice."
* čl. 57 st. 1–2: the Nezavisni odbor (or, on its own initiative, a special commission of the Assembly) conducts
  the first-instance procedure and imposes the sanction; čl. 58: a second-instance commission. čl. 60: the
  procedure and the imposition of sanctions are regulated by a decree of the Government (uredba); it is not in
  `corpus/` and was not read.

**Readings.**

* "se izriče" in st. 2 and st. 3 is a duty of the disciplinary body: for a breach of tač. h the sanction is a
  written warning; where st. 3's assessment is made the sanction is termination.
* *One sanction per breach.* st. 1 lists the sanctions as alternatives ("mogu se izreći sljedeće … sankcije"), and
  st. 3 makes termination "jedina odgovarajuća … sankcija"; a warning together with termination is no way of
  honouring both. The conduct is the one sanction imposed.
* "teže posljedice za sigurnost u Kantonu ili Federaciji" and "jedina odgovarajuća disciplinska sankcija" are
  assessed by the disciplinary body ("kada se ocijeni"): `OpenTerm`s. The theorem takes their determination as a
  hypothesis, in the witness and in the cases that show the two paragraphs' conditions cross.
* *St. 3 not an exception to st. 2.* st. 3 does not say "izuzetno od stava (2)" and names no breach; st. 2 names
  tač. h without any reservation. Read as an exception carved out of st. 2, the collision disappears
  (`no_collision_if_exception`); the text does not say so, so the finding rests on the plain reading.
* Fault (čl. 54 st. 1) is a condition of both paragraphs.
* `facts` stands for the facts of the case the model leaves out; the open terms are determined on them, so two
  cases with the same breach can be assessed differently.

**The collision.** The director, at fault, obstructs a disciplinary procedure against a police officer (tač.
h), and the disciplinary body finds that the breach caused serious consequences for security in the Canton and
that termination is the only appropriate sanction. st. 2 requires a written warning, st. 3 termination; no single
sanction is both (`conflict`).

**Priority.** One act, so *posterior* does not apply; no clause says which prevails. The conditions cross: st. 2
covers an obstruction without serious consequences, st. 3 a breach of another point with them (neither is
narrower): genuine (`unsettled_within_act_of_incomparable`), given the determinations named in the theorem.
-/

namespace BihLaw.Findings.Bih0394CrossCheck

open BihLaw

/-- The breaches of čl. 55 st. 1, as far as they matter here. -/
inductive Breach where
  /-- tač. h: obstructing a disciplinary procedure -/
  | obstructDisciplinary
  /-- tač. a: not carrying out official tasks (one of the other points) -/
  | neglectTasks
  deriving Repr, DecidableEq

/-- A disciplinary case against the director of the Police Administration. -/
structure Situation where
  breach : Breach
  /-- čl. 54 st. 1: the breach results from the director's fault -/
  fault : Bool
  /-- the facts of the case, left unmodelled (the open terms are determined on them) -/
  facts : Nat
  deriving Repr, DecidableEq

/-- The disciplinary sanctions of čl. 59 st. 1. -/
inductive Sanction where
  | writtenWarning
  | fine
  | termination
  deriving Repr, DecidableEq

/-- The sanction imposed for the breach. -/
structure Conduct where
  sanction : Sanction
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article }

def seriousConsequences : OpenTerm Situation :=
  { term := "izvršene povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji",
    source := src "čl. 59 st. 3",
    decidedBy := "the disciplinary body (Nezavisni odbor or the Assembly's special commission, čl. 57; on appeal the second-instance commission, čl. 58), under court review",
    why := "the law gives no criteria for 'teže posljedice za sigurnost'; it is assessed ('kada se ocijeni')" }

def onlyAppropriate : OpenTerm Situation :=
  { term := "prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice",
    source := src "čl. 59 st. 3",
    decidedBy := "the disciplinary body (Nezavisni odbor or the Assembly's special commission, čl. 57; on appeal the second-instance commission, čl. 58), under court review",
    why := "a proportionality assessment the law leaves to the body ('kada se ocijeni')" }

/-- čl. 59 st. 2: "Pismena opomena se izriče za povrede iz člana 55. tačka h) ovog zakona." (with čl. 54 st. 1).
Conditions: a breach of čl. 55 tač. h; by fault. Duty: the sanction is a written warning. -/
def warning : Norm Situation Conduct :=
  { source := src "čl. 59 st. 2",
    scope := fun s => s.breach = .obstructDisciplinary ∧ s.fault = true,
    deontic := .duty fun _ c => c.sanction = .writtenWarning }

/-- čl. 59 st. 3: "Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su
izvršene povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji i da je
prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice." (with čl. 54 st. 1).
Conditions: a breach of čl. 55 (every `Breach`); by fault; the two assessments. Duty: termination. -/
def termination : Norm Situation Conduct :=
  { source := src "čl. 59 st. 3",
    scope := fun s => s.fault = true ∧ seriousConsequences.Holds s ∧ onlyAppropriate.Holds s,
    deontic := .duty fun _ c => c.sanction = .termination }

/-- The witness: an obstruction of a disciplinary procedure, by fault, found to have caused serious consequences
for security with termination the only appropriate sanction. -/
def witness : Situation := { breach := .obstructDisciplinary, fault := true, facts := 0 }

/-- A neglect of official tasks (tač. a), by fault, assessed like the witness: under st. 3, not st. 2. -/
def otherBreach : Situation := { breach := .neglectTasks, fault := true, facts := 1 }

/-- A minor obstruction (tač. h), by fault, not found to have caused serious consequences: under st. 2, not
st. 3. -/
def minorObstruction : Situation := { breach := .obstructDisciplinary, fault := true, facts := 2 }

theorem collide (h : Determined [seriousConsequences, onlyAppropriate] witness) :
    Collide warning termination witness := by
  refine ⟨⟨⟨rfl, rfl⟩, fun e he => by cases he⟩,
    ⟨⟨rfl, h _ (List.Mem.head _), h _ (List.Mem.tail _ (List.Mem.head _))⟩, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.sanction = .writtenWarning := h1
  have h2' : c.sanction = .termination := h2
  rw [h1'] at h2'
  cases h2'

theorem unsettled (hOther : Determined [seriousConsequences, onlyAppropriate] otherBreach)
    (hMinor : ¬ seriousConsequences.Holds minorObstruction) :
    ¬ Settled warning termination ∧ ¬ Settled termination warning :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := minorObstruction) ⟨rfl, rfl⟩ fun hs => hMinor hs.2.1)
    (not_moreSpecific_of (t := otherBreach)
      ⟨rfl, hOther _ (List.Mem.head _), hOther _ (List.Mem.tail _ (List.Mem.head _))⟩
      fun hs => by cases hs.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director, at fault, obstructs a disciplinary procedure (čl. 55 tač. h), and the disciplinary body
finds that the breach caused serious consequences for security and that termination is the only appropriate
sanction: čl. 59 st. 2 requires a written warning, st. 3 termination, and one sanction cannot be both. The
conditions cross (a minor obstruction falls only under st. 2, a serious neglect of tasks only under st. 3), one
act, no priority clause: genuine, if the body so determines the terms. -/
theorem conflict (h : Determined [seriousConsequences, onlyAppropriate] witness)
    (hOther : Determined [seriousConsequences, onlyAppropriate] otherBreach)
    (hMinor : ¬ seriousConsequences.Holds minorObstruction) :
    GenuineConflict warning termination :=
  ⟨witness, collide h, unsettled hOther hMinor⟩

/-! ## Controls -/

/-- The reading not taken: st. 3 as an exception carved out of st. 2. Then st. 2 is defeated wherever st. 3's
assessments are made, and the two never collide. -/
def warningUnlessSerious : Norm Situation Conduct :=
  { warning with
    exceptions := [{ source := src "čl. 59 st. 3",
                     holds := fun s => seriousConsequences.Holds s ∧ onlyAppropriate.Holds s }] }

theorem no_collision_if_exception (s : Situation) : ¬ Collide warningUnlessSerious termination s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.Mem.head _) ⟨hb.1.2.1, hb.1.2.2⟩

/-- Without fault there is no disciplinary liability (čl. 54 st. 1): neither paragraph governs. -/
theorem no_collision_without_fault : ¬ Collide warning termination { witness with fault := false } := by
  intro ⟨ha, _, _⟩
  cases ha.1.2

end BihLaw.Findings.Bih0394CrossCheck
