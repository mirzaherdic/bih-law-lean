import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1487, cross-check (MH-1364)

Second formalization, written without reading `BihLaw.Findings.Bih1487` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1364 and the texts in `corpus/`:

* ZUP: Zakon o unutarnjim poslovima Kantona Središnja Bosna (3/97 … 4/05, amendments applied by the project);
* ZDS: Zakon o državnoj službi u Federaciji Bosne i Hercegovine, which Zakon o preuzimanju … (Službene novine
  Srednjobosanskog kantona 7/11) čl. 1 takes over "kao kantonalni zakon" and čl. 2 applies "u kantonalnim i općinskim
  organima državne službe". So both norms are cantonal laws. The law taken over is the text before 4/12; the
  provisions used here read the same in it (4/12 only renumbered čl. 52 st. 4 as st. 2).

**The texts.**

* ZUP čl. 70 st. 1: an employee is temporarily removed "kada je protiv njega pokrenut kazneni ili disciplinski postupak, ako
  se s obzirom na prirodu krivičnog djela, odnosno teže povrede radne dužnosti, … može osnovano zaključiti da bi bilo štetno po
  interes službe da djelatnik i dalje ostane u Ministarstvu, odnosno na poslovima".
* ZUP čl. 70 st. 2: "Odluku o privremenoj suspenziji u skladu sa stavkom 1. ovoga članka donosi policijski komesar za
  službenike u njegovoj mjerodavnosti, a za druge zaposlenike, ministar ili osoba koju on ovlasti."
* ZUP čl. 19b st. 3 (III.), (IV.): the commissioner "donosi odluke o zapošljavanju i raskidanju ugovora o zapošljavanju u
  skladu sa Zakonom i nakon konzultacija s ministrom", "raspoređuje i premješta zaposlenike … u Upravi policije i donosi
  odluke o raspoređivanju i premještanju"; čl. 17 st. 3 tač. 9: the minister decides on the staff "osim onih djelatnika koji
  su odgovorni policijskom komesaru".
* ZDS čl. 21 st. 1: "O pravima i dužnostima državnih službenika iz radnoga odnosa, … odlučuje rukovodilac organa držane
  službe, osim kada je ovim zakonom i podzakonskim propisima utvrđeno da odlučuje drugi organ (Agencija i Odbor za
  žalbe)." Čl. 59 st. 1: the head "dužan je državnog službenika odmah suspendirati" when criminal proceedings are opened
  for an offence in office and/or in detention; čl. 52 st. 1: the head dismisses; čl. 22a st. 1: "Rješenje o premještaju
  donosi rukovodilac organa državne službe."

**Who.** ZDS čl. 5 st. 6 leaves out "pripadnike policije"; the Zakon o policijskim službenicima (12/06) čl. 137 ended the
ZUP provisions on what it regulates for police officials. Both norms are therefore about staff of the Ministry who are
civil servants and not police officials.

**Priority.** ZUP čl. 55 applies the laws on employment in the cantonal administration to the Ministry's staff "ako zakonom
nije drugačije propisano": a different rule of the ZUP goes first (`overrides`). ZDS čl. 47 applies "ostali zakoni" on
employment to a civil servant "osim ako ovim zakonom nije drugačije utvrđeno": a different rule of the ZDS goes first
(`overrides`), and the ZDS became cantonal law later (2 July 2011). The rules point in opposite directions, so neither
law is settled over the other. ZDS čl. 76 st. 2 only asks for contrary provisions to be harmonised; it repeals none.

**The head of the body.** The civil service body is the Ministry, one of the cantonal ministries; "Ministarstvom upravlja
ministar" (ZUP čl. 17 st. 1; Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine 35/05 čl. 56 st. 1, 2, which gives
the minister the decisions on its civil servants; the SBK law on the cantonal administration 15/12 čl. 22 refers to it). The
Uprava policije is one of the "ustrojstvene jedinice u Ministarstvu" (ZUP čl. 3 st. 1), and the SBK law names no
administration within this Ministry. Were it a body of its own headed by the commissioner, both norms would name
the commissioner (`no_conflict_if_commissioner_heads_body`).

**Delegation.** Čl. 70 st. 3 of 35/05 lets a head authorise "rukovodeće državne službenike, ili druge državne službenike" to
issue individual acts. The commissioner holds a police rank (ZUP čl. 19c st. 4), and members of the police are no civil
servants (ZDS čl. 5 st. 6), so a decision of the commissioner is not one of a person so authorised.
-/

namespace BihLaw.Findings.Bih1487CrossCheck

open BihLaw

def interiorLaw : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def civilServiceLaw : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- The decision to be made on an employee. -/
inductive Matter where
  /-- ZUP čl. 70; ZDS čl. 59 -/
  | suspension
  /-- ZUP čl. 19b st. 3 (IV.); ZDS čl. 22a -/
  | transfer
  /-- ZUP čl. 19b st. 3 (III.); ZDS čl. 52 st. 1 -/
  | dismissal
  /-- ZDS čl. 56 st. 3: the Disciplinary Commission -/
  | disciplinaryMeasure
  /-- ZDS čl. 36 st. 2: the Agency -/
  | redundancyDeclared
  deriving DecidableEq

