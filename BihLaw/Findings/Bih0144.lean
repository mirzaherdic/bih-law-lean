import BihLaw.Defects

/-!
# BIH-0144: a 15-minute break that cannot fit a working day of just over four hours

Brčko District, Zakon o radu Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
12/25, prečišćeni tekst), čl. 58: a worker working more than four and less than six hours a day has a
break of at least 15 minutes (st. 2); the break may not be used in the first two or the last two hours of
the worker's working time (st. 4); and the break counts as working time (st. 5). In a working day of more
than 240 and less than 255 minutes, the time left between the first two and the last two hours is
shorter than 15 minutes.
-/

namespace BihLaw.Findings.Bih0144

open BihLaw

/-- A worker's working day: its working time in minutes, the break included (čl. 58 st. 5). -/
structure Situation where
  dailyMinutes : Nat

/-- Conduct: the break the employer ensures, as minutes from the start of the working time (`start`) and
its length in minutes. -/
structure Break where
  start : Nat
  length : Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- čl. 58 st. 4: "Odmor u toku radnog dana ne može se koristiti u prva dva ili posljednja dva sata radnog
vremena radnika." Read: no part of the break may fall in the first 120 or the last 120 minutes of the
working time. čl. 58 st. 5: "Vrijeme odmora iz stavova od 1 do 3 ovog člana uračunava se u radno
vrijeme.", so the break lies within the `dailyMinutes` of working time, not on top of them. -/
def Placed (s : Situation) (b : Break) : Prop :=
  120 ≤ b.start ∧ b.start + b.length + 120 ≤ s.dailyMinutes

/-- čl. 58 st. 2: "Radnik koji radi duže od četiri sata, a kraće od šest sati dnevno ima pravo na odmor u
toku rada u trajanju od najmanje petnaest (15) minuta." The worker's right is the employer's duty to
ensure the break: čl. 173 st. 1 tač. tt fines an employer that "radniku ne osigura odmor u toku radnog
vremena u skladu s članom 58 ovog zakona".

Conditions encoded: a worker whose daily working time is more than 240 and less than 360 minutes. No
exception: st. 6 ("Odmor u toku radnog vremena organizuje se na način kojim se osigurava da se rad ne
prekida, ako priroda posla ne dozvoljava prekid rada.") says how the break is organised, and st. 7 leaves
"Način i vrijeme korištenja odmora" to the general act and the contract, which cannot set aside st. 2 and
st. 4. Complying means a break of at least 15 minutes placed as st. 4 and st. 5 allow. -/
def breakDuty : Norm Situation Break :=
  { source := src "čl. 58 st. 2",
    enacted := 20200101,
    scope := fun s => 240 < s.dailyMinutes ∧ s.dailyMinutes < 360,
    deontic := .duty fun s b => 15 ≤ b.length ∧ Placed s b }

/-- The witness: a worker whose working time that day is 4 hours 10 minutes (250 minutes), e.g. a
part-time worker (čl. 34 st. 1, čl. 48 st. 1: part-time work of at least a quarter of full weekly time,
here 20 h 50 min a week over five days). It is more than four and less than six hours, so čl. 58 st. 2
governs. The break must begin no earlier than minute 120 and end no later than minute 130: a window of 10
minutes, which holds no break of 15. -/
theorem defect : ImpossibleDuty breakDuty :=
  ⟨⟨250⟩, Norm.applies_of_no_exceptions rfl (show 240 < 250 ∧ 250 < 360 by decide),
    fun b ⟨hlen, hstart, hend⟩ => by
      simp only at hend
      omega⟩

/-- Control: from 255 minutes on, a 15-minute break at minute 120 fits, so the defect is confined to
working days of more than 240 and less than 255 minutes. -/
theorem meetable_from_255 (s : Situation) (h : 255 ≤ s.dailyMinutes) :
    15 ≤ (Break.mk 120 15).length ∧ Placed s (Break.mk 120 15) :=
  ⟨Nat.le_refl _, Nat.le_refl _, by simp only; omega⟩

end BihLaw.Findings.Bih0144
