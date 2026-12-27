import BihLaw.Defeasible

/-!
# BIH-3920, cross-check (MH-2613)

Second formalization, written from the articles alone: Zakon o preduzećima Brčko distrikta Bosne i Hercegovine
(49/11, 11/20), čl. 253 st. 1 against čl. 253 st. 2.
-/

namespace BihLaw.Findings.Bih3920CrossCheck

/-- An increase of a joint-stock company's share capital by an issue of new shares. -/
structure Issue where
  /-- 'samo ako se ulozi za nove dionice uplaćuju u novcu' (st. 1) -/
  paidInMoney : Bool
  /-- the decision on the increase withholds the right 'u cijelosti' (st. 3); a right withheld in part still
  exists for the rest -/
  withheldInFull : Bool
  /-- the shares go to a financial organization (or other person) bound to offer them to the shareholders, whose
  offer carries its own time for acceptance (st. 5) -/
  offeredThroughThirdParty : Bool

/-- How the exercise of the right is run, in days: the day the management publishes the notice and the last day on
which the right can be exercised. -/
structure Timetable where
  noticeDay : Nat
  lastDay : Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- St. 3: 'Pravo preče kupovine može biti djelimično ili u cijelosti uskraćeno u odluci o povećanju osnovnog
kapitala.' -/
def withheld : Exception Issue := { source := src "čl. 253 st. 3", holds := fun s => s.withheldInFull = true }

/-- St. 5: 'Pravo preče kupovine se neće smatrati uskraćenim, ako je … društvo emitovalo dionice za finansijsku
organizaciju ili drugo lice koje podliježe obavezi da ih ponudi dioničarima. Uprava će u publikacijama društva
objaviti ponudu … i rokom za prihvatanje ponude.' -/
def thirdParty : Exception Issue :=
  { source := src "čl. 253 st. 5", holds := fun s => s.offeredThroughThirdParty = true }

/-- Čl. 253 st. 1: 'Postojeći dioničari imaju pravo preče kupovine kod upisa novih dionica, …, samo ako se ulozi za
nove dionice uplaćuju u novcu. Ovo pravo se ostvaruje u roku od petnaest (15) dana od obavještenja o tom pravu.'
The notice is the one st. 2 orders; the article knows no other. -/
def exerciseWithin15 : Norm Issue Timetable :=
  { source := src "čl. 253 st. 1", scope := fun s => s.paidInMoney = true, exceptions := [withheld, thirdParty],
    deontic := .duty fun _ c => c.lastDay ≤ c.noticeDay + 15 }

/-- Čl. 253 st. 2: 'Uprava će objaviti obavještenje o vrijednosti dionica nove emisije i rok za ostvarivanje prava
preče kupovine u najmanje dva dnevna lista … najkasnije trideset (30) dana prije isteka roka za korištenje tog
prava.' It presupposes that the right exists, so st. 1's condition and the same exceptions hold for it. -/
def publish30Before : Norm Issue Timetable :=
  { source := src "čl. 253 st. 2", scope := fun s => s.paidInMoney = true, exceptions := [withheld, thirdParty],
    deontic := .duty fun _ c => c.noticeDay + 30 ≤ c.lastDay }

/-- A company issues new shares for money, does not withhold the pre-emptive right and offers the shares itself.
The right ends 15 days after the notice (st. 1), but the notice must come 30 days before it ends (st. 2). Both
paragraphs govern the same issue and neither says it gives way. -/
theorem conflict : GenuineConflict exerciseWithin15 publish30Before := by
  refine ⟨⟨true, false, false⟩, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [exerciseWithin15, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [withheld, thirdParty]
  · intro e he
    simp only [publish30Before, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [withheld, thirdParty]
  · intro c h
    have h1 : c.lastDay ≤ c.noticeDay + 15 := h.1
    have h2 : c.noticeDay + 30 ≤ c.lastDay := h.2
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
      (fun _ h => h)

/-- What the finding rests on: that both paragraphs mean one notice. If st. 1 counted from another, later notice
(which the article does not provide), a timetable meeting both would exist. -/
theorem separate_notice_would_fit :
    ∃ published notified lastDay : Nat, lastDay ≤ notified + 15 ∧ published + 30 ≤ lastDay :=
  ⟨0, 15, 30, by decide, by decide⟩

end BihLaw.Findings.Bih3920CrossCheck
