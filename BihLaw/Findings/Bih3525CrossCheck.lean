import BihLaw.Defeasible

/-!
# BIH-3525, blind cross-check (MH-2548)

Independent second formalization, from the claim and the corpus text only: čl. 263 st. 1 and čl. 236 st. 1, each without the cases its
own graver paragraphs take.

One offence or two? The code does not say when one act is several offences (čl. 56 st. 1). Here one person deals once with one thing,
and both articles punish the same harm: that what an offence brought in is kept from being found and taken back. They are read as one
offence described twice; `no_conflict_if_two` is the other reading. Čl. 52 st. 1 binds the court to the range of the law.
-/

namespace BihLaw.Findings.Bih3525CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence. No prison: `months = 0`. -/
structure Sentence where
  months : Nat
  fine : Bool

/-- What the offender does with the property, besides hiding. -/
inductive Dealing where
  | buys
  | takesInPledge
  | acquiresOtherwise
  /-- 'protura': passes it on -/
  | passesOn
  | exchanges
  | holds
  | usesInBusiness
  | convertsOrTransfers
  | nothing
  deriving DecidableEq

/-- The property the act is about. -/
inductive Property where
  /-- a thing obtained by the offence -/
  | thing
  /-- a thing got for it by sale or exchange -/
  | thingGotForIt
  /-- a claim or another right obtained by the offence ('nematerijalna' property, čl. 123 st. 1 tač. 25): no thing -/
  | right
  deriving DecidableEq

/-- Whose law makes the earlier act an offence. -/
inductive EarlierOffence where
  /-- 'krivičnog djela propisanog zakonima Republike Srpske' -/
  | ofRsLaw
  /-- of the law of the state, the Federation, Brčko or another country -/
  | ofOtherLaw
  deriving DecidableEq

structure Situation where
  property : Property
  earlier : EarlierOffence
  /-- 'zna' that it was obtained by an offence -/
  knows : Bool
  dealing : Dealing
  /-- 'prikriva' the thing -/
  hidesThing : Bool
  /-- hides or tries to hide its 'prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo' -/
  hidesOrigin : Bool
  /-- Hiding the thing hides where it is ('lokaciju'). -/
  hidingThingHides : hidesThing = true → hidesOrigin = true
  /-- value in fening -/
  value : Nat
  /-- how many persons commit it -/
  persons : Nat
  /-- the offender also committed the earlier offence or took part in it (čl. 263 st. 2) -/
  tookPartInEarlier : Bool
  /-- the persons associated for laundering, or it serves to finance terrorism (čl. 263 st. 4) -/
  associatedOrTerrorism : Bool

/-- Two readings of čl. 263 st. 1. 'ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, …' closes the
list: either each act before it is enough alone, or all are ways of hiding. -/
inductive Reading where
  | eachActAlone
  | onlyHiding

/-- The act of čl. 263 st. 1: 'primi, zamijeni, drži, raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili
njihov prijenos ili na drugi način prikrije ili pokuša prikriti'. Buying, taking in pledge and acquiring are receiving; passing on is
disposing. -/
def LaunderingAct : Reading → Situation → Prop
  | .eachActAlone, s => s.dealing ≠ .nothing ∨ s.hidesOrigin = true
  | .onlyHiding, s => s.hidesOrigin = true

/-- The act of čl. 236 st. 1: 'prikriva, protura, kupuje, prima u zalogu ili na drugi način pribavlja'. -/
def ConcealmentAct (s : Situation) : Prop :=
  s.hidesThing = true ∨ s.dealing = .passesOn ∨ s.dealing = .buys ∨ s.dealing = .takesInPledge ∨
    s.dealing = .acquiresOtherwise ∨ s.dealing = .exchanges

/-- 'kaznom zatvora od jedne do pet godina i novčanom kaznom' -/
def LaunderingRange (c : Sentence) : Prop := 12 ≤ c.months ∧ c.months ≤ 60 ∧ c.fine = true

/-- 'novčanom kaznom ili kaznom zatvora do tri godine', prison from three months (čl. 46 st. 1). A fine beside prison is left open,
because čl. 44 st. 5 allows it for offences for gain. -/
def ConcealmentRange (c : Sentence) : Prop := (c.months = 0 ∧ c.fine = true) ∨ (3 ≤ c.months ∧ c.months ≤ 36)

