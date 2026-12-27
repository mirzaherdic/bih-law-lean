import BihLaw.Defeasible

/-!
# BIH-3762, cross-check (MH-2563)

Written without sight of the first module. RS code of criminal procedure čl. 412 st. 3, first sentence (with st. 1 and
2 and čl. 204), against the Constitution of Republika Srpska čl. 17 st. 2: compensation for a person deprived of
liberty unlawfully and without grounds who had caused it by improper conduct.
-/

namespace BihLaw.Findings.Bih3762CrossCheck

open BihLaw

/-- The code of criminal procedure (53/12 with 91/17, 66/18 and 15/21 applied). -/
def zkp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The Constitution of Republika Srpska. -/
def ustav (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- A person deprived of liberty by the police (čl. 204), who later claims compensation. -/
structure Situation where
  /-- They were deprived of liberty. -/
  deprived : Bool
  /-- 'основи сумње да је то лице починило кривично дјело' (čl. 204 st. 1). -/
  groundsForSuspicion : Bool
  /-- 'било који разлог предвиђен у члану 197' (čl. 204 st. 1). -/
  reasonOfArt197 : Bool
  /-- Detention was then ordered against them (čl. 412 st. 2). -/
  detentionOrdered : Bool
  /-- The time was counted into a sentence for an offence or a misdemeanour (čl. 412 st. 2). -/
  countedIntoSentence : Bool
  /-- 'недопуштеним поступцима': they did something the regulations forbid. -/
  improperConduct : Bool
  /-- 'проузроковало лишење слободе': that conduct brought the deprivation of liberty about. -/
  conductCausedIt : Bool
  /-- They suffered damage and claimed it in time (čl. 409, 410). -/
  timelyClaimWithDamage : Bool

/-- 'nezakonito i bez osnova lišeno slobode' (both, as the Constitution has 'i'), for a deprivation of liberty by the
police: the conditions of čl. 204 st. 1 for it were not there, neither the grounds for suspicion nor a reason of
čl. 197. The code allows it only where both are present; here a case where neither is. -/
def UnlawfulAndGroundless (s : Situation) : Prop :=
  s.deprived = true ∧ s.groundsForSuspicion = false ∧ s.reasonOfArt197 = false

/-- Čl. 412 st. 2: 'Лицу које је у складу са чланом 204. овог закона лишено слободе, без законског основа, припада право
на накнаду штете ако против њега није одређен притвор, нити му је вријеме … урачунато у изречену казну'. -/
def EntitledByCode (s : Situation) : Prop :=
  UnlawfulAndGroundless s ∧ s.detentionOrdered = false ∧ s.countedIntoSentence = false

/-- The conduct: whether compensation is awarded on the claim. -/
abbrev Conduct := Bool

/-- Čl. 412 st. 3: 'Накнада штете не припада лицу које је својим недопуштеним поступцима проузроковало лишење слободе.'
It follows st. 1 and 2 and limits both. Whoever decides on the claim (Ministry of Justice, court) must refuse it. -/
def noCompensation : Norm Situation Conduct :=
  { source := zkp "čl. 412 st. 3"
    scope := fun s => s.deprived = true ∧ s.improperConduct = true ∧ s.conductCausedIt = true ∧
      s.timelyClaimWithDamage = true
    deontic := .duty fun _ c => c = false }

/-- Ustav čl. 17 st. 2: 'Lice koje je neopravdano osuđeno ili nezakonito i bez osnova lišeno slobode, ima pravo na
rehabilitaciju, naknadu štete, javno izvinjenje i druga zakonom utvrđena prava.' 'Zakonom utvrđena' goes with 'druga
prava'; čl. 49 st. 2 lets a law lay down how a right is exercised, not who loses it. No exception for the person's own
conduct. -/
def compensation : Norm Situation Conduct :=
  { source := ustav "čl. 17 st. 2"
    scope := fun s => UnlawfulAndGroundless s ∧ s.timelyClaimWithDamage = true
    deontic := .duty fun _ c => c = true }

/-- A person does something in the street that a regulation forbids as a misdemeanour. For that police officers take
them away as if under čl. 204, though nothing points to a criminal offence and no reason of čl. 197 exists. No
detention is ordered and the time is counted into no sentence. -/
def witness : Situation :=
  { deprived := true, groundsForSuspicion := false, reasonOfArt197 := false, detentionOrdered := false,
    countedIntoSentence := false, improperConduct := true, conductCausedIt := true, timelyClaimWithDamage := true }

/-- The witness is one of the cases to which the code itself gives compensation, but for st. 3. -/
theorem witness_entitled_but_for_st3 : EntitledByCode witness :=
  ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩

/-- In the witness the code refuses compensation because the person provoked the deprivation of liberty; the
Constitution gives it because it was unlawful and groundless. No decision on the claim meets both, and between a law
and the Constitution nothing settles the pair. -/
theorem conflict : GenuineConflict noCompensation compensation := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩
  · intro c hc
    exact Bool.noConfusion (hc.1.symm.trans hc.2)
  · exact unsettled_of_rank_ne (by decide) id id

/-- The first reading not taken: an unlawful and groundless deprivation of liberty is always caused by the authority
alone, never by the person. -/
def noCompensationLawfulOnly : Norm Situation Conduct :=
  { noCompensation with scope := fun s => noCompensation.scope s ∧ ¬ UnlawfulAndGroundless s }

/-- Control: on that reading nothing collides. Against it: st. 3 follows st. 1 v) and st. 2, which are about unlawful and
groundless deprivation, and leaves neither out. -/
theorem no_collision_if_authority_sole_cause : ¬ GenuineConflict noCompensationLawfulOnly compensation :=
  fun ⟨_, hc, _⟩ => hc.1.1.2 hc.2.1.1.1

/-- The second reading not taken: 'zakonom utvrđena' covers compensation too, so the law may leave cases out. -/
def compensationAsLawProvides : Norm Situation Conduct :=
  { compensation with
    exceptions := [{ source := zkp "čl. 412 st. 3", holds := noCompensation.scope }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_law_sets_conditions : ¬ GenuineConflict noCompensation compensationAsLawProvides :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.Mem.head _) hc.1.1

end BihLaw.Findings.Bih3762CrossCheck
