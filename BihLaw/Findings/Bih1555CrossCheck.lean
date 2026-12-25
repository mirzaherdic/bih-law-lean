import BihLaw.Defeasible

/-!
# BIH-1555, cross-check (MH-1425)

Second formalization, written without reading `BihLaw.Findings.Bih1555` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1425 and the texts in `corpus/canton-sarajevo/`.

**Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo** (Službene novine Kantona
Sarajevo 13/26; "KU"), čl. 20:

* st. 1: surplus arises on a) 'smanjenja obima posla Uprave policije', b) 'reorganizacije Uprave policije', c) 'kada je
  konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima …'.
* st. 5: 'Prekobrojnim se ne može proglasiti policijski službenik kojem je do ostvarivanja prava na starosnu penziju
  ostalo manje od pet godina rada, osim u slučaju kada je konačnom odlukom nadležnog organa utvrđeno postojanje
  sigurnosne smetnje …'
* st. 6: 'Prekobrojnim se ne može proglasiti policijski službenik kojem je za vrijeme rada od strane nadležnog organa
  utvrđena bolest, profesionalno oboljenje i povreda na radu, zbog čega je utvrđena invalidnost II kategorije, osim
  u slučaju …' (the same exception).

**Zakon o policijskim službenicima Kantona Sarajevo** (38/18, 26/19, 39/20, 18/26; "the law"), čl. 77: st. 1 names the
same three grounds; st. 2: 'Policijski komesar može rješenjem proglasiti policijskog službenika prekobrojnim u
slučajevima iz stava (1) ovog člana samo onda kada taj policijski službenik ne može biti interno premješten prema članu
73. ovog zakona.' No paragraph takes officers near a pension or disabled officers out of it.

**The clauses on priority.**

* KU čl. 3 st. 3: where 'drugim propisima koji definišu radnopravne odnose' and the agreement regulate a right
  differently, 'za uposlenike se primjenjuje najpovoljnije pravo'. Encoded as `overrides`. The clause stands in the lower
  act, so it has no effect on a law.
* The law, čl. 93: 'Zakon o radu …, podzakonski akti i kolektivni ugovori … primjenjuju se na policijske službenike,
  ukoliko nije drugačije određeno ovim zakonom.' It is the higher act's clause on acts below it; it says which to
  apply, as the hierarchy does (`law_prevails`), and does not make the agreement's own rule give way by its words.

**What the result rests on.** `conflict` reads čl. 77 st. 2 as itself deciding who may be declared surplus. Two other
readings of čl. 93 remove it, and both are proved below: that čl. 93 takes the matter out of the agreement
(`not_genuine_if_excluded`), and that čl. 77 says nothing 'drugačije' about these two groups, so that the law itself lets
the agreement protect them (`not_genuine_if_supplement`).

**Other readings.** 'manje od pet godina rada' excludes five years exactly. In st. 6 'bolest, profesionalno oboljenje i
povreda na radu' lists causes, any one of which suffices. Both paragraphs are prohibitions with one exception.
-/

namespace BihLaw.Findings.Bih1555CrossCheck

open BihLaw

/-- A police officer employed in the Uprava policije (the law, čl. 2 st. 1 and 2; KU čl. 8 tač. d), whose surplus is
considered. -/
structure Officer where
  /-- 'smanjenja obima posla' (čl. 77 st. 1 tač. a; KU čl. 20 st. 1 tač. a) -/
  workReduced : Bool
  /-- 'reorganizacije' (tač. b in both) -/
  reorganised : Bool
  /-- a security obstacle to access to secret data, established by a final decision (tač. c in both) -/
  securityObstacle : Bool
  /-- can be transferred internally under čl. 73 -/
  transferable : Bool
  /-- months of work left to the right to an old-age pension -/
  monthsToPension : Nat
  /-- category II disability caused by an illness, occupational disease or injury at work that the competent body
  established while the officer was in work -/
  categoryIIFromWork : Bool
  /-- the decision falls in the agreement's period, 1. 1. 2026 to 31. 12. 2027 (KU čl. 81) -/
  agreementApplies : Bool
  deriving DecidableEq, Repr

/-- What the police commissioner does with the officer. -/
inductive Conduct where
  | declareSurplus
  | doNotDeclare
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Sarajevo"

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := lawAct
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := article }

def agreementSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26", article := article }

/-- Čl. 77 st. 1 and 2: in any of the three cases, and only when the officer cannot be transferred internally, the
commissioner may declare the officer surplus ('može'), or not. -/
def may : Norm Officer Conduct :=
  { source := lawSrc "čl. 77 st. 2 (st. 1 tač. a, b, c)"
    enacted := 20180921
    scope := fun o => (o.workReduced = true ∨ o.reorganised = true ∨ o.securityObstacle = true) ∧ o.transferable = false
    deontic := .permission fun _ _ => True }

