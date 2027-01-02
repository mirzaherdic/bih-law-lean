import BihLaw.Defects

/-!
# BIH-2933 (rejected): a trophy cold weapon in Kanton Sarajevo and the certificate that it was disabled (čl. 34 st. 3, čl. 59 st. 1, čl. 5 st. 1 tač. a item 14)

Recorded as an `impossible_duty` (MH-1673), rejected in MH-2046. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26 (in force 15 May 2026).

**The text.**
* čl. 5 st. 1 tač. a item 14: '"trofejno oružje" je vatreno i vazdušno oružje koje je od strane ovlaštene organizacije ili ovlaštenog pojedinca trajno onesposobljeno za upotrebu i hladno oružje koje se čuva kao uspomena iz
  ranijeg perioda historije ili za njegovog vlasnika predstavlja ličnu ili porodičnu uspomenu, odnosno trofej'. Trophy weapons are category C (čl. 6 st. 1 tač. d item 4).
* čl. 34 st. 2: to be reported within eight days of the acquisition. St. 3: 'Lice koje prijavljuje trofejno oružje, donosi oružje na uvid u nadležnu policijsku upravu i pored dokaza o porijeklu, prilaže i potvrdu o
  onesposobljenosti, izdatu od strane ovlaštene organizacije ili obrtnika.'
* čl. 59 st. 1: the workshops of čl. 58 may take in for disabling 'samo oružje za koje je izdata važeća isprava o oružju'. St. 2: 'nakon izvršenog … trajnog onesposobljavanja' they issue a certificate.

**Why the candidate is rejected** (`Reading.whereDisabled`). The certificate proves that the weapon was disabled (čl. 59 st. 2: it is issued after the work is done). The definition makes that a condition of a trophy only for
firearms and air weapons; a cold weapon is a trophy because it is kept as a memory. So for the sabre there is nothing the certificate could prove, and st. 3 asks for it where the law asks for the disabling. The split is this
law's own: the laws of Tuzlanski (čl. 3 st. 1 tač. m) and Unsko-sanski kanton (čl. 2 st. 1 tač. 14) want every trophy disabled, cold weapons too. Read so, st. 3 can be met in every case it governs (`not_impossible`). This is an
inference from the definition; st. 3 itself makes no difference between kinds of trophies.

**Control.** Read by its letter for every trophy, st. 3 could not be met for a sabre without a document: no workshop may take it in, and its first document, the certificate of report (čl. 34 st. 4), comes only after the
report (`impossible_if_literal`).
-/

namespace BihLaw.Findings.Bih2933

inductive Kind where
  | firearm | air | cold
  deriving DecidableEq, Repr

/-- A weapon just acquired and to be reported. -/
structure Weapon where
  kind : Kind
  /-- kept as a memory of an earlier time, or a personal or family memory or trophy -/
  keepsake : Bool
  /-- permanently disabled by an authorised organisation or person, who then issued the certificate of čl. 59 st. 2 -/
  disabled : Bool
  /-- a valid weapon document exists for it before the report -/
  document : Bool
  /-- the person is of čl. 34 st. 1: a natural person over 18, a legal person or a craftsman -/
  mayHold : Bool
  deriving DecidableEq, Repr

/-- The definition of a trophy weapon (quoted above). -/
def Trophy (w : Weapon) : Prop :=
  (w.kind ≠ .cold ∧ w.disabled = true) ∨ (w.kind = .cold ∧ w.keepsake = true)

/-- The report. -/
structure Report where
  /-- within eight days of the acquisition (čl. 34 st. 2) -/
  inTime : Bool
  /-- the weapon is brought for inspection, with proof of where it comes from -/
  broughtWithOrigin : Bool
  /-- the certificate that it was disabled is enclosed -/
  certificate : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- the certificate is asked for every trophy -/
  | literal
  /-- it is asked where the definition asks for the disabling -/
  | whereDisabled
  deriving DecidableEq, Repr

/-- Whether st. 3 asks for the certificate. -/
def Asked : Reading → Weapon → Prop
  | .literal, _ => True
  | .whereDisabled, w => w.kind ≠ .cold

/-- A certificate can be had for a weapon already disabled, or for one a workshop may take in (čl. 59 st. 1, 2). -/
def Obtainable (w : Weapon) : Prop := w.disabled = true ∨ w.document = true

/-- čl. 34 st. 2 and 3 (quoted above). Conditions encoded: a person of st. 1, a trophy weapon. Compliant: a report in time, with the weapon and the proof of its origin, with the certificate where it is asked; a certificate can be
enclosed only if the law lets one be issued. -/
def report (r : Reading) : Norm Weapon Report :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
                gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 34 st. 3" }
    enacted := 20260515
    scope := fun w => w.mayHold = true ∧ Trophy w
    deontic := .duty fun w c => c.inTime = true ∧ c.broughtWithOrigin = true ∧ (Asked r w → c.certificate = true) ∧
      (c.certificate = true → Obtainable w) }

/-- **The rejection.** With the certificate asked where the definition asks for the disabling, every trophy can be reported as čl. 34 wants. -/
theorem not_impossible : ¬ ImpossibleDuty (report .whereDisabled) :=
  not_impossibleDuty_of_meetable (n := report .whereDisabled) rfl fun w h => by
    rcases h.1.2 with ⟨_, hd⟩ | ⟨hk, _⟩
    · exact ⟨⟨true, true, true⟩, rfl, rfl, fun _ => rfl, fun _ => Or.inl hd⟩
    · exact ⟨⟨true, true, false⟩, rfl, rfl, fun ha => absurd hk ha, fun hc => Bool.noConfusion hc⟩

/-- A grandfather's sabre, kept as a family memory, never disabled and without any document (category D needs none, čl. 35). -/
def sabre : Weapon := { kind := .cold, keepsake := true, disabled := false, document := false, mayHold := true }

/-- The sabre is a trophy although nobody disabled it. -/
theorem sabre_trophy : Trophy sabre := Or.inr ⟨rfl, rfl⟩

/-- Control: by the letter of st. 3 the sabre could never be reported properly. -/
theorem impossible_if_literal : ImpossibleDuty (report .literal) :=
  ⟨sabre, Norm.applies_of_no_exceptions rfl ⟨rfl, sabre_trophy⟩, fun _ hc =>
    (hc.2.2.2 (hc.2.2.1 trivial)).elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩

/-- Control: the letter of st. 3 fails only for cold weapons. -/
theorem literal_met_for_disabled (w : Weapon) (h : w.disabled = true) : ¬ ImpossibleDutyAt (report .literal) w :=
  fun hi => hi.2 ⟨true, true, true⟩ ⟨rfl, rfl, fun _ => rfl, fun _ => Or.inl h⟩

end BihLaw.Findings.Bih2933
