import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1678: retail trade in a medical device that is not in the Register, imported with the Agency's consent for a given patient: allowed in a specialised shop (FBiH rulebook 41/12 čl. 4 st. 2) vs a specialised shop may trade in a device only if it is in the Agency's register (state Zakon o lijekovima i medicinskim sredstvima čl. 111 st. 1)

Formalized in MH-1245.

State law (Službeni glasnik BiH 58/08):
* čl. 111 st. 1: 'Pravno i fizičko lice koje obavlja promet medicinskih sredstava na malo u specijaliziranim trgovinama može nabavljati medicinska
  sredstva samo od veletrgovaca …, odnosno može obavljati promet medicinskog sredstva samo ako je ono upisano u registar medicinskih
  sredstava kod Agencije.'
* čl. 111 st. 2 leaves to the entities the conditions 'u vezi s prostorom, opremom i kadrom', not which devices may be sold.
* čl. 110: retail trade covers 'nabavku, skladištenje, transport i prodaju'.
* čl. 141 st. 1: the entities must harmonise their regulations on medical devices with this law.

Rulebook (Službene novine Federacije BiH 41/12):
* čl. 4 st. 1 bans trade in devices that (al. 1) have no confirmation of entry in the Register, (al. 2) were distributed by an unregistered
  wholesaler, (al. 3) are expired or faulty.
* čl. 4 st. 2: 'Izuzetno od stava 1. alineja 1. ovog člana, u specijaliziranoj trgovini može se vršiti i promet na malo medicinskih sredstava koja
  nemaju potvrdu o upisu u Registar …, a namijenjena su za liječenje određenog pacijenta ili grupe pacijenata i za koje je Agencija izdala
  saglasnost za uvoz medicinskih sredstava.'
* čl. 2 st. 2 applies the state law to this trade.

The state import rulebook (Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava, 71/12, 64/13), read for the doubt of MH-950.
* čl. 13 st. 2: unregistered devices 'mogu se uvoziti samo uz saglasnost Agencije'; st. 3: applicants are registered wholesalers, natural persons
  who import on the proposal of a health care institution for individual treatment, and health care institutions. čl. 14 st. 1: the cases, among them
  (b) 'neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove'. čl. 15 tač. c: the final user's statement is signed by the director
  of the health care or scientific institution for which the device is imported.
* It governs manufacture and wholesale trade, import included. On what may reach the market it repeats the ban: 'Medicinska sredstva se ne
  mogu prometovati, niti plasirati na tržište: a) ako nisu upisana u Registar medicinskih sredstava' (čl. 12 tač. a). So the state's own
  bylaw does not read the import consent as a leave to sell at retail; the consent has its use in the device going to the institution
  that asked for it, or to the patient who imports it. (Class I devices may be imported by others too, čl. 13 st. 7; that is import again.)
  That the import rule itself goes against čl. 108 st. 2 of the law is BIH-0579.
* It is a bylaw under čl. 106 st. 5 and čl. 112 st. 3 of the law, on files and procedure, and cannot make an exception to čl. 111 st. 1. The law
  writes such an exception for medicines (čl. 31 st. 3, čl. 66), none for devices: čl. 103 frees some devices of marking only.
* The other reading, on which the Agency's consent stands in for entry in the register, is `registeredUnlessConsent`; on it nothing
  collides (`no_collision_if_consent_suffices`). It is the doubt the finding keeps.

Modelling choices.
* Situation: a seller and a device. Conduct: whether the seller trades in it at retail. The FBiH rulebook itself calls handing the device to
  the patient 'promet na malo', so the two texts speak of the same act.
* Devices of humanitarian origin are taken out of the state ban, although čl. 87 st. 2 applies the rules on humanitarian medicines only to
  their import: this narrows the state norm and does not touch the witness.
