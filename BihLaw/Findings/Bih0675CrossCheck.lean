import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0675, cross-check (MH-1108)

Second formalization, written without reading `BihLaw.Findings.Bih0675` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text of the Закон о здравственој заштити Тузланског
кантона (Službene novine Tuzlanskog kantona 12/25, 2/26) in `corpus/`.

**The texts.**

* čl. 211 st. 1 tač. 1: "Новчаном казном од 10.000,00 КМ до 15.000,00 КМ биће кажњена за прекршај здравствена
  установа ако: 1) ускраћује лицима права из члана 19. овог закона;". The 25 items are alternatives: this rule is
  item 1 alone. st. 2 fines the responsible person for the same offence ("За прекршај из става (1)"), so it has a
  case under item 1 only if item 1 has one.
* čl. 19, whole ("Начело специјализованог приступа"): "Начело специјализованог приступа обезбјеђује се
  организовањем и развијањем посебних специјализованих клиничких, јавно-здравствених достигнућа и знања, те њиховом
  примјеном у пракси." It says how a principle of the system is secured. It names no person as holder of a right and
  no right.
* Where the act does give persons rights: čl. 3 st. 1 ("Свако лице има право на здравствену заштиту"), čl. 22
  ("Сваки грађанин има право …"), čl. 23 st. 2 ("Сваком пацијенту … гарантују се права на: …"). The parallel
  offence of the private practitioner cites the last one: čl. 215 st. 1 tač. 1 "лицима ускраћује права из члана 23.
  овог закона".

**The reading.** "права из члана 19." are rights that čl. 19 gives. A right is recorded with the article it comes
from, and a right comes from an article only if that article gives one (`Clan.dajePravo`, from the texts above). A
reading on which every principle of division III gives each person an individual right would keep the rule alive; it
is not taken, because čl. 19 speaks of organising and developing knowledge, of no person and of no claim, and the act
puts rights in its own division IV with the words 'право', 'права'.
-/

namespace BihLaw.Findings.Bih0675CrossCheck

open BihLaw

/-- An article a right can come from. -/
inductive Clan where
  /-- čl. 3 st. 1: "Свако лице има право на здравствену заштиту" -/
  | cl3
  /-- čl. 19: the principle of the specialised approach -/
  | cl19
  /-- čl. 22: "Сваки грађанин има право …" -/
  | cl22
  /-- čl. 23 st. 2: "Сваком пацијенту … гарантују се права на: …" -/
  | cl23
  /-- any other article (taken, conservatively, as one that may give a right) -/
  | drugi
  deriving DecidableEq, Repr

/-- The article's text gives a person a right. Only čl. 19 is `false`. -/
def Clan.dajePravo : Clan → Bool
  | .cl19 => false
  | _ => true

/-- A right of a person, with the article that gives it. -/
structure Pravo where
  izvor : Clan
  /-- a right comes from an article only if the article gives one -/
  osnov : izvor.dajePravo = true

/-- An actor and what it withholds. -/
structure Situation where
  /-- "здравствена установа" -/
  zdravstvenaUstanova : Bool
  /-- the right it withholds from a person ("ускраћује лицима права"), if any -/
  uskraceno : Option Pravo

/-- Whether the actor is fined, and how much (KM). -/
structure Kazna where
  iznos : Option Nat

/-- čl. 211 st. 1 tač. 1 with the offence's reference to article `k`. Conditions: a health institution; it withholds
from a person a right from article `k`. Consequence: a fine of 10.000 to 15.000 KM. -/
def prekrsaj (k : Clan) : Norm Situation Kazna :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Закон о здравственој заштити Тузланског кантона"
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26"
        article := "čl. 211 st. 1 tač. 1" }
    enacted := 20250821
    scope := fun s => s.zdravstvenaUstanova = true ∧ ∃ p, s.uskraceno = some p ∧ p.izvor = k
    deontic := .duty fun _ c => ∃ n, c.iznos = some n ∧ 10000 ≤ n ∧ n ≤ 15000 }

/-- The rule as printed. -/
def rule : Norm Situation Kazna := prekrsaj .cl19

/-- čl. 19 gives no person a right, so no health institution withholds a right from čl. 19: the offence has no
case. -/
theorem defect : DeadRule rule := by
  intro s ⟨_, p, _, hk⟩
  have h := p.osnov
  rw [hk] at h
  cases h

/-- Control: with the reference čl. 215 st. 1 tač. 1 has for private practitioners (čl. 23) the offence is live. -/
theorem repaired_live : ¬ DeadRule (prekrsaj .cl23) :=
  not_deadRule_of_scope (s := ⟨true, some ⟨.cl23, rfl⟩⟩) ⟨rfl, _, rfl, rfl⟩

end BihLaw.Findings.Bih0675CrossCheck
