import BihLaw.Defeasible

/-!
# BIH-1568: acts and measures of the bodies of Zapadnohercegovački kanton against an act of the institutions of BiH, until the constitutional court decides (Ustav Županije Zapadnohercegovačke čl. 79a) vs full compliance with the decisions of those institutions (Ustav BiH čl. III st. 3 tač. b)

Formalized in MH-1433. The conflict rests on a reading the text leaves open, so `conflict` takes it as a hypothesis (`protectiveMeasures`): that the
'akti' and 'mjere radi zaštite' of čl. 79a include leaving the State's act unapplied.

**The open reading.** For it: the measures answer an act of the State whose harm they are to prevent; they are allowed only where protection
'nije osigurana' and only 'privremeno do odluke' of the court, limits that a petition or a programme within the law would not need. Against it: the
article names the aim of the measures and no power to depart from the act. The text decides neither way, and it names the court that ends the
measures. So the reading is an `OpenTerm`, as 'neophodne mjere' is in BIH-0333. It differs from the permissions rejected elsewhere: BIH-1571
(an exemption from a law's own duties) and BIH-1827 (a range that allows nothing) grant no power to act at all, while čl. 79a does. On the narrow
reading nothing collides (`no_conflict_narrow`).

**Other modelling choices.**
* Situation: an act of an institution that requires some conduct of the canton's bodies. An act that asks nothing of them cannot be left unapplied.
* The other conditions of čl. 79a are judgements too (the infringement or threat, the missing protection, the irreparable harm): open terms.
* 'protivno … narušava ravnopravnost …, ili se na drugi način ugrožavaju njezina prava i zakoniti interesi' is read as two alternatives, as 'ili'
  joins them. Whether 'protivno' the constitutions also governs the second is not decided; the theorem holds for either alternative.
* 'donose akte i poduzimaju mjere' is read as a power, as 'donosi' is where the same Constitution gives the Assembly its competences (čl. 23, 28). Read as a duty to take some measure, a lawful one is enough and both norms can be honoured
  (`no_conflict_as_duty`).
* Tač. b makes no exception for a decision held to be unconstitutional; the disputes of čl. VI st. 3 are for the Constitutional Court. If such a
  decision did not bind, the first alternative would not collide (`no_conflict_if_unconstitutional_not_binding`).
* A state act that has been annulled or suspended is not in force and binds nobody (`inForce`).
* Acts of the Federation, which čl. 79a also names, are outside tač. b and are not claimed.
-/

namespace BihLaw.Findings.Bih1568

open BihLaw

/-- Whose act is challenged. -/
inductive Author where
  | stateInstitution
  | federation
  deriving Repr, DecidableEq

/-- An act of a higher authority that the bodies of the canton hold to be harmful to it. -/
structure Challenge where
  author : Author
  /-- The act is a decision that requires some conduct of the canton's bodies. -/
  requiresConduct : Bool
  /-- The act is in force: neither annulled nor suspended. -/
  inForce : Bool
  /-- The constitutional court has decided on the act. -/
  courtDecided : Bool
  deriving Repr

/-- What the canton's bodies do. -/
inductive Response where
  /-- They carry out the act and protect the canton within the law (a request for review or for an interim measure, a programme of their own). -/
  | appliesAndProtects
  /-- They adopt an act or a measure by which the State's act is left unapplied. -/
  | leavesUnapplied
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11", article := "čl. 79a" }

/-- First alternative: the act infringes the canton's equality contrary to the constitutions. -/
def infringesEquality : OpenTerm Challenge :=
  { term := "protivno Ustavu Županije, Ustavu Federacije i Ustavu Bosne i Hercegovine narušava ravnopravnost Županije"
    source := cantonSource
    decidedBy := "the bodies of the canton provisionally, then the constitutional court"
    why := "whether an act is contrary to the constitutions is what the court is asked" }

/-- Second alternative: the act threatens the canton's rights and lawful interests in another way. -/
def threatensInterests : OpenTerm Challenge :=
  { term := "na drugi način ugrožavaju njezina prava i zakoniti interesi"
    source := cantonSource
    decidedBy := "the bodies of the canton provisionally, then the constitutional court"
    why := "the article gives no criteria for a threat to the canton's interests" }

def protectionMissing : OpenTerm Challenge :=
  { term := "nije osigurana njihova zaštita"
    source := cantonSource
    decidedBy := "the bodies of the canton provisionally, then the constitutional court"
    why := "the article does not say which protection would be enough" }

def irreparableHarm : OpenTerm Challenge :=
  { term := "mogu nastupiti neotklonjive štetne posljedice"
    source := cantonSource
    decidedBy := "the bodies of the canton provisionally, then the constitutional court"
    why := "a forecast of consequences; the article gives no criteria" }

/-- The disputed reading: `Holds` means that the acts and measures of čl. 79a include leaving the State's act unapplied. -/
def protectiveMeasures : OpenTerm Challenge :=
  { term := "akte i poduzimaju mjere radi zaštite prava i interesa Županije"
    source := cantonSource
    decidedBy := "the bodies of the canton provisionally, then the constitutional court"
    why := "the article names the aim of the acts and measures and does not say whether they may depart from the challenged act" }

/-- The conditions of čl. 79a: an act of the institutions of BiH or of the Federation (both authors, so no condition on `author`); one of the two
alternatives; protection not secured; irreparable harm possible; the court has not decided yet. -/
def article79a (s : Challenge) : Prop :=
  (infringesEquality.Holds s ∨ threatensInterests.Holds s) ∧ protectionMissing.Holds s ∧ irreparableHarm.Holds s ∧ s.courtDecided = false

/-- What čl. 79a lets the bodies do: protect the canton within the law, and leave the act unapplied if the measures include that. -/
def measureAllowed (s : Challenge) (r : Response) : Prop :=
  r = .appliesAndProtects ∨ (r = .leavesUnapplied ∧ protectiveMeasures.Holds s)

/-- Cantonal Constitution čl. 79a: "Kada se aktima institucija Bosne i Hercegovine ili aktima Federacije, protivno Ustavu Županije, Ustavu
Federacije i Ustavu Bosne i Hercegovine narušava ravnopravnost Županije, ili se na drugi način ugrožavaju njezina prava i zakoniti interesi, a pri
tome nije osigurana njihova zaštita, tijela Županije, privremeno do odluke Ustavnog suda Federacije odnosno Ustavnog suda Bosne i Hercegovine, a u
slučajevima kada mogu nastupiti neotklonjive štetne posljedice, donose akte i poduzimaju mjere radi zaštite prava i interesa Županije." `enacted` is
not given; nothing here depends on it. -/
def cantonalMeasures : Norm Challenge Response :=
  { source := cantonSource
    scope := article79a
    deontic := .permission measureAllowed }

/-- State Constitution čl. III st. 3 tač. b: "Entiteti i sve njihove administrativne jedinice će se u potpunosti pridržavati ovog Ustava, … kao i
odluka institucija Bosne i Hercegovine." Conditions: a decision of an institution of BiH, in force, that requires conduct of the canton's bodies (the
canton is an administrative unit of the Federation). Compliant: they apply it. `enacted` is not given; nothing here depends on it. -/
def fullCompliance : Norm Challenge Response :=
  { source := { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
                gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
                article := "čl. III st. 3 tač. b" }
    scope := fun s => s.author = .stateInstitution ∧ s.requiresConduct = true ∧ s.inForce = true
    deontic := .duty fun _ r => r ≠ .leavesUnapplied }

