import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3405: forged document handed to customs for restricted goods, fine of the responsible person: 5.000 to 20.000 KM (state Zakon o carinskim prekršajima čl. 4 st. 1 tač. c, st. 2) vs 800 to 4.000 KM (čl. 9 st. 1, 2)

Formalized in MH-2417. The first part holds what BIH-3405 to 3410 share.

**The customs misdemeanours law** ("ZCP"): Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 4 st. 1 tač. c: '… podnese nadležnom carinskom organu ispravu, informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren u
  namjeri da izbjegne bilo kakvu zabranu ili ograničenje navedeno u stavu (1) tač. a) i b) ovog člana.' Tač. a names goods 'čiji je uvoz ili izvoz zabranjen, ograničen
  ili zahtijeva posjedovanje dozvole', tač. b a 'predmet ili supstancu opasnu po zdravlje i život ili koja predstavlja ozbiljnu opasnost po javnu sigurnost'.
* čl. 4 st. 2: 'Za radnje iz stava (1) ovog člana kaznit će se za prekršaj i odgovorno lice u pravnom licu novčanom kaznom u iznosu od 5.000,00 KM do 20.000,00 KM.'
* čl. 9 st. 1: '… ako lažnim prikazivanjem činjenica ostvari ili pokuša ostvariti uvoz ili izvoz robe čiji je uvoz ili izvoz zabranjen ili je ograničen posebnim
  propisima'; st. 2: the responsible person 'od 800,00 KM do 4.000,00 KM'.

**The gravest rule does not reach these cases.** Zakon o postupku indirektnog oporezivanja ("ZPIO", 89/05, 100/13) čl. 103 st. 3: 'Odgovorno lice ne može za isto činjenje ili
nečinjenje biti sankcionirano za prekršaj više od jednog propisa sankcija. U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje
se propis za najveću sankciju.' St. 1 names 'carinska pitanja'. But 'odgovorna lica' are those who commit what is laid down as a misdemeanour 'u ovom zakonu' (čl. 106 st. 1); čl. 108
st. 3 leaves customs misdemeanours to a special law; and ZCP čl. 43 has the courts apply 'materijalnopravne odredbe ovog zakona', as Zakon o prekršajima čl. 8 st. 1 has them
apply those of the law that lays the misdemeanour down. St. 1 keeps its use for the customs breaches ZPIO itself fines (čl. 116, 119, 122). An inference, no clause:
`no_conflict_if_gravest_rule` is the other reading.

**One misdemeanour.** One false paper handed in for one consignment, to get past one ban or restriction. If a court saw two misdemeanours, each range would bound its own fine
(Zakon o prekršajima čl. 21): `no_collision_if_two`.

**Specialis.** Tač. c needs a document; čl. 9 also covers a false statement. Tač. c also covers goods that only need a permit and dangerous things; čl. 9 names banned and
restricted goods only, which tač. a tells apart from goods that need a permit. So the conditions cross. If čl. 9 meant those goods too, tač. c would be the narrower rule and prevail
(`settled_if_cl9_covers_all_goods`).
-/

namespace BihLaw.Findings.Bih3405

open BihLaw

/-! ## Shared by BIH-3405 to 3410: two fine ranges of one law -/

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def zcpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 28/22", article := article }

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

section Ranges

variable {S : Type}

/-- 'Novčanom kaznom u iznosu od `lo` do `hi` kaznit će se …' as a bound on whoever fines. In force 14. 5. 2022. -/
def mustFine (article : String) (scope : S → Prop) (lo hi : Nat) : Norm S FineKM :=
  { source := zcpSource article, enacted := 20220514, scope := scope, deontic := .duty fun _ f => lo ≤ f ∧ f ≤ hi }

/-- The same words as leaving every amount in the range to whoever fines. -/
def mayFine (article : String) (scope : S → Prop) (lo hi : Nat) : Norm S FineKM :=
  { source := zcpSource article, enacted := 20220514, scope := scope, deontic := .permission fun _ f => lo ≤ f ∧ f ≤ hi }

/-- Two norms of one law without a clause, each reaching a case (`t`, `u`) the other does not: a collision is genuine. -/
theorem genuine_of_crossing {C : Type} {a b : Norm S C} {s t u : S} (hc : Collide a b s) (hact : a.source.act = b.source.act)
    (hat : a.scope t) (hbt : ¬ b.scope t) (hbu : b.scope u) (hau : ¬ a.scope u)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) : GenuineConflict a b :=
  ⟨s, hc, unsettled_within_act_of_incomparable hact (not_moreSpecific_of hat hbt) (not_moreSpecific_of hbu hau) hya hyb hoa hob⟩

/-- ZPIO čl. 103 st. 3 as an exception of the lighter rule: it gives way wherever the graver one applies. -/
def gravestRule {C : Type} (graver : Norm S C) : Exception S :=
  { source := zpioSource "čl. 103 st. 3", holds := graver.scope }

/-- The lighter rule under ZPIO čl. 103 st. 3. -/
def underGravestRule {C : Type} (graver lighter : Norm S C) : Norm S C := { lighter with exceptions := [gravestRule graver] }

/-- If ZPIO čl. 103 st. 3 bound the courts in customs cases, no such pair would collide. -/
theorem no_conflict_if_gravest_rule {C : Type} (graver lighter : Norm S C) :
    ¬ GenuineConflict graver (underGravestRule graver lighter) :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 (gravestRule graver) (List.mem_cons_self ..) hc.1.1

/-- A fine fixed for one of two misdemeanours: `first`, the one of the first rule. -/
structure Fixing where
  first : Bool
  amount : FineKM

