import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3633: grievous bodily injury of a child by an ill-treating carer: three months to five years (čl. 216 st. 3) vs one to ten years (čl. 169 st. 3), six months to five (st. 1)

Krivični zakon Brčko distrikta Bosne i Hercegovine (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2648.

The law: '… roditelj, usvojilac, staralac ili drugo lice koje zlostavi dijete …' (čl. 216 st. 2; st. 1: 'grubo zanemaruje svoje dužnosti zbrinjavanja ili odgoja djeteta').
'Ako je krivičnim djelom iz stavova 1 i 2 ovoga člana dijete teško tjelesno ozlijeđen, ili mu je teško narušeno zdravlje, ili se … odao prosjačenju …, učinilac će se kazniti kaznom
zatvora od tri mjeseca do pet godina.' (čl. 216 st. 3). 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši, kaznit će se kaznom zatvora od šest mjeseci do pet godina.'
(čl. 169 st. 1). 'Ko drugog tjelesno povrijedi ili mu zdravlje naruši tako teško da je zbog toga doveden u opasnost život povrijeđenog ili je uništen ili trajno i u znatnoj mjeri
oslabljen koji važan dio njegovog tijela …, kaznit će se kaznom zatvora od jedne do deset godina.' (st. 3).

Modelling choices.
* The result turns on one question the text leaves open: which injuries does 'ako je krivičnim djelom … teško tjelesno ozlijeđen' (čl. 216 st. 3) reach?
  (a) Intended and not intended alike: then the conditions cross and the conflict is genuine (`conflict`). The words name no form of guilt.
  (b) Only intended ones (čl. 35 st. 2: negligence only where the act expressly says so): then čl. 216 st. 3 is narrower than čl. 169 and prevails (`settled_if_intent_required`).
  (c) Only injuries not intended: then nothing collides (`no_collision_if_unintended_only`). For it: čl. 282 st. 2 and 283 st. 2 use the same formula and add 's namjerom' where they mean
  an intended injury; čl. 172 st. 3 and 173 st. 2 use it plainly for injuries the offender did not want; and the floor of three months is below the six of čl. 169 st. 1 for anyone.
  No clause decides, so the finding stays a candidate, as its FBiH twin BIH-2227 did after its cross-check.
* Unlike FBiH čl. 172 st. 4, čl. 169 has no form for a child, so it also covers adults and is never the narrower rule here.
* The other results of čl. 216 st. 3 (begging, prostitution, delinquency) are different facts, left out of the situation; compared with them the conditions would cross on reading (b) too.
* 'Drugo lice' is read as a person with care of the child, as in BIH-3637; the reading as anyone changes nothing (čl. 169 keeps its adults).
* The witness is a guardian who does not live with the child: where the offender is a family member, čl. 218 st. 4 has a third range (BIH-3629, BIH-3632).
* Left out of the situation: death, hatred, the partner and an act in a provoked rage (čl. 169 st. 2, 4, 5, 7, 8).
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling.
* One offence described twice, or two (čl. 54 st. 1)? The act has no test. Read as one (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, act, victim and harm.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3633

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The bodily injury (or harm to health) that came of the act. -/
inductive Injury where
  | noneOrLight
  /-- 'teško tjelesno povrijedi ili mu zdravlje teško naruši' (čl. 169 st. 1). -/
  | grievous
  /-- Danger to life, an important part of the body or organ destroyed or lastingly weakened, lasting harm (čl. 169 st. 3). -/
  | graver
  deriving DecidableEq, Repr

/-- Grievous in either degree. -/
def Injury.serious (i : Injury) : Prop := i = .grievous ∨ i = .graver

/-- An act against one person. -/
structure Case where
  /-- The victim is under 18 (čl. 2 st. 13). -/
  child : Bool
  /-- The offender is a parent, adoptive parent, guardian or another person with care of the victim (čl. 216 st. 1, 2). -/
  hasCare : Bool
  /-- 'zlostavi dijete' (čl. 216 st. 2). -/
  illTreats : Bool
  /-- 'grubo zanemaruje svoje dužnosti zbrinjavanja ili odgoja djeteta' (čl. 216 st. 1). -/
  neglects : Bool
  injury : Injury
  /-- The offender intended the injury (čl. 37). -/
  injuryIntended : Bool

/-- čl. 169 st. 3, quoted above. Conditions encoded: an injury of the graver kind, intended (čl. 35; negligence has its own range in st. 6). The court may impose one to ten years. -/
def graverInjury : Norm Case Months :=
  { source := kzSource "čl. 169 st. 3"
    scope := fun s => s.injury = .graver ∧ s.injuryIntended = true
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 120 }

/-- čl. 169 st. 1, quoted above. Conditions encoded: a grievous injury (the graver kind has its own range in st. 3), intended. The court must stay within six months to five years. -/
def grievousInjury : Norm Case Months :=
  { source := kzSource "čl. 169 st. 1"
    scope := fun s => s.injury = .grievous ∧ s.injuryIntended = true
    deontic := .duty fun _ m => 6 ≤ m ∧ m ≤ 60 }

/-- The conditions of čl. 216 st. 3 with st. 1 and 2, on reading (a): the offence against a child by a person with care of it, by which the child was grievously injured. -/
def illTreatedAndInjured (s : Case) : Prop :=
  s.child = true ∧ s.hasCare = true ∧ (s.illTreats = true ∨ s.neglects = true) ∧ s.injury.serious

/-- čl. 216 st. 3, quoted above. The court must stay within three months to five years. -/
def illTreatment : Norm Case Months :=
  { source := kzSource "čl. 216 st. 2, st. 3"
    scope := illTreatedAndInjured
    deontic := .duty fun _ m => 3 ≤ m ∧ m ≤ 60 }

/-- čl. 216 st. 3 as what the court may impose. -/
def illTreatmentMay : Norm Case Months := { illTreatment with deontic := .permission fun _ m => 3 ≤ m ∧ m ≤ 60 }

/-- Witness: a guardian who torments a boy breaks his arm on purpose, so that it stays weak. -/
def witness : Case :=
  { child := true, hasCare := true, illTreats := true, neglects := false, injury := .graver, injuryIntended := true }

/-- The arm heals: čl. 169 st. 1. -/
def healed : Case := { witness with injury := .grievous }

/-- The guardian shakes the boy, who falls and is injured for good, which was not intended: čl. 216 st. 3 only. -/
def unintended : Case := { witness with injuryIntended := false }

/-- An adult is stabbed by a stranger: čl. 169 st. 3 only. -/
def stranger : Case := { witness with child := false, hasCare := false, illTreats := false }

/-- The witness in words: a guardian torments a boy in their care and breaks his arm on purpose, so that it stays weak for good. Čl. 169 st. 3 lets the court impose seven years; as
ill-treatment of a child by which it was grievously injured, čl. 216 st. 3 forbids more than five. On reading (a) the conditions cross: čl. 216 st. 3 also covers an injury not intended,
čl. 169 st. 3 also adults and strangers. -/
theorem conflict : GenuineConflict graverInjury illTreatment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inr rfl⟩,
      84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := stranger) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := unintended) ⟨rfl, rfl, Or.inl rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With čl. 169 st. 1 only the floors differ: four months are allowed by čl. 216 st. 3 and, without mitigation, forbidden by čl. 169 st. 1. -/
