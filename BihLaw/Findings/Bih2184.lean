import BihLaw.Findings.Bih1792

/-!
# BIH-2184: an officer fined or given a suspended sentence for an intentional offence, once punished for a graver breach of duty, may not become police commissioner (HNK Zakon o unutrašnjim poslovima čl. 19c st. 3) vs no legal consequence of a conviction, a ban on a function in a body of authority included, can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 2 tač. a)

Formalized in MH-1603, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117–121 and
125, quoted there), the situation type, the three common questions (legal consequence, deletion, reach of the general part), the priority question and the
readings not taken. This module also
holds what BIH-2196 and BIH-2210 share: the candidate for commissioner, the shape of the bar and its general theorems.

**The cantonal law.** Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona, Službene novine HNK 2/98 with its amendments to 12/25 (the Ministry's
unofficial consolidated text to 6/08; 5/22 and 12/25 applied in `corpus/`).
* čl. 19c st. 3: 'Lice kojem je izrečena pravosnažna presuda za krivična djela s umišljanjem ili za zloupotrebu položaja kako je to utvrđeno Krivičnim
  zakonom i Zakonom o krivičnom postupku i protiv koje su ikada izrečene disciplinske kazne za teže povrede službene dužnosti ne može biti imenovana na to
  mjesto.' ('To mjesto': police commissioner, st. 1 and 2.)
* čl. 19c st. 4: the candidate has at least the rank of chief inspector, so is a police officer.
Which amending act wrote čl. 19c is not verified (`corpus/`), so `enacted` is left open; between two legal orders it decides nothing.

**The witness is an officer who was fined.** HNK Zakon o policijskim službenicima čl. 122 st. 1 tač. g ends the service at a final sentence of six months of
prison, and čl. 112 st. 10 makes the dismissal obligatory. So the case of BIH-1792 (more than five years of prison, the ten years over) does not arise here, as in
BIH-1799, and the conflict is with KZ čl. 117 st. 2 alone. It rests on the bar being a legal consequence (KZ čl. 118 st. 2 tač. a: 'zabrana vršenja određenih
poslova ili funkcija u organima vlasti …').
* The offence: light bodily injury, KZ čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'; an offence is intentional unless the law says otherwise
  (KZ čl. 35).
* The disciplinary punishment: for a graver breach a fine from the salary can be imposed (čl. 112 st. 2 tač. a), which leaves the officer in service.

**The two conditions are joined** ('i protiv koje'): the bar needs the conviction and the disciplinary punishment. The punishment alone bars nobody
(`no_bar_without_conviction`), so for an officer who has one the bar follows from the conviction. If 'i' were read as listing two separate bars, the witness would
fall under both and the conflict would stand. That 'ikada' speaks of the disciplinary punishments only, not of the conviction, is taken in favour of no conflict:
the bar ends with the deletion.
-/

namespace BihLaw.Findings.Bih2184

open BihLaw Bih1792

/-! ## Shared: candidates for police commissioner -/

/-- A norm on situations `T` read on richer situations `S`: what `f` forgets plays no part in it. -/
def pullback {S T C : Type} (f : S → T) (n : Norm T C) : Norm S C :=
  { source := n.source
    enacted := n.enacted
    scope := fun s => n.scope (f s)
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun s => e.holds (f s) }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty g => .duty fun s c => g (f s) c
      | .permission g => .permission fun s c => g (f s) c }

/-- A convicted person who is a candidate for police commissioner. -/
structure Candidate where
  person : Case
  /-- The conviction is for an intentional offence or for the abuse of office. -/
  intentionalOrAbuse : Bool
  /-- A disciplinary punishment for a graver breach of official duty was ever imposed. -/
  punishedForGraverBreach : Bool
  deriving Repr

/-- The bar of the three cantonal laws. Conditions: police commissioner; a conviction (`Convicted`, which leaves out the court admonition) for an intentional
offence or the abuse of office; the conviction not deleted (KZ čl. 125 st. 7); a disciplinary punishment ever imposed for a graver breach of duty. Compliant: not
appointing the person. -/
def commissionerBar (src : Source) (inForce : Nat) : Norm Candidate Decision :=
  { source := src
    enacted := inForce
    scope := fun c => c.person.post = .policeHead ∧ Convicted c.person.sanction ∧ ¬ c.person.Deleted ∧
      c.intentionalOrAbuse = true ∧ c.punishedForGraverBreach = true
    deontic := .duty fun _ d => d = .shutOut }

/-- KZ čl. 117 st. 2, read on candidates. -/
def federal : Norm Candidate Decision := pullback Candidate.person noConsequence

/-- Fined for an intentional offence, the fine paid a year ago; once punished for a graver breach of duty. -/
def finedOfficer : Candidate := ⟨afterFine .policeHead, true, true⟩

/-- The fined officer is barred by any such cantonal law, and KZ čl. 117 st. 2 lets no legal consequence follow the fine. -/
theorem commissioner_genuine {src : Source} {inForce : Nat} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflict federal (commissionerBar src inForce) := by
  refine ⟨finedOfficer, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Convicted, finedOfficer, afterFine], afterFine_not_deleted _, rfl, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [federal, pullback, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-- Once the conviction is deleted nobody is barred. -/
theorem no_bar_after_deletion {src : Source} {inForce : Nat} {c : Candidate} (h : c.person.Deleted) :
    ¬ (commissionerBar src inForce).applies c :=
  fun ha => ha.1.2.2.1 h

/-- A conviction for another offence (one of negligence) bars nobody, whatever the disciplinary punishment. -/
theorem no_bar_without_conviction {src : Source} {inForce : Nat} {c : Candidate} (h : c.intentionalOrAbuse = false) :
    ¬ (commissionerBar src inForce).applies c :=
  fun ha => Bool.false_ne_true (h.symm.trans ha.1.2.2.2.1)

/-- Without a disciplinary punishment for a graver breach the conviction bars nobody either. -/
theorem no_bar_without_punishment {src : Source} {inForce : Nat} {c : Candidate} (h : c.punishedForGraverBreach = false) :
    ¬ (commissionerBar src inForce).applies c :=
  fun ha => Bool.false_ne_true (h.symm.trans ha.1.2.2.2.2)

/-! ## Hercegovačko-neretvanski kanton -/

/-- HNK čl. 19c st. 3 (quoted above), with the conditions of `commissionerBar`. -/
def cl19c : Norm Candidate Decision :=
  commissionerBar
    { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
      gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25", article := "čl. 19c, third paragraph" } 0

/-- The witness in words: a chief inspector was fined for light bodily injury and paid the fine a year ago; years before, a part of the salary was taken as the
disciplinary punishment for a graver breach of duty. The officer stayed in service and meets every other condition. The conviction is deleted only after three years,
so čl. 19c st. 3 bars them from the post of commissioner; under KZ čl. 117 st. 2 no legal consequence can follow a fine. -/
theorem conflict : GenuineConflict federal cl19c :=
  commissioner_genuine "Hercegovačko-neretvanski" rfl

end BihLaw.Findings.Bih2184
