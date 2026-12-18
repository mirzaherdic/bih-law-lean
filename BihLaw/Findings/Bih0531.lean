import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0531: resuming a dormant mandate after the executive function ends (Izborni zakon BiH čl. 1.8b st. 1) vs no dormancy shorter than six months except under čl. 1.8a st. 2 (čl. 1.8c st. 3)

Izborni zakon Bosne i Hercegovine (Službeni glasnik BiH 23/01 … 24/24), čl. 1.8a–1.8c, all three inserted together by
the High Representative's 24/24 čl. 7 ("Iza člana 1.8 dodaju se novi članovi 1.8а, 1.8b i 1.8с, koji glase:", read on
sluzbenilist.ba; the same words as in `corpus/`). Rejected candidate, proved here (MH-560).

čl. 1.8b st. 1 allows a member whose mandate is dormant because of an executive function to resume it "Ро prestanku
obavljanja izvršne funkcije, u skladu s članom 1.8а stavovima (1) i (2)", on a written request within eight days.
čl. 1.8c st. 3 forbids a dormancy shorter than six months "osim na osnovu člana 1.8а, stav (2) ovog zakona, kada
mirovanje mandata traje do imenovanja drugog lica na istu izvršnu funkciju ili do podnošenja ostavke". A member who
took an executive function during the mandate (čl. 1.8a st. 1) and lost it after three months may, read literally,
resume at once under čl. 1.8b and may not under čl. 1.8c (`collide`).

Settled by *lex specialis*: one act, the two articles written together, no clause on priority; among the members who
resume after an executive function, čl. 1.8c st. 3 governs those whose dormancy is under čl. 1.8a st. 1, while čl.
1.8b st. 1 governs them and those under st. 2 alike (`settled`). The exception in čl. 1.8c st. 3 is the paragraph's
own words, so it is part of its conditions; it names exactly the dormancy that ends with the function, which is how
the two articles fit together: resumption on request for every dormancy, at the end of the function for st. 2, not
before six months for st. 1. Read that way the permission never allows an early resumption (`harmonised`), which is
a second ground for the rejection.

Modelling choices. The situation type is a member of a legislature whose mandate is dormant because of an executive
function under čl. 1.8a st. 1 or 2, whose function has ended and who asked to resume within eight days: čl. 1.8b st.
1 governs nothing else, and the dormancies čl. 1.8c st. 3 also governs outside that type (before the function ends)
are left out for both norms alike. Conduct: whether the member resumes before six months of dormancy have passed.
-/

namespace BihLaw.Findings.Bih0531

/-- A member whose dormancy under čl. 1.8a ended with the executive function and who asked in time to resume. -/
structure Member where
  /-- the dormancy is under čl. 1.8a st. 2 (an executive function held from the previous mandate and continued);
  otherwise under st. 1 (an executive function taken during the mandate) -/
  underSt2 : Bool
  /-- the executive function ended before six months of dormancy had passed -/
  endedEarly : Bool
  deriving Repr

def izSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- How čl. 1.8b st. 1 is read. -/
inductive Reading where
  /-- "može ponovo obavljati svoj mandat" from the end of the function, on any day after it -/
  | literal
  /-- the same, but not before the earliest day čl. 1.8c st. 3 allows -/
  | harmonised
  deriving DecidableEq

/-- čl. 1.8b st. 1: "Ро prestanku obavljanja izvršne funkcije, u skladu s članom 1.8а stavovima (1) i (2) ovog
zakona, izabrani član zakonodavnog organa koji је svoj mandat stavio u mirovanje može ponovo obavljati svoj mandat,
pod uslovom da podnese pisani zahtjev Centralnoj izbornoj komisiji BiH najkasnije u roku od osam dana od dana
prestanka obavljanja izvršne funkcije."

Conditions encoded: a dormancy under čl. 1.8a st. 1 or 2 whose function has ended, and a written request within
eight days: every member of the type. Allowed (literal): resuming on a day after the function ended, so early only
if it ended early. -/
def resumeAt (r : Reading) : Norm Member Bool :=
  { source := izSource "čl. 1.8b st. 1"
    enacted := 20240406
    scope := fun _ => True
    deontic := .permission fun s early =>
      (early = true → s.endedEarly = true) ∧ (r = .harmonised → early = true → s.underSt2 = true) }

/-- čl. 1.8c st. 3: "Mirovanje mandata ne može trajati kraće od šest mjeseci, osim na osnovu člana 1.8а, stav (2) ovog
zakona, kada mirovanje mandata traje do imenovanja drugog lica na istu izvršnu funkciju ili do podnošenja ostavke."

Conditions encoded: a dormancy not under čl. 1.8a st. 2 (the paragraph's own exception). Compliant: no resumption
before six months of dormancy. -/
def noShort : Norm Member Bool :=
  { source := izSource "čl. 1.8c st. 3"
    enacted := 20240406
    scope := fun s => s.underSt2 = false
    deontic := .duty fun _ early => early = false }

/-- A member under čl. 1.8a st. 1 whose function ended after three months. -/
def witness : Member := { underSt2 := false, endedEarly := true }

/-- A member under čl. 1.8a st. 2: governed by čl. 1.8b only. -/
def st2 : Member := { underSt2 := true, endedEarly := true }

/-- Read literally, resuming at once is allowed by čl. 1.8b st. 1 and forbidden by čl. 1.8c st. 3. -/
theorem collide : Collide (resumeAt .literal) noShort witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    true, ⟨fun _ => rfl, fun h => Reading.noConfusion h⟩, by decide⟩

theorem more_specific (r : Reading) : MoreSpecific noShort (resumeAt r) :=
  ⟨fun _ _ => trivial, ⟨st2, trivial, fun h => Bool.noConfusion h⟩⟩

/-- The rejection of BIH-0531, proved: čl. 1.8c st. 3 prevails by *lex specialis*. -/
theorem settled : Settled noShort (resumeAt .literal) :=
  settled_specialis_within_act rfl rfl rfl (more_specific .literal)
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt (resumeAt .literal) noShort s :=
  fun _ => not_genuine_of_settled (.inr settled)

/-- Read with čl. 1.8c st. 3, the permission never allows what the prohibition forbids. -/
theorem harmonised : ∀ s, ¬ Collide (resumeAt .harmonised) noShort s := by
  intro s ⟨_, hb, early, ⟨_, h2⟩, hno⟩
  have hs : s.underSt2 = false := hb.1
  cases early with
  | false => exact hno rfl
  | true =>
    have := h2 rfl rfl
    rw [hs] at this
    exact Bool.noConfusion this

end BihLaw.Findings.Bih0531
