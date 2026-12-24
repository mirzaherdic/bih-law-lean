import BihLaw.Defeasible

/-!
# BIH-1332, cross-check (MH-1287)

Second formalization, written without reading `BihLaw.Findings.Bih1332` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1287 and the texts in
`corpus/canton-sarajevo/zakon-o-udzbenicima-u-kantonu-sarajevo/` (the textbook law) and
`corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo/` (the school law).

**The textbook law**, čl. 5:

* st. 2: "U osnovnim i srednjim školama koriste se samo oni udžbenici … koje odobri Ministarstvo, odnosno oni naslovi koji se nalaze
  na Kantonalnom spisku."
* st. 3: "Izuzetak iz stava (2) ovog člana čine udžbenici potrebni za realiziranje nastave u okviru međunarodnih programa i
  udžbenici, radni udžbenici i druga nastavna sredstva za vjeronauku, te vjerske predmete i predmete sa specifičnim nastavnim planom
  i programom u školama čiji je osnivač crkva ili vjerska zajednica čije udžbenike priprema i odobrava nadležni organ vjerske
  zajednice, a verificira ih i uvrštava na Kantonalni spisak Ministarstvo." čl. 9 st. 3 repeats the last part for religious teaching.
* čl. 39: applied from the school year 2025/2026.

**The school law**, čl. 30 st. 1: "U školi se mogu koristiti samo školski udžbenici … čiju je upotrebu odobrilo Ministarstvo u skladu
sa zakonom i standardima i normativima i na prijedlog Instituta." No exception. čl. 32 st. 1 lets a school teach an international
programme with the Ministry's consent; čl. 8 st. 5 makes religious education a school subject. čl. 141: from 2024/2025.

**Reading.** St. 3 is a permission: the school may use the textbook though the Ministry did not approve it. For religious
textbooks the law keeps 'odobrava' (the religious community) apart from 'verificira i uvrštava na spisak' (the Ministry), so a listed
religious textbook is not one 'čiju je upotrebu odobrilo Ministarstvo … na prijedlog Instituta'. For international programmes the
religious clause ('čije udžbenike …') does not apply. Consent to a programme (čl. 32) is not approval of its textbooks; where the
agreement of čl. 32 st. 5 does approve them on the Institute's proposal, nothing collides (`no_collision_if_approved`).
Čl. 21 st. 3 of the textbook law (no use of an unlisted or unapproved textbook) states the rule of čl. 5 st. 2 again and has the same
exception. Čl. 133 st. 3 tač. b of the school law fines textbooks 'koja nije odobrio nadležni organ (član 30)'; it refers to
čl. 30, which names one body, the Ministry, and adds no exception to it.

**Priority.** One legal order and rank; the earlier law (in force 2. 8. 2019) is the special one, the later (19. 7. 2024) the general.

**After the comparison** (added once the blind module was committed; no definition or blind theorem changed). The first module claims
only textbooks for international programmes, because the Ministry's verification and listing of religious textbooks may be the
approval the school law means. The certified claim is limited to what both modules prove, `conflict_programmes`; `conflict`, whose
witness is a religious textbook, stands on this module's reading alone.
-/

namespace BihLaw.Findings.Bih1332CrossCheck

open BihLaw

/-- What a textbook is for. -/
inductive Purpose where
  /-- an ordinary subject of the cantonal curriculum -/
  | ordinary
  /-- teaching within an international programme -/
  | internationalProgramme
  /-- religious education ('vjeronauka'), in any school -/
  | religiousEducation
  /-- a religious subject or one with a specific curriculum -/
  | religiousOrSpecificSubject
  deriving DecidableEq, Repr

/-- A textbook a school wants to use. -/
structure Situation where
  /-- a primary or secondary school in Kanton Sarajevo -/
  schoolInCanton : Bool
  /-- founded by a church or religious community -/
  foundedByReligiousCommunity : Bool
  /-- the calendar year in which the school year begins -/
  schoolYear : Nat
  purpose : Purpose
  /-- the Ministry consented to the international programme (school law čl. 32 st. 1) -/
  programmeConsent : Bool
  /-- prepared and approved by the competent body of the religious community -/
  approvedByCommunity : Bool
  /-- verified by the Ministry and put on the cantonal list -/
  verifiedAndListed : Bool
  /-- its use was approved by the Ministry, in accordance with the law and the standards -/
  approvedByMinistry : Bool
  /-- on the Institute's proposal -/
  proposedByInstitute : Bool
  deriving DecidableEq, Repr

