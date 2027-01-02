import BihLaw.Defects

/-!
# BIH-2633 (rejected): a change the centre learns of only after eight days: entry and notice within eight days from the day it occurred (rulebook 35/18 čl. 3 st. 5)

FBiH Pravilnik o centralnom registru u oblasti hraniteljstva u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 35/18. Decided in MH-3069.

* Čl. 3 st. 4: the centre enters the data and gives notice 'u roku osam dana od dana donošenja rješenja, odnosno zaključivanja ugovora'.
* Čl. 3 st. 5: 'Centar je obavezan sve promjene unijeti u Bazu podataka i o tim promjenama dužan je obavijestiti kantonalno ministarstvo … i Ministarstvo u roku osam dana od dana nastale promjene.'
* Zakon o hraniteljstvu (19/17) čl. 26 st. 2: the carer tells the centre of a change 'najkasnije u roku pet dana od nastanka, odnosno saznanja za promjenu okolnosti'; čl. 51 st. 2: the register is kept 'na
  osnovu podataka koje dostavlja centar'.

**The candidate** took a carer who loses a job and tells the centre after 20 days, and held that no entry or notice could then be in time.

**The duty presupposes knowledge.** To enter and to notify is to pass on what one knows, so the duty is addressed to a centre that knew or had to know of the change while the eight days ran, and it can always be
met (`not_defect`). Most of what the register holds comes from the centre's own acts (čl. 5 to 7: decisions, revisions, contracts, the start and end of a placement), which it knows at once.
No provision makes the entry impossible; only the centre's lack of knowledge does, and neither act fines a late entry (law čl. 56). Decided in the same way: BIH-2140, 0931. BIH-1993 differs: there the
prescribed form must hold a finding that does not exist yet. This is an inference: čl. 3 st. 5 does not say 'odnosno saznanja', as law čl. 26 st. 2 does, and a carer's report made in time under that article can
reach the centre after the eighth day. `impossible_if_unknown_governed` proves the reading not taken.
-/

namespace BihLaw.Findings.Bih2633

open BihLaw

/-- A change in the data of the register. -/
structure Change where
  occurred : Nat
  /-- days from the change to the first day on which the centre knew or had to know of it; `none` if never -/
  knownAfter : Option Nat
  deriving Repr

/-- Which changes the duty governs. -/
inductive Reading where
  /-- those the centre knew or had to know of while the eight days ran: the reading taken -/
  | knowable
  /-- all, known or not: 'sve promjene' to the letter -/
  | everyChange
  deriving DecidableEq, Repr

def Governs : Reading → Change → Prop
  | .knowable, s => ∃ k, s.knownAfter = some k ∧ k ≤ 8
  | .everyChange, _ => True

/-- The entry in the database and the notice to both ministries. -/
structure Report where
  entryDay : Nat
  noticeDay : Nat
  deriving Repr

/-- 'u roku osam dana od dana nastale promjene' -/
def InTime (s : Change) (day : Nat) : Prop := s.occurred ≤ day ∧ day ≤ s.occurred + 8

def KnownBy (s : Change) (day : Nat) : Prop := ∃ k, s.knownAfter = some k ∧ s.occurred + k ≤ day

/-- Čl. 3 st. 5 (quoted above), on the reading `r`. Compliant: entry and notice within eight days of the change and, though no provision says so, not before the centre could know of it. -/
def record (r : Reading) : Norm Change Report :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o centralnom registru u oblasti hraniteljstva u Federaciji Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 35/18", article := "čl. 3 st. 5" }
    enacted := 20180517
    scope := Governs r
    deontic := .duty fun s c => (InTime s c.entryDay ∧ KnownBy s c.entryDay) ∧ InTime s c.noticeDay ∧ KnownBy s c.noticeDay }

/-- **BIH-2633 is no defect**: every change the duty governs can be entered and notified in time, on the day the centre knows of it. -/
theorem not_defect : ¬ ImpossibleDuty (record .knowable) := by
  refine not_impossibleDuty_of_meetable (n := record .knowable) rfl fun s h => ?_
  obtain ⟨k, hk, hle⟩ := h.1
  have hday : InTime s (s.occurred + k) ∧ KnownBy s (s.occurred + k) :=
    ⟨⟨Nat.le_add_right _ _, Nat.add_le_add_left hle _⟩, k, hk, Nat.le_refl _⟩
  exact ⟨⟨s.occurred + k, s.occurred + k⟩, hday, hday⟩

/-- Control, the reading not taken: a change learned of after 19 days. It is a defect only if the duty governs unknown changes and an entry before knowledge counts as impossible. -/
theorem impossible_if_unknown_governed : ImpossibleDuty (record .everyChange) := by
  refine ⟨⟨0, some 19⟩, Norm.applies_of_no_exceptions rfl trivial, fun c hc => ?_⟩
  obtain ⟨⟨⟨_, h1⟩, k, hk, h2⟩, _⟩ := hc
  have h1 : c.entryDay ≤ 0 + 8 := h1
  have h2 : 0 + k ≤ c.entryDay := h2
  have : 19 = k := Option.some.inj hk
  omega

end BihLaw.Findings.Bih2633
