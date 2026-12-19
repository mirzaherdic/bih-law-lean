import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0579, cross-check (MH-652)

Second formalization, written without reading `BihLaw.Findings.Bih0579` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-652 and the text in
`corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/` (Službeni glasnik BiH 58/08, no amendment found, see its
`meta.json`) and `corpus/state/pravilnik-o-medicinskim-sredstvima/` (Službeni glasnik BiH 4/10 with 21/22 applied by
the project; 21/22 changes čl. 5, 8 and 69 only).

**The texts.**

* Zakon čl. 96 st. 1 (and čl. 2 tač. iii): "U smislu ovog Zakona, medicinska sredstva su: instrumenti, aparati,
  materijal i drugi proizvodi koji se primjenjuju na ljudima …".
* Zakon čl. 107: "Promet medicinskih sredstava obuhvata promet na malo i na veliko, uključujući uvoz i izvoz."
* Zakon čl. 108 st. 1: "Promet medicinskih sredstava na veliko obuhvata nabavku, skladištenje, transport i prodaju
  medicinskih sredstava, kao i izvoz i uvoz."
* Zakon čl. 108 st. 2: "Zabranjen je promet medicinskih sredstava koja nisu usklađena s propisanim općim i posebnim
  zahtjevima …, odnosno promet medicinskih sredstava koja nisu upisana u registar medicinskih sredstava koji vodi
  Agencija." No 'osim', 'izuzetno' or 'ako zakonom nije drugačije određeno' in the article.
* Zakon čl. 87 st. 2: "Odredbe vezane za uvoz lijekova humanitarnog porijekla analogno se primjenjuju na uvoz
  medicinskih sredstava humanitarnog porijekla." (čl. 85 st. 1: humanitarian medicines are imported "samo uz
  prethodnu saglasnost nadležnih ministarstava entiteta"; st. 2: they "ne mogu biti predmet prometa"). Read as an
  exception: humanitarian imports follow their own regime.
* Pravilnik čl. 81 st. 1: registered devices "mogu se uvoziti bez posebne suglasnosti Agencije"; st. 2: "Uvoz
  medicinskih sredstva koja nisu upisana u Registar vrši se na temelju suglasnosti Agencije za uvoz."; st. 3: the
  applicants "mogu biti: a) pravna lica koja su upisana u Registar veletrgovac medicinskim sredstvima kojeg vodi
  Agencija; b) zdravstvene ustanove; c) fizičke osobe, ako uvoze medicinska sredstva na prijedlog zdravstvene
  ustanove, za potrebe pojedinačnog liječenja."
* Pravilnik čl. 82 st. 1: "Agencija izdaje suglasnost za uvoz medicinskih sredstava koja nisu upisana u registar u
  sljedećim slučajevima: a) ako je hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice, klinike,
  kliničkog centra ili instituta; b) ako je hitno potreban uvoz medicinskih sredstava neophodnih za pojedinačno
  liječenje, na prijedlog zdravstvene ustanove; c) ako su namjenjena za naučno istraživački rad, izuzev kliničkih
  ispitivanja."; st. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja odobravaju
  nadležna entitetska ministarstva zdravlja …" (an exception: those imports are not the Agency's to consent to).
* Pravilnik čl. 3 st. 1 defines medical devices as the law does; st. 7: "Odredbe ovoga Pravilnika ne odnose se na:
  a) … medicinska sredstva koja sadrže krvne pripravke; b) transplant, tkiva ili stanice …; c) osobnu zaštitnu
  opremu …". čl. 2 st. 2: terms the Pravilnik does not define take the law's meaning.
* The Pravilnik's legal basis (4/10 preamble, `meta.json`): Zakon čl. 99 st. 7, 100 st. 4, 106 st. 5, 112 st. 3 and
  113 st. 4: classification, requirements, documentation, the register procedure, labelling. None of them lets the
  Minister allow trade in unregistered devices.

**The norms.** The Pravilnik permits an eligible applicant to import an unregistered device on the Agency's consent
in the cases of čl. 82 st. 1. The law forbids trade, import included (čl. 107, 108 st. 1), in devices not entered in
the register.

**The witness.** A registered wholesaler (čl. 81 st. 3 tač. a) imports a medical device that is not in the register,
needed urgently for a hospital's work (čl. 82 st. 1 tač. a), not humanitarian aid and not for a clinical
investigation, not one of the products čl. 3 st. 7 excludes, with the Agency's consent. The Pravilnik allows the
import; čl. 108 st. 2 forbids it (import by a wholesaler is wholesale trade, čl. 108 st. 1).

**Priority.** A bylaw against its law of the same legal order: specialis and posterior do not reach across ranks and
neither norm yields (`unsettled_of_rank_ne`). The law prevails (superior), and the Pravilnik is unlawful where it
collides.
-/

namespace BihLaw.Findings.Bih0579CrossCheck

open BihLaw

/-- The case of Pravilnik čl. 82 st. 1 the import falls in. -/
inductive Purpose where
  /-- tač. a: urgently needed for the work of a hospital, clinic, clinical centre or institute -/
  | urgentInstitution
  /-- tač. b: urgently needed for individual treatment, on a health institution's proposal -/
  | urgentIndividualOnProposal
  /-- tač. c: scientific research (clinical investigations excluded, below) -/
  | research
  /-- any other purpose -/
  | other
  deriving Repr, DecidableEq

