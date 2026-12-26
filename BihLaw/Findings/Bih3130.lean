import BihLaw.Defeasible

/-!
# BIH-3130: release of a citizen prosecuted or sentenced outside Republika Srpska: allowed (Zakon o državljanstvu RS čl. 20 tač. d) vs excluded by any proceedings prosecuted ex officio (Zakon o državljanstvu BiH čl. 21 tač. b)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 20: 'Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz
  odgovarajuće priložene dokumente kojima dokazuje: … d) da se protiv njega u Republici Srpskoj ne vodi krivični postupak za krivična djela u skladu sa Krivičnim
  zakonom Republike Srpske ili, ako je osuđen na kaznu zatvora u Republici Srpskoj, da je tu kaznu izdržao'; a to g and đ: age, dues, obligations, another citizenship.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: … b) da se protiv njega ne vodi krivični postupak zbog učinjenog krivičnog djela
  koje se goni po službenoj dužnosti, ili ako je osuđen na kaznu zatvora u Bosni i Hercegovini, da tu kaznu izdržava'; a, c, d as above; e) military obligations.

**Where the trial runs.** The RS words 'u Republici Srpskoj' tie the proceedings to its territory. So a trial in Sarajevo does not count, even for an act that is an offence by the RS code
too (which also reaches its citizens for acts done elsewhere, Krivični zakonik Republike Srpske čl. 12). This is simpler than in the twin BIH-2326, whose article names codes and no place.
The witness is tried for robbery (Krivični zakon FBiH čl. 289), which that code does not make depend on a motion.

**'Ili' in both points.** Both are read as two demands (no proceedings, and a sentence served); the state words also bear the reading that either will do. The conflict on pending
proceedings holds on both (`conflict_either`), as the witness has no sentence; the one on a sentence passed in the Federation holds if both are demanded (`conflict_sentenced`).
The state law says 'izdržava' (is serving) where the RS law says 'izdržao' (has served); the person in `conflict_sentenced` has not begun to serve it, which meets neither.

**One release.** The ruling of the RS ministry ends both citizenships (RS law čl. 2 st. 2, state law čl. 27), and the state conditions bind the entity that decides (state law čl. 26,
31 st. 2, 32 st. 2). 'Može biti odobren' to one who meets the conditions excludes one who does not.

**No statelessness.** RS law čl. 18 and state law čl. 17 bar the end of citizenship if the person is left with none. Both norms carry it; the witness already has another citizenship
(one with only a guarantee is BIH-3111).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih3130

open BihLaw

/-- Criminal proceedings pending against the applicant. -/
structure Proceedings where
  /-- they run in Republika Srpska -/
  inRs : Bool
  /-- for an offence by the criminal code of Republika Srpska -/
  offenceByRsCode : Bool
  /-- the offence is prosecuted ex officio -/
  exOfficio : Bool
  deriving Repr

/-- A prison sentence passed in BiH. -/
structure Sentence where
  passedInRs : Bool
  /-- served, or for the state law being served -/
  served : Bool
  deriving Repr

/-- A citizen of Republika Srpska who asks for release. -/
structure Applicant where
  /-- lives in the territory of Republika Srpska, so also in BiH -/
  livesInRs : Bool
  adult : Bool
  pending : Option Proceedings
  sentence : Option Sentence
  /-- the dues and obligations of both laws are settled (the difference is BIH-3129) -/
  obligationsSettled : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  /-- state law čl. 21 tač. e (BIH-3131) -/
  militaryObligationsFulfilled : Bool
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- How the two parts of state tač. b are joined. -/
inductive Reading where
  /-- no proceedings, and a sentence is served -/
  | both
  /-- no proceedings, or a sentence that is served -/
  | either
  deriving DecidableEq, Repr

/-- State tač. b. -/
def StateB (r : Reading) (a : Applicant) : Prop :=
  match r with
  | .both => (∀ p, a.pending = some p → p.exOfficio = false) ∧ (∀ s, a.sentence = some s → s.served = true)
  | .either => (∀ p, a.pending = some p → p.exOfficio = false) ∨ (∃ s, a.sentence = some s ∧ s.served = true)

