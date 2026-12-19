import BihLaw.Defeasible

/-!
# BIH-0588, cross-check (MH-681)

Second, blind formalization of BIH-0588: the import of a Class I medical device not entered in the
Agency's register, by any legal or natural person on the approval of the Agency's director, is allowed by
the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12,
ispravka 64/13), čl. 13 st. 7, and forbidden by the state Zakon o lijekovima i medicinskim sredstvima
(Službeni glasnik BiH 58/08), čl. 108 st. 2 with čl. 107 and čl. 108 st. 1. Written from the claim and the
articles in `corpus/` only, before opening the first module or the finding's explanation.

## The law (58/08; no amendment found, not consolidated)

* čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i izvoz."
* čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i
  prodaju medicinskih sredstava, kao i izvoz i uvoz."
* čl. 108 st. 2: "Zabranjen je promet medicinskih sredstava koja nisu usklađena s propisanim općim i
  posebnim zahtjevima …, odnosno promet medicinskih sredstava koja nisu upisana u registar medicinskih
  sredstava koji vodi Agencija."
* čl. 112 st. 1: "Agencija vodi … registar medicinskih sredstava koja su u prometu u BiH."; st. 3 lets the
  Minister of Civil Affairs prescribe "Sadržaj dokumentacije i postupak prijave djelatnosti proizvodnje i
  prometa medicinskih sredstava na veliko i postupak njihove verifikacije" (the rulebook is adopted under
  it and čl. 106 st. 5). Neither gives a power to let unregistered devices be traded.
* čl. 99 st. 1 tač. a: "Klasu I - medicinska sredstva s niskim stepenom rizika".

Import is trade (čl. 107 for trade in general, čl. 108 st. 1 for wholesale trade), so the import of a
medical device not entered in the Agency's register is forbidden, to anyone and whatever its class. The
law's chapter on medical devices (čl. 96–123) writes no exception for unregistered devices; the only
provision reaching them is čl. 87 st. 2 ("Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno
se primjenjuju na uvoz medicinskih sredstava humanitarnog porijekla"), written here as an `Exception` read
as broadly as it can be (humanitarian devices may come in without registration), so that the conflict does
not rest on it: the witness is not humanitarian.

## The rulebook (71/12, ispravka 64/13)

* čl. 13 st. 7: "Uvoz medicinskih sredstava koja nisu upisana u Registar medicinskih sredstava, a koja
  spadaju u Klasu I (sa niskim stepenom rizika), mogu uvoziti i druge pravne i fizičke osobe, po odobrenju
  direktora Agencije, neovisno od uvjeta propisanih u stavu (3) ovog člana i člana 15. stav (1) tačka c),
  ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan."
