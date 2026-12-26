import BihLaw.Defeasible

/-!
# BIH-3390 (rejected): new prices under a contract of allotment

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

Čl. 893:
* st. 1: "Ugostitelj ne može menjati ugovorene cene ako o tome ne obavesti turističku agenciju najmanje šest meseci unapred,
  osim u slučaju promene u kursu razmena valuta koje utiču na ugovorenu cenu."
* st. 2: "Nove cene mogu se primenjivati po isteku mesec dana od njihove dostave turističkoj agenciji."

St. 1 says when the agreed prices may be changed, st. 2 from when prices so changed ('nove cene') apply. Both periods are kept
together, and st. 2 alone holds for the exchange rate, where st. 1 asks for no notice (`not_genuine`). The same result follows if
st. 2 is only for the exchange rate (`no_collision_if_only_exchange_rate`). If st. 2 let any price apply after a month, whatever
st. 1 says, the two would collide (`conflict_if_free_standing`).
-/

namespace BihLaw.Findings.Bih3390

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A hotel keeper wants to charge other prices than those agreed in a contract of allotment, for services with no guest list
delivered and no reservation confirmed (st. 3, 4). Whole months before the day the prices are charged. -/
structure Prices where
  /-- The exchange rate changed so as to affect the agreed price (st. 1). -/
  exchangeRateChange : Bool
  /-- How long ago the agency was informed of the change; 0 if it was not (st. 1). -/
  monthsSinceNotice : Nat
  /-- How long ago the new prices were delivered to the agency; 0 if they were not (st. 2). -/
  monthsSinceDelivery : Nat
  deriving Repr

inductive Charge where
  | newPrices
  | agreedPrices
  deriving Repr, DecidableEq

/-- St. 1: no change of the agreed prices without six months' notice. The exchange rate is an exception ('osim u slučaju'). -/
def noChange : Norm Prices Charge :=
  { source := zoo "čl. 893 st. 1"
    scope := fun s => s.monthsSinceNotice < 6
    exceptions := [{ source := zoo "čl. 893 st. 1", holds := fun s => s.exchangeRateChange = true }]
    deontic := .duty fun _ c => c = .agreedPrices }

/-- St. 2: new prices may be applied a month after their delivery. 'Nove cene' are prices st. 1 let the hotel keeper change:
after six months' notice, or because of the exchange rate. -/
def mayApply : Norm Prices Charge :=
  { source := zoo "čl. 893 st. 2"
    scope := fun s => 1 ≤ s.monthsSinceDelivery ∧ (6 ≤ s.monthsSinceNotice ∨ s.exchangeRateChange = true)
    deontic := .permission fun _ c => c = .newPrices }

theorem not_genuine : ¬ GenuineConflict mayApply noChange := by
  intro ⟨s, h⟩
  have h1 : s.monthsSinceNotice < 6 := h.1.2.1.1
  cases h.1.1.1.2 with
  | inl h6 => exact absurd h1 (Nat.not_lt.2 h6)
  | inr hx => exact h.1.2.1.2 _ (List.mem_singleton.2 rfl) hx

/-- St. 2 has cases of its own: a change for the exchange rate, without any earlier notice. -/
theorem exchange_rate_case : mayApply.applies { exchangeRateChange := true, monthsSinceNotice := 0, monthsSinceDelivery := 1 } :=
  Norm.applies_of_no_exceptions rfl ⟨Nat.le_refl 1, Or.inr rfl⟩

/-- And a change announced seven months ago whose prices were delivered two months ago. -/
theorem announced_case : mayApply.applies { exchangeRateChange := false, monthsSinceNotice := 7, monthsSinceDelivery := 2 } :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl (by decide)⟩

/-! ## The other readings -/

/-- St. 2 if it were only for a change because of the exchange rate. -/
def mayApplyExchangeRate : Norm Prices Charge :=
  { mayApply with scope := fun s => 1 ≤ s.monthsSinceDelivery ∧ s.exchangeRateChange = true }

theorem no_collision_if_only_exchange_rate : ¬ GenuineConflict mayApplyExchangeRate noChange := by
  intro ⟨_, h⟩
  exact h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1.2

/-- St. 2 if it stood free of st. 1: any prices, a month after their delivery. -/
def mayApplyAlways : Norm Prices Charge :=
  { mayApply with scope := fun s => 1 ≤ s.monthsSinceDelivery }

/-- Prices delivered a month ago, with no word of a change before; the exchange rate is the same. The delivery itself informs
the agency, a month ahead. -/
theorem conflict_if_free_standing : GenuineConflict mayApplyAlways noChange := by
  refine ⟨{ exchangeRateChange := false, monthsSinceNotice := 1, monthsSinceDelivery := 1 },
    ⟨Norm.applies_of_no_exceptions rfl (Nat.le_refl 1), ⟨(by decide : 1 < 6), ?_⟩,
      .newPrices, rfl, fun h => Charge.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { exchangeRateChange := false, monthsSinceNotice := 7, monthsSinceDelivery := 1 })
        (Nat.le_refl 1) (by decide : ¬ 7 < 6))
      (not_moreSpecific_of (t := { exchangeRateChange := false, monthsSinceNotice := 0, monthsSinceDelivery := 0 })
        (by decide : 0 < 6) (by decide : ¬ 1 ≤ 0))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

end BihLaw.Findings.Bih3390