/-- A decision of a state institution that binds the canton's bodies, in force and not yet decided on by the court. -/
def witness : Challenge :=
  { author := .stateInstitution, requiresConduct := true, inForce := true, courtDecided := false }

/-- Neither text yields to the other and they belong to different legal orders: nothing reconciles them. -/
theorem unsettled : ¬ Settled cantonalMeasures fullCompliance ∧ ¬ Settled fullCompliance cantonalMeasures :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: a state institution takes a decision that the cantonal bodies must carry out. The Government of the canton holds that it
threatens the canton's rights, that no protection is secured and that the harm could not be undone. Before any ruling of the court it orders the
bodies not to carry the decision out. If the acts and measures of čl. 79a include that order, čl. 79a allows it; the state Constitution requires
full compliance and makes no exception while a review is pending. -/
theorem conflict (hthreat : infringesEquality.Holds witness ∨ threatensInterests.Holds witness)
    (h : Determined [protectionMissing, irreparableHarm, protectiveMeasures] witness) :
    GenuineConflict cantonalMeasures fullCompliance :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨hthreat, h _ (by simp), h _ (by simp), rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .leavesUnapplied, Or.inr ⟨rfl, h _ (by simp)⟩, fun hc => hc rfl⟩,
    unsettled⟩

/-- The state Constitution is the one to apply wherever both govern; that makes the cantonal norm unlawful there and does not settle the pair. -/
theorem state_prevails {s : Challenge} (hc : cantonalMeasures.applies s) (hs : fullCompliance.applies s) :
    Prevails fullCompliance cantonalMeasures s := by
  refine ⟨hs, hc, ⟨.superior, Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inr ⟨_, rfl⟩)⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls: the readings on which nothing collides -/

