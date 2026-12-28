import BihLaw.Defeasible

/-!
# BIH-2595, second formalization (MH-2753)

Written from the claim and the articles in `corpus/`, before the first module was opened.

A municipal administrative service decides at first instance on the rights of civilian victims of war. It denies a
beneficiary a right the law gives them. Čl. 53 st. 1 tač. a of the law on civilian victims of war has the 'nadležni
općinski organ' fined for the misdemeanour. The service is an organ of the municipality and no person in law, so the
one who would answer is the municipality, and čl. 10 of the misdemeanour law says that a municipality cannot.
-/

namespace BihLaw.Findings.Bih2595CrossCheck

/-- Who can answer for a misdemeanour. The first five are those čl. 10 of the misdemeanour law names. -/
inductive Person where
  | federation | canton | city | municipality | localCommunity
  | otherLegalPerson | naturalPerson
  deriving DecidableEq

/-- Who did the act. Čl. 12 st. 6 of the law on civilian victims of war: "centar za socijalni rad ili nadležna
općinska služba za upravu (u daljnjem tekstu: nadležni općinski organ)". A centre may or may not be a legal person of
its own; `other p` is anyone else, for whom čl. 53 st. 1 is not written. -/
inductive Actor where
  | municipalService
  | centre (ownLegalPerson : Bool)
  | other (p : Person)
  deriving DecidableEq

/-- A case before the court that decides on a misdemeanour. -/
structure Case where
  actor : Actor
  /-- the person denied is a 'korisnik' to whom the right belongs under the law -/
  rightBelongs : Bool
  /-- 'uskrati ili ograniči prava' -/
  deniedOrRestricted : Bool
  /-- 'protivno odredbama ovog zakona' -/
  contraryToLaw : Bool
  /-- fault; negligence is enough (Zakon o prekršajima čl. 2 st. 2, 3 and 5) -/
  culpable : Bool
  /-- day of the act, `YYYYMMDD` -/
  day : Nat
  /-- limitation has run (Zakon o prekršajima čl. 50) -/
  barred : Bool
  /-- circumstances that let the court go below the least fine or leave the penalty out (čl. 19, 77 st. 4) -/
  milder : Bool

/-- Who answers for the act of an actor. A misdemeanour can be committed by natural and legal persons (Zakon o
prekršajima čl. 2 st. 6: "Prekršaj mogu počiniti fizička i pravna lica"). A municipal service is the municipality's organ
(Zakon o organizaciji organa uprave čl. 49 st. 1: "Općinski organi uprave su općinske službe za upravu"), and the legal
person is the unit of local self-government (Zakon o principima lokalne samouprave čl. 6: "Jedinica lokalne samouprave
ima svojstvo pravnog lica"). -/
def answers : Actor → Person
  | .municipalService => .municipality
  | .centre true => .otherLegalPerson
  | .centre false => .municipality
  | .other p => p

/-- Čl. 10: "Federacija, kanton, grad, općina i mjesne zajednice". -/
def Excluded : Person → Prop
  | .federation | .canton | .city | .municipality | .localCommunity => True
  | .otherLegalPerson | .naturalPerson => False

/-- The 'nadležni općinski organ' of čl. 12 st. 6. -/
def CompetentOrgan : Actor → Prop
  | .municipalService | .centre _ => True
  | .other _ => False

/-- What the court decides about the person who answers. -/
structure Ruling where
  heldLiable : Bool
  /-- fine in fening; 0 when none -/
  fine : Nat

def victimsAct : String := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
def misdemeanourAct : String := "Zakon o prekršajima"

/-- Čl. 53 st. 1 tač. a: "Novčanom kaznom od 2.000,00 KM do 10.000,00 KM kaznit će se za prekršaj nadležni općinski
organ ako: a) korisniku, protivno odredbama ovog zakona, uskrati ili ograniči prava koja mu pripadaju". The conditions
of every misdemeanour (fault, no limitation) are added. In force 17. 8. 2023, applied from 1. 1. 2024 (čl. 58). To fine
someone for a misdemeanour is to hold them liable for it; the least fine binds where nothing allows a milder one. -/
def fineOrgan : Norm Case Ruling where
  source := {
    jurisdiction := .fbih, rank := .law, act := victimsAct
    gazette := "Službene novine Federacije BiH 60/23", article := "čl. 53 st. 1 tač. a, čl. 12 st. 6" }
  enacted := 20230817
  scope := fun s => CompetentOrgan s.actor ∧ s.rightBelongs = true ∧ s.deniedOrRestricted = true ∧
    s.contraryToLaw = true ∧ s.culpable = true ∧ 20240101 ≤ s.day ∧ s.barred = false
  deontic := .duty fun s r => r.heldLiable = true ∧ r.fine ≤ 1000000 ∧ (s.milder = false → 200000 ≤ r.fine)

