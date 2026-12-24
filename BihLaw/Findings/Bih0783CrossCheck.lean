import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0783, cross-check (MH-1135)

Second formalization, written without reading `BihLaw.Findings.Bih0783` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1135 and the text in `corpus/` of the Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03, "OZ") and the Zakon o odgoju i obrazovanju u osnovnoj školi of Županija
Zapadnohercegovačka (20/17, 11/24, "ZOŠ").

The OZ binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the schools to "primjenjivati
i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought into line with it. No
clause of either act lets the cantonal rule prevail; the two are of different legal orders.

**Who decides and when.** Under OZ čl. 12 st. 3 only the ministry may exempt a child from the catchment school, in
exceptional cases, where the child's rights need it. Under ZOŠ čl. 45 st. 4 and 5 a municipal or city body approves the
other school 'iz opravdanih razloga'. The witness is a pupil whom that body lets go and the ministry has not exempted,
so the theorem does not depend on whether the case is also 'exceptional'.
-/

namespace BihLaw.Findings.Bih0783CrossCheck

open BihLaw

/-- The public school the pupil attends as a result. -/
inductive Conduct where
  /-- the school of the catchment area the pupil lives in -/
  | catchment
  /-- another public school, outside that area -/
  | other
  deriving DecidableEq, Repr

/-- A pupil whose parents ask for another school. -/
structure Situation where
  compulsoryAge : Bool
  privateSchool : Bool
  parentsRequest : Bool
  /-- the first enrolment (true) or a later transfer (false) -/
  firstEnrolment : Bool
  /-- the ministry exempted the child under OZ čl. 12 st. 3 -/
  ministryExempted : Bool
  deriving DecidableEq, Repr

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZ čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su
nastanjeni"; st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
pohađanja škole kao što je to predviđeno ovim zakonom". The two cases of st. 2 are its exceptions; the only exemption
the OZ provides is st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
izuzeti …, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta". -/
def catchmentSchool : Norm Situation Conduct :=
  { source := okvirni "čl. 12 st. 1, 2"
    enacted := 20030701
    scope := fun s => s.compulsoryAge = true
    exceptions := [{ source := okvirni "čl. 12 st. 2", holds := fun s => s.privateSchool = true },
                   { source := okvirni "čl. 12 st. 3"
                     holds := fun s => s.parentsRequest = true ∧ s.ministryExempted = true }]
    deontic := .duty fun _ c => c = .catchment }

/-- The reasons of ZOŠ čl. 45 st. 4, which the ZOŠ does not list. -/
def opravdaniRazlozi : OpenTerm Situation :=
  { term := "Iz opravdanih razloga"
    source := zzh "čl. 45 st. 4"
    decidedBy := "nadležno općinsko/gradsko tijelo za pitanja obrazovanja (čl. 45 st. 5)"
    why := "the act names no reason that justifies another school; the municipal or city body weighs each request" }

/-- ZOŠ čl. 45 st. 4: "Iz opravdanih razloga, na zahtjev roditelja/ skrbnika, učeniku se može odobriti prvi upis ili
kasniji prelazak u drugu školu koja ne obuhvaća upisno područje na kojem učenik živi"; st. 5: "Odluku o zahtjevu …
donosi nadležno općinsko/gradsko tijelo za pitanja obrazovanja". -/
def municipalApproval : Norm Situation Conduct :=
  { source := zzh "čl. 45 st. 4, 5"
    enacted := 20171124
    scope := fun s => s.parentsRequest = true ∧ opravdaniRazlozi.Holds s
    deontic := .permission fun _ c => c = .other }

/-- A transfer the parents ask for; the ministry has exempted nobody. -/
def witness : Situation :=
  { compulsoryAge := true, privateSchool := false, parentsRequest := true, firstEnrolment := false
    ministryExempted := false }

theorem duty_applies : catchmentSchool.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [catchmentSchool, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with h | h <;> subst h <;> simp [witness]

/-- Witness: parents ask to move their child to a public school outside the catchment area; the municipal body finds the
reasons justified (the hypothesis) and may approve (ZOŠ). The ministry has not exempted the child, so attending the
catchment school stays compulsory (OZ). -/
theorem conflict (h : Determined [opravdaniRazlozi] witness) : GenuineConflict municipalApproval catchmentSchool :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, duty_applies,
      .other, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [municipalApproval, catchmentSchool, okvirni, zzh]) id id⟩

/-- The same for a first enrolment (added after the comparison: the first module's witness), so the finding does not
depend on whether OZ čl. 12 also governs a change of school during schooling. -/
theorem conflict_first_enrolment (h : Determined [opravdaniRazlozi] { witness with firstEnrolment := true }) :
    GenuineConflict municipalApproval catchmentSchool :=
  ⟨{ witness with firstEnrolment := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩,
      ⟨rfl, by
        intro e he
        simp only [catchmentSchool, List.mem_cons, List.mem_nil_iff, or_false] at he
        rcases he with h | h <;> subst h <;> simp [witness]⟩,
      .other, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [municipalApproval, catchmentSchool, okvirni, zzh]) id id⟩

/-- Control: a pupil the ministry exempted on the parents' request is outside the OZ duty; nothing collides. -/
theorem no_conflict_when_exempted {s : Situation} (hr : s.parentsRequest = true) (hm : s.ministryExempted = true) :
    ¬ GenuineConflictAt municipalApproval catchmentSchool s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), hr, hm⟩)

end BihLaw.Findings.Bih0783CrossCheck
