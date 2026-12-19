import BihLaw.Defeasible

/-!
# BIH-0579, cross-check (MH-677)

Second, blind formalization of BIH-0579: the import of a medical device not entered in the Agency's
register is forbidden by the state Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH
58/08) and allowed, with the Agency's consent, by the Pravilnik o proizvodnji i prometu na veliko
medicinskih sredstava (Službeni glasnik BiH 71/12, ispravka 64/13). Written from the claim and the
articles in `corpus/` only, before opening the first module or the finding's explanation.

## The law (58/08, no amendment found; not consolidated)

* čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i
  izvoz."
* čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i
  prodaju medicinskih sredstava, kao i izvoz i uvoz."
* čl. 108 st. 2: "Zabranjen je promet medicinskih sredstava koja nisu usklađena s propisanim općim i
  posebnim zahtjevima …, odnosno promet medicinskih sredstava koja nisu upisana u registar medicinskih
  sredstava koji vodi Agencija."
* čl. 112 st. 1: "Agencija vodi … registar medicinskih sredstava koja su u prometu u BiH."
* čl. 96 st. 1 (and čl. 2 tač. iii): a medical device is an instrument, apparatus, material or other
  product applied to humans that does not achieve its principal intended purpose by pharmacological,
  immunological or metabolic action, for the purposes listed.

So import is trade (čl. 107 for trade in general, čl. 108 st. 1 for wholesale trade), and trade in a
medical device not entered in the Agency's register is forbidden, to anyone, with no qualification in
the article. The second limb of čl. 108 st. 2 ("odnosno … nisu upisana u registar") is read as a
prohibition of its own: an unregistered device may not be traded even if it conforms to the technical
requirements.

**Exceptions the law writes.** For medicinal products the law has exceptions to the authorisation
requirement and import routes for unauthorised products (čl. 31 st. 2 and 3; čl. 66 st. 3, 7 and 8).
Its chapter on medical devices (čl. 96–123) has none for unregistered devices. The only provision that
reaches medical devices is čl. 87 st. 2: "Odredbe vezane za uvoz lijekova humanitarnog porijekla
analogno se primjenjuju na uvoz medicinskih sredstava humanitarnog porijekla." Read with čl. 85 st. 1
(humanitarian medicinal products imported "samo uz prethodnu saglasnost nadležnih ministarstava
entiteta") and čl. 31 st. 2 tač. f (no marketing authorisation needed for them), it may let humanitarian
devices in without registration. It is written here as an `Exception` to čl. 108 st. 2 (`humanitarian`),
the broadest reading, so that the conflict does not rest on it: the witness is not humanitarian. No
article of the law exempts devices for research, and čl. 31 st. 2 tač. e (medicinal products for
"pretklinička ispitivanja i naučni razvoj") is written for medicinal products only; no analogy clause
extends it. The transitional čl. 140 st. 6 (procedures begun before the law entered into force) does not
reach a situation of 2012 or later.

## The rulebook (71/12, ispravka 64/13; adopted under čl. 106 st. 5 and čl. 112 st. 3 of the law)

* čl. 13 st. 1: "Medicinska sredstva za koja je izdato rješenje o upisu u Registar medicinskih
  sredstava, uvoze se bez posebne saglasnosti Agencije."
* čl. 13 st. 2: "Medicinska sredstva koja nisu upisana u Registar medicinskih sredstava mogu se
  uvoziti samo uz saglasnost Agencije."
* čl. 13 st. 3: "Podnositelji zahtjeva za uvoz medicinskih sredstava iz prethodnog stava mogu biti:
  a) pravne osobe koje su upisana u Registar veletrgovaca medicinskim sredstvima kojeg vodi Agencija;
  b) fizičke osobe, ako uvoze medicinska sredstva na prijedlog zdravstvene ustanove, za potrebe
  pojedinačnog liječenja; c) zdravstvene ustanove u BiH za neophodne potrebe obavljanja neometanog
  rada."
* čl. 14 st. 1: "Agencija izdaje saglasnost za uvoz medicinskih sredstava koja nisu upisana u Registar
  medicinskih sredstava, u sljedećim slučajevima: a) ako je hitno potreban uvoz medicinskih sredstava
  neophodnih za rad bolnice, klinike, kliničkog centra ili instituta; b) ako je hitno potreban uvoz
  medicinskih sredstava neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove; c) ako
  su namijenjena za naučno-istraživački rad, izuzev kliničkih ispitivanja, te ako su neophodna za rad
  većih privrednih sistema u državi."
* čl. 14 st. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja
  odobravaju nadležna entitetska ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta."
* čl. 15 tač. d: the documents for a request "za uvoz proizvoda u naučno-istraživačke svrhe" need a
  statement of the legal person conducting the research instead of the quality certificate.
