import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0579: import of medical devices not entered in the Agency's register: forbidden by the state Zakon o lijekovima i medicinskim sredstvima (čl. 108 st. 2 with čl. 107), allowed on the Agency's consent by the Pravilnik o medicinskim sredstvima (čl. 81 st. 2, čl. 82 st. 1)

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found, `meta.json`) and the
Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; 21/22 applied in `corpus/`, not an official
consolidation; 21/22 does not touch čl. 81–82), adopted by the Minister of Civil Affairs under law čl. 99 st. 7,
100 st. 4, 106 st. 5, 112 st. 3 and 113 st. 4 (none of them about import). Formalized in MH-648.

Law čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i izvoz."
čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i prodaju medicinskih
sredstava, kao i izvoz i uvoz." St. 2: "Zabranjen je … promet medicinskih sredstava koja nisu upisana u registar
medicinskih sredstava koji vodi Agencija." čl. 87 st. 2 (the only import exception the law writes for devices):
"Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno se primjenjuju na uvoz medicinskih sredstava
humanitarnog porijekla." For medicines the law itself lets the entity ministries approve urgent and research imports
without an authorisation (čl. 31 st. 3, čl. 66 st. 3); it applies neither to devices, and čl. 8 (the Agency's
competences for devices) gives the Agency no power to consent to such imports.

Rulebook čl. 81 st. 2: "Uvoz medicinskih sredstva koja nisu upisana u Registar vrši se na temelju suglasnosti Agencije
za uvoz." St. 3 tač. a: applicants may be "pravna lica koja su upisana u Registar veletrgovac medicinskim sredstvima
kojeg vodi Agencija". čl. 82 st. 1: "Agencija izdaje suglasnost za uvoz medicinskih sredstava koja nisu upisana u
registar u sljedećim slučajevima: a) ako je hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice,
klinike, kliničkog centra ili instituta; b) … pojedinačno liječenje, na prijedlog zdravstvene ustanove; c) ako su
namjenjena za naučno istraživački rad, izuzev kliničkih ispitivanja." St. 2: "Uvoz medicinskih sredstava iz
humanitarne pomoći i za potrebe kliničkog ispitivanja odobravaju nadležna entitetska ministarstva zdravlja …".

Modelling choices.
* Situation: an import into BiH of a medical device; whether the device is entered in the Agency's register; whether
  the importer is a legal person entered in the Agency's wholesale register (rulebook čl. 81 st. 3 tač. a; law
  čl. 109 tač. a), so that the import is wholesale trade on any reading (law čl. 108 st. 1); which case of rulebook
  čl. 82 st. 1 it is; whether the Agency has given its consent; whether the device is of humanitarian origin or meant
  for a clinical trial. Conduct: whether the import is carried out.
* The witness is a registered wholesaler importing for a clinical centre: that keeps aside the doubt whether a
  hospital's or a patient's own import (rulebook čl. 81 st. 3 tač. b, c) is 'promet'.
* Law: humanitarian import is an exception (čl. 87 st. 2). Import for a clinical trial is also written as an
  exception (law čl. 98 tač. c, čl. 117 st. 1: trial devices are devices, and a notified trial may start), to stay on
  the safe side: the law does not say so, and the witness is no trial.
* Rulebook: čl. 81 st. 2 with čl. 82 st. 1 as one permission: an unregistered device, an eligible applicant, one of
  the three cases (research without clinical trials), the Agency's consent; humanitarian and trial imports are left
  to the entity ministries (čl. 82 st. 2) and kept out of its scope.
* State bylaw against the state law it implements, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0579

/-- The case of rulebook čl. 82 st. 1 the import is requested in. -/
inductive Case where
  /-- tač. a: urgently needed for the work of a hospital, clinic, clinical centre or institute -/
  | urgentInstitution
  /-- tač. b: urgently needed for individual treatment, on a health institution's proposal -/
  | urgentIndividual
  /-- tač. c: scientific research -/
  | research
  /-- none of them -/
  | other
  deriving DecidableEq, Repr

/-- An import of a medical device into BiH. -/
structure Import where
  /-- The goods are a medical device (law čl. 96). -/
  medicalDevice : Bool
  /-- The device is entered in the register of medical devices the Agency keeps (law čl. 108 st. 2, čl. 112). -/
  registered : Bool
  /-- The importer is a legal person entered in the Agency's register of wholesalers of medical devices (rulebook
  čl. 81 st. 3 tač. a; law čl. 109 tač. a). -/
  registeredWholesaler : Bool
  /-- The importer is a health institution (rulebook čl. 81 st. 3 tač. b). -/
  healthInstitution : Bool
  /-- The importer is a natural person importing on a health institution's proposal for individual treatment
  (rulebook čl. 81 st. 3 tač. c). -/
  patientOnProposal : Bool
  case : Case
  /-- The Agency has given its consent to the import (rulebook čl. 81 st. 2, čl. 82 st. 1). -/
  agencyConsent : Bool
  /-- The device comes from humanitarian aid (law čl. 87 st. 2; rulebook čl. 82 st. 2). -/
  humanitarian : Bool
  /-- The device is meant for a clinical trial (law čl. 98 tač. c, čl. 117; rulebook čl. 82 st. 1 tač. c, st. 2). -/
  clinicalTrial : Bool
  deriving Repr

