import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1149, cross-check (MH-1234)

Second formalization, written without reading `BihLaw.Findings.Bih1149` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1234 and the acts in `corpus/`.

**The situation.** An education inspector of the Hercegovačko-neretvanski kanton orders measures by a decision
('rješenje') in a school, applying a federal law or a law of BiH; the school appeals. **The conduct** is who decides
the appeal.

* Canton, Zakon o prosvjetnoj inspekciji čl. 28 st. 1: "Protiv rješenja inspektora dopuštena je žalba ministru.";
  st. 2: "Protiv rješenja ministra nije dopuštena žalba, ali se može pokrenuti upravni spor …". No condition on the
  law the decision applies, and the inspectors do apply other laws than the canton's: čl. 9 st. 2 "u skladu s
  odredbama ovog Zakona, zakona kojima se reguliše oblast odgoja i obrazovanja, …, Zakona o upravnom postupku, Zakona o
  radu i drugim propisima".
* FBiH, Zakon o inspekcijama čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno
  po federalnim ili propisima BiH rješava direktor Federalne uprave."
* FBiH, Zakon o upravnom postupku čl. 224 st. 4: "O žalbi protiv prvostepenih rješenja kantonalnih organa uprave …
  donesenih na osnovu federalnih zakona i drugih federalnih propisa rješavaju nadležni federalni organ uprave …"
  (st. 1 leaves to the canton only decisions made under cantonal regulations).

**What could remove the conflict.**

