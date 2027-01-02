import BihLaw.Defeasible

/-!
# BIH-3053: extension of a visa refused while the visa still runs: stay in the period of the visa (state Zakon o strancima čl. 26 st. 1, 47 st. 2) vs leave within at most three days of receiving the decision (rulebook čl. 20 st. 8)

Formalized in MH-2119.

**The law.** Čl. 26 st. 1: a visa is 'odobrenje za namjeravani boravak na teritoriji BiH u roku određenom u vizi'. Čl. 47 st. 2: 'Vizni boravak je boravak stranca u BiH u periodu navedenom u vizi.' Čl. 29 st. 1 limits the stay on a Visa C to 90 days in any 180. Čl. 36 st. 2: the application for extension is filed
'prije isteka važenja vize', and the Service decides in seven days, so the visa often still runs when the decision is received. Čl. 36 says nothing of a period to leave. A visa loses its effect before its time only when it is annulled or revoked, and the refusal of an extension is no ground for that (čl. 39 st. 1); even then
the period to leave is up to eight days (čl. 39 st. 4). The foreigner is fined only for staying 'duže od vremena određenog u vizi' (čl. 135 st. 1 tač. d).

**The rulebook**, čl. 20 st. 8: 'Odlukom kojom se zahtjev za produženje vize odbija, odnosno odbacuje, ostavlja se rok u kojem je stranac dužan napustiti teritoriju BiH koji ne može biti duži od tri dana od dana prijema odluke po zahtjevu za produženje vize.'

**The doubt: only where the visa has expired by then?** St. 8 could be meant for the foreigner who stays only because the application is pending (law čl. 36 st. 3). Not taken: it covers every decision that refuses or rejects, counts from the receipt and not from the expiry of the visa, caps the period at three days
without a proviso for a visa that still runs, and leaves the Service no room to set a later day. An inference from its words; no clause decides it. `no_collision_if_visa_expired` is the control.

**Priority.** A bylaw against its law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3053

open BihLaw

/-- A foreigner in BiH on a visa who has received a decision on its extension. Days are counted from the receipt. -/
structure Holder where
  /-- the application for extension was refused ('odbija') or rejected ('odbacuje') -/
  refused : Bool
  /-- days of stay the visa still approves: its period and the 90 days in 180 (law čl. 26 st. 1, 29 st. 1); 0 when it has expired -/
  visaDays : Nat
  /-- the visa was annulled or revoked (law čl. 39) -/
  revoked : Bool
  /-- the period to leave that the decision sets, in days -/
  period : Nat
  deriving Repr

def law : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 26 st. 1, 47 st. 2" }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 20 st. 8" }

/-- Law čl. 39: an annulled or revoked visa approves no stay. -/
def revocation : Exception Holder :=
  { source := { law with article := "čl. 39 st. 1, 4" }, holds := fun s => s.revoked = true }

/-- Law čl. 26 st. 1 and čl. 47 st. 2 (quoted above). The conduct is the day on which the foreigner leaves: any day within the period of the visa. -/
def visaStay : Norm Holder Nat :=
  { source := law
    scope := fun s => 0 < s.visaDays
    exceptions := [revocation]
    deontic := .permission fun s c => c ≤ s.visaDays }

/-- Rulebook čl. 20 st. 8 (quoted above): the foreigner leaves within the period the decision sets, which is at most three days. -/
def leaveSoon : Norm Holder Nat :=
  { source := rulebook
    scope := fun s => s.refused = true ∧ s.period ≤ 3
    deontic := .duty fun s c => c ≤ s.period }

/-- Every refusal received with more than three days of the visa left, whatever period the decision sets. -/
theorem collide_if_visa_runs (s : Holder) (hr : s.refused = true) (hv : s.revoked = false) (hp : s.period ≤ 3) (hd : 3 < s.visaDays) :
    Collide visaStay leaveSoon s := by
  refine ⟨⟨Nat.lt_of_le_of_lt (Nat.zero_le 3) hd, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hr, hp⟩,
    s.visaDays, Nat.le_refl _, fun h => Nat.not_lt.2 (Nat.le_trans h hp) hd⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion (hv.symm.trans h)

/-- Witness: a holder of a Visa C applies for extension 20 days before it expires and receives the refusal (the reasons were not proved) seven days later. The visa runs 13 more days and was not revoked; the decision leaves three days. -/
def witness : Holder := { refused := true, visaDays := 13, revoked := false, period := 3 }

theorem collide : Collide visaStay leaveSoon witness :=
  collide_if_visa_runs witness rfl rfl (by decide) (by decide)

/-- The visa still approves the stay of the witness for 13 days; the rulebook orders them to leave within three. -/
theorem conflict : GenuineConflict visaStay leaveSoon :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails visaStay leaveSoon witness :=
  (superior_beats_posterior (a := visaStay) (b := leaveSoon) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The reading not taken: st. 8 is only for a foreigner whose visa approves no further stay. -/
def leaveSoonIfExpired : Norm Holder Nat :=
  { leaveSoon with scope := fun s => s.refused = true ∧ s.period ≤ 3 ∧ s.visaDays = 0 }

/-- Control: on that reading the two rules never meet. -/
theorem no_collision_if_visa_expired : ¬ GenuineConflict visaStay leaveSoonIfExpired :=
  fun ⟨_, h⟩ => Nat.lt_irrefl 0 (Nat.lt_of_lt_of_eq h.1.1.1 h.1.2.1.1.2.2)

end BihLaw.Findings.Bih3053
