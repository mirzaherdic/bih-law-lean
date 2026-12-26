import BihLaw.Defeasible

/-!
# BIH-2326: release of a citizen prosecuted under the criminal code of Republika Srpska: allowed (FBiH Zakon o državljanstvu čl. 20 tač. b) vs excluded by any proceedings prosecuted ex officio (Zakon o državljanstvu BiH čl. 21 tač. b)

Formalized in MH-1758. Federal law 34/16; state law in the official consolidated text 22/16.

* Federal law čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust iz državljanstva Federacije na osnovu zahtjeva za otpust i koji ispunjava
  sljedeće uvjete: a) da ima 18 godina; b) da protiv tog lica nije pokrenut krivični postupak zbog učinjenog krivičnog djela u skladu s Krivičnim zakonom Federacije i Krivičnim
  zakonom Bosne i Hercegovine ili da je osuđeno na kaznu zatvora u Federaciji i da je tu kaznu izdržalo; c) … [contributions, taxes and other dues paid]; d) da je steklo ili mu je
  garantirano sticanje državljanstva druge države.'
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: … b) da se
  protiv njega ne vodi krivični postupak zbog učinjenog krivičnog djela koje se goni po službenoj dužnosti, ili ako je osuđen na kaznu zatvora u Bosni i Hercegovini, da tu kaznu
  izdržava'; a, c and d as above; 'e) da je ispunio svoje vojne obaveze.'

**One release.** The federal ruling ends both citizenships (federal law čl. 2 st. 2, state law čl. 27), and the state conditions bind the entity that decides (state law čl. 26, 31
st. 2, 32 st. 2). 'Može biti odobren' to one who meets the conditions excludes one who does not.

**Two readings of 'u skladu s Krivičnim zakonom Federacije'** (`Reading`). Either the proceedings run under that code, or the act is an offence by that code wherever it is tried. The
second matters: the FBiH code also reaches a citizen of BiH for what they do outside the Federation (Krivični zakon FBiH čl. 13 st. 2), so an ordinary offence tried in Banja Luka may be
one 'in accordance with' it. The witness meets both readings: a person in charge of a budget user in Republika Srpska, tried there for taking on obligations beyond the funds available
(Krivični zakonik Republike Srpske čl. 324, 'Nenamjensko korištenje budžetskih sredstava'), an offence the FBiH code does not have. That code prosecutes on a motion where it says
so (čl. 131 st. 3); čl. 324 does not. On the first reading any such offence tried in Republika Srpska will do (`conflict_ordinary_offence`).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih2326

open BihLaw

/-- Criminal proceedings pending against the applicant. -/
structure Proceedings where
  /-- they run under the code of the Federation or of BiH -/
  underFederalOrStateCode : Bool
  /-- the act is an offence by one of those codes, wherever it is tried -/
  offenceByThoseCodes : Bool
  /-- the offence is prosecuted ex officio -/
  exOfficio : Bool
  deriving Repr

structure Applicant where
  /-- lives in the territory of the Federation, so also in BiH -/
  livesInFederation : Bool
  adult : Bool
  pending : Option Proceedings
  /-- was sentenced to prison in the Federation / anywhere in BiH, and served it -/
  sentencedInFederation : Bool
  sentencedInBih : Bool
  sentenceServed : Bool
  duesPaid : Bool
  /-- has or was guaranteed another citizenship -/
  foreignCitizenship : Bool
  militaryObligationsFulfilled : Bool
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

inductive Reading where
  /-- the proceedings run under the code of the Federation or of BiH -/
  | codeApplied
  /-- the act is an offence by one of them -/
  | offenceByCode
  deriving DecidableEq, Repr

/-- The proceedings count for federal čl. 20 tač. b. -/
def Counts (r : Reading) (p : Proceedings) : Prop :=
  match r with
  | .codeApplied => p.underFederalOrStateCode = true
  | .offenceByCode => p.offenceByThoseCodes = true

/-- Federal law čl. 20 (quoted above). Conditions encoded: lives in the Federation; tač. a to d; of tač. b that no such proceedings are pending and a prison sentence from the
Federation was served (both, although the text has 'ili': the stricter reading). -/
def federal (r : Reading) : Norm Applicant Bool :=
  { source := federalLaw "čl. 20 tač. b"
    scope := fun a => a.livesInFederation = true ∧ a.adult = true ∧ (∀ p, a.pending = some p → ¬ Counts r p) ∧
      (a.sentencedInFederation = true → a.sentenceServed = true) ∧ a.duesPaid = true ∧ a.foreignCitizenship = true
    deontic := .permission fun _ granted => granted = true }

/-- State law čl. 21 (quoted above). Scope: the applicant lives in the Federation (part of BiH). Compliant: release is granted only when tač. a to e hold. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. b"
    scope := fun a => a.livesInFederation = true
    deontic := .duty fun a granted => granted = true →
      a.adult = true ∧ (∀ p, a.pending = some p → p.exOfficio = false) ∧ (a.sentencedInBih = true → a.sentenceServed = true) ∧
      a.duesPaid = true ∧ a.foreignCitizenship = true ∧ a.militaryObligationsFulfilled = true }

/-- An applicant who meets every other condition of both laws. -/
def applicant (p : Proceedings) : Applicant := ⟨true, true, some p, false, false, false, true, true, true⟩

/-- Tried in Republika Srpska under čl. 324 of its code. -/
def budgetCase : Proceedings := ⟨false, false, true⟩

/-- Tried there for serious bodily injury (čl. 132), an offence by the FBiH code too. -/
def injuryCase : Proceedings := ⟨false, true, true⟩

theorem genuine {r : Reading} {p : Proceedings} (hc : ¬ Counts r p) (he : p.exOfficio = true) : GenuineConflict (federal r) state := by
  refine ⟨applicant p, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ?_, fun h => Bool.noConfusion h, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, true, rfl, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro q hq
    cases hq
    exact hc
  · intro h
    exact Bool.noConfusion (he.symm.trans ((h rfl).2.1 p rfl))

/-- On either reading. Witness: a man living in Sarajevo with a guarantee of German citizenship, on trial in Banja Luka under čl. 324 of the code of Republika Srpska. The federal law
lets his release be granted; the state law excludes it while the proceedings last. -/
theorem conflict_either (r : Reading) : GenuineConflict (federal r) state :=
  genuine (p := budgetCase) (by cases r <;> exact fun h => Bool.noConfusion h) rfl

theorem conflict : GenuineConflict (federal .codeApplied) state := conflict_either _

/-- Where only the code applied counts, an ordinary offence is enough. -/
theorem conflict_ordinary_offence : ∃ s, s.pending = some injuryCase ∧ Collide (federal .codeApplied) state s :=
  ⟨applicant injuryCase, rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun q hq => by cases hq; exact fun h => Bool.noConfusion h,
    fun h => Bool.noConfusion h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl,
    fun h => Bool.noConfusion ((h rfl).2.1 injuryCase rfl)⟩

/-- Control: without proceedings and without a sentence the two laws agree on tač. b. -/
theorem apart_without_proceedings (r : Reading) (a : Applicant) (hp : a.pending = none) (hs : a.sentencedInBih = false)
    (hm : a.militaryObligationsFulfilled = true) : ¬ Collide (federal r) state a := by
  intro ⟨hf, _, c, _, hn⟩
  obtain ⟨_, had, _, _, hd, hfc⟩ := hf.1
  exact hn fun _ => ⟨had, fun p h => Option.noConfusion (hp.symm.trans h), fun h => Bool.noConfusion (hs.symm.trans h), hd, hfc, hm⟩

end BihLaw.Findings.Bih2326
