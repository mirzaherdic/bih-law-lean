import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2890: lending a sports pistol to a person with a licence for the same kind of weapon, Županija Posavska: lending pistols and revolvers prohibited (čl. 33 st. 1) vs lending sports weapons allowed (čl. 33 st. 2)

Formalized in MH-2038. Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25 (the amendments are applied in `corpus/`).
Čl. 33 st. 1 and 2 and čl. 60 are of 4/18; 11/22 wrote the definitions of čl. 5; 8/25 replaced only čl. 33 st. 3 (hunting weapons).

**The text.**
* čl. 33 st. 1: 'Zabranjeno je davanje pištolja i revolvera na poslugu drugoj osobi.'
* čl. 33 st. 2: 'Lovačko i športsko oružje mogu se davati uz oružni list na poslugu osobi koja ima oružni list za istu vrstu oružja koje se daje na poslugu.'
* čl. 5 tač. a item 8: 'sportsko oružje' is '… pištolji i revolveri velikog kalibra podešeni za sportske svrhe, malokalibarske puške i malokalibarski pištolji i revolveri kalibra 5,6 mm …'.
* čl. 60 st. 1 tač. c fines 'tko drugom da pištolj ili revolver na poslugu (članak 33. stavak (1)) ili tko da na poslugu lovačko ili športsko oružje osobi koja za tu vrstu oružja nema
  oružni list (članak 33.stavak (2))'.

**Modelling choices.**
* Situation: a natural person as lender, one weapon and a borrower. A shooting club that gives its weapons to members at practice has its own rule (čl. 35 st. 1) and is outside. Conduct: to
  lend or not.
* **Specialis.** Each paragraph is compared whole: the ban also covers pistols for personal protection, the permission also hunting weapons and sports rifles. The conditions cross.
* **The other readings** (no 'osim', 'izuzetno' or other words of the act choose one):
  - the permission taken for sports pistols alone is a case of the ban and prevails (`settled_if_sports_pistols_alone`). The rule on a permission all of whose cases the ban covers
    (`docs/method/conflicts.md`, 'A ban and a permission for one of its cases, in one article') does not reach this pair: without pistols the permission keeps its rifles and shotguns.
  - the ban is a limit on the permission, so that only long weapons may be lent (`not_genuine_if_ban_limits_permission`). Čl. 60 st. 1 tač. c, which fines the lending of any pistol and then
    the lending of a sports weapon to who has no licence, speaks for it without saying so. 'A ban on using a power the same act gives' (same file) settles such a pair only where another ban
    of the act on the same conduct shows that its bans reach the permission; there is none.
-/

namespace BihLaw.Findings.Bih2890

inductive Weapon where
  /-- A pistol or revolver for personal protection (čl. 5 tač. a item 4). -/
  | protectionPistol
  /-- A pistol or revolver within the definition of sports weapons (čl. 5 tač. a item 8). -/
  | sportsPistol
  /-- A long sports weapon. -/
  | sportsRifle
  | huntingWeapon
  deriving DecidableEq, Repr

structure Case where
  weapon : Weapon
  /-- The borrower has a licence for the same kind of weapon. -/
  borrowerLicensed : Bool
  /-- The weapon is given with its licence ('uz oružni list'). -/
  withLicence : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | lend
  | keep
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

def Pistol (s : Case) : Prop := s.weapon = .protectionPistol ∨ s.weapon = .sportsPistol

def HuntingOrSports (s : Case) : Prop := s.weapon = .sportsPistol ∨ s.weapon = .sportsRifle ∨ s.weapon = .huntingWeapon

/-- čl. 33 st. 1 (quoted above). Condition encoded: the weapon is a pistol or revolver, whoever the borrower is. Compliant: not to lend it. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 33 st. 1", scope := Pistol, deontic := .duty fun _ c => c = .keep }

/-- čl. 33 st. 2 (quoted above). Conditions encoded: a hunting or sports weapon, given with its licence, to a person with a licence for the same kind. Allowed: to lend it. -/
def permission : Norm Case Conduct :=
  { source := src "čl. 33 st. 2, čl. 5 tač. a item 8"
    scope := fun s => HuntingOrSports s ∧ s.withLicence = true ∧ s.borrowerLicensed = true
    deontic := .permission fun _ c => c = .lend }

/-- A sports shooter lends a small-bore match pistol, with its licence, to a colleague licensed for one. -/
def witness : Case := { weapon := .sportsPistol, borrowerLicensed := true, withLicence := true }

theorem collide : Collide permission ban witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    ⟨.lend, rfl, fun h => Conduct.noConfusion h⟩⟩

/-- The witness in words: a sports shooter lends a small-bore match pistol, with its licence, to a colleague who is licensed for the same kind. It is a sports weapon by definition, so
st. 2 allows it; it is a pistol, so st. 1 forbids it. St. 1 also covers pistols for personal protection, st. 2 also rifles; one article, no clause on priority: the conflict is
genuine. -/
theorem conflict : GenuineConflict permission ban :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with weapon := .sportsRifle }) ⟨Or.inr (Or.inl rfl), rfl, rfl⟩
        (fun h => h.elim (fun h => Weapon.noConfusion h) (fun h => Weapon.noConfusion h)))
      (not_moreSpecific_of (t := { witness with weapon := .protectionPistol }) (Or.inl rfl)
        (fun h => by
          rcases h.1 with h | h | h
          · exact Weapon.noConfusion h
          · exact Weapon.noConfusion h
          · exact Weapon.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- St. 2 for sports pistols alone. -/
def permissionPistols : Norm Case Conduct :=
  { permission with scope := fun s => s.weapon = .sportsPistol ∧ s.withLicence = true ∧ s.borrowerLicensed = true }

/-- Taken for sports pistols alone, the permission is the special rule and prevails. -/
theorem settled_if_sports_pistols_alone : Settled permissionPistols ban :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.1, { witness with weapon := .protectionPistol }, Or.inl rfl, fun h => Weapon.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 if st. 1 took every pistol out of it. -/
def permissionLimited : Norm Case Conduct :=
  { permission with exceptions := [{ source := src "čl. 33 st. 1", holds := Pistol }] }

/-- If the ban limits the permission, only long weapons may be lent and nothing collides. -/
theorem not_genuine_if_ban_limits_permission : ¬ GenuineConflict permissionLimited ban :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

end BihLaw.Findings.Bih2890
