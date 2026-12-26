import BihLaw.Defeasible

/-!
# BIH-2028, cross-check (MH-1796)

Second formalization, written without reading `BihLaw.Findings.Bih2028` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1796 and the text in `corpus/`.

**The law** (Zakon o dugu, zaduživanju i garancijama u FBiH). Čl. 45 st. 8: the ministry informs the Government not before 30
and not after 90 days from the receipt of the complete request. St. 9: "U slučaju angažovanja profesionalnog vanjskog savjetnika
za procjenu rizika, rok iz stava (8) ovog člana bit će produžen za period potreban za procjenu rizika određen ugovorom sa
profesionalnim vanjskim savjetnikom." St. 5 and 6: the ministry may ask for an outside expert opinion when assessing the risk;
the adviser must have the expertise and be independent. Čl. 49 applies čl. 45 to cantons, cities and municipalities.

**The rulebook** (Pravilnik o postupku izdavanja garancija). Čl. 6 st. 4: the issuer's authority may engage "nezavisne
stručnjake, revizore ili druge vanjske savjetnike radi dodatne procjene rizika, …, u skladu sa članom 45. stav (5) Zakona".
Čl. 7 st. 1: it must inform the Government "u roku ne kraćem od 30 dana i ne dužem od 90 dana od dana prijema propisno
podnesenog zahtjeva i potpune dokumentacije, … izuzev u slučaju kada nije zaprimljena odluka odnosno mišljenje organa nadležnog
za dodjelu državne pomoći". That is its only exception; it knows the adviser and gives no longer time for one.

**Does the longer time fall outside the rulebook's 90 days?** Both periods run from the same day, the receipt of a complete
request. The adviser's opinion is not a document of the applicant (čl. 5), so the request is not incomplete without it. The
rulebook does not refer to čl. 45 st. 9 nor say 'ako Zakonom nije drugačije određeno'; čl. 1 says only that it is issued in
accordance with čl. 44. One could read the law's extension into čl. 7 because the law prevails; that is how the
conflict is resolved in practice (`law_prevails`), not a sign that the texts agree.
-/

namespace BihLaw.Findings.Bih2028CrossCheck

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
  /-- the request is duly filed and its documents complete -/
  complete : Bool
  /-- the day the complete request was received, `YYYYMMDD` -/
  received : Nat
  /-- a professional outside adviser has been engaged for the risk assessment (čl. 45 st. 5, 9; rulebook čl. 6 st. 4) -/
  adviser : Bool
  /-- the adviser has the expertise and independence of čl. 45 st. 6 -/
  adviserQualified : Bool
  /-- the days the adviser's contract sets for the risk assessment -/
  contractDays : Nat
  /-- the state aid authority must decide on the guarantee and its decision or opinion has not been received -/
  aidDecisionMissing : Bool
  deriving DecidableEq, Repr

/-- The day, counted from the receipt of the complete request, on which the Government is informed. -/
abbrev Day := Nat

/-- Čl. 45 st. 9 with st. 5, 6, 8 and čl. 49: a complete request received while the law is in force (from 26. 6. 2025, čl. 94)
and a qualified outside adviser engaged for the risk assessment. The ministry may inform the Government from day 30 up to day
90 plus the days of the adviser's contract. -/
def extended : Norm Situation Day where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 45/25", article := "čl. 45 st. 9" }
  enacted := 20250626
  scope s := s.complete = true ∧ 20250626 ≤ s.received ∧ s.adviser = true ∧ s.adviserQualified = true
  deontic := .permission fun s d => 30 ≤ d ∧ d ≤ 90 + s.contractDays

/-- Čl. 7 st. 1, 'izuzev u slučaju kada nije zaprimljena odluka odnosno mišljenje organa nadležnog za dodjelu državne pomoći'. -/
def aidException : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija"
      gazette := "Službene novine Federacije BiH 98/25", article := "čl. 7 st. 1" }
  holds s := s.aidDecisionMissing = true

/-- Čl. 7 st. 1: a duly filed request with complete documents, received while the rulebook is in force (from 25. 12. 2025,
čl. 15), with or without an adviser. The Government is informed from day 30 to day 90. -/
def atMost90 : Norm Situation Day where
  source :=
    { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija"
      gazette := "Službene novine Federacije BiH 98/25", article := "čl. 7 st. 1" }
  enacted := 20251225
  scope s := s.complete = true ∧ 20251225 ≤ s.received
  exceptions := [aidException]
  deontic := .duty fun _ d => 30 ≤ d ∧ d ≤ 90

/-- On 2. 3. 2026 the Federal Ministry of Finance receives a complete request for a guarantee of the Federation and engages an
independent adviser, whose contract sets 45 days for the risk assessment. The state aid decision has been received. -/
def witness : Situation := ⟨.federacija, true, 20260302, true, true, 45, false⟩

theorem duty_applies : atMost90.applies witness :=
  ⟨by unfold atMost90; decide, by
    intro e he hs
    cases he with
    | head => cases hs
    | tail _ h => cases h⟩

/-- In `witness` the law lets the ministry inform the Government up to day 135, so on day 120; the rulebook's last day is
the 90th. A bylaw against its law, and neither has a clause giving way to the other. -/
theorem conflict : GenuineConflict extended atMost90 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by unfold extended; decide), duty_applies,
      120, by show (30 : Nat) ≤ 120 ∧ 120 ≤ 90 + 45; decide, by
        intro h
        have h2 : (120 : Nat) ≤ 90 := h.2
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law's longer time is the one to apply. -/
theorem law_prevails : Prevails extended atMost90 witness :=
  (superior_beats_posterior (a := extended) (b := atMost90) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (by unfold extended; decide)) duty_applies).2

/-- While the state aid decision is missing the rulebook's limit does not apply, and the two do not collide. -/
theorem no_collision_while_aid_missing {s : Situation} (h : s.aidDecisionMissing = true) :
    ¬ Collide extended atMost90 s :=
  not_collide_of_defeated_right ⟨aidException, List.Mem.head _, h⟩

end BihLaw.Findings.Bih2028CrossCheck
