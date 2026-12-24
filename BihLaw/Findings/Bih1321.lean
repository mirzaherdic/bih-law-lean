import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1321: the suit of a worker whose request was not granted, in Kanton 10: with no time limit (K10 čl. 114 st. 2, 116 st. 2) vs within a further 90 days (FBiH čl. 114 st. 2, 116 st. 2)

Formalized in MH-1001. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu (Službene novine Federacije BiH
26/16, 89/18, 23/20, 44/22, 39/24; "FBiH").

* K10 čl. 114 st. 2: 'Ako poslodavac u roku 30 dana od dana podnošenja zahtjeva za zaštitu prava ili postizanja dogovora o mirnom
  rješavanju spora iz članka 116. stavak 1. ovoga zakona ne udovolji tom zahtjevu, radnik može podnijeti tužbu pred mjerodavnim sudom.'
* FBiH čl. 114 st. 2: '… ne udovolji tom zahtjevu, radnik može u daljem roku od 90 dana podnijeti tužbu pred nadležnim sudom.'
* K10 čl. 116 st. 2, after a settlement that failed or did not end in time: 'radnik ima pravo podnijeti tužbu mjerodavnom sudu.' FBiH čl.
  116 st. 2: '… u rokovima iz člana 114. ovog zakona koji teku od dana okončanja postupka mirenja.'

