import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.StatePravilnikOProizvodnjiIPrometuNaVelikoMedicinskihSredsta

/-!
# BIH-0579: import of medical devices not entered in the Agency's register: forbidden by the state Zakon o lijekovima i medicinskim sredstvima (čl. 108 st. 2 with čl. 107), allowed on the Agency's consent by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (čl. 13 st. 2, čl. 14 st. 1)

Restated in MH-668 on the rulebook in force. Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08;
in force on the eighth day after publication, čl. 142; no amending act found, `meta.json`) and the Pravilnik o
proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12, ispravka 64/13; the Ispravka applied
in `corpus/`, not an official consolidation; it touches only čl. 3 and 7), adopted by the Minister of Civil Affairs under
čl. 61 st. 2 of the Zakon o upravi and law čl. 106 st. 5 and čl. 112 st. 3 (manufacturers' documentation and
notification; notification of production and wholesale), none of them about import. Its čl. 18: "Ovaj Pravilnik stupa
na snagu osmog dana od dana objavljivanja u " Službenom glasniku BiH" i istim se stavljaju van snage odredbe od člana
29. do 33. i od člana 75. do 84. Pravilnika o medicinskim sredstvima ("Službeni glasnik BiH", broj 4/10)": published
11. 9. 2012, so in force and applied from 19. 9. 2012 (the generated `validity`). The finding as first stated (MH-644,
formalized in MH-648, cross-checked in MH-652) cited 4/10 čl. 81 st. 2 and čl. 82 st. 1, which governed only until
then; 71/12 čl. 13–14 re-enact the same permission.

Law čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i izvoz."
čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i prodaju medicinskih
sredstava, kao i izvoz i uvoz." St. 2: "Zabranjen je … promet medicinskih sredstava koja nisu upisana u registar
medicinskih sredstava koji vodi Agencija." čl. 87 st. 2 (the only import exception the law writes for devices):
"Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno se primjenjuju na uvoz medicinskih sredstava
humanitarnog porijekla."

Rulebook 71/12 čl. 13 st. 2: "Medicinska sredstva koja nisu upisana u Registar medicinskih sredstava mogu se uvoziti
samo uz saglasnost Agencije." St. 3: "Podnositelji zahtjeva za uvoz medicinskih sredstava iz prethodnog stava mogu
biti: a) pravne osobe koje su upisana u Registar veletrgovaca medicinskim sredstvima kojeg vodi Agencija; b) fizičke
osobe, ako uvoze medicinska sredstva na prijedlog zdravstvene ustanove, za potrebe pojedinačnog liječenja; c)
zdravstvene ustanove u BiH za neophodne potrebe obavljanja neometanog rada." čl. 14 st. 1: "Agencija izdaje saglasnost
za uvoz medicinskih sredstava koja nisu upisana u Registar medicinskih sredstava, u sljedećim slučajevima: a) ako je
hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice, klinike, kliničkog centra ili instituta; b) ako je
hitno potreban uvoz medicinskih sredstava neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove; c) ako
su namijenjena za naučno-istraživački rad, izuzev kliničkih ispitivanja, te ako su neophodna za rad većih privrednih
sistema u državi." St. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja
odobravaju nadležna entitetska ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta."

Modelling choices.
* Situation: an import into BiH of a medical device, on a date; whether the device is entered in the Agency's register;
  who imports (71/12 čl. 13 st. 3); which case of čl. 14 st. 1 it is; whether the Agency has given its consent; whether
  the device is of humanitarian origin or meant for a clinical trial. Conduct: whether the import is carried out.
* The witness is a registered wholesaler importing for a clinical centre: the import is wholesale trade on any reading
  (law čl. 108 st. 1), which keeps aside the doubt whether a health institution's or a patient's own import (71/12
  čl. 13 st. 3 tač. b, c) is 'promet'.
* Law: humanitarian import is an exception (čl. 87 st. 2). Import for a clinical trial is also written as an
  exception (law čl. 98 tač. c, čl. 117 st. 1), to stay on the safe side: the law does not say so, and the witness is
  no trial.
* Rulebook: čl. 13 st. 2 with st. 3 and čl. 14 st. 1 as one permission. čl. 14 st. 1 tač. c is read narrowly, its two
  conditions together (research, not a clinical trial, and needed for the work of larger economic systems); read as
  two cases it only widens the permission, and the witness is tač. a. Humanitarian and trial imports are left to the
  entity ministries (čl. 14 st. 2) and kept out of its scope. The documents of čl. 15 are what the consent is given on;
  they are not a further condition of the permission once the consent is given.
