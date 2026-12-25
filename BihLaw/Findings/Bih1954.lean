import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1954: the certificate of citizenship for a naturalised person: from the Federal Ministry (FBiH Zakon o matičnim knjigama čl. 63 st. 6) vs from the registry service (FBiH Zakon o državljanstvu čl. 43)

Rejected candidate, proved here (MH-1406).

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; čl. 63 is unchanged since 37/12):
* čl. 63 st. 6: the registrar issues the certificate from the registers, 'a uvjerenje o državljanstvu Federacije za lica o kojima evidencije, prema
  Zakonu o državljanstvu Federacije, vodi Federalno ministarstvo izdaje to ministarstvo.'

Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16):
* čl. 43 st. 1: 'Uvjerenje o državljanstvu Federacije izdaje nadležna matična služba općine i grada …: a) licima kojima je državljanstvo … upisano u matičnu
  knjigu rođenih; b) licima čija je činjenica državljanstva upisana u knjige državljana koje su vođene prema ranijim propisima …; c) licima čije je
  državljanstvo Federacije upisano u matičnu knjigu državljana Federacije …'
* čl. 43 st. 2: if that service refuses without grounds, the Federal Ministry or the Ministry of Civil Affairs issues it.
* čl. 41: the Federal Ministry keeps records of those who acquired citizenship under čl. 33 and čl. 47 st. 3 and 4.

**They collide** for a naturalised person entered in the register of births (`collide`), **but the later law decides** (`settled`): same order and
rank, 2016 against 2012, and čl. 43 regulates anew who issues the certificate, with the Ministry's part in st. 2.

**Čl. 63 st. 6 is not the narrower rule.** The Ministry's records also hold persons not in a register of a service of the Federation: those of čl. 28,
resident in Brčko, whose citizenship the registry office there may enter in its own register of births (rulebook 85/16 čl. 67 st. 2, čl. 80 st. 1 tač. c), and those whose
ruling was not entered yet. For them čl. 43 st. 1 is silent and čl. 63 st. 6 keeps its use. Were every recorded person entered,
the earlier rule would be special and nothing would settle the pair (`genuine_if_all_entered`).

**The state law decides the same way** (Zakon o državljanstvu BiH, 22/16): čl. 39 st. 1 has the body that keeps the register issue the certificates of both citizenships,
st. 3 the ministry only after an unfounded refusal, and entity laws must agree with it (čl. 1 st. 2).

Not a contrary clause: citizenship law čl. 44 st. 3 has certificates issued 'na način utvrđen propisima o matičnim knjigama', which is the manner, not the body.
-/

namespace BihLaw.Findings.Bih1954

open BihLaw

inductive Issuer where
  | registryService
  | federalMinistry
  | civilAffairs
  deriving DecidableEq, Repr

/-- A citizen of the Federation who asks for a certificate. -/
structure Applicant where
  /-- The Federal Ministry keeps a record on them (citizenship law čl. 41). -/
  recorded : Bool
  /-- Their citizenship is entered in a register or book of čl. 43 st. 1 tač. a to c. -/
  entered : Bool
  /-- The registry service refused the certificate without grounds (čl. 43 st. 2). -/
  refused : Bool
  deriving DecidableEq, Repr

def citizenshipLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

/-- Registers law čl. 63 st. 6, second part (quoted above), for the persons in `who`. Compliant: the Federal Ministry issues the certificate. -/
def ministryWith (who : Applicant → Prop) : Norm Applicant Issuer :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 63 st. 6" }
    enacted := 20120511
    scope := who
    deontic := .duty fun _ i => i = .federalMinistry }

/-- As written: persons on whom the Ministry keeps records. -/
def ministry : Norm Applicant Issuer := ministryWith fun s => s.recorded = true

/-- Citizenship law čl. 43 st. 1 (quoted above). Condition encoded: entered in a register or book of tač. a to c. Exception: an unfounded refusal
(st. 2). Compliant: the registry service issues the certificate. -/
def registry : Norm Applicant Issuer :=
  { source := citizenshipLaw "čl. 43 st. 1"
    enacted := 20160505
    scope := fun s => s.entered = true
    exceptions := [{ source := citizenshipLaw "čl. 43 st. 2", holds := fun s => s.refused = true }]
    deontic := .duty fun _ i => i = .registryService }

/-- A naturalised woman entered in the register of births. -/
def naturalised : Applicant := ⟨true, true, false⟩

theorem collideWith {who : Applicant → Prop} (h : who naturalised) : Collide (ministryWith who) registry naturalised := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨rfl, fun e he hh => ?_⟩, fun _ ⟨h₁, h₂⟩ => Issuer.noConfusion (h₁.symm.trans h₂)⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h' => cases h'

/-- The two do give the certificate to different bodies. -/
theorem collide : Collide ministry registry naturalised := collideWith rfl

theorem later (who : Applicant → Prop) : PrevailsBy .posterior registry (ministryWith who) :=
  ⟨rfl, rfl, (by decide : "Zakon o državljanstvu Federacije Bosne i Hercegovine" ≠ "Zakon o matičnim knjigama"),
    (by decide : 0 < 20120511), (by decide : 20120511 < 20160505)⟩

/-- The later citizenship law prevails, and no rule points back: čl. 63 st. 6 also covers recorded persons not entered. -/
theorem settled : Settled registry ministry := by
  refine ⟨⟨.posterior, rfl, later _⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨true, false, false⟩ rfl)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The rejection of BIH-1954. -/
theorem not_genuine : ¬ GenuineConflict ministry registry :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Reading not taken: if every person on record were also entered in a register of čl. 43, the earlier rule would be the special one and the
rules of priority would point both ways. -/
theorem genuine_if_all_entered :
    GenuineConflict (ministryWith fun s => s.recorded = true ∧ s.entered = true) registry :=
  ⟨naturalised, collideWith ⟨rfl, rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, ⟨false, true, false⟩, rfl, fun h => Bool.noConfusion h.1⟩ (later _)⟩

end BihLaw.Findings.Bih1954
