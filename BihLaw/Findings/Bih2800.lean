import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2800: whoever stays in a place closed by an epidemic order (TK Zakon o javnom redu i miru čl. 3 st. 1): tač. 5, 150 to 1.500 KM (čl. 7 st. 1 tač. 3), against tač. 34, 100 to 500 KM (čl. 7 st. 1 tač. 4)

Formalized in MH-2848.

**The law**: Zakon o javnom redu i miru, Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21 (text in corpus/, amendments applied; no official consolidated text of the whole).
* čl. 3 st. 1: 'Prekršaj javnog reda i mira čini: … 5. ko ne postupi po naredbi ili rješenju organa vlasti kojim se zabranjuje pristup ili zadržavanje na određenom mjestu
  ili ometa ili omalovažava organe vlasti, … ili ko ne postupi na licu mjesta po određenom zakonitom zahtjevu njihovog službenog lica; … 34. ko ne postupi po naredbi
  nadležnog organa kojom se propisuju mjere za zaštitu stanovništva od zaraznih bolesti.'
* čl. 7 st. 1: 'Učinilac će biti kažnjen: … 3. za prekršaj iz člana 3. stav 1. od tačke 2. do 19., od tačke 25. do 28. i tačke 32. ovog zakona, novčanom
  kaznom od 150,00 do 1.500,00 KM. 4. za prekršaj iz članka 3. stavak 1. točka 34., novčanom kaznom od 100,00 do 500,00 KM.'
* čl. 8a: a fine of their own, for breaking the orders of tač. 34, for a legal person (500 to 2.000 KM), a responsible person, a shop owner and whoever runs
  the shop (200 to 1.000 KM).
* čl. 13a names the orders of both items side by side and only says when the police control them.

**The federal law**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25 ("ZP").
* čl. 2 st. 1 and 2: a misdemeanour is the breach of a regulation by an act it lays down as one. Čl. 12 st. 3 does not matter: one body made both items.
* čl. 19: in mitigating circumstances, without graver consequences, the fine may go below the least one laid down, not below the least of its kind (30 KM,
  čl. 22 st. 4).
* čl. 24 st. 1: where one or several acts are several misdemeanours, a fine is fixed for each.
* čl. 40 st. 2, 41: a person under 14 is not proceeded against, one of 14 or 15 is not fined.

**One misdemeanour or two.** Read as one: the witness breaks one command of one order by one act, staying in the place. Both items punish the same thing,
disobeying an order of the authorities, and differ only in which orders each reaches. Čl. 24 then has nothing to join and both ranges bound the one
fine. An inference: `no_collision_if_two` proves that nothing collides if they are two.

**Specialis.** The conditions cross. Tač. 5 also reaches orders made for other reasons, rulings, obstruction and requests of an official; tač. 34 also
reaches epidemic orders that bar nobody from a place (masks, distance). 'Mjere za zaštitu stanovništva od zaraznih bolesti' names one class and no list,
so it is compared whole. `settled_if_closures_apart` proves the other division: with the closures taken out of the class as a rule of their own, that rule
is the narrower one and tač. 34 prevails. No words of the law make that division or take epidemic orders out of tač. 5.

**What collides.** The ranges meet from 150 to 500 KM, so a court can honour both. What one item lets it impose the other forbids: 1.000 KM is within the range
of tač. 5 and above the ceiling of tač. 34. Each range is a power within it and a limit to it, as in BIH-0096; the theorem takes the power of tač. 5 and the limit
of tač. 34. The least fines differ too (150 and 100 KM), which matters for a misdemeanour order (ZP čl. 54 st. 2).

**Left out.** A reprimand (ZP čl. 27) needs circumstances that greatly lessen responsibility; the witness has none. A conditional sentence (čl. 25)
still fixes the fine.
-/

namespace BihLaw.Findings.Bih2800

