import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0717: ZDK police commissioner who obstructs a disciplinary procedure (čl. 46 tač. e) with serious consequences for security: written warning for that breach (Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona čl. 50 st. 3) vs termination where the breaches caused serious consequences (čl. 50 st. 4)

Formalized in MH-752, on the readings of BIH-0394 (the USK counterpart, certified).

Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19,
21/20, 10/21, 8/23; none of the amending laws touches čl. 45 to 51). Čl. 50 numbers its paragraphs (1), (3), (4), with no
(2); they are cited as printed.

* čl. 46: 'Policijski komesar disciplinski odgovara za sljedeće povrede službene dužnosti: … e) sprečavanje, izbjegavanje,
  ometanje ili na drugi način odgađanje provođenja internog ili disciplinskog postupaka protiv državnog službenika,
  policijskog službenika ili namještenika;'
* čl. 48 st. 1: the disciplinary bodies for the commissioner are the disciplinary prosecutor, the first-instance and the
  second-instance disciplinary commission.
* čl. 50 st. 1: 'Za povrede službene dužnosti iz člana 46. ovog zakona mogu se izreći sljedeće disciplinske sankcije: a)
  pismena opomena; b) novčana kazna u iznosu do 40% osnovne plaće na period do šest mjeseci; c) prestanak radnog odnosa.'
* čl. 50 st. 3: 'Pismena opomena se izriče za povredu službene dužnosti iz člana 46. tačka e) ovog zakona.'
* čl. 50 st. 4: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene povrede
  službene dužnosti izazvale teže posljedice za sigurnost u Kantonu i da je prestanak radnog odnosa jedina odgovarajuća
  disciplinska sankcija za nastale posljedice.'

**The reading taken.** St. 1 lists the sanctions that 'mogu se izreći'; st. 3 and st. 4 then say which one 'se izriče',
each in its case, with the same verb. St. 4 prescribes termination in its case; read the same way, st. 3 prescribes the
written warning for breach e. The other reading of st. 3, 'the warning only for breach e', reserves the warning and
prescribes nothing; it is stated below (`reserving_no_collision`), not taken: it reads the same 'se izriče' in two
neighbouring paragraphs in two ways.

**Open terms.** St. 4 applies 'kada se ocijeni' that the breaches caused 'teže posljedice za sigurnost u Kantonu' and that
termination is 'jedina odgovarajuća disciplinska sankcija za nastale posljedice': the disciplinary commission decides
both. The theorem takes their determination as hypotheses. That some consequence for security has arisen ('za nastale
posljedice') is a fact of the case (`consequencesArose`).

**The rulebook of čl. 51 st. 5.** The procedure follows the rulebook on the disciplinary responsibility of police
officers, 'izuzimajući odredbe o … disciplinskim sankcijama': its rules on sanctions do not apply to the commissioner, so
it cannot order the two paragraphs.

**Priority.** One act and one article: posterior does not apply; st. 3 (breach e, whatever the consequences) and st. 4
(any breach of čl. 46, with serious consequences and termination the only adequate sanction) cross, so neither is the
special rule (`unsettled_within_act_of_incomparable`); neither paragraph says it prevails. Whether the missing st. (2)
was meant to order them cannot be known from the text.

Modelled: the breach, whether consequences for security arose, and the two assessments of st. 4. Conduct: the sanction
imposed. Fault (čl. 47 st. 1) and the finding that the commissioner committed the breach are the same for both paragraphs
and are part of the situation.
-/

namespace BihLaw.Findings.Bih0717

open BihLaw

/-- The breaches of čl. 55 st. 1, by point. Only point e matters to st. 4; the others are grouped. -/
inductive Breach where
  /-- čl. 46 tač. e: preventing, hindering or delaying an internal or disciplinary procedure. -/
  | obstructsDiscipline
  /-- any other point of čl. 46 (a to d, f to n). -/
  | other
  deriving Repr, DecidableEq

/-- A disciplinary case against the police commissioner, found responsible for a breach. -/
structure Case where
  breach : Breach
  /-- Consequences for security have arisen from the breach ('nastale posljedice'). -/
  consequencesArose : Bool
  deriving Repr

/-- The sanctions of čl. 50 st. 1. -/
inductive Sanction where
  | writtenWarning
  | fine
  | termination
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article }

/-- čl. 50 st. 4: 'izazvale teže posljedice za sigurnost u Kantonu'. -/
def graveConsequences : OpenTerm Case :=
  { term := "ocijeni da su izvršene povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu"
    source := src "čl. 50 st. 4"
    decidedBy := "the first-instance disciplinary commission (čl. 48 st. 1 tač. b), reviewed by the second-instance commission and the court"
    why := "the law gives no criteria for 'teže posljedice za sigurnost'" }

