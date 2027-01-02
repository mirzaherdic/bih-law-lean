import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3092: money aid for the serious illness or severe disability of a close family member whose extra costs another person bears: due (SBK law on pay and fees čl. 34 st. 1, 3) vs only with a statement of bearing them (SBK decree on allowances čl. 7 tač. g)

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25) and Uredba o
naknadama koje nemaju karakter plate i dodatku na platu (2/26). Formalized in MH-2131.

The texts.
* Law čl. 34 st. 1: 'U slučaju teške invalidnosti, državnog službenika ili namještenika ili člana njegove uže porodice, isplaćuje se
  jednokratna novčana pomoć.' St. 3 says the same 'u slučaju ozljede na radu ili teške bolesti'. St. 2 and 4 leave the Government 'iznos i
  način ostvarivanja'.
* Law čl. 35 st. 2 counts 'roditelji (otac, majka, očuh, maćeha i usvojitelji)' in the immediate family, with no common household.
* Decree čl. 7: 'Za ostvarivanje prava na naknadu na osnovu invalidnosti, ozljede na radu ili teške bolesti …, trebaju biti ispunjeni sljedeći
  uslovi: … g) da državni službenik ili namještenik da izjavu, ovjerenu kod nadležnog organa, da on snosi dodatne troškove na osnovu teške
  bolesti, invalidnosti i smrti člana uže porodice.'

Readings the proof rests on.
* The statement is a condition of the right, not a form: whoever does not bear the costs cannot truthfully give it (as in BIH-1669).
* 'Način ostvarivanja' does not cover conditions of the right: the law names the two apart (čl. 15, 38 st. 2, 41). An inference; control:
  `no_collision_if_conditions_left_to_decree`.
* The aid of čl. 34 is not tied to costs: the article names none, where čl. 35 st. 1 writes 'naknada za troškove ukopa' and čl. 33 'naknadu
  troškova'. An inference; control: `no_collision_if_aid_covers_costs`.
* A parent is of the 'uža porodica' of čl. 34 too, though čl. 35 st. 2 defines the term 'u smislu stava (1) ovog člana': neither act defines it
  otherwise.

Left out: the payment on a death. The opening words of decree čl. 7 do not name it, and the law calls it compensation for funeral costs.

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3092

open BihLaw

/-- A request by a civil servant or employee of a cantonal body for the aid for a case of a member of the immediate family. -/
structure Case where
  /-- a 'teška bolest' of the member (law čl. 34 st. 3) -/
  seriousIllness : Bool
  /-- a 'teška invalidnost' of the member (law čl. 34 st. 1) -/
  severeDisability : Bool
  /-- requested in time and proved as decree čl. 6, 7 tač. a to d and 8 ask -/
  requestedAndProved : Bool
  /-- the aid was already paid for this case -/
  alreadyPaid : Bool
  /-- the applicant bears the extra costs of the illness or disability -/
  bearsCosts : Bool
  /-- the budget of the canton has funds planned for it (law čl. 3 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

def decreeSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o naknadama koje nemaju karakter plate i dodatku na platu",
    gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 7 tač. g" }

/-- Law čl. 34 st. 1 and 3 (quoted above). Conditions encoded: a serious illness or severe disability of a member of the immediate family; not
yet paid for this case ('jednokratna'); requested and proved as the decree asks (its 'način ostvarivanja', st. 2, 4); funds in the budget (čl. 3
tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 34 st. 1, 3", enacted := 20251204,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.alreadyPaid = false ∧
      c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 7 tač. g (quoted above). Conditions encoded: the aid is asked for an illness or disability of a family member; the applicant does
not bear the extra costs, so cannot truthfully give the statement. Compliant: the aid is not paid. -/
def refusedWithoutCosts : Norm Case Bool :=
  { source := decreeSrc, enacted := 20260119,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.bearsCosts = false,
    deontic := .duty fun _ paid => paid = false }

/-- The employee's mother falls seriously ill; the employee's brother, who does not work for the canton, pays the extra costs. -/
def brotherPays : Case :=
  { seriousIllness := true, severeDisability := false, requestedAndProved := true, alreadyPaid := false, bearsCosts := false, funds := true }

/-- The witness in words: an employee's mother lives in another town and falls seriously ill. A brother who does not work for the canton pays the
extra costs, so the employee cannot truthfully state that he or she bears them. The law pays the aid for the serious illness of a member of the
immediate family; the decree makes the statement a condition, so the request is refused. A bylaw against its law, and no clause by which either
gives way. -/
theorem conflict : GenuineConflict aidDue refusedWithoutCosts :=
  ⟨brotherPays,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The aid of čl. 34 read as help with costs, so due only to whoever bears them. -/
def noCosts : Exception Case :=
  { source := lawSrc "čl. 34 st. 1, 3", holds := fun c => c.bearsCosts = false }

theorem no_collision_if_aid_covers_costs (c : Case) :
    ¬ Collide { aidDue with exceptions := [noCosts] } refusedWithoutCosts c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.2

/-- Čl. 34 st. 2 and 4 read as leaving conditions of the right to the decree. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 34 st. 2, 4", holds := refusedWithoutCosts.scope }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedWithoutCosts c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- For an applicant who bears the costs the two never collide. -/
theorem no_collision_with_costs (c : Case) (h : c.bearsCosts = true) : ¬ Collide aidDue refusedWithoutCosts c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3092
