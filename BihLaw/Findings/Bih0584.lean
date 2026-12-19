import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0584: a candidate deemed to have failed who does not appear for the postponed exam "u roku određenom u stavu 3. ovog člana", a paragraph that fixes no period

Federation of BiH, Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike,
mašinstva i saobraćaja (Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17; amendments applied in
`corpus/`, no official consolidated text; repealed by the rulebook of the same title 41/18, čl. 30), čl. 23 as
amended by 42/11:

* st. 1: "Započeti ispit može se odložiti ako je kandidat zbog bolesti ili drugog opravdanog razloga bio spriječen
  da pristupi usmenom dijelu ispita."
* st. 2 (inserted by 42/11 čl. 1): "Kandidat prije zakazanog termina za polaganje stručnog ispita podnosi zahtjev
  za odlaganje ispita uz navođenje razloga i prilaganje dokaza o razlozima."
* st. 3: "Komisija odlučuje o odlaganju ispita."
* st. 4: "Polaganje odloženog ispita se nastavlja najkasnije u narednom ispitnom roku."
* st. 5: "Ako kandidat ne pristupi polaganju odloženog ispita u roku određenom u stavu 3. ovog člana, smatra se da
  ispit nije položio."

In 9/06 the period was st. 3 and the deemed failure st. 4. 42/11 inserted the request after st. 1 and left the
reference "u stavu 3." as it was; since then st. 3 is the commission's power to decide, and the period
("najkasnije u narednom ispitnom roku") is st. 4.

**The reading.** "u roku određenom u stavu 3." is the period paragraph 3 fixes in its own words
(`Reading.textual`): "određenom u stavu 3." names what the paragraph says, not what is decided under it. St. 3
fixes no period, so no candidate misses it, and the deemed failure follows in no case (`defect`). On another
reading the words name a period set by the decision taken under st. 3, a date the commission would fix when it
decides on the postponement (`Reading.decisionUnder`); then the rule lives (`decisionReading_live`), though st. 3
says only that the commission decides and nothing about a date. Read as the drafters of 9/06 wrote it ("stavu
4." after the insertion), the rule lives (`repaired_live`). The finding rests on the first reading.

**Temporal scope.** The defect is in the text as amended by 42/11, until the rulebook 41/18 (in force 31. 5. 2018,
its čl. 31) repealed it (its čl. 30); 41/18 čl. 22 st. 3–4 put the period back in st. 3 and refer to it. A dead
rule is a property of the rule's own conditions, so dating the norm to any window changes nothing
(`defect_dated`): the rule had no case on any day the text governed.
-/

namespace BihLaw.Findings.Bih0584

open BihLaw

/-- The paragraphs of čl. 23 as amended by 42/11. -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5
  deriving DecidableEq

/-- The periods within which a postponed exam could be continued. -/
inductive Period where
  /-- "najkasnije u narednom ispitnom roku" (st. 4) -/
  | nextExamTerm
  /-- a date the commission sets when it decides on the postponement (on the second reading only) -/
  | commissionDate
  deriving DecidableEq

/-- What "rok određen u stavu N." covers. -/
inductive Reading where
  /-- the period paragraph N fixes in its words (the finding's reading) -/
  | textual
  /-- also a period set by a decision taken under paragraph N -/
  | decisionUnder
  deriving DecidableEq

/-- Which period each paragraph of čl. 23 fixes:
* st. 1 (when a started exam may be postponed), st. 2 (the request), st. 5 (the deemed failure) fix none;
* st. 3 ("Komisija odlučuje o odlaganju ispita.") fixes none in its words; on the second reading the decision taken
  under it sets the commission's date;
* st. 4 fixes "najkasnije u narednom ispitnom roku". -/
def Fixes : Reading → Paragraph → Period → Prop
  | _, .st4, t => t = .nextExamTerm
  | .decisionUnder, .st3, t => t = .commissionDate
  | _, _, _ => False

/-- A candidate whose started exam was postponed, and the periods within which the candidate did not appear. -/
structure Situation where
  /-- the started exam was postponed (st. 1, decided by the commission under st. 3) -/
  postponed : Bool
  /-- the candidate did not appear for the postponed exam within the period -/
  notAppearedWithin : Period → Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17",
    article }

/-- čl. 23 st. 5 (quoted above), with "u stavu `p`." read on reading `r`.

Conditions encoded: the exam is a postponed one ("polaganju odloženog ispita"), and the candidate did not appear
for it within a period paragraph `p` fixes ("ne pristupi … u roku određenom u stavu 3. ovog člana"). No exception
is written elsewhere. Conduct: whether the exam is taken as not passed ("smatra se da ispit nije položio"). -/
def deemedFailedAt (r : Reading) (p : Paragraph) : Norm Situation Bool :=
  { source := src "čl. 23 st. 5",
    enacted := 20060303,
    scope := fun s => s.postponed = true ∧ ∃ t, Fixes r p t ∧ s.notAppearedWithin t = true,
    deontic := .duty fun _ c => c = true }

/-- The article as written, on the finding's reading. -/
def deemedFailed : Norm Situation Bool := deemedFailedAt .textual .st3

/-- St. 3 fixes no period in its words, so the conditions of st. 5 hold in no situation. -/
theorem defect : DeadRule deemedFailed := by
  intro s ⟨_, t, ht, _⟩
  simp [deemedFailed, deemedFailedAt, Fixes] at ht

/-- Dated to any window (the text as amended by 42/11, until 41/18 repealed it), the rule is still dead: dating
adds an exception and leaves the conditions as they are. -/
theorem defect_dated (τ : Temporal Situation) : DeadRule (deemedFailed.dated τ) :=
  defect

/-- A candidate whose exam was postponed and who appeared within no period. -/
def absentCandidate : Situation :=
  { postponed := true, notAppearedWithin := fun _ => true }

/-- Control: read with "stavu 4." (the paragraph that, after 42/11, fixes the period), the rule is live. -/
theorem repaired_live : ¬ DeadRule (deemedFailedAt .textual .st4) :=
  not_deadRule_of_scope (s := absentCandidate) ⟨rfl, .nextExamTerm, rfl, rfl⟩

/-- Control: if the words also name a date set by the commission's decision under st. 3, the rule is live. -/
theorem decisionReading_live : ¬ DeadRule (deemedFailedAt .decisionUnder .st3) :=
  not_deadRule_of_scope (s := absentCandidate) ⟨rfl, .commissionDate, rfl, rfl⟩

end BihLaw.Findings.Bih0584
