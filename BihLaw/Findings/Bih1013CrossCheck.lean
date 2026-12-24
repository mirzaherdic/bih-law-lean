import BihLaw.Defeasible

/-!
# BIH-1013, cross-check (MH-1207)

Second formalization, written without reading `BihLaw.Findings.Bih1013` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1207, the texts in `corpus/canton-zenicko-dobojski/` and the amending
law in Službene novine Zeničko-dobojskog kantona 4/22 (item 90, read on zdk.ba, fileId 7635).

**The texts.** ZUP-ZDK: Zakon o unutrašnjim poslovima (13/18, 6/19, 22/19, 21/20, 10/21, 8/23). ZP: Zakon o plaćama i
naknadama policijskih službenika (13/17, 4/22, 4/24, 16/25). ZPS: Zakon o policijskim službenicima of the canton.

* ZUP-ZDK čl. 20 st. 2 tač. o: the minister "odlučuje o sljedećim pravima iz radnog odnosa policijskog komesara: plaći,
  naknadama, godišnjem odmoru i drugim odsustvima u skladu sa zakonom".
* ZP čl. 12 st. 2: "Plaća iz stava (1) ovog člana utvrđuje se rješenjem koje donosi policijski komesar." St. 1: "Plaća
  policijskog službenika …". 4/22 čl. 3 put 'policijski komesar' in the place of 'ministar', here, in čl. 31 st. 2 and in čl. 33.
* ZP čl. 31 st. 2: "Rješenja iz stava (1) ovog člana donosi policijski komesar" (the compensations of čl. 15, 16, 17 st. 1
  tač. a, 18, 19, 20, 23, 26 and 28).
* ZP čl. 2 tač. a: a 'policijski službenik' is a police officer "zaposlen u Upravi policije Ministarstva".
* ZP čl. 33 tač. c fines the commissioner who "ne donese rješenje o plaći (član 12. stav (2))": the decision is a duty.

**The commissioner is a police officer of ZP.** ZPS čl. 71 st. 1: "Čin generalnog inspektora policije
stiče isključivo policijski službenik koji je imenovan za policijskog komesara"; ZUP-ZDK čl. 39 st. 1 gives him that rank on
appointment. ZP čl. 9 has that rank as pay grade I, and čl. 35 st. 2 speaks of the "policijskom službeniku sa dodijeljenim
činom generalni inspektor policije". He heads the Uprava policije (ZUP-ZDK čl. 22 st. 1). No article of ZP takes him out.

**One matter at a time.** Čl. 20 st. 2 tač. o lists several rights, each decided on its own. The norms are compared on one
matter, fixed for both: the salary (and, in `conflict_naknade`, a compensation of čl. 31).

**Priority.** ZUP-ZDK: published 27. 9. 2018, in force on the eighth day (5. 10. 2018); 4/22: published 4. 2. 2022, in force
the next day (its čl. 4). The words that collide are those of 4/22: before it the minister decided under both laws
(`no_collision_before_4_22`). So the earlier norm is the special one and the later norm the general one. 4/22 has no clause on
ZUP-ZDK. On a reading that dates čl. 12 by its original law (13/17) the special norm would prevail (`settled_if_dated_13_17`);
that date belongs to the words 'donosi ministar', not to the rule compared here.

* 'U skladu sa zakonom' (tač. o) says how the minister decides, not that another law may name who decides. Read as a clause
  that yields to ZP, it would still leave specialis on the other side (`unsettled_if_yields`).
* ZUP-ZDK čl. 86 st. 1 asked for ZP to be aligned with it within 60 days: a task for the Assembly, not a priority clause.
* ZUP-ZDK čl. 22 st. 1 tač. e (the commissioner decides on the rights of police officers) is the general rule beside čl. 20
  st. 2 tač. o in the same act; the later ZP is another matter.

**Recusal.** The FBiH Zakon o upravnom postupku, čl. 42 tač. 1, 45 st. 4 and 46 st. 1, has an official who is a party recused
and another named in his place. It applies 'u upravnim stvarima' (čl. 1), and no provision read says that a police officer's
monthly salary decision is one. It is written as an exception to čl. 12 st. 2 for the case that a conclusion on recusal has
been made; the witness has none. It would not make the minister the one who decides either: it names some 'službena osoba'.
-/

namespace BihLaw.Findings.Bih1013CrossCheck

open BihLaw

/-- Whose right is decided on. -/
inductive Osoba where
  /-- the police commissioner, a police officer in the Uprava policije -/
  | policijskiKomesar
  /-- any other police officer employed in the Uprava policije -/
  | drugiPolicijskiSluzbenik
  /-- a civil servant or employee ('državni službenik', 'namještenik') -/
  | ostali
  deriving DecidableEq

/-- A decision to be made on one matter (the salary, or a compensation of ZP čl. 31), since 4/22 is in force. -/
structure Situation where
  osoba : Osoba
  /-- a conclusion on recusal (ZUP FBiH čl. 45 and 46) has named another official -/
  izuzece : Bool
  /-- the day of the decision, `YYYYMMDD` -/
  dan : Nat
  uPrimjeni : 20220205 ≤ dan

/-- Who makes the decision on the matter. One decision sets the salary, so it has one maker. -/
inductive Donosilac where
  | ministar
  /-- the commissioner, or who has his powers in his absence (ZUP-ZDK čl. 23) -/
  | policijskiKomesar
  | drugi
  deriving DecidableEq

def poslovi (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23"
    article }

def place (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25"
    article }

/-- Recusal, the only exception found: FBiH Zakon o upravnom postupku čl. 46 st. 1 "odredit će se službena osoba koja će
rješavati". -/
def recusal : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 46 st. 1" }
  holds s := s.izuzece = true