/-- An employee of the SBK Ministry of Internal Affairs about whom a decision is made. -/
structure Situation where
  /-- ZDS čl. 1 st. 2 -/
  civilServant : Bool
  /-- ZDS čl. 5 st. 6; Zakon o policijskim službenicima čl. 2, 137 -/
  policeOfficial : Bool
  /-- works in the Uprava policije, under the commissioner -/
  underCommissioner : Bool
  matter : Matter
  /-- criminal proceedings are open for an offence committed in office (ZUP čl. 70 st. 1; ZDS čl. 59 st. 1 tač. a) -/
  criminalProceedings : Bool
  /-- disciplinary proceedings are open -/
  disciplinaryProceedings : Bool

/-- Who makes the decision. -/
inductive Conduct where
  | commissioner
  | minister
  /-- a civil servant the minister authorised in writing -/
  | authorisedCivilServant
  /-- the Agency, the appeals board or the Disciplinary Commission -/
  | otherBody
  deriving DecidableEq

/-- ZUP čl. 70 st. 1: the determination a suspension rests on. -/
def harmfulToService : OpenTerm Situation :=
  { term := "može osnovano zaključiti da bi bilo štetno po interes službe"
    source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 70 st. 1" }
    decidedBy := "whoever decides on the suspension; on review the appeals board and the court"
    why := "it weighs the nature of the offence and the circumstances against the interest of the service" }

/-- ZUP čl. 70 st. 2 and 19b st. 3 (III.), (IV.): the commissioner decides on the suspension, transfer and dismissal of the staff of
the Uprava policije. A suspension needs open proceedings and the determination of čl. 70 st. 1. -/
def commissionerDecides : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 70 st. 2, 19b st. 3" }
    enacted := 20021206
    scope := fun s => s.policeOfficial = false ∧ s.underCommissioner = true ∧
      ((s.matter = .suspension ∧ (s.criminalProceedings = true ∨ s.disciplinaryProceedings = true) ∧
          harmfulToService.Holds s) ∨
        s.matter = .transfer ∨ s.matter = .dismissal)
    overrides := fun src => src.act = civilServiceLaw
    deontic := .duty fun _ c => c = .commissioner }

/-- ZDS čl. 21 st. 1 (with 22a st. 1, 52 st. 1, 59 st. 1): the head of the body decides on the rights and duties of its civil
servants. Exception: what the ZDS gives to another body. -/
def headDecides : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := civilServiceLaw
        gazette := "Službene novine Srednjobosanskog kantona 7/11"
        article := "čl. 1 (ZDS čl. 21 st. 1, 52 st. 1, 59 st. 1)" }
    enacted := 20110702
    scope := fun s => s.civilServant = true ∧ s.policeOfficial = false
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := civilServiceLaw
            gazette := "Službene novine Srednjobosanskog kantona 7/11"
            article := "čl. 1 (ZDS čl. 36 st. 2, 56 st. 3)" }
         holds := fun s => s.matter = .disciplinaryMeasure ∨ s.matter = .redundancyDeclared }]
    overrides := fun src => src.act = interiorLaw
    deontic := .duty fun _ c => c = .minister ∨ c = .authorisedCivilServant }

/-- ZUP čl. 55 points to the interior law; the later date and ZDS čl. 47 point to the civil service law. -/
theorem unsettled : ¬ Settled commissionerDecides headDecides ∧ ¬ Settled headDecides commissionerDecides :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
   fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- They collide wherever both govern. -/
theorem genuine {s : Situation} (ha : commissionerDecides.scope s) (hb : headDecides.scope s)
    (hm : s.matter ≠ .disciplinaryMeasure ∧ s.matter ≠ .redundancyDeclared) :
    GenuineConflictAt commissionerDecides headDecides s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ha, ⟨hb, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [headDecides, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => h.elim hm.1 hm.2
  · intro c ⟨h1, h2⟩
    have h1 : c = .commissioner := h1
    subst h1
    rcases h2 with h | h <;> cases h

/-- A civil servant in the Uprava policije, no police official, against whom criminal proceedings for an offence in office are
opened, and whose suspension is to be decided. -/
def witness : Situation :=
  { civilServant := true, policeOfficial := false, underCommissioner := true, matter := .suspension
    criminalProceedings := true, disciplinaryProceedings := false }

/-- If staying at work is judged harmful to the service, the ZUP has the commissioner suspend, the ZDS the minister. -/
theorem conflict (h : Determined [harmfulToService] witness) : GenuineConflict commissionerDecides headDecides :=
  ⟨witness, genuine ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl rfl, h _ (List.mem_cons_self ..)⟩⟩ ⟨rfl, rfl⟩
    ⟨by decide, by decide⟩⟩

/-- The same clash over a transfer to another post, which rests on no open term. -/
theorem conflict_transfer : GenuineConflict commissionerDecides headDecides :=
  ⟨{ witness with matter := .transfer }, genuine ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩ ⟨rfl, rfl⟩
    ⟨by decide, by decide⟩⟩

/-- The reading not taken: the Uprava policije as a body whose head is the commissioner. -/
def headDecidesIfCommissioner : Norm Situation Conduct :=
  { headDecides with
    deontic := .duty fun s c => if s.underCommissioner = true then c = .commissioner else c = .minister }

theorem no_conflict_if_commissioner_heads_body : ¬ GenuineConflict commissionerDecides headDecidesIfCommissioner := by
  intro ⟨s, ⟨ha, _, hc⟩, _⟩
  refine hc .commissioner ⟨rfl, ?_⟩
  simp [ha.1.2.1]

end BihLaw.Findings.Bih1487CrossCheck
