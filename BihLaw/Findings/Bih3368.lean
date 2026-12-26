import BihLaw.Defeasible

/-!
# BIH-3368: no compensation for a person whose improper conduct led to the detention (FBiH Zakon o krivičnom postupku čl. 439 st. 3) vs a right to compensation for every unlawful detention (European Convention čl. 5 st. 5)

Formalized in MH-2371.

**The criminal procedure law** ("ZKP"), čl. 439:
* st. 1: 'Pravo na naknadu štete pripada: … c) osobi koja je usljed pogreške ili nezakonitog rada organa neosnovano lišena slobode ili je zadržana duže u pritvoru …'
* st. 3: 'Naknada štete ne pripada osobi koja je svojim nedopuštenim postupcima prouzrokovala lišenje slobode. U slučajevima iz stava 1. tačka a) ovog člana isključeno je pravo na naknadu štete i ako su postojale okolnosti …'
* čl. 436 st. 1 and 2: the claim lapses in three years and goes first to the Federal Ministry of Justice.

**Which detentions does st. 3 mean?** (`Reading`)
* *All of st. 1 and 2* (`.every`), the reading of the theorem: the first sentence has no limit, while the second names 'stav 1. tačka a)' and adds a further bar 'i' for that case only. So the first covers tač. c too.
* *Only detentions the authorities did not get wrong* (`.lawfulOnly`): where the authority broke the law, its error and not the conduct 'caused' the detention. Then nothing collides (`no_collision_if_lawful_only`). The text does not say
  so: both can be causes, since without the conduct no detention would have been sought.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 5: 'Svako ko je bio žrtva hapšenja ili lišavanja slobode protivno odredbama ovog člana ima pravo na obeštećenje.' No exception for the victim's conduct. The Court calls
it a direct and enforceable right before the national courts, on two conditions: a breach of st. 1 to 4 (Guide on Article 5, §§ 306, 310) and damage (§ 318). Both are in `scope`. Where the detention was lawful the Convention gives nothing,
also when the person's own conduct is the reason of the refusal (A.R. v. Denmark, 25338/94, Commission decision): `no_collision_if_lawful`.

**The Covenant on Civil and Political Rights**, čl. 9 st. 5: 'Svako lice koje je žrtva hapšenja ili pritvora ima pravo na naknadu štete.' The translation leaves out 'nezakonitog', which the English text has ('unlawful arrest or detention');
it is read with that word (`conflict_covenant`). It has no priority clause in the Constitution.

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' So the Convention is applied
(`convention_prevails`); that names the norm to apply and does not cure the law of the Federation. No date is given: between two legal orders *lex posterior* never applies.
-/

namespace BihLaw.Findings.Bih3368

/-- A claim for compensation for a detention. -/
structure Claim where
  /-- the person was deprived of liberty by an error or unlawful act of the authorities (ZKP čl. 439 st. 1 tač. c), contrary to čl. 5 st. 1 to 4 of the Convention -/
  unlawful : Bool
  /-- the person's own improper conduct led to the detention (ZKP čl. 439 st. 3) -/
  ownImproperConduct : Bool
  /-- the detention did damage to the person -/
  damage : Bool
  /-- the claim was made in time and first to the ministry (ZKP čl. 436) -/
  properlyClaimed : Bool
  deriving Repr

/-- Whether compensation is granted. -/
abbrev Granted := Bool

/-- Which detentions čl. 439 st. 3, first sentence, means. -/
inductive Reading where
  | every
  | lawfulOnly
  deriving Repr, DecidableEq

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 9 st. 5" }

/-- ZKP čl. 439 st. 3, first sentence (quoted above). Conditions: a claim, and the person's improper conduct led to the detention; on the narrower reading also a detention without an error of the authorities. Compliant: no compensation. -/
def exclusion (r : Reading) : Norm Claim Granted :=
  { source := zkpSource "čl. 439 st. 3"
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

/-- The witness in words: an accused person threatened a witness, an improper act on any view. For that reason the prosecutor asked for detention, and the court ordered it without hearing the accused, which čl. 145 st. 2 of the ZKP
requires, so the detention was unlawful. The person asks for compensation in time. ZKP čl. 439 st. 3 has it refused, because their conduct led to the detention; the Convention has it granted. -/
theorem conflict : GenuineConflict (exclusion .every) convention := by
  refine ⟨witness, ⟨exclusion_applies, convention_applies, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

/-- The same against the Covenant. -/
theorem conflict_covenant : GenuineConflict (exclusion .every) covenant := by
  refine ⟨witness, ⟨exclusion_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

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

end BihLaw.Findings.Bih3368
