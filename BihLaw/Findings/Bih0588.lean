import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.StatePravilnikOProizvodnjiIPrometuNaVelikoMedicinskihSredsta

/-!
# BIH-0588: import of unregistered Class I medical devices by any legal or natural person on the approval of the Agency's director: allowed by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (čl. 13 st. 7), forbidden by the state Zakon o lijekovima i medicinskim sredstvima (čl. 108 st. 2, with čl. 107)

Formalized in MH-678. Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found,
`meta.json`) and the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12,
ispravka 64/13; the Ispravka, applied in `corpus/`, touches only čl. 3 and 7), adopted by the Minister of Civil
Affairs under čl. 61 st. 2 of the Zakon o upravi and law čl. 106 st. 5 and čl. 112 st. 3 (the documentation and
procedure for notifying production and wholesale), neither about import; in force and applied from 19. 9. 2012
(čl. 18; the generated `validity`).

Law čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i izvoz."
čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i prodaju medicinskih
sredstava, kao i izvoz i uvoz." St. 2: "Zabranjen je … promet medicinskih sredstava koja nisu upisana u registar
medicinskih sredstava koji vodi Agencija." čl. 87 st. 2: "Odredbe vezane za uvoz lijekova humanitarnog porijekla
analogno se primjenjuju na uvoz medicinskih sredstava humanitarnog porijekla."

Rulebook čl. 13 st. 2: "Medicinska sredstva koja nisu upisana u Registar medicinskih sredstava mogu se uvoziti samo
uz saglasnost Agencije." St. 3 (the applicants): "a) pravne osobe koje su upisana u Registar veletrgovaca
medicinskim sredstvima kojeg vodi Agencija; b) fizičke osobe, ako uvoze medicinska sredstva na prijedlog zdravstvene
ustanove, za potrebe pojedinačnog liječenja; c) zdravstvene ustanove u BiH za neophodne potrebe obavljanja neometanog
rada." St. 7: "Uvoz medicinskih sredstava koja nisu upisana u Registar medicinskih sredstava, a koja spadaju u Klasu
I (sa niskim stepenom rizika), mogu uvoziti i druge pravne i fizičke osobe, po odobrenju direktora Agencije, neovisno
od uvjeta propisanih u stavu (3) ovog člana i člana 15. stav (1) tačka c), ukoliko Agencija stručno procijeni da je
navedeni uvoz opravdan." čl. 14 st. 1: the Agency consents "a) ako je hitno potreban uvoz medicinskih sredstava
neophodnih za rad bolnice, klinike, kliničkog centra ili instituta; b) ako je hitno potreban uvoz medicinskih sredstava
neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove; c) ako su namijenjena za naučno-istraživački
rad, izuzev kliničkih ispitivanja, te ako su neophodna za rad većih privrednih sistema u državi." St. 2: "Uvoz
medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja odobravaju nadležna entitetska
ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta."

Modelling choices.
* Situation: an import into BiH of a medical device, on a date; whether it is entered in the Agency's register;
  whether it is of Class I; whether the importer is one of the applicants of st. 3; the case of čl. 14 st. 1; the
  director's approval; whether it is humanitarian aid or meant for a clinical trial. The Agency's assessment that
  the import is justified is an open term (`justified`). Conduct: whether the import is carried out.
* St. 7 is read narrowly, to stay on the safe side: it frees the import from st. 3 and čl. 15 tač. c only, as it
  says, so the cases of čl. 14 st. 1 are kept as a condition (read otherwise it only widens the permission), and
  humanitarian and trial imports, which čl. 14 st. 2 leaves to the entity ministries, are kept out. Its words "i
  druge pravne i fizičke osobe" name importers outside st. 3; the permission is written for any importer, the
  witness is one outside st. 3, so it is no case of BIH-0579's permission (čl. 13 st. 2 with st. 3 and čl. 14 st. 1).
* Law: humanitarian import is the law's exception (čl. 87 st. 2); import for a clinical trial is also written as an
  exception, to stay on the safe side (law čl. 98 tač. c, čl. 117 st. 1), as BIH-0579 does.
* The import is trade on the law's words (čl. 107: every import); the witness is besides a legal person importing for
  sale, which is wholesale (čl. 108 st. 1) on any reading.
* The rulebook's permission is dated by its `validity` (from 19. 9. 2012); the law's prohibition, in force since
  2008, is left undated.
* State bylaw against the state law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0588

open BihLaw

/-- The dates of the rulebook 71/12 (generated from its `meta.json` `validity`). -/
abbrev rulebookValidity (S : Type) : Validity S :=
  BihLaw.Validity.Generated.StatePravilnikOProizvodnjiIPrometuNaVelikoMedicinskihSredsta.act S

