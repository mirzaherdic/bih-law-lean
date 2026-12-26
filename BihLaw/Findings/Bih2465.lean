import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2465 (rejected): the rulebook's duty to withhold a fine as long as imposed (čl. 80) ends where its own čl. 77 has the execution time-barred, exactly where the law does (Zakon o Upravi za indirektno oporezivanje čl. 62 st. 5)

Formalized in MH-1850.

Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20; "P"):
* čl. 80: 'Disciplinska mjera novčana kazna izvršava se obustavom od neto mjesečne plate zaposlenog u visini i trajanju kako je mjera izrečena.'
* čl. 77: 'Zastara za izvršenje disciplinske mjere nastupa po isteku roka od dva mjeseca od dana konačnosti odluke kojom je izrečena.'

Zakon o Upravi za indirektno oporezivanje (89/05; "ZU") čl. 62 st. 5: 'Zastarjelost za izvršenje disciplinske mjere nastupa po isteku roka od dva mjeseca od dana konačnosti odluke kojom je mjera izrečena.'

P čl. 77 stands for every measure, in the words of the law. It limits the ways of execution of čl. 79 to 81 and is written as an exception to čl. 80. Whatever the two months mean, they mean the same in both
acts, on each of the two readings:
* `startBy`: the execution must begin within two months; a fine begun in time runs to its end;
* `completeBy`: no deduction may be made after two months.

So where the law bars a deduction, the rulebook orders none. What is left of the matter, that the law allows a fine of up to six months (čl. 60 st. 2 tač. a) and may bar its execution after two, lies inside the
law: BIH-2455 (rejected in MH-1847 on the reading `startBy`).

Conduct: whether the deduction in question is made.
-/

namespace BihLaw.Findings.Bih2465

/-- What the two months limit. -/
inductive Reading where
  | startBy
  | completeBy
  deriving Repr, DecidableEq

/-- One monthly deduction of a final disciplinary fine. -/
structure Deduction where
  /-- The deduction is one of the months for which the fine was imposed. -/
  withinImposed : Bool
  /-- Days from the day the decision became final to the first deduction. -/
  firstDay : Nat
  /-- Days from the day the decision became final to this deduction. -/
  day : Nat
  deriving Repr

/-- The execution is time-barred for this deduction (two months as 60 days). The words of P čl. 77 and ZU čl. 62 st. 5 are the same, so one definition serves both. -/
def Barred : Reading → Deduction → Prop
  | .startBy, d => 60 < d.firstDay
  | .completeBy, d => 60 < d.day

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

/-- P čl. 80: every deduction of the imposed time is made, except where čl. 77 has the execution time-barred. -/
def withholdAsImposed (r : Reading) : Norm Deduction Bool :=
  { source := rulebookSource "čl. 80"
    scope := fun d => d.withinImposed = true
    exceptions := [{ source := rulebookSource "čl. 77", holds := Barred r }]
    deontic := .duty fun _ made => made = true }

/-- ZU čl. 62 st. 5: a time-barred measure is not executed. -/
def timeBarred (r : Reading) : Norm Deduction Bool :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
                gazette := "Službeni glasnik BiH 89/05", article := "čl. 62 st. 5" }
    scope := Barred r
    deontic := .duty fun _ made => made = false }

/-- On either reading, no deduction is both ordered by the rulebook and barred by the law. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (withholdAsImposed r) (timeBarred r) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- Control: without P čl. 77, on the reading `completeBy`, the third month's deduction would be ordered and barred. The rejection rests on čl. 77. -/
theorem collide_without_77 :
    ∃ d, Collide { withholdAsImposed .completeBy with exceptions := [] } (timeBarred .completeBy) d := by
  refine ⟨⟨true, 15, 75⟩, Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show 60 < 75
    decide
  · intro c ⟨h₁, h₂⟩
    have h₁' : c = true := h₁
    have h₂' : c = false := h₂
    rw [h₁'] at h₂'
    cases h₂'

end BihLaw.Findings.Bih2465
