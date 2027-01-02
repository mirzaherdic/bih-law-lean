import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3243: money aid for the severe illness or disability of a close family member whose extra costs another person bears: due to the police officer (SBK police pay law čl. 16 st. 1, 3) vs only with a statement of bearing them (SBK decree on police allowances čl. 19 tač. g)

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; čl. 16
as replaced by 8/26 čl. 2, in force 4. 8. 2026) and Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika
Srednjobosanskog kantona (13/26). Formalized in MH-2238; the twin for civil servants and employees is BIH-3092.

The texts.
* Law čl. 16 st. 1: 'U slučaju teške invalidnosti policijskog službenika ili člana njegove uže porodice, isplaćuje se jednokratna novčana pomoć.' St. 3: 'U
  slučaju ozljede na radu ili teške bolesti policijskog službenika ili člana njegove uže porodice isplaćuje se jednokratna novčana pomoć.' St. 2 and 4:
  'Iznos i način ostvarivanja naknade … utvrđuje uredbom Vlada Kantona, u skladu s Kolektivnim ugovorom.'
* Law čl. 16 st. 5: 'Članom uže porodice policijskog službenika u smislu stava (1) ovog člana smatraju se: … c) roditelji (otac, majka, očuh, maćeha i
  usvojitelji)', with no common household and no support. It defines the family for st. 1 only, so the witness is a severe disability; for st. 3 the law has
  no definition of its own (`conflict_illness`).
* Decree čl. 19: 'Za ostvarivanje prava na naknadu na osnovu invalidnosti, povrede na radu ili teške bolesti …, trebaju biti ispunjeni sljedeći uslovi: …
  g) da policijski službenik da izjavu, ovjerenu kod nadležnog organa, da on snosi dodatne troškove na osnovu teške bolesti, invalidnosti i smrti člana uže
  porodice.'

Readings the proof rests on.
* The statement is a condition of the right, not a form: whoever does not bear the costs cannot truthfully give it (as in BIH-1669).
* 'Način ostvarivanja' (law čl. 16 st. 2, 4) does not cover conditions of the right: where the law leaves conditions to the Government it says so ('Uvjeti za
  ostvarivanje naknade … i iznos naknade', čl. 27 st. 2). Against: the heading of čl. 31 is 'Propis o uvjetima i postupku ostvarivanja naknada', though
  its text has only 'o načinu ostvarivanja prava' and the amount. Both paragraphs of čl. 16 also bind the decree to the collective agreement, whose čl. 48
  has no such limit (`no_collision_if_conditions_left_to_decree`).
* The aid is not tied to costs: čl. 16 names none, where čl. 20 writes 'naknada za troškove ukopa' and čl. 23 'naknadu za troškove prijevoza'. Until 8/26 the
  law gave the aid for parents only 'ako žive u zajedničkom domaćinstvu koje policijski službenik izdržava' (čl. 16 st. 3 in the text of 5/14); 8/26 left that
  out. An inference; control: `no_collision_if_aid_covers_costs`.

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3243

open BihLaw

/-- A request by a police officer of the canton for the aid for a case of a member of the immediate family. -/
structure Case where
  /-- a 'teška bolest' of the member (law čl. 16 st. 3; decree čl. 7 st. 2) -/
  seriousIllness : Bool
  /-- a 'teška invalidnost' of the member, at least 60% (law čl. 16 st. 1; decree čl. 7 st. 3) -/
  severeDisability : Bool
  /-- requested in time and proved as decree čl. 7, 19 tač. a to d and 20 st. 1 to 5 ask -/
  requestedAndProved : Bool
  /-- the aid was already paid for this case -/
  alreadyPaid : Bool
  /-- the applicant bears the extra costs of the illness or disability -/
  bearsCosts : Bool
  /-- the budget of the canton has funds planned for it (law čl. 4 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

def decreeSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 13/26", article := "čl. 19 tač. g" }

/-- Law čl. 16 st. 1 and 3 (quoted above). Conditions encoded: a serious illness or severe disability of a member of the immediate family; not
yet paid for this case ('jednokratna'); requested and proved as the decree asks (its 'način ostvarivanja', st. 2, 4); funds in the budget (čl. 4
tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 16 st. 1, 3", enacted := 20260804,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.alreadyPaid = false ∧
      c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 19 tač. g (quoted above). Conditions encoded: the aid is asked for an illness or disability of a family member; the applicant does
not bear the extra costs, so cannot truthfully give the statement. Compliant: the aid is not paid. -/
def refusedWithoutCosts : Norm Case Bool :=
  { source := decreeSrc, enacted := 20261030,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.bearsCosts = false,
    deontic := .duty fun _ paid => paid = false }

/-- The officer's mother becomes severely disabled; the officer's brother, who does not work for the canton, pays the extra costs. -/
def brotherPays : Case :=
  { seriousIllness := false, severeDisability := true, requestedAndProved := true, alreadyPaid := false, bearsCosts := false, funds := true }

/-- The same with a severe illness of the mother. -/
def brotherPaysIllness : Case :=
  { brotherPays with seriousIllness := true, severeDisability := false }

/-- The witness in words: a police officer's mother lives in another town on her own pension and in December 2026 is found to be 90% disabled. A
brother who does not work for the canton pays the extra costs, so the officer cannot truthfully state that he or she bears them. The law pays the aid
for the severe disability of a member of the immediate family, parents included; the decree makes the statement a condition, so the request is refused.
A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict aidDue refusedWithoutCosts :=
  ⟨brotherPays,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The two also collide for the severe illness of the mother (st. 3). -/
theorem conflict_illness : Collide aidDue refusedWithoutCosts brotherPaysIllness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-! ## Controls -/

/-- The aid of čl. 16 read as help with costs, so due only to whoever bears them. -/
def noCosts : Exception Case :=
  { source := lawSrc "čl. 16 st. 1, 3", holds := fun c => c.bearsCosts = false }

theorem no_collision_if_aid_covers_costs (c : Case) :
    ¬ Collide { aidDue with exceptions := [noCosts] } refusedWithoutCosts c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.2

/-- Čl. 16 st. 2 and 4 read as leaving conditions of the right to the decree. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 16 st. 2, 4", holds := refusedWithoutCosts.scope }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedWithoutCosts c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- For an applicant who bears the costs the two never collide. -/
theorem no_collision_with_costs (c : Case) (h : c.bearsCosts = true) : ¬ Collide aidDue refusedWithoutCosts c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3243
