import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0096, cross-check (MH-337)

Second formalization, written without reading `BihLaw.Findings.Bih0096` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-bankama/` (27/17 with 22/25 and 59/26 applied by the project; the penal
articles čl. 240–247 are as published in 27/17, no amendment touches them).

**The texts** (Zakon o bankama, Službene novine Federacije BiH 27/17, 22/25, 59/26).

* čl. 243 (Prekršaji drugih lica) st. 1: "Novčanom kaznom od 10.000,00 KM do 50.000,00 KM kaznit će
  se za prekršaj drugo pravno lice ako: … d) stekne dionice banke na način suprotno odredbi člana 29.
  st. (1), (2) i (5) ovog zakona; … f) ne postupi po nalogu Agencije iz člana 37. stava (1) ovog
  zakona; …" (points a to m).
* čl. 243 st. 2: "Za prekršaje iz stava (1) ovog člana kaznit će se odgovorno lice iz pravnog lica
  novčanom kaznom od 2.000,00 KM do 10.000,00 KM."
* čl. 246 (Prekršaji dioničara) st. 1: "Za prekršaj kaznit će se dioničar banke koji je pravno lice
  ako stekne dionice banke ili postupi suprotno odredbi člana 29. st. (1), (2) i (5) ovog zakona ili
  ako ne postupi po nalogu Agencije iz člana 37. st. (1) i (2) ovog zakona novčanom kaznom od
  10.000,00 KM do 50.000,00 KM."
* čl. 246 st. 2: "Za prekršaj kaznit će se odgovorno lice pravnog lica koji počini prekršaj iz stava
  (1) ovoga člana novčanom kaznom od 1.000,00 KM do 5.000,00 KM."
* čl. 29 st. (2): "Lice koje ima kvalificirano učešće u banci dužno je dobiti prethodnu saglasnost
  Agencije i za svako dalјnje posredno ili neposredno sticanje dionica banke na osnovu kojih stiče
  jednako ili više od 20%, 30%, odnosno 50% učešća u kapitalu odnosno glasačkim pravima u banci."

**The collision.** A leasing company (a legal person, not a bank) holds 12% of a bank's shares, a
qualified holding (čl. 2 tač. i: 10% or more). Without the Agency's prior consent it buys further
shares and reaches 25%, contrary to čl. 29 st. 2. It is a "drugo pravno lice" that "stekne dionice
banke na način suprotno odredbi člana 29." (čl. 243 st. 1 tač. d) and a "dioničar banke koji je
pravno lice" that "stekne dionice banke … suprotno odredbi člana 29." (čl. 246 st. 1). Its responsible
person must be fined 2 000 to 10 000 KM under čl. 243 st. 2, and may be fined 1 000 to 5 000 KM under
čl. 246 st. 2. A fine of 1 000 KM is lawful under čl. 246 st. 2 and below the minimum of čl. 243 st. 2
(`conflict`); a fine of 8 000 KM is lawful under čl. 243 st. 2 and above the maximum of čl. 246 st. 2
(`conflict_upper`). The ranges overlap (2 000 to 5 000), so no fine is forbidden by both; it is a
permission against a duty, not two duties.

**Readings.**

* *Fines as norms.* "kaznit će se … novčanom kaznom od X do Y" obliges the body that fines (the
  misdemeanour court, or the Agency by a misdemeanour warrant) to keep the fine within X to Y, and
  allows any fine in that range. Each article is therefore written once as a duty and once as a
  permission. Mitigation below the minimum under the general misdemeanour law (Zakon o prekršajima
  FBiH) is not in `corpus/` and is not modelled; it would apply to both articles alike.
* *"drugo pravno lice".* čl. 240 to 242 fine the bank, banks of RS and Brčko District, and the members
  of the bank's management and supervisory board; čl. 243 is headed "Prekršaji drugih lica" and its
  st. 1 covers acts only a non-bank can commit (tač. a: using the word "banka"; tač. b: taking
  deposits). It is read as a legal person other than a bank (`bank = false`). The witness is not a
  bank, so the theorem holds whether or not a bank that acquires another bank's shares is also a
  "drugo pravno lice".
* *"dioničar banke".* The witness already holds 12%, so it is a shareholder before and after the
  acquisition; the theorem does not depend on whether a first acquirer counts as a "dioničar".
* *čl. 246 st. 1 "stekne dionice banke ili postupi suprotno odredbi člana 29."* Read as "acquires
  bank shares, or otherwise acts, contrary to čl. 29 st. 1, 2 and 5" (any acquisition being an
  offence would make no sense; st. 3 says "na način suprotan"). The second limb takes in conduct
  that is no acquisition, such as selling a qualified holding without notifying the Agency first
  (čl. 29 st. 5) (`otherBreach29`); čl. 243 st. 1 tač. d covers acquisitions only.
* *No reconciling rule.* Both are provisions of one act, so *posterior* does not apply; neither
  says it prevails or yields. *Specialis* needs one article's conditions to be strictly narrower,
  and they cross: čl. 243 reaches legal persons that are not shareholders and its other points a to
  m (e.g. tač. a, a non-shareholder using the word "banka"); čl. 246 reaches a shareholder's sale
  without notice (čl. 29 st. 5), an order under čl. 37 st. (2), and shareholders that are banks.
  So `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0096CrossCheck

