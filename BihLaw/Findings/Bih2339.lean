import BihLaw.Defeasible

/-!
# BIH-2339: certificate of citizenship of the Federation for a person recorded by the Federal Ministry and entered only in a register of births in Brčko: from the Ministry (FBiH Zakon o matičnim knjigama čl. 63 st. 6) vs from the body keeping the register (Zakon o državljanstvu BiH čl. 39 st. 1)

Formalized in MH-1760. Registers law: Službene novine Federacije BiH 37/12, 80/14 (čl. 63 unchanged since 37/12). State law: official consolidated text,
Službeni glasnik BiH 22/16.

**Why there is such a person.** A resident of Brčko who chooses the citizenship of the Federation gets it by a decision of the Federal Ministry (FBiH Zakon o
državljanstvu, 34/16, čl. 28, 33 tač. b), which keeps the record (čl. 41). The decision goes to Brčko for entry in the book of citizens of čl. 22 of the registers
law 'ili u matičnu knjigu rođenih u skladu sa zakonom Brčko Distrikta' (rulebook 85/16 čl. 67 st. 2).

**What the later FBiH law leaves.** Citizenship law čl. 43 st. 1 gives the certificate to the 'matična služba općine i grada' for persons entered in the registers it
names, and displaces čl. 63 st. 6 for them (BIH-1954). Its records are those of registers kept 'na teritoriji Federacije' (čl. 40 st. 2), so a register of births
in Brčko is outside it. The reading not taken: tač. a means any register of births; then čl. 63 st. 6 no longer governs (`no_collision_if_later_law_reaches`).
A person entered in the book of citizens of čl. 22 may fall under čl. 43 st. 1 tač. c, so the witness is entered in the register of births.

**One certificate or two.** State čl. 38 has a certificate of citizenship of BiH and one of the entity, and čl. 39 st. 1 gives 'uvjerenje o državljanstvu BiH i
državljanstvu entiteta' to one body. The certificate of the citizenship of the Federation is therefore in both provisions.

Modelling choices.
* The register of births in Brčko is one 'matična knjiga rođenih' of state čl. 39 st. 1: st. 3 and 5 count the body in Brčko among those that keep the records.
* An unfounded refusal (state čl. 39 st. 3) lets the ministry of the entity issue the certificate; it is an exception to st. 1.
* Conduct is who issues the certificate asked for. One certificate has one issuer.
-/

namespace BihLaw.Findings.Bih2339

open BihLaw

/-- Where the citizenship of the Federation is entered. -/
inductive EnteredIn where
  /-- a register or book of FBiH citizenship law čl. 43 st. 1, kept in the Federation -/
  | federationRegister
  /-- the register of births kept in Brčko -/
  | brckoBirths
  | nowhere
  deriving DecidableEq, Repr

inductive Issuer where
  | federalMinistry
  /-- the body that keeps the register in which the person is entered -/
  | registerKeeper
  | civilAffairs
  deriving DecidableEq, Repr

/-- A citizen of the Federation who asks for the certificate. -/
structure Applicant where
  /-- The Federal Ministry keeps a record on them (FBiH citizenship law čl. 41). -/
  recorded : Bool
  entry : EnteredIn
  /-- The body keeping the register refused the certificate without grounds. -/
  refused : Bool
  deriving DecidableEq, Repr

/-- Registers law čl. 63 st. 6: 'a uvjerenje o državljanstvu Federacije za lica o kojima evidencije, prema Zakonu o državljanstvu Federacije, vodi
Federalno ministarstvo izdaje to ministarstvo.' Condition: the Ministry keeps the record. Exception: the later FBiH citizenship law čl. 43 st. 1 (34/16), for the
persons entered in the registers it names, `reached`. Compliant: the Federal Ministry issues the certificate. -/
def ministryWith (reached : Applicant → Prop) : Norm Applicant Issuer :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 63 st. 6" }
    enacted := 20120511
    scope := fun s => s.recorded = true
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 34/16", article := "čl. 43 st. 1" }
         holds := reached }]
    deontic := .duty fun _ i => i = .federalMinistry }

/-- With čl. 43 st. 1 read by čl. 40 st. 2: registers kept in the Federation. -/
def ministry : Norm Applicant Issuer := ministryWith fun s => s.entry = .federationRegister

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16", article }

/-- State čl. 39 st. 1: 'Uvjerenje o državljanstvu BiH i državljanstvu entiteta izdaje organ koji vodi matičnu knjigu rođenih, odnosno knjigu državljana.'
Condition: the person is entered in such a register. Exception (st. 3): 'U slučaju da organi vlasti iz stava (1) ovog člana bez osnove odbiju da izdaju
uvjerenje …, resorno ministarstvo entiteta ili Ministarstvo izdaju uvjerenje'. Compliant: the body keeping the register issues the certificate. -/
def keeper : Norm Applicant Issuer :=
  { source := stateLaw "čl. 39 st. 1"
    scope := fun s => s.entry ≠ .nowhere
    exceptions := [{ source := stateLaw "čl. 39 st. 3", holds := fun s => s.refused = true }]
    deontic := .duty fun _ i => i = .registerKeeper }

/-- A woman living in Brčko who chose the citizenship of the Federation; it is entered in the register of births there. -/
def brckoResident : Applicant := ⟨true, .brckoBirths, false⟩

theorem collide : Collide ministry keeper brckoResident := by
  refine ⟨⟨rfl, fun e he hh => ?_⟩, ⟨fun h => EnteredIn.noConfusion h, fun e he hh => ?_⟩,
    fun _ ⟨h₁, h₂⟩ => Issuer.noConfusion (h₁.symm.trans h₂)⟩
  · cases he with
    | head => exact EnteredIn.noConfusion hh
    | tail _ h' => cases h'
  · cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'

/-- The witness in words: she asks for her certificate of citizenship of the Federation, and nobody has refused it yet. The registers law gives it to the
Federal Ministry, which keeps her record; the state law to the registry in Brčko, which keeps the register she is entered in. -/
theorem conflict : GenuineConflict ministry keeper :=
  ⟨brckoResident, collide, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: for a person entered in a register of the Federation the later citizenship law has displaced čl. 63 st. 6 (BIH-1954). -/
theorem no_collision_in_federation {s : Applicant} (h : s.entry = .federationRegister) : ¬ Collide ministry keeper s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- Control: after an unfounded refusal the state law lets the entity's ministry issue it too. -/
theorem no_collision_after_refusal {s : Applicant} (h : s.refused = true) : ¬ Collide ministry keeper s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- The reading not taken: čl. 43 st. 1 of the later FBiH law reaches every register, also one in Brčko. Nothing is then left of čl. 63 st. 6 to collide. -/
theorem no_collision_if_later_law_reaches (s : Applicant) : ¬ Collide (ministryWith fun s => s.entry ≠ .nowhere) keeper s :=
  fun hc => not_collide_of_defeated_left ⟨_, List.Mem.head _, hc.2.1.1⟩ hc

end BihLaw.Findings.Bih2339