* 71/12 čl. 13 st. 7 (unregistered Class I devices imported by any legal or natural person "po odobrenju direktora
  Agencije …, ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan") is not formalized: it would need that
  assessment as an open term, and the conflict does not rest on it.
* The rulebook's permission is dated by its `validity` (`BihLaw.Validity.Generated.StatePravilnikOProizvodnjiIPrometu…`):
  it governs from 19. 9. 2012. The law's prohibition governs from 29. 7. 2008 and is left undated.
* State bylaw against the state law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0579

open BihLaw

/-- The dates of the rulebook 71/12 (generated from its `meta.json` `validity`). -/
abbrev rulebookValidity (S : Type) : Validity S :=
  BihLaw.Validity.Generated.StatePravilnikOProizvodnjiIPrometuNaVelikoMedicinskihSredsta.act S

/-- The case of 71/12 čl. 14 st. 1 the import is requested in. -/
inductive Case where
  /-- tač. a: urgently needed for the work of a hospital, clinic, clinical centre or institute -/
  | urgentInstitution
  /-- tač. b: urgently needed for individual treatment, on a health institution's proposal -/
  | urgentIndividual
  /-- tač. c, first condition: meant for scientific research -/
  | research
  /-- none of them -/
  | other
  deriving DecidableEq, Repr

/-- An import of a medical device into BiH. -/
structure Import where
  /-- The day of the import. -/
  date : Date
  /-- The goods are a medical device (law čl. 2, čl. 96). -/
  medicalDevice : Bool
  /-- The device is entered in the register of medical devices the Agency keeps (law čl. 108 st. 2, čl. 112; 71/12
  čl. 13 st. 1 and 2). -/
  registered : Bool
  /-- The importer is a legal person entered in the Agency's register of wholesalers of medical devices (71/12 čl. 13
  st. 3 tač. a; law čl. 109 tač. a). -/
  registeredWholesaler : Bool
  /-- The importer is a natural person importing on a health institution's proposal for individual treatment (71/12
  čl. 13 st. 3 tač. b). -/
  patientOnProposal : Bool
  /-- The importer is a health institution in BiH importing for the necessary needs of its unhindered work (71/12
  čl. 13 st. 3 tač. c). -/
  healthInstitution : Bool
  case : Case
  /-- The devices are needed for the work of larger economic systems in the state (71/12 čl. 14 st. 1 tač. c, second
  condition). -/
  largeEconomicSystems : Bool
  /-- The Agency has given its consent to the import (71/12 čl. 13 st. 2, čl. 14 st. 1). -/
  agencyConsent : Bool
  /-- The device comes from humanitarian aid (law čl. 87 st. 2; 71/12 čl. 14 st. 2). -/
  humanitarian : Bool
  /-- The device is meant for a clinical trial (law čl. 98 tač. c, čl. 117; 71/12 čl. 14 st. 1 tač. c, st. 2). -/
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
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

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

/-- 71/12 čl. 13 st. 2: "Medicinska sredstva koja nisu upisana u Registar medicinskih sredstava mogu se uvoziti samo
uz saglasnost Agencije.", with st. 3 (the applicants) and čl. 14 st. 1 (the cases the Agency consents in).

Conditions encoded: a medical device not entered in the register; the applicant is a registered wholesaler, a patient
on a health institution's proposal, or a health institution (st. 3); one of the cases of čl. 14 st. 1 (tač. c: research,
not a clinical trial, and needed for larger economic systems, read narrowly); not humanitarian aid and not for a
clinical trial (čl. 14 st. 2); the Agency's consent given. Allowed: the import. -/
def importOnConsent : Norm Import Conduct :=
  { source := rulebookSrc "čl. 13 st. 2 (with st. 3, čl. 14 st. 1)"
    scope := fun i => i.medicalDevice = true ∧ i.registered = false ∧
      (i.registeredWholesaler = true ∨ i.patientOnProposal = true ∨ i.healthInstitution = true) ∧
      (i.case = .urgentInstitution ∨ i.case = .urgentIndividual ∨
        (i.case = .research ∧ i.largeEconomicSystems = true)) ∧
      i.clinicalTrial = false ∧ i.humanitarian = false ∧ i.agencyConsent = true
    deontic := .permission fun _ c => c.imported = true }

/-- When the rulebook governs (its čl. 18: in force and applied from 19. 9. 2012, not repealed), placed by the day of
the import. -/
def rulebookTime : Temporal Import :=
  { validity := rulebookValidity Import, source := rulebookSrc "čl. 18", time := fun i => i.date }

/-- The permission, governing only from 19. 9. 2012. -/
def importOnConsentDated : Norm Import Conduct := importOnConsent.dated rulebookTime

/-- The rulebook's first day of application, as generated: 19. 9. 2012. -/
theorem rulebook_appliesFrom : (rulebookValidity Import).appliesFrom.date? = some ⟨2012, 9, 19⟩ := rfl

