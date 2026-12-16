import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0106, cross-check (MH-327)

Second formalization, written without reading `BihLaw.Findings.Bih0106` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 28 is as in 27/17) and
`corpus/fbih/odluka-o-izracunavanju-kapitala-banke/` (98/23 with the Ispravka 13/24).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 28 st. 1: "Banka ne smije isplaćivati dobit ili dividendu po osnovu običnih dionica, … u
  slјedećim slučajevima ako: … b) banka ne ispunjava stope kapitala i zaštitne slojeve kapitala
  propisane aktima Agencije, …".
* čl. 28 st. 2: "Zabrana isplata traje sve dok banka ne otkloni razloge zabrane iz stava (1) ovog
  člana."
* čl. 28 st. 5: "Agencija će propisati dodatne uslove zabrane isplate dobiti banke." (more grounds of
  the prohibition, not exceptions to it).
* čl. 27 st. 6: "Banka održava i zaštitne slojeve kapitala, na način propisan aktima Agencije …".
* čl. 254: in force on the eighth day after publication (12. 4. 2017), so 20. 4. 2017.

Odluka o izračunavanju kapitala banke (Službene novine Federacije BiH 98/23, 13/24), binding every bank
with its seat in FBiH licensed by the Agency (čl. 1 st. 2):

* čl. 45 st. 7: the combined buffer requirement is the conservation buffer (čl. 44, 2,5 %) increased by
  the other buffers as applicable.
* čl. 45 st. 9: "Ako banka ne uspije u potpunosti ispuniti zahtjev iz stava (7) ovog člana, primjenjuju
  se ograničenja raspodjele iz člana 46. st. (2) i (3) ove odluke."
* čl. 46 st. 2: a bank not meeting the combined buffer requirement "dužna je izračunavati najveći
  raspodjeljivi iznos (… NRI) i obavijestiti Agenciju".
* čl. 46 st. 3 tač. a: it "ne smiju prije izračunavanja NRI-a … izvršiti raspodjelu dobiti vezano uz
  redovni osnovni kapital".
* čl. 46 st. 4: "NRI se izračunava množenjem zbira … sa faktorom … NRI se umanjuje za sve aktivnosti iz
  stava (3) tač. a), b) i c) ovog člana." (factor 0, 0,2, 0,4 or 0,6 by quartile, st. 6).
* čl. 46 st. 8: a bank not meeting the requirement that "namjerava raspodijeliti neku od svoje
  raspoložive dobiti … o tome obavještava Agenciju i dostavlja sljedeće informacije", including the NRI
  and the amount it means to pay as dividends (tač. d podtač. 1).
* čl. 46 st. 10 tač. a: a distribution related to CET1 includes "isplatu dividendi u gotovini".
* čl. 47 st. 4 tač. b: where the Agency does not approve the capital conservation plan it may prescribe
  "stroža pravila za raspodjelu od utvrđenih u članu 46.": an exception to the permission.
* čl. 150: in force on the eighth day after publication (20. 12. 2023), applied from 30. 6. 2024.

**The collision.** A bank meets its minimum capital rates but not the combined buffer requirement. It
calculates an NRI greater than zero (its spare CET1 lies above the lowest quartile, and it has profit not
included in CET1), notifies the Agency with the information of čl. 46 st. 8, and pays a cash dividend on
ordinary shares no greater than the NRI. The decision allows that payment; čl. 28 st. 1 tač. b of the law
forbids any dividend while the buffers are not met, and st. 2 keeps the prohibition until the bank
removes its reason.

**Priority.** A law and a bylaw of the Federation; neither yields to the other (čl. 28 st. 5 lets the
Agency add grounds of prohibition, not relax it). Genuine (`unsettled_of_rank_ne`); the law prevails as
the higher norm (`law_prevails`).

**Readings.**

* The decision's permission to distribute up to the NRI is implied, not stated: st. 3 forbids a
  distribution only "prije izračunavanja NRI-a", st. 4 deducts distributions from the NRI, and st. 8
  provides for a bank that "namjerava raspodijeliti" dobit and reports the amount. Read as: after
  calculating the NRI and notifying the Agency, a distribution up to the NRI is allowed.
* "ne ispunjava stope kapitala i zaštitne slojeve kapitala" under the negation is met when the bank fails
  either: a bank that meets the rates and not the combined buffer does not meet "the rates and the
  buffers". The combined buffer requirement (čl. 45 st. 7) is the buffers "propisane aktima Agencije".
* The other grounds of čl. 28 st. 1 (tač. a, c–f) would only widen the prohibition; left out for both
  norms alike, as are the payments of st. 3 tač. b and c.
* The witness falls after 30. 6. 2024, when the decision applies.
-/