/-- The case of 71/12 čl. 14 st. 1 the import falls in. -/
inductive Case where
  /-- tač. a: urgently needed for the work of a hospital, clinic, clinical centre or institute -/
  | urgentInstitution
  /-- tač. b: urgently needed for individual treatment, on a health institution's proposal -/
  | urgentIndividual
  /-- tač. c, first condition: meant for scientific research, not a clinical trial -/
  | research
  /-- none of them -/
  | other
  deriving DecidableEq, Repr

/-- An import of a medical device into BiH. -/
structure Import where
  /-- The day of the import. -/
  date : Date
  /-- The goods are a medical device (law čl. 96). -/
  medicalDevice : Bool
  /-- The device is entered in the register of medical devices the Agency keeps (law čl. 108 st. 2; 71/12 čl. 13). -/
  registered : Bool
  /-- The device is of Class I, low risk (71/12 čl. 13 st. 7; law čl. 99). -/
  classI : Bool
  /-- The importer is one of the applicants of 71/12 čl. 13 st. 3 (a registered wholesaler, a natural person on a health
  institution's proposal for individual treatment, a health institution for its work). -/
  applicantOfSt3 : Bool
  case : Case
  /-- The devices are needed for the work of larger economic systems (čl. 14 st. 1 tač. c, second condition). -/
  largeEconomicSystems : Bool
  /-- The Agency's director has approved the import ("po odobrenju direktora Agencije", čl. 13 st. 7). -/
  directorApproval : Bool
  /-- The device comes from humanitarian aid (law čl. 87 st. 2; 71/12 čl. 14 st. 2). -/
  humanitarian : Bool
  /-- The device is meant for a clinical trial (law čl. 98 tač. c, čl. 117; 71/12 čl. 14 st. 2). -/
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

/-- 71/12 čl. 13 st. 7: "ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan". -/
def justified : OpenTerm Import :=
  { term := "ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan"
    source := rulebookSrc "čl. 13 st. 7"
    decidedBy := "the Agency for Medicinal Products and Medical Devices of BiH, in its expert assessment before the director approves the import"
    why := "whether an import is justified is an expert judgement the rulebook gives no criteria for" }

/-- Law čl. 87 st. 2 (quoted in the module header). -/
def humanitarianImport : Exception Import :=
  { source := lawSrc "čl. 87 st. 2", holds := fun i => i.humanitarian = true }

/-- Devices meant for a clinical trial (law čl. 98 tač. c, čl. 117 st. 1). Taken as an exception to stay on the safe
side; the law does not write one. -/
def trialImport : Exception Import :=
  { source := lawSrc "čl. 98 tač. c, čl. 117 st. 1", holds := fun i => i.clinicalTrial = true }

/-- Law čl. 108 st. 2: "Zabranjen je … promet medicinskih sredstava koja nisu upisana u registar medicinskih sredstava
koji vodi Agencija", with čl. 107 ("uključujući uvoz i izvoz") and čl. 108 st. 1.

Conditions encoded: a medical device not entered in the Agency's register (every import is trade, čl. 107).
Exceptions: humanitarian import (čl. 87 st. 2); import for a clinical trial (safe side). Compliant: the import is not
carried out. -/
def noTradeUnregistered : Norm Import Conduct :=
  { source := lawSrc "čl. 108 st. 2 (with čl. 107, čl. 108 st. 1)"
    scope := fun i => i.medicalDevice = true ∧ i.registered = false
    exceptions := [humanitarianImport, trialImport]
    deontic := .duty fun _ c => c.imported = false }

/-- 71/12 čl. 13 st. 7 (quoted in the module header).

Conditions encoded: a medical device not entered in the register, of Class I; any legal or natural person as importer
(st. 7 "i druge pravne i fizičke osobe", "neovisno od uvjeta propisanih u stavu (3)"); one of the cases of čl. 14 st. 1
(tač. c with both its conditions; read narrowly, safe side); not humanitarian aid and not for a clinical trial
(čl. 14 st. 2); the director's approval; the Agency's assessment that the import is justified (open term). Allowed:
the import. -/
def importClassIOnApproval : Norm Import Conduct :=
  { source := rulebookSrc "čl. 13 st. 7 (with čl. 14)"
    scope := fun i => i.medicalDevice = true ∧ i.registered = false ∧ i.classI = true ∧
      (i.case = .urgentInstitution ∨ i.case = .urgentIndividual ∨
        (i.case = .research ∧ i.largeEconomicSystems = true)) ∧
      i.clinicalTrial = false ∧ i.humanitarian = false ∧ i.directorApproval = true ∧ justified.Holds i
    deontic := .permission fun _ c => c.imported = true }

/-- When the rulebook governs (its čl. 18: in force and applied from 19. 9. 2012, not repealed), placed by the day of
the import. -/
def rulebookTime : Temporal Import :=
  { validity := rulebookValidity Import, source := rulebookSrc "čl. 18", time := fun i => i.date }

/-- The permission, governing only from 19. 9. 2012. -/
def importClassIOnApprovalDated : Norm Import Conduct := importClassIOnApproval.dated rulebookTime

/-- The rulebook's first day of application, as generated: 19. 9. 2012. -/
theorem rulebook_appliesFrom : (rulebookValidity Import).appliesFrom.date? = some ⟨2012, 9, 19⟩ := rfl

/-- Witness: on 19 December 2026 a trading company that is not entered in the Agency's register of wholesalers (no
applicant of st. 3) imports non-sterile Class I bandages, not entered in the register of medical devices, that a
hospital urgently needs for its work (čl. 14 st. 1 tač. a), on the approval of the Agency's director; not humanitarian
aid, not for a clinical trial. -/
def witness : Import :=
  { date := ⟨2026, 12, 19⟩, medicalDevice := true, registered := false, classI := true, applicantOfSt3 := false,
    case := .urgentInstitution, largeEconomicSystems := false, directorApproval := true, humanitarian := false,
    clinicalTrial := false }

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