/-- Witness: on 19 December 2026 a wholesaler entered in the Agency's register imports, with the Agency's consent, an
implant not entered in the register of medical devices that a clinical centre urgently needs for its work (71/12 čl. 14
st. 1 tač. a); not humanitarian aid, not for a clinical trial. -/
def witness : Import :=
  { date := ⟨2026, 12, 19⟩, medicalDevice := true, registered := false, registeredWholesaler := true,
    patientOnProposal := false, healthInstitution := false, case := .urgentInstitution,
    largeEconomicSystems := false, agencyConsent := true, humanitarian := false, clinicalTrial := false }

/-- The law's prohibition governs an import of an unregistered device that is neither humanitarian nor for a trial. -/
theorem law_applies_of (i : Import) (hd : i.medicalDevice = true) (hr : i.registered = false)
    (hh : i.humanitarian = false) (ht : i.clinicalTrial = false) : noTradeUnregistered.applies i := by
  refine ⟨⟨hd, hr⟩, ?_⟩
  intro e he
  simp only [noTradeUnregistered, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · show ¬ i.humanitarian = true; rw [hh]; exact fun h => Bool.noConfusion h
  · show ¬ i.clinicalTrial = true; rw [ht]; exact fun h => Bool.noConfusion h

theorem law_applies : noTradeUnregistered.applies witness := law_applies_of witness rfl rfl rfl rfl

/-- The rulebook governs every import from 19. 9. 2012 on: it is not repealed. -/
theorem rulebook_governs_of (i : Import) (h : (⟨2012, 9, 19⟩ : Date) ≤ i.date) : rulebookTime.Governs i :=
  ⟨h, .inl trivial⟩

/-- The rulebook governs the witness: 19. 9. 2012 ≤ 19. 12. 2026, and it is not repealed. -/
theorem rulebook_governs : rulebookTime.Governs witness :=
  rulebook_governs_of witness (by decide)

theorem rulebook_applies : importOnConsentDated.applies witness :=
  Norm.dated_applies.2
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl, .inl rfl, rfl, rfl, rfl⟩, rulebook_governs⟩

theorem collide : Collide importOnConsentDated noTradeUnregistered witness :=
  ⟨rulebook_applies, law_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in December 2026 a registered wholesaler imports, on the Agency's consent, an unregistered
device a clinical centre urgently needs. The rulebook, in force since 19. 9. 2012, allows the import (71/12 čl. 13
st. 2, st. 3 tač. a, čl. 14 st. 1 tač. a); the law forbids trade in devices not entered in the Agency's register and
counts import as trade (čl. 107, čl. 108 st. 1 and 2), with no exception for this case. The rulebook allows what its
law forbids. A state bylaw against the state law, neither yields: no reconciling rule decides (*lex superior* names
the law). -/
theorem conflict : GenuineConflict importOnConsentDated noTradeUnregistered :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same import urgently needed for one patient's treatment, on a health institution's proposal (čl. 14 st. 1
tač. b). -/
def witnessIndividual : Import := { witness with case := .urgentIndividual }

/-- The case of tač. b collides too. -/
theorem collide_individual : Collide importOnConsentDated noTradeUnregistered witnessIndividual :=
  ⟨Norm.dated_applies.2
      ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl, .inr (.inl rfl), rfl, rfl, rfl⟩,
        rulebook_governs_of witnessIndividual (by decide)⟩,
    law_applies_of witnessIndividual rfl rfl rfl rfl, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Control: before 19. 9. 2012 the rulebook 71/12 did not govern, so its permission collides with nothing (the
4/10 rulebook's čl. 81–82, which it replaced, governed then). -/
theorem no_collision_before_rulebook (i : Import) (h : i.date < ⟨2012, 9, 19⟩) :
    ¬ Collide importOnConsentDated noTradeUnregistered i := by
  intro ⟨ha, _, _⟩
  have hg := (Norm.dated_applies.1 ha).2
  have hr : (⟨2012, 9, 19⟩ : Date) ≤ i.date := hg.1
  exact absurd h (Nat.not_lt.2 hr)

/-- Control: a device entered in the register: the law's prohibition does not govern (71/12 čl. 13 st. 1 lets it be
imported without consent). -/
theorem no_collision_registered (i : Import) (h : i.registered = true) :
    ¬ Collide importOnConsentDated noTradeUnregistered i := by
  intro ⟨_, ⟨⟨_, hr⟩, _⟩, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

/-- Control: humanitarian aid is the law's own exception (čl. 87 st. 2); nothing collides. -/
theorem no_collision_humanitarian (i : Import) (h : i.humanitarian = true) :
    ¬ Collide importOnConsentDated noTradeUnregistered i :=
  not_collide_of_defeated_right ⟨humanitarianImport, by simp [noTradeUnregistered], h⟩

end BihLaw.Findings.Bih0579