/-- 'osim u slučaju kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje' -/
def securityException (article : String) : Exception Officer :=
  { source := agreementSrc article, holds := fun o => o.securityObstacle = true }

/-- A prohibition of čl. 20 on declaring a protected officer surplus, with its exception and the clause of čl. 3 st. 3. -/
def protects (article : String) (group : Officer → Prop) : Norm Officer Conduct :=
  { source := agreementSrc article
    enacted := 20260325
    scope := fun o => o.agreementApplies = true ∧ group o
    exceptions := [securityException article]
    overrides := fun src => src.act = lawAct
    deontic := .duty fun _ c => c ≠ .declareSurplus }

/-- Čl. 20 st. 5: less than five years (60 months) of work to an old-age pension. -/
def st5 := protects "čl. 20 st. 5" fun o => o.monthsToPension < 60

/-- Čl. 20 st. 6: category II disability from the listed causes. -/
def st6 := protects "čl. 20 st. 6" fun o => o.categoryIIFromWork = true

theorem protects_applies {article : String} {group : Officer → Prop} {o : Officer}
    (hp : o.agreementApplies = true) (hg : group o) (hs : o.securityObstacle = false) :
    (protects article group).applies o := by
  refine ⟨⟨hp, hg⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  have h' : o.securityObstacle = true := h
  rw [hs] at h'
  cases h'

/-- Every protected officer without a security obstacle, for whom the law's conditions hold, is a case of collision. -/
theorem collide {article : String} {group : Officer → Prop} {o : Officer}
    (hl : may.scope o) (hp : o.agreementApplies = true) (hg : group o) (hs : o.securityObstacle = false) :
    Collide may (protects article group) o :=
  ⟨Norm.applies_of_no_exceptions rfl hl, protects_applies hp hg hs, .declareSurplus, trivial, fun h => h rfl⟩

theorem unsettled (article : String) (group : Officer → Prop) :
    ¬ Settled may (protects article group) ∧ ¬ Settled (protects article group) may :=
  unsettled_of_rank_ne (by intro h; cases h) (fun h => h) (fun h => h)

/-- The work is reduced, no transfer is possible, four years are left to a pension, no disability. -/
def nearPension : Officer := ⟨true, false, false, false, 48, false, true⟩

/-- The police is reorganised, no transfer is possible, twenty years are left, category II disability from work. -/
def disabled : Officer := ⟨false, true, false, false, 240, true, true⟩

/-- **Witness for st. 5** (`nearPension`): the law lets the commissioner declare this officer surplus, since the work is
reduced and no internal transfer is possible; the agreement forbids it, since less than five years are left and there is
no security obstacle. -/
theorem conflict : GenuineConflict may st5 :=
  ⟨nearPension, collide ⟨Or.inl rfl, rfl⟩ rfl (by decide) rfl, unsettled _ _⟩

/-- **Witness for st. 6** (`disabled`): the same for an officer with category II disability when the police is
reorganised. -/
theorem conflict_disability : GenuineConflict may st6 :=
  ⟨disabled, collide ⟨Or.inr (Or.inl rfl), rfl⟩ rfl rfl rfl, unsettled _ _⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails may st5 nearPension :=
  (superior_beats_posterior (a := may) (b := st5) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩) (protects_applies rfl (by decide) rfl)).2

/-- Control: on the security ground (tač. c) neither prohibition governs. -/
theorem no_collision_security {article : String} {group : Officer → Prop} {o : Officer}
    (h : o.securityObstacle = true) : ¬ Collide may (protects article group) o :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: outside the protected group there is no collision; with five full years left, st. 5 does not govern. -/
theorem no_collision_five_years {o : Officer} (h : 60 ≤ o.monthsToPension) : ¬ Collide may st5 o :=
  fun hc => absurd hc.2.1.1.2 (Nat.not_lt_of_le h)

/-- The law's čl. 93 as an exception that takes the case out of the lower or the wider norm. -/
def art93 : Exception Officer := { source := lawSrc "čl. 93", holds := fun _ => True }

/-- Reading 2 of čl. 93: the law has 'drugačije određeno', so the agreement does not apply here at all. -/
theorem not_genuine_if_excluded (article : String) (group : Officer → Prop) :
    ¬ GenuineConflict may { protects article group with exceptions := [securityException article, art93] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨art93, by simp, trivial⟩) h

/-- Reading 3 of čl. 93: čl. 77 determines nothing else for the protected groups, so by the law's own words the
agreement applies to them, and the law's 'može' is used within it. -/
theorem not_genuine_if_supplement (article : String) (group : Officer → Prop) :
    ¬ GenuineConflict { may with exceptions := [
        { source := lawSrc "čl. 93", holds := (protects article group).applies }] } (protects article group) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1⟩) h

end BihLaw.Findings.Bih1555CrossCheck
