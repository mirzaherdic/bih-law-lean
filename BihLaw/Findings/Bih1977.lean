import BihLaw.Defeasible

/-!
# BIH-1977 (rejected): a birth outside a health institution is reported to the institution within 15 days (FBiH Pravilnik o obrascima prijave rođenja djeteta čl. 6 st. 1), and reported for entry within 30 days (Zakon o matičnim knjigama čl. 14 st. 1)

Formalized in MH-1423. Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti (Službene novine Federacije BiH 68/12, 83/14), issued under
čl. 79 st. 2 of the Zakon o matičnim knjigama (ZMK; 37/12, 80/14), which has the minister prescribe 'postupak i obrazac prijave rođenja djeteta
u zdravstvenoj ustanovi i van zdravstvene ustanove'.

* Rulebook čl. 6 st. 1: 'Dijete koje je rođeno van zdravstvene ustanove bez prisustva ljekara ili babice dužan je prijaviti otac djeteta zdravstvenoj
  ustanovi … što se mora izvršiti u roku od 15 dana od dana rođenja djeteta.'
* Rulebook čl. 5 st. 4: the doctor fills in Obrazac 2 'u roku od 15 dana od dana kada su lica iz člana 6. stav 1. ovog pravilnika prijavila rođenje
  djeteta zdravstvenoj ustanovi radi izdavanja prijave o rođenju djeteta'.
* ZMK čl. 14 st. 1: 'Rođenje djeteta u zdravstvenoj ustanovi mora se prijaviti u roku od 15 dana, a u ostalim slučajevima u roku od 30 dana od dana
  rođenja djeteta.'

**Two steps, not one report.** The father tells the institution of the birth 'radi izdavanja prijave' (rulebook čl. 5 st. 4): so that the
report form can be issued. The report of the law is that form, on which the registrar makes the entry (ZMK čl. 13 st. 1 'na osnovu prijave
rođenja djeteta iz člana 15.', čl. 15 st. 1; rulebook čl. 2 st. 1); the institution sends it to the registry service (rulebook čl. 7 st. 1).
The law's 30 days run to the report for entry: after them the entry needs a decision (ZMK čl. 49, Uputstvo tač. 72 st. 5). The rulebook's 15 days run to the
first step, and 15 for the father with 15 for the doctor are the law's 30 (`stages_fit`). The law says nothing on when the
institution has to be told, so it allows nothing there that the rulebook forbids.

**The reading not taken** (`conflict_if_one_report`): were telling the institution itself the report of ZMK čl. 14, and the 30 days leave to wait,
the rulebook would cut short a time the law grants.
-/

namespace BihLaw.Findings.Bih1977

open BihLaw

/-- A birth outside a health institution, the child born alive (for a stillborn child ZMK čl. 14 st. 2 has its own time limit). -/
structure Birth where
  /-- a doctor or midwife was present -/
  attended : Bool
  deriving Repr

/-- A step taken after the birth, with the days passed since it. -/
inductive Step where
  /-- the father tells the health institution, so that the form is issued -/
  | tellInstitution (day : Nat)
  /-- the report reaches the registry service for the entry -/
  | reportForEntry (day : Nat)
  deriving Repr

/-- ZMK čl. 14 st. 1 (quoted above), as the strongest reading for the candidate: leave to report for entry up to the 30th day. Condition: birth outside an
institution (every situation here). -/
def reportWithinThirty : Norm Birth Step :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 14 st. 1" }
    enacted := 20120511
    scope := fun _ => True
    deontic := .permission fun _ c => ∃ d, c = .reportForEntry d ∧ d ≤ 30 }

/-- Rulebook čl. 6 st. 1 (quoted above). Condition: neither doctor nor midwife was present. Compliant: if the step is telling the institution, it comes by the
15th day. -/
def tellWithinFifteen : Norm Birth Step :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
        gazette := "Službene novine Federacije BiH 68/12, 83/14", article := "čl. 6 st. 1" }
    enacted := 20120816
    scope := fun b => b.attended = false
    deontic := .duty fun _ c => ∀ d, c = .tellInstitution d → d ≤ 15 }

/-- Nothing the law allows is what the rulebook forbids. -/
theorem no_collision (b : Birth) : ¬ Collide reportWithinThirty tellWithinFifteen b := by
  rintro ⟨_, _, c, ⟨d, hc, _⟩, hn⟩
  exact hn fun e he => Step.noConfusion (hc.symm.trans he)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict reportWithinThirty tellWithinFifteen :=
  fun ⟨b, h⟩ => no_collision b h.1

/-- The stages fit: told by the 15th day, form filled in within 15 days after that (rulebook čl. 5 st. 4), the report is ready by the law's 30th day. -/
theorem stages_fit (told filled : Nat) (h1 : told ≤ 15) (h2 : filled ≤ told + 15) : filled ≤ 30 := by omega

/-- ZMK čl. 14 st. 1 under the reading **not** taken: telling the institution is itself the report, and may wait until the 30th day. -/
def anyReportWithinThirty : Norm Birth Step :=
  { reportWithinThirty with
    deontic := .permission fun _ c => ∃ d, (c = .reportForEntry d ∨ c = .tellInstitution d) ∧ d ≤ 30 }

/-- Under that reading a father who comes on the 20th day is in time by the law and late by the rulebook. -/
theorem conflict_if_one_report : GenuineConflict anyReportWithinThirty tellWithinFifteen :=
  ⟨⟨false⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      .tellInstitution 20, ⟨20, Or.inr rfl, by decide⟩, fun h => absurd (h 20 rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1977
