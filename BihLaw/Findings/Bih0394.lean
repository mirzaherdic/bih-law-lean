import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0394: director of the USK Police Administration who obstructs a disciplinary procedure (čl. 55 tač. h) with serious consequences for security: written warning for that breach (Zakon o unutrašnjim poslovima Unsko-sanskog kantona čl. 59 st. 2) vs termination where the breaches caused serious consequences (čl. 59 st. 3)

Formalized in MH-633.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24; čl. 55,
57 and 59 not changed by 16/17 or 8/24):

* čl. 55 st. 1: 'Direktor Uprave policije disciplinski odgovara za sljedeće povrede službenih dužnosti: … h)
  spriječavanje, izbjegavanje, ometanje ili na drugi način odgađanje provođenja disciplinskog postupka protiv državnog
  službenika, policijskog službenika i namještenika;'
* čl. 57 st. 1: 'Nezavisni odbor vodi prvostepeni disciplinski postupak protiv direktora Uprave policije i donosi
  rješenje o izricanju disciplinske sankcije.' (st. 2: a special commission where the Board itself took the initiative.)
* čl. 59 st. 1: 'Za povrede službene dužnosti iz člana 55. ovog zakona mogu se izreći sljedeće disciplinske sankcije: a)
  pismena opomena; b) novčana kazna u iznosu od 15% do 40% osnovne plaće na period do šest mjeseci; c) prestanak radnog
  odnosa.'
* čl. 59 st. 2: 'Pismena opomena se izriče za povrede iz člana 55. tačka h) ovog zakona.'
* čl. 59 st. 3: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene povrede
  službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji i da je prestanak radnog odnosa jedina
  odgovarajuća disciplinska sankcija za nastale posljedice.'

**The reading taken.** St. 1 lists the sanctions that 'mogu se izreći'; st. 2 and st. 3 then say which one 'se izriče',
each in its case, with the same verb. St. 3 is read by everyone as prescribing termination in its case; read the same
way, st. 2 prescribes the written warning for breach h. The other reading of st. 2, 'the warning (only) for breach h',
reserves the warning and prescribes nothing; it is stated below (`reserving_no_collision`), not taken: it reads the same
'se izriče' in two neighbouring paragraphs in two ways. The federal law has the same three paragraphs for the federal
police director (Zakon o unutrašnjim poslovima Federacije BiH čl. 93 st. 2: 'Pismena opomena se izriče za povrede iz
člana 89. tačka 8)', the same breach), so the cantonal text is no copying slip of its own.

**Open terms.** St. 3 applies 'kada se ocijeni' that the breaches caused 'teže posljedice za sigurnost u Kantonu ili
Federaciji' and that termination is 'jedina odgovarajuća disciplinska sankcija za nastale posljedice': the Independent
Board (or the special commission) decides both, reviewed by the second-instance commission and the court (čl. 58 st.
5). Both are `OpenTerm`s; the theorem takes their determination as hypotheses. That some consequence for security has
arisen ('za nastale posljedice') is a fact of the case (`consequencesArose`), on which the assessment of their gravity
rests.

**The Uredba.** čl. 60 leaves the procedure and 'izricanje disciplinskih sankcija' to a Government Uredba, which is not
in corpus/. A decree cannot change what the law's čl. 59 prescribes, so it cannot remove a collision of two paragraphs
of the law; it is not needed for this proof.

**Priority.** One act and one article: posterior does not apply; st. 2 (breach h, whatever the consequences) and st. 3
(any breach of čl. 55, with serious consequences and termination the only adequate sanction) cross, so neither is the
special rule (`unsettled_within_act_of_incomparable`); neither paragraph says it prevails.

Modelled: the breach the director is found to have committed (by the point of čl. 55 st. 1), whether consequences for
security arose, and the two assessments of st. 3. Conduct: the sanction imposed. His fault (čl. 54 st. 1) and the
finding that he committed the breach are the same for both paragraphs and are part of the situation (a director found
responsible for the breach).
-/

namespace BihLaw.Findings.Bih0394

open BihLaw

/-- The breaches of čl. 55 st. 1, by point. Only point h matters to st. 2; the others are grouped. -/
inductive Breach where
  /-- čl. 55 st. 1 tač. h: obstructing or delaying a disciplinary procedure. -/
  | obstructsDiscipline
  /-- any other point of čl. 55 st. 1 (a to g, i to o). -/
  | other
  deriving Repr, DecidableEq

/-- A disciplinary case against the director of the Police Administration, found responsible for a breach. -/
structure Case where
  breach : Breach
  /-- Consequences for security have arisen from the breach ('nastale posljedice'). -/
  consequencesArose : Bool
  deriving Repr

/-- The sanctions of čl. 59 st. 1. -/
inductive Sanction where
  | writtenWarning
  | fine
  | termination
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article }