/-- Who imports (Pravilnik čl. 81 st. 3). -/
inductive Applicant where
  /-- a legal person in the Agency's register of wholesalers -/
  | registeredWholesaler
  /-- a health institution -/
  | healthInstitution
  /-- a natural person importing on a health institution's proposal for individual treatment -/
  | naturalPersonOnProposal
  /-- anyone else -/
  | other
  deriving Repr, DecidableEq

/-- An import of a product into BiH. -/
structure Situation where
  /-- the product is a medical device (Zakon čl. 96 st. 1, čl. 2 tač. iii; Pravilnik čl. 3 st. 1) -/
  device : Bool
  /-- the product is one Pravilnik čl. 3 st. 7 excludes (blood preparations, transplants and tissues, protective
  equipment) -/
  excludedByPravilnik : Bool
  /-- the device is entered in the register of medical devices kept by the Agency (Zakon čl. 112 st. 1) -/
  registered : Bool
  /-- it is humanitarian aid (Zakon čl. 87 st. 2; Pravilnik čl. 82 st. 2) -/
  humanitarian : Bool
  /-- it is imported for a clinical investigation (Pravilnik čl. 82 st. 1 tač. c, st. 2) -/
  clinicalInvestigation : Bool
  purpose : Purpose
  applicant : Applicant
  /-- the Agency has given its consent to the import (Pravilnik čl. 81 st. 2) -/
  consent : Bool
  deriving Repr, DecidableEq

/-- What the importer does. -/
structure Conduct where
  imports : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Pravilnik čl. 82 st. 1: one of its three cases. -/
def Purpose.listed : Purpose → Bool
  | .urgentInstitution | .urgentIndividualOnProposal | .research => true
  | .other => false

/-- Pravilnik čl. 81 st. 3: one of its three applicants. -/
def Applicant.eligible : Applicant → Bool
  | .other => false
  | _ => true

/-- Pravilnik čl. 81 st. 2 with čl. 82 st. 1 and čl. 81 st. 3. Conditions: a medical device in the Pravilnik's scope
(čl. 3 st. 1, st. 7), "koja nisu upisana u Registar", imported "na temelju suglasnosti Agencije za uvoz", by an
applicant of čl. 81 st. 3, in a case of čl. 82 st. 1 (tač. c "izuzev kliničkih ispitivanja"). Exception: čl. 82 st. 2,
imports of humanitarian aid and for clinical investigations, approved by the entity ministries instead. Permitted:
the import. -/
def pravilnikImport : Norm Situation Conduct :=
  { source := pravilnik "čl. 81 st. 2, čl. 82 st. 1"
    enacted := 20100127
    scope := fun s => s.device = true ∧ s.excludedByPravilnik = false ∧ s.registered = false ∧
      s.purpose.listed = true ∧ (s.purpose = .research → s.clinicalInvestigation = false) ∧
      s.applicant.eligible = true ∧ s.consent = true
    exceptions := [{ source := pravilnik "čl. 82 st. 2",
                     holds := fun s => s.humanitarian = true ∨ s.clinicalInvestigation = true }]
    deontic := .permission fun _ c => c.imports = true }

/-- Zakon čl. 108 st. 2, read with čl. 107 and čl. 108 st. 1 (trade "uključujući uvoz"). Conditions: a medical device
"koja nisu upisana u registar medicinskih sredstava koji vodi Agencija". Exception: čl. 87 st. 2, the import of
humanitarian devices follows the rules on humanitarian medicines (čl. 85-88). Compliant: no trade, so no import. -/
def zakonBan : Norm Situation Conduct :=
  { source := zakon "čl. 108 st. 2"
    enacted := 20080729
    scope := fun s => s.device = true ∧ s.registered = false
    exceptions := [{ source := zakon "čl. 87 st. 2", holds := fun s => s.humanitarian = true }]
    deontic := .duty fun _ c => c.imports = false }

/-- The witness: a registered wholesaler imports an unregistered device urgently needed for a hospital, with the
Agency's consent; not humanitarian, not for a clinical investigation. -/
def witness : Situation :=
  { device := true, excludedByPravilnik := false, registered := false, humanitarian := false,
    clinicalInvestigation := false, purpose := .urgentInstitution, applicant := .registeredWholesaler,
    consent := true }

theorem collide : Collide pravilnikImport zakonBan witness := by
  refine ⟨⟨by unfold pravilnikImport; decide, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨true⟩, rfl, by decide⟩⟩
  · intro e he
    simp [pravilnikImport] at he
    subst he
    decide
  · intro e he
    simp [zakonBan] at he
    subst he
    decide

/-- In the witness the Pravilnik permits the import (čl. 81 st. 2, čl. 82 st. 1 tač. a) that the law forbids
(čl. 108 st. 2 with čl. 108 st. 1); a bylaw against its law, neither yielding: a genuine conflict. -/
theorem conflict : GenuineConflict pravilnikImport zakonBan :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Every case of čl. 82 st. 1 collides, not only tač. a: the research case (no clinical investigation) too. -/
theorem collide_research : Collide pravilnikImport zakonBan { witness with purpose := .research } := by
  refine ⟨⟨by unfold pravilnikImport; decide, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨true⟩, rfl, by decide⟩⟩
  · intro e he
    simp [pravilnikImport] at he
    subst he
    decide
  · intro e he
    simp [zakonBan] at he
    subst he
    decide

end BihLaw.Findings.Bih0579CrossCheck