theorem conflict_lower : GenuineConflict illTreatmentMay grievousInjury :=
  ⟨healed,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      4, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unintended) ⟨rfl, rfl, Or.inl rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { stranger with injury := .grievous }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings of čl. 216 st. 3 -/

/-- Reading (b), for the graver kind of injury: the injury must be intended. -/
def illTreatmentIntended : Norm Case Months :=
  { illTreatment with scope := fun s => illTreatedAndInjured s ∧ s.injury = .graver ∧ s.injuryIntended = true }

/-- On reading (b) čl. 216 st. 3 is the narrower rule for an injury of the graver kind and prevails. -/
theorem settled_if_intent_required : Settled illTreatmentIntended graverInjury :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, stranger, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading (c): only an injury the offender did not intend. -/
def illTreatmentUnintended : Norm Case Months :=
  { illTreatment with scope := fun s => illTreatedAndInjured s ∧ s.injuryIntended = false }

/-- On reading (c) no injury falls under both articles. -/
theorem no_collision_if_unintended_only (s : Case) :
    ¬ Collide graverInjury illTreatmentUnintended s ∧ ¬ Collide illTreatmentUnintended grievousInjury s :=
  ⟨fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2), fun h => Bool.noConfusion (h.2.1.1.2.symm.trans h.1.1.2)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true graverInjury) (ifTwo false illTreatment) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3633
