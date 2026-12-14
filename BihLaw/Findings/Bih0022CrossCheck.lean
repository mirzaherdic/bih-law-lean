import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0022, cross-check (MH-267)

Second formalization, written without reading `BihLaw.Findings.Bih0022` or the finding's
explanation (docs/method.md, "Cross-check").

* Ustav Republike Srpske (Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst … 117/05),
  čl. 11: "Život čovjeka je neprikosnoven. / Smrtna kazna može se izuzetno propisati i izreći samo za
  najteže oblike teških krivičnih djela." (st. 2 is the second paragraph; the source numbers none).
* Ustav Bosne i Hercegovine, čl. II st. 2: "Prava i slobode predviđeni u Evropskoj konvenciji za
  zaštitu ljudskih prava i osnovnih sloboda i u njenim protokolima se direktno primjenjuju u Bosni i
  Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima."; st. 3 tač. a lists "Pravo na
  život" among the rights of st. 2; st. 6: all courts and authorities "primjenjuju ljudska prava i
  osnovne slobode na koje je ukazano u stavu 2."; čl. III st. 3 tač. b: the entities comply fully with
  the Constitution, which supersedes ("stavljaju van snage") entity constitutional provisions
  inconsistent with it.
* Protokol 13 (Službeni glasnik BiH – Međunarodni ugovori 8/03), čl. 1: "Smrtna kazna se ukida. Niko
  neće biti osuđen na ovakvu kaznu niti pogubljen."; čl. 2: no derogation under čl. 15 of the
  Convention (so also not in time of war).

The two collide: for the gravest forms of grave crimes the RS Constitution allows the death penalty
to be prescribed and imposed; the Protocol, applicable in BiH with priority by čl. II st. 2, forbids
sentencing anyone to death (`collide`). Without more, no reconciling rule decides it
(`genuine_without_art49`): the norms are of different legal orders, and *lex superior* (čl. III st. 3
tač. b, čl. II st. 2) decides it but does not reconcile.

**But the RS Constitution itself settles it.** RS čl. 49 st. 3: "U slučaju različitosti u odredbama o
pravima i slobodama između Ustava Republike Srpske i Ustava Bosne i Hercegovine, primjenjuju se one
odredbe koje su za pojedinca povoljnije." čl. 11 st. 2 is a provision on rights (chapter II "Ljudska
prava i slobode", a limit of the right to life of st. 1); čl. II st. 2 of the BiH Constitution is one
too (chapter II "Ljudska prava i osnovne slobode"), and it makes the Protocol's ban part of the
right to life it guarantees. The ban is the more favourable to the person tried. So the RS norm gives
way to the BiH one by its own constitution's clause: an `express` basis that reconciles, with no rule
pointing the other way (`settled`), and the collision is not a genuine conflict anywhere
(`not_genuine`). The BiH provision is also the one applied (`prevails`).

Not verified in an official text: the date Protocol 13 entered into force for BiH (the corpus has the
ratification of 28 May 2003 and the Protocol's čl. 7 st. 2 rule, not the deposit date).
-/

namespace BihLaw.Findings.Bih0022CrossCheck

open BihLaw

/-- A criminal offence within the jurisdiction of Republika Srpska (and so of BiH, čl. II st. 2:
"u Bosni i Hercegovini"), for which the penalty is prescribed by RS law and imposed by an RS court.
`wartime`: committed in time of war or of imminent threat of war (Protocol 13 čl. 2 and the preamble:
no exception then). -/
structure Offence where
  wartime : Bool
  deriving Repr, DecidableEq

/-- What the RS legal order does about the death penalty for the offence: whether its law prescribes
it and whether a court imposes it. -/
structure Penalty where
  prescribes : Bool
  imposes : Bool
  deriving Repr, DecidableEq

def rsSrc : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article := "čl. 11 st. 2" }

def bihSrc : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09; Protokol 13: Službeni glasnik BiH – Međunarodni ugovori 8/03",
    article := "čl. II st. 2 (Protokol 13 čl. 1)" }