/-- The conduct: whether the school uses the textbook. -/
abbrev Uses := Bool

def textbookLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o udžbenicima u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 31/19, 34/20, 33/21"
    article := article }

def schoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24"
    article := article }

/-- The textbooks čl. 5 st. 3 takes out of st. 2. -/
def Exempt (s : Situation) : Prop :=
  match s.purpose with
  | .ordinary => False
  | .internationalProgramme => s.programmeConsent = true
  | .religiousEducation => s.approvedByCommunity = true ∧ s.verifiedAndListed = true
  | .religiousOrSpecificSubject =>
    s.foundedByReligiousCommunity = true ∧ s.approvedByCommunity = true ∧ s.verifiedAndListed = true

/-- Čl. 5 st. 3 (with st. 2): an exempt textbook may be used. -/
def mayUseExempt : Norm Situation Uses where
  source := textbookLaw "čl. 5 st. 3"
  enacted := 20190802
  scope s := s.schoolInCanton = true ∧ 2025 ≤ s.schoolYear ∧ Exempt s
  deontic := .permission fun _ uses => uses = true

/-- School law čl. 30 st. 1: only a textbook the Ministry approved on the Institute's proposal is used. -/
def onlyApproved : Norm Situation Uses where
  source := schoolLaw "čl. 30 st. 1"
  enacted := 20240719
  scope s := s.schoolInCanton = true ∧ 2024 ≤ s.schoolYear
  deontic := .duty fun s uses => uses = true → s.approvedByMinistry = true ∧ s.proposedByInstitute = true

theorem unsettled : ¬ Settled mayUseExempt onlyApproved ∧ ¬ Settled onlyApproved mayUseExempt := by
  apply unsettled_specialis_posterior
  · refine ⟨rfl, rfl, fun t h => ⟨h.1, Nat.le_trans (by decide) h.2.1⟩, ?_⟩
    exact ⟨⟨true, false, 2025, .ordinary, false, false, false, false, false⟩, ⟨rfl, by decide⟩, fun h => h.2.2⟩
  · exact ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Every exempt textbook the Ministry did not approve on the Institute's proposal is a case of the conflict. -/
theorem conflict_at (s : Situation) (hs : s.schoolInCanton = true) (hy : 2025 ≤ s.schoolYear) (he : Exempt s)
    (hn : ¬ (s.approvedByMinistry = true ∧ s.proposedByInstitute = true)) :
    GenuineConflictAt mayUseExempt onlyApproved s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hs, hy, he⟩,
    Norm.applies_of_no_exceptions rfl ⟨hs, Nat.le_trans (by decide) hy⟩,
    true, rfl, fun h => hn (h rfl)⟩, unsettled⟩

/-- A textbook for religious education in 2025/26, approved by the religious community, verified and listed by the Ministry, not
approved by the Ministry on the Institute's proposal: čl. 5 st. 3 lets the school use it, čl. 30 st. 1 does not. The earlier law is the
special one, the later the general one. -/
theorem conflict : GenuineConflict mayUseExempt onlyApproved :=
  ⟨⟨true, false, 2025, .religiousEducation, false, true, true, false, false⟩,
    conflict_at _ rfl (by decide) ⟨rfl, rfl⟩ (fun h => absurd h.1 (by decide))⟩

/-- The same for a textbook of an international programme the Ministry consented to. -/
theorem conflict_international :
    GenuineConflictAt mayUseExempt onlyApproved ⟨true, false, 2025, .internationalProgramme, true, false, false, false, false⟩ :=
  conflict_at _ rfl (by decide) rfl (fun h => absurd h.1 (by decide))

/-- The certified claim (MH-1287, after the comparison): the conflict for a textbook of an international programme. -/
theorem conflict_programmes : GenuineConflict mayUseExempt onlyApproved := ⟨_, conflict_international⟩

/-- Control: a textbook the Ministry did approve on the Institute's proposal may be used under both. -/
theorem no_collision_if_approved (s : Situation) (hm : s.approvedByMinistry = true) (hp : s.proposedByInstitute = true) :
    ¬ Collide mayUseExempt onlyApproved s := by
  rintro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨hm, hp⟩

end BihLaw.Findings.Bih1332CrossCheck
