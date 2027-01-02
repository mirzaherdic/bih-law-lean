import BihLaw.Defeasible

/-!
# BIH-2732: emissions over the limits of the environmental permit: amend the permit (čl. 94 st. 1 tač. a) or end it (čl. 97 st. 1 tač. c, st. 2)

FBiH Zakon o zaštiti okoliša (15/21).

* Čl. 94 st. 1: 'Nadležno ministarstvo ponovno razmatra, revidira uslove definisane u okolinskoj dozvoli i vrši izmjenu okolinske dozvole: a) ako zagađenje
  koje stvara pogon i postrojenje prelazi granične vrijednosti utvrđene u okolinskoj dozvoli; …'.
* Čl. 97 st. 1: 'Okolinska dozvola prestaje važiti ukoliko: … c) operater prestane da ispunjava uslove i mjere koji su utvrđeni dozvolom;'. St. 2: 'Ako se ispuni
  jedan ili više uslova iz stava (1) ovog člana, nadležno ministarstvo donosi rješenje o prestanku važenja rješenja o okolinskoj dozvoli …'.
* The limits are part of the permit (čl. 89 st. 2 tač. a), so a plant over them does not meet its conditions.

**'Prestane da ispunjava'** is read as a failure that lasts, not any single one. The act treats a breach first as one to be put right: the inspector sets a time
(čl. 135 st. 3), and asks for the permit to be annulled only after a repeated breach or in serious danger (čl. 140 st. 2). So an excess on one day is a case
of čl. 94 only, a lasting breach of another measure a case of čl. 97 only, and the conditions cross. If every breach were a 'prestanak', čl. 94 tač. a would be the
narrower rule and prevail (`settled_if_any_breach`), unless the three grounds of čl. 94 st. 1 are compared whole (`conflict_if_any_breach_whole`).
An inference; no words decide. The witness is over the limit in every measurement for months, which is a lasting failure on any view.

**One outcome.** An amendment sets the conditions on which the plant goes on working, so the permit stays in force. If the ministry could amend it and
then end it, both articles would be kept in form (`no_collision_if_in_turn`), but the amendment would be without effect.

Both norms presuppose a permit in force; that is in the situation type. Čl. 94 st. 2 ('može') is another case, on a request.
-/

namespace BihLaw.Findings.Bih2732

/-- A plant with an environmental permit in force. -/
structure Plant where
  /-- Its pollution exceeds the limit values laid down in the permit. -/
  overLimits : Bool
  /-- Another condition or measure of the permit is not met. -/
  otherBreach : Bool
  /-- The failure lasts: the operator has stopped meeting the permit, not missed it once. -/
  lasting : Bool
  /-- A ground of čl. 94 st. 1 tač. b or c (new techniques, safety of work). -/
  otherReviewGround : Bool
  deriving Repr

/-- What the ministry does with the permit. -/
structure Ruling where
  amended : Bool
  staysInForce : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- Čl. 94 st. 1 tač. a (quoted above): the pollution exceeds the limits of the permit. Compliant: the permit is amended and goes on. -/
def amend : Norm Plant Ruling :=
  { source := src "čl. 94 st. 1 tač. a", scope := fun p => p.overLimits = true
    deontic := .duty fun _ r => r.amended = true ∧ r.staysInForce = true }

/-- Čl. 97 st. 1 tač. c with st. 2 (quoted above): the operator has stopped meeting the conditions and measures of the permit, its limits among them. Compliant:
the ministry decides that the permit has ceased. -/
def cease : Norm Plant Ruling :=
  { source := src "čl. 97 st. 1 tač. c, st. 2", scope := fun p => (p.overLimits = true ∨ p.otherBreach = true) ∧ p.lasting = true
    deontic := .duty fun _ r => r.staysInForce = false }

/-- Dust over the limit in every measurement for months. -/
def witness : Plant := { overLimits := true, otherBreach := false, lasting := true, otherReviewGround := false }

theorem collide : Collide amend cease witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.symm.trans h2)⟩

/-- The witness in words: for months every measurement shows more dust than the permit allows. Čl. 94 has the ministry amend the permit, čl. 97 has it decide that the
permit has ceased. The conditions cross: a single excess falls under čl. 94 only, a lasting breach of a waste measure under čl. 97 only. -/
theorem conflict : GenuineConflict amend cease :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with lasting := false }) rfl (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := { witness with overLimits := false, otherBreach := true }) ⟨Or.inr rfl, rfl⟩ (fun h => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 97 st. 1 tač. c if every breach, also a single one, were a 'prestanak'. -/
def ceaseAnyBreach : Norm Plant Ruling :=
  { cease with scope := fun p => p.overLimits = true ∨ p.otherBreach = true }

/-- Then čl. 94 st. 1 tač. a is the narrower rule: the permit is amended, and čl. 97 keeps the other breaches. -/
theorem settled_if_any_breach : Settled amend ceaseAnyBreach :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, { witness with overLimits := false, otherBreach := true }, Or.inr rfl, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 94 st. 1 with all three grounds as one rule. -/
def amendWhole : Norm Plant Ruling :=
  { amend with scope := fun p => p.overLimits = true ∨ p.otherReviewGround = true }

/-- Compared so, the conditions cross even if every breach is a 'prestanak'. -/
theorem conflict_if_any_breach_whole : GenuineConflict amendWhole ceaseAnyBreach :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl), collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with overLimits := false, otherReviewGround := true }) (Or.inr rfl)
        (fun h => h.elim (fun k => Bool.noConfusion k) (fun k => Bool.noConfusion k)))
      (not_moreSpecific_of (t := { witness with overLimits := false, otherBreach := true }) (Or.inr rfl)
        (fun h => h.elim (fun k => Bool.noConfusion k) (fun k => Bool.noConfusion k)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 94 if an amendment asked for nothing about the permit going on. -/
def amendOnly : Norm Plant Ruling :=
  { amend with deontic := .duty fun _ r => r.amended = true }

/-- Then the ministry could amend the permit and end it afterwards. -/
theorem no_collision_if_in_turn (p : Plant) : ¬ Collide amendOnly cease p :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2732