* čl. 6 st. 2 and čl. 12 tač. a repeat the law's prohibition ("Medicinska sredstva se ne mogu
  prometovati, niti plasirati na tržište: a) ako nisu upisana u Registar medicinskih sredstava"), so
  the rulebook also contradicts itself; the claim is the law against čl. 13 st. 2 and čl. 14 st. 1.

So the rulebook allows the import of an unregistered device when the Agency has consented, on the
request of one of the applicants of čl. 13 st. 3, in a case of čl. 14 st. 1, for a device not of
humanitarian aid and not for a clinical investigation (those go to the entity ministries, čl. 14 st. 2).
The "Registar medicinskih sredstava" of the rulebook is the law's "registar medicinskih sredstava koji
vodi Agencija" (čl. 112 st. 1; the rulebook implements čl. 112 st. 3).

**Case c, read as two cases.** "namijenjena za naučno-istraživački rad, izuzev kliničkih ispitivanja,
te … neophodna za rad većih privrednih sistema" is read as two cases joined by "te" in a list of cases,
not as one case needing both: čl. 15 tač. d treats a request "za uvoz proizvoda u naučno-istraživačke
svrhe" as a kind of request of its own, with documents of a research body only. The witness uses the
research case because it is a fact (the declared purpose, čl. 15 tač. c and d), while cases a and b
("hitno potreban", "neophodnih") and the second limb of c ("neophodna") are the Agency's assessments.
They are kept as the case the Agency's consent names (`Case`), which the witness does not use, so no
assessment is assumed. Čl. 13 st. 7 (Class I devices by the director's approval) is a further
permission, not modelled: it only widens the rulebook's permission.

## Priority

The law (rank law) and the rulebook (rank bylaw) are of one legal order and different ranks. Neither
article says it yields ('ako zakonom nije drugačije određeno' or the like is in neither), so neither
specialis nor posterior reaches across the ranks and only superior decides it (the law prevails): the
conflict is genuine and the rulebook is unlawful where it allows the import (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0579CrossCheck

open BihLaw

/-- Who asks the Agency for consent (čl. 13 st. 3 of the rulebook). -/
inductive Applicant where
  /-- a) a legal person entered in the Agency's register of wholesalers of medical devices -/
  | registeredWholesaler
  /-- b) a natural person importing on a health institution's proposal for individual treatment -/
  | naturalPersonForTreatment
  /-- c) a health institution in BiH for the necessary needs of its work -/
  | healthInstitution
  /-- anyone else -/
  | other
  deriving DecidableEq, Repr