namespace BihLaw.Findings.Bih0106CrossCheck

open BihLaw

/-- A bank with its seat in FBiH deciding on a dividend. -/
structure Situation where
  /-- the bank has its seat in FBiH and the Agency's licence (decision čl. 1 st. 2; ZoB čl. 2) -/
  fbihBank : Bool
  /-- it meets the combined buffer requirement (decision čl. 45 st. 7), i.e. the buffers of ZoB čl. 28
  st. 1 tač. b -/
  combinedBufferMet : Bool
  /-- it has calculated the NRI (decision čl. 46 st. 2–6) -/
  nriCalculated : Bool
  /-- it has notified the Agency with the information of čl. 46 st. 8 -/
  agencyNotified : Bool
  /-- the NRI calculated, in KM -/
  nri : Nat
  /-- the Agency has prescribed stricter distribution rules for this bank (decision čl. 47 st. 4 tač. b) -/
  stricterRules : Bool
  deriving Repr, DecidableEq

/-- What the bank pays. -/
structure Conduct where
  /-- the cash dividend on ordinary shares, in KM -/
  dividend : Nat
  deriving Repr, DecidableEq

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def capSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o izračunavanju kapitala banke",
    gazette := "Službene novine Federacije BiH 98/23, 13/24", article }

/-- ZoB čl. 28 st. 1 tač. b, st. 2: "Banka ne smije isplaćivati dobit ili dividendu po osnovu običnih
dionica … ako: … b) banka ne ispunjava stope kapitala i zaštitne slojeve kapitala propisane aktima
Agencije"; the prohibition lasts until the reason is removed. Conditions: an FBiH bank not meeting the
buffers. Duty: pay no dividend. -/
def prohibition : Norm Situation Conduct :=
  { source := zobSrc "čl. 28 st. 1 tač. b, st. 2",
    enacted := 20170420,
    scope := fun s => s.fbihBank = true ∧ s.combinedBufferMet = false,
    deontic := .duty fun _ c => c.dividend = 0 }

/-- Decision čl. 47 st. 4 tač. b: the Agency "propisuje za tu banku stroža pravila za raspodjelu". -/
def stricter : Exception Situation :=
  { source := capSrc "čl. 47 st. 4 tač. b", holds := fun s => s.stricterRules = true }

/-- Decision čl. 45 st. 9, čl. 46 st. 2–4, 8: a bank that does not meet the combined buffer requirement
calculates the NRI, may not distribute "prije izračunavanja NRI-a", the NRI "se umanjuje za sve
aktivnosti" of st. 3, and a bank that "namjerava raspodijeliti" dobit notifies the Agency. Conditions: an
FBiH bank, combined buffer not met, NRI calculated, Agency notified. Allows: a dividend up to the NRI.
Exception: stricter rules under čl. 47 st. 4 tač. b. -/
def mdaPermission : Norm Situation Conduct :=
  { source := capSrc "čl. 45 st. 9, čl. 46 st. 2, 3, 4, 8",
    enacted := 20231228,
    scope := fun s => s.fbihBank = true ∧ s.combinedBufferMet = false ∧ s.nriCalculated = true ∧
      s.agencyNotified = true,
    exceptions := [stricter],
    deontic := .permission fun s c => c.dividend ≤ s.nri }

/-- The witness: buffer not met, NRI of 100 000 KM calculated and notified, no stricter rules. -/
def witness : Situation :=
  { fbihBank := true, combinedBufferMet := false, nriCalculated := true, agencyNotified := true,
    nri := 100000, stricterRules := false }

theorem collide : Collide mdaPermission prohibition witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [mdaPermission] at he
    subst he
    simp [stricter, witness]
  · intro e he; cases he
  · refine ⟨{ dividend := 100000 }, ?_, ?_⟩
    · show (100000 : Nat) ≤ 100000
      decide
    · show ¬ ((100000 : Nat) = 0)
      decide

theorem unsettled : ¬ Settled mdaPermission prohibition ∧ ¬ Settled prohibition mdaPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails prohibition mdaPermission witness :=
  (superior_beats_posterior (a := prohibition) (b := mdaPermission) rfl (by decide) (fun h => h)
    (fun h => h) collide.2.1 collide.1).2

/-- A bank that meets its capital rates but not the combined buffer requirement calculates an NRI of
100 000 KM, notifies the Agency and pays that much as a cash dividend. The decision (čl. 45 st. 9,
čl. 46) allows a distribution up to the NRI; ZoB čl. 28 st. 1 tač. b and st. 2 forbid every dividend
until the buffers are met. Bylaw against law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict mdaPermission prohibition :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0106CrossCheck
