import BihLaw.Defeasible

/-!
# BIH-2328: citizen of the Federation living in Republika Srpska or the Brčko Distrikt: release only for residents of the Federation (FBiH Zakon o državljanstvu čl. 20) vs for anyone living in BiH (Zakon o državljanstvu BiH čl. 21)

Drafted in MH-1758, reread and completed in MH-2156. Federal law 34/16; rulebook 85/16, 38/22, 26/25; state law in the official consolidated text 22/16.

* Federal law čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust iz državljanstva Federacije na osnovu zahtjeva za otpust i koji ispunjava
  sljedeće uvjete:' a) 18 years; b) no criminal proceedings, or the sentence served; c) dues paid; d) another citizenship acquired or guaranteed.
* Rulebook čl. 69 st. 2: 'Federalno ministarstvo donosi rješenje kojim zahtjev može biti uvažen ili odbijen, što zavisi od utvrđenog činjeničnog stanja i ispunjenja uvjeta
  utvrđenih u članu 20. ili članu 21.' Čl. 35 tač. c has the applicant prove the residence.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove:' the same
  four, and military obligations fulfilled.

**The federal law refuses, it is not silent.** Release is one of the four ways citizenship ends (čl. 16), čl. 20 opens it to residents of the Federation, and the rulebook has a request
that does not meet čl. 20 refused. Read as silent on other residents, nothing collides (`apart_if_silent`), and the state law alone would govern them.

**No statelessness.** Čl. 17 of both laws bars the end of citizenship if the person is left with none. The state norm carries it as an exception; one who has only a guarantee is
left to BIH-2319, and the witness already has another citizenship.

**No other way.** Renunciation is for those who live abroad (federal law čl. 18 st. 1, state law čl. 19 st. 1). The release has to come from the entity (state law čl. 31 st. 2). The
law of the Brčko Distrikt on entity citizenship covers its choice and change only (čl. 1 st. 1) and gives no power to release. The law of Republika Srpska (59/14) releases only its own
citizens who live there (čl. 20). A citizen of the Federation living there may first take its citizenship (čl. 29 st. 1), but is then no longer the applicant of this
situation; one living in Brčko who does so (čl. 30 st. 3) is still not released by čl. 20.

**'Može biti odobren'** gives no right to release; the clash is between what the state law lets the entity's authority grant and what the federal law forbids it to grant.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih2328

open BihLaw

inductive Residence where
  | federation
  | republikaSrpska
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A citizen of the Federation who asks for release. -/
structure Applicant where
  lives : Residence
  adult : Bool
  /-- tač. b of both laws is met -/
  noCriminalBar : Bool
  duesPaid : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  /-- state law čl. 21 tač. e -/
  militaryObligationsFulfilled : Bool
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- Tač. a to d, the same in both laws (the difference in tač. b is BIH-2326). -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.noCriminalBar = true ∧ a.duesPaid = true ∧ (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- State law čl. 21 (quoted above). Conditions encoded: lives in BiH; tač. a to e. Exception: čl. 17. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21"
    scope := fun a => a.lives ≠ .abroad ∧ Common a ∧ a.militaryObligationsFulfilled = true
    exceptions := [{ source := stateLaw "čl. 17", holds := fun a => a.holdsForeign = false }]
    deontic := .permission fun _ granted => granted = true }

/-- Federal law čl. 20 with rulebook čl. 69 st. 2 (quoted above). Scope: every request for release by a citizen of the Federation. Compliant: granted only to one who lives in
the Federation and meets tač. a to d. -/
def federal : Norm Applicant Bool :=
  { source := federalLaw "čl. 20"
    scope := fun _ => True
    deontic := .duty fun a granted => granted = true → a.lives = .federation ∧ Common a }

def applicant (r : Residence) : Applicant := ⟨r, true, true, true, true, false, true⟩

theorem collide {r : Residence} (h₁ : r ≠ .abroad) (h₂ : r ≠ .federation) : Collide state federal (applicant r) :=
  ⟨⟨⟨h₁, ⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩, fun e he hh => by
      cases he with
      | head => exact Bool.noConfusion hh
      | tail _ h' => cases h'⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, fun h => h₂ (h rfl).1⟩

/-- Witness: a woman living in Brčko, a citizen of the Federation who has acquired Croatian citizenship and meets every condition of the state law. That law lets her release be
granted; the federal law has the request refused because she does not live in the Federation. -/
theorem conflict : GenuineConflict state federal :=
  ⟨applicant .brcko, collide (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for one who lives in Republika Srpska. -/
theorem conflict_republika_srpska : GenuineConflictAt state federal (applicant .republikaSrpska) :=
  ⟨collide (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a resident of the Federation the two agree. -/
theorem apart_for_federation (a : Applicant) (h : a.lives = .federation) : ¬ Collide state federal a :=
  fun ⟨hs, _, _, _, hn⟩ => hn fun _ => ⟨h, hs.1.2.1⟩

/-- The federal law read as speaking of residents of the Federation only (**not** taken). -/
def federalSilent : Norm Applicant Bool :=
  { federal with scope := fun a => a.lives = .federation }

theorem apart_if_silent (a : Applicant) : ¬ Collide state federalSilent a :=
  fun ⟨hs, hf, _, _, hn⟩ => hn fun _ => ⟨hf.1, hs.1.2.1⟩

end BihLaw.Findings.Bih2328
