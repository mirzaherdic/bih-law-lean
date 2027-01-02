import BihLaw.Defeasible

/-!
# BIH-4098 (rejected): the Central Bank may engage in no money market operation, securities of any kind included (Zakon o Centralnoj banci čl. 37) vs it invests foreign assets in liquid government and central bank securities (čl. 50 st. 2)

Decided in MH-3555.

**The text.**
* čl. 37: 'Centralna banka se neće uključivati u nikakve operacije na tržištu novca, uključujući tu i vrijednosne papire bilo koje vrste.'
* čl. 50 st. 2: 'Centralna banka investira stranu aktivu u skladu sa principima i praksom zdravog ulaganja i samo u likvidnim vrijednosnim papirima koje izdaje Vlada ili centralna banka zemlje u čijoj
  valuti su izraženi vrijednosni papiri.'
* čl. 31 st. 2 tač. b counts among the Bank's own assets 'sve mjenice, solo mjenice, uvjerenja o depozitu, obveznice i drugi dugovni vrijednosni papiri' of foreign issuers (E) and 'sve terminske kupovine ili
  ugovori o reotkupu koje sklapa Centralna banka' with or guaranteed by foreign central banks (F); čl. 34 st. 1 lets the Board acquire them.

**Why nothing collides.** Čl. 50 st. 2 orders foreign assets to be invested in one class of securities. It asks for no particular maturity. A liquid government bond with years to run is such a security and is
no money market instrument, so a bank that buys it keeps both articles (`not_genuine`).

**Čl. 50 st. 2 as a permission.** If it also allowed every security of its class, a six-month bill would be allowed there and forbidden by čl. 37 (`conflict_if_free_permission`). Against this: the sentence says
'samo' and limits the means; and čl. 31 st. 2 (E), (F) with čl. 34 st. 1 has the Bank itself hold foreign bills and conclude repurchase agreements, so čl. 37 leaves the operations on foreign
reserves out (`not_genuine_if_reserves_outside_ban`). If čl. 37 reached every dealing in securities, čl. 50 st. 2 would be the narrower rule and prevail (`settled_if_all_securities_banned`).
All of this is an inference: čl. 37 has no reference to čl. 31, 34 or 50, and the law does not define the money market.
-/

namespace BihLaw.Findings.Bih4098

open BihLaw

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

inductive Instrument where
  /-- a liquid treasury or central bank bill, traded on the money market (a fact outside the law) -/
  | shortBill
  /-- a liquid government bond with years to run -/
  | longBond
  /-- a short paper of a company, traded on the money market -/
  | companyPaper
  /-- a loan between banks for some days, no security -/
  | interbankLoan
  deriving DecidableEq, Repr

/-- Traded on the money market. -/
def Instrument.MoneyMarket (i : Instrument) : Prop := i ≠ .longBond

/-- A liquid security of a government or central bank in its own currency (čl. 50 st. 2). -/
def Instrument.Official (i : Instrument) : Prop := i = .shortBill ∨ i = .longBond

def Instrument.Security (i : Instrument) : Prop := i ≠ .interbankLoan

/-! ## The two duties as written: what the Bank buys -/

/-- The Bank has funds to place. -/
structure Placement where
  foreignAssets : Bool
  deriving DecidableEq, Repr

/-- čl. 37 (quoted above). No condition. Required: what the Bank buys is no money market instrument. -/
def ban : Norm Placement Instrument :=
  { source := src "čl. 37", scope := fun _ => True, deontic := .duty fun _ i => ¬ i.MoneyMarket }

/-- čl. 50 st. 2 (quoted above). Condition: foreign assets are invested. Required: a liquid government or central bank security. -/
def invest : Norm Placement Instrument :=
  { source := src "čl. 50 st. 2", scope := fun s => s.foreignAssets = true, deontic := .duty fun _ i => i.Official }

/-- Buying a government bond with years to run keeps both articles; the Bank need not stay out of the market. -/
theorem long_bond_keeps_both : ¬ Instrument.longBond.MoneyMarket ∧ Instrument.longBond.Official := ⟨fun h => h rfl, Or.inr rfl⟩

theorem not_genuine : ¬ GenuineConflict ban invest :=
  fun ⟨_, hc, _⟩ => hc.2.2 .longBond long_bond_keeps_both

/-! ## Controls: čl. 50 st. 2 as a permission for one purchase -/

structure Purchase where
  foreignAssets : Bool
  instrument : Instrument
  deriving DecidableEq, Repr

inductive Conduct where
  | buy
  | refrain
  deriving DecidableEq, Repr

def mayBuy : Norm Purchase Conduct :=
  { source := src "čl. 50 st. 2", scope := fun s => s.foreignAssets = true ∧ s.instrument.Official, deontic := .permission fun _ c => c = .buy }

def noMoneyMarket : Norm Purchase Conduct :=
  { source := src "čl. 37", scope := fun s => s.instrument.MoneyMarket, deontic := .duty fun _ c => c = .refrain }

/-- Six-month treasury bills of a foreign government. -/
def bill : Purchase := { foreignAssets := true, instrument := .shortBill }

/-- Side by side, a free permission and the ban would collide, and their conditions cross. -/
theorem conflict_if_free_permission : GenuineConflict mayBuy noMoneyMarket :=
  ⟨bill, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Instrument.noConfusion h),
      .buy, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { bill with instrument := .longBond }) ⟨rfl, Or.inr rfl⟩ (fun h => h rfl))
      (not_moreSpecific_of (t := { bill with foreignAssets := false }) (fun h => Instrument.noConfusion h) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 37 with the operations on foreign reserves that čl. 31 st. 2 (E), (F) and čl. 34 st. 1 give the Bank left out. -/
def noMoneyMarketButReserves : Norm Purchase Conduct :=
  { noMoneyMarket with exceptions := [{ source := src "čl. 34 st. 1, čl. 31 st. 2 tač. b (E), (F)", holds := fun s => s.foreignAssets = true }] }

theorem not_genuine_if_reserves_outside_ban : ¬ GenuineConflict mayBuy noMoneyMarketButReserves :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1.1.1

/-- čl. 37 if it reached every dealing in securities, on whatever market. -/
def noSecurities : Norm Purchase Conduct :=
  { noMoneyMarket with scope := fun s => s.instrument.MoneyMarket ∨ s.instrument.Security }

theorem settled_if_all_securities_banned : Settled mayBuy noSecurities :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (fun hi => h.2.elim (fun h => Instrument.noConfusion (h.symm.trans hi)) (fun h => Instrument.noConfusion (h.symm.trans hi))),
      { bill with foreignAssets := false }, Or.inl (fun h => Instrument.noConfusion h), fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4098
