import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1147, cross-check (MH-1232)

Second formalization, written without reading `BihLaw.Findings.Bih1147` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1232 and the texts in `corpus/`.

**The texts.**

* Canton čl. 20 st. 1: "… predškolski odgoj djece s teškoćama u psiho-fizičkom razvoju može se izvoditi po posebnim programima i
  metodama rada u sklopu redovitoga dječjeg vrtića ili u dječjim vrtićima za djecu s posebnim potrebama predškolske dobi." St. 2: a
  commission determines the kind and degree of the difficulty and the need for preschool education.
* State čl. 12 st. 1: "Djeca s posebnim potrebama uključuju se u predškolske ustanove prema programima koji su prilagođeni njihovim
  individualnim potrebama." Čl. 20: "U slučajevima kada se za djecu predškolskog uzrasta s posebnim potrebama ne može organizirati
  odgojnoobrazovni rad u predškolskoj ustanovi, taj rad može se djelimično ili u potpunosti obavljati u posebnim predškolskim
  odgojno-obrazovnim ustanovama."

**Readings.**

* Čl. 20 of the state law sets 'predškolska ustanova' against 'posebna predškolska odgojno-obrazovna ustanova', so čl. 12 st. 1
  means the regular one, and čl. 12 st. 2 asks for integration programmes. Inclusion is the rule; čl. 20 is its exception, and it
  would have no use if the special institution were open in every case.
* The canton's 'dječji vrtići za djecu s posebnim potrebama' are those special institutions, and its children with difficulties in
  development are children with special needs (canton čl. 17 st. 1 tač. 2 a).
* The canton gives the two places as equal alternatives. The commission of st. 2 decides on the difficulty and the need for
  preschool education, not on whether a regular kindergarten can take the child; its finding is a condition here.
* Whether the work 'ne može organizirati' in the regular kindergarten is read generously: the exception holds whenever a suited
  programme, staff or a place is missing. The witness has all three, so that no body's assessment is left.
-/

namespace BihLaw.Findings.Bih1147CrossCheck

open BihLaw

/-- The cantonal law, in force since 15. 8. 2000 (čl. 92; published 7. 8. 2000). -/
def kanton (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := article }

/-- The state framework law, in force since 21. 11. 2007 (čl. 55; published 20. 11. 2007). -/
def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article := article }

/-- Where the preschool education of the child is given. -/
inductive Mjesto where
  | redovita
  /-- partly in a special institution -/
  | djelimicnoPosebna
  | posebna
  deriving Repr, DecidableEq

structure Situation where
  predskolskaDob : Bool
  /-- difficulties in psycho-physical development, which are special needs -/
  teskoce : Bool
  /-- special needs of another kind -/
  drugePosebnePotrebe : Bool
  /-- the commission of canton čl. 20 st. 2 determined the difficulty and the need -/
  nalazPovjerenstva : Bool
  /-- a regular institution has a programme suited to the child, … -/
  prilagodenProgram : Bool
  /-- … the staff for it … -/
  osoblje : Bool
  /-- … and a place -/
  slobodnoMjesto : Bool
  dan : Nat

/-- The educational work can be organised in a regular institution. -/
def MozeRedovito (s : Situation) : Prop :=
  s.prilagodenProgram = true ∧ s.osoblje = true ∧ s.slobodnoMjesto = true

/-- Canton čl. 20 st. 1: the work may be done in a regular kindergarten or in one for children with special needs. -/
def dopusta : Norm Situation Mjesto where
  source := kanton "čl. 20 st. 1"
  enacted := 20000815
  scope s := s.predskolskaDob = true ∧ s.teskoce = true ∧ s.nalazPovjerenstva = true ∧ 20000815 ≤ s.dan
  deontic := .permission fun _ c => c = .redovita ∨ c = .posebna

/-- State čl. 12 st. 1: children with special needs are included in (regular) preschool institutions; čl. 20 is the exception. -/
def trazi : Norm Situation Mjesto where
  source := okvirni "čl. 12 st. 1"
  enacted := 20071121
  scope s := s.predskolskaDob = true ∧ (s.teskoce = true ∨ s.drugePosebnePotrebe = true) ∧ 20071121 ≤ s.dan
  exceptions := [ { source := okvirni "čl. 20", holds := fun s => ¬ MozeRedovito s } ]
  deontic := .duty fun _ c => c = .redovita

/-- A child with a determined difficulty in 2026, for whom a regular kindergarten has a suited programme, staff and a place. -/
def slucaj : Situation := ⟨true, true, false, true, true, true, true, 20261224⟩

/-- In `slucaj` the canton allows the special kindergarten; the state law, whose exception does not hold, asks for the regular one.
Different legal orders, no yielding clause. -/
theorem conflict : GenuineConflict dopusta trazi := by
  refine ⟨slucaj, ⟨⟨by simp [dopusta, slucaj], by simp [dopusta]⟩,
    ⟨by simp [trazi, slucaj], by simp [trazi, slucaj, MozeRedovito]⟩, .posebna, Or.inr rfl, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro h; cases h
  · simp [dopusta, trazi, kanton, okvirni]

/-- Control: where the regular institution cannot organise the work, nothing collides. -/
theorem nemoguce_bez_sukoba {s : Situation} (h : ¬ MozeRedovito s) : ¬ GenuineConflictAt dopusta trazi s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih1147CrossCheck