/-- čl. 50 st. 4: 'prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice'. -/
def onlyAdequate : OpenTerm Case :=
  { term := "prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice"
    source := src "čl. 50 st. 4"
    decidedBy := "the first-instance disciplinary commission (čl. 48 st. 1 tač. b), reviewed by the second-instance commission and the court"
    why := "an assessment of proportion the law leaves to the disciplinary body" }

/-- čl. 50 st. 3: 'Pismena opomena se izriče za povredu službene dužnosti iz člana 46. tačka e) ovog zakona.'

Conditions encoded: the commissioner is found responsible for breach e. Compliant: the written warning. -/
def warning : Norm Case Sanction :=
  { source := src "čl. 50 st. 3",
    scope := fun c => c.breach = .obstructsDiscipline,
    deontic := .duty fun _ s => s = .writtenWarning }

/-- čl. 50 st. 4: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene
povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu i da je prestanak radnog
odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice.'

Conditions encoded: a breach of čl. 46 (any point), consequences for security arose, and both assessments (open terms).
Compliant: termination. -/
def termination : Norm Case Sanction :=
  { source := src "čl. 50 st. 4",
    scope := fun c => c.consequencesArose = true ∧ graveConsequences.Holds c ∧ onlyAdequate.Holds c,
    deontic := .duty fun _ s => s = .termination }

/-- Witness: the commissioner holds back a disciplinary procedure against a police officer charged with excessive force
until it is time-barred (breach e); the officer stays on duty and seriously injures a citizen during an arrest. -/
def witness : Case := { breach := .obstructsDiscipline, consequencesArose := true }

/-- A breach of another point (abuse of office, tač. h) with consequences for security. -/
def otherBreach : Case := { breach := .other, consequencesArose := true }

/-- Breach e with no consequences for security. -/
def harmless : Case := { breach := .obstructsDiscipline, consequencesArose := false }

/-- Once the commission assesses the consequences as serious and termination as the only adequate sanction, both
paragraphs govern the witness and no sanction is both the warning and termination. -/
theorem collide (h : Determined [graveConsequences, onlyAdequate] witness) : Collide warning termination witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h graveConsequences (by simp), h onlyAdequate (by simp)⟩,
    fun s ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Sanction.noConfusion h2⟩

/-- The conditions cross: breach e without consequences falls under st. 3 only; another breach so assessed falls
under st. 4 only. -/
theorem incomparable (h : Determined [graveConsequences, onlyAdequate] otherBreach) :
    ¬ MoreSpecific warning termination ∧ ¬ MoreSpecific termination warning :=
  ⟨not_moreSpecific_of (t := harmless) rfl (fun ⟨hc, _⟩ => Bool.noConfusion hc),
    not_moreSpecific_of (t := otherBreach) ⟨rfl, h graveConsequences (by simp), h onlyAdequate (by simp)⟩
      (fun hb => Breach.noConfusion hb)⟩

/-- The witness in words: the commissioner obstructs a disciplinary procedure (čl. 46 tač. e) and an officer who should
have been suspended seriously injures a citizen. If the commission assesses the consequences for security as serious and
termination as the only adequate sanction, st. 4 prescribes termination, while st. 3 prescribes the written warning for
breach e. No sanction meets both. One act, conditions that cross, no clause on priority: the conflict is genuine, if
the commission so determines the two open terms (here, and for the breach of another point used to show the crossing). -/
theorem conflict (h : Determined [graveConsequences, onlyAdequate] witness)
    (h' : Determined [graveConsequences, onlyAdequate] otherBreach) :
    GenuineConflict warning termination :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl (incomparable h').1 (incomparable h').2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading of st. 3: the written warning may be imposed only for breach e (it reserves the warning and
prescribes nothing for breach e). As a prohibition: for any other breach, no written warning. -/
def warningReserved : Norm Case Sanction :=
  { source := src "čl. 50 st. 3",
    scope := fun c => c.breach ≠ .obstructsDiscipline,
    deontic := .duty fun _ s => s ≠ .writtenWarning }

/-- Control: on the reserving reading st. 3 and st. 4 never collide (termination is never a written warning). -/
theorem reserving_no_collision (c : Case) : ¬ Collide warningReserved termination c := by
  intro ⟨_, _, h⟩
  exact h .termination ⟨fun e => Sanction.noConfusion e, rfl⟩

/-- Control: breach e without consequences for security is under st. 3 alone; no collision. -/
theorem no_collision_harmless : ¬ Collide warning termination harmless :=
  fun ⟨_, ⟨⟨hc, _⟩, _⟩, _⟩ => Bool.noConfusion hc

end BihLaw.Findings.Bih0717
