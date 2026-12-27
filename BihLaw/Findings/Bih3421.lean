import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3421 (rejected): security that does not ensure payment: the customs authority may refuse it (state Zakon o carinskoj politici u BiH čl. 219 st. 3, 220 st. 2) vs must refuse it (čl. 221 st. 3)

Decided in MH-2411: no genuine conflict. Službeni glasnik BiH 58/15, no amendments.

**The reading taken: 'može odbiti' allows the refusal and nothing else.** A person who must give security chooses freely between a deposit and a guarantee
(čl. 220 st. 1, čl. 217); čl. 219 st. 3 and čl. 220 st. 2 let the authority refuse the choice on their grounds. They do not say that it may accept what
another article tells it to refuse. For the forms that the implementing regulation adds, the leave to accept stands in čl. 221 st. 2, and only 'ako se njime
na isti način osigurava plaćanje carinskog duga'; st. 3 orders the refusal where that is missing. So refusing honours all of them (`not_genuine`,
`not_genuine_220`). This does not depend on whether čl. 221 st. 3 covers only those other forms, as its heading and st. 1 and 2 suggest, or any security the
debtor proposes (`not_genuine_any_form`). It is an inference from the act's words, not a clause.

**The reading not taken.** 'Može odbiti' leaves a choice, to refuse or to accept, also for another form. The conditions of čl. 219 st. 3 and 221 st. 3 then
cross, nothing in the act ranks the two, and the conflict is genuine (`conflict_if_choice`).
-/

namespace BihLaw.Findings.Bih3421

open BihLaw

/-- A security for a customs debt proposed by the debtor, with what the customs authority has assessed about it ('ako ocijeni'). -/
structure Case where
  /-- A form other than a cash deposit or a guarantee, allowed by the implementing regulation (čl. 221 st. 1); false: a form of čl. 217. -/
  otherForm : Bool
  /-- 'ne osigurava sigurnu naplatu carinskog duga u propisanom roku' (čl. 219 st. 3). -/
  noSafeCollection : Bool
  /-- 'ne omogućava pravilno funkcioniranje predmetnog carinskog postupka' (čl. 220 st. 2). -/
  hampersProcedure : Bool
  /-- 'takvim oblikom ne osigurava plaćanje carinskog duga na isti način' (čl. 221 st. 3). -/
  notSameWay : Bool
  deriving Repr

inductive Answer where
  | refuse
  | accept
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskoj politici u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 58/15", article := article }

/-- Čl. 219 st. 3: 'Carinski organ može odbiti jemca ili predloženi oblik osiguranja ako ocijeni da ne osigurava sigurnu naplatu carinskog duga u propisanom
roku.' Any proposed form ('predloženi oblik osiguranja'), so other forms too: the wider reading of the article, which is headed 'Jemac'. -/
def mayRefuse : Norm Case Answer :=
  { source := src "čl. 219 st. 3"
    scope := fun c => c.noSafeCollection = true
    deontic := .permission fun _ a => a = .refuse }

/-- Čl. 220 st. 2: 'Carinski organ može odbiti predloženi oblik osiguranja ako ocijeni da takvo osiguranje ne omogućava pravilno funkcioniranje predmetnog
carinskog postupka.' -/
def mayRefuse220 : Norm Case Answer :=
  { source := src "čl. 220 st. 2"
    scope := fun c => c.hampersProcedure = true
    deontic := .permission fun _ a => a = .refuse }

/-- Čl. 221 st. 3: 'Carinski organ odbit će osiguranje koje predloži dužnik ako ocijeni da se takvim oblikom ne osigurava plaćanje carinskog duga na isti
način.' 'Takvim oblikom' and 'na isti način' take up st. 2 ('drugi oblik osiguranja ako se njime na isti način osigurava plaćanje'): another form. -/
def mustRefuse : Norm Case Answer :=
  { source := src "čl. 221 st. 3"
    scope := fun c => c.otherForm = true ∧ c.notSameWay = true
    deontic := .duty fun _ a => a = .refuse }

/-- The same paragraph for any security the debtor proposes. -/
def mustRefuseAnyForm : Norm Case Answer := { mustRefuse with scope := fun c => c.notSameWay = true }

/-- The refusal čl. 219 st. 3 allows is what čl. 221 st. 3 orders. -/
theorem not_genuine : ¬ GenuineConflict mayRefuse mustRefuse :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

/-- The same for čl. 220 st. 2. -/
theorem not_genuine_220 : ¬ GenuineConflict mayRefuse220 mustRefuse :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

/-- The same for both, if čl. 221 st. 3 covers every form. -/
theorem not_genuine_any_form :
    ¬ GenuineConflict mayRefuse mustRefuseAnyForm ∧ ¬ GenuineConflict mayRefuse220 mustRefuseAnyForm :=
  ⟨fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha, fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha⟩

/-- Čl. 219 st. 3 read as a choice: the authority may refuse or accept. -/
def refuseOrAccept : Norm Case Answer := { mayRefuse with deontic := .permission fun _ _ => True }

/-- Another form that ensures neither safe collection in time nor payment in the same way. -/
def witness : Case := { otherForm := true, noSafeCollection := true, hampersProcedure := false, notSameWay := true }

/-- A guarantor who does not ensure safe collection. -/
def guarantor : Case := { witness with otherForm := false }

/-- Another form that is safe in time, but not in the same way as a deposit or a guarantee. -/
def safeOtherForm : Case := { witness with noSafeCollection := false }

/-- Control, the reading not taken: the conflict would be genuine. The conditions cross (`guarantor`, `safeOtherForm`), in one act without a clause on
priority. -/
theorem conflict_if_choice : GenuineConflict refuseOrAccept mustRefuse :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .accept, trivial, fun h => Answer.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := guarantor) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := safeOtherForm) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3421
