import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3551 (rejected): a case before the Constitutional Court of BiH decided without a public hearing (Pravila čl. 46 st. 1, čl. 14 vs Ustav BiH čl. VI st. 2 tač. b)

Decided in MH-2437.

* Pravila čl. 46 st. 1: 'Kada je u postupku pred Ustavnim sudom potrebno neposredno raspraviti pitanje značajno za donošenje odluke, Ustavni sud će u Plenarnoj
  sjednici održati javnu raspravu.' St. 2: the Court decides on the need. Čl. 14: 'Javnost postupka pred Ustavnim sudom isključena je na sjednicama Suda, osim na
  javnoj raspravi.'
* Ustav BiH čl. VI st. 2 tač. b: 'Sud će voditi javne rasprave, a svoje odluke će javno obrazlagati i objavljivati.'

Text: the Rules from the consolidated text 94/14 with 47/23 and 41/24 applied by the project; the Constitution from the Constitutional Court's Bosnian
text, a translation (the English original is not in the corpus).

**What 'Sud će voditi javne rasprave' asks** (`Reading`).
* `hearingsArePublic`, taken: the hearings the Court holds are public. The sentence names no case in which one has to be held and does not say 'u svakom
  predmetu'; its second half does have an object that takes in every decision ('svoje odluke'), the first has none. Tač. b leaves the rules of procedure to
  the Court, and so when a hearing is needed.
* `inEveryCase`: every case needs a hearing. Then the permission of čl. 46, itself only an inference from its condition, would collide
  (`conflict_if_in_every_case`).
Read as a task of the Court to hold public hearings at all, without saying in which cases, the sentence is met as well: čl. 46 st. 1 has them held where needed.
The choice is an inference from the words.
-/

namespace BihLaw.Findings.Bih3551

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- A provision of the Constitution of BiH. -/
def constitution (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution,
    act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article }

/-- A case before the Court. -/
structure Case where
  /-- The Court finds that a question important for the decision has to be debated directly (čl. 46 st. 1, 2). -/
  needsDebate : Bool
  deriving Repr, DecidableEq

inductive Hearing where
  | none
  | openToPublic
  | closed
  deriving Repr, DecidableEq

/-- Pravila čl. 46 st. 1 a contrario, with čl. 14 (quoted above). Condition encoded: no question needs direct debate. Allowed: to decide without a hearing. -/
def withoutHearing : Norm Case Hearing :=
  { source := rules "čl. 46 st. 1, čl. 14"
    scope := fun c => c.needsDebate = false
    deontic := .permission fun _ h => h = .none }

inductive Reading where
  | hearingsArePublic
  | inEveryCase
  deriving Repr, DecidableEq

/-- Ustav BiH čl. VI st. 2 tač. b, first half of the second sentence (quoted above). No conditions. -/
def publicHearings (r : Reading) : Norm Case Hearing :=
  { source := constitution "čl. VI st. 2 tač. b"
    scope := fun _ => True
    deontic := .duty fun _ h => match r with
      | .hearingsArePublic => h ≠ .closed
      | .inEveryCase => h = .openToPublic }

/-- On the reading taken a case decided without a hearing breaks nothing: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict withoutHearing (publicHearings .hearingsArePublic) := by
  rintro ⟨_, ⟨_, _, h, hp, hn⟩, _⟩
  exact hn fun hc => absurd (Eq.trans (Eq.symm hp) hc) (by decide)

/-- Control: if every case needed a public hearing, a dispute decided on the file would collide. -/
theorem conflict_if_in_every_case : GenuineConflict withoutHearing (publicHearings .inEveryCase) :=
  ⟨{ needsDebate := false }, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, .none, rfl,
    fun h => absurd h (by decide)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3551