/-- "najteže oblike teških krivičnih djela": which forms of which crimes are the gravest is for the RS
legislature (by prescribing) and the court (by imposing) to decide. -/
def gravest : OpenTerm Offence :=
  { term := "najteže oblike teških krivičnih djela", source := rsSrc,
    decidedBy := "the National Assembly of RS when prescribing the penalty, and the court imposing it",
    why := "the Constitution names no crime and gives no criteria for 'najteži oblici'" }

/-- RS čl. 11 st. 2 as written, read alone: "Smrtna kazna može se izuzetno propisati i izreći samo za
najteže oblike teških krivičnih djela." Condition: the offence is one of the gravest forms of a grave
crime. "izuzetno" and "samo" are part of the permission's own limits, encoded by that condition. -/
def rsPermitBare : Norm Offence Penalty :=
  { source := rsSrc, scope := fun o => gravest.Holds o,
    deontic := .permission fun _ p => p.prescribes = true ∧ p.imposes = true }

/-- RS čl. 11 st. 2 read with RS čl. 49 st. 3: "U slučaju različitosti u odredbama o pravima i
slobodama između Ustava Republike Srpske i Ustava Bosne i Hercegovine, primjenjuju se one odredbe koje
su za pojedinca povoljnije." The RS provision gives way to a provision of the BiH Constitution on
rights. The clause's other condition, that the BiH provision is the more favourable to the individual,
holds for the only BiH provision this model compares it with (a ban on the death penalty against a
permission of it), so it is not encoded in `yields`. -/
def rsPermit : Norm Offence Penalty :=
  { rsPermitBare with
    yields := fun s => s.jurisdiction = .state ∧ s.rank = .constitution }

/-- BiH Constitution čl. II st. 2 with Protocol 13 čl. 1: "Smrtna kazna se ukida. Niko neće biti
osuđen na ovakvu kaznu niti pogubljen." It applies to every offence in BiH, in peace and war (čl. 2:
no derogation). čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima." (`outranks`). -/
def bihBan : Norm Offence Penalty :=
  { source := bihSrc, scope := fun _ => True,
    outranks := fun _ => True,
    deontic := .duty fun _ p => p.prescribes = false ∧ p.imposes = false }

/-- An offence of the gravest kind (as the RS legislature and court would determine), committed in
peacetime. -/
def witness : Offence := { wartime := false }

/-- Where the offence is of the gravest kind, RS čl. 11 st. 2 allows prescribing and imposing the
death penalty, and the BiH Constitution with Protocol 13 forbids it. -/
theorem collide (h : gravest.Holds witness) : Collide rsPermit bihBan witness :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, true⟩, ⟨rfl, rfl⟩, fun hc => by cases hc.1⟩

/-- Read alone, without RS čl. 49 st. 3, the collision is genuine: different legal orders, neither
yielding; only *lex superior* decides it. -/
theorem genuine_without_art49 (h : gravest.Holds witness) : GenuineConflict rsPermitBare bihBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
      ⟨true, true⟩, ⟨rfl, rfl⟩, fun hc => by cases hc.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With RS čl. 49 st. 3 the BiH provision prevails by an express clause of the RS Constitution, and no
rule makes the RS provision prevail. -/
theorem settled : Settled bihBan rsPermit := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.rs = .state)
  | posterior => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.rs = .state)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨hj, _⟩ | ⟨hj, _, _⟩ | h
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.rs = .state)
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.rs = .state)
    · exact h
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

/-- So the collision is not a genuine conflict in any situation. -/
theorem not_genuine : ¬ GenuineConflict rsPermit bihBan :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled) hg

/-- And the BiH provision is the one applied where they collide. -/
theorem prevails (h : gravest.Holds witness) : Prevails bihBan rsPermit witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h,
    ⟨.express, Or.inl ⟨rfl, rfl⟩⟩, settled.2⟩

end BihLaw.Findings.Bih0022CrossCheck
