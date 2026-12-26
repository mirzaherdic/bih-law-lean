import BihLaw.Findings.Bih2662

/-!
# BIH-2664: a police officer of Županija Posavska found guilty of a bribery offence must be given the disciplinary penalty of dismissal (Zakon o policijskim službenicima Županije Posavske čl. 119 st. 10) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. b)

Formalized in MH-1935, with the shared model of BIH-2662 (`BihLaw/Findings/Bih2662.lean`: the federal norm, the common questions, the priority question, the readings not taken).

**The cantonal law.** Zakon o policijskim službenicima Županije Posavske, Narodne novine Županije Posavske 17/25 (20. 12. 2025), in force 28. 12. 2025 (čl. 140).
* čl. 119 st. 10: 'Obvezna stegovna kazna prestanak radnog odnosa izriče se ako je policijskom službeniku pravomoćnom sudskom presudom utvrđena krivnja za slijedeća kaznena djela:
  a) primanje dara i drugih oblika koristi; b) davanja dara i drugih oblika koristi; c) primanje nagrade ili drugog oblika koristi za trgovinu utjecajem; d) davanje nagrade ili
  drugog oblika.'
* st. 11: the same penalty 'i ako je policijski službenik … osuđen za bilo koje kazneno djelo na kaznu zatvora od tri mjeseca ili težu kaznu'.
* st. 8: the same penalty for the serious breaches of čl. 114 st. 1 tač. m to e1 'ako je povreda učinjena s namjerom ili zbog krajnje nepažnje, a nisu utvrđene olakšavajuće okolnosti'.
  Tač. e1: 'počinjenje kaznenog djela, bilo za vrijeme ili izvan službe'.
* čl. 112 st. 2: 'Kaznena odgovornost za kazneno djelo ne isključuje stegovnu odgovornost policijskog službenika ukoliko je činjenje kaznenog djela također i povreda službene dužnosti.'

**Is this disciplinary penalty a legal consequence of the conviction? Yes, on the reading taken.**
* Its only ground is the judgment. St. 10 asks for no breach of duty, no intent, and leaves no room for mitigating circumstances. St. 8 with čl. 114 st. 1 tač. e1 already covers the breach
  of duty that lies in the offence and does weigh these; st. 10 adds something only because it ties the penalty to the judgment itself.
* KZ čl. 118 st. 1 tač. b names the measure by content ('prestanak zaposlenja'), whatever the law that lays it down calls it.
* Against it: the penalty is imposed by a disciplinary board and stands in the chapter on breaches of duty, so one may say that it answers the breach, with the judgment as its proof, and
  čl. 112 st. 2 keeps the two responsibilities apart. On that reading nothing collides (`no_conflict_if_not_consequence` in `Bih2662`). The question is one of interpretation.
* Found in the cross-check MH-2306: the penalty also presupposes that the board declares the officer responsible for a breach of čl. 114 st. 1 (čl. 116 st. 2, 118, 120 st. 1), which
  this module does not state. That strengthens the reading against, so the finding stays a candidate.
* The ordinary way (čl. 114 st. 1 tač. e1 with čl. 119 st. 8) is `onOtherGround`: KZ does not forbid it, and the disciplinary board may use it for the same offence.

Modelling choices.
* 'utvrđena krivnja': every judgment that finds the officer guilty, whatever the sanction, a remitted punishment included (KZ čl. 381 st. 3).
* `procedureOpen`: the disciplinary proceedings are begun and not time-barred (čl. 118, 123, 124).
-/

namespace BihLaw.Findings.Bih2664

open BihLaw Bih1792 Bih2662

/-- The offences of st. 10. -/
def offences : List Offence := [.receivingBribe, .givingBribe, .receivingForInfluence, .givingForInfluence]

/-- Posavina čl. 119 st. 10 (quoted above). Conditions: police officer in service; guilt for a listed offence established by a final judgment, whatever the sanction; proceedings open.
Compliant: the employment is ended because of the judgment. -/
def cantonal : Norm Holder Measure :=
  loss
    { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
      gazette := "Narodne novine Županije Posavske 17/25", article := "čl. 119 st. 10" }
    20251228 [.policeOfficer] (fun _ => True) (fun h => h.offence ∈ offences ∧ h.procedureOpen = true)

/-- The witness in words: an officer, an adult, is fined for giving an official a gift to do what the official must do anyway (KZ čl. 381 st. 2: 'novčanom kaznom ili kaznom zatvora do tri
godine'). Čl. 119 st. 10 orders the disciplinary board to end the employment because of the judgment; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨justConvicted .policeOfficer .givingBribe .fine,
    genuineAt "Posavski" rfl _ ⟨by decide, rfl, trivial, ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- The same officer with a suspended sentence (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflict federal cantonal :=
  ⟨justConvicted .policeOfficer .givingBribe .suspended,
    genuineAt "Posavski" rfl _ ⟨by decide, rfl, trivial, ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

end BihLaw.Findings.Bih2664
