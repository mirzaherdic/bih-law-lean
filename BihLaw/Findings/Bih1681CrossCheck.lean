import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1681, cross-check (MH-1506)

Second formalization, written without reading `BihLaw.Findings.Bih1681` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1506 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The texts.**

* čl. 3 st. 2: "Učesnici u saobraćaju ne smiju ometati saobraćaj, oštećivati puteve, objekte i opremu na putu."
* čl. 234a st. 1: "Novčanom kaznom u iznosu od 400,00 KM do 1.000,00 KM kaznit će se za prekršaj: 1) lice koje ometa
  saobraćaj, oštećuje puteve, objekte i opremu na putu (član 3. stav (2));". The ban of st. 2 does not name tač. 1.
* čl. 132 st. 2: "Zabranjeno je neovlašteno postavljanje, uklanjanje, oštećivanje i izmjena značenja saobraćajne
  signalizacije kao i opreme puta."
* čl. 235 st. 1: "Novčanom kaznom u iznosu od 100,00 KM do 300,00 KM kaznit će se za prekršaj: … 22) lice koje ukloni ili
  ošteti saobraćajnu signalizaciju ili opremu puta, ili izmijeni značenje saobraćajne signalizacije (član 132. stav (2));".
* čl. 235 st. 5: for tač. 22, where the inscription in one of the two scripts is painted over or covered, 400 to 1.000 KM:
  an exception to the range of st. 1.
* St. 3 of both articles: other ranges where the misdemeanour caused an accident.
* Legal persons and natural persons in independent business have their own provision (čl. 234 st. 1 tač. 12, st. 2).

**One misdemeanour.** Čl. 3 st. 2 and čl. 132 st. 2 both forbid the same person to damage the same thing: 'oprema na putu'
and 'oprema puta' are one thing (čl. 9 tač. 50 calls a speed bump 'oprema na putu'; čl. 131 st. 1 has the road managers
put up 'opremu puta'). One prohibition is stated in two articles, and both ranges bound the one fine.

**Which conditions are compared.** Obstructing traffic and damaging are different acts; only the damaging is compared.
The things damaged are a list naming one thing with its parts (the road, its structures, its equipment), compared whole.
Čl. 234a reaches damage to the road itself, čl. 235 does not; čl. 235 reaches traffic signs, removal, and persons who take
no part in traffic, čl. 234a does not. The conditions cross. Taking the equipment alone they still cross as written: only
čl. 3 st. 2 is addressed to participants in traffic, only čl. 132 st. 2 says 'neovlašteno' (`conflict_equipment_alone`).
Only a reading that takes the equipment alone, holds čl. 234a to participants, and also reads 'neovlašteno' into čl. 3
st. 2 makes čl. 234a the narrower norm (`settled_if_equipment_alone_and_unauthorised`); it adds a word to čl. 3 st. 2.

Traffic signs are not counted as 'oprema na putu' (čl. 132 names them apart). Mitigating circumstances are left out.
-/

namespace BihLaw.Findings.Bih1681CrossCheck

open BihLaw

def zosps (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
    article }

/-- What is damaged, removed or altered. -/
inductive Thing where
  /-- the road itself ('put') -/
  | road
  /-- a structure on the road ('objekat') -/
  | structure
  /-- road equipment ('oprema na putu', 'oprema puta'), e.g. a guard rail -/
  | equipment
  /-- traffic signs and signals ('saobraćajna signalizacija') -/
  | signs
  deriving Repr, DecidableEq

inductive Act where
  | damage
  | remove
  | alterMeaning
  deriving Repr, DecidableEq

/-- A natural person, not in independent business, whose act on a road is judged; no mitigating circumstances. -/
structure Situation where
  /-- 'učesnik u saobraćaju' (čl. 9 tač. 76; čl. 3 st. 2) -/
  participant : Bool
  thing : Thing
  act : Act
  /-- 'neovlašteno' (čl. 132 st. 2) -/
  unauthorised : Bool
  /-- one of the two scripts of an inscription is painted over or covered (čl. 235 st. 5) -/
  scriptCovered : Bool
  /-- the misdemeanour caused a traffic accident (st. 3 of both articles) -/
  accident : Bool
  deriving Repr, DecidableEq

/-- čl. 235 st. 1: 100 to 300 KM. The conduct is the fine imposed, in KM. -/
def allowed235 (fine : Nat) : Prop := 100 ≤ fine ∧ fine ≤ 300

/-- čl. 234a st. 1: 400 to 1.000 KM. -/
def required234a (fine : Nat) : Prop := 400 ≤ fine ∧ fine ≤ 1000

/-- čl. 235 st. 5: 'prefarban ili na drugi način prekriven natpis na jednom od dva prisutna pisma', with its own range. -/
def scriptException : Exception Situation :=
  { source := zosps "čl. 235 st. 5", holds := fun s => s.scriptCovered = true }

