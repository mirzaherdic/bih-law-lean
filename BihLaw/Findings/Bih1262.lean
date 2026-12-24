import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1262: employment decisions on a civil servant in the Police Administration of the ŽZH Ministry of Internal Affairs: the police commissioner (ŽZH Zakon o unutarnjim poslovima čl. 18 st. 3, čl. 23 tač. 4–5) vs the head of the civil service body (ŽZH Zakon o državnim službenicima čl. 21 st. 1, 34 st. 1, 59 st. 1)

Rejected candidate, proved here (MH-968).

ŽZH Zakon o unutarnjim poslovima (ZUP):
* čl. 23: 'Komesar policije obavlja slijedeće poslove: … 4) donosi rješenja o zasnivanju i prestanku radnog odnosa sukladno ovom Zakonu
  i nakon konzultacija s ministrom; 5) raspoređuje i razrješava službenike Uprave policije …'. čl. 18 st. 3: the minister issues these
  decisions 'osim za one djelatnike koji odgovaraju komesaru policije'. čl. 21 st. 1: 'Upravom policije rukovodi komesar policije.'
* čl. 1: 'Uprave policije u sastavu Ministarstva, kao policijskog tijela Županije'.

ŽZH Zakon o državnim službenicima (ZDS):
* čl. 21 st. 1: 'O pravima i dužnostima državnih službenika iz radnog odnosa … odlučuje rukovoditelj tijela državne službe, osim kada je
  ovim Zakonom i podzakonskim propisima utvrđeno da odlučuje drugo tijelo (Agencija i Odbor za prizive)'. čl. 34 st. 1 and čl. 59 st. 1
  have the same head appoint and dismiss.
* čl. 1 st. 1: 'tijelima državne uprave u Županiji … (u daljem tekstu: tijelo državne službe)'.

The question the issue asks first: who is 'rukovoditelj tijela državne službe' for the Police Administration? ZDS calls the bodies of
state administration 'tijelo državne službe' and does not list them. The canton's Zakon o organizaciji tijela uprave (ZOTU; 9/06, 6/20) does:
* čl. 36: 'Županijska tijela uprave su: županijska ministarstva i županijske uprave. Županijske uprave mogu se osnivati kao samostalne
  županijske uprave i kao županijske uprave u sastavu županijskog ministarstva.'
* čl. 52 st. 2: the minister 'odlučuje, sukladno zakonu, o pravima, obvezama i odgovornostima državnih službenika i namještenika iz
  radnog odnosa'. čl. 56 st. 3: the head of an independent administration has the rights of čl. 52. St. 4: 'Ravnatelj uprave … koje se
  nalaze u sastavu županijskog ministarstva, ovlasti u upravljanju upravom … utvrđene u odredbama st. 1. do 3. ovoga članka, ostvaruje
  samostalno, osim u pitanjima koja su utvrđena u odredbama članka 43.' čl. 43 (the minister's bylaws and supervision) does not name
  decisions on employment.
* čl. 60 st. 2 leaves the appointment of the head of an administration within a ministry to a special law: here ZUP on the commissioner.
So the Police Administration is itself a body of state administration, its head decides on its civil servants, and that head is the
commissioner. Both laws name the same person (`compatible`).

ZDS čl. 6 st. 1 a) lists the head of an administration within a ministry among the senior civil servants. That does not speak against it:
the same list has the head of an independent administration, who is beyond doubt the head of a body. ZUP čl. 30 st. 3, which sends civil
servants' status to ZDS, is then no choice between the two laws and is not needed.

Modelling choices.
* Situation: an employment decision on a civil servant of the Ministry who is not a police officer, by where the post is. Conduct: who
  signs the decision. The Agency's opinion (ZDS) and the consultation with the minister (ZUP) add up and are left out.
* On the reading that only the Ministry is a body the laws would conflict (`genuine_if_ministry_only`): the ZUP the special and earlier
  law, ZDS the general and later one.
-/

namespace BihLaw.Findings.Bih1262

open BihLaw

/-- Where the civil servant's post is. -/
inductive Unit where
  /-- A basic organisational unit of the Ministry outside the Police Administration. -/
  | ministryUnit
  /-- 'Uprava policije u sastavu Ministarstva' -/
  | policeAdministration
  deriving DecidableEq, Repr