/-- The narrow reading: where the measures do not include leaving the act unapplied, no conflict arises. -/
theorem no_conflict_narrow {s : Challenge} (h : ¬ protectiveMeasures.Holds s) :
    ¬ GenuineConflictAt cantonalMeasures fullCompliance s := by
  rintro ⟨⟨_, _, r, ha, hn⟩, _⟩
  rcases ha with rfl | ⟨_, hm⟩
  · exact hn (fun e => Response.noConfusion e)
  · exact h hm

/-- Čl. 79a read as a duty to take some measure of protection. -/
def cantonalDuty : Norm Challenge Response :=
  { cantonalMeasures with deontic := .duty measureAllowed }

/-- Read as a duty it is honoured together with tač. b by protection within the law, whatever the measures include. -/
theorem no_conflict_as_duty : ¬ GenuineConflict cantonalDuty fullCompliance :=
  fun ⟨_, ⟨_, _, hclash⟩, _⟩ => hclash .appliesAndProtects ⟨Or.inl rfl, fun e => Response.noConfusion e⟩

/-- Tač. b on the reading, not taken, that a decision contrary to the constitutions does not bind. The exception has no text of its own in tač. b. -/
def complianceUnlessUnconstitutional : Norm Challenge Response :=
  { fullCompliance with exceptions := [{ source := fullCompliance.source, holds := infringesEquality.Holds }] }

/-- On that reading the first alternative of čl. 79a does not collide. -/
theorem no_conflict_if_unconstitutional_not_binding {s : Challenge} (h : infringesEquality.Holds s) :
    ¬ GenuineConflictAt cantonalMeasures complianceUnlessUnconstitutional s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- The second alternative, where the act is not contrary to the constitutions, still collides on that reading. -/
theorem conflict_other_threat (hbinds : ¬ infringesEquality.Holds witness)
    (h : Determined [threatensInterests, protectionMissing, irreparableHarm, protectiveMeasures] witness) :
    GenuineConflict cantonalMeasures complianceUnlessUnconstitutional :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (h _ (by simp)), h _ (by simp), h _ (by simp), rfl⟩,
      ⟨⟨rfl, rfl, rfl⟩, fun e he => by
        rw [List.mem_singleton.mp he]
        exact hbinds⟩,
      .leavesUnapplied, Or.inr ⟨rfl, h _ (by simp)⟩, fun hc => hc rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1568