/-- The case of čl. 14 st. 1 of the rulebook the Agency's consent rests on. -/
inductive Case where
  /-- a) urgently needed, necessary for the work of a hospital, clinic, clinical centre or institute
  (the Agency's assessment) -/
  | urgentForHospital
  /-- b) urgently needed, necessary for individual treatment, on a health institution's proposal
  (the Agency's assessment) -/
  | urgentForTreatment
  /-- c), first limb: intended for scientific research work, other than clinical trials (a fact:
  the declared purpose, čl. 15 tač. c and d) -/
  | research
  /-- c), second limb: necessary for the work of larger economic systems in the state (the
  Agency's assessment) -/
  | largeEconomicSystems
  /-- no case of čl. 14 st. 1 -/
  | none
  deriving DecidableEq, Repr

/-- A proposed import into BiH. -/
structure Situation where
  /-- the date of the import, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device (law čl. 96 st. 1, čl. 2 tač. iii) -/
  medicalDevice : Bool
  /-- entered in the register of medical devices the Agency keeps (law čl. 108 st. 2, čl. 112 st. 1;
  rulebook čl. 13 st. 1 and 2) -/
  registered : Bool
  /-- of humanitarian origin / from humanitarian aid (law čl. 87 st. 2; rulebook čl. 14 st. 2) -/
  humanitarian : Bool
  /-- for a clinical investigation (rulebook čl. 14 st. 1 tač. c, st. 2) -/
  clinicalInvestigation : Bool
  /-- the importer who asked for consent (rulebook čl. 13 st. 3) -/
  applicant : Applicant
  /-- the case of čl. 14 st. 1 -/
  case : Case
  /-- the Agency has given its consent to the import (rulebook čl. 13 st. 2) -/
  agencyConsent : Bool

/-- What is done: the device is imported or not. -/
structure Conduct where
  imports : Bool

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

/-- Law čl. 108 st. 2, with čl. 107 and čl. 108 st. 1: "Zabranjen je … promet medicinskih sredstava
koja nisu upisana u registar medicinskih sredstava koji vodi Agencija", where promet includes "uvoz"
(čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i
izvoz"; čl. 108 st. 1: "… kao i izvoz i uvoz"). Conditions: a medical device (čl. 96), not entered in
the Agency's register, on or after the law's entry into force (čl. 142: the eighth day after
publication on 21. 7. 2008, i.e. 29. 7. 2008). Compliant: no import.

Exception: čl. 87 st. 2, "Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno se
primjenjuju na uvoz medicinskih sredstava humanitarnog porijekla", read as broadly as it can be (the
humanitarian route of čl. 85 st. 1 and čl. 31 st. 2 tač. f displacing the register requirement). -/
def lawProhibition : Norm Situation Conduct :=
  { source := zakon "čl. 108 st. 2 (with čl. 107, čl. 108 st. 1)"
    enacted := 20080729
    scope := fun s => 20080729 ≤ s.date ∧ s.medicalDevice = true ∧ s.registered = false
    exceptions := [{ source := zakon "čl. 87 st. 2", holds := fun s => s.humanitarian = true }]
    deontic := .duty fun _ c => c.imports = false }

/-- The applicants čl. 13 st. 3 names. -/
def eligibleApplicant : Applicant → Prop
  | .registeredWholesaler => True
  | .naturalPersonForTreatment => True
  | .healthInstitution => True
  | .other => False

/-- The cases čl. 14 st. 1 names. -/
def listedCase : Case → Prop
  | .none => False
  | _ => True

/-- Rulebook čl. 13 st. 2 with čl. 14 st. 1 and čl. 13 st. 3: "Medicinska sredstva koja nisu upisana u
Registar medicinskih sredstava mogu se uvoziti samo uz saglasnost Agencije"; "Agencija izdaje
saglasnost za uvoz medicinskih sredstava koja nisu upisana u Registar medicinskih sredstava, u
sljedećim slučajevima: …"; "Podnositelji zahtjeva … mogu biti: a) pravne osobe koje su upisana u
Registar veletrgovaca …; b) …; c) …". Conditions: a medical device, not entered in the register, the
Agency's consent given, on the request of an applicant of čl. 13 st. 3, in a case of čl. 14 st. 1, not
humanitarian aid and not for a clinical investigation (čl. 14 st. 2 gives those to the entity
ministries; čl. 14 st. 1 tač. c "izuzev kliničkih ispitivanja"), on or after the rulebook's entry into
force (čl. 18: the eighth day after publication on 11. 9. 2012, i.e. 19. 9. 2012). Allowed: the
import. -/
def rulebookPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 13 st. 2, čl. 14 st. 1 (with čl. 13 st. 3)"
    enacted := 20120919
    scope := fun s => 20120919 ≤ s.date ∧ s.medicalDevice = true ∧ s.registered = false ∧
      s.agencyConsent = true ∧ eligibleApplicant s.applicant ∧ listedCase s.case ∧
      s.humanitarian = false ∧ s.clinicalInvestigation = false
    deontic := .permission fun _ c => c.imports = true }

/-- The witness: on 1. 3. 2013 a legal person entered in the Agency's register of wholesalers imports a
medical device not entered in the register of medical devices, intended for scientific research work
(not a clinical investigation, not humanitarian aid), with the Agency's consent. The rulebook allows the
import (čl. 13 st. 2, the research case of čl. 14 st. 1 tač. c, applicant of čl. 13 st. 3 tač. a); the
law forbids it (čl. 108 st. 2 with čl. 107 and čl. 108 st. 1), and its only exception, humanitarian
origin (čl. 87 st. 2), does not hold. -/
def witness : Situation :=
  { date := 20130301, medicalDevice := true, registered := false, humanitarian := false,
    clinicalInvestigation := false, applicant := .registeredWholesaler, case := .research,
    agencyConsent := true }

/-- The rulebook allows, and the law forbids, the import in the witness situation. -/
theorem collide : Collide rulebookPermission lawProhibition witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, rfl, trivial, trivial, rfl, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl⟩
  · intro e he
    simp [lawProhibition] at he
    subst he
    simp [witness]
  · simp [lawProhibition]

/-- A bylaw against its law, neither yielding: no reconciling rule decides it. The law prevails
(superior), and the rulebook is unlawful where it allows the import. -/
theorem conflict : GenuineConflict rulebookPermission lawProhibition :=
  ⟨witness, collide,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Added after the comparison with the first module (MH-677): its witness class, an import on the
Agency's consent in the case of čl. 14 st. 1 tač. a (urgently needed for a clinical centre's work), by a
registered wholesaler, collides here too. That case does not depend on how tač. c is read; the urgency
is the Agency's assessment, made when it consents. -/
def witnessUrgent : Situation := { witness with date := 20261219, case := .urgentForHospital }

theorem collide_urgent : Collide rulebookPermission lawProhibition witnessUrgent := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, rfl, trivial, trivial, rfl, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl⟩
  · intro e he
    simp [lawProhibition] at he
    subst he
    simp [witnessUrgent, witness]
  · simp [lawProhibition]

/-- The law's exception is not what the conflict rests on: for a humanitarian device the law's
prohibition does not apply (and the rulebook leaves it to the entity ministries). -/
theorem humanitarian_not_forbidden (s : Situation) (h : s.humanitarian = true) :
    ¬ lawProhibition.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih0579CrossCheck
