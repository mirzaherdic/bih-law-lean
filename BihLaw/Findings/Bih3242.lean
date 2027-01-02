import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3242: money aid for the severe illness or disability of a family member when a relative employed by the canton has had it: due to the police officer (SBK police pay law čl. 16 st. 1, 3) vs refused (SBK decree on police allowances čl. 19 tač. f)

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; čl. 16
as replaced by 8/26 čl. 2, in force 4. 8. 2026) and Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika
Srednjobosanskog kantona (13/26). Formalized in MH-2238; the twin for civil servants and employees is BIH-3091.

The texts.
* Law čl. 16 st. 1: 'U slučaju teške invalidnosti policijskog službenika ili člana njegove uže porodice, isplaćuje se jednokratna novčana pomoć.' St. 3: 'U
  slučaju ozljede na radu ili teške bolesti policijskog službenika ili člana njegove uže porodice isplaćuje se jednokratna novčana pomoć.' St. 2 and 4:
  'Iznos i način ostvarivanja naknade … utvrđuje uredbom Vlada Kantona, u skladu s Kolektivnim ugovorom.'
* Law čl. 20, last paragraph, on a death: 'Ako u organu državne službe istog nivoa vlasti rade dva člana ili više članova porodice, troškovi ukopa iz stava
  (3) isplaćuju se samo jednom zaposlenom članu porodice.'
* Decree čl. 19: 'Za ostvarivanje prava na naknadu na osnovu invalidnosti, povrede na radu ili teške bolesti …, trebaju biti ispunjeni sljedeći uslovi: …
  f) da nijedan član uže porodice koji je zaposlen u kantonalnim organima nije ostvario pravo na naknadu po istom osnovu'.

Readings the proof rests on. All are inferences; the other reading of each is a control.
* Each police officer has the right: 'Policijski službenik ima pravo na naknade utvrđene u odredbama članova od 14. do 28.' (law čl. 13), and where the law
  wants one payment for the family it says so, for funeral costs only (čl. 20). 8/26 wrote both articles at once. The other reading: 'jednokratna pomoć' is
  one aid for one case, however many relatives are employed (`no_collision_if_once_for_case`).
* 'Način ostvarivanja' (law čl. 16 st. 2, 4) does not cover conditions of the right: where the law leaves conditions to the Government it says so ('Uvjeti za
  ostvarivanje naknade … i iznos naknade', čl. 27 st. 2). Against: the heading of čl. 31 is 'Propis o uvjetima i postupku ostvarivanja naknada', though
  its text has only 'o načinu ostvarivanja prava' and the amount. Both paragraphs of čl. 16 also bind the decree to the collective agreement, whose čl. 48
  has no such limit (`no_collision_if_conditions_left_to_decree`).
* 'Po istom osnovu' means the same illness or disability of the same person.

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3242

open BihLaw

/-- A request by a police officer of the canton for the aid for the severe illness or disability of a member of the immediate family. -/
structure Case where
  /-- a 'teška bolest' of a member of the applicant's immediate family (decree čl. 7 st. 2) -/
  seriousIllness : Bool
  /-- a 'teška invalidnost' of that member, at least 60% (decree čl. 7 st. 3) -/
  severeDisability : Bool
  /-- requested in time and proved as decree čl. 7, 19 tač. a to d and 20 st. 1 to 5 ask -/
  requestedAndProved : Bool
  /-- the applicant was already paid the aid for this case -/
  paidToApplicant : Bool
  /-- another member of the immediate family, employed in the cantonal bodies, was paid the aid for this case -/
  paidToRelative : Bool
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
    gazette := "Službene novine Srednjobosanskog kantona 13/26", article := "čl. 19 tač. f" }

/-- Law čl. 16 st. 1 and 3 (quoted above). Conditions encoded: a severe illness or disability of a member of the immediate family; not yet paid to this
police officer ('jednokratna'); requested and proved as the decree asks (its 'način ostvarivanja', st. 2, 4); funds in the budget (čl. 4
tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 16 st. 1, 3", enacted := 20260804,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.paidToApplicant = false ∧ c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 19 tač. f (quoted above). Conditions encoded: the aid is asked for a severe illness or disability; a member of the immediate family employed
in the cantonal bodies has had it on the same ground. Compliant: the aid is not paid. -/
def refusedAfterRelative : Norm Case Bool :=
  { source := decreeSrc, enacted := 20261030,
    scope := fun c => (c.seriousIllness = true ∨ c.severeDisability = true) ∧ c.paidToRelative = true,
    deontic := .duty fun _ paid => paid = false }

/-- Two police officers of the canton are married; their child falls severely ill in December 2026; one has had the aid and the other asks for it. -/
def secondParent : Case :=
  { seriousIllness := true, severeDisability := false, requestedAndProved := true, paidToApplicant := false, paidToRelative := true, funds := true }

/-- The witness in words: two police officers of the canton are married and in December 2026 their child has a malignant
disease. One parent was paid the aid; the other asks for it in time and with the papers. The law gives the aid to a police officer whose family member is severely ill; the decree
refuses it because the first parent has had it. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict aidDue refusedAfterRelative :=
  ⟨secondParent,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings not taken -/

/-- 'Jednokratna novčana pomoć' read as one aid for one case, whoever of the family receives it. -/
def onceForCase : Exception Case :=
  { source := lawSrc "čl. 16 st. 1, 3", holds := fun c => c.paidToRelative = true }

theorem no_collision_if_once_for_case (c : Case) :
    ¬ Collide { aidDue with exceptions := [onceForCase] } refusedAfterRelative c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.2

/-- Čl. 16 st. 2 and 4 read as leaving conditions of the right to the decree. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 16 st. 2, 4", holds := refusedAfterRelative.scope }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedAfterRelative c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih3242
