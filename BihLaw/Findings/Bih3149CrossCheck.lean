import BihLaw.Defeasible

/-!
# BIH-3149, second formalization (MH-2396)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 11 st. 1 tač. z is met by a
constant source of income **or** by reliable proof of the financial means for one's own support; the rulebook on
evidence, čl. 6, lets the applicant prove either limb only by employment or another constant source of income.
-/

namespace BihLaw.Findings.Bih3149CrossCheck

/-- The ground of the request (Zakon o državljanstvu Republike Srpske). -/
inductive Ground where
  /-- Čl. 11. -/
  | naturalisation
  /-- Čl. 13: returned emigrants, their descendants and spouses, "uz ispunjavanje uslova iz člana 11." -/
  | emigrant
  /-- Čl. 28: acquisition again, on the conditions of čl. 11 but for st. 1 t. a) and b). -/
  | again
  /-- Čl. 17: special interest, without the conditions of čl. 11 t. a), b) and đ) only. -/
  | specialInterest
  /-- Čl. 16: a stateless person or refugee. -/
  | statelessOrRefugee
  /-- Čl. 12: the spouse of a citizen, whose conditions are listed there and are not those of čl. 11. -/
  | spouse
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article := article }

/-- The requests for which the means of tač. z are a condition. Čl. 16 st. 1 waives it ("bez ispunjavanja uslova iz
člana 11. stav 1. t. b), v), đ), z) i i)"); čl. 12 does not have it. -/
def Ground.NeedsMeans : Ground → Prop
  | .statelessOrRefugee | .spouse => False
  | _ => True

/-- One applicant. -/
structure Situation where
  ground : Ground
  /-- Savings the applicant holds, in KM. -/
  savings : Nat
  /-- The applicant has a job or another constant source of income. -/
  constantIncome : Bool
  deriving Repr, DecidableEq

/-- The document the applicant proves the condition with. -/
inductive Evidence where
  /-- 'потврда о радном односу и висини плате' -/
  | employment
  /-- 'доказ о другим сталним изворима прихода' (a pension, a rent) -/
  | otherConstantIncome
  /-- A bank's statement of the applicant's savings. -/
  | savingsStatement
  deriving Repr, DecidableEq

/-- "pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje": whether the applicant's savings and their proof
are enough for this is for the ministry to judge; no text gives an amount or a kind of document. -/
def reliableProof : OpenTerm Situation :=
  { term := "pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := law "čl. 11 st. 1 tač. z"
    decidedBy := "Ministarstvo uprave i lokalne samouprave Republike Srpske (čl. 31 st. 1)"
    why := "The law gives no amount and no kind of document." }

/-- Čl. 11 st. 1 tač. z: "da ima obezbijeđen stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju
da obezbijedi pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje". The two limbs are joined by 'ili', and the
second does not ask for income. It allows the applicant whose savings are such means to prove them as savings. -/
def bySavings : Norm Situation Evidence :=
  { source := law "čl. 11 st. 1 tač. z"
    enacted := 20140719
    scope := fun s => s.ground.NeedsMeans ∧ 0 < s.savings ∧ reliableProof.Holds s
    deontic := .permission fun _ c => c = .savingsStatement }

/-- Rulebook čl. 6: "Доказ да има обезбијеђен стални извор прихода у износу који омогућава егзистенцију или да је у стању
да обезбиједи поуздан доказ о финансијским изворима за сопствено издржавање, странац обезбјеђује потврдом о радном односу
и висини плате или доказом о другим сталним изворима прихода." It names both limbs of tač. z and gives two kinds of
proof for them, with no 'и сл.' or other opening. `wide` is the reading not taken: savings pass as a constant source. -/
def onlyIncome (wide : Bool) : Norm Situation Evidence :=
  { source := rulebook "čl. 6"
    enacted := 20141007
    scope := fun s => s.ground.NeedsMeans
    deontic := .duty fun _ c => c = .employment ∨ c = .otherConstantIncome ∨ (wide = true ∧ c = .savingsStatement) }

theorem unsettled (w : Bool) : ¬ Settled bySavings (onlyIncome w) ∧ ¬ Settled (onlyIncome w) bySavings :=
  unsettled_of_rank_ne (by simp [bySavings, onlyIncome, law, rulebook]) (fun h => h) (fun h => h)

/-- A foreigner under čl. 11 with 200.000 KM saved and no income. -/
def witness : Situation := { ground := .naturalisation, savings := 200000, constantIncome := false }

/-- Every applicant with savings that the ministry finds to be such means. -/
theorem genuineAt (s : Situation) (hg : s.ground.NeedsMeans) (hs : 0 < s.savings) (h : reliableProof.Holds s) :
    GenuineConflictAt bySavings (onlyIncome false) s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hg, hs, h⟩, Norm.applies_of_no_exceptions rfl hg,
    .savingsStatement, rfl, by simp⟩, unsettled false⟩

/-- **BIH-3149.** The witness lives on savings of 200.000 KM and has no income. If the ministry finds the bank's statement
reliable proof of the means for their support, tač. z is met; čl. 6 accepts no proof this applicant can give. -/
theorem conflict (h : Determined [reliableProof] witness) : GenuineConflict bySavings (onlyIncome false) :=
  ⟨witness, genuineAt witness trivial (by decide) (h _ (by simp))⟩

/-- Control: if savings passed as 'други стални извори прихода', nothing would collide. Savings are a sum already held,
not a recurring income, and the law itself sets them beside the 'stalni izvor prihoda'. -/
theorem no_collision_if_savings_count (s : Situation) : ¬ Collide bySavings (onlyIncome true) s := by
  rintro ⟨_, _, c, hc, hn⟩
  exact hn (Or.inr (Or.inr ⟨rfl, hc⟩))

end BihLaw.Findings.Bih3149CrossCheck
