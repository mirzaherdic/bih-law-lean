import BihLaw.Defeasible

/-!
# BIH-4463, cross-check (MH-3967)

Second formalization, written from the claim and the articles in `corpus/` only.

A beneficiary serves a final sentence of exactly six months. Canton čl. 164 st. 1 stops the rights for a sentence 'duže od šest mjeseci', federal
čl. 14 st. 1 for one 'u trajanju od šest mjeseci i duže'. Sentences of six months or more are pronounced in full months (FBiH Krivični zakon čl. 43
st. 2), so the two lines part at six months only (`collide_only_at_six`).

Čl. 164 st. 1 is itself a bar. What it allows comes from the canton's rules that give the right and its monthly payment (čl. 135, 161): the bar is their
exception and does not reach six months. Side by side, the two bars alone would not collide (`bars_alone_do_not_clash`).

The main doubt is federal čl. 4: cantons 'proširuju obim prava' of the federal law. If the canton's milder bar is such a widening, nothing collides
(`no_collision_if_widening`).
-/

namespace BihLaw.Findings.Bih4463CrossCheck

structure Situation where
  /-- A right to a monthly benefit of both laws (canton čl. 135 t. 1 to 3, federal čl. 11 st. 1 tač. a, c, e) is granted. -/
  rightGranted : Bool
  citizen : Bool
  residentInCanton : Bool
  /-- Convicted by a final judgment and serving the sentence of prison now. -/
  servingFinalSentence : Bool
  /-- Length of that sentence in months. -/
  sentenceMonths : Nat
  /-- Canton čl. 133, 165: war crimes, the constitutional order. -/
  barredOffence : Bool
  /-- Canton čl. 164 st. 2: in custody, before a final judgment. -/
  inCustody : Bool
  /-- Canton čl. 8 st. 1: the same right under other rules. -/
  sameRightElsewhere : Bool
  /-- `YYYYMMDD`; the federal law is applied from 1. 1. 2024 (čl. 58). -/
  date : Nat

/-- Whether the benefit for the month is paid to the beneficiary. -/
inductive Month where
  | paid
  | notPaid
  deriving DecidableEq

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
    article := article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23"
    article := article }

/-- Čl. 135 ('Civilne žrtve rata imaju po ovom zakonu slijedeća prava') and 161 ('isplaćuju se u mjesečnim iznosima'), for citizens residing in the
canton (čl. 132 st. 1). Exceptions: čl. 164 st. 1 'Korisniku prava osuđenom pravomoćnom sudskom presudom na kaznu zatvora duže od šest mjeseci ne
pripadaju ta prava za vrijeme dok se nalazi na izdržavanju kazne'; custody (st. 2); čl. 133, 165; čl. 8 st. 1. -/
def mayReceive : Norm Situation Month where
  source := cantonLaw "čl. 164 st. 1, čl. 135, 161"
  scope := fun s => s.rightGranted = true ∧ s.citizen = true ∧ s.residentInCanton = true
  exceptions :=
    [ ⟨cantonLaw "čl. 164 st. 1", fun s => s.servingFinalSentence = true ∧ 6 < s.sentenceMonths⟩,
      ⟨cantonLaw "čl. 164 st. 2", fun s => s.inCustody = true⟩,
      ⟨cantonLaw "čl. 133, 165", fun s => s.barredOffence = true⟩,
      ⟨cantonLaw "čl. 8 st. 1", fun s => s.sameRightElsewhere = true⟩ ]
  deontic := .permission fun _ c => c = .paid

/-- Čl. 14 st. 1: 'Korisniku prava, osuđenom pravomoćnom sudskom presudom na kaznu zatvora u trajanju od šest mjeseci i duže, ne pripadaju ta prava za
vrijeme dok se nalazi na izdržavanju kazne.' The rights of čl. 11 st. 1 tač. a to e 'ostvaruju se po ovom zakonu' (čl. 11 st. 2). -/
def notFromSixMonths : Norm Situation Month where
  source := federalLaw "čl. 14 st. 1, čl. 11 st. 2"
  scope := fun s => s.rightGranted = true ∧ s.citizen = true ∧ s.residentInCanton = true ∧ s.servingFinalSentence = true ∧
    6 ≤ s.sentenceMonths ∧ 20240101 ≤ s.date
  deontic := .duty fun _ c => c = .notPaid

/-- In 2026 a civilian victim of war from Grude, with the disability allowance, serves a final sentence of six months for an offence against traffic
safety. -/
def witness : Situation where
  rightGranted := true
  citizen := true
  residentInCanton := true
  servingFinalSentence := true
  sentenceMonths := 6
  barredOffence := false
  inCustody := false
  sameRightElsewhere := false
  date := 20260615

/-- **The conflict.** The canton's law still gives the allowance for the month, since six months are not longer than six months; the federal law says
that it is not due. Two legal orders, and neither article gives way by its words. -/
theorem conflict : GenuineConflict mayReceive notFromSixMonths := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide, by decide⟩, .paid, rfl, ?_⟩, ?_⟩
  · simp [mayReceive, witness]
  · intro h
    cases h
  · exact unsettled_of_order_ne (by simp [mayReceive, notFromSixMonths, cantonLaw, federalLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The two rules meet only at exactly six months. -/
theorem collide_only_at_six (s : Situation) (h : Collide mayReceive notFromSixMonths s) : s.sentenceMonths = 6 := by
  have hb := h.2.1.1
  have he := h.1.2 _ (List.mem_cons_self ..)
  simp only [notFromSixMonths] at hb
  have hle : ¬ 6 < s.sentenceMonths := fun hl => he ⟨hb.2.2.2.1, hl⟩
  have := hb.2.2.2.2.1
  omega

/-- The canton's bar alone, without the rules that give the right. -/
def cantonalBar : Norm Situation Month where
  source := cantonLaw "čl. 164 st. 1"
  scope := fun s => s.rightGranted = true ∧ s.servingFinalSentence = true ∧ 6 < s.sentenceMonths
  deontic := .duty fun _ c => c = .notPaid

theorem bars_alone_do_not_clash (s : Situation) : ¬ Collide cantonalBar notFromSixMonths s :=
  fun hc => hc.2.2 .notPaid ⟨rfl, rfl⟩

/-- The reading not taken: a right the canton keeps alive longer is a widening under federal čl. 4, so the federal bar does not reach it. -/
def notFromSixMonthsUnlessWidened : Norm Situation Month :=
  { notFromSixMonths with
    exceptions := [⟨federalLaw "čl. 4", fun s => s.sentenceMonths ≤ 6⟩] }

theorem no_collision_if_widening (s : Situation) : ¬ Collide mayReceive notFromSixMonthsUnlessWidened s := by
  intro hc
  have hle := hc.2.1.2 _ (List.mem_cons_self ..)
  have he := hc.1.2 _ (List.mem_cons_self ..)
  have hb := hc.2.1.1
  simp only [notFromSixMonthsUnlessWidened, notFromSixMonths] at hb hle
  exact he ⟨hb.2.2.2.1, by omega⟩

end BihLaw.Findings.Bih4463CrossCheck