open BihLaw

/-- The person fined, and the legal person and offence the fine is for. -/
structure Situation where
  /-- the person fined is a responsible person ("odgovorno lice") of the legal person -/
  responsiblePerson : Bool
  /-- the offender is a legal person -/
  legalPerson : Bool
  /-- the legal person is a bank (banks are fined under čl. 240 and 241) -/
  bank : Bool
  /-- the legal person is a shareholder of the bank ("dioničar banke") -/
  shareholder : Bool
  /-- it acquired the bank's shares contrary to čl. 29 st. 1, 2 or 5 -/
  acquiredContrary29 : Bool
  /-- it otherwise acted contrary to čl. 29 st. 1, 2 or 5, without an acquisition (e.g. a sale of a
  qualified holding without notifying the Agency first, st. 5) -/
  otherBreach29 : Bool
  /-- it did not comply with an order of the Agency under čl. 37 st. (1) -/
  breach37st1 : Bool
  /-- it did not comply with an order of the Agency under čl. 37 st. (2) -/
  breach37st2 : Bool
  /-- it committed another offence of čl. 243 st. 1 (points a to c, e and g to m) -/
  other243 : Bool
  deriving Repr, DecidableEq

/-- The fine imposed on the responsible person. -/
structure Conduct where
  /-- in KM -/
  fineKM : Nat
  deriving Repr, DecidableEq

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- In force on the eighth day after publication in 27/17 (12 April 2017), čl. 254. -/
def enactedZoB : Nat := 20170420

/-- čl. 243 st. 2 with st. 1: "Za prekršaje iz stava (1) ovog člana kaznit će se odgovorno lice iz
pravnog lica …", where st. 1 covers a "drugo pravno lice" that commits any of points a to m (tač. d:
"stekne dionice banke na način suprotno odredbi člana 29. st. (1), (2) i (5)"; tač. f: "ne postupi po
nalogu Agencije iz člana 37. stava (1)"). -/
def scope243 (s : Situation) : Prop :=
  s.responsiblePerson = true ∧ s.legalPerson = true ∧ s.bank = false ∧
    (s.acquiredContrary29 = true ∨ s.breach37st1 = true ∨ s.other243 = true)

/-- čl. 246 st. 2 with st. 1: "odgovorno lice pravnog lica koji počini prekršaj iz stava (1)", where
st. 1 covers a "dioničar banke koji je pravno lice" that "stekne dionice banke ili postupi suprotno
odredbi člana 29. st. (1), (2) i (5) … ili … ne postupi po nalogu Agencije iz člana 37. st. (1) i
(2)". -/
def scope246 (s : Situation) : Prop :=
  s.responsiblePerson = true ∧ s.legalPerson = true ∧ s.shareholder = true ∧
    (s.acquiredContrary29 = true ∨ s.otherBreach29 = true ∨ s.breach37st1 = true ∨
      s.breach37st2 = true)

/-- čl. 243 st. 2 as a duty: "novčanom kaznom od 2.000,00 KM do 10.000,00 KM". -/
def duty243 : Norm Situation Conduct :=
  { source := zob "čl. 243 st. 2 (st. 1 tač. d)", enacted := enactedZoB, scope := scope243,
    deontic := .duty fun _ c => 2000 ≤ c.fineKM ∧ c.fineKM ≤ 10000 }

/-- čl. 243 st. 2 as a permission: any fine from 2 000 to 10 000 KM is lawful. -/
def allow243 : Norm Situation Conduct :=
  { source := zob "čl. 243 st. 2 (st. 1 tač. d)", enacted := enactedZoB, scope := scope243,
    deontic := .permission fun _ c => 2000 ≤ c.fineKM ∧ c.fineKM ≤ 10000 }

