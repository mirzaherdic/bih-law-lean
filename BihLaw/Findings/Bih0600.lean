import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0600: director of the Posavski Police Administration who obstructs a disciplinary procedure (čl. 47 tač. h) with serious consequences for security: written warning for that breach (Zakon o unutarnjim poslovima Županije Posavske čl. 51 st. 2) vs termination where the breaches caused serious consequences (čl. 51 st. 3)

Formalized in MH-3880, on the shape of BIH-0394 (the same three paragraphs in Unsko-sanski kanton, certified).

Zakon o unutarnjim poslovima Županije Posavske (Narodne novine Županije Posavske 14/21, not amended):

* čl. 47: 'Ravnatelj policije disciplinski odgovara za sljedeće povrede službenih dužnosti: … h) sprječavanje, izbjegavanje, ometanje ili na
  drugi način odgađanje provođenja disciplinskog postupka protiv policijskog službenika, državnog službenika i namještenika;'
* čl. 49 st. 1: 'Neovisni odbor vodi prvostupanjski disciplinski postupak i donosi rješenje o izricanju disciplinske sankcije.' (st. 2: a
  special commission where the Board itself took the initiative.)
* čl. 51 st. 1: 'Za povrede službene dužnosti iz članka 47. ovog Zakona mogu se izreći sljedeće disciplinske sankcije: a) pismena opomena; b)
  novčana kazna u iznosu od 15% do 40% osnovne plaće na period do šest mjeseci; c) prestanak radnog odnosa.'
* čl. 51 st. 2: 'Pismena opomena se izriče za povredu iz članka 47. (1) h) ovog Zakona.'
* čl. 51 st. 3: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocjeni da su izvršene povrede službene dužnosti
  izazvale teže posljedice za sigurnost u Županiji i da je prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice.'

**The citation.** St. 2 cites 'članka 47. (1) h)'; čl. 47 numbers no paragraph and has one list, whose point h is meant. The act cites its other
unnumbered articles the same way ('članka 22.(1)b)').

**The reading taken.** St. 1 lists the sanctions that 'mogu se izreći'; st. 2 and st. 3 say with the same verb which one 'se izriče', each in its
case. St. 3 prescribes termination; read the same way, st. 2 prescribes the warning for breach h. The other reading, that st. 2 only reserves the
warning to breach h, leaves no collision (`reserving_no_collision`); it reads one verb of two neighbouring paragraphs in two ways.

**Open terms.** Both assessments of st. 3 are for the disciplinary body, on appeal the second-instance commission and the court (čl. 50 st. 4).
That some consequence has arisen ('nastale posljedice') is a fact (`consequencesArose`).

**The Government's regulation** of čl. 52 on the procedure and the imposing of sanctions is not in `corpus/`. A regulation under the law cannot change
what two paragraphs of the law prescribe, so the proof does not need it.

**Priority.** One act and one article. St. 2 (breach h, whatever follows) and st. 3 (any breach, with the two assessments) cross, so neither is the
special rule; neither says that it prevails. Were st. 3 written as an exception of st. 2, nothing would collide (`no_collision_if_exception`); no
word of st. 3 ('iznimno', 'osim') makes it one.
-/

namespace BihLaw.Findings.Bih0600

open BihLaw

/-- The breaches of čl. 47, by point. Only point h matters to st. 2; the others are grouped. -/
inductive Breach where
  /-- čl. 47 tač. h: obstructing or delaying a disciplinary procedure. -/
  | obstructsDiscipline
  /-- any other point of čl. 47 (a to g, i to p). -/
  | other
  deriving Repr, DecidableEq

/-- A disciplinary case against the director of the Police Administration, found responsible for a breach. -/
structure Case where
  breach : Breach
  /-- Consequences for security have arisen from the breach ('nastale posljedice'). -/
  consequencesArose : Bool
  deriving Repr

/-- The sanctions of čl. 51 st. 1. -/
inductive Sanction where
  | writtenWarning
  | fine
  | termination
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o unutarnjim poslovima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 14/21", article }

/-- čl. 51 st. 3: 'izazvale teže posljedice za sigurnost u Županiji'. -/
def graveConsequences : OpenTerm Case :=
  { term := "ocjeni da su izvršene povrede službene dužnosti izazvale teže posljedice za sigurnost u Županiji"
    source := src "čl. 51 st. 3"
    decidedBy := "the Independent Board (or the special commission of čl. 49 st. 2), reviewed by the second-instance disciplinary commission (čl. 50) and the court"
    why := "the law gives no criteria for 'teže posljedice za sigurnost'" }

/-- čl. 51 st. 3: 'prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice'. -/
def onlyAdequate : OpenTerm Case :=
  { term := "prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice"
    source := src "čl. 51 st. 3"
    decidedBy := "the Independent Board (or the special commission of čl. 49 st. 2), reviewed by the second-instance disciplinary commission (čl. 50) and the court"
    why := "an assessment of proportion the law leaves to the disciplinary body" }

/-- čl. 51 st. 2: 'Pismena opomena se izriče za povredu iz članka 47. (1) h) ovog Zakona.'

Conditions encoded: the director is found responsible for breach h. Compliant: the written warning. -/
def warning : Norm Case Sanction :=
  { source := src "čl. 51 st. 2",
    scope := fun c => c.breach = .obstructsDiscipline,
    deontic := .duty fun _ s => s = .writtenWarning }

/-- čl. 51 st. 3: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocjeni da su izvršene
povrede službene dužnosti izazvale teže posljedice za sigurnost u Županiji i da je prestanak radnog
odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice.'

Conditions encoded: a breach of čl. 47 (any point), consequences for security arose, and both assessments (open terms).
Compliant: termination. -/
def termination : Norm Case Sanction :=
  { source := src "čl. 51 st. 3",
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

/-- The witness in words: the director obstructs a disciplinary procedure (čl. 47 tač. h) and an officer who should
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
  { source := src "čl. 51 st. 2",
    scope := fun c => c.breach ≠ .obstructsDiscipline,
    deontic := .duty fun _ s => s ≠ .writtenWarning }

/-- Control: on the reserving reading st. 2 and st. 3 never collide (termination is never a written warning). -/
theorem reserving_no_collision (c : Case) : ¬ Collide warningReserved termination c := by
  intro ⟨_, _, h⟩
  exact h .termination ⟨fun e => Sanction.noConfusion e, rfl⟩

/-- Control: breach h without consequences for security is under st. 2 alone; no collision. -/
theorem no_collision_harmless : ¬ Collide warning termination harmless :=
  fun ⟨_, ⟨⟨hc, _⟩, _⟩, _⟩ => Bool.noConfusion hc

/-- st. 2 if st. 3 were its exception. -/
def warningUnlessGrave : Norm Case Sanction :=
  { warning with exceptions := [{ source := termination.source, holds := termination.scope }] }

/-- Control: if the grave case of st. 3 were an exception of st. 2, nothing would collide. -/
theorem no_collision_if_exception (c : Case) : ¬ Collide warningUnlessGrave termination c :=
  fun ⟨hw, ht, _⟩ => hw.2 _ (List.Mem.head _) ht.1

end BihLaw.Findings.Bih0600
