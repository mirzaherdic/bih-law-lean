import BihLaw.Defeasible

/-!
# BIH-2027, cross-check (MH-1796)

Second formalization, written without reading `BihLaw.Findings.Bih2027` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1796 and the text in `corpus/`.

**The law** (Zakon o dugu, zaduživanju i garancijama u FBiH, čl. 45 st. 8): "Federalno ministarstvo finansija dužno je, u roku
ne kraćem od 30 dana i ne dužem od 90 dana od dana prijema potpunog zahtjeva za izdavanje garancije, izvršiti analizu
dokumentacije i procjenu rizika, te Vladi Federacije, uz informaciju o traženoj garanciji, dostaviti: …". The one extension is
st. 9, where an outside adviser assesses the risk. Čl. 49 applies čl. 45 to cantons, cities and municipalities.

**The rulebook** (Pravilnik o postupku izdavanja garancija, čl. 7 st. 1): the ministry or service of the issuer must, "u roku ne
kraćem od 30 dana i ne dužem od 90 dana od dana prijema propisno podnesenog zahtjeva i potpune dokumentacije, dostaviti …
informaciju o traženoj garanciji, izuzev u slučaju kada nije zaprimljena odluka odnosno mišljenje organa nadležnog za dodjelu
državne pomoći". While that decision has not arrived, the ministry need not inform within 90 days.

**Is the request complete without the decision?** Yes. Čl. 5 st. 3 and 4 list what the applicant files, and the state aid
decision is not in it; čl. 6 st. 1 i) has the issuer's authority obtain it ('uključujući pribavljanje mišljenja ili odluke
nadležnog organa, ako je primjenjivo') in the analysis after receipt. The items a) to e) of čl. 45 st. 8 do not contain it
either. So the law's 90 days run although the decision is missing.

**Readings.** The exception stands after 'informaciju o traženoj garanciji' and before 'kao i sljedeće'. Whether it lifts the
time limit or the duty to inform altogether, the ministry may under it have informed no one by day 90; the norm below takes the
narrower effect, informing after day 90. The exception is read as leave given by the rulebook to its addressee, not as mere silence.

**Other rules looked at.** Čl. 45 st. 3 ('vodeći računa o državnoj pomoći') is about the criteria of the risk assessment, and
čl. 46 st. 1 about the monitoring of the process; neither extends the time limit or lets a bylaw do so. Čl. 3 st. 1 e) of the
rulebook makes the decision a condition for issuing the guarantee, not for informing the Government.
-/

namespace BihLaw.Findings.Bih2027CrossCheck

open BihLaw

/-- Who issues the guarantee. -/
inductive Issuer where
  | federacija
  | kanton
  | gradOpcina
  deriving DecidableEq, Repr

/-- A request for a guarantee before the issuer's ministry of finance (or service). -/
structure Situation where
  issuer : Issuer
  /-- the request is duly filed and its documents (čl. 5 of the rulebook) complete -/
  complete : Bool
  /-- the day the complete request was received, `YYYYMMDD` -/
  received : Nat
  /-- the guarantee is one on which the state aid authority must decide ('ako je primjenjivo', čl. 6 st. 1 i) -/
  aidDecisionNeeded : Bool
  /-- that authority's decision or opinion has been received within the 90 days -/
  aidDecisionReceived : Bool
  /-- an outside adviser was engaged for the risk assessment (čl. 45 st. 5, 9) -/
  adviser : Bool
  deriving DecidableEq, Repr

/-- The day, counted from the receipt of the complete request, on which the Government is informed. -/
abbrev Day := Nat

def lawAct : String := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"

/-- Čl. 45 st. 9: with an outside adviser for the risk assessment, the time limit of st. 8 is a longer one. -/
def adviserExtension : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .law, act := lawAct
      gazette := "Službene novine Federacije BiH 45/25", article := "čl. 45 st. 9" }
  holds s := s.adviser = true

/-- Čl. 45 st. 8 (with čl. 49): a complete request received while the law is in force (from 26. 6. 2025, čl. 94; čl. 90 st. 3
would add pending ones). The Government is informed not before day 30 and not after day 90. -/
def informWithin90 : Norm Situation Day where
  source :=
    { jurisdiction := .fbih, rank := .law, act := lawAct
      gazette := "Službene novine Federacije BiH 45/25", article := "čl. 45 st. 8" }
  enacted := 20250626
  scope s := s.complete = true ∧ 20250626 ≤ s.received
  exceptions := [adviserExtension]
  deontic := .duty fun _ d => 30 ≤ d ∧ d ≤ 90

/-- Čl. 7 st. 1, 'izuzev …', with čl. 6 st. 1 i): a duly filed request with complete documents, received while the rulebook
is in force (from 25. 12. 2025, čl. 15), a guarantee that needs the state aid decision, and that decision not received. The
ministry may inform the Government after day 90. -/
def aidExemption : Norm Situation Day where
  source :=
    { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija"
      gazette := "Službene novine Federacije BiH 98/25", article := "čl. 7 st. 1; čl. 6 st. 1 tač. i" }
  enacted := 20251225
  scope s := s.complete = true ∧ 20251225 ≤ s.received ∧ s.aidDecisionNeeded = true ∧ s.aidDecisionReceived = false
  deontic := .permission fun _ d => 90 < d

/-- On 2. 3. 2026 the Federal Ministry of Finance receives a public company's complete request for a guarantee of the
Federation. The state aid authority's decision, which the ministry asked for, has not arrived. No outside adviser. -/
def witness : Situation := ⟨.federacija, true, 20260302, true, false, false⟩

/-- In `witness` the rulebook lets the ministry inform the Government on day 120; the law allows no day after the 90th. A
bylaw against its law, and the law has no clause giving way. -/
theorem conflict : GenuineConflict aidExemption informWithin90 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by unfold aidExemption; decide),
      ⟨by unfold informWithin90; decide, by
        intro e he hs
        cases he with
        | head => cases hs
        | tail _ h => cases h⟩,
      120, by show (90 : Nat) < 120; decide, by
        intro h
        have h2 : (120 : Nat) ≤ 90 := h.2
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Once the decision has been received the rulebook gives no leave, and the two do not collide. -/
theorem no_collision_once_received {s : Situation} (h : s.aidDecisionReceived = true) :
    ¬ Collide aidExemption informWithin90 s := by
  intro ⟨ha, _, _⟩
  have := ha.1.2.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih2027CrossCheck