**Readings.**
* The federal 'može u daljem roku od 90 dana' is a limit: a suit after it is not allowed. Otherwise the words would do nothing.
* The cantonal text allows the suit without a limit; its silence is not a gap the federal 90 days fill. The canton took the federal text
  over almost word for word and removed the period in both places, čl. 114 st. 2 ('u daljem roku od 90 dana') and čl. 116 st. 2 ('u
  rokovima iz člana 114. …'), with the whole of st. 3. And it writes a period for a suit where it wants one: čl. 12 st. 2, on
  discrimination, 'može u daljnjem roku od 30 dana podnijeti tužbu mjerodavnom sudu'. If the silence is read as a gap, nothing collides
  (`compatible_if_gap`).

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Decided in MH-1001: neither general labour law is a 'drugi zakon' for the other (reasons in
`BihLaw/Findings/Bih1320.lean`), so neither norm `yields`. The clause is encoded for what it does cover, a special law that regulates
the matter otherwise, as an exception to both norms. If the same words made both laws yield, the pair would still be unsettled
(`conflict_if_both_yield`); it is settled only if one law yields and the other does not (`Bih1320.settled_if_only_one_yields`).
Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a worker whose employer did not grant a request in the 30 days, or whose settlement procedure ended without success.
  Conduct: the day the suit is brought, in calendar days from the end of the 30 days or of the settlement procedure.
* Money claims are left out of both norms alike: they lapse in three years (čl. 115 of both), and FBiH čl. 114 st. 3 treats them apart.
* Suits for discrimination have their own period in both laws (čl. 12 st. 2): an exception to both.
-/

namespace BihLaw.Findings.Bih1321

open BihLaw.Patterns

/-- A worker in Kanton 10 who may turn to the court. -/
structure Case where
  /-- The worker asked the employer for the right within 30 days (čl. 114 st. 1 of both). -/
  requestInTime : Bool
  /-- The employer did not grant the request within 30 days (čl. 114 st. 2). -/
  notGranted : Bool
  /-- An agreed settlement procedure ended without success or did not end within 60 days (čl. 116 st. 2). -/
  settlementFailed : Bool
  /-- 'novčano potraživanje iz radnog odnosa' (čl. 115; FBiH čl. 114 st. 3) -/
  moneyClaim : Bool
  /-- A suit for discrimination (čl. 12). -/
  discrimination : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- Čl. 12 st. 2 of both laws: a suit for discrimination within its own period of 30 days. -/
def discriminationSuit (src : Source) : Exception Case := { source := src, holds := fun s => s.discrimination = true }

/-- The conditions of čl. 114 st. 2, the same in both laws. -/
def refused (s : Case) : Prop := s.requestInTime = true ∧ s.notGranted = true ∧ s.moneyClaim = false

/-- The conditions of čl. 116 st. 2, the same in both laws. -/
def unsettledDispute (s : Case) : Prop := s.requestInTime = true ∧ s.settlementFailed = true ∧ s.moneyClaim = false

/-- K10 čl. 114 st. 2 (quoted above): the suit is allowed on any day.

Conditions encoded: a request in time, not granted in 30 days, no money claim. Exceptions: čl. 1 and 12 st. 2. -/
def cantonalSuit : Norm Case (Qty .calendarDay) :=
  { source := k10Src "čl. 114 st. 2"
    enacted := 20220921
    scope := refused
    exceptions := [specialLaw (k10Src "čl. 1"), discriminationSuit (k10Src "čl. 12 st. 2")]
    deontic := .permission fun _ _ => True }

/-- FBiH čl. 114 st. 2 (quoted above): the suit is brought within 90 days.

Conditions encoded: the same as `cantonalSuit`. -/
def federalSuit : Norm Case (Qty .calendarDay) :=
  { source := fbihSrc "čl. 114 st. 2"
    scope := refused
    exceptions := [specialLaw (fbihSrc "čl. 1"), discriminationSuit (fbihSrc "čl. 12 st. 2")]
    deontic := atMost fun _ => days 90 }

/-- K10 čl. 116 st. 2 (quoted above): after a failed settlement the suit is allowed on any day. -/
def cantonalAfterSettlement : Norm Case (Qty .calendarDay) :=
  { cantonalSuit with source := k10Src "čl. 116 st. 2", scope := unsettledDispute }

/-- FBiH čl. 116 st. 2 (quoted above): after a failed settlement within the period of čl. 114. -/
def federalAfterSettlement : Norm Case (Qty .calendarDay) :=
  { federalSuit with source := fbihSrc "čl. 116 st. 2", scope := unsettledDispute }

/-- A dismissed worker asked in time for the dismissal to be withdrawn; the employer did not answer in 30 days. -/
def witness : Case :=
  { requestInTime := true, notGranted := true, settlementFailed := false, moneyClaim := false, discrimination := false,
    specialLaw := false }

/-- The same worker, after a settlement procedure that failed. -/
def witnessSettlement : Case := { witness with settlementFailed := true }

theorem collision : Collide cantonalSuit federalSuit witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, days 120, trivial, ?_⟩
  · simp [cantonalSuit, specialLaw, discriminationSuit, witness]
  · simp [federalSuit, specialLaw, discriminationSuit, witness]
  · show ¬ (120 ≤ 90); decide

/-- A worker dismissed in Tomislavgrad asks the employer in time to withdraw the dismissal, gets no answer in 30 days, and sues on the
120th day after that. The cantonal law allows the suit, the federal law only until the 90th day. -/
theorem conflict : GenuineConflict cantonalSuit federalSuit :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same after a settlement procedure that failed (čl. 116 st. 2 of both laws). -/
theorem conflict_after_settlement : GenuineConflict cantonalAfterSettlement federalAfterSettlement := by
  refine ⟨witnessSettlement, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, days 120, trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [cantonalAfterSettlement, cantonalSuit, specialLaw, discriminationSuit, witnessSettlement, witness]
  · simp [federalAfterSettlement, federalSuit, specialLaw, discriminationSuit, witnessSettlement, witness]
  · show ¬ (120 ≤ 90); decide

/-- Control: if 'drugim zakonom' in čl. 1 reached the other labour law in both laws, each would yield to the other and the conflict
would stand. -/
theorem conflict_if_both_yield :
    GenuineConflict { cantonalSuit with yields := fun src => src.jurisdiction = .fbih }
      { federalSuit with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- The other reading of the cantonal silence, not taken: a gap the federal 90 days fill. -/
def cantonalGap : Norm Case (Qty .calendarDay) := { cantonalSuit with deontic := mayUpTo fun _ => days 90 }

/-- Control: on that reading nothing collides. -/
theorem compatible_if_gap (s : Case) : ¬ Collide cantonalGap federalSuit s :=
  fun ⟨_, _, hc⟩ => not_clash_mayUpTo_atMost (hp := fun _ => days 90) (hd := fun _ => days 90) (s := s) (Nat.le_refl 90) hc

end BihLaw.Findings.Bih1321