* čl. 13 st. 3 names the applicants for the consent of st. 2 (registered wholesalers, natural persons on a
  health institution's proposal for individual treatment, health institutions); st. 7 frees its importers
  from those conditions ("i druge pravne i fizičke osobe", "neovisno od uvjeta propisanih u stavu (3)").
* čl. 14 st. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja
  odobravaju nadležna entitetska ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta." Read as
  taking those imports out of the Agency's routes, st. 7 included, so the permission's scope excludes them
  (the narrower reading; the witness is neither).
* The rulebook's own čl. 6 st. 2 and čl. 12 tač. a repeat the law's prohibition; within the rulebook st. 7
  is the special rule. The claim is the law against st. 7.

**Conditions of st. 7, as encoded.** A medical device; not entered in the Registar medicinskih sredstava
(the law's register, čl. 112 st. 1); of Class I; the director's approval given ("po odobrenju direktora
Agencije"); the Agency's expert assessment that the import is justified made ("ukoliko Agencija stručno
procijeni da je navedeni uvoz opravdan"); not humanitarian aid and not for a clinical investigation
(čl. 14 st. 2); on or after the rulebook's entry into force (čl. 18: the eighth day after publication on
11. 9. 2012, i.e. 19. 9. 2012). The importer may be any legal or natural person. The assessment is the
Agency's expert judgement, for which the rulebook gives no criteria: an `OpenTerm` (`justified`), and the
conflict theorem takes `Determined [justified] witness` as a hypothesis. (The blind version, commit
d405d4bf, wrote it as a `Bool` field the witness set to `true`, reasoning that the assessment is the Agency's
own act; after the comparison with the first module it was changed to an open term, as `formalizing.md`
requires for a condition only a body can decide. Nothing else changed.) The reference to
"člana 15. stav (1) tačka c)" (čl. 15 has no paragraphs: its tač. c, the end user's statement of
justification) only lifts a condition; nothing turns on it.

## Priority

The law (rank law) and the rulebook (rank bylaw) are of one legal order and different ranks. Neither
article says it yields, so neither specialis nor posterior reaches across ranks and only superior decides
it (the law prevails): the conflict is genuine and the rulebook is unlawful where it allows the import
(`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0588CrossCheck

open BihLaw

/-- Who imports. -/
inductive Importer where
  /-- a legal person entered in the Agency's register of wholesalers (čl. 13 st. 3 tač. a) -/
  | registeredWholesaler
  /-- a health institution in BiH (čl. 13 st. 3 tač. c) -/
  | healthInstitution
  /-- any other legal person -/
  | otherLegalPerson
  /-- a natural person -/
  | naturalPerson
  deriving DecidableEq, Repr

/-- A proposed import into BiH. -/
structure Situation where
  /-- the date of the import, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device (law čl. 96 st. 1) -/
  medicalDevice : Bool
  /-- entered in the register of medical devices the Agency keeps (law čl. 108 st. 2, čl. 112 st. 1;
  rulebook čl. 13) -/
  registered : Bool
  /-- of Class I, low risk (law čl. 99 st. 1 tač. a; rulebook čl. 13 st. 7) -/
  classI : Bool
  /-- of humanitarian origin / from humanitarian aid (law čl. 87 st. 2; rulebook čl. 14 st. 2) -/
  humanitarian : Bool
  /-- for a clinical investigation (rulebook čl. 14 st. 2) -/
  clinicalInvestigation : Bool
  /-- who imports -/
  importer : Importer
  /-- the director of the Agency has approved the import (rulebook čl. 13 st. 7) -/
  directorApproval : Bool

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

/-- Rulebook čl. 13 st. 7: "ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan". -/
def justified : OpenTerm Situation :=
  { term := "ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan"
    source := pravilnik "čl. 13 st. 7"
    decidedBy := "the Agency for Medicinal Products and Medical Devices of BiH, before its director approves the import"
    why := "whether an import is justified is an expert judgement for which the rulebook gives no criteria" }

/-- Law čl. 108 st. 2 with čl. 107 and čl. 108 st. 1: "Zabranjen je … promet medicinskih sredstava koja
nisu upisana u registar medicinskih sredstava koji vodi Agencija", where promet includes "uvoz".
Conditions: a medical device, not entered in the Agency's register, on or after the law's entry into force
(čl. 142: 29. 7. 2008). No condition on the importer or the class. Compliant: no import.
Exception: čl. 87 st. 2 (humanitarian devices), read as broadly as it can be. -/
def lawProhibition : Norm Situation Conduct :=
  { source := zakon "čl. 108 st. 2 (with čl. 107, čl. 108 st. 1)"
    enacted := 20080729
    scope := fun s => 20080729 ≤ s.date ∧ s.medicalDevice = true ∧ s.registered = false
    exceptions := [{ source := zakon "čl. 87 st. 2", holds := fun s => s.humanitarian = true }]
    deontic := .duty fun _ c => c.imports = false }

/-- Rulebook čl. 13 st. 7: "Uvoz medicinskih sredstava koja nisu upisana u Registar medicinskih
sredstava, a koja spadaju u Klasu I …, mogu uvoziti i druge pravne i fizičke osobe, po odobrenju
direktora Agencije, neovisno od uvjeta propisanih u stavu (3) …, ukoliko Agencija stručno procijeni da je
navedeni uvoz opravdan." Conditions: a medical device, unregistered, Class I, the director's approval,
the Agency's assessment that the import is justified, not humanitarian aid and not for a clinical
investigation (čl. 14 st. 2), on or after 19. 9. 2012 (čl. 18). Any importer. Allowed: the import. -/
def rulebookPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 13 st. 7"
    enacted := 20120919
    scope := fun s => 20120919 ≤ s.date ∧ s.medicalDevice = true ∧ s.registered = false ∧
      s.classI = true ∧ s.directorApproval = true ∧ justified.Holds s ∧
      s.humanitarian = false ∧ s.clinicalInvestigation = false
    deontic := .permission fun _ c => c.imports = true }

/-- The witness: on 1. 3. 2014 a trading company that is neither a registered wholesaler nor a health
institution imports a Class I medical device not entered in the Agency's register (not humanitarian aid,
not for a clinical investigation), after the Agency assessed the import as justified (the open term, taken as
a hypothesis) and its director approved it. Čl. 13 st. 7 of the rulebook allows the import; čl. 108 st. 2 of the law, with čl. 107 and
čl. 108 st. 1, forbids the trade, import included, in any unregistered device, and its only exception
(čl. 87 st. 2, humanitarian origin) does not hold. -/
def witness : Situation :=
  { date := 20140301, medicalDevice := true, registered := false, classI := true,
    humanitarian := false, clinicalInvestigation := false, importer := .otherLegalPerson,
    directorApproval := true }

theorem collide (hdet : Determined [justified] witness) :
    Collide rulebookPermission lawProhibition witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, rfl, rfl, hdet _ (List.mem_singleton.2 rfl), rfl, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl⟩
  · intro e he
    simp [lawProhibition] at he
    subst he
    simp [witness]
  · simp [lawProhibition]

/-- A bylaw against its law, neither yielding: no reconciling rule decides it. The law prevails
(superior), and the rulebook is unlawful where it allows the import. -/
theorem conflict (hdet : Determined [justified] witness) :
    GenuineConflict rulebookPermission lawProhibition :=
  ⟨witness, collide hdet, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The importer does not matter: a natural person importing under st. 7 collides too. -/
theorem collide_naturalPerson
    (hdet : Determined [justified] { witness with importer := .naturalPerson }) :
    Collide rulebookPermission lawProhibition { witness with importer := .naturalPerson } := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, rfl, rfl, hdet _ (List.mem_singleton.2 rfl), rfl, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl⟩
  · intro e he
    simp [lawProhibition] at he
    subst he
    simp [witness]
  · simp [lawProhibition]

/-- Every situation st. 7 governs is one the law's prohibition governs (st. 7 excludes humanitarian
imports, the law's only exception): the permission is unlawful in its whole scope. -/
theorem law_applies_wherever_permission (s : Situation) (h : rulebookPermission.applies s) :
    lawProhibition.applies s := by
  obtain ⟨⟨hd, hm, hr, _, _, _, hh, _⟩, _⟩ := h
  refine ⟨⟨Nat.le_trans (by decide) hd, hm, hr⟩, ?_⟩
  intro e he
  simp [lawProhibition] at he
  subst he
  simp [hh]

end BihLaw.Findings.Bih0588CrossCheck