/-- Who issues the decision. -/
inductive Signer where
  | minister
  | commissioner
  deriving DecidableEq, Repr

/-- The bodies of state administration concerned (ZOTU čl. 36). -/
inductive Body where
  | ministry
  | policeAdministration
  deriving DecidableEq, Repr

/-- The body in which the civil servant serves: an administration within a ministry is a body of its own (ZOTU čl. 36, 56 st. 4). -/
def bodyOf : Unit → Body
  | .ministryUnit => .ministry
  | .policeAdministration => .policeAdministration

/-- Who manages the body (ZUP čl. 18 st. 1: the minister; čl. 21 st. 1: the commissioner). -/
def headOf : Body → Signer
  | .ministry => .minister
  | .policeAdministration => .commissioner

def interiorSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21", article }

/-- ZUP čl. 23 tač. 4–5 (quoted above).

Conditions encoded: a post in the Police Administration; the wide reading of 'službenici Uprave policije', civil servants included.
Compliant: the commissioner issues the decision. -/
def commissionerDecides : Norm Unit Signer :=
  { source := interiorSource "čl. 23 tač. 4–5"
    enacted := 20040108
    scope := fun u => u = .policeAdministration
    deontic := .duty fun _ x => x = .commissioner }

/-- ZUP čl. 18 st. 3, fourth indent (quoted above).

Conditions encoded: staff of the Ministry, except those who answer to the commissioner. Compliant: the minister issues the decision. -/
def ministerDecides : Norm Unit Signer :=
  { source := interiorSource "čl. 18 st. 3"
    enacted := 20040108
    scope := fun _ => True
    exceptions := [{ source := interiorSource "čl. 18 st. 3", holds := fun u => u = .policeAdministration }]
    deontic := .duty fun _ x => x = .minister }

/-- ZDS čl. 21 st. 1, 34 st. 1, 59 st. 1 (quoted above), with ZOTU čl. 36, 52 st. 2, 56 st. 3–4.

Conditions encoded: a civil servant in a body of the canton (the situation type); no case ZDS gives to the Agency or the appeals board.
Compliant: the head of the body in which the civil servant serves issues the decision. -/
def headDecides : Norm Unit Signer :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13",
        article := "čl. 21 st. 1, čl. 34 st. 1, čl. 59 st. 1" }
    enacted := 20081118
    scope := fun _ => True
    deontic := .duty fun u x => x = headOf (bodyOf u) }

/-- In the Police Administration one signature, the commissioner's, honours both laws. The rejection of BIH-1262, proved. -/
theorem compatible (u : Unit) : ¬ Collide commissionerDecides headDecides u := by
  intro ⟨h, _, hc⟩
  have hu : u = .policeAdministration := h.1
  subst hu
  exact hc .commissioner ⟨rfl, rfl⟩

/-- In the rest of the Ministry the minister's signature honours both. -/
theorem compatible_minister (u : Unit) : ¬ Collide ministerDecides headDecides u := by
  intro ⟨h, _, hc⟩
  cases u with
  | ministryUnit => exact hc .minister ⟨rfl, rfl⟩
  | policeAdministration => exact h.2 _ (List.Mem.head _) rfl

theorem no_genuine : ¬ GenuineConflict commissionerDecides headDecides :=
  fun ⟨u, h, _⟩ => compatible u h

/-- ZDS on the candidate's reading: only the Ministry is a body, and the minister its head for the Police Administration too. -/
def headDecidesMinistryOnly : Norm Unit Signer :=
  { headDecides with deontic := .duty fun _ x => x = headOf .ministry }

/-- On that reading the laws would conflict: specialis points to the ZUP, posterior to ZDS. The rejection rests on ZOTU čl. 36 and 56. -/
theorem genuine_if_ministry_only : GenuineConflict commissionerDecides headDecidesMinistryOnly :=
  ⟨.policeAdministration,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl True.intro,
      fun _ ⟨h, h'⟩ => Signer.noConfusion (h.symm.trans h')⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => True.intro, .ministryUnit, True.intro, fun h => Unit.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1262
