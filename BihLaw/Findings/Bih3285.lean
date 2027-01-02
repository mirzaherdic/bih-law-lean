import BihLaw.Defeasible

/-!
# BIH-3285 (rejected): new employee of the same profession in a running private practice (FBiH private practice rulebook čl. 14 st. 1 and 2 vs Zakon o zdravstvenoj zaštiti čl. 168 st. 3 and 6)

Formalized in MH-3120.

Rulebook (104/13, 16/14, 66/15, 1/26; čl. 14 is the text of 104/13):
* čl. 14 st. 1: the holder of the approval 'dužan je/su Ministarstvu prijaviti sva zaposlena lica, u roku od 8 dana od dana zasnivanja radnog odnosa …'
* st. 2: 'Ministarstvo evidentira navedenu prijavu zaposlenih lica iz stava (1) ovog člana bez provođenja novog upravnog postupka.'

Law (46/10, 75/13) čl. 168:
* st. 3: 'Zdravstveni radnik iz stava 1. ovog člana može primiti u radni odnos jednog zdravstvenog radnika iste struke …'
* st. 6: 'Odobrenje za obavljanje privatne prakse predviđene u st. 3., 4. i 5. ovog člana izdaje rješenjem nadležni kantonalni ministar.'

**Why it is no conflict.** Čl. 14 st. 2 says how the ministry treats the *notice*: it enters it and opens no procedure about it. It does not say that the
notice stands for the approval of st. 6, or that a request for that approval is not decided. The ministry can enter the notice and the minister can
decide on the request; the holder can ask for the approval first and report the employee within eight days of the employment. Čl. 14 keeps a field of its own:
'sva zaposlena lica' are also staff who are no health workers, and those an approval already covers. Without a request the law gives the minister nothing to
decide: practice with an employee and no approval is then the holder's breach (law čl. 176 st. 2 tač. 3), which the rulebook does not allow.

This is an inference from the object of the sentence ('navedenu prijavu'), not a clause. On the reading that the notice replaces any approval for new
staff, the pair is a genuine conflict (`conflict_if_notice_replaces`).
-/

namespace BihLaw.Findings.Bih3285

open BihLaw

/-- A running private practice whose holder has employed someone. -/
structure Employment where
  /-- the employment was reported to the ministry (rulebook čl. 14 st. 1) -/
  noticeGiven : Bool
  /-- the employee is a health worker of the holder's profession (law čl. 168 st. 3) -/
  sameProfession : Bool
  /-- the approval the holder has covers practice with such an employee -/
  coveredByApproval : Bool
  /-- the holder asked for the approval of law čl. 168 st. 6 -/
  approvalRequested : Bool
  deriving DecidableEq, Repr

/-- What the ministry, with the minister at its head, does. -/
structure Handling where
  recordsNotice : Bool
  /-- opens a procedure on the notice -/
  procedureOnNotice : Bool
  /-- decides by ruling on the request for the approval -/
  rulesOnRequest : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 14 st. 2 is about the notice alone -/
  | noticeOnly
  /-- the notice stands for any approval: there is no ruling on new staff -/
  | noticeReplacesApproval
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom"
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 14 st. 2 (quoted above). Condition: a notice under st. 1. -/
def recordNotice (r : Reading) : Norm Employment Handling :=
  { source := rulebook "čl. 14 st. 1 i 2", enacted := 20140107
    scope := fun e => e.noticeGiven = true
    deontic := .duty fun _ h => h.recordsNotice = true ∧ h.procedureOnNotice = false ∧
      (r = .noticeReplacesApproval → h.rulesOnRequest = false) }

/-- Law čl. 168 st. 3 and 6 (quoted above). Conditions: a health worker of the same profession, no approval for that form of practice yet, a request for it. -/
def approvalByRuling : Norm Employment Handling :=
  { source := healthLaw "čl. 168 st. 3 i 6", enacted := 20100810
    scope := fun e => e.sameProfession = true ∧ e.coveredByApproval = false ∧ e.approvalRequested = true
    deontic := .duty fun _ h => h.rulesOnRequest = true }

/-- The rejection: entering the notice and ruling on the request meets both, in every case. -/
theorem not_genuine : ¬ GenuineConflict (recordNotice .noticeOnly) approvalByRuling :=
  fun ⟨_, ⟨_, _, hn⟩, _⟩ =>
    hn { recordsNotice := true, procedureOnNotice := false, rulesOnRequest := true }
      ⟨⟨rfl, rfl, fun h => Reading.noConfusion h⟩, rfl⟩

/-! ## Control -/

/-- A doctor approved to practise alone employed a second doctor, reported it and asked for the approval. -/
def secondDoctor : Employment :=
  { noticeGiven := true, sameProfession := true, coveredByApproval := false, approvalRequested := true }

/-- If the notice replaced any approval, the two duties could not both be met: a rulebook against its law. -/
theorem conflict_if_notice_replaces : GenuineConflict (recordNotice .noticeReplacesApproval) approvalByRuling :=
  ⟨secondDoctor, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h, h'⟩ => Bool.noConfusion ((h.2.2 rfl).symm.trans h')⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3285
