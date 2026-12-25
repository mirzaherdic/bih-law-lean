import BihLaw.Defeasible

/-!
# BIH-1982 (rejected): the institution sends the death certificate to the registry service of the last residence (FBiH Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti čl. 12 st. 3), and reports the death to the registrar of the place of death when the burial is outside the Federation (Zakon o matičnim knjigama čl. 27 st. 5, čl. 28 st. 3)

Formalized in MH-1423. Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti (Službene novine Federacije BiH 68/12, 83/14); Zakon o matičnim
knjigama (ZMK; 37/12, 80/14); Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15).

* Rulebook čl. 12 st. 3: 'Potvrdu o smrti iz stava 2. ovog člana zdravstvena ustanova dostavlja matičnoj službi općine i grada u kojoj umrlo lice ima
  posljednje prijavljeno prebivalište, a ako nema prijavljeno prebivalište, onda posljednje poznato boravište umrlog lica …' (failing both: the place
  of burial in the Federation, which does not exist here).
* Rulebook čl. 12 st. 4: 'Upis činjenice smrti u matične knjige umrlih kod nadležnog matičara prijavljuju lica utvrđena u članu 28. Zakona o matičnim
  knjigama.'
* ZMK čl. 27 st. 5: 'Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili Brčko Distriku činjenica smrti
  prijavljuje se matičaru matičnog područja u kojem je smrt nastupila …' Čl. 28 st. 3: for a death in an institution the institution reports it.

**Two acts.** The rulebook keeps them apart: st. 3 is on sending the certificate, st. 4 on reporting the death for entry to the *competent* registrar, which it
leaves to the persons of ZMK čl. 28, the institution among them (čl. 28 st. 3). The certificate is what the entry rests on (ZMK čl. 29 st. 1), the report what
starts it; Uputstvo tač. 113a st. 5 speaks of the institution's report as an 'akt o smrti lica'. A hospital that sends the certificate to Zenica and
reports the death in Sarajevo has done both.

**The certificate reaches the right registrar.** A registrar who receives a certificate first checks whether he is competent (Uputstvo tač. 18 st. 1; tač. 113a st. 5
with st. 2 d, which repeats ZMK čl. 27 st. 5) and, if not, proceeds under čl. 65 of the ZUP (tač. 18 st. 3), whose st. 4 has a submission that came by post sent on to
the competent body. Čl. 12 st. 3 so sets where the certificate is sent, not who enters the death. The detour is clumsy, not contradictory.

**The reading not taken** (`conflict_if_certificate_is_the_report`): were sending the certificate the report itself, and there only one certificate, it could not go to
both. No text read says so; the rulebook on examining the dead (79/13), which sets the form, is not in the corpus.
-/

namespace BihLaw.Findings.Bih1982

open BihLaw

/-- A death in a health institution in the Federation. Municipalities and cities are numbers. -/
structure Death where
  /-- where the institution is -/
  diedAt : Nat
  /-- last registered residence in the Federation -/
  residence : Option Nat
  /-- last known stay in the Federation -/
  stay : Option Nat
  /-- buried abroad, in the other entity or in Brčko -/
  buriedOutside : Bool
  deriving Repr

/-- The registry service čl. 12 st. 3 names, if any. -/
def Death.certificateAddress (d : Death) : Option Nat := d.residence.or d.stay

/-- What the institution does. -/
structure Conduct where
  certificateTo : List Nat
  reportTo : List Nat
  deriving Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
    gazette := "Službene novine Federacije BiH 68/12, 83/14", article }

def zmk (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Rulebook čl. 12 st. 3 (quoted above). Condition encoded: a last registered residence or else a known stay. Compliant: the certificate is sent there. -/
def sendCertificate : Norm Death Conduct :=
  { source := rulebook "čl. 12 st. 3"
    enacted := 20141018
    scope := fun d => d.certificateAddress.isSome = true
    deontic := .duty fun d c => ∀ m, d.certificateAddress = some m → m ∈ c.certificateTo }

/-- ZMK čl. 27 st. 5 with čl. 28 st. 3 (quoted above). Condition encoded: burial outside the Federation. Compliant: the death is reported to the registrar of the
place of death. -/
def reportDeath : Norm Death Conduct :=
  { source := zmk "čl. 27 st. 5"
    enacted := 20120511
    scope := fun d => d.buriedOutside = true
    deontic := .duty fun d c => d.diedAt ∈ c.reportTo }

/-- Both can be done in every case. -/
theorem both_met (d : Death) : ∃ c : Conduct,
    (∀ m, d.certificateAddress = some m → m ∈ c.certificateTo) ∧ d.diedAt ∈ c.reportTo :=
  ⟨⟨d.certificateAddress.toList, [d.diedAt]⟩,
    fun m h => by simp [h], List.mem_singleton.2 rfl⟩

theorem no_collision (d : Death) : ¬ Collide sendCertificate reportDeath d :=
  fun ⟨_, _, hc⟩ => (both_met d).elim fun c h => hc c h

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict sendCertificate reportDeath :=
  fun ⟨d, h⟩ => no_collision d h.1

/-- The reading **not** taken: the one certificate is the report, so the conduct is the one place it goes to. -/
def sendOnly : Norm Death Nat :=
  { source := rulebook "čl. 12 st. 3"
    enacted := 20141018
    scope := fun d => d.certificateAddress.isSome = true
    deontic := .duty fun d c => d.certificateAddress = some c }

def reportOnly : Norm Death Nat :=
  { source := zmk "čl. 27 st. 5"
    enacted := 20120511
    scope := fun d => d.buriedOutside = true
    deontic := .duty fun d c => c = d.diedAt }

/-- Resident of Zenica (2), died in a hospital in Sarajevo (1), buried in Serbia. -/
def resident : Death := { diedAt := 1, residence := some 2, stay := none, buriedOutside := true }

theorem conflict_if_certificate_is_the_report : GenuineConflict sendOnly reportOnly :=
  ⟨resident,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun c h => by
      have h1 : some 2 = some c := h.1
      have h2 : c = 1 := h.2
      rw [h2] at h1
      exact absurd h1 (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1982
