import BihLaw.Defeasible

/-!
# BIH-2507, cross-check (MH-2706): a fine for the municipal service of social protection

Written from the articles, before the first module was opened.

* Zakon o materijalnoj podršci porodicama s djecom (52/22, 58/24) čl. 43 st. 1: 'Novčanom kaznom od 2.000,00 do 15.000,00 KM kaznit će se nadležni prvostepeni organ ako:
  … b) korisniku, protivno odredbama ovoga zakona, uskrati ili ograniči prava koja mu pripadaju'. St. 2 fines the responsible person in it besides.
* Čl. 22 st. 1 (and st. 2): at first instance decides 'nadležni centar za socijalni rad, odnosno opštinska služba socijalne zaštite'. So the body fined is one or the other.
* Zakon o prekršajima (63/14, 19/25) čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' Čl. 2 st. 6: 'Prekršaj mogu
  počiniti fizička i pravna lica.'
* **Who bears the fine.** Zakon o principima lokalne samouprave čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.' Zakon o osnovama socijalne zaštite čl. 3
  keeps apart the institutions, which 'imaju svojstvo pravnog lica' (st. 2; a centre for social work is one, čl. 48 st. 5), and the 'općinska služba za upravu' (st. 1),
  for which no provision says so. A fine for that service is a fine for the municipality. An inference: `conflict_if_service_stands_alone` proves the other answer,
  a body that is no person at all, which čl. 2 st. 6 leaves unpunishable.
* Conditions of liability: fault (čl. 2 st. 2, 3, 5), no limitation (čl. 50 tač. 2). Below the least fine the court may go in mitigating circumstances (čl. 19), not
  below 500 KM (čl. 22 st. 4); it may suspend the fine (čl. 25). A reprimand is excluded (čl. 27 st. 1: up to 3.000 KM). All are sanctions for one held liable
  (čl. 21 st. 1), so the model has them and the conflict needs no assumption on them.

**Priority.** Čl. 43 is of 52/22 (58/24 left it alone), later than čl. 10 (63/14). Čl. 113 st. 2 of the misdemeanour law applies that law where other laws in the
Federation are contrary to it. The conditions cross: čl. 43 also reaches centres, čl. 10 every misdemeanour of a municipality.
-/

namespace BihLaw.Findings.Bih2507CrossCheck

/-- Who committed the act charged. -/
inductive Offender where
  /-- A centre for social work, an institution with legal personality. -/
  | centre
  /-- The service of a municipality or city (čl. 22 st. 1). -/
  | municipalService
  /-- A municipality or city through another of its bodies. -/
  | otherMunicipalBody
  /-- A company or another legal person. -/
  | otherLegalPerson
  deriving DecidableEq

structure Case where
  offender : Offender
  /-- It denied or limited a beneficiary's rights contrary to the Law (čl. 43 st. 1 item b). -/
  rightsDenied : Bool
  /-- Another act a regulation makes a misdemeanour. -/
  otherMisdemeanour : Bool
  fault : Bool
  timeBarred : Bool
  /-- No graver consequences, and mitigating circumstances (čl. 19). -/
  mitigating : Bool

/-- The court's decision: the fine imposed or determined in a conditional sentence, or no liability. -/
inductive Decision where
  | fined (amount : Nat) (suspended : Bool)
  | notLiable

/-- Čl. 22: the 'nadležni prvostepeni organ'. -/
def Offender.FirstInstance (o : Offender) : Prop := o = .centre ∨ o = .municipalService

/-- The municipality or city answers for its own bodies: they are not persons apart from it. -/
def Offender.IsMunicipality (o : Offender) : Prop := o = .municipalService ∨ o = .otherMunicipalBody

def familySource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 43 st. 1 tač. b" }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Čl. 43 st. 1 item b with čl. 22: the first-instance body is fined 2.000 to 15.000 KM, mitigated no lower than 500 KM. -/
def fine : Norm Case Decision :=
  { source := familySource
    enacted := 20220709
    scope := fun s => s.offender.FirstInstance ∧ s.rightsDenied = true ∧ s.fault = true ∧ s.timeBarred = false
    deontic := .duty fun s d => ∃ n p, d = .fined n p ∧ n ≤ 15000 ∧ (2000 ≤ n ∨ (s.mitigating = true ∧ 500 ≤ n)) }