* Zakon o inspekcijama čl. 6 st. 1 ("osim inspekcija koje su na drugi način organizirane u skladu sa posebnim
  zakonima") is about which bodies inspect. Čl. 168 st. 3 applies the law to 'način vršenja' of inspection organised
  within another administrative body, "ukoliko posebnim zakonom nije drugačije propisano". It is not read as a clause
  by which čl. 137 st. 2 gives way to a cantonal law: čl. 137 st. 2 names cantonal inspectors itself and has no
  reservation, st. 1 and čl. 136 st. 2 say "posebnim *federalnim* zakonom" where they have one, and only a special
  federal law may depart from the general procedure (Zakon o upravnom postupku čl. 2). `settled_if_yielding` shows
  that the opposite reading would settle this pair; `conflict_zup` shows that a decision under a *federal* law would
  still be in conflict then, because čl. 224 st. 4 has no such words.
* Okvirni zakon o osnovnom i srednjem obrazovanju (state) čl. 57 st. 2 gives a party dissatisfied with the inspection's
  decision on a report of a breach of *that law's principles* a complaint to 'nadležnom ministarstvu'. Modelled as an
  exception to the federal norms; the witness is another decision.

**Changed after the comparison with the first module.** The blind version gave a decision under the FBiH Zakon o radu or
Zakon o upravnom postupku as the main witness. That was wrong: breaches of laws 'što nadzire druga inspekcija ili tijelo'
are only reported to that inspection (Zakon o prosvjetnoj inspekciji čl. 16 st. 3), and labour law is supervised by the
labour inspector. The witness is now the decision under a state law (blind `witnessState`), the first module's too, and
`conflict_zup` is stated for a federal law the education inspectors themselves enforce; none was identified. So the
finding rests on čl. 137 st. 2 alone, and on two readings the text leaves open:
1. that čl. 6 st. 1 and čl. 168 st. 3 do not leave the appeal to the cantonal law that organises the inspection inside a
   ministry (above). Against it: čl. 168 st. 3 says "posebnim zakonom" without 'federalnim', unlike čl. 137 st. 1;
2. that "propisima BiH" in čl. 137 st. 2 takes in the Framework Law 63/08. Čl. 6 st. 3, 49 st. 1 and 51 st. 2 speak of BiH
   regulations 'kojim je utvrđeno da inspekcijski nadzor provode entitetski inspekcijski organi', and 63/08 čl. 23 st. 2
   leaves supervision to the competent education authorities, which in the Federation are also the cantons'. If čl. 137
   st. 2 means only the former, the witness is outside it (`no_collision_if_entity_inspection_only`).
-/

namespace BihLaw.Findings.Bih1149CrossCheck

open BihLaw

/-- Whose regulations the decision applies ("doneseno po …"). -/
inductive Basis where
  | cantonal
  | federal
  | state
  deriving DecidableEq

/-- An appeal against an inspector's act. -/
structure Situation where
  /-- made by an education inspector of the canton (Zakon o prosvjetnoj inspekciji čl. 5 st. 1), who is an official of
  a cantonal administrative body, the Ministry (čl. 2) -/
  cantonalEducationInspector : Bool
  /-- a first-instance decision ('rješenje', čl. 27 st. 1) -/
  decision : Bool
  basis : Basis
  /-- made on a report of a breach of the principles of the state Framework Law 18/03 (its čl. 57 st. 1) -/
  onReportUnderFrameworkLaw : Bool

/-- Who decides the appeal. One body does; the minister's decision admits no further appeal (čl. 28 st. 2). -/
inductive DecidedBy where
  | cantonalMinister
  | directorOfFederalInspection
  | competentFederalBody
  deriving DecidableEq

def zpi : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/04, 9/22", article := "čl. 28 st. 1" }

def zi : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 137 st. 2" }

def zup : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 224 st. 4" }

def ozoso : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 57 st. 2" }

/-- "ona može podnijeti pritužbu nadležnom ministarstvu, koje je obavezno pritužbu riješiti u roku od 30 dana" -/
def frameworkComplaint : Exception Situation :=
  { source := ozoso, holds := fun s => s.onReportUnderFrameworkLaw = true }

/-- čl. 28 st. 1: "Protiv rješenja inspektora dopuštena je žalba ministru." 4/04, in force 16 June 2004. -/
def toMinister : Norm Situation DecidedBy :=
  { source := zpi, enacted := 20040616
    scope := fun s => s.cantonalEducationInspector = true ∧ s.decision = true
    deontic := .duty fun _ c => c = .cantonalMinister }

/-- čl. 137 st. 2: "O žalbi na rješenje … kantonalnog inspektora koje je doneseno po federalnim ili propisima BiH rješava
direktor Federalne uprave." 73/14 of 10 September 2014, in force the next day. -/
def toDirector : Norm Situation DecidedBy :=
  { source := zi, enacted := 20140911
    scope := fun s => s.cantonalEducationInspector = true ∧ s.decision = true ∧ (s.basis = .federal ∨ s.basis = .state)
    exceptions := [frameworkComplaint]
    deontic := .duty fun _ c => c = .directorOfFederalInspection }

/-- čl. 224 st. 4: only decisions under *federal* regulations. The director is a federal body too, so both ways of
naming it comply. -/
def toFederalBody : Norm Situation DecidedBy :=
  { source := zup
    scope := fun s => s.cantonalEducationInspector = true ∧ s.decision = true ∧ s.basis = .federal
    exceptions := [frameworkComplaint]
    deontic := .duty fun _ c => c = .competentFederalBody ∨ c = .directorOfFederalInspection }

/-- On a regular inspection the inspector orders a school whose own part of a curriculum exceeds 30 % to comply with the
Okvirni zakon o srednjem stručnom obrazovanju i obuci (Službeni glasnik BiH 63/08) čl. 9 st. 2. -/
def witness : Situation :=
  { cantonalEducationInspector := true, decision := true, basis := .state, onReportUnderFrameworkLaw := false }

/-- A decision under a federal law whose supervision belongs to the education inspectors. None was identified. -/
def witnessFederal : Situation := { witness with basis := .federal }

theorem collide_of {s : Situation} (hb : s.basis = .federal ∨ s.basis = .state)
    (hi : s.cantonalEducationInspector = true) (hd : s.decision = true) (hr : s.onReportUnderFrameworkLaw = false) :
    Collide toMinister toDirector s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hd⟩, ⟨⟨hi, hd, hb⟩, ?_⟩, ?_⟩
  · intro e he h
    simp only [toDirector, List.mem_singleton] at he
    subst he
    simp [frameworkComplaint, hr] at h
  · intro c ⟨h₁, h₂⟩
    have e : DecidedBy.cantonalMinister = .directorOfFederalInspection := h₁.symm.trans h₂
    cases e

theorem unsettled : ¬ Settled toMinister toDirector ∧ ¬ Settled toDirector toMinister :=
  unsettled_of_order_ne (by simp [toMinister, toDirector, zpi, zi]) (fun h => h) (fun h => h)

/-- The appeal of a school against a decision made under a state law: the cantonal law sends it to the minister, the
federal law gives it to the director of the Federal Administration for Inspection. On the two readings stated above. -/
theorem conflict : GenuineConflict toMinister toDirector :=
  ⟨witness, collide_of (Or.inr rfl) rfl rfl rfl, unsettled⟩

/-- The same for a decision made under a federal law. -/
theorem conflict_federal_law : GenuineConflictAt toMinister toDirector witnessFederal :=
  ⟨collide_of (Or.inl rfl) rfl rfl rfl, unsettled⟩

/-- čl. 137 st. 2 read as naming only BiH regulations that give inspection to the entity inspection bodies: Framework Law
63/08 is not one, so only decisions under federal regulations are left. -/
def toDirectorNarrow : Norm Situation DecidedBy :=
  { toDirector with
    scope := fun s => s.cantonalEducationInspector = true ∧ s.decision = true ∧ s.basis = .federal }

/-- On that reading a decision under the state framework law, the only witness found, collides with nothing. -/
theorem no_collision_if_entity_inspection_only (s : Situation) (h : s.basis = .state) :
    ¬ Collide toMinister toDirectorNarrow s := by
  intro ⟨_, hb, _⟩
  have hf : s.basis = .federal := hb.1.2.2
  rw [h] at hf
  cases hf

/-- Independently of the Zakon o inspekcijama, the Zakon o upravnom postupku takes the appeal against a decision made
under a federal law from the canton. -/
theorem conflict_zup : GenuineConflict toMinister toFederalBody := by
  refine ⟨witnessFederal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he h
    simp only [toFederalBody, List.mem_singleton] at he
    subst he
    simp [frameworkComplaint, witnessFederal, witness] at h
  · intro c ⟨h₁, h₂⟩
    have h₁' : c = .cantonalMinister := h₁
    subst h₁'
    rcases h₂ with h | h <;> cases h
  · exact unsettled_of_order_ne (by simp [toMinister, toFederalBody, zpi, zup]) (fun h => h) (fun h => h)

/-- The reading not taken: were čl. 168 st. 3 ("ukoliko posebnim zakonom nije drugačije propisano") a reservation for the
canton's law in čl. 137 st. 2, the pair would be settled for the canton. -/
theorem settled_if_yielding :
    Settled toMinister { toDirector with yields := fun src => src = zpi } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => simp [PrevailsBy, SameOrder, toMinister, toDirector, zpi, zi] at h
  | posterior => simp [PrevailsBy, SameOrder, toMinister, toDirector, zpi, zi] at h
  | superior => simp [PrevailsBy, SameOrder, StateConstitutionOver, toMinister, toDirector, zpi, zi] at h
  | express => simp [PrevailsBy, toMinister, toDirector] at h

end BihLaw.Findings.Bih1149CrossCheck
