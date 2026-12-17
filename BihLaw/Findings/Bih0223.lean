import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0223 (rejected): double sale of an immovable: ownership to the buyer who first applied for entry in good faith (RS Zakon o stvarnim pravima čl. 57 st. 1) vs the earlier contract 'stronger' and the buyer put into independent possession 'strongest' (čl. 57 st. 3)

Закон о стварним правима (RS; Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16
(Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26; not an official
consolidated text, the corpus's consolidation). čl. 57 is the 124/08 text with 95/11's 'јавна евиденција' for
'земљишна књига'. Formalized in MH-472.

čl. 57 (heading 'Вишеструко уговарање отуђења') st. 1: 'У случају да је више лица закључило са власником правне послове
ради стицања својине исте непокретности, својину ће стећи оно лице које је као савјесно прво поднијело захтјев за упис
у јавну евиденцију, ако су испуњене и остале претпоставке за стицање својине. Савјесност мора постојати у тренутку
подношења захтјева за упис.' St. 3: 'У праву је јаче оно лице које је прије закључило правни посао, а најјаче је оно
које је уведено у самосталну државину непокретности.'

The decision. Read as the candidate reads it, with st. 3 deciding who prevails among the buyers in every multiple sale
('with no condition limiting it'), the pair collides in the candidate's witness (`collide`). But that very absence of
a condition makes st. 3 the general rule of the article: it governs every case of several contracts with the owner
for one immovable. st. 1 governs only those of them in which a buyer applied for entry first and in good faith, the
other conditions of acquisition being met. Both are paragraphs of one article, of one rank and legal order, and
neither has a clause on priority, so *lex specialis* settles the pair for st. 1 (`settled`): where a buyer applied
first in good faith, he acquires ownership; st. 3 ranks the buyers where no such application decides (nobody has
applied, or, under st. 2, an entry made in bad faith is being struck in favour of the good-faith buyers). This is the
candidate's doubt (1), and it follows from the scopes as the text writes them: the candidate's note that the scopes
cross compared the criteria each paragraph uses to pick the winner (first good-faith application against earlier
contract and possession), which are the paragraphs' consequences, not their conditions. čl. 53 st. 1 (ownership by
entry) points the same way.

Modelling choices.
* Situation: several persons who contracted with the owner to acquire the same immovable, numbered; who, if anyone,
  first applied for entry in good faith at the time of the application; whether the other conditions of acquisition
  are met; who, if anyone, was put into independent possession; who concluded the earliest transaction.
* Conduct: the buyer the court holds to prevail (owner, or 'strongest in right'), the reading on which the candidate
  pairs the paragraphs as a duty conflict.
* st. 3 is read as ranking the possessor first and otherwise the earliest contract ('јаче … прије закључило', 'најјаче
  … уведено у самосталну државину').
-/

namespace BihLaw.Findings.Bih0223

/-- A multiple sale of one immovable. Buyers are numbered. -/
structure Sale where
  /-- Several persons concluded legal transactions with the owner to acquire ownership of the same immovable ('више
  лица закључило са власником правне послове ради стицања својине исте непокретности'). -/
  multiple : Bool
  /-- The buyer who, in good faith at the time of the application, first applied for entry in the public records
  ('које је као савјесно прво поднијело захтјев за упис'), if any. -/
  firstGoodFaithApplicant : Option Nat
  /-- The other conditions for acquiring ownership are met ('ако су испуњене и остале претпоставке'). -/
  otherConditions : Bool
  /-- The buyer put into independent possession ('уведено у самосталну државину'), if any. -/
  possessor : Option Nat
  /-- The buyer who concluded the earliest transaction ('које је прије закључило правни посао'). -/
  earliest : Nat
  deriving Repr

def act : String := "Закон о стварним правима"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act,
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- čl. 57 st. 1: "… својину ће стећи оно лице које је као савјесно прво поднијело захтјев за упис у јавну
евиденцију, ако су испуњене и остале претпоставке за стицање својине."

Conditions encoded: several contracts with the owner for one immovable; a buyer applied first in good faith; the other
conditions of acquisition met. Compliant: holding that buyer to prevail. -/
def firstApplicant : Norm Sale Nat :=
  { source := src "čl. 57 st. 1"
    scope := fun s => s.multiple = true ∧ s.firstGoodFaithApplicant.isSome = true ∧ s.otherConditions = true
    deontic := .duty fun s b => s.firstGoodFaithApplicant = some b }

/-- čl. 57 st. 3: "У праву је јаче оно лице које је прије закључило правни посао, а најјаче је оно које је уведено у
самосталну државину непокретности."

Conditions encoded: several contracts with the owner for one immovable (the article's case; st. 3 adds none).
Compliant: holding the possessor to prevail, or, with no possessor, the earliest buyer. -/
def strongerRight : Norm Sale Nat :=
  { source := src "čl. 57 st. 3"
    scope := fun s => s.multiple = true
    deontic := .duty fun s b => b = s.possessor.getD s.earliest }

/-- The candidate's witness: the owner sells a flat to A (0), then to B (1), whom he puts into independent possession,
then to C (2), who applies first for entry, in good faith, and meets the other conditions. -/
def witness : Sale :=
  { multiple := true, firstGoodFaithApplicant := some 2, otherConditions := true, possessor := some 1, earliest := 0 }

/-- On the candidate's reading the court cannot honour both: st. 1 makes C prevail, st. 3 B. -/
theorem collide : Collide firstApplicant strongerRight witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun b ⟨h1, h2⟩ => by
      have h1' : (some 2 : Option Nat) = some b := h1
      have h2' : b = 1 := h2
      cases h1'
      exact absurd h2' (by decide)⟩

/-- A multiple sale in which nobody has applied for entry falls under st. 3 and not st. 1. -/
def noApplication : Sale := { witness with firstGoodFaithApplicant := none }

theorem firstApplicant_moreSpecific : MoreSpecific firstApplicant strongerRight :=
  ⟨fun _ h => h.1, ⟨noApplication, rfl, fun h => Bool.noConfusion h.2.1⟩⟩

/-- *Lex specialis* settles the pair: st. 1 governs a strict part of the cases of st. 3 (those with a first
good-faith application), in one article, and neither paragraph has a clause on priority. The rejection names this
theorem. -/
theorem settled : Settled firstApplicant strongerRight :=
  settled_specialis_within_act rfl rfl rfl firstApplicant_moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the collision is not genuine, in the witness or anywhere. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt firstApplicant strongerRight s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

end BihLaw.Findings.Bih0223
