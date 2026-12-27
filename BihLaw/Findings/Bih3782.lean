import BihLaw.Defeasible

/-!
# BIH-3782: member of a municipal election commission absent for a good reason in the election period (Izborni zakon BiH čl. 2.16 st. 2 and čl. 2.15 st. 2, 3): both can be honoured

Rejected in MH-2477. Text: Izborni zakon Bosne i Hercegovine, technical consolidated text of May 2024.
* čl. 2.16 st. 2: 'Ako je član općinske izborne komisije duže odsutan iz opravdanih razloga, u skladu s članom 2.12 stav (5) ovog zakona, imenovat će se novi član
  … koji će za vrijeme odsustva zamjenjivati imenovanog člana'. St. 3: illness is a good reason.
* čl. 2.12 st. 5: appointment by the council with the consent of the Central Election Commission 'na osnovu javnog oglasa'.
* čl. 2.15 st. 1: 'U slučaju da član … bude spriječen obavljati funkciju, …'; st. 2: 'a u izbornom periodu, općinsko vijeće … imenuje zamjenskog člana …, bez
  provođenja postupka izbora propisanog u članu 2.12 stav (5) ovog zakona, najkasnije u roku od sedam (7) dana od dana prestanka mandata prethodnog člana.'
* čl. 2.15 st. 3: 'Mandat zamjenskog člana iz stava (2) ovog člana traje do povratka redovnog člana, odnosno do izbora novog člana po postupku propisanom članom
  2.12 stav (5) ovog zakona.'

**Both can be honoured** (`not_genuine`). St. 3 says how the two fit: the substitute serves until the regular member returns, or until a new member is chosen by the
public notice. So the council names a substitute at once and holds the notice; the member chosen by it takes over for the rest of the absence. Čl. 2.16 st. 2 sets no
time and does not forbid a substitute in the meantime. The witness of the finding took the replacement by notice as the only one allowed; that is the control
(`conflict_if_notice_only`).

If the seven days never begin, because an absent member keeps the mandate, čl. 2.15 st. 2 asks for nothing and there is no pair at all.
-/

namespace BihLaw.Findings.Bih3782

open BihLaw

structure Absence where
  /-- 'duže odsutan'. -/
  long : Bool
  /-- 'iz opravdanih razloga'. -/
  goodReason : Bool
  /-- 'spriječen obavljati funkciju'. -/
  prevented : Bool
  /-- 'izborni period' (čl. 1.1a tač. 17). -/
  electionPeriod : Bool
  deriving Repr

/-- What the municipal council does. -/
structure Appointments where
  /-- It appoints a substitute without the procedure of čl. 2.12 st. 5, within seven days. -/
  substituteAtOnce : Bool
  /-- It has a member chosen by public notice for the rest of the absence. -/
  memberByNotice : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

/-- čl. 2.16 st. 2 with čl. 2.12 st. 5. -/
def byNotice : Norm Absence Appointments :=
  { source := source "čl. 2.16 st. 2, čl. 2.12 st. 5"
    scope := fun a => a.long = true ∧ a.goodReason = true
    deontic := .duty fun _ c => c.memberByNotice = true }

/-- čl. 2.15 st. 1 to 3, in the election period. -/
def substitute : Norm Absence Appointments :=
  { source := source "čl. 2.15 st. 1, 2, 3"
    scope := fun a => a.prevented = true ∧ a.electionPeriod = true
    deontic := .duty fun _ c => c.substituteAtOnce = true }

/-- A substitute at once and a member by notice after: honours both in every case. -/
theorem not_genuine : ¬ GenuineConflict byNotice substitute :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- čl. 2.16 st. 2 read as allowing no other replacement than the one by notice. -/
def byNoticeOnly : Norm Absence Appointments :=
  { byNotice with deontic := .duty fun _ c => c.memberByNotice = true ∧ c.substituteAtOnce = false }

/-- Control: on that reading, which leaves čl. 2.15 st. 3 aside, a member ill for eight weeks before the elections is a conflict. -/
theorem conflict_if_notice_only : GenuineConflict byNoticeOnly substitute :=
  ⟨⟨true, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Bool.false_ne_true (h.1.2.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.2))
      (not_moreSpecific_of (t := ⟨false, true, true, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3782
