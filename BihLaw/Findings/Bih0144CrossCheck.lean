import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0144, cross-check (MH-373)

Second formalization, written without reading `BihLaw.Findings.Bih0144` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-373 and the text in
`corpus/brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine/` (the official consolidated text).

**The texts** (Zakon o radu Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH
12/25, prečišćeni tekst: 34/19, 2/21, 6/21, 15/22), čl. 58:

* st. 2: "Radnik koji radi duže od četiri sata, a kraće od šest sati dnevno ima pravo na odmor u toku
  rada u trajanju od najmanje petnaest (15) minuta."
* st. 4: "Odmor u toku radnog dana ne može se koristiti u prva dva ili posljednja dva sata radnog
  vremena radnika."
* st. 5: "Vrijeme odmora iz stavova od 1 do 3 ovog člana uračunava se u radno vrijeme."
* st. 6, 7: the break is organised so that work is not interrupted where the nature of the work does
  not allow it; its manner and time are set by the general act and the contract (neither can
  displace st. 4's "ne može se").
* čl. 2 tač. b: "„radnik” je fizičko lice koje je zaposleno kod poslodavca na osnovu ugovora o radu,
  odnosno drugog ugovora …"; čl. 45: working time is the time the worker must perform work.
* čl. 173 st. 1 tač. tt: the employer is fined if it "radniku ne osigura odmor u toku radnog vremena u
  skladu s članom 58 ovog zakona". The worker's right is so the employer's duty, and the duty is the
  one formalized: the employer must secure a break complying with čl. 58.

**The impossible duty.** A worker (part-time, čl. 48, or under a schedule of čl. 52) works 250
minutes (4 h 10 min) on a day. That is more than four and less than six hours, so st. 2 gives a break
of at least 15 minutes. The break is part of the working time (st. 5), so it lies within the 250
minutes counted from the start of work. It may not be used in the first 120 or the last 120 minutes
(st. 4), so it must begin at minute 120 or later and end by minute 130. Ten minutes cannot hold a
15-minute break: no schedule complies (`defect`). The same holds for every working day of more than
240 and less than 255 minutes (`impossible_between`), and a day of 255 minutes or more within st. 2
can comply (`possible_from_255`).

**Readings.**

* *"radi … dnevno" is the day's working time, break included.* st. 5 counts the break in the
  working time, so the hours that decide which paragraph applies and the frame the break must fit in
  are the same 250 minutes. (Read st. 2's hours as work net of the break, a worker with 250 minutes
  of net work would have 265 minutes of working time; the frame would then not be fixed by the
  contract alone. The claim and this module take st. 5's reading.)
* *"u prva dva ili posljednja dva sata"* forbids both windows (no break may be used in either), not
  a choice between them: "ne može se koristiti u A ili B" negates each.
* *One break.* st. 2 gives "odmor … u trajanju od najmanje 15 minuta", one break of that length.
  Splitting it would not help: all permitted minutes together are ten.
* *Minutes.* Times are counted in whole minutes from the start of the day's working time; the
  break occupies `[start, start + length)`. Fractions of a minute change nothing (the permitted
  window is the 10 minutes [120, 130]).
* *Exceptions.* None in the act; čl. 1 ("ako posebnim zakonom nije drugačije određeno") yields to a
  special law outside this act, which is not part of this formalization. st. 6 changes how a break is
  organised, not when.
-/

namespace BihLaw.Findings.Bih0144CrossCheck

open BihLaw

/-- One working day of a person at an employer. -/
structure Day where
  /-- the person is a "radnik" of the employer (čl. 2 tač. b: employed under a contract of
  employment or another contract) -/
  isWorker : Bool
  /-- the day's working time in minutes, the break included (čl. 58 st. 5) -/
  workingMinutes : Nat

/-- The break the employer secures: its start and length in minutes, counted from the start of the
day's working time. -/
structure Break where
  start : Nat
  length : Nat

def zor (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- The employer's break complies with čl. 58 on the day:
* st. 2: at least 15 minutes;
* st. 5: within the working time (it ends by its last minute);
* st. 4: not in the first two hours (starts at minute 120 or later) and not in the last two hours
  (ends by 120 minutes before the end). -/
def Compliant (d : Day) (b : Break) : Prop :=
  15 ≤ b.length ∧ b.start + b.length ≤ d.workingMinutes ∧
    120 ≤ b.start ∧ b.start + b.length + 120 ≤ d.workingMinutes

/-- čl. 58 st. 2 (with čl. 173 st. 1 tač. tt): a worker ("Radnik", čl. 2 tač. b) who works "duže od
četiri sata, a kraće od šest sati dnevno" (more than 240 and less than 360 minutes) has a break of at
least 15 minutes, which the employer must secure in line with st. 4 and 5. -/
def breakSt2 : Norm Day Break :=
  { source := zor "čl. 58 st. 2"
    scope := fun d => d.isWorker = true ∧ 240 < d.workingMinutes ∧ d.workingMinutes < 360
    deontic := .duty Compliant }

/-- The witness: a worker whose working time on the day is 250 minutes. -/
def witness : Day := ⟨true, 250⟩

/-- A worker works 4 h 10 min on a day: st. 2 governs the day, and no break complies, since only
minutes 120 to 130 are outside the first and last two hours. -/
theorem defect : ImpossibleDuty breakSt2 :=
  (impossibleDuty_iff (n := breakSt2) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      fun b ⟨hl, _, hs, he⟩ => by simp only [witness] at he; omega⟩

/-- The same for every working day of more than 240 and less than 255 minutes. -/
theorem impossible_between (d : Day) (hw : d.isWorker = true) (h1 : 240 < d.workingMinutes)
    (h2 : d.workingMinutes < 255) : ImpossibleDutyAt breakSt2 d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hw, h1, by omega⟩,
    fun b ⟨hl, _, hs, he⟩ => by omega⟩

/-- From 255 minutes on, a 15-minute break starting at minute 120 complies: the defect is exactly
the band above 240 and below 255 minutes. -/
theorem possible_from_255 (d : Day) (h : 255 ≤ d.workingMinutes) : Compliant d ⟨120, 15⟩ := by
  simp only [Compliant]
  omega

end BihLaw.Findings.Bih0144CrossCheck