/-- What happens: the import is carried out. -/
structure Conduct where
  imported : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Law čl. 87 st. 2: "Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno se primjenjuju na uvoz
medicinskih sredstava humanitarnog porijekla." -/
def humanitarianImport : Exception Import :=
  { source := lawSrc "čl. 87 st. 2", holds := fun i => i.humanitarian = true }

/-- Devices meant for a clinical trial (law čl. 98 tač. c "namijenjeni kliničkom ispitivanju"; čl. 117 st. 1, the
trial notified to the Agency). Taken as an exception to stay on the safe side; the law does not write one. -/
def trialImport : Exception Import :=
  { source := lawSrc "čl. 98 tač. c, čl. 117 st. 1", holds := fun i => i.clinicalTrial = true }

/-- Law čl. 108 st. 2: "Zabranjen je … promet medicinskih sredstava koja nisu upisana u registar medicinskih sredstava
koji vodi Agencija", with čl. 107 "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz
i izvoz" and čl. 108 st. 1 (wholesale "kao i izvoz i uvoz").

Conditions encoded: the goods are a medical device not entered in the Agency's register (every import is trade,
čl. 107). Exceptions: humanitarian import (čl. 87 st. 2); import for a clinical trial (safe side). Compliant: the
import is not carried out. -/
def noTradeUnregistered : Norm Import Conduct :=
  { source := lawSrc "čl. 108 st. 2 (with čl. 107, čl. 108 st. 1)"
    scope := fun i => i.medicalDevice = true ∧ i.registered = false
    exceptions := [humanitarianImport, trialImport]
    deontic := .duty fun _ c => c.imported = false }

/-- Rulebook čl. 81 st. 2: "Uvoz medicinskih sredstva koja nisu upisana u Registar vrši se na temelju suglasnosti
Agencije za uvoz.", with st. 3 (the applicants) and čl. 82 st. 1 (the cases the Agency consents in).

Conditions encoded: a medical device not entered in the register; the applicant is a registered wholesaler, a health
institution, or a patient on a health institution's proposal; one of the cases of čl. 82 st. 1 (research not a
clinical trial); not humanitarian aid (čl. 82 st. 2); the Agency's consent given. Allowed: the import. -/
def importOnConsent : Norm Import Conduct :=
  { source := rulebookSrc "čl. 81 st. 2 (with st. 3, čl. 82 st. 1)"
    scope := fun i => i.medicalDevice = true ∧ i.registered = false ∧
      (i.registeredWholesaler = true ∨ i.healthInstitution = true ∨ i.patientOnProposal = true) ∧
      i.case ≠ .other ∧ i.clinicalTrial = false ∧ i.humanitarian = false ∧ i.agencyConsent = true
    deontic := .permission fun _ c => c.imported = true }

/-- Witness: a wholesaler entered in the Agency's register imports, with the Agency's consent, an implant not entered
in the register of medical devices that a clinical centre urgently needs for its work (rulebook čl. 82 st. 1 tač. a);
not humanitarian aid, not for a clinical trial. -/
def witness : Import :=
  { medicalDevice := true, registered := false, registeredWholesaler := true, healthInstitution := false,
    patientOnProposal := false, case := .urgentInstitution, agencyConsent := true, humanitarian := false,
    clinicalTrial := false }

theorem law_applies : noTradeUnregistered.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noTradeUnregistered, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

theorem collide : Collide importOnConsent noTradeUnregistered witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, .inl rfl, fun h => Case.noConfusion h, rfl, rfl, rfl⟩,
    law_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a registered wholesaler imports, on the Agency's consent, an unregistered device a clinical
centre urgently needs. The rulebook allows the import (čl. 81 st. 2, čl. 82 st. 1 tač. a); the law forbids trade in
devices not entered in the Agency's register and counts import as trade (čl. 107, čl. 108 st. 1 and 2), with no
exception for this case. The rulebook allows what its law forbids. A state bylaw against the state law, neither
yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict importOnConsent noTradeUnregistered :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a device entered in the register: the law's prohibition does not govern (rulebook čl. 81 st. 1 lets it be
imported without consent). -/
theorem no_collision_registered (i : Import) (h : i.registered = true) :
    ¬ Collide importOnConsent noTradeUnregistered i := by
  intro ⟨_, ⟨⟨_, hr⟩, _⟩, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

/-- Control: humanitarian aid is the law's own exception (čl. 87 st. 2); nothing collides. -/
theorem no_collision_humanitarian (i : Import) (h : i.humanitarian = true) :
    ¬ Collide importOnConsent noTradeUnregistered i :=
  not_collide_of_defeated_right ⟨humanitarianImport, by simp [noTradeUnregistered], h⟩

end BihLaw.Findings.Bih0579