/-- The other conditions both laws share. -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.obligationsSettled = true ∧ (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- RS law čl. 18: 'Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju utvrđenom članom 26. tačka a) ovog zakona.' -/
def noStatelessness : Exception Applicant := { source := rsLaw "čl. 18", holds := fun a => a.holdsForeign = false }

theorem not_stateless {a : Applicant} (h : a.holdsForeign = true) : ∀ e ∈ [noStatelessness], ¬ e.holds a := by
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans hh)
  | tail _ h' => cases h'

/-- RS law čl. 20 (quoted above). Conditions encoded: lives in Republika Srpska; tač. a to đ; of tač. d that no proceedings run there for an offence by its code, and that a prison
sentence passed there was served (both: the stricter reading). Exception: čl. 18. -/
def rs : Norm Applicant Bool :=
  { source := rsLaw "čl. 20 tač. d"
    scope := fun a => a.livesInRs = true ∧ Common a ∧ (∀ p, a.pending = some p → ¬ (p.inRs = true ∧ p.offenceByRsCode = true)) ∧
      (∀ s, a.sentence = some s → s.passedInRs = true → s.served = true)
    exceptions := [noStatelessness]
    deontic := .permission fun _ granted => granted = true }

/-- State law čl. 21 with čl. 17 (quoted above). Scope: the applicant lives in Republika Srpska (part of BiH). Compliant: release is granted only when tač. a to e hold and nobody is left
stateless. -/
def state (r : Reading) : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. b"
    scope := fun a => a.livesInRs = true
    deontic := .duty fun a granted => granted = true →
      Common a ∧ StateB r a ∧ a.militaryObligationsFulfilled = true ∧ a.holdsForeign = true }

/-- Lives in Banja Luka, has acquired Serbian citizenship and meets every other condition of both laws. -/
def applicant (p : Option Proceedings) (s : Option Sentence) : Applicant := ⟨true, true, p, s, true, true, false, true⟩

/-- A trial in Sarajevo for robbery, an offence by the RS code too. -/
def robbery : Proceedings := ⟨false, true, true⟩

/-- On either reading of 'ili'. Witness: a man living in Banja Luka, on trial for robbery in Sarajevo. The RS law lets his release be granted; the state law excludes it while the
proceedings last. -/
theorem conflict_either (r : Reading) : GenuineConflict rs (state r) := by
  refine ⟨applicant (some robbery) none, ⟨⟨⟨rfl, ⟨rfl, rfl, Or.inl rfl⟩, ?_, fun s h => Option.noConfusion h⟩, not_stateless rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, true, rfl, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro p hp hc
    cases hp
    exact Bool.noConfusion hc.1
  · intro h
    have hb := (h rfl).2.1
    cases r with
    | both => exact Bool.noConfusion (hb.1 robbery rfl)
    | either =>
      rcases hb with hb | ⟨s, hs, _⟩
      · exact Bool.noConfusion (hb robbery rfl)
      · exact Option.noConfusion hs

theorem conflict : GenuineConflict rs (state .both) := conflict_either _

/-- One sentenced to prison in the Federation who has not begun to serve it, with no proceedings pending. -/
theorem conflict_sentenced : GenuineConflictAt rs (state .both) (applicant none (some ⟨false, false⟩)) := by
  refine ⟨⟨⟨⟨rfl, ⟨rfl, rfl, Or.inl rfl⟩, fun p h => Option.noConfusion h, ?_⟩, not_stateless rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, true, rfl, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro s hs hr
    cases hs
    exact Bool.noConfusion hr
  · intro h
    exact Bool.noConfusion ((h rfl).2.1.2 _ rfl)

/-- Control: without proceedings and without a sentence the two laws agree on this point. -/
theorem apart_without_proceedings (r : Reading) (a : Applicant) (hp : a.pending = none) (hs : a.sentence = none)
    (hm : a.militaryObligationsFulfilled = true) : ¬ Collide rs (state r) a := by
  intro ⟨hr, _, _, _, hn⟩
  have h₁ : ∀ p, a.pending = some p → p.exOfficio = false := fun p h => Option.noConfusion (hp.symm.trans h)
  refine hn fun _ => ⟨hr.1.2.1, ?_, hm, ?_⟩
  · cases r with
    | both => exact ⟨h₁, fun s h => Option.noConfusion (hs.symm.trans h)⟩
    | either => exact Or.inl h₁
  · cases hf : a.holdsForeign with
    | true => rfl
    | false => exact absurd hf (hr.2 _ (List.Mem.head _))

end BihLaw.Findings.Bih3130
