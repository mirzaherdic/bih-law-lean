import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0113, cross-check (MH-327)

Second formalization, written without reading `BihLaw.Findings.Bih0113` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17, 19/18, 54/19, 63/24, 45/25) and
`corpus/rs/odluka-o-izracunavanju-kapitala-banaka/` (6/24 with 70/26 applied; 70/26 does not touch
čl. 44–47).

**The provisions.** Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18,
54/19, 63/24, 45/25):

* čl. 38 st. 1: "Zabranjeno je banci da vrši isplatu dividendi po osnovu običnih akcija, … ako: … 2)
  banka ne ispunjava propisane stope adekvatnosti kapitala i uslove održavanja zaštitnih slojeva kapitala
  u skladu sa zakonom i propisima Agencije, …".
* čl. 38 st. 2: "Zabrana iz stava 1. ovog člana traje sve dok banka ne otkloni razloge zabrane isplate
  dobiti navedene u tom stavu."
* čl. 38 st. 5: "Agencija može donijeti akt kojim razrađuje razloge zabrane isplate dobiti banke."
  (it elaborates the grounds; it gives no power to lift the prohibition where a ground is met).
* čl. 37 st. 6: "Banka održava zaštitne slojeve kapitala na način propisan aktima Agencije."
* čl. 296: in force on the eighth day after publication (17. 1. 2017), so 25. 1. 2017.

Одлука о израчунавању капитала банака (Službeni glasnik Republike Srpske 6/24, 70/26), binding every bank
with its seat in RS licensed by the Agency (čl. 1 st. 2):

* čl. 44 st. 4: "Уколико банка не испуњава захтјеве из става 1. овог члана, примјењују се ограничења
  расподјеле из члана 46. ст. 2. и 3. ове одлуке …"; čl. 45 st. 5 says the same for the combined buffer.
* čl. 46 st. 2: a bank not meeting the combined buffer requirement "дужна је израчунавати максимални износ
  за расподјелу (МИР) и о томе обавијестити Агенцију".
* čl. 46 st. 3 tač. 1: "Банка прије израчунавања МИР-а … не смије … извршити расподјелу добити везану уз
  редовни основни капитал".
* čl. 46 st. 4: "МИР се израчунава множењем збира … са фактором … МИР се умањује за све активности које се
  односе на став 3. т. 1-3. овог члана." (factor 0, 0,2, 0,4 or 0,6 by quartile, st. 6).
* čl. 46 st. 8: a bank not meeting the requirement that "намјерава расподијелити неку од своје расположиве
  добити … о томе обавјештава Агенцију и доставља сљедеће информације", including the МИР and the amount
  it means to pay as dividends (tač. 4 podtač. 1).
* čl. 46 st. 10 tač. 1: a distribution related to CET1 includes "исплату дивиденди у готовини".
* čl. 46 st. 11: a bank is deemed not to meet the combined buffer if its capital does not suffice for the
  buffer and the requirements of čl. 38 st. 1 t. 1–3 with the additional requirements together.
* čl. 47 st. 4 tač. 2: where the Agency does not approve the capital conservation plan it may prescribe
  "строжа правила за расподјелу од утврђених у члану 46.": an exception to the permission.
* čl. 149 st. 1, 2: in force on the eighth day after publication (23. 1. 2024), so 31. 1. 2024; banks to
  comply by 30. 6. 2024.

**The collision.** A bank meets its minimum capital rates but not the combined buffer requirement. It
calculates a МИР greater than zero, notifies the Agency with the information of čl. 46 st. 8, and pays a
cash dividend on ordinary shares no greater than the МИР. The decision allows it; čl. 38 st. 1 tač. 2 of
the law forbids any dividend while the bank does not meet the conditions of maintaining the buffers, until
it removes the reason (st. 2).

**Priority.** A law and a bylaw of Republika Srpska; neither yields to the other. Genuine
(`unsettled_of_rank_ne`); the law prevails as the higher norm (`law_prevails`).

**Readings.**

* The decision's permission to distribute up to the МИР is implied, not stated: st. 3 forbids a
  distribution only "прије израчунавања МИР-а", st. 4 deducts distributions from the МИР, st. 8 provides
  for a bank that "намјерава расподијелити" dobit. Read as: after calculating the МИР and notifying the
  Agency, a distribution up to the МИР is allowed.
* čl. 38 st. 1 lists its grounds with "i" before tač. 6; read as alternatives (each is a "razlog zabrane",
  st. 2), not as conditions that must all hold.
* "ne ispunjava propisane stope … i uslove održavanja zaštitnih slojeva kapitala u skladu sa zakonom i
  propisima Agencije": the Agency's rules say what the buffers are and when they are not met (čl. 46
  st. 11); a bank that does not meet the combined buffer does not meet those conditions. The words
  "u skladu sa … propisima Agencije" do not let the Agency's rules decide what follows from it.