/-- čl. 246 st. 2 as a duty: "novčanom kaznom od 1.000,00 KM do 5.000,00 KM". -/
def duty246 : Norm Situation Conduct :=
  { source := zob "čl. 246 st. 2 (st. 1)", enacted := enactedZoB, scope := scope246,
    deontic := .duty fun _ c => 1000 ≤ c.fineKM ∧ c.fineKM ≤ 5000 }

/-- čl. 246 st. 2 as a permission: any fine from 1 000 to 5 000 KM is lawful. -/
def allow246 : Norm Situation Conduct :=
  { source := zob "čl. 246 st. 2 (st. 1)", enacted := enactedZoB, scope := scope246,
    deontic := .permission fun _ c => 1000 ≤ c.fineKM ∧ c.fineKM ≤ 5000 }

/-- The responsible person of a non-bank legal person holding 12% of a bank that, without the
Agency's prior consent, acquires shares up to 25% (čl. 29 st. 2). -/
def witness : Situation :=
  { responsiblePerson := true, legalPerson := true, bank := false, shareholder := true,
    acquiredContrary29 := true, otherBreach29 := false, breach37st1 := false,
    breach37st2 := false, other243 := false }

theorem witness_243 : scope243 witness := ⟨rfl, rfl, rfl, Or.inl rfl⟩

theorem witness_246 : scope246 witness := ⟨rfl, rfl, rfl, Or.inl rfl⟩

/-- A shareholder that sells its qualified holding without notifying the Agency (čl. 29 st. 5): under
čl. 246, not under čl. 243 (no acquisition). -/
def saleWithoutNotice : Situation :=
  { witness with acquiredContrary29 := false, otherBreach29 := true }

/-- A non-shareholder legal person that uses the word "banka" (čl. 243 st. 1 tač. a): under čl. 243,
not under čl. 246. -/
def nonShareholder : Situation :=
  { witness with shareholder := false, acquiredContrary29 := false, other243 := true }

theorem not_243_sale : ¬ scope243 saleWithoutNotice := by
  intro ⟨_, _, _, h⟩
  rcases h with h | h | h <;> cases h

theorem not_246_nonShareholder : ¬ scope246 nonShareholder := by
  intro ⟨_, _, h, _⟩
  cases h

/-- The two articles' conditions cross, in both pairings, and neither says it prevails: one act, so
no reconciling rule decides. -/
theorem unsettled : ¬ Settled allow246 duty243 ∧ ¬ Settled duty243 allow246 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := saleWithoutNotice) ⟨rfl, rfl, rfl, Or.inr (Or.inl rfl)⟩
      not_243_sale)
    (not_moreSpecific_of (t := nonShareholder) ⟨rfl, rfl, rfl, Or.inr (Or.inr rfl)⟩
      not_246_nonShareholder)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_upper : ¬ Settled allow243 duty246 ∧ ¬ Settled duty246 allow243 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := nonShareholder) ⟨rfl, rfl, rfl, Or.inr (Or.inr rfl)⟩
      not_246_nonShareholder)
    (not_moreSpecific_of (t := saleWithoutNotice) ⟨rfl, rfl, rfl, Or.inr (Or.inl rfl)⟩
      not_243_sale)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The responsible person of a leasing company with 12% of a bank that buys up to 25% without the
Agency's prior consent falls under čl. 243 st. 2 (a "drugo pravno lice" that acquired bank shares
contrary to čl. 29) and čl. 246 st. 2 (a shareholder legal person that did so). A fine of 1 000 KM is
allowed by čl. 246 st. 2 and below the 2 000 KM minimum čl. 243 st. 2 requires. -/
theorem conflict : GenuineConflict allow246 duty243 := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_246,
    Norm.applies_of_no_exceptions rfl witness_243, ⟨1000⟩, ⟨by decide, by decide⟩, ?_⟩, unsettled⟩
  intro ⟨h, _⟩
  exact absurd h (by decide)

/-- In the same situation, a fine of 8 000 KM is allowed by čl. 243 st. 2 and above the 5 000 KM
maximum of čl. 246 st. 2. -/
theorem conflict_upper : GenuineConflict allow243 duty246 := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_243,
    Norm.applies_of_no_exceptions rfl witness_246, ⟨8000⟩, ⟨by decide, by decide⟩, ?_⟩,
    unsettled_upper⟩
  intro ⟨_, h⟩
  exact absurd h (by decide)

/-- The ranges overlap: a fine of 3 000 KM meets both duties, so the two are not a `DutyConflict`. -/
theorem ranges_overlap :
    (2000 ≤ 3000 ∧ 3000 ≤ 10000) ∧ (1000 ≤ 3000 ∧ 3000 ≤ 5000) := by decide

end BihLaw.Findings.Bih0096CrossCheck
