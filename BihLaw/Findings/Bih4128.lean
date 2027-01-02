import BihLaw.Defeasible

/-!
# BIH-4128: bodies of the canton, a city or a municipality fined 5.000 to 10.000 KM for breaking the law on veterans' supplementary rights (TK Zakon o dopunskim pravima branilaca čl. 63 st. 1) vs the canton, city and municipality cannot be liable, and only natural and legal persons commit misdemeanours (FBiH Zakon o prekršajima čl. 10, čl. 2 st. 6)

Formalized in MH-3660, decided as BIH-2507 (MH-1867).

**The cantonal law** ("the Law"): Закон о допунским правима бранилаца и чланова њихових породица, third official consolidated text, Službene novine
Tuzlanskog kantona 8/26 (Serbian edition).
* čl. 63 st. 1: 'Новчаном казном од 5.000 до 10.000 КМ казниће се органи управе, управне организације, службе за управу и други органи и институције
  Кантона, града и општина на подручју Кантона или правна лица из члана 14. став (5) овог закона које не поступе по одредбама из чланова 14., 15.,
  18., 19., 21. и 22. овог закона.'
* st. 2: 'За прекршај из става (1) овог члана казниће се и одговорно лице у органу управе, …': so st. 1 lays down a misdemeanour. The fine of the
  responsible person is not affected.
* čl. 14 st. 5: 'Органи управе и управне организације, службе за управу, други органи и институције Кантона града и општина, јавне установе и друга
  правна лица чији су оснивачи Кантон, град или општина, …, дужни су обезбиједити предност лицима из чланова 1. и 2. овог закона.'
* čl. 14 st. 1 to 3: the priority is for an unemployed person of čl. 1 st. 1 and 2; not for one whose earlier priority job ended through their own fault, or with
  severance pay, or who has a family pension; the proofs are enclosed with the application.

**The federal law** ("ZP"): Zakon o prekršajima (63/14, 19/25).
* čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.'
* čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.' čl. 12 st. 1, 15 st. 1: it covers the misdemeanours of cantonal laws.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** The Law names the bodies and, after 'или', the legal persons. A municipal service is a part of the administration; the legal person is the
municipality (Zakon o principima lokalne samouprave, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.'). Two readings of whom that
fine then falls on:
* the unit the body belongs to (`conflict`): ZP čl. 10 excludes it.
* the body itself (`conflict_body_itself`): it is neither a natural nor a legal person, and ZP čl. 2 st. 6 excludes it.
So the clash does not turn on that choice. A body that is a legal person of its own can be fined (`no_collision_own_personality`): an institution, or an
administrative organisation to which its founding act gives personality (Zakon o organizaciji organa uprave u FBiH, 35/05, čl. 34 st. 4: 'može se
utvrditi da upravna organizacija ima svojstvo pravnog lica'). The reading not taken: čl. 63 st. 1 reaches only bodies of that kind
(`no_collision_if_only_persons`); its words carry no such limit, and the legal persons stand beside the bodies as a group of their own.

**Kind.** Two duties on the decision about the misdemeanour.

**Priority.** Two legal orders: ZP čl. 113 st. 2 names the norm to apply and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih4128

/-- On whom a fine would fall. -/
inductive Bearer where
  /-- the canton, a city or a municipality to which the body belongs (ZP čl. 10) -/
  | unit
  /-- the body, without legal personality -/
  | body
  /-- a body or institution with legal personality of its own, or another legal person of čl. 14 st. 5 -/
  | ownPersonality
  deriving Repr, DecidableEq

structure Case where
  bearer : Bearer
  /-- the offence is that of a body, institution or legal person čl. 63 st. 1 names; false for someone else's misdemeanour -/
  addressee : Bool
  /-- an unemployed person of čl. 1 st. 1 or 2 applied, with the proofs (čl. 14 st. 1, 3) -/
  veteranApplied : Bool
  /-- a case of čl. 14 st. 2 -/
  barred : Bool
  priorityGiven : Bool
  /-- another duty of čl. 14, 15, 18, 19, 21 or 22 was broken -/
  otherBreach : Bool
  /-- intent or negligence (ZP čl. 2 st. 2, 5) -/
  culpable : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- The priority of čl. 14 was due and not given. -/
def PriorityDenied (c : Case) : Prop := c.veteranApplied = true ∧ c.barred = false ∧ c.priorityGiven = false

/-- Čl. 63 st. 1 (quoted above). Conditions: an offender it names, a culpable breach of čl. 14 or another of the listed articles. Compliant: a fine of
5.000 to 10.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о допунским правима бранилаца и чланова њихових породица",
                gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 63 st. 1, čl. 14 st. 5" }
    scope := fun c => c.addressee = true ∧ (PriorityDenied c ∨ c.otherBreach = true) ∧ c.culpable = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 5000 ≤ x ∧ x ≤ 10000 }

/-- A rule of the ZP that the bearer `b` cannot be liable, with the clause of čl. 113 st. 2. -/
def excluded (b : Bearer) (article : String) : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }
    enacted := 20140814
    scope := fun c => c.bearer = b
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- ZP čl. 10 (quoted above). Condition: the bearer is the canton, a city or a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision := excluded .unit "čl. 10"

/-- ZP čl. 2 st. 6 (quoted above): what is neither a natural nor a legal person commits no misdemeanour. -/
def noPerson : Norm Case Decision := excluded .body "čl. 2 st. 6"

/-- A municipal service hires without giving a veteran who applied with the proofs the priority of čl. 14 st. 5. -/
def witness (b : Bearer) : Case :=
  { bearer := b, addressee := true, veteranApplied := true, barred := false, priorityGiven := false, otherBreach := false, culpable := true }

theorem conflict_of (b : Bearer) (art : String) : GenuineConflict fineOwed (excluded b art) :=
  ⟨witness b,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inl ⟨rfl, rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: the municipal service above broke čl. 14 st. 5, so čl. 63 st. 1 has it fined. The legal person is the municipality, which ZP čl. 10
says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable := conflict_of _ _

/-- The same if the fine is taken to fall on the service itself: ZP čl. 2 st. 6 knows no such offender. -/
theorem conflict_body_itself : GenuineConflict fineOwed noPerson := conflict_of _ _

/-- Control: a body or institution with legal personality of its own can be fined. -/
theorem no_collision_own_personality (c : Case) (h : c.bearer = .ownPersonality) :
    ¬ Collide fineOwed notLiable c ∧ ¬ Collide fineOwed noPerson c :=
  ⟨fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1), fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1)⟩

/-- The reading not taken: čl. 63 st. 1 reaches only those with legal personality of their own. -/
def fineOwedOnlyPersons : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.bearer = .ownPersonality }

theorem no_collision_if_only_persons (c : Case) :
    ¬ Collide fineOwedOnlyPersons notLiable c ∧ ¬ Collide fineOwedOnlyPersons noPerson c :=
  ⟨fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1), fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1)⟩

end BihLaw.Findings.Bih4128
