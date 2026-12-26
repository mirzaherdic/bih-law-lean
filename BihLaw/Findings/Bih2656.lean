import BihLaw.Findings.Bih2655

/-!
# BIH-2656: the council dismisses a dean convicted of a criminal offence (BPK Закон о високом образовању čl. 72 st. 2 tač. a) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1933. The office holder, the measure and the federal norm (with its quotes) are those of BIH-2655 (`BihLaw/Findings/Bih2655.lean`).

**The cantonal law.** Закон о високом образовању, Službene novine Bosansko-podrinjskog kantona Goražde 3/26 (19. 2. 2026), in force on the eighth day after
publication (čl. 161), 27. 2. 2026.
* čl. 72 st. 2: 'Научно-наставно, односно умјетничко-наставно вијеће доноси одлуку о разрјешењу декана и прије истека периода на који је изабран односно
  именован: а) ако буде правоснажно осуђен за кривично дјело; …'
* čl. 72 st. 3: a reasoned request 'може поднијети' the founder, the governing board or the rector.
* čl. 70 st. 3 tač. d: the council 'бира, именује и разрјешава декана факултета уз сагласност ректора'.
* čl. 60 st. 2: 'Сенат може донијети одлуку о разрјешењу ректора/директора … б) ако буде правоснажно осуђен за кривично дјело'; st. 5: 'сенат одлучује тајним
  гласањем'.
* čl. 59 st. 4, 6: after a prison sentence of more than three months for a listed offence the mandate of a holder of a function ends, and the body 'доноси одлуку
  о пријевременом разрјешењу'.
* čl. 16 st. 2: 'Високошколска установа има статус правног лица.'

**Duty or own decision? Read as a duty** once a request on this ground is before the council and the rector consents.
* For: the same law, on the same ground and twelve articles earlier, says 'може донијети одлуку' of the senate; of the council it says 'доноси одлуку'. In
  čl. 59 st. 6 and 7 'доноси одлуку' orders a decision that leaves no choice. The secret ballot of čl. 60 st. 5 is not repeated in čl. 72.
* Against: the request is optional and the rector's consent is needed; grounds b to e ask for an assessment; čl. 59 already makes the loss mandatory, but only
  after prison; the list has the wording of the older ZDK law, and that canton took the conviction out of such a list to make the loss automatic (BIH-2655).
* The conflict rests on this reading. If the council may keep the dean, keeping them honours both laws (`keeping_honours_both_if_own_decision`), and a decision
  that is the council's own is no consequence that arises 'po sili zakona' (KZ čl. 117 st. 3): BIH-2654.

Modelling choices, beside those of BIH-2655: the request filed and the rector's consent given are conditions of the duty (`proposalBeforeBody`).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2656

open BihLaw Bih1792 Bih2655

/-- BPK čl. 72 st. 2 tač. a with st. 3 and čl. 70 st. 3 tač. d (quoted above). Conditions: a dean; convicted of a criminal offence by a judgment that became
final during the mandate; the conviction not deleted; a request on this ground before the council and the rector's consent. Compliant: the dean is dismissed
because of the conviction. -/
def cantonal : Norm OfficeHolder Measure :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article := "čl. 72 st. 2" }
    enacted := 20260227
    scope := fun h => h.office = .dean ∧ Convicted h.conviction.sanction ∧ h.finalDuringMandate = true ∧ ¬ h.conviction.Deleted ∧
      h.proposalBeforeBody = true
    deontic := .duty fun _ m => m.onConviction = true }

/-- Every dean fined, given a suspended sentence or freed from punishment during the mandate, with a request before the council and the rector's consent, is a
case of the conflict. -/
theorem genuineAt (h : OfficeHolder) (ho : h.office = .dean) (hs : h.conviction.sanction.NoConsequence) (hc : Convicted h.conviction.sanction)
    (hm : h.finalDuringMandate = true) (hd : ¬ h.conviction.Deleted) (hp : h.proposalBeforeBody = true) (hy : h.specialLawForYoung = false) :
    GenuineConflictAt federal cantonal h :=
  ⟨⟨federal_applies hs hm hy, Norm.applies_of_no_exceptions rfl ⟨ho, hc, hm, hd, hp⟩, no_measure⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Bosansko-podrinjski"; exact Jurisdiction.noConfusion) id id⟩

/-- The witness in words: a dean is fined for theft (KZ čl. 286 st. 1 allows a fine), the judgment becomes final during the mandate, and the rector, who may
file the request and whose consent is needed, asks the council to dismiss the dean. Čl. 72 st. 2 tač. a orders the dismissal because of the conviction; KZ
čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨onFinality .dean .fine, genuineAt _ rfl trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl rfl⟩

/-- The same after a suspended sentence. -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .dean .suspended) :=
  genuineAt _ rfl trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl rfl

/-- The reading not taken: the council may dismiss the dean or keep them. -/
def cantonalAsPower : Norm OfficeHolder Measure := { cantonal with deontic := .permission fun _ _ => True }

/-- On that reading a council that keeps the dean uses its power and honours KZ. -/
theorem keeping_honours_both_if_own_decision (h : OfficeHolder) :
    (∃ allows, cantonalAsPower.deontic = .permission allows ∧ allows h ⟨false, false⟩) ∧
      ∃ compliant, federal.deontic = .duty compliant ∧ compliant h ⟨false, false⟩ :=
  ⟨⟨_, rfl, trivial⟩, ⟨_, rfl, rfl⟩⟩

end BihLaw.Findings.Bih2656