/-- Čl. 10: "Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice." It covers every
misdemeanour and has no exception. Sanctions are for a person liable for a misdemeanour (čl. 21 st. 1). In force
14. 8. 2014. Čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
ovaj zakon", hence `overrides`. -/
def notLiable : Norm Case Ruling where
  source := {
    jurisdiction := .fbih, rank := .law, act := misdemeanourAct
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 10, čl. 2 st. 6, čl. 113 st. 2" }
  enacted := 20140814
  scope := fun s => Excluded (answers s.actor) ∧ 20140814 ≤ s.day
  overrides := fun src => src.act ≠ misdemeanourAct
  deontic := .duty fun _ r => r.heldLiable = false ∧ r.fine = 0

/-- A municipal service refuses, against the law and through its own fault, a personal disability allowance that belongs
to a civilian victim of war, on 1 March 2025. -/
def witness : Case where
  actor := .municipalService
  rightBelongs := true
  deniedOrRestricted := true
  contraryToLaw := true
  culpable := true
  day := 20250301
  barred := false
  milder := false

theorem clash (s : Case) : Deontic.Clash fineOrgan.deontic notLiable.deontic s := by
  intro r ⟨h, g⟩
  have h1 := h.1
  rw [g.1] at h1
  cases h1

/-- The later law points to the fine, the clause of čl. 113 st. 2 to čl. 10. -/
theorem later : PrevailsBy .posterior fineOrgan notLiable := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> decide

theorem clause : PrevailsBy .express notLiable fineOrgan := by
  refine Or.inr ⟨?_, rfl, rfl⟩
  show victimsAct ≠ misdemeanourAct
  decide

theorem unsettled : ¬ Settled fineOrgan notLiable ∧ ¬ Settled notLiable fineOrgan :=
  ⟨fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- **The conflict.** The service that wrongly denied the allowance is the 'nadležni općinski organ' (čl. 12 st. 6), so
the court must hold it liable and fine it at least 2.000 KM; the one who answers for it is the municipality, which čl. 10
says cannot be liable. The later law and the clause of the earlier one point opposite ways. -/
theorem conflict : GenuineConflict fineOrgan notLiable := by
  refine ⟨witness, ⟨?_, ?_, clash witness⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl, rfl, by decide, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, by decide⟩

/-- Mitigation does not help: a milder fine also needs liability. -/
theorem conflict_with_mitigation : GenuineConflictAt fineOrgan notLiable { witness with milder := true } := by
  refine ⟨⟨?_, ?_, clash _⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl, rfl, by decide, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, by decide⟩

/-! ## Controls -/

/-- A centre for social work that is a legal person of its own can be fined: nothing collides. -/
theorem no_collision_for_centre (s : Case) (h : s.actor = .centre true) : ¬ Collide fineOrgan notLiable s := by
  intro ⟨_, hb, _⟩
  have := hb.1.1
  rw [h] at this
  exact this

/-- Neither rule is the special one: čl. 10 covers other misdemeanours, čl. 53 also centres that are legal persons. -/
theorem scopes_cross : ¬ MoreSpecific fineOrgan notLiable ∧ ¬ MoreSpecific notLiable fineOrgan := by
  constructor
  · exact not_moreSpecific_of (t := { witness with actor := .centre true })
      ⟨trivial, rfl, rfl, rfl, rfl, by decide, rfl⟩ (fun h => h.1)
  · exact not_moreSpecific_of (t := { witness with actor := .other .canton })
      ⟨trivial, by decide⟩ (fun h => h.1)

/-- The other reading: čl. 53 makes the organ itself answer, apart from the municipality, and čl. 10, which does not
name organs, leaves it alone. -/
def notLiableByName : Norm Case Ruling :=
  { notLiable with
    scope := fun s => (∃ p, s.actor = .other p ∧ Excluded p) ∧ 20140814 ≤ s.day }

/-- On that reading nothing collides. -/
theorem no_collision_if_organ_answers_itself (s : Case) : ¬ Collide fineOrgan notLiableByName s := by
  intro ⟨ha, hb, _⟩
  obtain ⟨⟨p, hp, _⟩, _⟩ := hb.1
  have := ha.1.1
  rw [hp] at this
  exact this

/-- Without the clause of čl. 113 st. 2 the later law would prevail. -/
theorem settled_without_clause : Settled fineOrgan { notLiable with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact scopes_cross.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

end BihLaw.Findings.Bih2595CrossCheck