* The exception of čl. 4 st. 2 is from al. 1 only, so al. 2 and 3 stay conditions of the permission.
* Pharmacies: the rulebook's čl. 21 extends the rule to them, state čl. 111 st. 1 names specialised shops only; not claimed.
* Priority: two legal orders, so neither specialis nor posterior orders the norms, and neither text yields (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1678

open BihLaw

inductive Seller where
  /-- specijalizirana trgovina medicinskim sredstvima na malo -/
  | specialisedShop
  | pharmacy
  deriving DecidableEq, Repr

/-- A device offered for retail sale. -/
structure Offer where
  seller : Seller
  /-- Entered in the Agency's register of medical devices. -/
  registered : Bool
  /-- Meant for the treatment of a given patient or group of patients. -/
  forGivenPatients : Bool
  /-- The Agency consented to its import. -/
  importConsent : Bool
  /-- The distributor is entered in the Agency's register of wholesalers. -/
  distributorRegistered : Bool
  /-- Not expired and not found faulty. -/
  sound : Bool
  /-- Of humanitarian origin. -/
  humanitarian : Bool
  deriving DecidableEq, Repr

/-- Whether the seller trades in the device at retail. -/
structure Trade where
  sells : Bool
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- State law čl. 111 st. 1 (quoted above). Conditions encoded: a specialised shop. Exception, on the reading most favourable to the
rulebook: a device of humanitarian origin (čl. 87 st. 2). Compliant: it sells the device only if the device is in the register.
In force 29. 7. 2008. -/
def onlyRegistered : Norm Offer Trade :=
  { source := stateSource "čl. 111 st. 1"
    enacted := 20080729
    scope := fun o => o.seller = .specialisedShop
    exceptions := [{ source := stateSource "čl. 87 st. 2", holds := fun o => o.humanitarian = true }]
    deontic := .duty fun o t => t.sells = true → o.registered = true }

/-- FBiH rulebook čl. 4 st. 2 with st. 1 al. 2 and 3 (quoted above). Conditions encoded: a specialised shop; an unregistered device; meant for a
given patient or group; the Agency's consent to the import; a registered distributor; not expired or faulty. Allowed: to sell it.
In force 24. 5. 2012. -/
def maySellUnregistered : Norm Offer Trade :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim sredstvima na malo",
                gazette := "Službene novine Federacije BiH 41/12", article := "čl. 4 st. 2" }
    enacted := 20120524
    scope := fun o => o.seller = .specialisedShop ∧ o.registered = false ∧ o.forGivenPatients = true ∧ o.importConsent = true ∧
      o.distributorRegistered = true ∧ o.sound = true
    deontic := .permission fun _ t => t.sells = true }

/-- Witness: an orthopaedic device that is not in the register; a registered wholesaler imported it with the Agency's consent for the
treatment of one patient, on the proposal of a health care institution, and supplied it to a specialised shop. -/
def witness : Offer :=
  { seller := .specialisedShop, registered := false, forGivenPatients := true, importConsent := true, distributorRegistered := true,
    sound := true, humanitarian := false }

theorem state_applies (o : Offer) (hs : o.seller = .specialisedShop) (hh : o.humanitarian = false) : onlyRegistered.applies o := by
  refine ⟨hs, ?_⟩
  intro e he
  simp only [onlyRegistered, List.mem_singleton] at he
  subst he
  simp [hh]

/-- The shop sells the device to the patient. The FBiH rulebook allows it; the state law lets a specialised shop trade in a device only if it is
in the register. Two legal orders, neither text yields: genuine. -/
theorem conflict : GenuineConflict maySellUnregistered onlyRegistered :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, state_applies witness rfl rfl,
      ⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a registered device is outside the rulebook's exception. -/
theorem no_collision_registered (o : Offer) (h : o.registered = true) : ¬ Collide maySellUnregistered onlyRegistered o :=
  fun ⟨⟨⟨_, hr, _⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hr)

/-- Control: without the Agency's consent the rulebook allows nothing. -/
theorem no_collision_no_consent (o : Offer) (h : o.importConsent = false) : ¬ Collide maySellUnregistered onlyRegistered o :=
  fun ⟨⟨⟨_, _, _, hc, _⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hc)

/-- The reading not taken: the Agency's consent to the import stands in for entry in the register. -/
def registeredUnlessConsent : Norm Offer Trade :=
  { onlyRegistered with deontic := .duty fun o t => t.sells = true → o.registered = true ∨ o.importConsent = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_consent_suffices (o : Offer) : ¬ Collide maySellUnregistered registeredUnlessConsent o :=
  fun ⟨⟨⟨_, _, _, hc, _⟩, _⟩, _, _, _, hn⟩ => hn fun _ => Or.inr hc

end BihLaw.Findings.Bih1678
