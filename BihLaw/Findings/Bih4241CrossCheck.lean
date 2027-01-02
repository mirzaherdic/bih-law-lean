import BihLaw.Defeasible

/-!
# BIH-4241, cross-check (MH-3946)

Second formalization, written without reading `BihLaw.Findings.Bih4241` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3946 and the texts in `corpus/`.

**House rules of the prison in Sarajevo, čl. 95 st. 1 b.**
1) "Osuđena osoba koja se ne vrati na vrijeme u zavod, a ista bude osumnjičena da je počinila novo krivično djelo od strane
nadležnih organa prilikom korištenja vanzavodskih pogodnosti, ne može biti razmatrana za ponovo korištenje vanzavodskih
pogodnosti u narednih 12 mjeseci od dana povratka u zavod".
2) The same opening words, then: "ne može biti razmatrana za ponovno korištenje istih najmanje do okončanja istrage,
odnosno do potvrđivanja ili odbijanja optužnice. U slučaju da … optužnica bude potvrđena, ista ne može biti razmatrana …
do pravomoćnog okončanja kaznenog postupka … U slučaju da optužnica bude odbijena, takvoj osuđenoj osobi vanzavodske
pogodnosti će se razmatrati po odbijanju optužnice".

Čl. 96: the periods of items 1) to 7) are "samo formalan uvjet za razmatranje"; whether benefits are granted is another
question, so the conduct here is only the considering.

**What is compared.** Each item is one rule for the case its opening words name, and the two openings are the same, so the
two items have equal conditions (`conflict`). If the last sentence of item 2 is taken alone, its condition (indictment
rejected) makes it the narrower rule and it prevails (`settled_if_sentence_alone`). No clause says which.
-/

namespace BihLaw.Findings.Bih4241CrossCheck

open BihLaw

inductive Phase where
  /-- investigation or indictment not yet decided on -/
  | pending
  /-- indictment confirmed, proceedings not finally ended -/
  | confirmed
  /-- proceedings on a confirmed indictment finally ended -/
  | ended
  /-- "optužnica bude odbijena" -/
  | rejected
  deriving DecidableEq

/-- A convicted person back in the prison, on a given day. -/
structure Situation where
  /-- "ne vrati na vrijeme u zavod" -/
  returnedLate : Bool
  /-- "osumnjičena da je počinila novo krivično djelo od strane nadležnih organa prilikom korištenja" -/
  suspected : Bool
  phase : Phase
  /-- full months since the return -/
  months : Nat

/-- Whether the prison considers the person for benefits outside the prison on that day. -/
structure Conduct where
  considers : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024"
    article := article }

/-- The opening words of both items. -/
def Opening (s : Situation) : Prop := s.returnedLate = true ∧ s.suspected = true

/-- Item 1: no considering for 12 months from the return. -/
def item1 : Norm Situation Conduct :=
  { source := src "čl. 95 st. 1 tač. b podtač. 1"
    scope := Opening
    deontic := .duty fun s c => s.months < 12 → c.considers = false }

/-- Item 2, whole: none while the case is open, considering once the indictment is rejected. After a final end of the
proceedings the item orders nothing. -/
def item2 : Norm Situation Conduct :=
  { source := src "čl. 95 st. 1 tač. b podtač. 2"
    scope := Opening
    deontic := .duty fun s c => match s.phase with
      | .pending => c.considers = false
      | .confirmed => c.considers = false
      | .ended => True
      | .rejected => c.considers = true }

/-- Returned late, suspected of an offence while outside; the indictment was rejected and five months have passed. -/
def witness : Situation := { returnedLate := true, suspected := true, phase := .rejected, months := 5 }

/-- **The conflict.** The witness meets the opening words of both items. Item 1 forbids considering the person for seven
more months, item 2 orders it after the rejection. One act, equal conditions, no clause on priority. -/
theorem conflict : GenuineConflict item1 item2 := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [item1]⟩, ⟨⟨rfl, rfl⟩, by simp [item2]⟩, ?_⟩, ?_⟩
  · intro c hc
    have h1 : c.considers = false := hc.1 (by decide)
    have h2 : c.considers = true := hc.2
    rw [h1] at h2
    cases h2
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The last sentence of item 2 as a rule of its own. -/
def rejectedSentence : Norm Situation Conduct :=
  { source := src "čl. 95 st. 1 tač. b podtač. 2, treća rečenica"
    scope := fun s => Opening s ∧ s.phase = .rejected
    deontic := .duty fun _ c => c.considers = true }

/-- Control: taken alone, that sentence is the special rule within the act and prevails over item 1. -/
theorem settled_if_sentence_alone : Settled rejectedSentence item1 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with phase := .pending }, ⟨rfl, rfl⟩, fun h => by cases h.2⟩

/-- Item 2 read as only allowing the considering after the rejection ("po odbijanju" sets no day). -/
def item2Allows : Norm Situation Conduct :=
  { item2 with deontic := .permission fun s c => s.phase = .rejected ∧ c.considers = true }

/-- The clash does not hang on "će se razmatrati" being an order: a leave to consider collides with item 1 too. -/
theorem conflict_if_only_allowed : GenuineConflict item1 item2Allows := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [item1]⟩, ⟨⟨rfl, rfl⟩, by simp [item2Allows, item2]⟩, ?_⟩, ?_⟩
  · exact ⟨⟨true⟩, ⟨rfl, rfl⟩, fun h => by have := h (by decide); cases this⟩
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Item 2 with the words of the Zenica house rules, čl. 167 b: "koja se vrati na vrijeme". -/
def item2OnTime : Norm Situation Conduct :=
  { item2 with scope := fun s => s.returnedLate = false ∧ s.suspected = true }

/-- Control: with those words no one falls under both items. The printed text says the opposite. -/
theorem no_conflict_if_on_time : ¬ GenuineConflict item1 item2OnTime := by
  intro ⟨s, ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩, _⟩
  have a : s.returnedLate = true := h1.1
  have b : s.returnedLate = false := h2.1
  rw [a] at b
  cases b

end BihLaw.Findings.Bih4241CrossCheck
