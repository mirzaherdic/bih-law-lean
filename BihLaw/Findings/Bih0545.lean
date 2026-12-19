import BihLaw.Defects

/-!
# BIH-0545: the Municipality or the Canton a party "ako ispunjava neki od uslova iz prethodnog stava", where the preceding paragraph reads "Briše se."

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26; the official consolidated text 8/25 with the amending law 8/26 applied by hand in
`corpus/`, which did not touch čl. 71a), čl. 71a (Stranke u postupku izdavanja urbanističke saglasnosti):

* st. 1: "Prije izdavanja urbanističke saglasnosti, nadležni organ uprave dužan je strankama u postupku pružiti
  mogućnost uvida u idejni projekat radi izjašnjenja."
* st. 2: "Briše se."
* st. 3: "Strankom u postupku smatra se i Općina, odnosno Kanton ako ispunjava neki od uslova iz prethodnog
  stava."

The project's record of the amending laws (`documentation/leads/mh-598-usk-spatial-history.md`) has čl. 71a
inserted by 8/13 with nine paragraphs and its st. 2 deleted by 3/16; the consolidated text 8/25 keeps the number.
The deleted text is not in `corpus/` and is not used here.

**The reading.** "neki od uslova iz prethodnog stava" is one of the conditions the preceding paragraph lists
(`Reading.literal`: the paragraph numbered just before, st. 2). St. 2 lists none, so the rule makes neither the
Municipality nor the Canton a party. A reader who skips the deleted paragraph and takes the last paragraph in
force, st. 1 (`Reading.lastInForce`), finds no condition of party status there either: st. 1 states a duty of the
authority towards those who already are parties (`dead_on_lastInForce`). The rule is dead only because the
paragraph it points to lists nothing: had it listed a condition the Municipality can meet, the rule would live
(`live_if_listed`).
-/

namespace BihLaw.Findings.Bih0545

open BihLaw

/-- The paragraphs of čl. 71a. -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8 | st9
  deriving DecidableEq

/-- Which paragraph "prethodni stav" of st. 3 names. -/
inductive Reading where
  /-- the paragraph numbered just before st. 3: st. 2 (the finding's reading) -/
  | literal
  /-- the last paragraph before st. 3 still in force: st. 1 -/
  | lastInForce
  deriving DecidableEq

def Reading.target : Reading → Paragraph
  | .literal => .st2
  | .lastInForce => .st1

/-- How many conditions of party status each paragraph lists, the conditions numbered `0, 1, …` in the order
written:
* st. 1 ("… dužan je strankama u postupku pružiti mogućnost uvida u idejni projekat radi izjašnjenja"): none; it
  states the authority's duty towards the parties, not who they are;
* st. 2 ("Briše se."): none;
* st. 3 to st. 9: none (st. 3 is the rule itself; st. 4–9 are the public call, the invitations, the time limits,
  the written statements and what the parties state their views on). -/
def listed : Paragraph → Nat
  | _ => 0

/-- An urban-planning-consent procedure and a body whose party status is asked: whether it is the Municipality or
the Canton ("Općina, odnosno Kanton"), and which numbered conditions of a paragraph it meets. -/
structure Situation where
  /-- "Općina, odnosno Kanton" -/
  municipalityOrCanton : Bool
  /-- the body meets condition `i` of the paragraph referred to -/
  meets : Nat → Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 71a st. 3 (quoted above), with "prethodni stav" read as paragraph `p` listing `k` conditions.

Conditions encoded: the body is the Municipality or the Canton, and it meets one of the conditions paragraph `p`
lists ("ako ispunjava neki od uslova iz prethodnog stava"). No exception is written elsewhere. Conduct: whether the
body takes part in the procedure as a party (a status rule, written as a permission). -/
def partyWith (k : Nat) : Norm Situation Bool :=
  { source := src "čl. 71a st. 3",
    enacted := 20110705,
    scope := fun s => s.municipalityOrCanton = true ∧ ∃ i, i < k ∧ s.meets i = true,
    deontic := .permission fun _ _ => True }

/-- The rule on reading `r`. -/
def partyAt (r : Reading) : Norm Situation Bool := partyWith (listed r.target)

/-- The article as written, on the finding's reading. -/
def party : Norm Situation Bool := partyAt .literal

/-- St. 2 lists no condition, so the condition of st. 3 holds in no situation. -/
theorem defect : DeadRule party := by
  intro s ⟨_, i, hi, _⟩
  simp [party, partyAt, Reading.target, listed] at hi

/-- Read as the last paragraph in force, st. 1, the rule is dead too: st. 1 lists no condition either. -/
theorem dead_on_lastInForce : DeadRule (partyAt .lastInForce) := by
  intro s ⟨_, i, hi, _⟩
  simp [partyAt, Reading.target, listed] at hi

/-- The Municipality, meeting the first listed condition. -/
def meetingUnit : Situation := { municipalityOrCanton := true, meets := fun i => i == 0 }

/-- Control: the death comes only from the empty paragraph. Had the paragraph referred to listed one condition (as
the deleted st. 2 presumably did; its text was not read), the Municipality meeting it would be a party. -/
theorem live_if_listed : ¬ DeadRule (partyWith 1) :=
  not_deadRule_of_scope (s := meetingUnit) ⟨rfl, 0, by decide, rfl⟩

end BihLaw.Findings.Bih0545
