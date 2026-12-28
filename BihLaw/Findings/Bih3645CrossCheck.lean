import BihLaw.Defeasible

/-!
# BIH-3645, blind cross-check (MH-2723)

Independent second formalization, from the claim and the corpus text only. Čl. 265 st. 1 punishes whoever receives, holds or conceals property known
to come from an offence; čl. 294 st. 1 whoever buys, conceals or sells a thing known to come from an offence.

Two questions of reading decide which rule is the narrower one, and the text settles neither with certainty:

* `Laundering`: whether each act of čl. 265 st. 1 is enough alone, or 'ili na drugi način prikrije … njihovu prirodu, izvor, lokaciju …' makes the
  acts named before it ways of concealing.
* `Substitute`: whether what was got for the stolen thing by sale or exchange, which čl. 294 names, is also property 'pribavljeni
  počinjenjem krivičnog djela' in čl. 265. St. 2 and 5 call that property 'imovinska korist', which by čl. 2 st. 24 also comes from an
  offence 'indirektno': a reason to say yes.

The witness falls under both articles on every reading; whether the collision is settled depends on them.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month. The code has no clause that orders these articles.
-/

namespace BihLaw.Findings.Bih3645CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- When an act with the property is money laundering (čl. 265 st. 1). -/
inductive Laundering where
  | anyAct
  | concealmentOnly
  deriving DecidableEq

/-- Whether what was got for the thing counts as obtained by the offence in čl. 265 st. 1. -/
inductive Substitute where
  | covered
  | notCovered
  deriving DecidableEq

/-- What is dealt with. -/
inductive Object where
  /-- a thing obtained by an offence -/
  | thing
  /-- what was got for that thing by sale or exchange -/
  | substitute
  /-- money or a right obtained by an offence, no thing in the sense of čl. 294 -/
  | otherProperty
  deriving DecidableEq

/-- One person's dealing with one object that comes from an offence. -/
structure Situation where
  object : Object
  /-- 'za koju zna da je pribavljena krivičnim djelom' -/
  knows : Bool
  /-- 'kupi, primi u zalog ili na drugi način pribavi' -/
  acquires : Bool
  /-- 'proda' -/
  sells : Bool
  /-- hides it, and so its location or origin -/
  conceals : Bool
  /-- only holds or uses it (čl. 265 alone) -/
  holdsOrUses : Bool
  /-- took part in the first offence (čl. 265 st. 2) -/
  tookPart : Bool
  /-- 'velike vrijednosti' (čl. 265 st. 3) or several persons joined together (čl. 265 st. 4) -/
  graverLaundering : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- A main penalty: a fine, or prison in months. -/
inductive Penalty where
  | fine
  | prison (months : Nat)

/-- The acts of čl. 265 st. 1 on each reading. -/
def Laundering.act : Laundering → Situation → Prop
  | .anyAct, s => s.acquires = true ∨ s.sells = true ∨ s.conceals = true ∨ s.holdsOrUses = true
  | .concealmentOnly, s => s.conceals = true

/-- Čl. 265 st. 1: 'Ko novac ili drugu imovinu za koju zna da su pribavljeni počinjenjem krivičnog djela, direktno ili indirektno primi, zamijeni, drži,
raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti njihovu
prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo, kaznit će se kaznom zatvora u trajanju od šest mjeseci do pet
godina.' No fine is laid down as the main penalty, also not in mitigation (čl. 51 st. 1 e). -/
def laundering (l : Laundering) (u : Substitute) : Norm Situation Penalty where
  source := kz "čl. 265 st. 1, čl. 2 st. 25, čl. 49 st. 1"
  scope s := s.knows = true ∧ l.act s ∧ (s.object = .substitute → u = .covered)
  exceptions :=
    [{ source := kz "čl. 265 st. 2", holds := fun s => s.tookPart = true },
     { source := kz "čl. 265 st. 3, 4", holds := fun s => s.graverLaundering = true }]
  deontic := .duty fun s c => match c with
    | .fine => False
    | .prison p => InRange s.mitigating 6 60 p

/-- Čl. 294 st. 1: 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobijeno prodajom ili zamjenom, kupi, primi u zalog ili
na drugi način pribavi, prikrije ili proda, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' -/
def concealment : Norm Situation Penalty where
  source := kz "čl. 294 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.knows = true ∧ s.object ≠ .otherProperty ∧ (s.acquires = true ∨ s.conceals = true ∨ s.sells = true)
  deontic := .permission fun _ c => match c with
    | .fine => True
    | .prison p => 1 ≤ p ∧ p ≤ 36

/-- Someone buys a bicycle they know to be stolen and hides it in their cellar. -/
def witness : Situation :=
  { object := .thing, knows := true, acquires := true, sells := false, conceals := true, holdsOrUses := false, tookPart := false
    graverLaundering := false, mitigating := false }

/-- Buys it and rides it openly. -/
def openPurchase : Situation := { witness with conceals := false }
/-- Hides money or a claim that comes from an offence. -/
def otherMoney : Situation := { witness with object := .otherProperty }
/-- Buys and hides what the thief got for the stolen bicycle. -/
def exchanged : Situation := { witness with object := .substitute }

/-- On every reading both rules govern the witness, and a fine is allowed by čl. 294 and forbidden by čl. 265. -/
theorem collision (l : Laundering) (u : Substitute) : Collide concealment (laundering l u) witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .fine, ?_, ?_⟩
  · simp [concealment, witness]
  · simp [concealment]
  · cases l <;> simp [laundering, Laundering.act, witness]
  · simp [laundering, witness]
  · trivial
  · exact fun h => h

/-- If the acts of čl. 265 are ways of concealing, or what was got for the thing is outside čl. 265, the conditions cross and the
conflict is genuine: the bicycle bought and hidden. -/
theorem conflict (l : Laundering) (u : Substitute) (h : l = .concealmentOnly ∨ u = .notCovered) :
    GenuineConflict concealment (laundering l u) := by
  refine ⟨witness, collision l u, unsettled_within_act_of_incomparable rfl ?_
    (not_moreSpecific_of (t := otherMoney) (by cases l <;> simp [laundering, Laundering.act, otherMoney, witness])
      (by simp [concealment, otherMoney, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rcases h with rfl | rfl
  · exact not_moreSpecific_of (t := openPurchase) (by simp [concealment, openPurchase, witness])
      (by simp [laundering, Laundering.act, openPurchase, witness])
  · exact not_moreSpecific_of (t := exchanged) (by simp [concealment, exchanged, witness])
      (by simp [laundering, exchanged, witness])

/-- The other reading: if each act of čl. 265 is enough and it also covers what was got for the thing, every case of čl. 294 is a case of
čl. 265 st. 1. Then čl. 294 is the special rule and prevails, and there is no defect. -/
theorem settled_if_wide : Settled concealment (laundering .anyAct .covered) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      rintro t ⟨hk, _, ha⟩
      refine ⟨hk, ?_, fun _ => rfl⟩
      rcases ha with h | h | h
      · exact Or.inl h
      · exact Or.inr (Or.inr (Or.inl h))
      · exact Or.inr (Or.inl h),
     otherMoney, by simp [laundering, Laundering.act, otherMoney, witness], by simp [concealment, otherMoney, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3645CrossCheck
