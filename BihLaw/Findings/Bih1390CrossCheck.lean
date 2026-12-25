import BihLaw.Defeasible

/-!
# BIH-1390, cross-check (MH-1325)

Second formalization, written without reading `BihLaw.Findings.Bih1390` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1325 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(the cantonal law, ŽP) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 3 st. 1: "Struktura državnih službenika i namještenika u tijelima državne službe okvirno odražava nacionalnu strukturu stanovništva prema
posljednjem popisu stanovništva."

**The federal law.** Čl. 4 st. 1: in the bodies "Federacije, kantona, grada i općine" the constituent peoples and the others are proportionally represented. St. 2: "Kao ustavno načelo
proporcionalna zastupljenost bazirat će se na popisu stanovništva iz 1991.godine dok se Aneks 7. u potpunosti ne provede, izuzev u organima državne službe općina čiji su
pojedini dijelovi, prema Dejtonskom sporazumu i prema odlukama Visokog predstavnika, pripali drugom entitetu ili drugoj općini."

**Reading.** 'Okvirno odražava' loosens how closely the structure follows the population, not which census gives the population; 'bazirat će se na' fixes the census. The conduct
is the census on which the representation of the employees is based.

**Conditions.** The last census is not that of 1991 (`agree_while_1991_is_last`: until a later one the two agree); the body is not one of a divided municipality;
Annex 7 is not yet fully implemented. No text in the corpus says who finds that it is, so the condition is an open term and the theorem takes it as a
hypothesis.

**Priority.** Two legal orders. Neither law gives way to the other in this matter: FBiH čl. 79 orders the cantons to repeal their own laws on
the employment of employees, and the ŽP law has no clause on federal law. So no reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1390CrossCheck

open BihLaw

/-- The body of the civil service in which the person works. -/
inductive Body where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- The employees of one body, whose national structure is assessed. -/
structure Situation where
  body : Body
  /-- the body is one of Županija Posavska or of a municipality in it -/
  inPosavina : Bool
  /-- appointed by a decision to an employee's post -/
  appointedEmployee : Bool
  /-- does supplementary tasks of the basic activity or auxiliary tasks (ŽP čl. 1 st. 4, FBiH čl. 3 and 6) -/
  auxiliaryTasks : Bool
  /-- the body is one of a municipality parts of which went to the other entity or to another municipality -/
  dividedMunicipality : Bool
  /-- the year of the last population census -/
  lastCensus : Nat
  deriving DecidableEq, Repr

/-- The conduct: the year of the census on which the representation is based. -/
abbrev Census := Nat

/-- ŽP čl. 1 st. 1, 2 and 4: "tijela državne službe" are "županijska i općinska tijela uprave" of the canton; an employee is "osoba postavljena
rješenjem na radno mjesto namještenika …, koja obavlja dopunske i pomoćne poslove". -/
def Situation.CantonalEmployee (s : Situation) : Prop :=
  s.inPosavina = true ∧ (s.body = .cantonal ∨ s.body = .municipal) ∧ s.appointedEmployee = true ∧ s.auxiliaryTasks = true

/-- FBiH čl. 1 and 3: the administrative bodies "Federacije …, kantona, grada i općina", so every value of `Body`; employees are those who do
the tasks of the list of čl. 6 (supplementary and auxiliary tasks). -/
def Situation.FederalLawEmployee (s : Situation) : Prop :=
  s.auxiliaryTasks = true

/-- FBiH čl. 4 st. 2: Annex 7 of the peace agreement (refugees and displaced persons) is not fully implemented. -/
def annex7NotImplemented : OpenTerm Situation where
  term := "dok se Aneks 7. u potpunosti ne provede"
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 4 st. 2" }
  decidedBy := "the authority applying the rule and, on review, the court: the law names no body"
  why := "whether the return of refugees and displaced persons under Annex 7 is fully implemented is an assessment no text in the corpus fixes"