/-- čl. 59 st. 3: 'izazvale teže posljedice za sigurnost u Kantonu ili Federaciji'. -/
def graveConsequences : OpenTerm Case :=
  { term := "ocijeni da su izvršene povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji"
    source := src "čl. 59 st. 3"
    decidedBy := "the Independent Board (or the special commission of čl. 57 st. 2), reviewed by the second-instance disciplinary commission (čl. 58) and the court"
    why := "the law gives no criteria for 'teže posljedice za sigurnost'" }

/-- čl. 59 st. 3: 'prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice'. -/
def onlyAdequate : OpenTerm Case :=
  { term := "prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice"
    source := src "čl. 59 st. 3"
    decidedBy := "the Independent Board (or the special commission of čl. 57 st. 2), reviewed by the second-instance disciplinary commission (čl. 58) and the court"
    why := "an assessment of proportion the law leaves to the disciplinary body" }

/-- čl. 59 st. 2: 'Pismena opomena se izriče za povrede iz člana 55. tačka h) ovog zakona.'

Conditions encoded: the director is found responsible for breach h. Compliant: the written warning. -/
def warning : Norm Case Sanction :=
  { source := src "čl. 59 st. 2",
    scope := fun c => c.breach = .obstructsDiscipline,
    deontic := .duty fun _ s => s = .writtenWarning }

/-- čl. 59 st. 3: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene
povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu ili Federaciji i da je prestanak radnog
odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice.'

Conditions encoded: a breach of čl. 55 (any point), consequences for security arose, and both assessments (open terms).
Compliant: termination. -/
def termination : Norm Case Sanction :=
  { source := src "čl. 59 st. 3",
    scope := fun c => c.consequencesArose = true ∧ graveConsequences.Holds c ∧ onlyAdequate.Holds c,
    deontic := .duty fun _ s => s = .termination }

/-- Witness: the director holds back a disciplinary procedure against a police officer charged with excessive force
until it is time-barred (breach h); the officer stays on duty and seriously injures a citizen during an arrest. -/
def witness : Case := { breach := .obstructsDiscipline, consequencesArose := true }

/-- A breach of another point (abuse of office, tač. b) with consequences for security. -/
def otherBreach : Case := { breach := .other, consequencesArose := true }

/-- Breach h with no consequences for security. -/
def harmless : Case := { breach := .obstructsDiscipline, consequencesArose := false }

/-- Once the Board assesses the consequences as serious and termination as the only adequate sanction, both
paragraphs govern the witness and no sanction is both the warning and termination. -/
theorem collide (h : Determined [graveConsequences, onlyAdequate] witness) : Collide warning termination witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h graveConsequences (by simp), h onlyAdequate (by simp)⟩,
    fun s ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Sanction.noConfusion h2⟩

/-- The conditions cross: breach h without consequences falls under st. 2 only; another breach so assessed falls
under st. 3 only. -/
theorem incomparable (h : Determined [graveConsequences, onlyAdequate] otherBreach) :
    ¬ MoreSpecific warning termination ∧ ¬ MoreSpecific termination warning :=
  ⟨not_moreSpecific_of (t := harmless) rfl (fun ⟨hc, _⟩ => Bool.noConfusion hc),
    not_moreSpecific_of (t := otherBreach) ⟨rfl, h graveConsequences (by simp), h onlyAdequate (by simp)⟩
      (fun hb => Breach.noConfusion hb)⟩

/-- The witness in words: the director obstructs a disciplinary procedure (čl. 55 tač. h) and an officer who should
have been suspended seriously injures a citizen. If the Board assesses the consequences for security as serious and
termination as the only adequate sanction, st. 3 prescribes termination, while st. 2 prescribes the written warning for
breach h. No sanction meets both. One act, conditions that cross, no clause on priority: the conflict is genuine, if
the Board so determines the two open terms (here, and for the breach of another point used to show the crossing). -/
theorem conflict (h : Determined [graveConsequences, onlyAdequate] witness)
    (h' : Determined [graveConsequences, onlyAdequate] otherBreach) :
    GenuineConflict warning termination :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl (incomparable h').1 (incomparable h').2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading of st. 2: the written warning may be imposed only for breach h (it reserves the warning and
prescribes nothing for breach h). As a prohibition: for any other breach, no written warning. -/
def warningReserved : Norm Case Sanction :=
  { source := src "čl. 59 st. 2",
    scope := fun c => c.breach ≠ .obstructsDiscipline,
    deontic := .duty fun _ s => s ≠ .writtenWarning }

/-- Control: on the reserving reading st. 2 and st. 3 never collide (termination is never a written warning). -/
theorem reserving_no_collision (c : Case) : ¬ Collide warningReserved termination c := by
  intro ⟨_, _, h⟩
  exact h .termination ⟨fun e => Sanction.noConfusion e, rfl⟩

/-- Control: breach h without consequences for security is under st. 2 alone; no collision. -/
theorem no_collision_harmless : ¬ Collide warning termination harmless :=
  fun ⟨_, ⟨⟨hc, _⟩, _⟩, _⟩ => Bool.noConfusion hc

end BihLaw.Findings.Bih0394
