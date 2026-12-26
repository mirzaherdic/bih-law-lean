import BihLaw.Defeasible

/-!
# BIH-2339, cross-check (MH-2159)

Second formalization, written without reading `BihLaw.Findings.Bih2339` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2159 and the text in `corpus/`.

**The Federation's law** (Zakon o matičnim knjigama). Čl. 63 st. 6: the competent registrar issues the certificate of the
Federation's citizenship from the birth register or the register of citizens, "a uvjerenje o državljanstvu Federacije za lica o
kojima evidencije, prema Zakonu o državljanstvu Federacije, vodi Federalno ministarstvo izdaje to ministarstvo". Those records
(Zakon o državljanstvu FBiH čl. 41) hold the persons who acquired the citizenship under its čl. 33, so also residents of Brčko who
chose it or changed to it (čl. 33 tač. b, čl. 28 st. 1, 2 and 5), and under čl. 47 st. 3 and 4.

**The state law** (Zakon o državljanstvu BiH). Čl. 39 st. 1: "Uvjerenje o državljanstvu BiH i državljanstvu entiteta izdaje organ
koji vodi matičnu knjigu rođenih, odnosno knjigu državljana." It covers the certificate of entity citizenship too (čl. 38).
St. 3: where that body refuses "bez osnove", the entity's ministry or the state Ministry issues it. This is the only case in which
a ministry does: an `Exception` here.

**The ministry keeps no register.** Its 'evidencija' is neither a birth register nor a register of citizens: those are kept by
the municipality or city (Zakon o matičnim knjigama čl. 7, 8, 21). In Brčko the body is the Odjeljenje za javni registar, which
issues certificates that state the entity citizenship (Brčko law on the choice and change of entity citizenship čl. 8 tač. c, d).

**Why only a register of Brčko.** For persons entered in a register in the Federation, the later Zakon o državljanstvu FBiH (34/16)
čl. 43 st. 1 has the municipal or city service issue the certificate. That may displace čl. 63 st. 6 for them, so it is
written as an exception of the Federation's norm. It names services of municipalities and cities and does not reach a register of
Brčko.
-/

namespace BihLaw.Findings.Bih2339CrossCheck

open BihLaw

/-- A person asks for a certificate of the Federation's citizenship. -/
structure Situation where
  /-- the person is a citizen of the Federation (and so of BiH) and asks for the certificate -/
  requested : Bool
  /-- the person is in the records the Federal Ministry keeps under the Federation's citizenship law čl. 41 -/
  inMinistryRecords : Bool
  /-- the citizenship is entered in a birth register or register of citizens kept in Brčko -/
  enteredInBrcko : Bool
  /-- the citizenship is entered in such a register kept by a municipality or city of the Federation -/
  enteredInFederation : Bool
  /-- the body that keeps the register refused the certificate without ground (state law čl. 39 st. 3) -/
  refusedWithoutGround : Bool
  deriving DecidableEq, Repr

/-- Which bodies issue the certificate. More than one may. -/
structure Conduct where
  ministryIssues : Bool
  brckoBodyIssues : Bool
  municipalityIssues : Bool
  deriving DecidableEq, Repr

/-- Zakon o matičnim knjigama čl. 63 st. 6, second part: for a person in its records, the Federal Ministry issues the
certificate. Whether another body may issue one too is left open; the conflict does not need it. -/
def registersLaw : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama"
      gazette := "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)"
      article := "čl. 63 st. 6" }
  scope s := s.requested = true ∧ s.inMinistryRecords = true
  exceptions :=
    [{ source :=
        { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
          gazette := "Službene novine Federacije BiH 34/16", article := "čl. 43 st. 1" }
       holds := fun s => s.enteredInFederation = true }]
  deontic := .duty fun _ c => c.ministryIssues = true

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- State law čl. 39 st. 1: a body that keeps a register with the person's citizenship issues the certificate, and the ministry,
which keeps none, does not. Exception: an unfounded refusal (st. 3). -/
def stateLaw : Norm Situation Conduct where
  source := stateSource "čl. 39 st. 1"
  scope s := s.requested = true ∧ (s.enteredInBrcko = true ∨ s.enteredInFederation = true)
  exceptions := [{ source := stateSource "čl. 39 st. 3", holds := fun s => s.refusedWithoutGround = true }]
  deontic := .duty fun s c =>
    ((s.enteredInBrcko = true ∧ c.brckoBodyIssues = true) ∨
      (s.enteredInFederation = true ∧ c.municipalityIssues = true)) ∧ c.ministryIssues = false

def witness : Situation :=
  { requested := true, inMinistryRecords := true, enteredInBrcko := true, enteredInFederation := false
    refusedWithoutGround := false }

/-- A resident of Brčko, entered in the registers there only, changed to the Federation's citizenship by a decision of the Federal
Ministry, which keeps the record, and asks for the certificate; nobody has refused it. The Federation's law has the ministry issue
it; the state law has the body that keeps the register do so, and not the ministry. Two legal orders, and neither yields. -/
theorem conflict : GenuineConflict registersLaw stateLaw := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [registersLaw, witness]
  · simp [registersLaw, witness]
  · simp [stateLaw, witness]
  · simp [stateLaw, witness]
  · intro c ⟨hm, _, hn⟩
    rw [hm] at hn
    cases hn

/-- Control: after an unfounded refusal the state law too lets the ministry issue the certificate. -/
theorem no_collision_after_refusal (s : Situation) (h : s.refusedWithoutGround = true) :
    ¬ Collide registersLaw stateLaw s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih2339CrossCheck
