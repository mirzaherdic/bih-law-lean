import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3091: money aid for the serious illness of a family member when a relative employed by the canton has had it: due (SBK law on pay and fees čl. 34 st. 3) vs refused (SBK decree on allowances čl. 7 tač. f)

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25) and Uredba o
naknadama koje nemaju karakter plate i dodatku na platu (2/26). Formalized in MH-2131.

The texts.
* Law čl. 34 st. 3: 'U slučaju ozljede na radu ili teške bolesti državnog službenika ili namještenika ili člana njegove uže porodice
  isplaćuje se jednokratna novčana pomoć.' St. 4 leaves the Government 'iznos i način ostvarivanja'.
* Law čl. 35 st. 5, on a death: 'Ako u organu državne službe istog nivoa vlasti rade dva člana ili više članova porodice, troškovi ukopa iz
  stava (3) isplaćuju se samo jednom zaposlenom članu porodice.'
* Decree čl. 7: 'Za ostvarivanje prava na naknadu na osnovu invalidnosti, ozljede na radu ili teške bolesti …, trebaju biti ispunjeni sljedeći
  uslovi: … f) da nijedan član uže porodice koji je zaposlen u kantonalnim organima nije ostvario pravo na naknadu po istom osnovu'.

Readings the proof rests on. All are inferences; the other reading of each is a control.
* Each civil servant and employee has the right: 'Državni službenik i namještenik imaju pravo na naknade utvrđene odredbama članova od 25. do
  38.' (law čl. 24), and where the law wants one payment for the family it says so, for funeral costs only (čl. 35 st. 5). The other reading:
  'jednokratna pomoć' is one aid for one case of illness, however many relatives are employed (`no_collision_if_once_for_case`).
* 'Način ostvarivanja' does not cover conditions of the right: the law names the two apart (čl. 15, 38 st. 2, 41)
  (`no_collision_if_conditions_left_to_decree`).
* 'Po istom osnovu' means the same illness of the same person.

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3091

open BihLaw

/-- A request by a civil servant or employee of a cantonal body for the aid for the serious illness of a member of the immediate family. -/
structure Case where
  /-- a 'teška bolest' of a member of the applicant's immediate family -/
  seriousIllness : Bool
  /-- requested in time and proved as decree čl. 6, 7 tač. a to d and 8 ask -/
  requestedAndProved : Bool
  /-- the applicant was already paid the aid for this illness -/
  paidToApplicant : Bool
  /-- another member of the immediate family, employed in the cantonal bodies, was paid the aid for this illness -/
  paidToRelative : Bool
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
    gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 7 tač. f" }

/-- Law čl. 34 st. 3 (quoted above). Conditions encoded: a serious illness of a member of the immediate family; not yet paid to this civil
servant or employee ('jednokratna'); requested and proved as the decree asks (its 'način ostvarivanja', st. 4); funds in the budget (čl. 3
tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 34 st. 3", enacted := 20251204,
    scope := fun c => c.seriousIllness = true ∧ c.paidToApplicant = false ∧ c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 7 tač. f (quoted above). Conditions encoded: the aid is asked for a serious illness; a member of the immediate family employed
in the cantonal bodies has had it on the same ground. Compliant: the aid is not paid. -/
def refusedAfterRelative : Norm Case Bool :=
  { source := decreeSrc, enacted := 20260119,
    scope := fun c => c.seriousIllness = true ∧ c.paidToRelative = true,
    deontic := .duty fun _ paid => paid = false }

/-- Both parents work in cantonal bodies; their child falls seriously ill; one has had the aid and the other asks for it. -/
def secondParent : Case :=
  { seriousIllness := true, requestedAndProved := true, paidToApplicant := false, paidToRelative := true, funds := true }

/-- The witness in words: both parents work in cantonal bodies and their child has a malignant disease. One parent was paid the aid; the other
asks for it in time and with the papers. The law gives the aid to a civil servant or employee whose family member is seriously ill; the decree
refuses it because the first parent has had it. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict aidDue refusedAfterRelative :=
  ⟨secondParent,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings not taken -/

/-- 'Jednokratna novčana pomoć' read as one aid for one case of illness, whoever of the family receives it. -/
def onceForCase : Exception Case :=
  { source := lawSrc "čl. 34 st. 3", holds := fun c => c.paidToRelative = true }

theorem no_collision_if_once_for_case (c : Case) :
    ¬ Collide { aidDue with exceptions := [onceForCase] } refusedAfterRelative c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.2

/-- Čl. 34 st. 4 read as leaving conditions of the right to the decree. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 34 st. 4", holds := refusedAfterRelative.scope }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedAfterRelative c :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih3091
