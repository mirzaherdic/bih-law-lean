import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0075, cross-check (MH-314)

Second formalization, written without reading `BihLaw.Findings.Bih0075` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` (39/14 with 59/22 and 50/24 applied; čl. 108 as replaced by
59/22 čl. 49 and amended by 50/24 čl. 5, čl. 100 as replaced by 59/22 čl. 43 and amended by 50/24
čl. 1).

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24):

* čl. 108 st. 1: "Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u iznosu od:
  … f) 11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM;
  g) 15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM."
* čl. 108 st. 2: the appellant pays "odgovarajući iznos naknade iz stava (1) … na osnovu podataka o
  procijenjenoj vrijednosti nabavke iz tenderske dokumentacije"; st. 3: for an appeal against one or
  more lots only, on the lot's value (or the sum of the lots appealed against).
* čl. 108 st. 5: if the estimated value "nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije
  objavljena", the fee is 2.000,00 KM.
* čl. 100 st. 3: if proof of the fee paid "u iznosu propisanom članom 108." is not delivered within
  the time for appeal, the contracting authority "odbacit će žalbu kao neurednu bez pozivanja žalioca
  na dopunu ili ispravak"; no appeal to the URŽ lies against that, only an administrative dispute.

**The collision.** An appeal in a procurement whose estimated value in the tender documents is
exactly 9 000 000,00 KM. Tač. f fixes the fee at 11 250 KM ("od 800.001,00 KM do 9.000.000,00 KM"),
tač. g at 15 000 KM ("jednaka ili veća od 9.000.000,00 KM"). The appellant cannot pay an amount that
is the one each point prescribes, and čl. 100 st. 3 makes the amount decisive: an appeal without proof
of the prescribed amount is rejected without a call to correct it. Same act, crossing scopes (f covers
800 001 – 8 999 999 KM, g everything above 9 000 000 KM), no priority clause: genuine (`conflict`).

**Readings.**

* "do 9.000.000,00 KM" includes 9 000 000,00 KM. The scale is built so: each band ends "do X,00"
  and the next begins "od X+1,00" (a "do 50.000,00", b "od 50.001,00 … do 80.000,00", c "od
  80.001,00", …), so every "do" bound is inside its band; otherwise 50 000,00 KM, 80 000,00 KM, …
  would have no fee at all. Tač. g alone is written "jednaka ili veća", which takes the same value.
* "vrijednost nabavke" in tač. g is the "procijenjena vrijednost nabavke" of the other points and of
  st. 2 (the only value the appellant has to go by is the one in the tender documents).
* Conduct is the amount paid. A fee fixed "u iznosu od" is honoured by paying that amount, not any
  amount at least as large: st. 2 speaks of "odgovarajući iznos", and čl. 100 st. 3 of the amount
  "propisan". Read as minimums only, paying 15 000 KM would honour both and the collision would be
  only that the appellant pays more than one point says (and that whether 11 250 KM suffices
  depends on which point the contracting authority applies under čl. 100 st. 3).
* Values are whole KM (`Nat`); the gaps between bands in fening (800 000,01 – 800 000,99 KM) are not
  modelled and do not matter here.
* St. 5 (value unknown or not published) is an exception to both points alike; st. 3 (appeal against
  lots) only changes which value is compared, so it is folded into `value`.
-/

namespace BihLaw.Findings.Bih0075CrossCheck

open BihLaw

/-- An appeal in a public procurement procedure. -/
structure Situation where
  /-- an appeal has been lodged -/
  appealLodged : Bool
  /-- the estimated value is known and published in the tender documents (st. 5 not met) -/
  valueKnown : Bool
  /-- the estimated value the fee is computed on (KM): the procurement's (st. 2) or the lots'
  appealed against (st. 3) -/
  value : Nat
  deriving Repr, DecidableEq

/-- The fee the appellant pays (KM). -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe
URŽ-u ili nije objavljena, naknada … plaća se u iznosu od 2.000,00 KM." -/
def valueUnknown : Exception Situation :=
  { source := src "čl. 108 st. 5", holds := fun s => s.valueKnown = false }

/-- čl. 108 st. 1 tač. f (with st. 2, 3): "Žalilac je obavezan platiti naknadu … u iznosu od
11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM". -/
def pointF : Norm Situation Conduct :=
  { source := src "čl. 108 st. 1 tač. f",
    scope := fun s => s.appealLodged = true ∧ 800001 ≤ s.value ∧ s.value ≤ 9000000,
    exceptions := [valueUnknown],
    deontic := .duty fun _ c => c = 11250 }

/-- čl. 108 st. 1 tač. g (with st. 2, 3): "15.000,00 KM kada je vrijednost nabavke jednaka ili veća
od 9.000.000,00 KM". -/
def pointG : Norm Situation Conduct :=
  { source := src "čl. 108 st. 1 tač. g",
    scope := fun s => s.appealLodged = true ∧ 9000000 ≤ s.value,
    exceptions := [valueUnknown],
    deontic := .duty fun _ c => c = 15000 }

/-- The witness: an appeal in a procurement estimated, in the tender documents, at 9 000 000 KM. -/
def witness : Situation := { appealLodged := true, valueKnown := true, value := 9000000 }

theorem collide : Collide pointF pointG witness := by
  refine ⟨⟨by simp [pointF, witness], ?_⟩, ⟨by simp [pointG, witness], ?_⟩, ?_⟩
  · intro e he
    simp [pointF] at he
    subst he
    simp [valueUnknown, witness]
  · intro e he
    simp [pointG] at he
    subst he
    simp [valueUnknown, witness]
  · intro c ⟨h1, h2⟩
    have : (11250 : Nat) = 15000 := Eq.trans (Eq.symm h1) h2
    exact absurd this (by decide)

/-- Neither point is narrower: 1 000 000 KM is only under f, 10 000 000 KM only under g. -/
theorem unsettled : ¬ Settled pointF pointG ∧ ¬ Settled pointG pointF :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { appealLodged := true, valueKnown := true, value := 1000000 })
      (by simp [pointF]) (by simp [pointG]))
    (not_moreSpecific_of (t := { appealLodged := true, valueKnown := true, value := 10000000 })
      (by simp [pointG]) (by simp [pointF]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An appeal in a procurement whose estimated value is exactly 9 000 000 KM: tač. f obliges the
appellant to pay 11 250 KM, tač. g 15 000 KM, and no amount is both. -/
theorem conflict : GenuineConflict pointF pointG :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0075CrossCheck
