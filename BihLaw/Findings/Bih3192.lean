import BihLaw.Defeasible

/-!
# BIH-3192: immunity of a judge or prosecutor for opinions and decisions in office: may be lifted by the Council (Poslovnik VSTV čl. 116) vs protects from prosecution and liability without exception (Zakon o VSTV čl. 87 st. 1)

Formalized in MH-2197.

* Poslovnik čl. 116 st. 1: 'Zahtjev za ukidanje imuniteta sudije ili tužioca podnosi se Vijeću u pismenoj formi.' St. 2 tač. e: the request gives an 'obrazloženje zašto radnja sudije/tužioca spada u okvir njegovih službenih dužnosti kao i
  zašto podnosilac zahtjeva smatra da imunitet treba biti ukinut'. St. 5: 'Odluku o ukidanju imuniteta ili odbijanju zahtjeva za ukidanje imuniteta Vijeće donosi na sjednici.'
* Zakon o VSTV čl. 87 st. 1: 'Sudija ili tužilac ne može biti krivično gonjen, uhapšen ili zadržan u pritvoru niti može odgovarati u građanskom postupku za mišljenja koja daje ili za odluke koje donese u okviru svojih službenih dužnosti.'

**One conduct.** The rules speak of lifting the immunity, the law of prosecuting the judge and holding the judge liable. They meet in what the decision does: the law keeps the judge protected, and lifting ('ukidanje') ends that protection for the
case named in the request (st. 2 tač. c). That this is the effect is the meaning of the word; the rules do not spell it out. It is not a mere finding that the act was outside the office, since the request must show that it was within it
(st. 2 tač. e). The reading not taken: the decision changes nothing for the court or the prosecutor, who stay bound by čl. 87. Then nothing collides (`apart_if_without_effect`).

**No exception in the law.** Čl. 87 names nobody who may lift the protection, and st. 2 only lets an investigation go on. Čl. 17 lists no such power; its tač. 31 leaves room for powers given by a law, which the rules of procedure are not.

**Scope.** Only acts that are opinions or decisions given in office. For other official acts the law gives no immunity, so čl. 116 has nothing to lift that the law protects (`apart_outside_immunity`).

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16, 35 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision
(`unsettled_of_rank_ne`). Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3192

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- An act of a judge or prosecutor for which someone wants them prosecuted or sued. -/
structure Act where
  /-- a written request to lift the immunity has been made to the Council -/
  requested : Bool
  /-- the act is an opinion given or a decision made -/
  opinionOrDecision : Bool
  /-- 'u okviru svojih službenih dužnosti' -/
  withinDuties : Bool
  deriving DecidableEq, Repr

/-- What the Council decides and where that leaves the judge. -/
structure Outcome where
  /-- the Council lifts the immunity -/
  lifted : Bool
  /-- the judge can be prosecuted or held liable for the act -/
  exposed : Bool
  deriving DecidableEq, Repr

/-- Čl. 116 (quoted above). Conditions: a request; the act falls within the official duties. Allowed: to lift the immunity, which exposes the judge to prosecution or liability for the act. -/
def lifting : Norm Act Outcome :=
  { source := rules "čl. 116 st. 1, 2, 5"
    scope := fun a => a.requested = true ∧ a.withinDuties = true
    deontic := .permission fun _ c => c.lifted = true ∧ c.exposed = true }

/-- Čl. 87 st. 1 (quoted above). Conditions: an opinion or a decision; within the official duties. Compliant: the judge is not exposed to prosecution or liability for it. -/
def immunity : Norm Act Outcome :=
  { source := lawOnCouncil "čl. 87 st. 1"
    scope := fun a => a.opinionOrDecision = true ∧ a.withinDuties = true
    deontic := .duty fun _ c => c.exposed = false }

/-- A party asks the Council to lift the immunity of a judge for a judgment, in order to sue for damages. -/
def judgment : Act := { requested := true, opinionOrDecision := true, withinDuties := true }

theorem lifting_applies : lifting.applies judgment := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
theorem immunity_applies : immunity.applies judgment := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- Witness: `judgment`. The rules of procedure let the Council lift the immunity; the law says that the judge cannot be liable for the judgment. -/
theorem conflict : GenuineConflict lifting immunity :=
  ⟨judgment, ⟨lifting_applies, immunity_applies, ⟨true, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails immunity lifting judgment :=
  (superior_beats_posterior (a := immunity) (b := lifting) rfl (by decide) (fun h => h) (fun h => h) immunity_applies lifting_applies).2

/-- Čl. 116 on the reading not taken: the decision leaves the protection of čl. 87 as it is. -/
def liftingWithoutEffect : Norm Act Outcome :=
  { lifting with deontic := .permission fun _ c => c.lifted = true ∧ c.exposed = false }

/-- Control: on that reading nothing collides. -/
theorem apart_if_without_effect (a : Act) : ¬ Collide liftingWithoutEffect immunity a :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2

/-- Control: for an act that is no opinion or decision, nothing collides. -/
theorem apart_outside_immunity (a : Act) (h : a.opinionOrDecision = false) : ¬ Collide lifting immunity a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih3192