theorem rulebook_governs : rulebookTime.Governs witness :=
  rulebook_governs_of witness (by decide)

/-- The rulebook's permission governs the witness if the Agency assesses the import as justified. -/
theorem rulebook_applies (hdet : Determined [justified] witness) : importClassIOnApprovalDated.applies witness :=
  Norm.dated_applies.2
    ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, .inl rfl, rfl, rfl, rfl, hdet _ (List.mem_singleton.2 rfl)⟩, rulebook_governs⟩

theorem collide (hdet : Determined [justified] witness) :
    Collide importClassIOnApprovalDated noTradeUnregistered witness :=
  ⟨rulebook_applies hdet, law_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in December 2026 a company outside the applicants of 71/12 čl. 13 st. 3 imports, on the
director's approval, unregistered Class I bandages a hospital urgently needs. If the Agency assesses the import as
justified (the open term, taken as a hypothesis), the rulebook, in force since 19. 9. 2012, allows the import
(čl. 13 st. 7); the law forbids trade in devices not entered in the Agency's register and counts import as trade
(čl. 107, čl. 108 st. 1 and 2), with no exception for this case. The rulebook allows what its law forbids. A state
bylaw against the state law, neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict (hdet : Determined [justified] witness) :
    GenuineConflict importClassIOnApprovalDated noTradeUnregistered :=
  ⟨witness, collide hdet, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness lies outside BIH-0579's permission: its importer is none of the applicants of st. 3. -/
theorem witness_outside_st3 : witness.applicantOfSt3 = false := rfl

/-- Control: a device of a higher class: st. 7 does not reach it, so nothing collides. -/
theorem no_collision_not_classI (i : Import) (h : i.classI = false) :
    ¬ Collide importClassIOnApprovalDated noTradeUnregistered i := by
  intro ⟨ha, _, _⟩
  have hs := (Norm.dated_applies.1 ha).1.1
  have hc : i.classI = true := hs.2.2.1
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: without the director's approval st. 7 does not govern. -/
theorem no_collision_without_approval (i : Import) (h : i.directorApproval = false) :
    ¬ Collide importClassIOnApprovalDated noTradeUnregistered i := by
  intro ⟨ha, _, _⟩
  have hs := (Norm.dated_applies.1 ha).1.1
  have hc : i.directorApproval = true := hs.2.2.2.2.2.2.1
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: before 19. 9. 2012 the rulebook did not govern. -/
theorem no_collision_before_rulebook (i : Import) (h : i.date < ⟨2012, 9, 19⟩) :
    ¬ Collide importClassIOnApprovalDated noTradeUnregistered i := by
  intro ⟨ha, _, _⟩
  have hr : (⟨2012, 9, 19⟩ : Date) ≤ i.date := (Norm.dated_applies.1 ha).2.1
  exact absurd h (Nat.not_lt.2 hr)

/-- Control: humanitarian aid is the law's own exception (čl. 87 st. 2); nothing collides. -/
theorem no_collision_humanitarian (i : Import) (h : i.humanitarian = true) :
    ¬ Collide importClassIOnApprovalDated noTradeUnregistered i :=
  not_collide_of_defeated_right ⟨humanitarianImport, by simp [noTradeUnregistered], h⟩

end BihLaw.Findings.Bih0588
