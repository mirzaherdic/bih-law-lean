import BihLaw.Defeasible

/-!
# BIH-2017: supervision of authorised organisations' training and risk assessments: by the Ministry (FBiH rulebook 23/21 čl. 22) vs a ministry supervises legal persons only where a law authorises it (35/05 čl. 102), and the law on safety at work does so only for inspections of equipment (79/20 čl. 68)

Formalized in MH-1443. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020 (čl. 93). "ZOOU": Zakon o organizaciji organa
uprave u Federaciji Bosne i Hercegovine, 35/05, published 20. 6. 2005, in force on the eighth day after publication (čl. 156). "Rulebook": Pravilnik o uvjetima
koje moraju ispunjavati ovlaštene organizacije …, 23/21, published 24. 3. 2021, in force the next day (čl. 26).

* ZOOU čl. 102: 'Organi uprave … u okviru svoje nadležnosti imaju prema pravnim licima ovlaštenja i obaveze predviđene zakonom, odnosno propisom gradskog i općinskog
  vijeća, a naročito u pogledu vršenja prava nadzora nad zakonitošću rada tih pravnih lica kada su za to ovlašteni zakonom, odnosno propisom gradskog i općinskog vijeća.'
* ZZNR čl. 68: 'Nadzor nad zakonitošću rada ovlaštene organizacije koja je dobila dozvolu iz člana 64. stav (1) ovog zakona, u dijelu koji se odnosi na obavljanje
  periodičnih pregleda i ispitivanja sredstava za rad i sredstava i opreme lične zaštite, vrši ministarstvo.'
* ZZNR čl. 64 st. 1: four licensed tasks: a) tests of harmful agents and microclimate in premises, b) inspections of means of work and protective equipment and of
  electrical installations, c) training of workers, d) risk assessment.
* Rulebook čl. 22: 'Nadzor nad zakonitošću rada ovlaštenih organizacija …, u dijelu koji se odnosi na obavljanje stručnih poslova iz oblasti zaštite na radu, vrši
  Ministarstvo.' The professional tasks are the four of its čl. 4.

**The readings.**
* *Does čl. 68 exclude the other tasks?* The case does not rest on an a contrario reading of čl. 68 alone. ZOOU čl. 102 asks for an authorisation in a law for exactly
  this power, 'nadzor nad zakonitošću rada' of legal persons, and čl. 68 gives it for one part. A ministry's rulebook is no 'zakon', and the other source čl. 102
  names (city and municipal councils) is not in play.
* *Another law?* ZZNR gives the Ministry no other supervision of these organisations (čl. 64 st. 4 tač. c refers back to čl. 68); inspection is the inspectorates'
  (čl. 74, 75). The supervision of ZOOU čl. 15, 17, 29 and 30 is over legal persons with public powers in the administrative tasks a law has transferred to them
  (čl. 26); ZZNR transfers none by licensing training or risk assessment. An authorisation in some other law is a field of the situation, false in the witness.
* *Tests of harmful agents (tač. a)* are not named in čl. 68 either, but may be thought of as inspections of premises, which are 'sredstva za rad' by definition (čl. 3
  st. 1 tač. e; BIH-2020). They are counted as covered by čl. 68 here, against the finding. Electrical installations (tač. b) likewise.
* *Čl. 74* (the cantonal inspection) is not what collides: two bodies may supervise side by side.
* This is about which powers a law gives a ministry, not about constitutional competence.
-/

namespace BihLaw.Findings.Bih2017

open BihLaw

/-- The licensed tasks (ZZNR čl. 64 st. 1; rulebook čl. 4). -/
inductive Task where
  /-- tač. a -/
  | harmfulAgents
  /-- tač. b -/
  | equipmentInspection
  /-- tač. c -/
  | training
  /-- tač. d -/
  | riskAssessment
  deriving DecidableEq, Repr

/-- The part of the work čl. 68 gives the Ministry, read as widely as it can be. -/
def Task.inArticle68 : Task → Bool
  | .harmfulAgents | .equipmentInspection => true
  | .training | .riskAssessment => false

/-- Work of an organisation whose lawfulness could be supervised. -/
structure Work where
  /-- done by a legal person that holds a licence under ZZNR čl. 64 st. 1 -/
  byLicensedOrganisation : Bool
  task : Task
  /-- some law other than ZZNR authorises the Ministry to supervise it -/
  otherLawAuthorises : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the Ministry supervises the lawfulness of the work -/
  | supervise
  | refrain
  deriving DecidableEq, Repr

/-- ZOOU čl. 102 with ZZNR čl. 68 (quoted above). Condition: work of a licensed organisation, a legal person. Compliant: the Ministry supervises its lawfulness only
where a law authorises it: ZZNR čl. 68, or another law. -/
def onlyByLaw : Norm Work Conduct :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 102" }
    enacted := 20050628
    scope := fun w => w.byLicensedOrganisation = true
    deontic := .duty fun w c => c = .supervise → (w.task.inArticle68 = true ∨ w.otherLawAuthorises = true) }

/-- Rulebook čl. 22 (quoted above). Condition: a professional task, any of the four, of a licensed organisation. Allowed: the Ministry supervises its lawfulness. -/
def rulebookSupervision : Norm Work Conduct :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 22" }
    enacted := 20210325
    scope := fun w => w.byLicensedOrganisation = true
    deontic := .permission fun _ c => c = .supervise }

def witness : Work := { byLicensedOrganisation := true, task := .training, otherLawAuthorises := false }

/-- The witness in words: the Ministry examines whether a licensed company trains its clients' workers lawfully. The rulebook gives it that supervision. No law does: the
law on safety at work authorises it only for inspections of equipment, and without a law a ministry has no such power over a company. -/
theorem conflict : GenuineConflict rulebookSupervision onlyByLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .supervise, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  simpa [witness, Task.inArticle68] using h rfl

/-- Control: for the part čl. 68 gives the Ministry nothing collides. -/
theorem apart_in_article68 (w : Work) (h : w.task.inArticle68 = true) : ¬ Collide rulebookSupervision onlyByLaw w :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

end BihLaw.Findings.Bih2017