/-- A range that bounds only the fine for its own misdemeanour (Zakon o prekršajima čl. 21 st. 1: 'za svaki pojedini prekršaj'). -/
def mustFineIfTwo (article : String) (scope : S → Prop) (first : Bool) (lo hi : Nat) : Norm S Fixing :=
  { source := zcpSource article, enacted := 20220514, scope := scope
    deontic := .duty fun _ f => f.first = first → lo ≤ f.amount ∧ f.amount ≤ hi }

def mayFineIfTwo (article : String) (scope : S → Prop) (first : Bool) (lo hi : Nat) : Norm S Fixing :=
  { source := zcpSource article, enacted := 20220514, scope := scope
    deontic := .permission fun _ f => f.first = first ∧ lo ≤ f.amount ∧ f.amount ≤ hi }

/-- Two misdemeanours: two duties do not collide. -/
theorem duties_if_two {x y : String} {p q : S → Prop} {lo hi lo' hi' : Nat} (h : lo ≤ hi) (s : S) :
    ¬ Collide (mustFineIfTwo x p true lo hi) (mustFineIfTwo y q false lo' hi') s :=
  fun hc => hc.2.2 ⟨true, lo⟩ ⟨fun _ => ⟨Nat.le_refl _, h⟩, fun e => Bool.noConfusion e⟩

/-- Two misdemeanours: what one range allows, the other does not forbid. -/
theorem permission_if_two {x y : String} {p q : S → Prop} {lo hi lo' hi' : Nat} (s : S) :
    ¬ Collide (mayFineIfTwo x p true lo hi) (mustFineIfTwo y q false lo' hi') s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun e => Bool.noConfusion (h.symm.trans e)

end Ranges

/-! ## BIH-3405 -/

/-- What the special rules say of the goods, as čl. 4 st. 1 tač. a and b divide them. -/
inductive Goods where
  /-- 'zabranjen' -/
  | banned
  /-- 'ograničen' -/
  | restricted
  /-- neither, but 'zahtijeva posjedovanje dozvole' -/
  | needsPermit
  /-- tač. b, and in none of the classes above -/
  | dangerous
  | free
  deriving DecidableEq, Repr

/-- A false presentation of facts to the customs authority about goods brought in or out. -/
structure Case where
  /-- The offender is the responsible person of a legal person. -/
  responsible : Bool
  /-- Made by handing in an incorrect, false or forged document; false: by a statement only. -/
  byDocument : Bool
  /-- Made to get the goods in or out past what the rules on them say. -/
  toGetThrough : Bool
  goods : Goods
  deriving Repr

/-- Čl. 4 st. 1 tač. c, st. 2 (quoted above). Conditions: responsible person; false document handed in; intent to avoid a ban or restriction of tač. a or b. -/
def scope4 (c : Case) : Prop := c.responsible = true ∧ c.byDocument = true ∧ c.toGetThrough = true ∧ c.goods ≠ .free

/-- Čl. 9 st. 1, 2 (quoted above). Conditions: responsible person; false presentation by which import or export is achieved or attempted; banned or restricted goods. -/
def scope9 (c : Case) : Prop := c.responsible = true ∧ c.toGetThrough = true ∧ (c.goods = .banned ∨ c.goods = .restricted)

def cl4 : Norm Case FineKM := mustFine "čl. 4 st. 1 tač. c, st. 2" scope4 5000 20000
def cl9 : Norm Case FineKM := mustFine "čl. 9 st. 1, 2" scope9 800 4000

def witness : Case := { responsible := true, byDocument := true, toGetThrough := true, goods := .restricted }

theorem collide : Collide cl4 cl9 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, ?_⟩
  intro f ⟨h, h'⟩
  exact absurd (Nat.le_trans h.1 h'.2) (by decide)

/-- The witness in words: the director of a firm hands the customs office a forged consent for goods whose import a special regulation restricts, to get them in. No mitigating
circumstances allow a fine below the range. He submits a false document to avoid a restriction (čl. 4 st. 1 tač. c) and attempts the import of restricted goods by a false
presentation of facts (čl. 9). No amount is in both ranges. -/
theorem conflict : GenuineConflict cl4 cl9 :=
  genuine_of_crossing (t := { witness with goods := .needsPermit }) (u := { witness with byDocument := false }) collide rfl
    ⟨rfl, rfl, rfl, by decide⟩ (fun h => h.2.2.elim (fun e => Goods.noConfusion e) (fun e => Goods.noConfusion e))
    ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl4 (underGravestRule cl4 cl9) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mustFineIfTwo "čl. 4 st. 1 tač. c, st. 2" scope4 true 5000 20000) (mustFineIfTwo "čl. 9 st. 1, 2" scope9 false 800 4000) c :=
  duties_if_two (by decide) c

/-- Čl. 9 as if 'ograničen' covered goods that need a permit and dangerous things too. -/
def cl9Wide : Norm Case FineKM :=
  mustFine "čl. 9 st. 1, 2" (fun c => c.responsible = true ∧ c.toGetThrough = true ∧ c.goods ≠ .free) 800 4000

/-- On that reading čl. 4 is strictly narrower and prevails, but only because `toGetThrough` stands both for the aim of čl. 4 and for the import achieved or attempted of
čl. 9. Kept apart, the conditions cross on that reading too (cross-check MH-2508, `Bih3405CrossCheck.conflict_if_cl9_covers_all_goods`). -/
theorem settled_if_cl9_covers_all_goods : Settled cl4 cl9Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.1, h.2.2.2⟩, { witness with byDocument := false }, ⟨rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3405
