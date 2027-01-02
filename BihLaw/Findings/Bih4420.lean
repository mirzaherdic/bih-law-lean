import BihLaw.Findings.Bih2662

/-!
# BIH-4420: the director of a centre for social care in Kanton 10 fined or given a suspended sentence for a listed offence must be dismissed (Zakon o socijalnoj skrbi čl. 104) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-3758, with the shared model of BIH-2662 (`BihLaw/Findings/Bih2662.lean`: the federal norm, the common questions, the priority question, the readings not taken).

**The cantonal laws.** Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23, in force 5. 4. 1998 (čl. 242); Zakon o ustanovama, 10/98.
* čl. 104, sixth paragraph: 'Ravnatelja centra za socijalnu skrb razrješuje osnivač na način utvrđen Zakonom o ustanovama, te ako je: • pravomoćno osuđen za kazneno djelo protiv života i tijela,
  protiv slobode i prava čovjeka i građanina, protiv dostojanstva osobe i morala, protiv braka, obitelji i mladeži, protiv službene dužnosti i javnih ovlasti te za kaznena djela protiv
  Federacije BiH, • na bilo koji način onemogućavao ostvarivanje prava iz djelokruga centra za socijalnu skrb.'
* čl. 94 st. 3: the Zakon o ustanovama applies 'ako ovim ili Federalnim Zakonom nije drukčije određeno'.
* Zakon o ustanovama čl. 42 st. 2: the body 'može razriješiti ravnatelja i prije isteka mandata' on three grounds; a conviction is none of them. Čl. 1 st. 1: 'Ustanova je pravna osoba'.

**Duty or power? Read as a duty.** An inference, and the weak point of the finding.
* For: 'razrješuje … ako je' orders what happens when the ground is given, while the Zakon o ustanovama says 'može razriješiti'; a final conviction for a listed offence leaves nothing to weigh.
* Against: 'razrješuje osnivač' may only name who dismisses (so Zakon o ustanovama čl. 37 st. 1, 'imenuje i razrješava upravno vijeće'); the paragraph sends to the manner of the Zakon o ustanovama, whose
  čl. 42 is a power; and the second ground asks for an assessment.
If it is a power, a founder who keeps the director honours both laws (`keeping_honours_both_if_power`), and a dismissal that is the founder's own decision is no consequence that arises 'po sili zakona'
(KZ čl. 117 st. 3; `no_conflict_if_own_decision`): the question that keeps BIH-2656 a candidate. If such a power were still a legal consequence, KZ would forbid what it allows
(`conflict_if_power_is_consequence`).

Modelling choices.
* 'pravomoćno osuđen' covers a fine and a suspended sentence; a court admonition is left out (`Convicted` of BIH-1792).
* `procedureOpen`: the steps of the procedure are done.
* The dismissal is read to fall away with the deletion of the conviction (KZ čl. 125 st. 7), in favour of no conflict.
* A dismissal on another ground (čl. 42 of the Zakon o ustanovama, obstructing rights) touches no duty of KZ.
-/

namespace BihLaw.Findings.Bih4420

open BihLaw Bih1792 Bih2662

/-- The groups of offences of čl. 104. Neglect and abuse of a child (KZ čl. 219) is an offence against marriage, family and youth; taking a bribe or a reward for influence and giving them (KZ čl. 380 to
382) stand in the chapter on official duty. -/
def grounds : List Offence :=
  [.lifeAndBody, .freedomsAndRights, .dignityAndMorals, .marriageAndFamily, .childNeglectOrAbuse, .officialDuty, .receivingBribe, .givingBribe, .receivingForInfluence, .givingForInfluence,
    .againstFederation]

/-- K10 čl. 104, sixth paragraph (quoted above). Conditions: director of a centre, in office; a final conviction for an offence of the list. Compliant: dismissed because of it. -/
def cantonal : Norm Holder Measure :=
  loss
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
      gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 104" }
    19980405 [.socialCareCentreHead] Convicted (fun h => h.offence ∈ grounds ∧ h.procedureOpen = true)

/-- The witness in words: a director, an adult, is given a suspended sentence for causing serious bodily injury through negligence (KZ čl. 172 st. 5: 'kaznom zatvora do tri godine'), and the judgment is
final. Čl. 104 has the founder dismiss them; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence follow a suspended sentence. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨justConvicted .socialCareCentreHead .lifeAndBody .suspended,
    genuineAt "10" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- A director fined for light bodily injury (KZ čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'). -/
theorem conflict_fine : GenuineConflict federal cantonal :=
  ⟨justConvicted .socialCareCentreHead .lifeAndBody .fine,
    genuineAt "10" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-! ## The reading not taken: a power -/

/-- Čl. 104 as a power: the founder may dismiss the director or keep them. -/
def asPower : Norm Holder Measure := { cantonal with deontic := .permission fun _ _ => True }

/-- A founder that keeps the director uses the power and honours KZ. -/
theorem keeping_honours_both_if_power (h : Holder) :
    (∃ allows, asPower.deontic = .permission allows ∧ allows h ⟨false, false⟩) ∧
      ∃ compliant, federal.deontic = .duty compliant ∧ compliant h ⟨false, false⟩ :=
  ⟨⟨_, rfl, trivial⟩, ⟨_, rfl, rfl⟩⟩

/-- A dismissal by the founder's own decision is no legal consequence: nothing collides. -/
theorem no_conflict_if_own_decision : ¬ GenuineConflict (federalUnder ⟨false, true⟩) asPower :=
  no_conflict_if_not_consequence true asPower

/-- If it were one all the same, KZ would forbid what the power allows. -/
theorem conflict_if_power_is_consequence : GenuineConflict federal asPower := by
  obtain ⟨h, ⟨hf, hc, _⟩, _⟩ := conflict
  exact ⟨h, ⟨hf, hc, ⟨true, false⟩, trivial, fun hm => Bool.false_ne_true (Eq.symm hm)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih4420