/-- čl. 235 st. 1 tač. 22 with čl. 132 st. 2: a person who, 'neovlašteno', removes or damages traffic signs or road
equipment, or alters the meaning of the signs; no accident (st. 3); not the case of st. 5. -/
def permit235 : Norm Situation Nat :=
  { source := zosps "čl. 235 st. 1 tač. 22"
    scope := fun s => s.unauthorised = true ∧
      (((s.act = .damage ∨ s.act = .remove) ∧ (s.thing = .signs ∨ s.thing = .equipment)) ∨
        (s.act = .alterMeaning ∧ s.thing = .signs)) ∧ s.accident = false
    exceptions := [scriptException]
    deontic := .permission fun _ c => allowed235 c }

/-- čl. 234a st. 1 tač. 1 with čl. 3 st. 2: a participant in traffic who damages the road, its structures or its
equipment; no accident (st. 3). -/
def require234a : Norm Situation Nat :=
  { source := zosps "čl. 234a st. 1 tač. 1"
    scope := fun s => s.participant = true ∧ s.act = .damage ∧
      (s.thing = .road ∨ s.thing = .structure ∨ s.thing = .equipment) ∧ s.accident = false
    deontic := .duty fun _ c => required234a c }

/-- A pedestrian walking along the road breaks a guard rail on purpose. -/
def witness : Situation :=
  { participant := true, thing := .equipment, act := .damage, unauthorised := true, scriptCovered := false,
    accident := false }

theorem no_fine_meets_both (c : Nat) : ¬ (allowed235 c ∧ required234a c) := by
  unfold allowed235 required234a; omega

theorem clash : Deontic.Clash permit235.deontic require234a.deontic witness := by
  refine ⟨100, ?_, ?_⟩
  · show allowed235 _; unfold allowed235; decide
  · show ¬ required234a _; unfold required234a; decide

theorem collide : Collide permit235 require234a witness := by
  refine ⟨⟨⟨rfl, Or.inl ⟨Or.inl rfl, Or.inr rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr rfl), rfl⟩, clash⟩
  intro e he h
  cases he with
  | head => exact nomatch h
  | tail _ h' => cases h'

/-- The person who damages the equipment without taking part in traffic falls under čl. 235 only. -/
theorem not_narrower_235 : ¬ MoreSpecific permit235 require234a :=
  not_moreSpecific_of (t := { witness with participant := false }) ⟨rfl, Or.inl ⟨Or.inl rfl, Or.inr rfl⟩, rfl⟩
    (fun h => nomatch h.1)

/-- Damage to the road itself falls under čl. 234a only. -/
theorem not_narrower_234a : ¬ MoreSpecific require234a permit235 := by
  refine not_moreSpecific_of (t := { witness with thing := .road }) ⟨rfl, rfl, Or.inl rfl, rfl⟩ ?_
  intro ⟨_, h, _⟩
  rcases h with ⟨_, h | h⟩ | ⟨h, _⟩ <;> exact nomatch h

/-- The pedestrian who breaks a guard rail damages 'opremu na putu' (čl. 3 st. 2, 234a) and, unauthorised, 'opremu puta'
(čl. 132 st. 2, 235). Čl. 235 allows a fine of 100 KM; čl. 234a requires at least 400. One act, crossing conditions, no
clause on priority. -/
theorem conflict : GenuineConflict permit235 require234a :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl not_narrower_235 not_narrower_234a
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the equipment taken alone -/

def permit235Equipment : Norm Situation Nat :=
  { permit235 with
    scope := fun s => s.unauthorised = true ∧ s.act = .damage ∧ s.thing = .equipment ∧ s.accident = false }

def require234aEquipment : Norm Situation Nat :=
  { require234a with
    scope := fun s => s.participant = true ∧ s.act = .damage ∧ s.thing = .equipment ∧ s.accident = false }

/-- Comparing only damage to equipment, the conditions as written still cross and the conflict stays. -/
theorem conflict_equipment_alone : GenuineConflict permit235Equipment require234aEquipment := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, collide.1.2⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witness with participant := false }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => nomatch h.1)
  · exact not_moreSpecific_of (t := { witness with unauthorised := false }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => nomatch h.1)

/-- With 'neovlašteno' also read into čl. 3 st. 2, čl. 234a would be the narrower norm for equipment and prevail. -/
theorem settled_if_equipment_alone_and_unauthorised :
    Settled { require234aEquipment with scope := fun s => s.unauthorised = true ∧ require234aEquipment.scope s }
      permit235Equipment := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, h.2.2⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with participant := false }, ⟨rfl, rfl, rfl, rfl⟩, fun h => nomatch h.2.1⟩

/-- Control: if the two points were two misdemeanours (state Zakon o prekršajima čl. 21), a fine would be fixed for
each and both ranges could be kept. The finding rests on there being one. -/
theorem no_collision_if_two : ∃ first second : Nat, (100 ≤ first ∧ first ≤ 300) ∧ (400 ≤ second ∧ second ≤ 1000) := ⟨100, 400, by decide⟩

end BihLaw.Findings.Bih1681CrossCheck
