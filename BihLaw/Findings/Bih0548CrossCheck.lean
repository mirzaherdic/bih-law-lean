import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0548, cross-check (MH-632)

Second formalization, written without reading `BihLaw.Findings.Bih0548` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-632 and the text in
`corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (Službeni glasnik Unsko-sanskog kantona
8/25 – prečišćeni tekst, 8/26; none of the articles read here was changed by 8/26).

**The texts** (Zakon o prostornom uređenju i građenju, USK).

* čl. 129 st. 1: "Izgrađena građevina može se početi koristiti … tek nakon što organ uprave nadležan za poslove
  građenja izda odobrenje za njenu upotrebu". The rule the exemptions of čl. 140 take a building out of.
* čl. 127: "Građevine izgrađene do 23.05.1974. godine bez odobrenja za građenje ne smatraju se bespravno izgrađenim
  građevinama." The class for which a certificate that a building is not unlawfully built is typically issued.
* čl. 140 st. 1: "Za građevine izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju
  odobrenje za građenje, nije potrebno vršiti tehnički pregled, niti donositi odobrenje za upotrebu."
* čl. 140 st. 2: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim, uz
  posjedovanje dokaza o pravu građenja za predmetnu parcelu, nije potrebno vršiti tehnički pregled, niti donositi
  odobrenje za upotrebu." Two conditions: the certificate, and the proof of the right to build for the plot.
* čl. 140 st. 4: for the buildings of st. 1 and 2 "kod kojih je došlo do odstupanja kod građenja u odnosu na odobrenje
  za građenje, odnosno uvjerenje da se ne smatraju bespravno izgrađenim, potrebno je … provesti postupak u skladu sa
  ovim Zakonom." Read as taking a deviating building out of the exemption of st. 2 (an `Exception`).
* čl. 161 st. 1: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog dijela u
  slučaju: a) da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 140.
  stav (1) ovog Zakona". A duty ('pravo i dužnost') of the urban-construction inspector (čl. 148, 151 st. 1). The
  carve-out names st. (1) only and stands in the item itself, so it is part of the duty's own conditions.

**Reading of the permission.** čl. 140 st. 2 with čl. 129 st. 1: no use permit is needed for such a building, so it
may lawfully be used without one; a prohibition of its use for the want of a use permit is not required. The conduct
modelled is the inspector's: whether the use of the building is ordered prohibited under čl. 161 st. 1 tač. a.
The permission allows the use to stand (no prohibition); the duty requires the prohibition.

**The collision.** A house built in 1970 without a building permit, for which the municipal service has issued the
certificate that it is not unlawfully built (čl. 127), whose owner holds the proof of the right to build on the plot,
built as the certificate describes, and which has no use permit. čl. 140 st. 2 says no use permit is needed; it is
not a building of čl. 140 st. 1 (built before 23.05.1974, and without a building permit), so čl. 161 st. 1 tač. a
obliges the inspector to prohibit its use.

**Priority.** One act and legal order (posterior cannot apply). The conditions cross: a certified building that also
has a use permit is under čl. 140 st. 2 and not under čl. 161 st. 1 tač. a; a building without certificate or use
permit is under čl. 161 and not čl. 140 st. 2 (`unsettled_within_act_of_incomparable`). No clause says which
prevails; the only carve-out of čl. 161 st. 1 tač. a names čl. 140 st. 1, not st. 2, so the text itself does not make
st. 2 an exception to it.

Not modelled: tač. b and c of čl. 161 st. 1 (danger to life and health, trial operation), which the witness does not
meet; the exemption of čl. 107 st. 9 (works for which no use permit is needed), which does not concern the witness.
-/

namespace BihLaw.Findings.Bih0548CrossCheck

open BihLaw

/-- A building found by the inspector. -/
structure Situation where
  /-- day the building was built, as `YYYYMMDD` -/
  builtOn : Nat
  /-- it has a building permit ('odobrenje za građenje') -/
  buildingPermit : Bool
  /-- the competent service issued the certificate that it is not considered unlawfully built (čl. 140 st. 2) -/
  notUnlawfulCertificate : Bool
  /-- proof of the right to build on the plot is held (čl. 140 st. 2) -/
  rightToBuildProof : Bool
  /-- built otherwise than the building permit or the certificate says (čl. 140 st. 4) -/
  deviates : Bool
  /-- a use permit ('odobrenje za upotrebu') has been obtained (čl. 129, čl. 161 st. 1 tač. a) -/
  usePermit : Bool
  deriving Repr, DecidableEq

/-- The inspector's response. -/
structure Conduct where
  /-- the use of the building is ordered prohibited (čl. 161 st. 1) -/
  useProhibited : Bool
  deriving Repr, DecidableEq

def zpug (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 140 st. 1: built "poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju odobrenje za
građenje". -/
def art140p1 (s : Situation) : Prop :=
  19740523 < s.builtOn ∧ s.builtOn ≤ 19911231 ∧ s.buildingPermit = true

instance (s : Situation) : Decidable (art140p1 s) := by unfold art140p1; infer_instance

/-- čl. 140 st. 4: a building of st. 1 or 2 built with deviations needs the procedure under the law. -/
def deviation : Exception Situation :=
  { source := zpug "čl. 140 st. 4", holds := fun s => s.deviates = true }

/-- čl. 140 st. 2 (with čl. 129 st. 1). Conditions: "izdato uvjerenje nadležne službe da se ne smatraju bespravno
izgrađenim, uz posjedovanje dokaza o pravu građenja za predmetnu parcelu". Exception: deviation (st. 4).
Permission: "nije potrebno … donositi odobrenje za upotrebu", so it may be used without one; the use is allowed to
stand (no prohibition for want of a use permit). -/
def noUsePermitNeeded : Norm Situation Conduct :=
  { source := zpug "čl. 140 st. 2"
    scope := fun s => s.notUnlawfulCertificate = true ∧ s.rightToBuildProof = true
    exceptions := [deviation]
    deontic := .permission fun _ c => c.useProhibited = false }

/-- čl. 161 st. 1 tač. a. Conditions: "nije pribavljeno odobrenje za upotrebu za građevinu …, osim za građevine iz
člana 140. stav (1)". Duty: the inspector "ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine". -/
def prohibitUse : Norm Situation Conduct :=
  { source := zpug "čl. 161 st. 1 tač. a"
    scope := fun s => s.usePermit = false ∧ ¬ art140p1 s
    deontic := .duty fun _ c => c.useProhibited = true }

/-- The witness: built in 1970 without a building permit, certificate issued (čl. 127), proof of the right to build
held, no deviation, no use permit. -/
def witness : Situation :=
  { builtOn := 19700601, buildingPermit := false, notUnlawfulCertificate := true, rightToBuildProof := true,
    deviates := false, usePermit := false }

theorem collide : Collide noUsePermitNeeded prohibitUse witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨false⟩, rfl, ?_⟩
  · intro e he
    simp [noUsePermitNeeded] at he
    subst he
    show ¬ (false = true)
    decide
  · show ¬ (false = true)
    decide

/-- A certified building that also holds a use permit: under čl. 140 st. 2, not under čl. 161 st. 1 tač. a. -/
def certifiedWithPermit : Situation := { witness with usePermit := true }

/-- A building without certificate and use permit, built in 2005: under čl. 161, not under čl. 140 st. 2. -/
def uncertified : Situation :=
  { witness with builtOn := 20050101, notUnlawfulCertificate := false, rightToBuildProof := false }

theorem unsettled : ¬ Settled noUsePermitNeeded prohibitUse ∧ ¬ Settled prohibitUse noUsePermitNeeded :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := certifiedWithPermit) ⟨rfl, rfl⟩
      (show ¬ (certifiedWithPermit.usePermit = false ∧ ¬ art140p1 certifiedWithPermit) by decide))
    (not_moreSpecific_of (t := uncertified) ⟨rfl, by decide⟩
      (show ¬ (uncertified.notUnlawfulCertificate = true ∧ uncertified.rightToBuildProof = true) by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A house built in 1970 without a building permit, with the certificate that it is not unlawfully built and the
proof of the right to build, built as certified, without a use permit: čl. 140 st. 2 needs no use permit for it, so
its use may stand; it is not a building of čl. 140 st. 1, so čl. 161 st. 1 tač. a obliges the inspector to prohibit
its use. Same act, the conditions cross, no priority clause. -/
theorem conflict : GenuineConflict noUsePermitNeeded prohibitUse :=
  ⟨witness, collide, unsettled⟩

/-- A building with deviations from its certificate is outside čl. 140 st. 2 (st. 4): no collision there. -/
theorem no_collision_if_deviates : ¬ Collide noUsePermitNeeded prohibitUse { witness with deviates := true } :=
  not_collide_of_defeated_left ⟨deviation, by simp [noUsePermitNeeded], rfl⟩

end BihLaw.Findings.Bih0548CrossCheck
