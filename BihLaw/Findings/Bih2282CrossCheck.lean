import BihLaw.Defeasible

/-!
# BIH-2282, cross-check (MH-2100)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts, both of the Federation: Zakon o organizaciji organa uprave (35/05), čl. 1–7,
107–116, 147, 151–156; Zakon o principima lokalne samouprave (49/06, 51/09), čl. 1–23, 33–61.

**Claim.** Letting or lending a municipality's office premises to other authorities: decided by the mayor (35/05 čl. 115
st. 2) or by the council (49/06 čl. 35 st. 3).

## Readings

* *One thing.* 'Nepokretne stvari' of čl. 115 are the land, buildings and premises for the work of the administration
  (st. 1). What a municipality gives others out of them is its property, so čl. 35 st. 3 covers it; a lease or loan is
  'korištenje, upravljanje' or 'raspolaganje' of property.
* *'Odlučuje' names one body.* Čl. 115 itself divides the matter: the council decides on buying (st. 1 tač. 3), the mayor
  on giving (st. 2). Čl. 35 st. 3 gives all four to the council. If each only needed some decision of its own body, both
  could be kept (`no_collision_if_both_may_decide`).
* *Priority.* The rule on giving such premises to other authorities is narrower and earlier (28. 6. 2005), the rule on all
  municipal property general and later (7. 9. 2006): the rules point opposite ways. Čl. 58 st. 2 of the later law orders
  the Federation to align its laws; it is no clause on which law applies.
* *The whole of st. 2.* It also covers taking premises of others, which are not the municipality's property. Compared
  whole, the conditions cross and the later law prevails (`settled_if_compared_whole`). Giving and taking are two
  powers joined by 'ili'; the claim is about giving.
* *'U skladu sa zakonom'* (čl. 7 st. 1, čl. 35 st. 1) says how property is managed and not who decides; st. 3 has no such
  words. Read as a reference to čl. 115 it would remove the collision (`no_collision_if_referred`).
* *General decisions only.* If čl. 35 st. 3 meant only the council's general decisions, the mayor could decide the single
  case (`no_collision_if_general_only`). The words 'odlučuje o … korištenju … i raspolaganju imovinom' have no such limit;
  the policy on property is named apart (čl. 8 st. 3).
-/

namespace BihLaw.Findings.Bih2282CrossCheck

