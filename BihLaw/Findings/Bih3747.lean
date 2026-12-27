import BihLaw.Defeasible

/-!
# BIH-3747: delegate of the Federation's House of Peoples who is also a municipal councillor or a deputy of the House of Representatives: allowed (Izborni zakon BiH čl. 1.8 st. 4) vs forbidden (Ustav Federacije BiH čl. IV.A.8 st. 5)

Formalized in MH-2475.

* Election law čl. 1.8 st. 4: 'Jedno lice može obavljati najviše jednu neposredno izabranu javnu dužnost ili najviše jednu neposredno i jednu posredno izabranu dužnost, osim ako ovim zakonom nije
  drugačije regulirano. Nespojivo je istovremeno vršenje ovih funkcija sa vršenjem funkcija u izvršnim organima vlasti.'
* Constitution of the Federation čl. IV.A.8 st. 5: 'U Domu naroda ne može vršiti funkciju delegata ni jedan zastupnik u Zastupničkom domu niti vijećnik općinskog vijeća.' Amendment CXII (79/22)
  replaced st. 1 and 3 only.

**Direct and indirect.** Voters elect the municipal council and the House of Representatives (election law čl. 13.5; Constitution čl. IV.A.3 st. 1); the cantonal assemblies elect the delegates
(election law čl. 10.10).

**A permission or only a limit?** 'Može obavljati najviše' can be read as a ceiling that leaves stricter rules alone; then nothing collides (`no_conflict_if_cap_only`). For the permission: the sentence names
the pair, one direct and one indirect office, as one that may be held; and what it leaves to other rules is only what 'ovim zakonom' regulates otherwise. The law's own such rules make
it stricter: st. 2 and 3 take the second mandate from a delegate of the House of Peoples of BiH. They are exceptions to the sentence only if it allows the pair. This is an inference; both
readings are open.

**Exceptions.** St. 2 and 3 concern delegates of the other House of Peoples, that of BiH. St. 4 itself excludes executive offices.

**Priority.** Two legal orders, so neither *posterior* nor *specialis* orders the norms, and neither gives way to the other act.
-/

namespace BihLaw.Findings.Bih3747

open BihLaw

/-- Offices: those a person was elected to, or those the person keeps. -/
structure Offices where
  /-- delegate, House of Peoples of the Federation (indirect) -/
  fedDelegate : Bool := false
  /-- delegate, House of Peoples of BiH (indirect) -/
  stateDelegate : Bool := false
  /-- municipal councillor (direct) -/
  councillor : Bool := false
  /-- deputy, House of Representatives of the Federation (direct) -/
  fedDeputy : Bool := false
  /-- deputy of a cantonal assembly (direct) -/
  cantonalDeputy : Bool := false
  /-- an office in an executive body -/
  executive : Bool := false
  deriving Repr, DecidableEq

def Offices.direct (o : Offices) : Nat := o.councillor.toNat + o.fedDeputy.toNat + o.cantonalDeputy.toNat

def Offices.indirect (o : Offices) : Nat := o.fedDelegate.toNat + o.stateDelegate.toNat

/-- Every office kept is one the person was elected to. -/
def Offices.within (kept won : Offices) : Prop :=
  (kept.fedDelegate = true → won.fedDelegate = true) ∧ (kept.stateDelegate = true → won.stateDelegate = true) ∧
  (kept.councillor = true → won.councillor = true) ∧ (kept.fedDeputy = true → won.fedDeputy = true) ∧
  (kept.cantonalDeputy = true → won.cantonalDeputy = true) ∧ (kept.executive = true → won.executive = true)

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

def fedConstitution : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08", article := "čl. IV.A.8 st. 5" }

/-- Election law čl. 1.8 st. 4 (quoted above): of the offices won, one direct and one indirect may be held together, none of them with an executive one. St. 2 and 3 are the exception 'ako ovim
zakonom nije drugačije regulirano'. -/
def onePair : Norm Offices Offices :=
  { source := electionLaw "čl. 1.8 st. 4"
    scope := fun _ => True
    exceptions := [{ source := electionLaw "čl. 1.8 st. 2, 3", holds := fun s => s.stateDelegate = true }]
    deontic := .permission fun s c => c.within s ∧ c.direct ≤ 1 ∧ c.indirect ≤ 1 ∧ c.executive = false }

/-- Constitution of the Federation čl. IV.A.8 st. 5 (quoted above): nobody is a delegate and at the same time a deputy of the House of Representatives or a municipal councillor. -/
def noDouble : Norm Offices Offices :=
  { source := fedConstitution
    scope := fun _ => True
    deontic := .duty fun _ c => ¬ (c.fedDelegate = true ∧ (c.fedDeputy = true ∨ c.councillor = true)) }

/-- Won: a seat in a cantonal assembly, then one as delegate, then one in a municipal council. -/
def witness : Offices := { fedDelegate := true, councillor := true, cantonalDeputy := true }

/-- Kept: delegate and councillor. -/
def kept : Offices := { fedDelegate := true, councillor := true }

/-- The witness in words: a cantonal deputy was elected delegate, wins a seat in a municipal council at the next local elections and gives up the cantonal seat. One direct and one indirect office are
left, as the election law allows; the Constitution forbids just this pair. The mandate of a delegate lasts four years (election law čl. 10.18) and no provision read ends it with the cantonal seat. -/
theorem conflict : GenuineConflict onePair noDouble :=
  ⟨witness, ⟨⟨trivial, by simp [onePair, witness]⟩, Norm.applies_of_no_exceptions rfl trivial,
      kept, ⟨by simp [Offices.within, kept, witness], by decide, by decide, rfl⟩, fun h => h ⟨rfl, .inr rfl⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The other office the Constitution names: deputy of the House of Representatives. -/
theorem conflict_deputy : Collide onePair noDouble { fedDelegate := true, fedDeputy := true } :=
  ⟨⟨trivial, by simp [onePair]⟩, Norm.applies_of_no_exceptions rfl trivial,
    { fedDelegate := true, fedDeputy := true }, ⟨by simp [Offices.within], by decide, by decide, rfl⟩, fun h => h ⟨rfl, .inl rfl⟩⟩

/-- The usual pair, delegate and cantonal deputy, is allowed by both. -/
theorem usual_pair_allowed (s : Offices) (c : Offices) (h : c = { fedDelegate := true, cantonalDeputy := true }) :
    ∃ g, noDouble.deontic = .duty g ∧ g s c :=
  ⟨_, rfl, by subst h; simp⟩

/-- The other reading: st. 4 as a ceiling that says nothing on stricter rules. -/
def capOnly : Norm Offices Offices :=
  { onePair with deontic := .duty fun _ c => c.direct ≤ 1 ∧ c.indirect ≤ 1 ∧ (c.executive = true → c.direct + c.indirect = 0) }

theorem no_conflict_if_cap_only : ¬ GenuineConflict capOnly noDouble := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h { cantonalDeputy := true } ⟨⟨by decide, by decide, by simp⟩, by simp⟩

end BihLaw.Findings.Bih3747
