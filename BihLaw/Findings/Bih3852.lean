import BihLaw.Defeasible

/-!
# BIH-3852: no compensation for a person whose improper conduct led to the detention (RS Zakon o krivičnom postupku čl. 412 st. 3) vs a right to compensation for every unlawful detention (European Convention čl. 5 st. 5)

Formalized in MH-2587, as its twin for the Federation, BIH-3368.

**The criminal procedure law** ("ZKP"), čl. 412:
* st. 1: 'Право на накнаду штете припада и лицу које: … в) је усљед грешке или незаконитог рада органа неосновано лишено слободе, или је задржано дуже у притвору …'
* st. 3: 'Накнада штете не припада лицу које је својим недопуштеним поступцима проузроковало лишење слободе. У случајевима из става 1. тачка а) овог члана искључено је право на накнаду штете иако су постојале околности …'
* čl. 409 st. 1 and 2, applied by čl. 412 st. 4: the claim lapses in three years and goes first to the Ministry of Justice.

**Which detentions does st. 3 mean?** (`Reading`)
* *All of st. 1 and 2* (`.every`), the reading of the theorem: the first sentence has no limit, while the second names 'став 1. тачка а)' and adds a further bar for that case only. So the first covers tač. v too.
* *Only detentions the authorities did not get wrong* (`.lawfulOnly`): where the authority broke the law, its error and not the conduct 'caused' the detention. Then nothing collides (`no_collision_if_lawful_only`). The text does not say
  so: both can be causes, since without the conduct no detention would have been sought.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 5: 'Svako ko je bio žrtva hapšenja ili lišavanja slobode protivno odredbama ovog člana ima pravo na obeštećenje.' No exception for the victim's conduct. A breach of
the article and damage are both in `scope` (the Court's conditions, as read for BIH-3368). Where the detention was lawful the Convention gives nothing: `no_collision_if_lawful`.

**The Covenant on Civil and Political Rights**, čl. 9 st. 5: 'Svako lice koje je žrtva hapšenja ili pritvora ima pravo na naknadu štete.' The translation leaves out 'nezakonitog', which the English text has ('unlawful arrest or
detention'); it is read with that word (`conflict_covenant`). It has no priority clause in the Constitution of BiH.

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' So the Convention is applied (`convention_prevails`);
that names the norm to apply and does not cure the law. No date is given: between two legal orders *lex posterior* never applies.
-/

namespace BihLaw.Findings.Bih3852

/-- A claim for compensation for a detention. -/
structure Claim where
  /-- the person was deprived of liberty by an error or unlawful act of the authorities, contrary to čl. 5 st. 1 to 4 of the Convention -/
  unlawful : Bool
  /-- the person's own improper conduct led to the detention (ZKP čl. 412 st. 3) -/
  ownImproperConduct : Bool
  /-- the detention did damage to the person -/
  damage : Bool
  /-- the claim was made in time and first to the authority named in ZKP čl. 409 st. 2 -/
  properlyClaimed : Bool
  deriving Repr

/-- Whether compensation is granted. -/
abbrev Granted := Bool

/-- Which detentions čl. 412 st. 3, first sentence, means. -/
inductive Reading where
  | every
  | lawfulOnly
  deriving Repr, DecidableEq

def zkpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 9 st. 5" }

/-- ZKP čl. 412 st. 3, first sentence (quoted above). Conditions: a claim, and the person's improper conduct led to the detention; on the narrower reading also a detention without an error of the authorities. Compliant: no compensation. -/
def exclusion (r : Reading) : Norm Claim Granted :=
  { source := zkpSource "čl. 412 st. 3"
    scope := fun s => s.properlyClaimed = true ∧ s.ownImproperConduct = true ∧ (r = .lawfulOnly → s.unlawful = false)
    deontic := .duty fun _ c => c = false }

/-- The right to compensation (both treaties, quoted above). Conditions: a detention contrary to the treaty, damage, a claim properly made. Compliant: compensation is granted. -/
def right (source : Source) (outranks : Source → Prop) : Norm Claim Granted :=
  { source, outranks
    scope := fun s => s.properlyClaimed = true ∧ s.unlawful = true ∧ s.damage = true
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 5 st. 5, with the priority of the Constitution of BiH čl. II st. 2. -/
def convention : Norm Claim Granted := right (conventionSource "čl. 5 st. 5") (fun src => src.rank ≠ .constitution)

/-- Covenant čl. 9 st. 5. -/
def covenant : Norm Claim Granted := right covenantSource (fun _ => False)

/-- Unlawful detention with damage, sought because of the person's own improper conduct; a proper claim. -/
def witness : Claim := ⟨true, true, true, true⟩

theorem exclusion_applies : (exclusion .every).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Reading.noConfusion h⟩

theorem convention_applies : convention.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The witness in words: an accused person threatened a witness, an improper act on any view. For that reason (čl. 197 st. 1 tač. b) the prosecutor asked for detention, and the court ordered it without first hearing the accused, which
čl. 196 st. 2 of the ZKP requires, so the detention was unlawful. It did them damage, and they ask for compensation in time. ZKP čl. 412 st. 3 has it refused, because their conduct led to the detention; the Convention has it granted. -/
theorem conflict : GenuineConflict (exclusion .every) convention :=
  ⟨witness, ⟨exclusion_applies, convention_applies, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant : GenuineConflict (exclusion .every) covenant :=
  ⟨witness, ⟨exclusion_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply in the witness situation. -/
theorem convention_prevails : Prevails convention (exclusion .every) witness := by
  refine ⟨convention_applies, exclusion_applies, ⟨.superior, Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls -/

/-- If st. 3 leaves out detentions the authorities got wrong, nothing collides. -/
theorem no_collision_if_lawful_only (s : Claim) : ¬ Collide (exclusion .lawfulOnly) convention s :=
  fun h => Bool.noConfusion ((h.1.1.2.2 rfl).symm.trans h.2.1.1.2.1)

/-- A lawful detention: the Convention gives no right and st. 3 is free to refuse. -/
theorem no_collision_if_lawful (r : Reading) (s : Claim) (h : s.unlawful = false) : ¬ Collide (exclusion r) convention s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

end BihLaw.Findings.Bih3852