/-- ŽP čl. 3 st. 1: the structure of the employees follows the population by the last census. -/
def byLastCensus : Norm Situation Census where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
      gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
      article := "čl. 3 st. 1" }
  enacted := 20131128
  scope s := s.CantonalEmployee
  deontic := .duty fun s c => c = s.lastCensus

/-- FBiH čl. 4 st. 2: until Annex 7 is fully implemented, by the census of 1991; not in the bodies of divided municipalities. -/
def by1991Census : Norm Situation Census where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 4 st. 2" }
  enacted := 20050816
  scope s := s.FederalLawEmployee ∧ annex7NotImplemented.Holds s
  exceptions :=
    [{ source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 4 st. 2" }
       holds := fun s => s.body = .municipal ∧ s.dividedMunicipality = true }]
  deontic := .duty fun _ c => c = 1991

/-- Every body of Posavina, but one of a divided municipality, is a case once a later census than that of 1991 is the last. -/
theorem conflict_at (s : Situation) (h : s.CantonalEmployee) (hd : ¬ (s.body = .municipal ∧ s.dividedMunicipality = true))
    (hl : s.lastCensus ≠ 1991) (ht : Determined [annex7NotImplemented] s) : GenuineConflictAt byLastCensus by1991Census s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.2.2.2, ht _ (List.Mem.head _)⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [byLastCensus, by1991Census]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [by1991Census, List.mem_singleton] at he
    subst he
    exact hd
  · intro c ⟨h1, h2⟩
    have h1 : c = s.lastCensus := h1
    have h2 : c = 1991 := h2
    exact hl (h1.symm.trans h2)

/-- While the census of 1991 was the last, the two agreed. -/
theorem agree_while_1991_is_last (s : Situation) (h : s.lastCensus = 1991) :
    ¬ Deontic.Clash byLastCensus.deontic by1991Census.deontic s := by
  intro hc
  exact hc 1991 ⟨h.symm, rfl⟩

/-- The employees of a cantonal ministry in Posavina, the last census being that of 2013. -/
def witness : Situation :=
  { body := .cantonal, inPosavina := true, appointedEmployee := true, auxiliaryTasks := true, dividedMunicipality := false, lastCensus := 2013 }

/-- If Annex 7 is not fully implemented, the one law bases the national structure of the witness body's employees on the census of 2013, the other on that of 1991. -/
theorem conflict (ht : Determined [annex7NotImplemented] witness) : GenuineConflict byLastCensus by1991Census :=
  ⟨witness, conflict_at witness (by simp [Situation.CantonalEmployee, witness]) (by simp [witness]) (by decide) ht⟩

/-! ### Added after the comparison with the first module

The first module takes as conduct the target share of one people among the employees, and 'okvirno odražava' as leaving room around its share in
the last census. The same clash in those terms, for any width of that room. -/

/-- The share of one people, per mille of the population, by the two censuses. -/
structure Shares where
  share1991 : Nat
  shareLast : Nat
  deriving DecidableEq, Repr

/-- `t` departs from `q` by at most `k`. -/
def Within (k t q : Nat) : Prop := t ≤ q + k ∧ q ≤ t + k

/-- Where a people's shares in the two censuses are further apart than the room `k` that 'okvirno' leaves, no target share both follows the
census of 1991 and roughly reflects the last one. -/
theorem composition_conflict (k : Nat) (p : Shares) (h : ¬ Within k p.share1991 p.shareLast) (t : Nat) :
    ¬ (Within k t p.shareLast ∧ t = p.share1991) :=
  fun ⟨hw, he⟩ => h (he ▸ hw)

/-- Where they are not further apart, the 1991 share meets both. -/
theorem composition_agree (k : Nat) (p : Shares) (h : Within k p.share1991 p.shareLast) :
    ∃ t, Within k t p.shareLast ∧ t = p.share1991 :=
  ⟨p.share1991, h, rfl⟩

end BihLaw.Findings.Bih1390CrossCheck