/-- Čl. 263 st. 1: 'Ko novac ili drugu imovinu za koje zna da su pribavljeni izvršenjem krivičnog djela propisanog zakonima Republike
Srpske primi, … ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, …'. What was got for the thing is left
out ('pribavljeni izvršenjem krivičnog djela'); nothing here depends on it. St. 2, 3 (over 200.000 KM) and 4 take the graver cases. -/
def laundering (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 263 st. 1, čl. 52 st. 1"
  scope s := LaunderingAct r s ∧ s.property ≠ .thingGotForIt ∧ s.earlier = .ofRsLaw ∧ s.knows = true
  exceptions :=
    [{ source := kz "čl. 263 st. 2", holds := fun s => s.tookPartInEarlier = true },
     { source := kz "čl. 263 st. 3", holds := fun s => 20000000 < s.value },
     { source := kz "čl. 263 st. 4", holds := fun s => s.associatedOrTerrorism = true }]
  deontic := .permission fun _ c => LaunderingRange c

/-- Čl. 236 st. 1: 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobijeno prodajom ili zamjenom
prikriva, protura, kupuje, prima u zalogu ili na drugi način pribavlja'. St. 2 takes the cases of several persons (at least two,
čl. 123 st. 1 tač. 8) or a value over 10.000 KM. -/
def concealment : Norm Situation Sentence where
  source := kz "čl. 236 st. 1, čl. 52 st. 1"
  scope s := ConcealmentAct s ∧ s.property ≠ .right ∧ s.knows = true
  exceptions := [{ source := kz "čl. 236 st. 2", holds := fun s => 2 ≤ s.persons ∨ 1000000 < s.value }]
  deontic := .duty fun _ c => ConcealmentRange c

/-- One person buys a machine worth 5.000 KM, knowing that it was stolen in Republika Srpska, and hides it. -/
def witness : Situation :=
  { property := .thing, earlier := .ofRsLaw, knows := true, dealing := .buys, hidesThing := true, hidesOrigin := true
    hidingThingHides := fun _ => rfl, value := 500000, persons := 1, tookPartInEarlier := false, associatedOrTerrorism := false }

/-- On either reading the conditions cross: a claim is property and no thing (only čl. 263), and a thing from an offence of another
law falls under čl. 236 alone. Neither article speaks of the other. -/
theorem unsettled (r : Reading) :
    ¬ Settled (laundering r) concealment ∧ ¬ Settled concealment (laundering r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with property := .right })
      (by cases r <;> simp [laundering, LaunderingAct, witness]) (by simp [concealment, witness]))
    (not_moreSpecific_of (t := { witness with earlier := .ofOtherLaw })
      (by simp [concealment, ConcealmentAct, witness]) (by simp [laundering, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On both readings of the list in čl. 263 st. 1. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflictAt (laundering r) concealment witness := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨60, true⟩, ?_, ?_⟩, unsettled r⟩
  · cases r <;> simp [laundering, LaunderingAct, witness]
  · simp [laundering, witness]
  · simp [concealment, ConcealmentAct, witness]
  · simp [concealment, witness]
  · simp [LaunderingRange]
  · simp [ConcealmentRange]

/-- One person buys a stolen machine worth 5.000 KM, knowing it, and hides it: receiving property and hiding its location (čl. 263
st. 1), buying and hiding a thing (čl. 236 st. 1). Five years and a fine are within čl. 263 and above the ceiling of čl. 236. -/
theorem conflict : GenuineConflict (laundering .onlyHiding) concealment := ⟨witness, conflict_on_each_reading _⟩

/-- The two sentences, one for each offence, if the one act were two offences (čl. 56 st. 1: 'prethodno utvrditi kazne za svako od
tih djela'). -/
structure TwoSentences where
  laundering : Sentence
  concealment : Sentence

/-- Control: if the act were two offences, each range would bound its own sentence and nothing would collide. -/
theorem no_conflict_if_two (r : Reading) :
    ¬ GenuineConflict
      ({ source := (laundering r).source, scope := (laundering r).scope, exceptions := (laundering r).exceptions
         deontic := .duty fun _ c => LaunderingRange c.laundering } : Norm Situation TwoSentences)
      { source := concealment.source, scope := concealment.scope, exceptions := concealment.exceptions
        deontic := .duty fun _ c => ConcealmentRange c.concealment } := by
  intro ⟨_, hg⟩
  exact hg.1.2.2 ⟨⟨12, true⟩, ⟨3, true⟩⟩ (by simp [LaunderingRange, ConcealmentRange])

/-- Control: the crossing rests on words of the code. If čl. 263 also covered property from offences of other laws, and each act of its
list were enough alone, concealment would be strictly narrower and *lex specialis* would give it the case. The code writes
'propisanog zakonima Republike Srpske' in čl. 263 and not in čl. 236. -/
theorem settled_if_any_law :
    Settled concealment
      { laundering .eachActAlone with
        scope := fun s => LaunderingAct .eachActAlone s ∧ s.knows = true } := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨hact, _, hk⟩
    refine ⟨?_, hk⟩
    rcases hact with h | h | h | h | h | h
    · exact Or.inr (t.hidingThingHides h)
    all_goals exact Or.inl (by rw [h]; decide)
  · exact ⟨{ witness with property := .right }, by simp [LaunderingAct, witness], by simp [concealment, witness]⟩

end BihLaw.Findings.Bih3525CrossCheck