/-- ZUP-ZDK čl. 20 st. 2 tač. o, on one matter: the right is one of the commissioner; the minister decides. -/
def ministerDecides : Norm Situation Donosilac where
  source := poslovi "čl. 20 st. 2 tač. o"
  enacted := 20181005
  scope s := s.osoba = .policijskiKomesar
  deontic := .duty fun _ d => d = .ministar

/-- A provision of ZP that has `d` decide for every 'policijski službenik' (čl. 2 tač. a), in force on `enacted`. -/
def decidesForOfficers (article : String) (enacted : Nat) (d : Donosilac) : Norm Situation Donosilac where
  source := place article
  enacted := enacted
  scope s := s.osoba = .policijskiKomesar ∨ s.osoba = .drugiPolicijskiSluzbenik
  exceptions := [recusal]
  deontic := .duty fun _ c => c = d

/-- ZP čl. 12 st. 2, in the words of 4/22: "utvrđuje se rješenjem koje donosi policijski komesar". -/
def commissionerDecides : Norm Situation Donosilac := decidesForOfficers "čl. 12 st. 2" 20220205 .policijskiKomesar

/-- ZP čl. 31 st. 2, in the words of 4/22, on a compensation listed in its st. 1. -/
def commissionerDecidesNaknade : Norm Situation Donosilac := decidesForOfficers "čl. 31 st. 2" 20220205 .policijskiKomesar

/-- The minister's norm is strictly narrower: another police officer falls only under the salary law. -/
theorem special (article : String) (n : Nat) (d : Donosilac) :
    PrevailsBy .specialis ministerDecides (decidesForOfficers article n d) := by
  refine ⟨rfl, rfl, fun _ h => Or.inl h, ⟨.drugiPolicijskiSluzbenik, false, 20260101, by decide⟩, Or.inr rfl, ?_⟩
  intro h
  cases h

/-- The words that name the commissioner are later. -/
theorem later (article : String) (d : Donosilac) :
    PrevailsBy .posterior (decidesForOfficers article 20220205 d) ministerDecides :=
  ⟨rfl, rfl, by simp [decidesForOfficers, ministerDecides, place, poslovi], by decide,
    (by decide : 20181005 < 20220205)⟩

/-- The commissioner's own January 2026 salary, no recusal. -/
def ownSalary : Situation := ⟨.policijskiKomesar, false, 20260101, by decide⟩

theorem collide (article : String) :
    Collide ministerDecides (decidesForOfficers article 20220205 .policijskiKomesar) ownSalary := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨Or.inl rfl, ?_⟩, ?_⟩
  · intro e he h
    rcases List.mem_singleton.mp he with rfl
    cases h
  · intro c ⟨h1, h2⟩
    have h1' : c = .ministar := h1
    have h2' : c = .policijskiKomesar := h2
    rw [h1'] at h2'
    cases h2'

/-- **Witness**: the salary of the police commissioner himself. He is the person of ZUP-ZDK čl. 20 st. 2 tač. o, so the
minister decides; and he is a police officer employed in the Uprava policije, so ZP čl. 12 st. 2 has the decision made by the
commissioner. One decision cannot have both as its maker. The earlier norm is the special one, the later the general one. -/
theorem conflict : GenuineConflict ministerDecides commissionerDecides :=
  ⟨ownSalary, collide _, unsettled_specialis_posterior (special _ _ _) (later _ _)⟩

/-- The same on a compensation of ZP čl. 31 st. 1 ('naknadama' in tač. o). -/
theorem conflict_naknade : GenuineConflict ministerDecides commissionerDecidesNaknade :=
  ⟨ownSalary, collide _, unsettled_specialis_posterior (special _ _ _) (later _ _)⟩

/-- Control: with the words before 4/22 ('donosi ministar') nothing collides in any situation. -/
theorem no_collision_before_4_22 (s : Situation) :
    ¬ Collide ministerDecides (decidesForOfficers "čl. 12 st. 2" 20171208 .ministar) s :=
  fun h => h.2.2 .ministar ⟨rfl, rfl⟩

/-- Control: on the salary of any other police officer nothing collides. -/
theorem no_collision_others {s : Situation} (h : s.osoba ≠ .policijskiKomesar) :
    ¬ Collide ministerDecides commissionerDecides s :=
  fun hc => h hc.1.1

/-- Control: where a conclusion on recusal names another official, čl. 12 st. 2 does not govern. -/
theorem no_collision_recused {s : Situation} (h : s.izuzece = true) :
    ¬ Collide ministerDecides commissionerDecides s :=
  not_collide_of_defeated_right ⟨recusal, List.mem_singleton.mpr rfl, h⟩

/-- 'U skladu sa zakonom' read as a clause that yields to the salary law still settles nothing. -/
theorem unsettled_if_yields :
    ¬ Settled { ministerDecides with yields := fun _ => True } commissionerDecides ∧
      ¬ Settled commissionerDecides { ministerDecides with yields := fun _ => True } :=
  unsettled_specialis_posterior (a := { ministerDecides with yields := fun _ => True })
    (special "čl. 12 st. 2" 20220205 .policijskiKomesar) (later "čl. 12 st. 2" .policijskiKomesar)

/-- The reading not taken: dated by 13/17 (in force 8. 12. 2017), čl. 12 st. 2 would give way to the later special norm. -/
theorem settled_if_dated_13_17 :
    Settled ministerDecides (decidesForOfficers "čl. 12 st. 2" 20171208 .policijskiKomesar) := by
  refine ⟨⟨.specialis, rfl, special _ _ _⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have h1 := h.2.2.1 ⟨.drugiPolicijskiSluzbenik, false, 20260101, by decide⟩ (Or.inr rfl)
    cases h1
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1013CrossCheck