def zou (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- What is done with the thing. -/
inductive Posao where
  | pribavljanje
  | raspodjelaSvojimOrganima
  | davanjeNaPrivremenoKoristenje
  | davanjeUZakup
  | davanjeNaPoslugu
  | uzimanje
  | prodaja
  deriving DecidableEq, Repr

/-- Giving for temporary use, on lease or on loan. -/
def Posao.davanje : Posao → Prop
  | .davanjeNaPrivremenoKoristenje | .davanjeUZakup | .davanjeNaPoslugu => True
  | _ => False

/-- A dealing of a municipality or city with a thing. -/
structure Slucaj where
  nepokretna : Bool
  /-- Land, building or premises for the work and housing of the administration (35/05 čl. 115 st. 1). -/
  zaRadUprave : Bool
  /-- The thing is property of the municipality (or, when it is acquired, becomes so). -/
  imovinaJedinice : Bool
  posao : Posao
  /-- The other side is another authority ('drugi organi vlasti'). -/
  drugiOrganVlasti : Bool

/-- Who takes the decision on the dealing. -/
inductive Organ where
  | nacelnik
  | vijece
  deriving DecidableEq, Repr

/-- 35/05 čl. 115 st. 2: "Vlada Federacije, odnosno vlada kantona i općinski načelnik, odnosno gradonačelnik odlučuju o
raspodjeli (davanju) nepokretnih stvari na korištenje organima uprave i upravnim organizacijama, o davanju tih stvari na
privremeno korištenje, u zakup, ili na poslugu drugim organima vlasti, uz naknadu, ili bez naknade, ili uzimanju …". The
limb on giving to other authorities. The municipality gives what is its own. -/
def nacelnikDaje : Norm Slucaj Organ :=
  { source := zou "čl. 115 st. 2",
    enacted := 20050628,
    scope := fun s => s.nepokretna = true ∧ s.zaRadUprave = true ∧ s.imovinaJedinice = true ∧ s.posao.davanje ∧
      s.drugiOrganVlasti = true,
    deontic := .duty fun _ o => o = .nacelnik }

/-- 49/06 čl. 35 st. 3: "Vijeće odlučuje o pribavljanju, korištenju, upravljanju i raspolaganju imovinom jedinice lokalne
samouprave."; čl. 13 st. 2: "Vijeće u okviru svojih nadležnosti: … donosi odluke o upravljanju i raspolaganju imovinom
jedinice lokalne samouprave". In force 7. 9. 2006 (čl. 61). -/
def vijeceOdlucuje : Norm Slucaj Organ :=
  { source := zpls "čl. 35 st. 3; čl. 13 st. 2 alineja 5",
    enacted := 20060907,
    scope := fun s => s.imovinaJedinice = true,
    deontic := .duty fun _ o => o = .vijece }

def witness : Slucaj :=
  { nepokretna := true, zaRadUprave := true, imovinaJedinice := true, posao := .davanjeUZakup, drugiOrganVlasti := true }

/-- The sale of the municipality's car. -/
def prodajaVozila : Slucaj :=
  { nepokretna := false, zaRadUprave := false, imovinaJedinice := true, posao := .prodaja, drugiOrganVlasti := false }

theorem specialis : PrevailsBy .specialis nacelnikDaje vijeceOdlucuje :=
  ⟨rfl, rfl, fun _ h => h.2.2.1, prodajaVozila, rfl, fun h => Bool.noConfusion h.1⟩

theorem posterior : PrevailsBy .posterior vijeceOdlucuje nacelnikDaje :=
  ⟨rfl, rfl, by simp [vijeceOdlucuje, nacelnikDaje, zou, zpls], by decide, by decide⟩

/-- A municipality lets offices in its building to a cantonal inspection. By the earlier, narrower law the mayor decides;
by the later, general law the council does. -/
theorem conflict : GenuineConflict nacelnikDaje vijeceOdlucuje := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, trivial, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled_specialis_posterior specialis posterior⟩
  intro o ⟨h₁, h₂⟩
  exact Organ.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-! ## Controls: the readings not taken -/

/-- All of čl. 115 st. 2 for the mayor, with the distribution to the municipality's own bodies and the taking of things
of others. -/
def nacelnikCijeliStav : Norm Slucaj Organ :=
  { nacelnikDaje with
    scope := fun s => s.nepokretna = true ∧ s.zaRadUprave = true ∧
      ((s.imovinaJedinice = true ∧ (s.posao = .raspodjelaSvojimOrganima ∨
          (s.posao.davanje ∧ s.drugiOrganVlasti = true))) ∨ s.posao = .uzimanje) }

/-- Premises of a private owner taken on lease. -/
def uzimanjeTudjeg : Slucaj :=
  { nepokretna := true, zaRadUprave := true, imovinaJedinice := false, posao := .uzimanje, drugiOrganVlasti := false }

theorem settled_if_compared_whole : Settled vijeceOdlucuje nacelnikCijeliStav := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [vijeceOdlucuje, nacelnikCijeliStav, nacelnikDaje, zou, zpls],
    by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have hs := h.2.2.1 uzimanjeTudjeg ⟨rfl, rfl, Or.inr rfl⟩
    cases hs
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := h
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express => exact h.elim id (fun h => h.1)

/-- Čl. 35 st. 3 if 'u skladu sa zakonom' of its st. 1 left to the older law who decides. -/
def vijeceUzUpucivanje : Norm Slucaj Organ :=
  { vijeceOdlucuje with exceptions := [{ source := zpls "čl. 35 st. 1", holds := nacelnikDaje.scope }] }

theorem no_collision_if_referred (s : Slucaj) : ¬ Collide nacelnikDaje vijeceUzUpucivanje s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

/-- The decisions taken on one dealing: by the council in general, by the council in the single case, by the mayor in
the single case. -/
structure Odluke where
  vijeceOpcenito : Bool
  vijecePojedinacno : Bool
  nacelnikPojedinacno : Bool

def nacelnikPojedinacno : Norm Slucaj Odluke :=
  { source := nacelnikDaje.source, scope := nacelnikDaje.scope,
    deontic := .duty fun _ o => o.nacelnikPojedinacno = true ∧ o.vijecePojedinacno = false }

def vijeceOpcenito : Norm Slucaj Odluke :=
  { source := vijeceOdlucuje.source, scope := vijeceOdlucuje.scope,
    deontic := .duty fun _ o => o.vijeceOpcenito = true }

theorem no_collision_if_general_only (s : Slucaj) : ¬ Collide nacelnikPojedinacno vijeceOpcenito s :=
  fun h => h.2.2 ⟨true, false, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

def nacelnikTakodjer : Norm Slucaj Odluke :=
  { source := nacelnikDaje.source, scope := nacelnikDaje.scope,
    deontic := .duty fun _ o => o.nacelnikPojedinacno = true }

def vijeceTakodjer : Norm Slucaj Odluke :=
  { source := vijeceOdlucuje.source, scope := vijeceOdlucuje.scope,
    deontic := .duty fun _ o => o.vijecePojedinacno = true }

theorem no_collision_if_both_may_decide (s : Slucaj) : ¬ Collide nacelnikTakodjer vijeceTakodjer s :=
  fun h => h.2.2 ⟨false, true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2282CrossCheck
