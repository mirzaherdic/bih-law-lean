import BihLaw.Defeasible

/-!
# BIH-1678, cross-check (MH-1504)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

State Zakon o lijekovima i medicinskim sredstvima čl. 111 st. 1: a person retailing medical devices in a specialised
shop may trade in a device only if it is entered in the Agency's register. FBiH rulebook 41/12 čl. 4 st. 2: a
specialised shop may also retail a device without a certificate of entry, if it is for a given patient or group and the
Agency consented to its import.
-/

namespace BihLaw.Findings.Bih1678CrossCheck

/-- A person with a medical device in stock (state law čl. 96) in the Federation. -/
structure Case where
  /-- the person retails medical devices in a specialised shop (state law čl. 111 st. 1; rulebook čl. 3) -/
  specialisedShop : Bool
  /-- the device is entered in the register of medical devices kept by the Agency (state law čl. 8 tač. a, čl. 112) -/
  registered : Bool
  /-- there is a certificate of that entry ('potvrda o upisu', state law čl. 8 tač. f) -/
  certificate : Bool
  /-- 'namijenjena su za liječenje određenog pacijenta ili grupe pacijenata' -/
  forGivenPatients : Bool
  /-- 'za koje je Agencija izdala saglasnost za uvoz medicinskih sredstava' -/
  importConsent : Bool
  /-- distributed by a wholesaler not entered with the Agency (rulebook čl. 4 st. 1 alineja 2; state law čl. 111 st. 1) -/
  unregisteredWholesaler : Bool
  /-- expired or found defective (rulebook čl. 4 st. 1 alineja 3) -/
  expiredOrDefective : Bool

inductive Conduct where
  /-- sells or dispenses the device at retail -/
  | sells
  | refuses
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o lijekovima i medicinskim sredstvima"
    gazette := "Službeni glasnik BiH 58/08", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim sredstvima na malo"
    gazette := "Službene novine Federacije BiH 41/12", article }

/-- State law čl. 111 st. 1: "Pravno i fizičko lice koje obavlja promet medicinskih sredstava na malo u
specijaliziranim trgovinama … može obavljati promet medicinskog sredstva samo ako je ono upisano u registar
medicinskih sredstava kod Agencije." Retail trade includes sale (čl. 110).

No exception: the law frees urgently imported *medicines* from the marketing permit (čl. 31 st. 3), not devices; čl. 103
is about marking; čl. 87 st. 2 is about humanitarian imports. The state rulebook 71/12 lets the Agency consent to the
import of unregistered devices (čl. 13 and 14) but itself forbids trading in them (čl. 6 st. 2, čl. 12 tač. a). Čl. 111
st. 2 leaves the entities only 'prostorom, opremom i kadrom'. -/
def onlyRegistered : Norm Case Conduct :=
  { source := law "čl. 111 st. 1"
    enacted := 20080729
    scope := fun s => s.specialisedShop = true
    deontic := .duty fun s c => c = .sells → s.registered = true }

/-- Rulebook čl. 4 st. 2: "Izuzetno od stava 1. alineja 1. ovog člana, u specijaliziranoj trgovini može se vršiti i
promet na malo medicinskih sredstava koja nemaju potvrdu o upisu u Registar medicinskih sredstava koji vodi Agencij, a
namijenjena su za liječenje određenog pacijenta ili grupe pacijenata i za koje je Agencija izdala saglasnost za uvoz
medicinskih sredstava." It lifts only alineja 1, so the bans of alineje 2 and 3 remain and are conditions here.

Čl. 2 st. 2 ("primjenjuju se i odredbe Zakona o lijekovima i medicinskim sredstvima") applies the state law as well; it
does not say that čl. 4 st. 2 gives way to it, so `yields` stays empty. -/
def givenPatients : Norm Case Conduct :=
  { source := rulebook "čl. 4 st. 2"
    enacted := 20120524
    scope := fun s => s.specialisedShop = true ∧ s.certificate = false ∧ s.forGivenPatients = true ∧
      s.importConsent = true ∧ s.unregisteredWholesaler = false ∧ s.expiredOrDefective = false
    deontic := .permission fun _ c => c = .sells }

/-- An unregistered device, imported with the Agency's consent for one patient, in a specialised shop. -/
def witness : Case :=
  { specialisedShop := true, registered := false, certificate := false, forGivenPatients := true
    importConsent := true, unregisteredWholesaler := false, expiredOrDefective := false }

/-- **The conflict.** A specialised shop sells a device that is not in the register, imported by a registered wholesaler
with the Agency's consent for the treatment of a given patient. The FBiH rulebook allows the sale; the state law allows
a shop to trade only in registered devices. -/
theorem conflict : GenuineConflict givenPatients onlyRegistered :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      Conduct.sells, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (by simp [givenPatients, onlyRegistered, law, rulebook]) id id⟩

/-- Control: a device that is registered, though the certificate is missing, may be sold under both. -/
theorem no_collision_registered {s : Case} (h : s.registered = true) : ¬ Collide givenPatients onlyRegistered s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih1678CrossCheck