/-- Čl. 113 st. 2: 'drugi zakoni u Federaciji'. -/
def clause (src : Source) : Prop := src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- Čl. 10, for municipalities and cities: whatever the misdemeanour, they are not held liable. -/
def notLiable : Norm Case Decision :=
  { source := misdemeanourSource "čl. 10"
    enacted := 20140814
    scope := fun s => s.offender.IsMunicipality ∧ (s.rightsDenied = true ∨ s.otherMisdemeanour = true)
    overrides := clause
    deontic := .duty fun _ d => d = .notLiable }

/-- The social protection service of a municipality without a centre refuses a child the allowance that belongs to it, by negligence, last year. -/
def witness : Case := ⟨.municipalService, true, false, true, false, false⟩

/-- Later law against the clause on contrary laws: opposite ways, so nothing settles the pair. -/
theorem unsettled {a b : Norm Case Decision} (ha : a.source = familySource) (hb : b.source.act = "Zakon o prekršajima")
    (hj : b.source.jurisdiction = .fbih) (hr : b.source.rank = .law) (hda : a.enacted = 20220709) (hdb : b.enacted = 20140814)
    (ho : b.overrides = clause) : ¬ Settled a b ∧ ¬ Settled b a := by
  constructor
  · intro h
    refine h.2 .express (Or.inr ⟨?_, ?_, ?_⟩)
    · rw [ho, ha]; exact ⟨rfl, rfl, by decide⟩
    · unfold SameOrder; rw [hj, ha]; rfl
    · unfold SameRank; rw [hr, ha]; rfl
  · intro h
    refine h.2 .posterior ⟨?_, ?_, ?_, ?_, ?_⟩
    · unfold SameOrder; rw [hj, ha]; rfl
    · unfold SameRank; rw [hr, ha]; rfl
    · rw [ha, hb]; decide
    · rw [hdb]; decide
    · rw [hda, hdb]; decide

/-- **BIH-2507.** Čl. 43 orders a fine for the municipal service; čl. 10 has no municipality held liable. -/
theorem conflict : GenuineConflict fine notLiable := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl⟩, ?_⟩, unsettled rfl rfl rfl rfl rfl rfl rfl⟩
  intro d ⟨⟨n, p, hd, _⟩, hn⟩
  have h : Decision.fined n p = .notLiable := hd.symm.trans hn
  cases h

/-- Čl. 2 st. 6 on the other answer: the service is neither the municipality nor a person of its own, so it can commit no misdemeanour. -/
def onlyPersons : Norm Case Decision :=
  { source := misdemeanourSource "čl. 2 st. 6"
    enacted := 20140814
    scope := fun s => s.offender = .municipalService
    overrides := clause
    deontic := .duty fun _ d => d = .notLiable }

theorem conflict_if_service_stands_alone : GenuineConflict fine onlyPersons := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled rfl rfl rfl rfl rfl rfl rfl⟩
  intro d ⟨⟨n, p, hd, _⟩, hn⟩
  have h : Decision.fined n p = .notLiable := hd.symm.trans hn
  cases h

/-- Control: a centre for social work can be fined. -/
theorem no_collision_for_centre (s : Case) (h : s.offender = .centre) : ¬ Collide fine notLiable s := by
  intro hc
  rcases hc.2.1.1.1 with h' | h' <;> exact absurd (h.symm.trans h') (by decide)

/-- Reading not taken: čl. 43 means only bodies that can be liable, the centres. Its words name every first-instance body, and čl. 22 names the service. -/
theorem no_collision_if_only_centres (s : Case) :
    ¬ Collide { fine with scope := fun s => s.offender = .centre ∧ s.rightsDenied = true ∧ s.fault = true ∧ s.timeBarred = false } notLiable s := by
  intro hc
  rcases hc.2.1.1.1 with h' | h' <;> exact absurd (hc.1.1.1.symm.trans h') (by decide)

/-- Control: if čl. 113 st. 2 did not reach later laws, the later čl. 43 would prevail. -/
theorem settled_without_clause : Settled fine { notLiable with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 ⟨.municipalService, false, true, true, false, false⟩ ⟨Or.inl rfl, Or.inr rfl⟩).2.1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h

end BihLaw.Findings.Bih2507CrossCheck
