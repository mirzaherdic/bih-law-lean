import BihLaw.Defeasible

/-!
# BIH-2283, cross-check (MH-2100)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (9/06,
6/20), čl. 1–7, 95–104, 133, 137–141; FBiH Zakon o principima lokalne samouprave (49/06, 51/09), čl. 1–23, 33–61.

**Claim.** Letting or lending a municipality's real property to other authorities in Zapadnohercegovački kanton: decided
by the mayor (cantonal čl. 103 st. 2) or by the council (federal čl. 35 st. 3).

## Readings

* *Both bind one municipality.* The federal law governs every municipality and city of the Federation (čl. 3) and names
  the body that decides on their property; the cantonal law names another for a part of it.
* *The thing.* Čl. 103 is on real property for the work and housing of administrative bodies (st. 1). St. 2 as written by
  6/20 says only 'nepokretnih stvari'; the narrower reading is taken, and the witness meets both.
* *To whom.* St. 2 covers the municipality's own bodies and other authorities; either way the council decides by the
  federal law.
* *Priority.* Two legal orders: *specialis* and *posterior* do not reach across them. Federal čl. 58 st. 2 orders the
  cantons to align their laws and čl. 58 st. 4 ended contrary provisions of cantonal laws on local self-government; the
  cantonal provision is of 2020, so neither ended it, and both show that the cantons are bound. No clause of either law
  gives way to the other. 'U skladu sa zakonom' (federal čl. 7 st. 1, 35 st. 1) says how property is managed, not who
  decides; as a reference to the cantonal law it would remove the collision (`no_collision_if_referred`).
* *In one legal order* the cantonal rule, narrower and later, would prevail (`settled_if_one_order`): the finding rests on
  the Federation's law binding the canton.
* *General decisions only*: as in BIH-2282, if čl. 35 st. 3 meant only general decisions of the council, the mayor could
  decide the single case (`no_collision_if_general_only`). The words have no such limit.
-/

namespace BihLaw.Findings.Bih2283CrossCheck

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

inductive Posao where
  | pribavljanje
  | davanjeUZakup
  | davanjeNaPoslugu
  | uzimanje
  | prodaja
  deriving DecidableEq, Repr

inductive Primalac where
  | tijeloUprave
  | drugoTijeloVlasti
  | privatnaOsoba
  deriving DecidableEq, Repr

/-- A dealing of a municipality or city of the canton with a thing. -/
structure Slucaj where
  nepokretna : Bool
  /-- For the work and housing of administrative bodies (cantonal čl. 103 st. 1). -/
  zaRadUprave : Bool
  /-- Property of the municipality (or, when it is acquired, becomes so). -/
  imovinaJedinice : Bool
  posao : Posao
  primalac : Primalac

inductive Organ where
  | nacelnik
  | vijece
  deriving DecidableEq, Repr

/-- Cantonal čl. 103 st. (2), as written by 6/20 (in force 19. 3. 2020): "Vlada Županije, a u gradu, odnosno općini
gradonačelnik, odnosno općinski načelnik, odlučuju o davanju ili uzimanju nepokretnih stvari u zakup ili na poslugu
tijelima uprave, upravnim organizacijama i drugim tijelima vlasti uz naknadu ili bez naknade, o čemu se donosi posebna
odluka, a prava i dužnosti se utvrđuju ugovorom." The limb on giving. -/
def nacelnikDaje : Norm Slucaj Organ :=
  { source := zzh "čl. 103 st. 2",
    enacted := 20200319,
    scope := fun s => s.nepokretna = true ∧ s.zaRadUprave = true ∧ s.imovinaJedinice = true ∧
      (s.posao = .davanjeUZakup ∨ s.posao = .davanjeNaPoslugu) ∧ s.primalac ≠ .privatnaOsoba,
    deontic := .duty fun _ o => o = .nacelnik }

/-- Federal čl. 35 st. 3: "Vijeće odlučuje o pribavljanju, korištenju, upravljanju i raspolaganju imovinom jedinice
lokalne samouprave."; čl. 13 st. 2: "… donosi odluke o upravljanju i raspolaganju imovinom jedinice lokalne
samouprave". -/
def vijeceOdlucuje : Norm Slucaj Organ :=
  { source := zpls "čl. 35 st. 3; čl. 13 st. 2 alineja 5",
    enacted := 20060907,
    scope := fun s => s.imovinaJedinice = true,
    deontic := .duty fun _ o => o = .vijece }

def witness : Slucaj :=
  { nepokretna := true, zaRadUprave := true, imovinaJedinice := true, posao := .davanjeUZakup,
    primalac := .drugoTijeloVlasti }

/-- A municipality of the canton lets offices in its building to another authority. By the cantonal law the mayor
decides, by the federal law the council. -/
theorem conflict : GenuineConflict nacelnikDaje vijeceOdlucuje := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [nacelnikDaje, vijeceOdlucuje, zzh, zpls]) (fun h => h) (fun h => h)⟩
  intro o ⟨h₁, h₂⟩
  exact Organ.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-! ## Controls: the readings not taken -/

/-- The cantonal rule as if it were a federal law. -/
def nacelnikKaoFederalni : Norm Slucaj Organ :=
  { nacelnikDaje with source := { zzh "čl. 103 st. 2" with jurisdiction := .fbih } }

theorem settled_if_one_order : Settled nacelnikKaoFederalni vijeceOdlucuje := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [nacelnikKaoFederalni, vijeceOdlucuje, zzh, zpls],
    by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    obtain ⟨_, _, hs, _⟩ := h
    have h' := hs { witness with posao := .prodaja } rfl
    rcases h'.2.2.2.1 with h | h <;> cases h
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := h
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express => exact h.elim id (fun h => h.1)

def vijeceUzUpucivanje : Norm Slucaj Organ :=
  { vijeceOdlucuje with exceptions := [{ source := zpls "čl. 35 st. 1", holds := nacelnikDaje.scope }] }

theorem no_collision_if_referred (s : Slucaj) : ¬ Collide nacelnikDaje vijeceUzUpucivanje s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

/-- The decisions taken on one dealing: a general one of the council, and who decided the single case. -/
structure Odluke where
  vijeceOpcenito : Bool
  pojedinacno : Organ

def nacelnikPojedinacno : Norm Slucaj Odluke :=
  { source := nacelnikDaje.source, scope := nacelnikDaje.scope,
    deontic := .duty fun _ o => o.pojedinacno = .nacelnik }

def vijeceOpcenito : Norm Slucaj Odluke :=
  { source := vijeceOdlucuje.source, scope := vijeceOdlucuje.scope,
    deontic := .duty fun _ o => o.vijeceOpcenito = true }

theorem no_collision_if_general_only (s : Slucaj) : ¬ Collide nacelnikPojedinacno vijeceOpcenito s :=
  fun h => h.2.2 ⟨true, .nacelnik⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2283CrossCheck