* The other grounds of čl. 38 st. 1 would only widen the prohibition; left out for both norms alike.
-/

namespace BihLaw.Findings.Bih0113CrossCheck

open BihLaw

/-- A bank with its seat in RS deciding on a dividend. -/
structure Situation where
  /-- the bank has its seat in RS and the Agency's licence (decision čl. 1 st. 2) -/
  rsBank : Bool
  /-- it meets the combined buffer requirement (decision čl. 45 st. 3, čl. 46 st. 11), i.e. the
  conditions of maintaining the buffers of ZB RS čl. 38 st. 1 tač. 2 -/
  combinedBufferMet : Bool
  /-- it has calculated the МИР (decision čl. 46 st. 2–6) -/
  mirCalculated : Bool
  /-- it has notified the Agency with the information of čl. 46 st. 8 -/
  agencyNotified : Bool
  /-- the МИР calculated, in KM -/
  mir : Nat
  /-- the Agency has prescribed stricter distribution rules for this bank (decision čl. 47 st. 4 tač. 2) -/
  stricterRules : Bool
  deriving Repr, DecidableEq

/-- What the bank pays. -/
structure Conduct where
  /-- the cash dividend on ordinary shares, in KM -/
  dividend : Nat
  deriving Repr, DecidableEq

def zbSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def capSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о израчунавању капитала банака",
    gazette := "Službeni glasnik Republike Srpske 6/24, 70/26", article }

/-- ZB RS čl. 38 st. 1 tač. 2, st. 2: "Zabranjeno je banci da vrši isplatu dividendi po osnovu običnih
akcija, … ako: … 2) banka ne ispunjava propisane stope adekvatnosti kapitala i uslove održavanja
zaštitnih slojeva kapitala u skladu sa zakonom i propisima Agencije"; until the reason is removed.
Conditions: an RS bank not meeting the buffers. Duty: pay no dividend. -/
def prohibition : Norm Situation Conduct :=
  { source := zbSrc "čl. 38 st. 1 tač. 2, st. 2",
    enacted := 20170125,
    scope := fun s => s.rsBank = true ∧ s.combinedBufferMet = false,
    deontic := .duty fun _ c => c.dividend = 0 }

/-- Decision čl. 47 st. 4 tač. 2: the Agency "прописује за ту банку строжа правила за расподјелу". -/
def stricter : Exception Situation :=
  { source := capSrc "čl. 47 st. 4 tač. 2", holds := fun s => s.stricterRules = true }

/-- Decision čl. 44 st. 4, čl. 46 st. 2–4, 8: a bank that does not meet the buffer requirements
calculates the МИР, may not distribute "прије израчунавања МИР-а", the МИР "се умањује за све
активности" of st. 3, and a bank that "намјерава расподијелити" dobit notifies the Agency. Conditions:
an RS bank, combined buffer not met, МИР calculated, Agency notified. Allows: a dividend up to the МИР.
Exception: stricter rules under čl. 47 st. 4 tač. 2. -/
def mirPermission : Norm Situation Conduct :=
  { source := capSrc "čl. 44 st. 4, čl. 46 st. 2, 3, 4, 8",
    enacted := 20240131,
    scope := fun s => s.rsBank = true ∧ s.combinedBufferMet = false ∧ s.mirCalculated = true ∧
      s.agencyNotified = true,
    exceptions := [stricter],
    deontic := .permission fun s c => c.dividend ≤ s.mir }

/-- The witness: buffer not met, МИР of 100 000 KM calculated and notified, no stricter rules. -/
def witness : Situation :=
  { rsBank := true, combinedBufferMet := false, mirCalculated := true, agencyNotified := true,
    mir := 100000, stricterRules := false }

theorem collide : Collide mirPermission prohibition witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [mirPermission] at he
    subst he
    simp [stricter, witness]
  · intro e he; cases he
  · refine ⟨{ dividend := 100000 }, ?_, ?_⟩
    · show (100000 : Nat) ≤ 100000
      decide
    · show ¬ ((100000 : Nat) = 0)
      decide

theorem unsettled : ¬ Settled mirPermission prohibition ∧ ¬ Settled prohibition mirPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails prohibition mirPermission witness :=
  (superior_beats_posterior (a := prohibition) (b := mirPermission) rfl (by decide) (fun h => h)
    (fun h => h) collide.2.1 collide.1).2

/-- A bank in RS that meets its capital rates but not the combined buffer requirement calculates a МИР of
100 000 KM, notifies the Agency and pays that much as a cash dividend. The decision (čl. 44 st. 4,
čl. 46) allows a distribution up to the МИР; ZB RS čl. 38 st. 1 tač. 2 and st. 2 forbid every dividend
until the buffer conditions are met. Bylaw against law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict mirPermission prohibition :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0113CrossCheck