/-- As what the natural person broke the order. -/
inductive Role where
  | visitor
  /-- 'imalac radnje'. -/
  | shopOwner
  /-- 'lice kome je povjereno vođenje radnje'. -/
  | shopManager
  /-- 'odgovorno lice u pravnom licu'. -/
  | responsiblePerson
  deriving Repr, DecidableEq

/-- Who issued the act. -/
inductive Issuer where
  | nobodyInAuthority
  /-- An 'organ vlasti' without the competence to issue it. -/
  | otherAuthority
  /-- The 'nadležni organ', itself an 'organ vlasti'. -/
  | competentAuthority
  deriving Repr, DecidableEq

/-- The act that was not obeyed. -/
structure Act where
  issuer : Issuer
  /-- A 'naredba'; otherwise a 'rješenje'. -/
  isOrder : Bool
  /-- It bars access to, or staying in, a certain place. -/
  barsPlace : Bool
  /-- It lays down measures to protect the population from infectious diseases. -/
  epidemicMeasure : Bool
  deriving Repr

/-- A misdemeanour court, or the body that issues a misdemeanour order, dealing with a natural person. -/
structure Situation where
  role : Role
  age : Nat
  act : Act
  /-- The person did not obey the act. -/
  disobeyed : Bool
  /-- The person did what the rest of tač. 5 describes: obstructed or belittled an authority or official on duty, or refused an official's lawful request. -/
  restOfItem5 : Bool
  /-- At fault, negligence being enough (ZP čl. 2 st. 2, 5). -/
  atFault : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool
  deriving Repr

/-- A fine in KM within a range; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article := article }

/-- The conditions of tač. 5 (quoted above), for a person who may be fined: an order or ruling of an authority that bars access to or staying in a place was
not obeyed, or the rest of the item is met. -/
def item5Scope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧
    ((s.act.issuer ≠ .nobodyInAuthority ∧ s.act.barsPlace = true ∧ s.disobeyed = true) ∨ s.restOfItem5 = true)

/-- The conditions of tač. 34 (quoted above), for a person who may be fined: an order of the competent authority that lays down measures against infectious
diseases was not obeyed. -/
def epidemicScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧
    s.act.issuer = .competentAuthority ∧ s.act.isOrder = true ∧ s.act.epidemicMeasure = true ∧ s.disobeyed = true

/-- čl. 8a (quoted above): a fine of their own for responsible persons, shop owners and those who run a shop who break an epidemic order. -/
def ownFine : Exception Situation :=
  { source := lawSource "čl. 8a"
    holds := fun s => s.role ≠ .visitor }

/-- Tač. 5 with čl. 7 st. 1 tač. 3, as a permission: 150 to 1500 KM. -/
def item5 : Norm Situation Nat :=
  { source := lawSource "čl. 3 st. 1 tač. 5, čl. 7 st. 1 tač. 3"
    scope := item5Scope
    deontic := .permission fun s fine => Within 150 1500 s.mitigated fine }

/-- Tač. 34 with čl. 7 st. 1 tač. 4, as a duty: 100 to 500 KM. -/
def epidemic : Norm Situation Nat :=
  { source := lawSource "čl. 3 st. 1 tač. 34, čl. 7 st. 1 tač. 4"
    scope := epidemicScope
    exceptions := [ownFine]
    deontic := .duty fun s fine => Within 100 500 s.mitigated fine }

/-- The competent authority closes the town park by an order against an epidemic; an adult visitor stays there. -/
def park : Situation :=
  { role := .visitor, age := 30, act := { issuer := .competentAuthority, isOrder := true, barsPlace := true, epidemicMeasure := true },
    disobeyed := true, restOfItem5 := false, atFault := true, mitigated := false }

/-- A bridge in danger of falling is closed by an order: tač. 5 alone. -/
def bridge : Situation :=
  { park with act := { issuer := .competentAuthority, isOrder := true, barsPlace := true, epidemicMeasure := false } }

/-- An order to wear a mask in shops: tač. 34 alone. -/
def mask : Situation :=
  { park with act := { issuer := .competentAuthority, isOrder := true, barsPlace := false, epidemicMeasure := true } }

theorem park_item5 : item5.applies park :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, Or.inl ⟨by decide, rfl, rfl⟩⟩

theorem park_epidemic : epidemic.applies park := by
  refine ⟨⟨by decide, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => simp [ownFine, park]
  | tail _ h => cases h

theorem item5_not_narrower : ¬ MoreSpecific item5 epidemic :=
  not_moreSpecific_of (t := bridge) ⟨by decide, rfl, Or.inl ⟨by decide, rfl, rfl⟩⟩ (fun h => Bool.noConfusion h.2.2.2.2.1)

theorem epidemic_not_narrower : ¬ MoreSpecific epidemic item5 :=
  not_moreSpecific_of (t := mask) ⟨by decide, rfl, rfl, rfl, rfl, rfl⟩
    (fun h => h.2.2.elim (fun h => Bool.noConfusion h.2.1) (fun h => Bool.noConfusion h))

/-- The witness in words: the competent authority closes the town park because of an epidemic and an adult stays there, without mitigating circumstances.
The order bars people from a place (tač. 5) and is a measure against an infectious disease (tač. 34). Tač. 5 allows a fine of 1.000 KM; tač. 34 allows none over 500 KM. -/
theorem conflict : GenuineConflict item5 epidemic :=
  ⟨park, ⟨park_item5, park_epidemic, 1000, by simp [Within, park], by simp [Within, park]⟩,
    unsettled_within_act_of_incomparable rfl item5_not_narrower epidemic_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Mitigation (ZP čl. 19) lowers a floor and lifts no ceiling: 1.000 KM stays above tač. 34. -/
theorem ceiling_despite_mitigation : ¬ Within 100 500 true 1000 := by simp [Within]

/-- The ranges meet: a fine of 200 KM honours both, so the finding is a power against a limit and not two duties. -/
theorem shared_fine (m : Bool) : Within 150 1500 m 200 ∧ Within 100 500 m 200 :=
  ⟨Or.inl (by decide), Or.inl (by decide)⟩

/-! ## The readings not taken -/

/-- Closures taken apart from the other epidemic measures, as a rule of their own. -/
def closures : Norm Situation Nat :=
  { epidemic with scope := fun s => epidemicScope s ∧ s.act.barsPlace = true }

/-- With closures compared apart, the epidemic rule is strictly narrower than tač. 5 and prevails: no finding. -/
theorem settled_if_closures_apart : Settled closures item5 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, Or.inl ⟨(by rw [h.1.2.2.1]; decide), h.2, h.1.2.2.2.2.2⟩⟩,
      bridge, ⟨by decide, rfl, Or.inl ⟨by decide, rfl, rfl⟩⟩, fun h => Bool.noConfusion h.1.2.2.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The misdemeanour a fine is fixed for, if there are two (ZP čl. 24 st. 1). -/
inductive Misdemeanour where
  | item5
  | epidemic
  deriving Repr, DecidableEq

structure FixedFine where
  forWhat : Misdemeanour
  amount : Nat

def item5Alone : Norm Situation FixedFine :=
  { source := item5.source, scope := item5Scope
    deontic := .permission fun s f => f.forWhat = .item5 ∧ Within 150 1500 s.mitigated f.amount }

def epidemicAlone : Norm Situation FixedFine :=
  { source := epidemic.source, scope := epidemicScope, exceptions := [ownFine]
    deontic := .duty fun s f => f.forWhat = .epidemic → Within 100 500 s.mitigated f.amount }

/-- If they are two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict item5Alone epidemicAlone :=
  fun ⟨_, ⟨_, _, _, hp, hd⟩, _⟩ => hd fun h => Misdemeanour.noConfusion (hp.1.symm.trans h)

end BihLaw.Findings.Bih2800
